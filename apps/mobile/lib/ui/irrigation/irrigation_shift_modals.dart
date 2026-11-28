import 'package:flutter/material.dart';
import '../theme/cepal_theme_tokens.dart';

/// Modal ligero para Nuevo Turno de Riego o Configuración de Parcela
/// fiel a `05-control-de-riegos.html` de Stitch (HU-07).
class IrrigationShiftModal extends StatefulWidget {
  const IrrigationShiftModal({
    super.key,
    required this.title,
    required this.onSave,
    required this.onCancel,
  });

  final String title;
  final void Function(double waterDepthMm, String scheduledTimeLabel) onSave;
  final VoidCallback onCancel;

  @override
  State<IrrigationShiftModal> createState() => _IrrigationShiftModalState();
}

class _IrrigationShiftModalState extends State<IrrigationShiftModal> {
  String _selectedDuration = '30 min';
  double _selectedDepthMm = 15.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('irrigation_shift_modal'),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.surfaceLight,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
              color: CepalThemeTokens.onSurfaceLight,
            ),
          ),
          const SizedBox(height: 14.0),
          const Text(
            'Duración de riego',
            style: TextStyle(
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
              color: CepalThemeTokens.onSurfaceSecondaryLight,
            ),
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              {'label': '30 min', 'mm': 12.0},
              {'label': '45 min', 'mm': 15.0},
              {'label': '60 min', 'mm': 20.0},
            ].map((item) {
              final label = item['label'] as String;
              final mm = item['mm'] as double;
              final selected = _selectedDuration == label;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: OutlinedButton(
                    key: Key('irrigation_duration_$label'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: selected
                          ? CepalThemeTokens.lime
                          : CepalThemeTokens.surfaceSunkenLight,
                      foregroundColor: selected
                          ? CepalThemeTokens.onLimeText
                          : CepalThemeTokens.onSurfaceLight,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedDuration = label;
                        _selectedDepthMm = mm;
                      });
                    },
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
          const SizedBox(height: 16.0),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('irrigation_modal_cancel_btn'),
                  style: OutlinedButton.styleFrom(
                    shape: const StadiumBorder(),
                  ),
                  onPressed: widget.onCancel,
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: ElevatedButton(
                  key: const Key('irrigation_modal_save_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CepalThemeTokens.berry,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () =>
                      widget.onSave(_selectedDepthMm, 'Hoy 18:30'),
                  child: const Text('Guardar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
