import 'package:flutter/material.dart';
import '../../domain/brixy_chat/brixy_chat_message.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';
import 'brixy_action_card_widget.dart';

/// Burbuja de conversación de Brixy IA con indicador animado cuando "Brixy está pensando...".
class BrixyMessageBubbleWidget extends StatelessWidget {
  const BrixyMessageBubbleWidget({
    super.key,
    required this.message,
  });

  final BrixyChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 310.0),
          padding: const EdgeInsets.all(14.0),
          decoration: const BoxDecoration(
            color: CepalThemeTokens.berry,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18.0),
              topRight: Radius.circular(4.0),
              bottomLeft: Radius.circular(18.0),
              bottomRight: Radius.circular(18.0),
            ),
          ),
          child: Text(
            message.text,
            style: const TextStyle(
              fontSize: 13.5,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    final isThinking = message.text == 'Brixy está pensando...';

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: CepalThemeTokens.surfaceLight,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4.0),
            topRight: Radius.circular(18.0),
            bottomLeft: Radius.circular(18.0),
            bottomRight: Radius.circular(18.0),
          ),
          border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                CepalVectorIcon(
                  iconKey: 'lucide_bot_vector',
                  color: CepalThemeTokens.berry,
                  size: 16.0,
                ),
                SizedBox(width: 6.0),
                Text(
                  'BRIXY IA',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: CepalThemeTokens.berry,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            if (isThinking)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 15.0,
                    height: 15.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: CepalThemeTokens.berry,
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Text(
                    message.text,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                      color: CepalThemeTokens.onSurfaceSecondaryLight,
                    ),
                  ),
                ],
              )
            else
              Text(
                message.text,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: CepalThemeTokens.onSurfaceLight,
                ),
              ),
            if (message.actionCards.isNotEmpty) ...[
              const SizedBox(height: 12.0),
              ...message.actionCards.map(
                (card) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: BrixyActionCardWidget(card: card),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
