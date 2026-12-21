// The "go" chevron points the way of reading, checked on the pixels that are painted:
// right in Russian and English, left in Hebrew and Arabic, and it sits at the end edge of its card.
// The widget tree cannot tell: an icon that is "mirrored once" in the tree can still be painted
// the wrong way (stage 7.3a1; helper and its own tests: support/glyph_pixels.dart, glyph_pixels_test.dart).
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/core/widgets/app_feature_tile.dart';

import 'support/app_harness.dart';
import 'support/glyph_pixels.dart';

const _rtl = {'he', 'ar'};

void main() {
  setUpAll(loadMaterialIcons);

  for (final direction in TextDirection.values) {
    testWidgets(
      'AppFeatureTile chevron points the way of reading ($direction)',
      (tester) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              home: Directionality(
                textDirection: direction,
                child: Scaffold(
                  body: AppFeatureTile(
                    title: 'Tile',
                    icon: Icons.home,
                    onTap: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        final chevron = find.byIcon(Icons.chevron_right);
        final rtl = direction == TextDirection.rtl;
        expect(
          await chevronDirection(tester, key, tester.getRect(chevron)),
          rtl ? ChevronDirection.left : ChevronDirection.right,
        );
        final card = tester.getRect(find.byType(Card));
        expect(
          tester.getCenter(chevron).dx > card.center.dx,
          !rtl,
          reason: 'the chevron is at the end edge of the tile',
        );
      },
    );
  }

  for (final code in ['ru', 'en', 'he', 'ar']) {
    testWidgets(
      'every chevron on the home screen points the way of reading ($code)',
      (tester) async {
        final key = GlobalKey();
        await startApp(tester, code, boundary: key);
        final chevrons = find.byIcon(Icons.chevron_right);
        // 4 tiles and 2 rows
        expect(chevrons, findsNWidgets(6));
        final rtl = _rtl.contains(code);
        for (var i = 0; i < 6; i++) {
          final one = chevrons.at(i);
          expect(
            await chevronDirection(tester, key, tester.getRect(one)),
            rtl ? ChevronDirection.left : ChevronDirection.right,
            reason: 'chevron #$i ($code)',
          );
          final card = tester.getRect(
            find.ancestor(of: one, matching: find.byType(Card)).first,
          );
          expect(
            tester.getCenter(one).dx > card.center.dx,
            !rtl,
            reason: 'chevron #$i is at the end edge of its card ($code)',
          );
        }
      },
    );
  }
}
