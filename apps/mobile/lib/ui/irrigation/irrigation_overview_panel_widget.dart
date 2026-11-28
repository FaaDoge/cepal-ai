import 'package:flutter/material.dart';
import '../../domain/irrigation/parcel_irrigation_unit.dart';
import '../theme/cepal_theme_tokens.dart';

/// Panel superior de estado general de riego en color Berry (`#902C4E`) con anillo
/// de humedad promedio Lime (`#D4E990`) y botón pill Lime `Nuevo Turno`
/// fiel a `05-control-de-riegos.html` de Stitch (HU-07).
class IrrigationOverviewPanelWidget extends StatelessWidget {
  const IrrigationOverviewPanelWidget({
    super.key,
    required this.overview,
    required this.onTapNewShift,
  });

  final IrrigationOverview overview;
  final VoidCallback onTapNewShift;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: CepalThemeTokens.berry,
        borderRadius: BorderRadius.circular(24.0),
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
                    const Text(
                      'ESTADO GENERAL DE RIEGO',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${overview.activeZonesCount}',
                          key: const Key('irrigation_active_zones_count'),
                          style: const TextStyle(
                            fontSize: 28.0,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Text(
                            'de ${overview.totalZonesCount} zonas activas',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'Humedad promedio del suelo: ${overview.averageSoilMoisturePercent}%',
                      key: const Key('irrigation_avg_moisture_label'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              // Indicador gráfico circular vectorial de humedad promedio del suelo
              SizedBox(
                width: 72.0,
                height: 72.0,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: overview.averageSoilMoisturePercent.clamp(0, 100) /
                          100.0,
                      strokeWidth: 5.5,
                      backgroundColor: Colors.white24,
                      color: CepalThemeTokens.lime,
                    ),
                    Text(
                      '${overview.averageSoilMoisturePercent}%',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          const Divider(height: 1.0, color: Colors.white24),
          const SizedBox(height: 14.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Próximo: ${overview.nextScheduledShiftLabel}',
                key: const Key('irrigation_next_shift_label'),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 40.0,
                child: ElevatedButton(
                  key: const Key('irrigation_new_shift_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CepalThemeTokens.lime,
                    foregroundColor: CepalThemeTokens.onLimeText,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  ),
                  onPressed: onTapNewShift,
                  child: const Text(
                    'Nuevo Turno',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: CepalThemeTokens.onLimeText,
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
