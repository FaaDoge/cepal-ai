import 'package:flutter/material.dart';
import '../../data/remote/cepal_cloud_connector.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Tarjeta de Estado de Servicios Cloud & Almacenamiento (prioriza Online sobre Offline).
class OfflineDiagnosticsCardWidget extends StatelessWidget {
  const OfflineDiagnosticsCardWidget({
    super.key,
    required this.foliarModelLabel,
    required this.brixyConnectionLabel,
    required this.savedReportsLabel,
    required this.canClearCache,
    required this.onClearCache,
  });

  final String foliarModelLabel;
  final String brixyConnectionLabel;
  final String savedReportsLabel;
  final bool canClearCache;
  final VoidCallback onClearCache;

  @override
  Widget build(BuildContext context) {
    final isLive = CepalCloudConnector.instance.isEnabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            isLive
                ? 'ESTADO DEL SISTEMA'
                : 'DIAGNÓSTICO OFFLINE Y ALMACENAMIENTO',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: CepalThemeTokens.berry,
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Container(
          padding: const EdgeInsets.all(14.0),
          decoration: BoxDecoration(
            color: CepalThemeTokens.canvasLight,
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isLive
                          ? 'Diagnóstico de hojas'
                          : 'Modelo local foliar',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.0,
                        color: CepalThemeTokens.onSurfaceTertiaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: CepalThemeTokens.lime,
                      borderRadius: CepalThemeTokens.pillRadius,
                      border: Border.all(color: CepalThemeTokens.limeHover),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CepalVectorIcon(
                          iconKey: 'check',
                          size: 12.0,
                          color: CepalThemeTokens.onLimeText,
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          isLive ? 'Conectado' : foliarModelLabel,
                          key: const Key('drawer_foliar_model_badge'),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: CepalThemeTokens.onLimeText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isLive
                          ? 'Respaldo de tus datos'
                          : 'Conexión Brixy IA',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.0,
                        color: CepalThemeTokens.onSurfaceTertiaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: isLive
                          ? CepalThemeTokens.lime
                          : CepalThemeTokens.warningBg,
                      borderRadius: CepalThemeTokens.pillRadius,
                      border: Border.all(
                        color: isLive
                            ? CepalThemeTokens.limeHover
                            : CepalThemeTokens.warningBorder,
                      ),
                    ),
                    child: Text(
                      isLive ? 'Al día' : brixyConnectionLabel,
                      key: const Key('drawer_brixy_connection_badge'),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isLive
                            ? CepalThemeTokens.onLimeText
                            : CepalThemeTokens.warningText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Informes guardados',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.0,
                        color: CepalThemeTokens.onSurfaceTertiaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 3.0,
                    ),
                    decoration: BoxDecoration(
                      color: CepalThemeTokens.surfaceLight,
                      borderRadius: CepalThemeTokens.pillRadius,
                      border: Border.all(
                        color: CepalThemeTokens.outlineSubtleLight,
                      ),
                    ),
                    child: Text(
                      savedReportsLabel,
                      key: const Key('drawer_saved_reports_count'),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: CepalThemeTokens.onSurfaceLight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              SizedBox(
                width: double.infinity,
                height: 48.0,
                child: OutlinedButton(
                  key: const Key('drawer_clear_temp_cache_btn'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: CepalThemeTokens.errorBg,
                    foregroundColor: CepalThemeTokens.errorText,
                    side: const BorderSide(color: CepalThemeTokens.errorBorder),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: onClearCache,
                  child: Text(
                    canClearCache ? 'Liberar caché temporal' : 'Caché liberada',
                    style: const TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
