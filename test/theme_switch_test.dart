import 'dart:convert';

import 'package:ceklabel/core/theme/app_tokens.dart';
import 'package:ceklabel/main.dart';
import 'package:ceklabel/providers/app_providers.dart';
import 'package:ceklabel/providers/appearance_provider.dart';
import 'package:ceklabel/ui/widgets/cl_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kartu yang masih putih murni di dark mode berarti bug palet.
List<Color?> _pureWhiteFills(WidgetTester tester) {
  return tester
      .widgetList<Container>(find.byType(Container))
      .map(
        (c) => c.decoration is BoxDecoration
            ? (c.decoration as BoxDecoration).color
            : null,
      )
      .where((color) => color == const Color(0xFFFFFFFF))
      .toList();
}

void main() {
  testWidgets('switching to dark repaints every card', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'ceklabel_user_profile_v1': jsonEncode({'onboardingCompleted': true}),
      'ceklabel_saved_products_v1': jsonEncode([
        {
          'id': 'a1',
          'name': 'Sari Roti Tawar Gandum',
          'mode': 'food',
          'category': 'safe',
          'savedAt': '2026-12-12T09:00:00.000',
          'result': {
            'status': 'AMAN',
            'skor': 90,
            'ringkasan': 'Aman untuk profilmu.',
            'peringatan': <Object>[],
            'bahan_aman': ['Air', 'Garam'],
          },
        },
      ]),
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const CekLabelApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Buka tab Tersimpan supaya kartu produk ikut terlihat.
    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomNav),
        matching: find.text('Tersimpan'),
      ),
    );
    await tester.pumpAndSettle();

    expect(AppColors.isDark, isFalse);
    expect(_pureWhiteFills(tester), isNotEmpty);

    await container.read(darkModeProvider.notifier).setDark(true);
    await tester.pumpAndSettle();

    expect(AppColors.isDark, isTrue);
    expect(_pureWhiteFills(tester), isEmpty);

    await container.read(darkModeProvider.notifier).setDark(false);
    await tester.pumpAndSettle();

    expect(AppColors.isDark, isFalse);
    expect(_pureWhiteFills(tester), isNotEmpty);
  });
}
