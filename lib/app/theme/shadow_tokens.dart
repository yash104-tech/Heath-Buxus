import 'package:flutter/material.dart';

import 'color_tokens.dart';

/// Soft, tinted shadows used instead of Material's default grey
/// elevation shadows — part of the "clean, modern, polished" direction.
abstract final class HBShadows {
  static List<BoxShadow> card({Color tint = HBColors.neutral900}) => [
        BoxShadow(
          color: tint.withValues(alpha: 0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: tint.withValues(alpha: 0.03),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> raised({Color tint = HBColors.neutral900}) => [
        BoxShadow(
          color: tint.withValues(alpha: 0.10),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> glow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.35),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}
