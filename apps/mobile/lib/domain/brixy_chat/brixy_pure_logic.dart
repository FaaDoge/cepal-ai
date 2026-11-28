import '../dictamen/foliar_dictamen_report.dart';
import 'brixy_action_card.dart';
import 'brixy_chat_message.dart';

/// Funciones puras del Chat Agronómico con Brixy IA con "hoy" como parámetro explícito (SPEC-006).
class BrixyPureLogic {
  const BrixyPureLogic._();

  static const List<QuickSuggestionChip> defaultQuickSuggestions = [
    QuickSuggestionChip(
      id: 'sug_oidio',
      label: 'Dosis azufre Oídio',
      vectorIconKey: 'lucide_flask_vector',
    ),
    QuickSuggestionChip(
      id: 'sug_envero',
      label: 'Riego en envero',
      vectorIconKey: 'lucide_droplet_vector',
    ),
    QuickSuggestionChip(
      id: 'sug_botrytis',
      label: 'Control Botrytis',
      vectorIconKey: 'lucide_shield_vector',
    ),
  ];

  static Map<String, dynamic> resolveBrixyHeaderStatus({
    required bool isNetworkAvailable,
    required String engineVersion,
    required String hoy,
  }) {
    return {
      'assistantName': 'Brixy IA',
      'availabilityLabel': isNetworkAvailable
          ? 'En línea · Asistente Vitivinícola'
          : 'Sin conexión · Protocolos Locales Activos',
      'availabilityMode': isNetworkAvailable ? 'online' : 'offline_local',
      'engineVersion': engineVersion,
      'evaluatedAtIso': hoy,
    };
  }

  static BrixyChatMessage matchAgronomicProtocolResponse({
    required String queryText,
    required BrixyConsultationContext? attachedContext,
    required bool isOffline,
    required String hoy,
  }) {
    final q = queryText.toLowerCase();

    var responseText =
        'Tras precipitaciones primaverales superiores a 10 mm, el riesgo de infección primaria por Plasmopara viticola aumenta. Te recomiendo este protocolo preventivo:';
    var cards = const <BrixyActionCard>[
      BrixyActionCard(
        category: 'preventive_application',
        title: 'Aplicación preventiva cúprica',
        recommendation:
            'Aplica hidróxido de cobre o caldo bordelés en cuanto el terreno permita el paso, cubriendo el envés foliar tras el lavado por lluvia.',
        vectorIconKey: 'spray_shield_vector',
      ),
      BrixyActionCard(
        category: 'canopy_management',
        title: 'Manejo de vegetación',
        recommendation:
            'Realiza un deshojado ligero en la zona basal y evita exceso de vigor para acelerar el secado de los pámpanos.',
        vectorIconKey: 'vine_canopy_scissors_vector',
      ),
      BrixyActionCard(
        category: 'field_monitoring',
        title: 'Monitoreo de humedad',
        recommendation:
            'Vigila horas de humectación foliar (> 4 h) y temperaturas nocturnas superiores a 12 °C en las próximas 48 horas.',
        vectorIconKey: 'magnifying_leaf_vector',
      ),
    ];

    if (q.contains('oídio') || q.contains('oidio') || q.contains('azufre')) {
      responseText =
          'Para Oídio (Uncinula necator), aplica azufre micronizado mojable al 80% en dosis de 2 a 3 kg/ha con temperaturas entre 18 °C y 28 °C, evitando horas de máxima insolación.';
      cards = const <BrixyActionCard>[
        BrixyActionCard(
          category: 'preventive_application',
          title: 'Aplicación preventiva de azufre',
          recommendation:
              'Azufre mojable 80% WG (200-300 g/hL) temprano en la mañana con temperatura menor a 28 °C.',
          vectorIconKey: 'spray_shield_vector',
        ),
        BrixyActionCard(
          category: 'canopy_management',
          title: 'Manejo de vegetación',
          recommendation:
              'Abrir ventanas de luz y aireación hacia los racimos mediante desbrotado interior.',
          vectorIconKey: 'vine_canopy_scissors_vector',
        ),
        BrixyActionCard(
          category: 'field_monitoring',
          title: 'Monitoreo en pre-envero',
          recommendation:
              'Inspeccionar haz y envés en 20 hojas por cuartel cada 7 días.',
          vectorIconKey: 'magnifying_leaf_vector',
        ),
      ];
    } else if (q.contains('envero') || q.contains('riego')) {
      responseText =
          'Durante el envero conviene aplicar un déficit hídrico controlado (30-40% de ETo) para frenar el crecimiento vegetativo y favorecer la concentración de azúcares y polifenoles.';
    } else if (q.contains('botrytis')) {
      responseText =
          'Para prevenir Botrytis cinerea, prioriza el deshojado en la cara norte del racimo, evita heridas por polilla del racimo y aplica un antibotrítico específico al cierre de racimo.';
    }

    return BrixyChatMessage(
      messageId: 'MSG-${hoy.hashCode}',
      sender: 'brixy_assistant',
      text: responseText,
      timestampIso: hoy,
      isOfflineGenerated: isOffline,
      attachedDictamenContext: attachedContext,
      actionCards: cards,
    );
  }
}
