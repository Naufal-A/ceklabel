import 'package:ceklabel/core/theme/app_tokens.dart';
import 'package:ceklabel/providers/app_providers.dart';
import 'package:ceklabel/providers/appearance_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('dark mode toggles the palette and is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    expect(container.read(darkModeProvider), isFalse);

    await container.read(darkModeProvider.notifier).setDark(true);

    expect(container.read(darkModeProvider), isTrue);
    expect(prefs.getBool('ceklabel_dark_mode_v1'), isTrue);

    // Palet gelap dipakai saat aplikasi membangun UI.
    AppColors.apply(dark: true);
    expect(AppColors.isDark, isTrue);
    expect(AppColors.canvas, const Color(0xFF0B100D));

    AppColors.apply(dark: false);
    expect(AppColors.isDark, isFalse);
    expect(AppColors.canvas, const Color(0xFFFAF7F2));
  });
}
