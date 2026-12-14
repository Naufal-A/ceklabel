import 'package:ceklabel/ui/widgets/cl_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('bottom nav marker slides to the tapped tab', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: StatefulBuilder(
              builder: (context, setState) {
                return AppBottomNav(
                  index: index,
                  onChanged: (value) => setState(() => index = value),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(_markerAlignment(tester), const Alignment(-1, 0));

    await tester.tap(find.text('Tersimpan'));
    await tester.pumpAndSettle();

    expect(index, 2);
    expect(_markerAlignment(tester), const Alignment(1, 0));

    await tester.tap(find.text('Bandingkan'));
    await tester.pumpAndSettle();

    expect(index, 1);
    expect(_markerAlignment(tester), const Alignment(0, 0));
  });
}

AlignmentGeometry _markerAlignment(WidgetTester tester) =>
    tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).alignment;
