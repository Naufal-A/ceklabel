import 'package:ceklabel/main.dart';
import 'package:ceklabel/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('CekLabelApp shows onboarding on first run', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const CekLabelApp(),
      ),
    );

    expect(find.text('Atur Pantanganmu'), findsOneWidget);
    expect(find.text('Simpan & Mulai Scan'), findsOneWidget);
  });
}
