import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_ai_assistant_repository.dart';
import '../domain/ai_assistant_repository.dart';
import '../domain/chat_models.dart';

/// Swap this single provider for a real backend-backed repository once
/// the AI service exists — nothing else in the app should need to change.
final aiAssistantRepositoryProvider = Provider<AiAssistantRepository>((ref) {
  return MockAiAssistantRepository();
});

/// The suggested-question chips shown above the chat input.
const List<String> aiSuggestedQuestions = [
  'Explain my last lab report',
  'What does elevated blood pressure mean?',
  'Help me prepare questions for my doctor',
  'Summarize my medical history',
  'What preventive screenings do I need?',
];

class ChatState {
  const ChatState({required this.messages, this.isSending = false});

  final List<ChatMessage> messages;
  final bool isSending;

  ChatState copyWith({List<ChatMessage>? messages, bool? isSending}) {
    return ChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
    );
  }
}

/// Holds the in-memory chat transcript and drives sending messages.
class ChatController extends Notifier<ChatState> {
  int _idCounter = 0;

  @override
  ChatState build() => ChatState(
    messages: [
      ChatMessage(
        id: 'ai-welcome',
        sender: ChatSender.assistant,
        text:
            "Hi, I'm your Health Buxus AI Assistant. I can explain medical "
            "terms, help you prepare for a doctor's visit, and answer general "
            "wellness questions. I don't diagnose conditions or change "
            'medications, and for anything urgent, please contact a doctor or '
            'emergency services directly.',
        timestamp: DateTime.now(),
        isAiGenerated: true,
      ),
    ],
  );

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isSending) return;

    _idCounter++;
    final userMessage = ChatMessage(
      id: 'user-$_idCounter',
      sender: ChatSender.user,
      text: trimmed,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isSending: true,
    );

    final repo = ref.read(aiAssistantRepositoryProvider);
    final response = await repo.sendMessage(trimmed, history: state.messages);

    state = state.copyWith(
      messages: [...state.messages, response.message],
      isSending: false,
    );
  }
}

final chatControllerProvider = NotifierProvider<ChatController, ChatState>(
  ChatController.new,
);
