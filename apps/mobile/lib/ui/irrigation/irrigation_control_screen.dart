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

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              IrrigationOverviewPanelWidget(
                overview: overview,
                onTapNewShift: _openNewShiftModal,
              ),
              if (_activeModalTitle != null) ...[
                const SizedBox(height: 14.0),
                IrrigationShiftModal(
                  title: _activeModalTitle!,
                  onCancel: _closeModal,
                  onSave: (depthMm, scheduleLabel) {
                    if (_configuringParcelId != null) {
                      widget.controller.configureParcel(
                        parcelId: _configuringParcelId!,
                        waterDepthMm: depthMm,
                        nextExecutionLabel: scheduleLabel,
                        hoy: widget.hoy,
                      );
                    } else {
                      widget.controller.registerNewShift(
                        blockName: 'Cuartel Oeste',
                        grapeVariety: 'Syrah',
                        lotSector: 'Sector D · Goteo',
                        waterDepthMm: depthMm,
                        nextExecutionLabel: scheduleLabel,
                        hoy: widget.hoy,
                      );
                    }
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
