import 'package:flutter/material.dart';

import '../../app/theme/color_tokens.dart';
import '../../app/theme/spacing_tokens.dart';
import '../../app/theme/typography_tokens.dart';

/// Marks a screen or section as showing demonstration data rather than
/// data from a real backend. Every module currently runs on mock
/// repositories, so this should appear wherever that matters to the
/// person using the app — never silently presented as real.
class HBDemoDataBadge extends StatelessWidget {
  const HBDemoDataBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HBSpacing.sm + 2,
        vertical: HBSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: HBColors.amber500.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(HBRadius.pill),
        border: Border.all(color: HBColors.amber500.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.science_outlined, size: 12, color: HBColors.amber700),
          const SizedBox(width: 4),
          Text(
            'DEMO DATA',
            style: HBTypography.overline.copyWith(color: HBColors.amber700),
          ),
        ],
      ),
    );
  }
}
