import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Tema CekLabel yang mengikuti design system "Botanical Editorial".
/// Tema dibuat dari palet [AppColors] yang sedang aktif, jadi mode gelap
/// cukup mengganti paletnya.
class AppTheme {
  AppTheme._();

  // Warna semantik status analisis.
  static Color get safeColor => AppColors.forestBright;
  static Color get cautionColor => AppColors.caution;
  static Color get avoidColor => AppColors.danger;

  static bool get isDark => AppColors.isDark;

  static ThemeData current() {
    final dark = AppColors.isDark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.forest,
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: AppColors.forest,
          onPrimary: AppColors.onAccent,
          primaryContainer: AppColors.sageTint,
          onPrimaryContainer: AppColors.forestDeep,
          secondary: AppColors.forest,
          onSecondary: AppColors.onAccent,
          secondaryContainer: AppColors.acidLime,
          onSecondaryContainer: AppColors.forestDeep,
          tertiary: AppColors.terracotta,
          onTertiary: AppColors.onAccent,
          tertiaryContainer: AppColors.terracottaTint,
          onTertiaryContainer: AppColors.terracottaInk,
          error: AppColors.danger,
          onError: AppColors.onAccent,
          errorContainer: AppColors.dangerTint,
          onErrorContainer: AppColors.dangerInk,
          surface: AppColors.canvas,
          onSurface: AppColors.ink,
          onSurfaceVariant: AppColors.inkMuted,
          outline: AppColors.hairline,
          outlineVariant: AppColors.hairlineSoft,
          shadow: AppColors.forest,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      fontFamily: AppType.body,
      scaffoldBackgroundColor: AppColors.canvas,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dialogTheme: DialogThemeData(backgroundColor: AppColors.white),
      // Snackbar bawaannya memakai warna terbalik, jadi di mode gelap
      // muncul batang terang. Samakan dengan permukaan kartu.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.white,
        contentTextStyle: AppType.bodyMd.copyWith(color: AppColors.ink),
        actionTextColor: AppColors.forestBright,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.forestBright,
        selectionColor: AppColors.acidLime,
        selectionHandleColor: AppColors.forestBright,
      ),
      textTheme: TextTheme(
        headlineLarge: AppType.headlineLg,
        headlineSmall: AppType.headlineMobile,
        titleLarge: AppType.titleLg,
        titleMedium: AppType.titleMd,
        bodyMedium: AppType.bodyMd,
        labelLarge: AppType.labelLg,
        labelMedium: AppType.labelMd,
      ),
    );
  }

  /// Dipakai test dan kode lama. Mengikuti palet yang sedang aktif.
  static ThemeData lightTheme() => current();
}
