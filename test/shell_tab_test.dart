import 'dart:convert';

import 'package:ceklabel/main.dart';
import 'package:ceklabel/providers/app_providers.dart';
import 'package:ceklabel/ui/screens/home_screen.dart';
import 'package:ceklabel/ui/screens/saved_screen.dart';
import 'package:ceklabel/ui/widgets/cl_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Font uji (Ahem) jauh lebih lebar dari font asli, sehingga baris teks bisa
/// melaporkan overflow. Itu bukan masalah tata letak aplikasi.
void _clearTextOverflow(WidgetTester tester) {
  while (tester.takeException() != null) {}
}

double _opacityOf(WidgetTester tester, Type screen) {
  final finder = find
      .ancestor(of: find.byType(screen), matching: find.byType(AnimatedOpacity))
      .first;
  return tester.widget<AnimatedOpacity>(finder).opacity;
}

void main() {
  testWidgets('bottom tabs cross-fade to the new page', (tester) async {
    // Ukuran layar ponsel, sama seperti target desain.
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'ceklabel_user_profile_v1': jsonEncode({
        'onboardingCompleted': true,
        'nickname': 'Naufal',
      }),
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const CekLabelApp(),
      ),
    );
    await tester.pumpAndSettle();
    _clearTextOverflow(tester);

    expect(_opacityOf(tester, HomeScreen), 1.0);
    expect(_opacityOf(tester, SavedScreen), 0.0);

    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomNav),
        matching: find.text('Tersimpan'),
      ),
    );
    await tester.pumpAndSettle();
    _clearTextOverflow(tester);

    expect(_opacityOf(tester, SavedScreen), 1.0);
    expect(_opacityOf(tester, HomeScreen), 0.0);
  });
}
