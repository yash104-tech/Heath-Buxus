/// Who authored a chat message.
enum ChatSender { user, assistant }

/// A single message in the AI Assistant conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isAiGenerated = false,
    this.isUrgent = false,
  });

  final String id;
  final ChatSender sender;
  final String text;
  final DateTime timestamp;

  /// Must be true for every assistant message. Drives the visible
  /// "AI-generated" label on the message bubble — a user must never be
  /// able to mistake a scripted/demo reply for a real clinical answer
  /// or for something a human (e.g. a doctor) said.
  final bool isAiGenerated;

  /// True when the assistant judged the input as describing a
  /// potentially urgent/emergency symptom, so the UI can render the
  /// response with stronger visual emphasis (e.g. a red banner).
  final bool isUrgent;
}

/// Result of sending a message to the assistant.
class AiResponse {
  const AiResponse({required this.message});
  final ChatMessage message;
}
