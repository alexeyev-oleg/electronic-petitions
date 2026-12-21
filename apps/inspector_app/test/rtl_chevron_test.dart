// Stage 4.1b v3: the "go" chevron of AppFeatureTile follows the reading direction
// (points left in Hebrew and Arabic). It used to be swapped by hand on top of the
// icon's own mirroring and so flipped twice.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/core/widgets/app_feature_tile.dart';

Widget _tile(TextDirection direction) => MaterialApp(
  home: Directionality(
    textDirection: direction,
    child: Scaffold(
      body: AppFeatureTile(title: 'Tile', icon: Icons.home, onTap: () {}),
    ),
  ),
);

void main() {
  testWidgets('chevron is mirrored in RTL and not in LTR', (tester) async {
    final chevron = find.byIcon(Icons.chevron_right);
    final mirror = find.descendant(
      of: chevron,
      matching: find.byType(Transform),
    );

    await tester.pumpWidget(_tile(TextDirection.ltr));
    expect(chevron, findsOneWidget);
    expect(tester.widget<Icon>(chevron).icon!.matchTextDirection, isTrue);
    expect(mirror, findsNothing);

    await tester.pumpWidget(_tile(TextDirection.rtl));
    expect(chevron, findsOneWidget);
    expect(mirror, findsOneWidget, reason: 'mirrored once, not twice');
    expect(find.byIcon(Icons.chevron_left), findsNothing);
  });
}
