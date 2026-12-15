import 'package:flutter/material.dart';

abstract final class Pal {
  static const black = Color(0xFF000000);
  static const raised = Color(0xFF1B1A17);
  static const line = Color(0xFF2E2C27);
  static const amber = Color(0xFFFF9D00);
  static const cream = Color(0xFFFFF1B8);
  static const dim = Color(0xFFB0A98F);
  static const inkSoft = Color(0xCC000000);
  static const inkFaint = Color(0x59000000);
}

abstract final class Typo {
  static const display = TextStyle(
    fontSize: 46,
    height: 1.02,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.8,
    color: Pal.black,
  );
  static const title = TextStyle(
    fontSize: 17,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: Pal.cream,
  );
  static const body = TextStyle(fontSize: 16, height: 1.45, color: Pal.dim);
  static const small = TextStyle(fontSize: 13.5, height: 1.35, color: Pal.dim);
  static const section = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: Pal.amber,
  );
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: Pal.amber,
    onPrimary: Pal.black,
    secondary: Pal.cream,
    surface: Pal.black,
    onSurface: Pal.cream,
    outline: Pal.line,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    scaffoldBackgroundColor: Pal.black,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.white.withValues(alpha: 0.05),
    textTheme: base.textTheme.apply(
      bodyColor: Pal.cream,
      displayColor: Pal.cream,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Pal.black : Pal.dim,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Pal.amber : Pal.raised,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.transparent : Pal.line,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: Pal.amber,
      inactiveTrackColor: Pal.line,
      thumbColor: Pal.amber,
      overlayColor: Pal.amber.withValues(alpha: 0.14),
      trackHeight: 4,
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Pal.cream,
      contentTextStyle: const TextStyle(
        color: Pal.black,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
