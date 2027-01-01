import 'package:flutter/material.dart';

/// Uygulamanın renkleri: gece mavisi, mercan ve ay sarısı.
class AppColors {
  static const night = Color(0xFF14233F);
  static const coral = Color(0xFFF08A6C);
  static const coralDark = Color(0xFFB4472A);
  static const moon = Color(0xFFF6D9A8);

  /// Not kartlarının renkleri. Sıraları veritabanında saklandığı için değişmemeli.
  static const notesLight = [
    Color(0xFFFFFFFF),
    Color(0xFFFBE0D6),
    Color(0xFFFAECC8),
    Color(0xFFD5EBE4),
    Color(0xFFD7E4F5),
    Color(0xFFE6DDF2),
  ];
  static const notesDark = [
    Color(0xFF1D2C48),
    Color(0xFF5A3329),
    Color(0xFF50431F),
    Color(0xFF1F4A44),
    Color(0xFF26456B),
    Color(0xFF443660),
  ];

  static Color note(BuildContext context, int index) {
    final colors = Theme.of(context).brightness == Brightness.dark
        ? notesDark
        : notesLight;
    return colors[index.clamp(0, colors.length - 1)];
  }
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.night,
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFFA9C4EE) : const Color(0xFF27477A),
        onPrimary: dark ? AppColors.night : Colors.white,
        secondary: dark ? AppColors.coral : AppColors.coralDark,
        onSecondary: dark ? AppColors.night : Colors.white,
        surface: dark ? const Color(0xFF0F1A30) : const Color(0xFFF1F4F9),
        onSurface: dark ? const Color(0xFFE7ECF6) : const Color(0xFF17233A),
        onSurfaceVariant: dark
            ? const Color(0xFFAEB9CE)
            : const Color(0xFF55617A),
        surfaceContainerLowest: dark ? const Color(0xFF1D2C48) : Colors.white,
        outlineVariant: dark
            ? const Color(0xFF33435F)
            : const Color(0xFFD5DCE8),
      );
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
  );

  // Başlıklar günlük sayfası hissi için tırnaklı yazı tipinde.
  TextStyle serif(TextStyle? style) => style!.copyWith(
    fontFamily: 'serif',
    fontWeight: FontWeight.w700,
    color: scheme.onSurface,
  );
  final text = base.textTheme.copyWith(
    headlineLarge: serif(base.textTheme.headlineLarge),
    headlineMedium: serif(base.textTheme.headlineMedium),
    headlineSmall: serif(base.textTheme.headlineSmall),
    titleLarge: serif(base.textTheme.titleLarge),
  );
  const radius = BorderRadius.all(Radius.circular(14));

  return base.copyWith(
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.headlineSmall?.copyWith(fontSize: 24),
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.secondary,
      foregroundColor: scheme.onSecondary,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
