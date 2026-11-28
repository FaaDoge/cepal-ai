import 'package:flutter/material.dart';
import '../../controllers/brixy_chat/brixy_chat_controller.dart';
import 'brixy_message_bubble_widget.dart';
import 'brixy_quick_suggestions_and_input_bar.dart';
import 'brixy_status_header_widget.dart';

/// Pantalla principal del Chat Agronómico con Brixy IA (HU-06 / SPEC-006).
class BrixyChatScreen extends StatelessWidget {
  const BrixyChatScreen({
    super.key,
    required this.controller,
    this.hoy = '2026-11-28T12:00:00-04:00',
  });

  final BrixyChatController controller;
  final String hoy;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final header = controller.headerStatus;
        final messages = controller.messages;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BrixyStatusHeaderWidget(
                  assistantName: header['assistantName'] as String,
                  availabilityLabel: header['availabilityLabel'] as String,
                  engineVersion: header['engineVersion'] as String,
                  isOnline: controller.isOnline,
                ),
                const SizedBox(height: 12.0),
                Expanded(
                  child: ListView.builder(
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: BrixyMessageBubbleWidget(
                          message: messages[index],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8.0),
                BrixyQuickSuggestionsAndInputBar(
                  suggestions: controller.quickSuggestions,
                  onTapSuggestion: (prompt) =>
                      controller.sendUserMessage(prompt, hoy),
                  onSendMessage: (text) =>
                      controller.sendUserMessage(text, hoy),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
