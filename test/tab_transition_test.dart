import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ceklabel/ui/widgets/cl_widgets.dart';

Widget _host({required bool reduceMotion, required Widget child}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: child,
    ),
  );
}

void main() {
  testWidgets('tab content animates when motion is allowed', (tester) async {
    await tester.pumpWidget(
      _host(
        reduceMotion: false,
        child: const SizedBox(
          width: 300,
          child: ClTabSwitcher(child: Text('Aman')),
        ),
      ),
    );

    final switcher = tester.widget<AnimatedSwitcher>(
      find.byType(AnimatedSwitcher),
    );
    expect(switcher.duration, const Duration(milliseconds: 240));
  });

  testWidgets('tab content switches instantly when reduce motion is on', (
    tester,
  ) async {
    var label = 'Aman';
    late StateSetter update;
    await tester.pumpWidget(
      _host(
        reduceMotion: true,
        child: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return SizedBox(
              width: 300,
              child: ClTabSwitcher(
                child: Text(label, key: ValueKey(label)),
              ),
            );
          },
        ),
      ),
    );

    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      Duration.zero,
    );

    update(() => label = 'Hindari');
    await tester.pump();

    expect(find.text('Hindari'), findsOneWidget);
    expect(find.text('Aman'), findsNothing);
  });
}
