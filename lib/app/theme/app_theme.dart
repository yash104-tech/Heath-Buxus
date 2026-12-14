import 'package:flutter/material.dart';

import 'color_tokens.dart';
import 'spacing_tokens.dart';
import 'typography_tokens.dart';

/// Builds the app's light and dark [ThemeData] from the design tokens.
/// Screens should never set colors/fonts directly — they should pull
/// from `Theme.of(context)` which is built here.
abstract final class HBTheme {
  static ThemeData light() => _build(
    brightness: Brightness.light,
    background: HBColors.background,
    surface: HBColors.surface,
    surfaceAlt: HBColors.surfaceAlt,
    border: HBColors.surfaceBorder,
    textPrimary: HBColors.textPrimary,
    textSecondary: HBColors.textSecondary,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    background: HBColors.backgroundDark,
    surface: HBColors.surfaceDark,
    surfaceAlt: HBColors.surfaceAltDark,
    border: HBColors.surfaceBorderDark,
    textPrimary: HBColors.textPrimaryDark,
    textSecondary: HBColors.textSecondaryDark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceAlt,
    required Color border,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: HBColors.primary,
      onPrimary: HBColors.neutral0,
      primaryContainer: HBColors.teal100,
      onPrimaryContainer: HBColors.teal800,
      secondary: HBColors.secondary,
      onSecondary: HBColors.neutral0,
      secondaryContainer: HBColors.indigo50,
      onSecondaryContainer: HBColors.indigo700,
      tertiary: HBColors.accent,
      onTertiary: HBColors.neutral0,
      error: HBColors.danger,
      onError: HBColors.neutral0,
      surface: surface,
      onSurface: textPrimary,
      surfaceContainerHighest: surfaceAlt,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      splashFactory: InkSparkle.splashFactory,
      fontFamily: HBTypography.fontFamily,
      textTheme: TextTheme(
        displayLarge: HBTypography.displayLarge.copyWith(color: textPrimary),
        headlineLarge: HBTypography.headlineLarge.copyWith(color: textPrimary),
        headlineSmall: HBTypography.headlineSmall.copyWith(color: textPrimary),
        titleMedium: HBTypography.titleMedium.copyWith(color: textPrimary),
        bodyLarge: HBTypography.bodyLarge.copyWith(color: textPrimary),
        bodyMedium: HBTypography.bodyMedium.copyWith(color: textSecondary),
        labelMedium: HBTypography.labelMedium.copyWith(color: textSecondary),
        bodySmall: HBTypography.caption.copyWith(color: textSecondary),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HBRadius.md),
          side: BorderSide(color: border),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: HBTypography.headlineSmall.copyWith(color: textPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: HBColors.primary,
          foregroundColor: HBColors.neutral0,
          disabledBackgroundColor: HBColors.primary.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(
            horizontal: HBSpacing.xl,
            vertical: HBSpacing.md + 2,
          ),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HBRadius.pill),
          ),
          textStyle: HBTypography.titleMedium,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: HBColors.accent,
          foregroundColor: HBColors.neutral0,
          padding: const EdgeInsets.symmetric(
            horizontal: HBSpacing.xl,
            vertical: HBSpacing.md + 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HBRadius.pill),
          ),
          textStyle: HBTypography.titleMedium,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: HBColors.primary,
          padding: const EdgeInsets.symmetric(
            horizontal: HBSpacing.lg,
            vertical: HBSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HBRadius.pill),
          ),
          textStyle: HBTypography.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: HBColors.primary,
          side: const BorderSide(color: HBColors.primary, width: 1.3),
          padding: const EdgeInsets.symmetric(
            horizontal: HBSpacing.xl,
            vertical: HBSpacing.md + 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HBRadius.pill),
          ),
          textStyle: HBTypography.titleMedium,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textPrimary,
          highlightColor: HBColors.primary.withValues(alpha: 0.08),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: HBColors.accent,
        foregroundColor: HBColors.neutral0,
        elevation: 4,
        highlightElevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HBRadius.lg),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceAlt,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: HBSpacing.lg,
          vertical: HBSpacing.md + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HBRadius.sm),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HBRadius.sm),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HBRadius.sm),
          borderSide: const BorderSide(color: HBColors.primary, width: 1.75),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HBRadius.sm),
          borderSide: const BorderSide(color: HBColors.danger, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceAlt,
        selectedColor: HBColors.primary.withValues(alpha: 0.14),
        labelStyle: HBTypography.labelMedium.copyWith(color: textPrimary),
        padding: const EdgeInsets.symmetric(horizontal: HBSpacing.sm, vertical: HBSpacing.xs),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HBRadius.pill),
          side: BorderSide(color: border),
        ),
        side: BorderSide(color: border),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 0,
        height: 68,
        indicatorColor: HBColors.primary.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HBRadius.pill),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return HBTypography.caption.copyWith(
            color: selected ? HBColors.primary : textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? HBColors.primary : textSecondary,
            size: 24,
          );
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: HBColors.primary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: HBColors.neutral800,
        contentTextStyle: HBTypography.bodyMedium.copyWith(color: HBColors.neutral0),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HBRadius.sm),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HBRadius.lg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(HBRadius.xl)),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: HBColors.primary,
        linearTrackColor: HBColors.teal100,
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HBRadius.sm),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _HBPageTransitionsBuilder(),
          TargetPlatform.iOS: _HBPageTransitionsBuilder(),
          TargetPlatform.windows: _HBPageTransitionsBuilder(),
          TargetPlatform.macOS: _HBPageTransitionsBuilder(),
          TargetPlatform.linux: _HBPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// A gentle fade-through-slide transition used for every pushed route
/// (Navigator.push *and* go_router), so navigating around the app feels
/// consistent instead of relying on each platform's stock animation.
class _HBPageTransitionsBuilder extends PageTransitionsBuilder {
  const _HBPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
