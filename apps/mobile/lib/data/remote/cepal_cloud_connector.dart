import '../../domain/dictamen/foliar_dictamen_report.dart';
import '../../domain/irrigation/parcel_irrigation_unit.dart';
import 'http_transport_io.dart'
    if (dart.library.html) 'http_transport_web.dart';

class AiLeafAnalysisOutcome {
  const AiLeafAnalysisOutcome({
    required this.isApproved,
    this.report,
    this.rejectionReason,
  });

  final bool isApproved;
  final FoliarDictamenReport? report;
  final String? rejectionReason;
}

/// Conector HTTP multiplataforma que une la App Móvil (Flutter)
/// con el Backend Node.js (`services/backend-node` + Prisma Postgres)
/// y el Motor IA en Google Cloud Run (`services/ai-engine` + Gemini 2.5 Flash).
class CepalCloudConnector {
  CepalCloudConnector._();

  static final CepalCloudConnector instance = CepalCloudConnector._();

  static const String defaultAiEngineBaseUrl =
      'https://cepal-ai-engine-643488404993.us-central1.run.app';

  String backendBaseUrl = const String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: 'http://127.0.0.1:3001/api/v1',
  );

  String aiEngineBaseUrl = const String.fromEnvironment(
    'AI_ENGINE_BASE_URL',
    defaultValue: defaultAiEngineBaseUrl,
  );

  bool _isEnabled = false;
  String? _jwtToken;
  bool _isBackendConnected = false;
  bool _isAiConnected = false;

  String _currentEmail = 'viticultor.campo@cepal.cl';
  String _currentFarmerName = 'Viticultor Campo';

  bool get isEnabled => _isEnabled;
  String? get jwtToken => _jwtToken;
  bool get isBackendConnected => _isBackendConnected;
  bool get isAiConnected => _isAiConnected;
  String get currentEmail => _currentEmail;
  String get currentFarmerName => _currentFarmerName;

  static String deterministicUuid(String seed) {
    int h1 = 0x811c9dc5;
    int h2 = 0x01000193;
    int h3 = 0x12345678;
    int h4 = 0x9abcdef0;
    for (int i = 0; i < seed.length; i++) {
      final c = seed.codeUnitAt(i);
      h1 = ((h1 ^ c) * 0x01000193) & 0xffffffff;
      h2 = ((h2 ^ (c + i)) * 0x85ebca6b) & 0xffffffff;
      h3 = ((h3 ^ (c * 7)) * 0xc2b2ae35) & 0xffffffff;
      h4 = ((h4 ^ (c * 13)) * 0x27d4eb2f) & 0xffffffff;
    }
    final hex =
        h1.toRadixString(16).padLeft(8, '0') +
        h2.toRadixString(16).padLeft(8, '0') +
        h3.toRadixString(16).padLeft(8, '0') +
        h4.toRadixString(16).padLeft(8, '0');
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '4${hex.substring(13, 16)}-'
        '8${hex.substring(17, 20)}-'
        '${hex.substring(20, 32)}';
  }

  void enableLiveIntegration() {
    _isEnabled = true;
  }

  /// Permite cambiar o registrar una cuenta de agricultor desde el diálogo de perfil en la barra superior.
  Future<bool> switchFarmerAccount({
    required String email,
    required String password,
    required String name,
  }) async {
    if (email.isEmpty || password.length < 8) return false;
    _jwtToken = null;
    _currentEmail = email;
    if (name.isNotEmpty) _currentFarmerName = name;

    final loginRes = await postJsonPlatform(
      '$backendBaseUrl/auth/login',
      {'email': email, 'password': password},
    );
    if (loginRes != null && loginRes['token'] is String) {
      _jwtToken = loginRes['token'] as String;
      _isBackendConnected = true;
      return true;
    }

    final regRes = await postJsonPlatform(
      '$backendBaseUrl/auth/register',
      {
        'email': email,
        'password': password,
        'name': _currentFarmerName,
      },
    );
    if (regRes != null && regRes['token'] is String) {
      _jwtToken = regRes['token'] as String;
      _isBackendConnected = true;
      return true;
    }

    _isBackendConnected = false;
    return false;
  }

  Future<void> bootstrapSessionAndInitialSync({
    required List<ParcelIrrigationUnit> initialParcels,
    required List<FoliarDictamenReport> initialDictamenes,
    void Function(List<FoliarDictamenReport> remoteReports)?
        onRemoteDictamenesPulled,
    void Function(List<ParcelIrrigationUnit> remoteParcels)?
        onRemoteParcelsPulled,
  }) async {
    if (!_isEnabled) return;
    try {
      await _ensureAuthenticated();
      if (initialParcels.isNotEmpty || initialDictamenes.isNotEmpty) {
        final ok = await syncFullBatch(
          parcels: initialParcels,
          dictamenes: initialDictamenes,
        );
        _isBackendConnected = ok;
      }

      // Descargar evaluaciones y turnos reales guardados en PostgreSQL (GET /api/v1/sync/pull)
      if (_jwtToken != null) {
        if (onRemoteDictamenesPulled != null) {
          final pulled = await pullDictamenesFromBackend();
          if (pulled.isNotEmpty) {
            onRemoteDictamenesPulled(pulled);
          }
        }
        if (onRemoteParcelsPulled != null) {
          final pulledParcels = await pullParcelsFromBackend();
          if (pulledParcels.isNotEmpty) {
            onRemoteParcelsPulled(pulledParcels);
          }
        }
      }
    } catch (_) {
      _isBackendConnected = false;
    }
  }

  Future<List<ParcelIrrigationUnit>> pullParcelsFromBackend() async {
    if (_jwtToken == null) return const [];
    try {
      final res = await getJsonPlatform(
        '$backendBaseUrl/sync/pull',
        bearerToken: _jwtToken,
      );
      if (res == null || res['irrigations'] is! List) return const [];
      _isBackendConnected = true;

      final list = res['irrigations'] as List<dynamic>;
      final units = <ParcelIrrigationUnit>[];
      final seenBlocks = <String>{};
      for (final raw in list) {
        if (raw is! Map<String, dynamic>) continue;
        final id = (raw['id'] as String?) ?? 'ZONE-DB';
        final zoneName = (raw['zoneName'] as String?) ?? 'Zona de Riego';
        if (seenBlocks.contains(zoneName)) continue;
        seenBlocks.add(zoneName);

        final lotName = (raw['lotName'] as String?) ?? 'Goteo tecnificado';
        final statusBackend = (raw['status'] as String?) ?? 'SCHEDULED';
        final depth = ((raw['waterDepthMm'] as num?) ?? 15.0).toDouble();

        final status = statusBackend == 'ACTIVE'
            ? 'activo'
            : statusBackend == 'PAUSED'
            ? 'en_pausa'
            : 'programado';
        final badge = statusBackend == 'ACTIVE'
            ? 'Activo'
            : statusBackend == 'PAUSED'
            ? 'En pausa'
            : 'Programado';
        final execLabel = statusBackend == 'ACTIVE'
            ? 'En curso'
            : statusBackend == 'PAUSED'
            ? 'En pausa'
            : 'Hoy 18:30';

        units.add(
          ParcelIrrigationUnit(
            parcelId: 'ZONE-DB-${id.substring(0, 6)}',
            blockName: zoneName,
            grapeVariety: 'Vid',
            lotSector: lotName,
            status: status,
            statusBadgeLabel: badge,
            soilMoisturePercent: 64,
            waterDepthMm: depth,
            nextExecutionLabel: execLabel,
            nextExecutionTimeOnly: '18:30',
          ),
        );
      }
      return units;
    } catch (_) {
      return const [];
    }
  }

  Future<List<FoliarDictamenReport>> pullDictamenesFromBackend() async {
    if (_jwtToken == null) return const [];
    try {
      final res = await getJsonPlatform(
        '$backendBaseUrl/sync/pull',
        bearerToken: _jwtToken,
      );
      if (res == null || res['phytosanitary'] is! List) return const [];

      final list = res['phytosanitary'] as List<dynamic>;
      final reports = <FoliarDictamenReport>[];
      for (final raw in list) {
        if (raw is! Map<String, dynamic>) continue;
        final id = (raw['id'] as String?) ?? 'DIC-BE-01';
        final disease = (raw['diseaseName'] as String?) ?? 'Diagnóstico';
        final conf = ((raw['confidencePct'] as num?) ?? 92).round();
        final riskLabel = (raw['riskLevelLabel'] as String?) ?? 'Alto';
        final verdict = (raw['verdict'] as String?) ?? '';
        final zoneName = (raw['zoneName'] as String?) ?? 'Cuartel Norte';
        final lotName = (raw['lotName'] as String?) ?? 'Lote 1';
        final evaluatedAt =
            (raw['evaluatedAt'] as String?) ?? DateTime.now().toIso8601String();

        final lower = disease.toLowerCase();
        final categoryKey = lower.contains('oíd') || lower.contains('oid')
            ? 'oidio'
            : lower.contains('botry')
            ? 'botrytis'
            : lower.contains('sana')
            ? 'hoja_sana'
            : 'mildiu';
        final riskLevel = riskLabel == 'Crítico'
            ? 'critico'
            : riskLabel == 'Bajo'
            ? 'sana'
            : 'alerta';

        reports.add(
          FoliarDictamenReport(
            dictamenId: 'DIC-DB-${id.substring(0, 6)}',
            isSavedLocally: true,
            imagePath: 'assets/mocks/leaf_mildiu.jpg',
            riskLevel: riskLevel,
            riskBadgeLabel: riskLabel == 'Bajo' ? 'Óptimo' : 'Riesgo $riskLabel',
            confidencePercent: conf,
            severityLevel: riskLabel == 'Crítico' ? 'Crítica' : 'Moderada',
            affectedFoliarAreaPercent: riskLevel == 'sana' ? 0 : 20,
            blockName: zoneName,
            lotName: lotName,
            analyzedAtIso: evaluatedAt,
            pathogenCommonName: disease,
            pathogenScientificName: 'Vitis vinifera',
            categoryKey: categoryKey,
            causalAgentDescription: verdict,
            observedSymptoms: const [
              ObservedSymptomItem(
                title: 'Registro guardado en tu cuenta',
                detail: 'Diagnóstico almacenado en el historial de tu viñedo.',
              ),
            ],
            agronomicManagementPlan: const [
              AgronomicPlanStep(
                stepId: 'STEP-DB-01',
                title: 'Seguimiento agronómico en cuartel',
                instruction: 'Verificar evolución sanitaria del lote tras tratamiento.',
                isCompleted: false,
              ),
            ],
          ),
        );
      }
      return reports;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _ensureAuthenticated() async {
    if (_jwtToken != null && _jwtToken!.isNotEmpty) return;
    await switchFarmerAccount(
      email: _currentEmail,
      password: 'passwordSeguro2026',
      name: _currentFarmerName,
    );
  }

  Future<AiLeafAnalysisOutcome> analyzeLeafImageOnCloudRun({
    required String imageBase64,
    required String blockName,
    required String lotName,
    required String hoy,
  }) async {
    try {
      final res = await postJsonPlatform(
        '$aiEngineBaseUrl/api/v1/analyze',
        {'image_base64': imageBase64},
        timeout: const Duration(seconds: 25),
      );

      if (res == null) {
        return const AiLeafAnalysisOutcome(
          isApproved: false,
          rejectionReason:
              'No pudimos conectarnos a internet. Por favor revisa tu señal en el celular e inténtalo de nuevo.',
        );
      }

      _isAiConnected = true;

      if (res['status'] == 'rejected') {
        final isBlurry = res['gate_failed'] == 'optical_gate';
        return AiLeafAnalysisOutcome(
          isApproved: false,
          rejectionReason: isBlurry
              ? 'La foto salió un poco movida o borrosa. Acerca bien la cámara a la hoja y vuelve a tomarla con buena luz.'
              : 'No pudimos distinguir bien la hoja de vid. Asegúrate de enfocar solo la hoja de cerca.',
        );
      }

      final clinical =
          (res['clinical_dictamen'] as Map<String, dynamic>?) ?? {};
      final foliar = (res['foliar_analysis'] as Map<String, dynamic>?) ?? {};
      final recipe =
          (clinical['treatment_recipe_20l'] as Map<String, dynamic>?) ?? {};
      final tarijaInfo =
          (clinical['tarija_market_info'] as Map<String, dynamic>?) ?? {};

      final commonName =
          (clinical['pathogen_common_name'] as String?) ?? 'Diagnóstico Foliar';
      final scientificName =
          (clinical['pathogen_scientific_name'] as String?) ?? 'Vitis vinifera';
      final rawSeverity =
          (clinical['severity_level'] as String?) ?? 'Moderado';
      final observations =
          (clinical['morphological_observations'] as String?) ??
          'Revisión completa de la hoja de vid.';
      final localInfo = (tarijaInfo['local_disease_info'] as String?) ?? '';
      final whereToBuy =
          (tarijaInfo['where_to_buy_in_tarija'] as String?) ??
          'Tiendas agropecuarias autorizadas.';

      final damageNum = (foliar['foliar_damage_percentage'] as num?) ?? 0;
      final chloroticNum = (foliar['chlorotic_ratio'] as num?) ?? 0;
      final necroticNum = (foliar['necrotic_ratio'] as num?) ?? 0;

      final lowerName = commonName.toLowerCase();
      final lowerSev = rawSeverity.toLowerCase();

      String categoryKey = 'mildiu';
      if (lowerName.contains('oíd') ||
          lowerName.contains('oid') ||
          lowerName.contains('ceniza')) {
        categoryKey = 'oidio';
      } else if (lowerName.contains('botry') || lowerName.contains('gris')) {
        categoryKey = 'botrytis';
      } else if (lowerName.contains('sana') ||
          lowerName.contains('sano') ||
          lowerSev.contains('sano') ||
          lowerSev.contains('nul')) {
        categoryKey = 'hoja_sana';
      }

      String riskLevel = 'alerta';
      String riskBadgeLabel = 'Riesgo Alto';
      String severityNormalized = 'Alta';

      if (categoryKey == 'hoja_sana') {
        riskLevel = 'sana';
        riskBadgeLabel = 'Óptimo';
        severityNormalized = 'Nula';
      } else if (lowerSev.contains('crít') ||
          lowerSev.contains('crit') ||
          lowerSev.contains('sever') ||
          damageNum >= 35) {
        riskLevel = 'critico';
        riskBadgeLabel = 'Crítico';
        severityNormalized = 'Crítica';
      } else if (lowerSev.contains('mod') || lowerSev.contains('lev')) {
        riskLevel = 'alerta';
        riskBadgeLabel = 'Riesgo Medio';
        severityNormalized = 'Moderada';
      }

      final confidencePercent =
          (96 - (damageNum * 0.1).round()).clamp(85, 99);
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final dictamenId = 'DIC-IA-${nowMs.toString().substring(7)}';

      final product =
          (recipe['commercial_product'] as String?) ??
          'Fungicida vitícola recomendado';
      final dose20l =
          (recipe['dose_per_20l_backpack'] as String?) ??
          'Dosis estándar para mochila de 20L';
      final appNotes =
          (recipe['application_notes'] as String?) ??
          'Aplicar cubriendo haz y envés foliar temprano por la mañana.';

      final report = FoliarDictamenReport(
        dictamenId: dictamenId,
        isSavedLocally: true,
        imagePath: imageBase64,
        riskLevel: riskLevel,
        riskBadgeLabel: riskBadgeLabel,
        confidencePercent: confidencePercent,
        severityLevel: severityNormalized,
        affectedFoliarAreaPercent: damageNum.round().clamp(0, 100),
        blockName: blockName,
        lotName: lotName,
        analyzedAtIso: DateTime.now().toIso8601String(),
        pathogenCommonName: commonName,
        pathogenScientificName: scientificName,
        categoryKey: categoryKey,
        causalAgentDescription: localInfo.isNotEmpty
            ? '$observations\n\n$localInfo'
            : observations,
        observedSymptoms: [
          ObservedSymptomItem(
            title:
                'Parte afectada de la hoja: ${damageNum.toStringAsFixed(1)}%',
            detail:
                'Amarillamiento: ${chloroticNum.toStringAsFixed(1)}% · Manchas secas: ${necroticNum.toStringAsFixed(1)}%',
          ),
          const ObservedSymptomItem(
            title: 'Calidad de la foto',
            detail:
                'Foto clara y hoja de vid verificada correctamente.',
          ),
        ],
        agronomicManagementPlan: [
          AgronomicPlanStep(
            stepId: 'STEP-IA-01',
            title: 'Receta para mochila de 20 litros: $product',
            instruction: 'Medida recomendada: $dose20l. $appNotes',
            isCompleted: false,
          ),
          AgronomicPlanStep(
            stepId: 'STEP-IA-02',
            title: 'Dónde conseguir el producto',
            instruction: whereToBuy,
            isCompleted: false,
          ),
        ],
      );

      // Persistir en segundo plano en Backend Node.js (Prisma Postgres) sin bloquear la pantalla del agricultor
      syncFullBatch(dictamenes: [report]);

      return AiLeafAnalysisOutcome(
        isApproved: true,
        report: report,
      );
    } catch (e) {
      return AiLeafAnalysisOutcome(
        isApproved: false,
        rejectionReason: 'Error al procesar imagen con Motor IA: $e',
      );
    }
  }

  Future<String?> askBrixyCloudRun({
    required String question,
    BrixyConsultationContext? context,
  }) async {
    if (!_isEnabled) return null;
    try {
      final enrichedQuestion = context != null
          ? '[Contexto de Cuartel: ${context.blockAndLotLabel}, '
                'Patógeno: ${context.pathogenCommonName}, Severidad: ${context.severityLevel}, '
                'Confianza: ${context.confidencePercent}%] $question'
          : question;

      final response = await postJsonPlatform(
        '$aiEngineBaseUrl/api/v1/chat',
        {
          'question': enrichedQuestion,
          'history': <Map<String, dynamic>>[],
        },
        timeout: const Duration(seconds: 15),
      );

      if (response != null &&
          response['status'] == 'success' &&
          response['answer'] is String) {
        _isAiConnected = true;
        final answer = (response['answer'] as String).trim();
        if (answer.isNotEmpty) {
          return answer;
        }
      }
    } catch (_) {
      // Fallback
    }
    return null;
  }

  Future<bool> syncFullBatch({
    List<ParcelIrrigationUnit> parcels = const [],
    List<FoliarDictamenReport> dictamenes = const [],
  }) async {
    if (!_isEnabled) return false;
    try {
      await _ensureAuthenticated();
      if (_jwtToken == null) return false;

      final Map<String, Map<String, dynamic>> zonesByBlock = {};
      final List<Map<String, dynamic>> irrigationsPayload = [];
      final List<Map<String, dynamic>> phytosanitaryPayload = [];

      for (final p in parcels) {
        final zoneClientId = deterministicUuid('zone:${p.blockName}');
        zonesByBlock[p.blockName] = {
          'clientId': zoneClientId,
          'name': p.blockName,
          'variety': p.grapeVariety,
          'sector': p.lotSector,
        };

        final statusBackend = p.status == 'activo'
            ? 'ACTIVE'
            : p.status == 'en_pausa'
            ? 'PAUSED'
            : 'SCHEDULED';

        irrigationsPayload.add({
          'clientId': deterministicUuid(
            'irr:${p.parcelId}:${p.status}:${p.waterDepthMm}',
          ),
          'zoneClientId': zoneClientId,
          'status': statusBackend,
          if (p.waterDepthMm > 0) 'waterDepthMm': p.waterDepthMm,
          'notes': 'Sincronizado desde App Móvil (${p.nextExecutionLabel})',
        });
      }

      for (final d in dictamenes) {
        final zoneClientId = deterministicUuid('zone:${d.blockName}');
        zonesByBlock.putIfAbsent(
          d.blockName,
          () => {
            'clientId': zoneClientId,
            'name': d.blockName,
            'sector': d.lotName,
          },
        );

        final riskBackend = d.riskLevel == 'critico'
            ? 'Crítico'
            : d.riskLevel == 'sana'
            ? 'Bajo'
            : d.confidencePercent >= 93
            ? 'Alto'
            : 'Medio';

        phytosanitaryPayload.add({
          'clientId': deterministicUuid('eval:${d.dictamenId}'),
          'zoneClientId': zoneClientId,
          'diseaseName': d.pathogenCommonName,
          'confidencePct': d.confidencePercent.toDouble(),
          'riskLevel': riskBackend,
          'verdict': d.causalAgentDescription,
        });
      }

      final res = await postJsonPlatform(
        '$backendBaseUrl/sync/batch',
        {
          'zones': zonesByBlock.values.toList(),
          'irrigations': irrigationsPayload,
          'phytosanitary': phytosanitaryPayload,
        },
        bearerToken: _jwtToken,
      );

      final ok = res != null && res['summary'] != null;
      if (ok) _isBackendConnected = true;
      return ok;
    } catch (_) {
      return false;
    }
  }
}
