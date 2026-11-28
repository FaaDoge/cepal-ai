import 'package:flutter/material.dart';
import '../../controllers/irrigation/irrigation_control_controller.dart';
import '../theme/cepal_theme_tokens.dart';
import 'irrigation_overview_panel_widget.dart';
import 'irrigation_shift_modals.dart';
import 'parcel_irrigation_card_widget.dart';

/// Pantalla principal de Registro y Control de Turnos de Riego por Parcelas (HU-07 / SPEC-007).
class IrrigationControlScreen extends StatefulWidget {
  const IrrigationControlScreen({
    super.key,
    required this.controller,
    this.hoy = '2026-11-28T12:00:00-04:00',
  });

  final IrrigationControlController controller;
  final String hoy;

  @override
  State<IrrigationControlScreen> createState() =>
      _IrrigationControlScreenState();
}

class _IrrigationControlScreenState extends State<IrrigationControlScreen> {
  String? _activeModalTitle;
  String? _configuringParcelId;

  void _openNewShiftModal() {
    setState(() {
      _activeModalTitle = 'Nuevo Turno de Riego';
      _configuringParcelId = null;
    });
  }

  void _openConfigModal(String parcelId, String blockName) {
    setState(() {
      _activeModalTitle = 'Configurar: $blockName';
      _configuringParcelId = parcelId;
    });
  }

  void _closeModal() {
    setState(() {
      _activeModalTitle = null;
      _configuringParcelId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final parcels = widget.controller.parcels;
        final overview = widget.controller.overview;
        final feedback = widget.controller.lastSyncFeedback;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              if (feedback != null && feedback.isNotEmpty) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 10.0,
                  ),
                  decoration: BoxDecoration(
                    color: CepalThemeTokens.lime.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(color: CepalThemeTokens.limeHover),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.cloud_done_rounded,
                        size: 18.0,
                        color: CepalThemeTokens.onLimeText,
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Text(
                          feedback,
                          style: const TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: CepalThemeTokens.onLimeText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              IrrigationOverviewPanelWidget(
                overview: overview,
                onTapNewShift: _openNewShiftModal,
              ),
              if (_activeModalTitle != null) ...[
                const SizedBox(height: 14.0),
                IrrigationShiftModal(
                  title: _activeModalTitle!,
                  isNewShift: _configuringParcelId == null,
                  onCancel: _closeModal,
                  onSave: (depthMm, scheduleLabel) {
                    if (_configuringParcelId != null) {
                      widget.controller.configureParcel(
                        parcelId: _configuringParcelId!,
                        waterDepthMm: depthMm,
                        nextExecutionLabel: scheduleLabel,
                        hoy: widget.hoy,
                      );
                    }
                    _closeModal();
                  },
                  onSaveNewShiftFull: ({
                    required blockName,
                    required grapeVariety,
                    required lotSector,
                    required waterDepthMm,
                    required scheduledTimeLabel,
                  }) {
                    widget.controller.registerNewShift(
                      blockName: blockName,
                      grapeVariety: grapeVariety,
                      lotSector: lotSector,
                      waterDepthMm: waterDepthMm,
                      nextExecutionLabel: scheduledTimeLabel,
                      hoy: widget.hoy,
                    );
                    _closeModal();
                  },
                ),
              ],
              const SizedBox(height: 16.0),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Zonas de los Parrales',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w700,
                        color: CepalThemeTokens.onSurfaceLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: CepalThemeTokens.surfaceSunkenLight,
                      borderRadius: CepalThemeTokens.pillRadius,
                      border: Border.all(
                        color: CepalThemeTokens.outlineSubtleLight,
                      ),
                    ),
                    child: Text(
                      '${parcels.length} sectores',
                      style: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: CepalThemeTokens.onSurfaceSecondaryLight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              if (parcels.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 32.0,
                  ),
                  decoration: BoxDecoration(
                    color: CepalThemeTokens.surfaceLight,
                    borderRadius: BorderRadius.circular(24.0),
                    border: Border.all(
                      color: CepalThemeTokens.outlineSubtleLight,
                    ),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.water_drop_outlined,
                        size: 44.0,
                        color: CepalThemeTokens.berry,
                      ),
                      SizedBox(height: 12.0),
                      Text(
                        'Sin turnos de riego registrados',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                          color: CepalThemeTokens.onSurfaceLight,
                        ),
                      ),
                      SizedBox(height: 6.0),
                      Text(
                        'Toque el botón "Nuevo Turno" arriba para registrar su primera parcela y programar el riego.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: CepalThemeTokens.onSurfaceSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ...parcels.map((parcel) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ParcelIrrigationCardWidget(
                    parcel: parcel,
                    onToggleStatus: () => widget.controller
                        .toggleParcelShift(parcel.parcelId, widget.hoy),
                    onConfigure: () =>
                        _openConfigModal(parcel.parcelId, parcel.blockName),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
