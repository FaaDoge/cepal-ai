import 'package:flutter/material.dart';
import '../theme/cepal_theme_tokens.dart';

/// Modal completo y dinámico para Nuevo Turno de Riego o Configuración de Parcela (HU-07).
class IrrigationShiftModal extends StatefulWidget {
  const IrrigationShiftModal({
    super.key,
    required this.title,
    required this.onSave,
    required this.onCancel,
    this.isNewShift = false,
    this.initialBlockName = 'Cuartel Oeste',
    this.initialVariety = 'Syrah',
    this.initialLotSector = 'Lote 1 · Goteo',
    this.initialDepthMm = 15.0,
    this.initialScheduleLabel = 'Hoy 18:30',
    this.onSaveNewShiftFull,
  });

  final String title;
  final void Function(double waterDepthMm, String scheduledTimeLabel) onSave;
  final VoidCallback onCancel;
  final bool isNewShift;
  final String initialBlockName;
  final String initialVariety;
  final String initialLotSector;
  final double initialDepthMm;
  final String initialScheduleLabel;
  final void Function({
    required String blockName,
    required String grapeVariety,
    required String lotSector,
    required double waterDepthMm,
    required String scheduledTimeLabel,
  })? onSaveNewShiftFull;

  @override
  State<IrrigationShiftModal> createState() => _IrrigationShiftModalState();
}

class _IrrigationShiftModalState extends State<IrrigationShiftModal> {
  String _selectedDuration = '45 min';
  late double _selectedDepthMm;
  late final TextEditingController _blockController;
  late final TextEditingController _varietyController;
  late final TextEditingController _sectorController;
  late final TextEditingController _depthController;
  late final TextEditingController _scheduleController;

  @override
  void initState() {
    super.initState();
    _selectedDepthMm = widget.initialDepthMm;
    _blockController = TextEditingController(text: widget.initialBlockName);
    _varietyController = TextEditingController(text: widget.initialVariety);
    _sectorController = TextEditingController(text: widget.initialLotSector);
    _depthController = TextEditingController(
      text: widget.initialDepthMm.toStringAsFixed(1),
    );
    _scheduleController = TextEditingController(
      text: widget.initialScheduleLabel,
    );
  }

  @override
  void dispose() {
    _blockController.dispose();
    _varietyController.dispose();
    _sectorController.dispose();
    _depthController.dispose();
    _scheduleController.dispose();
    super.dispose();
  }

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
          const SizedBox(height: 12.0),
          if (widget.isNewShift) ...[
            TextField(
              controller: _blockController,
              decoration: const InputDecoration(
                labelText: 'Nombre de Zona / Cuartel',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10.0),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _varietyController,
                    decoration: const InputDecoration(
                      labelText: 'Variedad / Cepa',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: TextField(
                    controller: _sectorController,
                    decoration: const InputDecoration(
                      labelText: 'Lote / Sector',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
          ],
          const Text(
            'Duración / Lámina rápida',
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
                        _depthController.text = mm.toStringAsFixed(1);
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
          const SizedBox(height: 10.0),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _depthController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Lámina (mm)',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    final parsed = double.tryParse(val.replaceAll(',', '.'));
                    if (parsed != null && parsed > 0) {
                      _selectedDepthMm = parsed;
                    }
                  },
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: TextField(
                  controller: _scheduleController,
                  decoration: const InputDecoration(
                    labelText: 'Programación',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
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
                  onPressed: () {
                    final parsedMm =
                        double.tryParse(
                          _depthController.text.replaceAll(',', '.'),
                        ) ??
                        _selectedDepthMm;
                    final sched = _scheduleController.text.trim().isEmpty
                        ? 'Hoy 18:30'
                        : _scheduleController.text.trim();

                    if (widget.isNewShift &&
                        widget.onSaveNewShiftFull != null) {
                      widget.onSaveNewShiftFull!(
                        blockName: _blockController.text.trim().isEmpty
                            ? 'Cuartel Oeste'
                            : _blockController.text.trim(),
                        grapeVariety: _varietyController.text.trim().isEmpty
                            ? 'Syrah'
                            : _varietyController.text.trim(),
                        lotSector: _sectorController.text.trim().isEmpty
                            ? 'Lote 1 · Goteo'
                            : _sectorController.text.trim(),
                        waterDepthMm: parsedMm,
                        scheduledTimeLabel: sched,
                      );
                    } else {
                      widget.onSave(parsedMm, sched);
                    }
                  },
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
