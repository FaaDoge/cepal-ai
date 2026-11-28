import '../../domain/dictamen/dictamen_pure_logic.dart';
import '../../domain/dictamen/foliar_dictamen_report.dart';
import '../../domain/dictamen/local_dictamen_repository.dart';

class MockLocalDictamenRepository implements LocalDictamenRepository {
  MockLocalDictamenRepository({bool startEmpty = false}) {
    if (startEmpty) {
      _recordsById.clear();
    }
  }

  static const FoliarDictamenReport _fallbackReport = FoliarDictamenReport(
    dictamenId: 'DIC-EMPTY',
    isSavedLocally: false,
    imagePath: 'assets/mocks/leaf_healthy.jpg',
    riskLevel: 'sana',
    riskBadgeLabel: 'Sin escaneos',
    confidencePercent: 0,
    severityLevel: 'Nula',
    affectedFoliarAreaPercent: 0,
    blockName: 'Viñedo',
    lotName: 'Sin registros',
    analyzedAtIso: '2026-11-28T12:00:00-04:00',
    pathogenCommonName: 'Sin evaluación seleccionada',
    pathogenScientificName: 'Vitis vinifera',
    categoryKey: 'hoja_sana',
    causalAgentDescription: 'Realice un escaneo foliar para generar un dictamen.',
    observedSymptoms: [],
    agronomicManagementPlan: [],
  );

