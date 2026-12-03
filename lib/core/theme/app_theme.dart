import 'package:material_ui/material_ui.dart';

/// Placeholder design tokens untuk CekLabel.
/// Token warna, tipografi, dan radius akan diselaraskan dengan desain Google Stitch.
class AppTheme {
  AppTheme._();

  static const Color safeColor = Color(0xFF16A34A);
  static const Color cautionColor = Color(0xFFD97706);
  static const Color avoidColor = Color(0xFFDC2626);
  static const Color seedColor = Color(0xFF0F766E);

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.light,
      ),
    );
  }
}
