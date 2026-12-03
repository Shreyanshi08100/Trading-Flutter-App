import 'package:flutter/material.dart';

/// Design tokens. "Ink" = deep indigo-navy surfaces with one periwinkle accent.
/// Green/red are reserved ONLY for price direction (see live_widgets.dart).
class Ink {
  static const bg = Color(0xFF0F1222);
  static const surface = Color(0xFF181C33);
  static const surfaceHi = Color(0xFF212649);
  static const line = Color(0xFF2A3050);
  static const text = Color(0xFFECEEF8);
  static const muted = Color(0xFF8D93B5);
  static const accent = Color(0xFF8B97FF);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Ink.accent, brightness: Brightness.dark).copyWith(
    surface: Ink.bg,
    primary: Ink.accent,
    onPrimary: Ink.bg,
    onSurface: Ink.text,
    surfaceContainerLow: Ink.surface,
    surfaceContainer: Ink.surface,
    surfaceContainerHigh: Ink.surfaceHi,
    surfaceContainerHighest: Ink.surfaceHi,
    outlineVariant: Ink.line,
  );

  OutlineInputBorder border(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: Ink.bg,
    hintColor: Ink.muted,
    dividerColor: Ink.line,
    textTheme: ThemeData.dark().textTheme.apply(bodyColor: Ink.text, displayColor: Ink.text),
    appBarTheme: const AppBarTheme(
      backgroundColor: Ink.bg,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: Ink.text),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Ink.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Ink.accent.withValues(alpha: 0.18),
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      iconTheme: WidgetStateProperty.resolveWith(
              (s) => IconThemeData(color: s.contains(WidgetState.selected) ? Ink.accent : Ink.muted)),
      labelTextStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Ink.accent)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Ink.surface,
      border: border(Ink.line),
      enabledBorder: border(Ink.line),
      focusedBorder: border(Ink.accent, 1.6),
      errorBorder: border(const Color(0xFFFF5C73)),
      focusedErrorBorder: border(const Color(0xFFFF5C73), 1.6),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Ink.surface,
      selectedColor: Ink.accent.withValues(alpha: 0.2),
      side: const BorderSide(color: Ink.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600, color: Ink.text),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Ink.accent,
      foregroundColor: Ink.bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Ink.surfaceHi,
      contentTextStyle: const TextStyle(color: Ink.text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// Built once and reused; screens wrap themselves in this so the dark look
/// (light text on dark cards) never depends on the app's own MaterialApp theme.
final ThemeData kAppTheme = buildAppTheme();