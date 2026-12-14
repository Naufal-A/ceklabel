import 'dart:convert';

import 'package:ceklabel/core/theme/app_theme.dart';
import 'package:ceklabel/providers/app_providers.dart';
import 'package:ceklabel/ui/screens/saved_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _product({
  required String id,
  required String name,
  required String category,
  required String status,
  required int score,
}) {
  return {
    'id': id,
    'name': name,
    'mode': 'food',
    'category': category,
    'savedAt': '2026-12-12T09:00:00.000',
    'result': {
      'status': status,
      'skor': score,
      'ringkasan': 'Ringkasan $name.',
      'peringatan': [
        if (status == 'HINDARI')
          {
            'bahan': 'Bubuk Susu',
            'level': 'HINDARI',
            'alasan': 'Memicu laktosa.',
          },
      ],
      'bahan_aman': ['Air', 'Garam'],
    },
  };
}

void main() {
  testWidgets('saved tabs swap their content', (tester) async {
    SharedPreferences.setMockInitialValues({
      'ceklabel_saved_products_v1': jsonEncode([
        _product(
          id: 'a1',
          name: 'Sari Roti Tawar Gandum',
          category: 'safe',
          status: 'AMAN',
          score: 90,
        ),
        _product(
          id: 'b1',
          name: 'Samyang Buldak Carbonara',
          category: 'avoid',
          status: 'HINDARI',
          score: 28,
        ),
      ]),
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: SizedBox(height: 800, child: SavedScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sari Roti Tawar Gandum'), findsOneWidget);
    expect(find.text('Samyang Buldak Carbonara'), findsNothing);

    await tester.tap(find.text('Jangan Beli (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Samyang Buldak Carbonara'), findsOneWidget);
    expect(find.text('Sari Roti Tawar Gandum'), findsNothing);
  });

  testWidgets('dragging the saved list does not change the tab', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'ceklabel_saved_products_v1': jsonEncode([
        _product(
          id: 'a1',
          name: 'Sari Roti Tawar Gandum',
          category: 'safe',
          status: 'AMAN',
          score: 90,
        ),
        _product(
          id: 'b1',
          name: 'Samyang Buldak Carbonara',
          category: 'avoid',
          status: 'HINDARI',
          score: 28,
        ),
      ]),
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: SizedBox(height: 800, child: SavedScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sari Roti Tawar Gandum'), findsOneWidget);

    await tester.fling(
      find.text('Sari Roti Tawar Gandum'),
      const Offset(-320, 0),
      1000,
    );
    await tester.pumpAndSettle();

    // Tab tetap di Produk Aman; geser disisakan untuk tab bawah.
    expect(find.text('Sari Roti Tawar Gandum'), findsOneWidget);
    expect(find.text('Samyang Buldak Carbonara'), findsNothing);

    await tester.tap(find.text('Jangan Beli (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Samyang Buldak Carbonara'), findsOneWidget);
  });
}
