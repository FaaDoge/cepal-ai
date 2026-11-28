import 'package:flutter/material.dart';
import '../theme/cepal_theme_tokens.dart';

/// Botones de cierre pill-rounded (`Consultar a Brixy IA` en Berry y `Guardar Dictamen` en Lime)
/// fiel a `03-dictamen-diagnostico-fitosanitario.html` de Stitch (HU-04).
class DictamenActionFooter extends StatelessWidget {
  const DictamenActionFooter({
    super.key,
    required this.isSavedLocally,
    required this.saveButtonLabel,
    required this.onConsultBrixy,
    required this.onSaveDictamen,
  });

  final bool isSavedLocally;
  final String saveButtonLabel;
  final VoidCallback onConsultBrixy;
  final VoidCallback onSaveDictamen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Botón Primario Berry Pill: Consultar a Brixy IA
        SizedBox(
          height: 50.0,
          child: ElevatedButton(
            key: const Key('dictamen_consult_brixy_btn'),
            style: ElevatedButton.styleFrom(
              backgroundColor: CepalThemeTokens.berry,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            onPressed: onConsultBrixy,
            child: const Text(
              'Consultar a Brixy IA',
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10.0),

        // Botón Secundario Lime Pill (con texto #2F3B12): Guardar Dictamen
        SizedBox(
          height: 48.0,
          child: OutlinedButton(
            key: const Key('dictamen_save_local_btn'),
            style: OutlinedButton.styleFrom(
              backgroundColor: CepalThemeTokens.lime,
              foregroundColor: CepalThemeTokens.onLimeText,
              side: BorderSide(
                color: CepalThemeTokens.onLimeText.withValues(alpha: 0.25),
              ),
              shape: const StadiumBorder(),
            ),
            onPressed: onSaveDictamen,
            child: Text(
              saveButtonLabel,
              style: const TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w700,
                color: CepalThemeTokens.onLimeText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
