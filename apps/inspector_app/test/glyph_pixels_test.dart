// The pixel helper itself: it has to tell a chevron to the right from one to the left, and to
// refuse a glyph that is not a chevron, before any test relies on it.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/glyph_pixels.dart';

final _boundary = GlobalKey();

Future<ChevronDirection> _show(
  WidgetTester tester,
  IconData icon,
  TextDirection direction,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: _boundary,
      child: MaterialApp(
        home: Directionality(
          textDirection: direction,
          child: Scaffold(body: Center(child: Icon(icon, size: 48))),
        ),
      ),
    ),
  );
  return chevronDirection(tester, _boundary, tester.getRect(find.byIcon(icon)));
}

// Icons.chevron_right (U+E15F) carries matchTextDirection; the same glyph without it is the "forgot to mirror" case.
const _chevronRightFixed = IconData(
  0xe15f,
  fontFamily: 'MaterialIcons',
); // chevron_right

void main() {
  setUpAll(loadMaterialIcons);

  testWidgets('chevron_right points right, chevron_left points left', (
    tester,
  ) async {
    expect(
      await _show(tester, Icons.chevron_right, TextDirection.ltr),
      ChevronDirection.right,
    );
    expect(
      await _show(tester, Icons.chevron_left, TextDirection.ltr),
      ChevronDirection.left,
    );
  });

  testWidgets(
    'chevron_right that matches the text direction points left in RTL',
    (tester) async {
      expect(
        await _show(tester, Icons.chevron_right, TextDirection.ltr),
        ChevronDirection.right,
      );
      expect(
        await _show(tester, Icons.chevron_right, TextDirection.rtl),
        ChevronDirection.left,
      );
    },
  );

  testWidgets('the same glyph without matching stays right even in RTL', (
    tester,
  ) async {
    // the helper sees pixels, not intentions
    expect(
      await _show(tester, _chevronRightFixed, TextDirection.rtl),
      ChevronDirection.right,
    );
  });

  testWidgets('a symmetric shape (a vertical bar) has no tip and is refused', (
    tester,
  ) async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: _boundary,
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: Container(
                key: const Key('bar'),
                width: 6,
                height: 48,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
    await expectLater(
      chevronDirection(
        tester,
        _boundary,
        tester.getRect(find.byKey(const Key('bar'))),
      ),
      throwsA(isA<TestFailure>()),
    );
  });
}
