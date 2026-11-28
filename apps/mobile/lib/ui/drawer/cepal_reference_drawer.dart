import 'package:flutter/material.dart';
import '../../controllers/drawer/reference_drawer_controller.dart';
import '../../data/remote/cepal_cloud_connector.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';
import 'catalog_section_widget.dart';
import 'field_capture_guide_widget.dart';
import 'offline_diagnostics_card_widget.dart';
import 'support_and_api_config_widget.dart';

/// Panel Lateral completo de Referencia, Estado de Servicios Cloud y Soporte (HU-02 / SPEC-002).
class CepalReferenceDrawer extends StatelessWidget {
  const CepalReferenceDrawer({
    super.key,
    required this.controller,
    this.onCloseDrawer,
    this.onContactSupport,
    this.hoy = '2026-11-28T12:00:00-04:00',
  });

  final ReferenceDrawerController controller;
  final VoidCallback? onCloseDrawer;
  final VoidCallback? onContactSupport;
  final String hoy;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final status = controller.status;
        final stateMap = controller.stateMap;

        return Drawer(
          backgroundColor: CepalThemeTokens.surfaceLight,
          child: SafeArea(
            child: Column(
              children: [
                // Cabecera del Drawer: Catálogo Cepal y botón de retorno
                Container(
                  height: 64.0,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  decoration: const BoxDecoration(
                    color: CepalThemeTokens.canvasLight,
                    border: Border(
                      bottom: BorderSide(
                        color: CepalThemeTokens.outlineSubtleLight,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30.0,
                        height: 30.0,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: CepalThemeTokens.berry,
                        ),
                        alignment: Alignment.center,
                        child: const CepalVectorIcon(
                          iconKey: 'lucide_grape_vector',
                          color: Colors.white,
                          size: 16.0,
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Text(
                          CepalCloudConnector.instance.isEnabled
                              ? 'Panel Cepal'
                              : 'Catálogo Cepal',
                          key: const Key('drawer_header_title'),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w700,
                            color: CepalThemeTokens.berry,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 48.0,
                        height: 48.0,
                        child: IconButton(
                          key: const Key('drawer_return_btn'),
                          onPressed: () {
                            if (onCloseDrawer != null) {
                              onCloseDrawer!();
                            } else {
                              Navigator.of(context).maybePop();
                            }
                          },
                          icon: const CepalVectorIcon(
                            iconKey: 'arrow_left',
                            color: CepalThemeTokens.onSurfaceTertiaryLight,
                            size: 18.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Cuerpo desplazable con las 4 secciones de HU-02
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16.0),
                    children: [
                      if (controller.lastFeedbackMessage != null) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 12.0),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 8.0,
                          ),
                          decoration: BoxDecoration(
                            color: CepalThemeTokens.lime.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Text(
                            controller.lastFeedbackMessage!,
                            style: const TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: CepalThemeTokens.onLimeText,
                            ),
                          ),
                        ),
                      ],
                      if (!CepalCloudConnector.instance.isEnabled) ...[
                        CatalogSectionWidget(
                          entries: status.diseaseCatalog,
                          isExpanded: controller.isCatalogExpanded,
                          onToggleExpand: controller.toggleCatalogExpanded,
                        ),
                        const SizedBox(height: 18.0),
                      ],
                      OfflineDiagnosticsCardWidget(
                        foliarModelLabel:
                            stateMap['foliarModelStatusLabel'] as String,
                        brixyConnectionLabel:
                            stateMap['brixyStatusLabel'] as String,
                        savedReportsLabel:
                            stateMap['savedReportsLabel'] as String,
                        canClearCache: stateMap['canClearTempCache'] as bool,
                        onClearCache: () => controller.clearTemporaryCache(hoy),
                      ),
                      const SizedBox(height: 18.0),
                      FieldCaptureGuideWidget(
                        guidelines: status.captureGuidelines,
                      ),
                      const SizedBox(height: 18.0),
                      SupportAndApiConfigWidget(
                        isApiExpanded: controller.isApiSectionExpanded,
                        maskedApiKeyPreview: status.maskedApiKeyPreview,
                        apiKeyError: controller.apiKeyError,
                        onToggleApiExpand: controller.toggleApiSectionExpanded,
                        onSaveApiKey: (rawKey) =>
                            controller.saveApiKey(rawKey, hoy),
                        onContactSupport: () {
                          Navigator.of(context).maybePop();
                          onContactSupport?.call();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
