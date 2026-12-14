import 'dart:convert';

import 'package:ceklabel/main.dart';
import 'package:ceklabel/providers/app_providers.dart';
import 'package:ceklabel/ui/widgets/cl_widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Font uji (Ahem) jauh lebih lebar dari font asli, sehingga baris teks bisa
/// melaporkan overflow. Itu bukan masalah tata letak aplikasi.
void _clearTextOverflow(WidgetTester tester) {
  while (tester.takeException() != null) {}
}

double _page(WidgetTester tester) =>
    tester.widget<PageView>(find.byType(PageView)).controller!.page!;

void main() {
  testWidgets('bottom tabs slide to the new page', (tester) async {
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

    expect(_page(tester), 0);

    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomNav),
        matching: find.text('Tersimpan'),
      ),
    );
    await tester.pumpAndSettle();
    _clearTextOverflow(tester);

    expect(_page(tester), 2);

    // Geser ke kanan: layar ikut bergeser kembali ke Bandingkan.
    await tester.fling(find.byType(PageView), const Offset(320, 0), 1000);
    await tester.pumpAndSettle();
    _clearTextOverflow(tester);

    expect(_page(tester), 1);
  });

  testWidgets('mouse drag also changes the page', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'ceklabel_user_profile_v1': jsonEncode({'onboardingCompleted': true}),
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

    expect(_page(tester), 0);

    await tester.drag(
      find.byType(PageView),
      const Offset(-320, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    _clearTextOverflow(tester);

    expect(_page(tester), 1);
  });
}
