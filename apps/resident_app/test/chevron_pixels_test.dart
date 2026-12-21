// The "go" chevron points the way of reading, checked on the pixels that are painted: right in Russian
// and English, left in Hebrew and Arabic, and it sits at the end edge of its row. The widget tree
// cannot tell: an icon that is "mirrored once" in the tree can still be painted the wrong way
// (stage 7.3a2; helper and its own tests: support/glyph_pixels.dart, and in the inspector app
// glyph_pixels_test.dart). Places: the tiles of Help and Settings, the notification rows, the link
// "More about the status" of an initiative and the choice fields of the creation wizard.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/app_localizations.dart';

import 'support/app_harness.dart';
import 'support/glyph_pixels.dart';

const _rtl = {'he', 'ar'};

/// The glyph of an icon is drawn in the middle 24 dp of its box. A bigger box (the suffix of a text
/// field is 48 dp) can touch the border of the field, and the border would be read as ink.
Rect _glyphRect(Rect box) => Rect.fromCenter(
  center: box.center,
  width: box.width < 24 ? box.width : 24,
  height: box.height < 24 ? box.height : 24,
);

/// Every chevron found by [chevrons] points the way of reading and lies on the end side of [rowOf].
Future<void> _expectReading(
  WidgetTester tester,
  GlobalKey boundary,
  Finder chevrons,
  String code, {
  required Finder Function(Finder chevron) rowOf,
  required int count,
}) async {
  expect(chevrons, findsNWidgets(count), reason: 'chevrons ($code)');
  final rtl = _rtl.contains(code);
  for (var i = 0; i < count; i++) {
    final one = chevrons.at(i);
    expect(
      await chevronDirection(tester, boundary, _glyphRect(tester.getRect(one))),
      rtl ? ChevronDirection.left : ChevronDirection.right,
      reason: 'chevron #$i ($code)',
    );
    final row = tester.getRect(rowOf(one).first);
    expect(
      tester.getCenter(one).dx > row.center.dx,
      !rtl,
      reason: 'chevron #$i is at the end edge of its row ($code)',
    );
  }
}

Finder _inCard(Finder chevron) =>
    find.ancestor(of: chevron, matching: find.byType(Card));

void main() {
  setUpAll(loadMaterialIcons);

  for (final code in testLocales) {
    testWidgets('chevrons of the Help tiles ($code)', (tester) async {
      final key = GlobalKey();
      await startResident(
        tester,
        code,
        route: '/profile/help',
        height: 2400,
        boundary: key,
      );
      await _expectReading(
        tester,
        key,
        find.byIcon(Icons.chevron_right),
        code,
        rowOf: _inCard,
        count: 3,
      );
    });

    testWidgets('chevrons of the Settings tiles ($code)', (tester) async {
      final key = GlobalKey();
      await startResident(
        tester,
        code,
        route: '/profile/settings',
        height: 2400,
        boundary: key,
      );
      await _expectReading(
        tester,
        key,
        find.byIcon(Icons.chevron_right),
        code,
        rowOf: _inCard,
        count: 5,
      );
    });

    testWidgets('chevrons of the notification rows ($code)', (tester) async {
      final key = GlobalKey();
      await startResident(
        tester,
        code,
        route: '/home/inbox',
        height: 2400,
        boundary: key,
      );
      // 3 notifications, all of them lead somewhere (deepLink in the seed).
      await _expectReading(
        tester,
        key,
        find.byIcon(Icons.chevron_right),
        code,
        rowOf: _inCard,
        count: 3,
      );
    });

    for (final id in ['p1', 'p5']) {
      testWidgets('chevron of "more about the status" on $id ($code)', (
        tester,
      ) async {
        final key = GlobalKey();
        await startResident(
          tester,
          code,
          route: '/petitions/$id',
          height: 2400,
          boundary: key,
        );
        final link = find.widgetWithText(
          TextButton,
          AppLocalizations(Locale(code)).statusDetailsLink,
        );
        expect(link, findsOneWidget);
        await _expectReading(
          tester,
          key,
          find.descendant(of: link, matching: find.byIcon(Icons.chevron_right)),
          code,
          // The chevron follows the text of the link: it is on the end side of the text.
          rowOf: (_) => find.descendant(of: link, matching: find.byType(Text)),
          count: 1,
        );
      });
    }

    testWidgets('chevrons of the choice fields of the wizard ($code)', (
      tester,
    ) async {
      final key = GlobalKey();
      await startResident(
        tester,
        code,
        route: '/petitions/create',
        height: 2400,
        boundary: key,
      );
      // Step 1 has the category field; its chevron is the suffix of the field, at the end edge.
      await _expectReading(
        tester,
        key,
        find.byIcon(Icons.chevron_right),
        code,
        rowOf: (chevron) =>
            find.ancestor(of: chevron, matching: find.byType(InputDecorator)),
        count: 1,
      );
    });
  }
}
