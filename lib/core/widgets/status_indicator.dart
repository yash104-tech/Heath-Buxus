import 'package:flutter/material.dart';

import '../../app/theme/color_tokens.dart';
import '../../app/theme/spacing_tokens.dart';
import '../../app/theme/typography_tokens.dart';

/// Clinical severity levels, used wherever a vital or lab value needs a
/// status color (BP category, SpO2 range, glucose range, etc.).
/// This is purely a visual classification driven by server/local rule
/// data — it must never be presented to the user as a diagnosis.
enum HBStatusLevel { normal, caution, alert }

extension HBStatusLevelColor on HBStatusLevel {
  Color get color => switch (this) {
    HBStatusLevel.normal => HBColors.success,
    HBStatusLevel.caution => HBColors.warning,
    HBStatusLevel.alert => HBColors.danger,
  };

  IconData get icon => switch (this) {
    HBStatusLevel.normal => Icons.check_circle_rounded,
    HBStatusLevel.caution => Icons.warning_rounded,
    HBStatusLevel.alert => Icons.error_rounded,
  };
}

/// A small pill showing a label with a semantic status color and icon.
/// Example: "Elevated" in amber next to a blood pressure reading.
class HBStatusChip extends StatelessWidget {
  const HBStatusChip({super.key, required this.label, required this.level, this.compact = false});

  final String label;
  final HBStatusLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = level.color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? HBSpacing.sm : HBSpacing.sm + 2,
        vertical: HBSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(HBRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(level.icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: HBTypography.labelMedium.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
