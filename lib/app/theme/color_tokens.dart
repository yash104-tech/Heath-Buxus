import 'package:flutter/material.dart';

/// Primitive and semantic color tokens for Health Buxus.
///
/// Palette direction: "Vitality" — a deep clinical teal paired with a warm
/// coral accent (the pulse of a heartbeat), on a soft, almost-white
/// background so content (charts, status chips, photos) stays the visual
/// focus. Primitives are the raw ramp; semantic tokens are what screens
/// and widgets should actually reference.
abstract final class HBColors {
  // ---- Primitives: Teal (primary / trust / clinical) ----
  static const Color teal50 = Color(0xFFF4FAF8);
  static const Color teal100 = Color(0xFFEBF7F4);
  static const Color teal200 = Color(0xFFD4ECE6);
  static const Color teal300 = Color(0xFFA6D9CD);
  static const Color teal400 = Color(0xFF3D9C8E);
  static const Color teal500 = Color(0xFF0F766E); // primary
  static const Color teal600 = Color(0xFF0B5E5A);
  static const Color teal700 = Color(0xFF0B5A54);
  static const Color teal800 = Color(0xFF0A4540);
  static const Color teal900 = Color(0xFF07302C);

  // ---- Primitives: Coral (accent / vitality / CTA) ----
  static const Color coral50 = Color(0xFFFDF2F0);
  static const Color coral100 = Color(0xFFF3C5BC);
  static const Color coral300 = Color(0xFFEE8E7C);
  static const Color coral400 = Color(0xFFEA744F);
  static const Color coral500 = Color(0xFFE85D3F); // accent
  static const Color coral600 = Color(0xFFD64B2E);

  // ---- Primitives: Sky (secondary / AI / insights) ----
  static const Color indigo50 = Color(0xFFEEF6FB);
  static const Color indigo300 = Color(0xFFCFE4F2);
  static const Color indigo500 = Color(0xFF0284C7);
  static const Color indigo700 = Color(0xFF1E3A5F);

  // ---- Primitives: Neutrals (warm mint-grey, matching the reference UI) ----
  static const Color neutral0 = Color(0xFFFFFFFF);
  static const Color neutral25 = Color(0xFFF9FCFB);
  static const Color neutral50 = Color(0xFFF7FAF9);
  static const Color neutral100 = Color(0xFFE4EFEA);
  static const Color neutral200 = Color(0xFFD4E3DF);
  static const Color neutral300 = Color(0xFFCBE0D9);
  static const Color neutral400 = Color(0xFF9CB3AD);
  static const Color neutral500 = Color(0xFF7E9690);
  static const Color neutral600 = Color(0xFF6E8781);
  static const Color neutral700 = Color(0xFF5D7A73);
  static const Color neutral800 = Color(0xFF354E48);
  static const Color neutral900 = Color(0xFF0E2421);

  // ---- Primitives: Status ----
  static const Color green500 = Color(0xFF2FAE6A);
  static const Color green700 = Color(0xFF1E8A51);
  static const Color amber500 = Color(0xFFD97706);
  static const Color amber700 = Color(0xFFB45309);
  static const Color red500 = Color(0xFFD9533B);
  static const Color red700 = Color(0xFFB91C1C);

  // ---- Semantic: light theme ----
  static const Color primary = teal500;
  static const Color primaryDark = teal700;
  static const Color primaryLight = teal100;
  static const Color accent = coral500;
  static const Color accentDark = coral600;
  static const Color secondary = indigo500;

  static const Color background = neutral50;
  static const Color surface = neutral0;
  static const Color surfaceAlt = Color(0xFFEFF6F3);
  static const Color surfaceBorder = neutral200;

  static const Color textPrimary = neutral900;
  static const Color textSecondary = Color(0xFF4A6660);
  static const Color textDisabled = neutral600;

  static const Color success = green500;
  static const Color warning = amber500;
  static const Color danger = red500;

  /// Gradient used for hero headers (dashboard, splash, sign-in) — matches
  /// the reference design's teal-to-sky hero gradient.
  static const List<Color> heroGradient = [teal600, teal500, indigo500];

  /// Gradient used for the splash screen background.
  static const List<Color> splashGradient = [teal700, teal600, teal500];

  // ---- Semantic: dark theme ----
  static const Color backgroundDark = Color(0xFF0E1715);
  static const Color surfaceDark = Color(0xFF17221F);
  static const Color surfaceAltDark = Color(0xFF1D2A27);
  static const Color surfaceBorderDark = Color(0xFF2A3A36);
  static const Color textPrimaryDark = Color(0xFFEFF4F2);
  static const Color textSecondaryDark = Color(0xFFA9B8B4);
}
