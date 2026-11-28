import 'package:flutter/material.dart';
import '../../domain/brixy_chat/brixy_chat_message.dart';
import '../shell/cepal_vector_icons.dart';
import '../theme/cepal_theme_tokens.dart';

/// Sugerencias rápidas horizontales en Lime (`#D4E990` con texto `#2F3B12`) y barra de entrada
/// pill-rounded con botón de envío circular Berry fiel a `04-brixy-ia.html` de Stitch (HU-06).
class BrixyQuickSuggestionsAndInputBar extends StatefulWidget {
  const BrixyQuickSuggestionsAndInputBar({
    super.key,
    required this.suggestions,
    required this.onTapSuggestion,
    required this.onSendMessage,
  });

  final List<QuickSuggestionChip> suggestions;
  final ValueChanged<String> onTapSuggestion;
  final ValueChanged<String> onSendMessage;

  @override
  State<BrixyQuickSuggestionsAndInputBar> createState() =>
      _BrixyQuickSuggestionsAndInputBarState();
}

class _BrixyQuickSuggestionsAndInputBarState
    extends State<BrixyQuickSuggestionsAndInputBar> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    widget.onSendMessage(text);
    _inputController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Fila de Sugerencias Rápidas Horizontales (Lime #D4E990 con texto #2F3B12)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: widget.suggestions.map((chip) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: SizedBox(
                  height: 40.0,
                  child: ElevatedButton(
                    key: Key('brixy_suggestion_${chip.id}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CepalThemeTokens.lime,
                      foregroundColor: CepalThemeTokens.onLimeText,
                      elevation: 0,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                    onPressed: () => widget.onTapSuggestion(chip.label),
                    child: Text(
                      chip.label,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: CepalThemeTokens.onLimeText,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
        ),
        const SizedBox(height: 10.0),

        // Barra de texto Pill con botón de envío circular Berry
        Container(
          padding: const EdgeInsets.fromLTRB(16.0, 4.0, 6.0, 4.0),
          decoration: BoxDecoration(
            color: CepalThemeTokens.surfaceLight,
            borderRadius: CepalThemeTokens.pillRadius,
            border: Border.all(color: CepalThemeTokens.outlineSubtleLight),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('brixy_chat_text_input'),
                  controller: _inputController,
                  onSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    hintText: 'Escribe tu consulta vitivinícola...',
                    border: InputBorder.none,
                  ),
                ),
              ),
              SizedBox(
                width: 44.0,
                height: 44.0,
                child: Material(
                  color: CepalThemeTokens.berry,
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const Key('brixy_send_message_btn'),
                    customBorder: const CircleBorder(),
                    onTap: _submit,
                    child: const Center(
                      child: CepalVectorIcon(
                        iconKey: 'check',
                        color: Colors.white,
                        size: 18.0,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
