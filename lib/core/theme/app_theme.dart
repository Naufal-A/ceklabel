import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Tema CekLabel yang mengikuti design system "Botanical Editorial".
class AppTheme {
  AppTheme._();

  // Warna semantik status analisis.
  static const Color safeColor = AppColors.forest;
  static const Color cautionColor = AppColors.caution;
  static const Color avoidColor = AppColors.danger;

  static ThemeData lightTheme() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.forest,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.forest,
          onPrimary: AppColors.white,
          primaryContainer: AppColors.sageTint,
          onPrimaryContainer: AppColors.forestDeep,
          secondary: AppColors.forest,
          onSecondary: AppColors.white,
          secondaryContainer: AppColors.acidLime,
          onSecondaryContainer: AppColors.forestDeep,
          tertiary: AppColors.terracotta,
          onTertiary: AppColors.white,
          tertiaryContainer: AppColors.terracottaTint,
          onTertiaryContainer: AppColors.terracottaInk,
          error: AppColors.danger,
          onError: AppColors.white,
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
      colorScheme: scheme,
      fontFamily: AppType.body,
      scaffoldBackgroundColor: AppColors.canvas,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.forest,
        selectionColor: AppColors.acidLime,
        selectionHandleColor: AppColors.forest,
      ),
      textTheme: const TextTheme(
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
}
