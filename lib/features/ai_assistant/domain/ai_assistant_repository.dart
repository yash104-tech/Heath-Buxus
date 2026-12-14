import 'chat_models.dart';

/// Abstract boundary between the chat UI/state and whatever actually
/// answers the user. Until a real backend/LLM service exists, screens
/// are wired against [MockAiAssistantRepository] only — never against an
/// invented "real" AI call. A real implementation would call the Health
/// Buxus AI service (see master prompt §5-M/N) with only user-authorized
/// health records as context.
abstract interface class AiAssistantRepository {
  Future<AiResponse> sendMessage(
    String userMessage, {
    List<ChatMessage> history,
  });
}
