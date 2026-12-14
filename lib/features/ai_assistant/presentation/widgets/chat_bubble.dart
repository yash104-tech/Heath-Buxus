import 'package:flutter/material.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../app/theme/typography_tokens.dart';
import '../../domain/chat_models.dart';

/// A single chat bubble. Assistant bubbles always carry a visible
/// "AI-generated" label — this must never be removed or hidden, so a
/// user can never mistake a scripted reply for a real clinical answer.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == ChatSender.user;
    final theme = Theme.of(context);

    final bubbleColor = isUser
        ? HBColors.primary
        : (message.isUrgent
              ? HBColors.danger.withValues(alpha: 0.08)
              : HBColors.surface);
    final textColor = isUser ? HBColors.neutral0 : HBColors.textPrimary;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: HBSpacing.xs),
        padding: const EdgeInsets.all(HBSpacing.md),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(HBRadius.md),
          border: !isUser
              ? Border.all(
                  color: message.isUrgent
                      ? HBColors.danger
                      : HBColors.surfaceBorder,
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.isAiGenerated) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    message.isUrgent
                        ? Icons.warning_amber_rounded
                        : Icons.smart_toy_outlined,
                    size: 14,
                    color: message.isUrgent
                        ? HBColors.danger
                        : HBColors.textSecondary,
                  ),
                  const SizedBox(width: HBSpacing.xs),
                  Text(
                    message.isUrgent
                        ? 'AI-GENERATED • SEEK CARE NOW'
                        : 'AI-GENERATED',
                    style: HBTypography.labelMedium.copyWith(
                      color: message.isUrgent
                          ? HBColors.danger
                          : HBColors.textSecondary,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HBSpacing.xs),
            ],
            Text(
              message.text,
              style: theme.textTheme.bodyLarge?.copyWith(color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}
