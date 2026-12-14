import 'package:flutter/animation.dart' show Cubic;

/// Spacing scale, in logical pixels. Use these instead of raw numbers
/// so spacing stays consistent across the app.
abstract final class HBSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Corner radius scale. Generous rounding is part of the "soft clinical"
/// visual direction — nothing in the app should feel sharp-edged.
abstract final class HBRadius {
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

/// Elevation scale (shadow depth). Shadows are soft and tinted rather
/// than default Material grey — see [HBShadows].
abstract final class HBElevation {
  static const double flat = 0;
  static const double card = 0;
  static const double raised = 2;
  static const double overlay = 8;
}

/// Motion durations/curves, kept consistent so the whole app feels like
/// one considered piece of motion design rather than ad-hoc animations.
abstract final class HBMotion {
  static const Duration instant = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 480);
  static const Duration splash = Duration(milliseconds: 1400);

  static const curve = Cubic(0.22, 1, 0.36, 1); // "ease-out-expo"-ish
  static const curveIn = Cubic(0.64, 0, 0.78, 0);
}
