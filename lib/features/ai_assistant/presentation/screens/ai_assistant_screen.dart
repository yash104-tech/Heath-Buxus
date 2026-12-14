import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/shadow_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../app/theme/typography_tokens.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../application/ai_assistant_providers.dart';
import '../widgets/chat_bubble.dart';

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send([String? text]) async {
    final toSend = text ?? _inputController.text;
    if (toSend.trim().isEmpty) return;
    _inputController.clear();
    await ref.read(chatControllerProvider.notifier).sendMessage(toSend);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatControllerProvider);
    _scrollToBottom();

    return Scaffold(
      backgroundColor: HBColors.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: HBColors.heroGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.smart_toy_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: HBSpacing.sm),
            const Text('AI Assistant'),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: HBSpacing.lg),
            child: HBDemoDataBadge(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(
                HBSpacing.lg,
                HBSpacing.sm,
                HBSpacing.lg,
                0,
              ),
              padding: const EdgeInsets.all(HBSpacing.md),
              decoration: BoxDecoration(
                color: HBColors.indigo500.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(HBRadius.md),
                border: Border.all(
                  color: HBColors.indigo500.withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: HBColors.indigo500,
                  ),
                  const SizedBox(width: HBSpacing.sm),
                  Expanded(
                    child: Text(
                      "I can explain terms and help you prepare for visits. "
                      "I don't diagnose or change medications. For "
                      'emergencies, contact a doctor or emergency services '
                      'directly.',
                      style: HBTypography.caption.copyWith(
                        color: HBColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: chatState.messages.isEmpty && !chatState.isSending
                  ? _EmptyChatState(onSuggestionTap: _send)
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(HBSpacing.lg),
                      itemCount:
                          chatState.messages.length +
                          (chatState.isSending ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= chatState.messages.length) {
                          return const Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: HBSpacing.xs,
                              ),
                              child: _TypingIndicator(),
                            ),
                          );
                        }
                        return ChatBubble(message: chatState.messages[index]);
                      },
                    ),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: HBSpacing.lg),
                itemCount: aiSuggestedQuestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: HBSpacing.sm),
                itemBuilder: (context, index) {
                  final question = aiSuggestedQuestions[index];
                  return _SuggestionChip(
                    label: question,
                    onTap: chatState.isSending ? null : () => _send(question),
                  );
                },
              ),
            ),
            const SizedBox(height: HBSpacing.sm),
            Container(
              padding: const EdgeInsets.fromLTRB(
                HBSpacing.lg,
                HBSpacing.sm,
                HBSpacing.lg,
                HBSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: HBColors.surface,
                boxShadow: HBShadows.raised(),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.only(bottom: 2),
                    decoration: BoxDecoration(
                      color: HBColors.surfaceAlt,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.mic_none_rounded,
                        color: HBColors.textDisabled,
                      ),
                      tooltip: 'Voice input coming in a future release',
                      onPressed: null,
                    ),
                  ),
                  const SizedBox(width: HBSpacing.sm),
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: HBSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: HBColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(HBRadius.pill),
                      ),
                      alignment: Alignment.center,
                      child: TextField(
                        controller: _inputController,
                        focusNode: _focusNode,
                        minLines: 1,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Ask a question',
                          border: InputBorder.none,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: HBSpacing.sm,
                          ),
                        ),
                        onSubmitted: (_) => _send(),
                        textInputAction: TextInputAction.send,
                      ),
                    ),
                  ),
                  const SizedBox(width: HBSpacing.sm),
                  AnimatedContainer(
                    duration: HBMotion.fast,
                    curve: HBMotion.curve,
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: chatState.isSending
                            ? [HBColors.neutral200, HBColors.neutral200]
                            : HBColors.heroGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                      ),
                      onPressed: chatState.isSending ? null : () => _send(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChatState extends StatelessWidget {
  const _EmptyChatState({required this.onSuggestionTap});

  final void Function(String) onSuggestionTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(HBSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: HBColors.heroGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 36,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: HBSpacing.lg),
            Text(
              'Ask me anything about your health',
              style: HBTypography.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HBSpacing.sm),
            Text(
              'I can explain lab terms, help you prepare questions for a\n'
              'visit, or summarize what a condition means.',
              style: HBTypography.bodyMedium.copyWith(
                color: HBColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HBColors.surface,
      borderRadius: BorderRadius.circular(HBRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(HBRadius.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: HBSpacing.md,
            vertical: HBSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HBRadius.pill),
            border: Border.all(color: HBColors.surfaceBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: HBTypography.labelMedium.copyWith(
              color: onTap == null
                  ? HBColors.textDisabled
                  : HBColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HBSpacing.md,
        vertical: HBSpacing.md,
      ),
      decoration: BoxDecoration(
        color: HBColors.surface,
        borderRadius: BorderRadius.circular(HBRadius.md),
        border: Border.all(color: HBColors.surfaceBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = (_controller.value - (i * 0.2)) % 1.0;
              final bounce = t < 0.5 ? t * 2 : (1 - t) * 2;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Transform.translate(
                  offset: Offset(0, -4 * bounce),
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: HBColors.textSecondary.withValues(
                        alpha: 0.4 + (0.6 * bounce),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
