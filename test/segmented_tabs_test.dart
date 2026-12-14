import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ceklabel/ui/widgets/cl_widgets.dart';

void main() {
  testWidgets('segmented tabs slide the active pill to the tapped slot', (
    tester,
  ) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return ClSegmentedTabs(
                labels: const ['Makanan', 'Skincare', 'Obat Ringan'],
                index: index,
                onChanged: (value) => setState(() => index = value),
              );
            },
          ),
        ),
      ),
    );

    expect(_pillAlignment(tester), const Alignment(-1, 0));

    await tester.tap(find.text('Skincare'));
    await tester.pumpAndSettle();

    expect(index, 1);
    expect(_pillAlignment(tester), const Alignment(0, 0));

    await tester.tap(find.text('Obat Ringan'));
    await tester.pumpAndSettle();

    expect(index, 2);
    expect(_pillAlignment(tester), const Alignment(1, 0));
  });
}

AlignmentGeometry _pillAlignment(WidgetTester tester) =>
    tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).alignment;