  final Map<String, FoliarDictamenReport> _recordsById = {
    'DIC-2026-0042': const FoliarDictamenReport(
      dictamenId: 'DIC-2026-0042',
      isSavedLocally: true,
      imagePath: 'assets/mocks/leaf_mildiu.jpg',
      riskLevel: 'alerta',
      riskBadgeLabel: 'Riesgo Alto',
      confidencePercent: 94,
      severityLevel: 'Crítica',
      affectedFoliarAreaPercent: 35,
      blockName: 'Cuartel Sur',
      lotName: 'Lote 2',
      analyzedAtIso: '2026-11-28T10:42:00-04:00',
      pathogenCommonName: 'Mildiu de la Vid',
      pathogenScientificName: 'Plasmopara viticola',
      categoryKey: 'mildiu',
      causalAgentDescription:
          'Oomiceto endoparásito obligado que prolifera tras lluvias con temperaturas templadas.',
      observedSymptoms: [
        ObservedSymptomItem(
          title: 'Manchas aceitosas en el haz',
          detail:
              'Lesiones translúcidas amarillo-verdosas delimitadas por las nervaduras foliares.',
        ),
        ObservedSymptomItem(
          title: 'Eflorescencia blanquecina en el envés',
          detail:
              'Esporulación algodonosa activa bajo condiciones de alta humedad relativa.',
        ),
      ],
      agronomicManagementPlan: [
        AgronomicPlanStep(
          stepId: 'STEP-01',
          title: 'Aplicación de fungicida cúprico',
          instruction:
              'Pulverización dirigida al envés foliar respetando dosis de etiqueta y plazo de seguridad.',
          isCompleted: false,
        ),
        AgronomicPlanStep(
          stepId: 'STEP-02',
          title: 'Mejora de ventilación en parral',
          instruction:
              'Deshoje selectivo en la zona de racimos para acelerar el secado del follaje.',
          isCompleted: false,
        ),
      ],
    ),
    'DIC-2026-0041': const FoliarDictamenReport(
      dictamenId: 'DIC-2026-0041',
      isSavedLocally: true,
      imagePath: 'assets/mocks/leaf_oidio.jpg',
      riskLevel: 'alerta',
      riskBadgeLabel: 'Riesgo Medio',
      confidencePercent: 91,
      severityLevel: 'Moderada',
      affectedFoliarAreaPercent: 20,
      blockName: 'Cuartel Norte',
      lotName: 'Lote 4',
      analyzedAtIso: '2026-11-28T08:15:00-04:00',
      pathogenCommonName: 'Oídio',
      pathogenScientificName: 'Uncinula necator',
      categoryKey: 'oidio',
      causalAgentDescription:
          'Hongo ectoparásito favorecido por humedad ambiental moderada y ausencia de lluvia directa.',
      observedSymptoms: [
        ObservedSymptomItem(
          title: 'Polvillo ceniciento en haz foliar',
          detail: 'Micelio blanco-grisáceo pulverulento sobre lámina y nervaduras.',
        ),
      ],
      agronomicManagementPlan: [
        AgronomicPlanStep(
          stepId: 'STEP-01',
          title: 'Azufre micronizado mojable',
          instruction:
              'Aplicar temprano en la mañana con temperatura inferior a 28 °C.',
          isCompleted: false,
        ),
      ],
    ),
    'DIC-2026-0040': const FoliarDictamenReport(
      dictamenId: 'DIC-2026-0040',
      isSavedLocally: true,
      imagePath: 'assets/mocks/leaf_botrytis.jpg',
      riskLevel: 'critico',
      riskBadgeLabel: 'Crítico',
      confidencePercent: 96,
      severityLevel: 'Crítica',
      affectedFoliarAreaPercent: 45,
      blockName: 'Parcela Este',
      lotName: 'Lote 1',
      analyzedAtIso: '2026-11-27T17:20:00-04:00',
      pathogenCommonName: 'Botrytis',
      pathogenScientificName: 'Botrytis cinerea',
      categoryKey: 'botrytis',
      causalAgentDescription:
          'Hongo necrotrófico que penetra por heridas y tejidos senescentes con alta humedad.',
      observedSymptoms: [
        ObservedSymptomItem(
          title: 'Necrosis marginal pardo-rojiza',
          detail: 'Lesiones necróticas en forma de V con moho gris aterciopelado.',
        ),
      ],
      agronomicManagementPlan: [
        AgronomicPlanStep(
          stepId: 'STEP-01',
          title: 'Deshoje y aireación de racimos',
          instruction: 'Reducir humedad retenida en el interior de la canopia.',
          isCompleted: false,
        ),
      ],
    ),
    'DIC-2026-0039': const FoliarDictamenReport(
      dictamenId: 'DIC-2026-0039',
      isSavedLocally: true,
      imagePath: 'assets/mocks/leaf_healthy.jpg',
      riskLevel: 'sana',
      riskBadgeLabel: 'Óptimo',
      confidencePercent: 98,
      severityLevel: 'Nula',
      affectedFoliarAreaPercent: 0,
      blockName: 'Parral Central',
      lotName: 'Lote 3',
      analyzedAtIso: '2026-11-27T11:10:00-04:00',
      pathogenCommonName: 'Hoja Sana',
      pathogenScientificName: 'Vitis vinifera',
      categoryKey: 'hoja_sana',
      causalAgentDescription:
          'Tejido foliar sano sin presencia de patógenos fúngicos ni deficiencias visibles.',
      observedSymptoms: [
        ObservedSymptomItem(
          title: 'Limbo verde uniforme',
          detail: 'Turgencia equilibrada y nervaduras limpias.',
        ),
      ],
      agronomicManagementPlan: [
        AgronomicPlanStep(
          stepId: 'STEP-01',
          title: 'Monitoreo preventivo semanal',
          instruction: 'Continuar inspección rutinaria del cuartel.',
          isCompleted: true,
        ),
      ],
    ),
  };

  @override
  FoliarDictamenReport getDictamenById(String dictamenId) {
    if (_recordsById.containsKey(dictamenId)) {
      return _recordsById[dictamenId]!;
    }
    if (_recordsById.isNotEmpty) {
      return _recordsById.values.first;
    }
    return _fallbackReport;
  }

  void clearAll() {
    _recordsById.clear();
  }

  @override
  List<FoliarDictamenReport> getAllSavedDictamenes() {
    return _recordsById.values
        .where((r) => r.isSavedLocally)
        .toList(growable: false);
  }

  @override
  FoliarDictamenReport saveDictamenLocally(
    FoliarDictamenReport report,
    String hoy,
  ) {
    final saved = DictamenPureLogic.markDictamenAsSavedLocally(report, hoy);
    _recordsById[saved.dictamenId] = saved;
    return saved;
  }

  @override
  FoliarDictamenReport updateChecklistStep(
    String dictamenId,
    String stepId,
    String hoy,
  ) {
    final current = getDictamenById(dictamenId);
    final updated =
        DictamenPureLogic.toggleManagementPlanStep(current, stepId, hoy);
    _recordsById[dictamenId] = updated;
    return updated;
  }
}
