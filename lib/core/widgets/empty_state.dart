import 'package:flutter/material.dart';

import '../../app/theme/spacing_tokens.dart';

/// Standard empty state for any list screen (no records yet, no results
/// for a filter, etc.). Use this instead of a bare "No data" Text so
/// empty states look consistent across all modules. Animates in with a
/// soft pop + fade so an empty list never feels like a dead end.
class HBEmptyState extends StatefulWidget {
  const HBEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<HBEmptyState> createState() => _HBEmptyStateState();
}

class _HBEmptyStateState extends State<HBEmptyState> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: HBMotion.normal)..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(HBSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: scale,
              child: FadeTransition(
                opacity: _controller,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary.withValues(alpha: 0.10),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 38,
                    color: theme.colorScheme.primary.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ),
            const SizedBox(height: HBSpacing.lg),
            Text(
              widget.title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (widget.message != null) ...[
              const SizedBox(height: HBSpacing.sm),
              Text(
                widget.message!,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (widget.actionLabel != null && widget.onAction != null) ...[
              const SizedBox(height: HBSpacing.lg),
              FilledButton.icon(
                onPressed: widget.onAction,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(widget.actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
