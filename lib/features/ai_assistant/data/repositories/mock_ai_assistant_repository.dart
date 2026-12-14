import 'dart:math';

import '../../domain/ai_assistant_repository.dart';
import '../../domain/chat_models.dart';

/// [DEMO DATA] Scripted, keyword-matched responses — not a real AI model.
/// Every reply returned here must satisfy three hard rules, checked by a
/// human reviewer for every string added to this file:
///   1. Never claims to diagnose a disease.
///   2. Never invents lab values, report findings, or medical history —
///      it only speaks in general/educational terms.
///   3. Never recommends starting, stopping, or changing a medication or
///      dose; it always defers that to the user's doctor.
/// Input that sounds like it describes an emergency is escalated to
/// urgent, real-world care rather than answered conversationally.
class MockAiAssistantRepository implements AiAssistantRepository {
  final _random = Random();

  static const _emergencyKeywords = [
    'chest pain',
    "can't breathe",
    'cant breathe',
    'severe bleeding',
    'suicidal',
    'suicide',
    'unconscious',
    'stroke',
    'heart attack',
    'severe pain',
  ];

  @override
  Future<AiResponse> sendMessage(
    String userMessage, {
    List<ChatMessage> history = const [],
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final lower = userMessage.toLowerCase();
    final isEmergency = _emergencyKeywords.any(lower.contains);

    final String text;
    if (isEmergency) {
      text =
          "What you're describing could be serious. Please contact emergency "
          'services or go to the nearest emergency room right now — this is not '
          "something I can assess safely in chat. If you're not in immediate "
          'danger but are worried, please call your doctor as soon as possible.';
    } else if (lower.contains('blood pressure') || lower.contains('bp')) {
      text =
          'Blood pressure is usually described as two numbers — systolic over '
          'diastolic. In general, readings consistently at or above 130/80 mmHg are '
          'considered elevated, and your doctor may use a few more readings over time '
          'before describing a longer-term pattern. I can\'t tell you what your own '
          'numbers mean clinically — your doctor is the right person to interpret '
          'them alongside your history.';
    } else if (lower.contains('report') ||
        lower.contains('summary') ||
        lower.contains('summarize')) {
      text =
          'I can help you organize and explain terms in a report once you\'ve '
          "shared one with Health Buxus, but I don't have access to any specific "
          "report right now in this demo. In general, a lab report lists a measured "
          'value next to a reference range — a value outside that range doesn\'t by '
          'itself mean something is wrong; your doctor interprets it together with '
          'your symptoms and history.';
    } else if (lower.contains('medication') ||
        lower.contains('medicine') ||
        lower.contains('dose') ||
        lower.contains('dosage')) {
      text =
          'I can explain what a medication is generally used for or what a term '
          "on a prescription means, but I can't recommend starting, stopping, or "
          "changing a dose — please check with your doctor or pharmacist before "
          'making any change to a medication.';
    } else if (lower.contains('doctor') &&
        (lower.contains('question') ||
            lower.contains('prepare') ||
            lower.contains('visit'))) {
      text =
          'Good questions to bring to a doctor visit often include: when did the '
          'symptom start, how often does it happen, does anything make it better or '
          'worse, and have you noticed any pattern (time of day, after meals, with '
          'activity)? Writing these down beforehand usually makes the visit more '
          'useful for both of you.';
    } else if (lower.contains('history') || lower.contains('my health')) {
      text =
          "I can summarize your medical history once it's recorded in Health "
          "Buxus and you've authorized me to use it. In this demo there isn't a "
          'connected record yet, so I don\'t have anything specific to summarize.';
    } else if (lower.contains('vaccin') ||
        lower.contains('screening') ||
        lower.contains('checkup') ||
        lower.contains('preventive')) {
      text =
          'Preventive care recommendations (screenings, vaccines, routine '
          'checkups) are usually based on your age, sex, family history, and '
          'lifestyle. Health Buxus\'s Preventive Care section has general, '
          'educational guidance — but a clinician should confirm what applies to '
          'you specifically.';
    } else {
      text =
          "I'm a demo assistant for Health Buxus, so my answers here are "
          "scripted rather than generated from your real records. I can explain "
          'medical terms in simple language, help you prepare for a doctor visit, '
          "or walk through general wellness topics — what would help?";
    }

    return AiResponse(
      message: ChatMessage(
        id: 'ai-${_random.nextInt(1 << 31)}',
        sender: ChatSender.assistant,
        text: text,
        timestamp: DateTime.now(),
        isAiGenerated: true,
        isUrgent: isEmergency,
      ),
    );
  }
}
