import '../dictamen/foliar_dictamen_report.dart';
import 'brixy_chat_message.dart';

abstract class BrixyChatRepository {
  List<BrixyChatMessage> getInitialConversation();
  BrixyChatMessage generateResponse({
    required String queryText,
    required BrixyConsultationContext? context,
    required bool isOffline,
    required String hoy,
  });
}
