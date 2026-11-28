import 'package:flutter/material.dart';
import '../../domain/brixy_chat/brixy_chat_message.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';
import 'brixy_action_card_widget.dart';

/// Burbuja de conversación diferenciada (Usuario en Berry #902C4E a la derecha;
/// Brixy IA en blanco a la izquierda con tarjetas de acción) fiel a Stitch (HU-06).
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
                  iconKey: 'lucide_grape_vector',
                  color: CepalThemeTokens.onLimeText,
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
            Text(
              message.text,
              style: const TextStyle(
                fontSize: 13.5,
                color: CepalThemeTokens.onSurfaceLight,
              ),
            ),
            if (message.actionCards.isNotEmpty) ...[
              const SizedBox(height: 12.0),
              ...message.actionCards.map((card) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: BrixyActionCardWidget(card: card),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}
