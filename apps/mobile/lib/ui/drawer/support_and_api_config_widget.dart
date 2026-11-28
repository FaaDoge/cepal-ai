import 'package:flutter/material.dart';
import '../../data/remote/cepal_cloud_connector.dart';
import '../theme/cepal_theme_tokens.dart';

/// Sección de Soporte Agronómico y Configuración de Clave de API / Asistente en línea (HU-02).
class SupportAndApiConfigWidget extends StatefulWidget {
  const SupportAndApiConfigWidget({
    super.key,
    required this.isApiExpanded,
    required this.maskedApiKeyPreview,
    required this.apiKeyError,
    required this.onToggleApiExpand,
    required this.onSaveApiKey,
    required this.onContactSupport,
  });

  final bool isApiExpanded;
  final String maskedApiKeyPreview;
  final String? apiKeyError;
  final VoidCallback onToggleApiExpand;
  final ValueChanged<String> onSaveApiKey;
  final VoidCallback onContactSupport;

  @override
  State<SupportAndApiConfigWidget> createState() =>
      _SupportAndApiConfigWidgetState();
}

class _SupportAndApiConfigWidgetState extends State<SupportAndApiConfigWidget> {
  final TextEditingController _apiKeyController = TextEditingController();

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            'AYUDA Y ASESORÍA',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: CepalThemeTokens.berry,
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: CepalThemeTokens.canvasLight,
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 48.0,
                child: OutlinedButton(
                  key: const Key('drawer_contact_support_btn'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: CepalThemeTokens.surfaceLight,
                    foregroundColor: CepalThemeTokens.onSurfaceLight,
                    side: const BorderSide(
                      color: CepalThemeTokens.outlineSubtleLight,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: widget.onContactSupport,
                  child: const Text(
                    'Consultar con el asesor agrícola',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (!CepalCloudConnector.instance.isEnabled) ...[
                const SizedBox(height: 10.0),
                InkWell(
                  key: const Key('drawer_api_config_toggle_btn'),
                  borderRadius: CepalThemeTokens.pillRadius,
                  onTap: widget.onToggleApiExpand,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 10.0,
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Clave de API / Asistente en línea',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: CepalThemeTokens.berry,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          widget.isApiExpanded ? 'Ocultar' : 'Configurar',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: CepalThemeTokens.onSurfaceSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (!CepalCloudConnector.instance.isEnabled &&
                  widget.isApiExpanded) ...[
                const SizedBox(height: 8.0),
                Text(
                  'Activa: ${widget.maskedApiKeyPreview}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: CepalThemeTokens.onSurfaceTertiaryLight,
                  ),
                ),
                const SizedBox(height: 8.0),
                TextField(
                  key: const Key('drawer_api_key_input'),
                  controller: _apiKeyController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Introducir clave de API...',
                    errorText: widget.apiKeyError,
                    filled: true,
                    fillColor: CepalThemeTokens.surfaceLight,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 12.0,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: CepalThemeTokens.pillRadius,
                    ),
                  ),
                ),
                const SizedBox(height: 8.0),
                SizedBox(
                  height: 44.0,
                  child: ElevatedButton(
                    key: const Key('drawer_save_api_key_btn'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CepalThemeTokens.berry,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () =>
                        widget.onSaveApiKey(_apiKeyController.text),
                    child: const Text(
                      'Guardar clave',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
