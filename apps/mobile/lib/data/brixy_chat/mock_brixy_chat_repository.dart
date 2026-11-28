import '../../domain/brixy_chat/brixy_action_card.dart';
import '../../domain/brixy_chat/brixy_chat_message.dart';
import '../../domain/brixy_chat/brixy_chat_repository.dart';
import '../../domain/brixy_chat/brixy_pure_logic.dart';
import '../../domain/dictamen/foliar_dictamen_report.dart';

class MockBrixyChatRepository implements BrixyChatRepository {
  @override
  List<BrixyChatMessage> getInitialConversation() {
    return const [
      BrixyChatMessage(
        messageId: 'MSG-INIT-01',
        sender: 'viticultor_user',
        text:
            'Hola Brixy, tras las lluvias de primavera de ayer, ¿qué tratamiento preventivo recomiendas para evitar brotes de Mildiu en la parcela norte?',
        timestampIso: '2026-11-28T09:42:00-04:00',
        isOfflineGenerated: false,
      ),
      BrixyChatMessage(
        messageId: 'MSG-INIT-02',
        sender: 'brixy_assistant',
        text:
            'Tras precipitaciones primaverales superiores a 10 mm, el riesgo de infección primaria por Plasmopara viticola aumenta. Te recomiendo este protocolo preventivo:',
        timestampIso: '2026-11-28T09:42:10-04:00',
        isOfflineGenerated: true,
        actionCards: [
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
        ],
      ),
    ];
  }

  @override
  BrixyChatMessage generateResponse({
    required String queryText,
    required BrixyConsultationContext? context,
    required bool isOffline,
    required String hoy,
  }) {
    return BrixyPureLogic.matchAgronomicProtocolResponse(
      queryText: queryText,
      attachedContext: context,
      isOffline: isOffline,
      hoy: hoy,
    );
  }
}
