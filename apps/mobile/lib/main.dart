import 'package:flutter/material.dart';
import 'controllers/brixy_chat/brixy_chat_controller.dart';
import 'controllers/dictamen/dictamen_report_controller.dart';
import 'controllers/drawer/reference_drawer_controller.dart';
import 'controllers/history/history_list_controller.dart';
import 'controllers/irrigation/irrigation_control_controller.dart';
import 'controllers/scanner/foliar_scanner_controller.dart';
import 'controllers/shell/app_shell_controller.dart';
import 'data/brixy_chat/mock_brixy_chat_repository.dart';
import 'data/dictamen/mock_local_dictamen_repository.dart';
import 'data/drawer/mock_system_reference_repository.dart';
import 'data/irrigation/mock_irrigation_repository.dart';
import 'data/remote/cepal_cloud_connector.dart';
import 'data/remote/http_transport_io.dart'
    if (dart.library.html) 'data/remote/http_transport_web.dart';
import 'data/scanner/mock_foliar_scanner_repository.dart';
import 'data/shell/mock_shell_preferences_repository.dart';
import 'domain/shell/cepal_main_tab.dart';
import 'ui/brixy_chat/brixy_chat_screen.dart';
import 'ui/drawer/cepal_reference_drawer.dart';
import 'ui/history/history_screen.dart';
import 'ui/irrigation/irrigation_control_screen.dart';
import 'ui/scanner/foliar_scanner_screen.dart';
import 'ui/shell/cepal_app_shell_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  CepalCloudConnector.instance.enableLiveIntegration();
  runApp(const CepalVidSanaApp());
}

/// Aplicación Móvil Cepal VidSana conectada en tiempo real a Cloud Run IA y Backend PostgreSQL.
class CepalVidSanaApp extends StatefulWidget {
  const CepalVidSanaApp({
    super.key,
    this.hoy = '2026-11-28T12:00:00-04:00',
  });

  final String hoy;

  @override
  State<CepalVidSanaApp> createState() => _CepalVidSanaAppState();
}

class _CepalVidSanaAppState extends State<CepalVidSanaApp> {
  late final AppShellController _shellController;
  late final ReferenceDrawerController _drawerController;
  late final FoliarScannerController _scannerController;
  late final DictamenReportController _dictamenController;
  late final HistoryListController _historyController;
  late final BrixyChatController _brixyController;
  late final IrrigationControlController _irrigationController;

  @override
  void initState() {
    super.initState();
    final isLive = CepalCloudConnector.instance.isEnabled;
    final dictamenRepo = MockLocalDictamenRepository(startEmpty: isLive);
    final irrigationRepo = MockIrrigationRepository(startEmpty: isLive);

    _shellController = AppShellController(
      repository: MockShellPreferencesRepository(),
      initialHoy: widget.hoy,
    );
    _drawerController = ReferenceDrawerController(
      repository: MockSystemReferenceRepository(),
      initialHoy: widget.hoy,
    );
    _historyController = HistoryListController(
      repository: dictamenRepo,
      initialHoy: widget.hoy,
    );
    _brixyController = BrixyChatController(
      repository: MockBrixyChatRepository(),
      initialHoy: widget.hoy,
    );
    _dictamenController = DictamenReportController(
      repository: dictamenRepo,
      initialHoy: widget.hoy,
      onBackToHistoryList: () {
        _historyController.closeDictamenDetail(widget.hoy);
        _shellController.clearPendingDictamenView(widget.hoy);
      },
      onConsultBrixyWithContext: (contextPayload, hoy) {
        _brixyController.receiveDictamenContext(contextPayload, hoy);
        _shellController.selectTab(CepalMainTab.aiAgent, hoy);
      },
    );
    _scannerController = FoliarScannerController(
      repository: MockFoliarScannerRepository(),
      initialHoy: widget.hoy,
      onNewAiDictamenCreated: (report, hoy) {
        dictamenRepo.saveDictamenLocally(report, hoy);
        _historyController.clearFilters(hoy);
      },
      onRedirectToDictamen: (dictamenId, hoy) {
        _dictamenController.loadDictamen(dictamenId, hoy);
        _historyController.openDictamenDetail(dictamenId, hoy);
        _shellController.redirectToHistoryWithDictamen(dictamenId, hoy);
      },
    );
    _irrigationController = IrrigationControlController(
      repository: irrigationRepo,
      initialHoy: widget.hoy,
    );

    if (CepalCloudConnector.instance.isEnabled) {
      getJsonPlatform('${CepalCloudConnector.defaultAiEngineBaseUrl}/health');
      CepalCloudConnector.instance.bootstrapSessionAndInitialSync(
        initialParcels: const [],
        initialDictamenes: const [],
        onRemoteDictamenesPulled: (remoteReports) {
          for (final r in remoteReports) {
            dictamenRepo.saveDictamenLocally(r, widget.hoy);
          }
          _historyController.clearFilters(widget.hoy);
        },
        onRemoteParcelsPulled: (remoteParcels) {
          irrigationRepo.replaceParcels(remoteParcels);
          _irrigationController.replaceParcelsFromBackend(remoteParcels);
        },
      );
    }
  }

  @override
  void dispose() {
    _shellController.dispose();
    _drawerController.dispose();
    _scannerController.dispose();
    _dictamenController.dispose();
    _historyController.dispose();
    _brixyController.dispose();
    _irrigationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cepal - VidSana',
      home: CepalAppShellScreen(
        controller: _shellController,
        hoy: widget.hoy,
        drawer: CepalReferenceDrawer(
          controller: _drawerController,
          hoy: widget.hoy,
          onContactSupport: () {
            _shellController.selectTab(CepalMainTab.aiAgent, widget.hoy);
            _brixyController.sendUserMessage(
              'Necesito soporte técnico agronómico para el manejo de mi viñedo.',
              widget.hoy,
            );
          },
        ),
        scannerTabBuilder: (_) => FoliarScannerScreen(
          controller: _scannerController,
          hoy: widget.hoy,
        ),
        historyTabBuilder: (_) => HistoryScreen(
          historyController: _historyController,
          dictamenController: _dictamenController,
          hoy: widget.hoy,
        ),
        aiAgentTabBuilder: (_) => BrixyChatScreen(
          controller: _brixyController,
          hoy: widget.hoy,
        ),
        irrigationTabBuilder: (_) => IrrigationControlScreen(
          controller: _irrigationController,
          hoy: widget.hoy,
        ),
      ),
    );
  }
}
