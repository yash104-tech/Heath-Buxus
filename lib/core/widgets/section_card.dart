import 'package:flutter/material.dart';

import '../../app/theme/shadow_tokens.dart';
import '../../app/theme/spacing_tokens.dart';

/// Standard card used for a titled block of content on a detail or
/// dashboard screen (e.g. "Clinical Vitals", "Upcoming Appointments").
/// Soft-shadowed, generously rounded, with an optional leading icon
/// avatar and a gentle scale-down on press when tappable.
class HBSectionCard extends StatefulWidget {
  const HBSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.onTap,
    this.icon,
    this.iconColor,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? iconColor;

  @override
  State<HBSectionCard> createState() => _HBSectionCardState();
}

class _HBSectionCardState extends State<HBSectionCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.iconColor ?? theme.colorScheme.primary;

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: HBMotion.instant,
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(HBRadius.lg),
          border: Border.all(color: theme.colorScheme.outline),
          boxShadow: HBShadows.card(),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(HBRadius.lg),
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: _setPressed,
            borderRadius: BorderRadius.circular(HBRadius.lg),
            child: Padding(
              padding: const EdgeInsets.all(HBSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (widget.icon != null) ...[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(HBRadius.sm),
                          ),
                          child: Icon(widget.icon, size: 19, color: color),
                        ),
                        const SizedBox(width: HBSpacing.md),
                      ],
                      Expanded(
                        child: Text(widget.title, style: theme.textTheme.titleMedium),
                      ),
                      if (widget.trailing != null) widget.trailing!,
                    ],
                  ),
                  const SizedBox(height: HBSpacing.md),
                  widget.child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
