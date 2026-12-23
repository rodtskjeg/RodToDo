import 'package:material_ui/material_ui.dart';

import 'rod_colors.dart';

/// Builds the light (Frost) and dark (Graphite) themes from the Figma tokens.
abstract final class AppTheme {
  static ThemeData light(Color accent) =>
      _build(RodColors.light.withAccent(accent), Brightness.light);
  static ThemeData dark(Color accent) =>
      _build(RodColors.dark.withAccent(accent), Brightness.dark);

  static TextStyle _t(
    double size,
    double height,
    FontWeight w, [
    double ls = 0,
  ]) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    height: height / size,
    fontWeight: w,
    letterSpacing: ls,
  );

  /// Figma text styles mapped onto Material roles:
  /// Display → displaySmall, Heading → titleLarge, Title → titleMedium,
  /// Body/Strong → titleSmall, Body → bodyLarge, Body/Small → bodyMedium,
  /// Meta → bodySmall, Label → labelLarge, Meta/Strong → labelMedium,
  /// Overline → labelSmall.
  static TextTheme _textTheme(Color primary) => TextTheme(
    displaySmall: _t(34, 40, FontWeight.w700, -0.8),
    titleLarge: _t(20, 26, FontWeight.w600, -0.3),
    titleMedium: _t(17, 22, FontWeight.w700, -0.2),
    titleSmall: _t(16, 21, FontWeight.w500),
    bodyLarge: _t(16, 22, FontWeight.w400),
    bodyMedium: _t(15, 20, FontWeight.w400),
    bodySmall: _t(13, 16, FontWeight.w400),
    labelLarge: _t(14, 18, FontWeight.w600),
    labelMedium: _t(13, 16, FontWeight.w600),
    labelSmall: _t(13, 16, FontWeight.w600, 0.4),
  ).apply(bodyColor: primary, displayColor: primary);

  static ThemeData _build(RodColors c, Brightness b) {
    final text = _textTheme(c.textPrimary);
    final scheme = ColorScheme.fromSeed(seedColor: c.accent, brightness: b)
        .copyWith(
          primary: c.accent,
          onPrimary: c.onAccent,
          error: c.danger,
          onError: c.onAccent,
          surface: c.bgBase,
          onSurface: c.textPrimary,
          onSurfaceVariant: c.textSecondary,
          outline: c.borderField,
        );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(RodRadius.lg),
      borderSide: BorderSide(color: c.borderField),
    );
    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(RodRadius.lg)),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      fontFamily: 'Inter',
      textTheme: text,
      scaffoldBackgroundColor: c.bgBase,
      extensions: [c],
      iconTheme: IconThemeData(color: c.icon, size: 24),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.glassStrong,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: text.bodyLarge!.copyWith(color: c.textMuted),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.accent, width: 2),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.danger, width: 2),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.danger, width: 2),
        ),
        errorStyle: text.labelMedium!.copyWith(color: c.danger),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.glassStrong,
          foregroundColor: c.textPrimary,
          minimumSize: const Size(64, 48),
          side: BorderSide(color: c.borderGlass),
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accent,
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color.alphaBlend(c.glassStrong, c.bgBase),
        contentTextStyle: text.bodyMedium!.copyWith(color: c.textPrimary),
        actionTextColor: c.accent,
        elevation: 2,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RodRadius.xl),
          side: BorderSide(color: c.borderGlass),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: Color.alphaBlend(c.glassStrong, c.bgBase),
        elevation: 6,
        shadowColor: c.shadow,
        surfaceTintColor: Colors.transparent,
        textStyle: text.bodyLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RodRadius.xl),
          side: BorderSide(color: c.borderGlass),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Color.alphaBlend(c.glassStrong, c.bgBase),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RodRadius.xxl),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium!.copyWith(color: c.textSecondary),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accent : c.track,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onAccent : c.ring,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accent : c.ring,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.accent,
        linearTrackColor: c.track,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
