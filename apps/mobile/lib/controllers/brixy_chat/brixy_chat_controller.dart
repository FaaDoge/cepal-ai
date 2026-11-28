import 'package:flutter/foundation.dart';
import '../../data/remote/cepal_cloud_connector.dart';
import '../../domain/brixy_chat/brixy_chat_message.dart';
import '../../domain/brixy_chat/brixy_chat_repository.dart';
import '../../domain/brixy_chat/brixy_pure_logic.dart';
import '../../domain/dictamen/foliar_dictamen_report.dart';

class BrixyChatController extends ChangeNotifier {
  BrixyChatController({
    required BrixyChatRepository repository,
    bool initialIsOnline = true,
    String initialHoy = '2026-11-28T12:00:00-04:00',
  }) : _repository = repository,
       _isOnline = initialIsOnline,
       _hoy = initialHoy,
       _messages = CepalCloudConnector.instance.isEnabled
           ? <BrixyChatMessage>[
               BrixyChatMessage(
                 messageId: 'MSG-WELCOME-LIVE',
                 sender: 'brixy_assistant',
                 text:
                     '¡Hola! Soy Brixy, tu asesor de campo. ¿En qué te ayudo hoy con tus plantas, tratamientos o el riego de tu viñedo?',
                 timestampIso: initialHoy,
                 isOfflineGenerated: false,
               ),
             ]
           : List<BrixyChatMessage>.from(
               repository.getInitialConversation(),
             );

  final BrixyChatRepository _repository;
  final List<BrixyChatMessage> _messages;
  bool _isOnline;
  String _hoy;
  BrixyConsultationContext? _activeDictamenContext;

  List<BrixyChatMessage> get messages => List.unmodifiable(_messages);
  bool get isOnline => _isOnline;
  BrixyConsultationContext? get activeDictamenContext => _activeDictamenContext;
  List<QuickSuggestionChip> get quickSuggestions =>
      BrixyPureLogic.defaultQuickSuggestions;

  Map<String, dynamic> get headerStatus =>
      BrixyPureLogic.resolveBrixyHeaderStatus(
        isNetworkAvailable: _isOnline,
        engineVersion: CepalCloudConnector.instance.isEnabled
            ? 'Asesor Agrícola'
            : 'Agro v2.4',
        hoy: _hoy,
      );

  void setOnlineMode(bool online, String hoy) {
    _hoy = hoy;
    _isOnline = online;
    notifyListeners();
  }

  void sendUserMessage(String rawText, String hoy) {
    final text = rawText.trim();
    if (text.isEmpty) return;
    _hoy = hoy;

    final userMessage = BrixyChatMessage(
      messageId: 'USR-${_messages.length + 1}',
      sender: 'viticultor_user',
      text: text,
      timestampIso: hoy,
      isOfflineGenerated: !_isOnline,
      attachedDictamenContext: _activeDictamenContext,
    );
    _messages.add(userMessage);

    // En modo dispositivo real (Cloud Run activo), mostrar "Brixy está pensando..." y consultar al motor IA real
    if (_isOnline && CepalCloudConnector.instance.isEnabled) {
      final loadingReply = BrixyChatMessage(
        messageId: 'BRX-LIVE-${_messages.length + 1}',
        sender: 'brixy_assistant',
        text: 'Brixy está pensando...',
        timestampIso: hoy,
        isOfflineGenerated: false,
        attachedDictamenContext: _activeDictamenContext,
      );
      _messages.add(loadingReply);
      final replyIndex = _messages.length - 1;
      notifyListeners();

      final capturedContext = _activeDictamenContext;
      CepalCloudConnector.instance
          .askBrixyCloudRun(question: text, context: capturedContext)
          .then((cloudAnswer) {
            if (replyIndex < _messages.length) {
              if (cloudAnswer != null && cloudAnswer.isNotEmpty) {
                _messages[replyIndex] = BrixyChatMessage(
                  messageId: loadingReply.messageId,
                  sender: 'brixy_assistant',
                  text: cloudAnswer,
                  timestampIso: hoy,
                  isOfflineGenerated: false,
                  actionCards: const [],
                  attachedDictamenContext: capturedContext,
                );
              } else {
                final fallback = _repository.generateResponse(
                  queryText: text,
                  context: capturedContext,
                  isOffline: true,
                  hoy: hoy,
                );
                _messages[replyIndex] = fallback;
              }
              notifyListeners();
            }
          });
      return;
    }

    // Modo test de widgets (síncrono determinístico)
    final reply = _repository.generateResponse(
      queryText: text,
      context: _activeDictamenContext,
      isOffline: !_isOnline,
      hoy: hoy,
    );
    _messages.add(reply);
    notifyListeners();
  }

  void receiveDictamenContext(BrixyConsultationContext context, String hoy) {
    _hoy = hoy;
    _activeDictamenContext = context;
    sendUserMessage(context.initialPromptText, hoy);
  }
}
