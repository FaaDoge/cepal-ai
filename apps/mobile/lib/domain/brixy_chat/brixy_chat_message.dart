import '../dictamen/foliar_dictamen_report.dart';
import 'brixy_action_card.dart';

/// Mensaje de conversación y sugerencia rápida de Brixy IA (HU-06).
class QuickSuggestionChip {
  const QuickSuggestionChip({
    required this.id,
    required this.label,
    required this.vectorIconKey,
  });

  final String id;
  final String label;
  final String vectorIconKey;
}

class BrixyChatMessage {
  const BrixyChatMessage({
    required this.messageId,
    required this.sender,
    required this.text,
    required this.timestampIso,
    required this.isOfflineGenerated,
    this.attachedDictamenContext,
    this.actionCards = const [],
  });

  final String messageId;
  final String sender; // 'viticultor_user' | 'brixy_assistant'
  final String text;
  final String timestampIso;
  final bool isOfflineGenerated;
  final BrixyConsultationContext? attachedDictamenContext;
  final List<BrixyActionCard> actionCards;

  bool get isUser => sender == 'viticultor_user';
}
