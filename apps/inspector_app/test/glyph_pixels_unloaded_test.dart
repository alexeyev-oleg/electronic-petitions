// Without the icon font every icon is a plain block. The pixel helper must say so in plain words,
// not return a direction. A separate file: fonts are loaded for the whole test process, and the
// other pixel tests load them.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/glyph_pixels.dart';

void main() {
  testWidgets(
    'an icon painted without its font is refused with a clear message',
    (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: const MaterialApp(
            home: Scaffold(
              body: Center(child: Icon(Icons.chevron_right, size: 48)),
            ),
          ),
        ),
      );
      await expectLater(
        chevronDirection(
          tester,
          key,
          tester.getRect(find.byIcon(Icons.chevron_right)),
        ),
        throwsA(
          isA<TestFailure>().having(
            (e) => e.message,
            'message',
            contains('no tip'),
          ),
        ),
      );
    },
  );
}
