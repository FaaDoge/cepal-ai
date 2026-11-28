import 'package:flutter/material.dart';
import '../../domain/irrigation/parcel_irrigation_unit.dart';
import '../theme/cepal_theme_tokens.dart';

/// Tarjeta por zona y parcela de riego con métricas (`Humedad`, `Lámina`, `Próximo`)
/// y controles pill-rounded (`Iniciar / Pausar`, `Configurar`)
/// fiel a `05-control-de-riegos.html` de Stitch (HU-07).
class ParcelIrrigationCardWidget extends StatelessWidget {
  const ParcelIrrigationCardWidget({
    super.key,
    required this.parcel,
    required this.onToggleStatus,
    required this.onConfigure,
  });

  final ParcelIrrigationUnit parcel;
  final VoidCallback onToggleStatus;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    final isActive = parcel.status == 'activo';
    final isScheduled = parcel.status == 'programado';

    final badgeBg = isActive
        ? CepalThemeTokens.lime
        : isScheduled
            ? CepalThemeTokens.warningBg
            : CepalThemeTokens.surfaceSunkenLight;
    final badgeFg = isActive
        ? CepalThemeTokens.onLimeText
        : isScheduled
            ? CepalThemeTokens.warningText
            : CepalThemeTokens.onSurfaceSecondaryLight;

    return Container(
      key: Key('irrigation_card_${parcel.parcelId}'),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.surfaceLight,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      parcel.headerTitle,
                      style: const TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: CepalThemeTokens.onSurfaceLight,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      parcel.lotSector,
                      style: const TextStyle(
                        fontSize: 12.0,
                        color: CepalThemeTokens.onSurfaceTertiaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 5.0,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: CepalThemeTokens.pillRadius,
                ),
                child: Text(
                  parcel.statusBadgeLabel,
                  key: Key('irrigation_status_badge_${parcel.parcelId}'),
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w700,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14.0),

          // Grilla de 3 métricas: Humedad | Lámina | Próximo
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Humedad',
                  value: '${parcel.soilMoisturePercent}%',
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: _MetricTile(
                  label: 'Lámina',
                  value: '${parcel.waterDepthMm.toStringAsFixed(1)} mm',
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: _MetricTile(
                  label: 'Próximo',
                  value: parcel.nextExecutionLabel,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14.0),

          // Controles por lote: Iniciar / Pausar y Configurar
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44.0,
                  child: ElevatedButton(
                    key: Key('irrigation_toggle_btn_${parcel.parcelId}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CepalThemeTokens.berry,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: onToggleStatus,
                    child: const Text(
                      'Iniciar / Pausar',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10.0),
              SizedBox(
                height: 44.0,
                child: OutlinedButton(
                  key: Key('irrigation_config_btn_${parcel.parcelId}'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: CepalThemeTokens.surfaceLight,
                    foregroundColor: CepalThemeTokens.onSurfaceLight,
                    side: const BorderSide(
                      color: CepalThemeTokens.outlineSubtleLight,
                    ),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  ),
                  onPressed: onConfigure,
                  child: const Text(
                    'Configurar',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.surfaceSunkenLight,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.0,
              fontWeight: FontWeight.w500,
              color: CepalThemeTokens.onSurfaceTertiaryLight,
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: CepalThemeTokens.onSurfaceLight,
            ),
          ),
        ],
      ),
    );
  }
}
