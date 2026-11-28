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
        isOfflineGenerated: false,
        actionCards: [
          BrixyActionCard(
            category: 'preventive_application',
            title: 'Aplicación preventiva cúprica',
            recommendation:
                'Aplica Ridomil Gold MZ 68 WG (50 g por mochila de 20L) o Cupravit cubriendo el envés foliar tras el lavado por lluvia.',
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
                'Disponible en casas agropecuarias del Mercado Campesino de Tarija (Av. Panamericana), Agripac, Mainter, Ciagro y Uriondo.',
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
