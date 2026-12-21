// Stage 7.3b.4: own measurement of tap targets, and a guard against a test that measures an error page.
//
// Flutter's androidTapTargetGuideline skips a target that touches the edge of the screen or the edge of
// a scrollable (_isAtBoundary in flutter_test/lib/src/accessibility.dart, Flutter 3.47.2), so a 32 dp
// button in the corner of an app bar passes it. [smallTapTargets] walks the semantics tree the same way
// but has no such exception: every node with a tap or long-press action, not hidden, not merged into
// its parent, must be [min] x [min] dp (48 in the apps, docs/design/style.md).
//
// A semantics rectangle is cut by the viewport of a scroll view, so a button that is half scrolled out of
// sight looks small. Open the screen on a tall view (nothing to scroll vertically) and call this with
// [scrollStrips] true: it drags every horizontal strip (chips, recommendations) to its end and back and
// takes, for each label, the biggest size seen. A target counts as small only if it is small every time.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

class SmallTarget {
  const SmallTarget(this.label, this.width, this.height);
  final String label;
  final double width;
  final double height;

  @override
  String toString() =>
      '"$label" ${width.toStringAsFixed(0)} x ${height.toStringAsFixed(0)} dp';
}

Map<String, Size> _observe(WidgetTester tester) {
  final view = tester.view;
  final root = tester
      .binding
      .renderViews
      .first
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  final sizes = <String, Size>{};
  void walk(SemanticsNode node) {
    node.visitChildren((child) {
      walk(child);
      return true;
    });
    if (node.isMergedIntoParent) return;
    final data = node.getSemanticsData();
    final tappable =
        data.hasAction(SemanticsAction.tap) ||
        data.hasAction(SemanticsAction.longPress);
    if (!tappable || data.flagsCollection.isHidden) return;
    var bounds = node.rect;
    for (SemanticsNode? n = node; n != null; n = n.parent) {
      final t = n.transform;
      if (t != null) bounds = MatrixUtils.transformRect(t, bounds);
    }
    final size = bounds.size / view.devicePixelRatio;
    final label = (data.label.isNotEmpty ? data.label : data.tooltip)
        .replaceAll('\n', ' ')
        .trim();
    final key = label.isEmpty ? '(no name, node ${node.id})' : label;
    final seen = sizes[key];
    sizes[key] = seen == null
        ? size
        : Size(
            size.width > seen.width ? size.width : seen.width,
            size.height > seen.height ? size.height : seen.height,
          );
  }

  walk(root);
  return sizes;
}

/// Tap targets smaller than [min] dp in the semantics tree of the current frame.
Future<List<SmallTarget>> smallTapTargets(
  WidgetTester tester, {
  double min = 48,
  bool scrollStrips = true,
}) async {
  final best = _observe(tester);
  void merge(Map<String, Size> more) {
    more.forEach((key, size) {
      final seen = best[key];
      best[key] = seen == null
          ? size
          : Size(
              size.width > seen.width ? size.width : seen.width,
              size.height > seen.height ? size.height : seen.height,
            );
    });
  }

  if (scrollStrips) {
    final strips = find
        .byType(Scrollable)
        .evaluate()
        .where(
          (e) =>
              axisDirectionToAxis((e.widget as Scrollable).axisDirection) ==
              Axis.horizontal,
        )
        .toList();
    for (final strip in strips) {
      final finder = find.byElementPredicate((e) => e == strip);
      for (final dx in [-3000.0, 3000.0]) {
        await tester.drag(finder, Offset(dx, 0), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 400));
        merge(_observe(tester));
      }
    }
  }
  return [
    for (final e in best.entries)
      if (e.value.width < min - 0.01 || e.value.height < min - 0.01)
        SmallTarget(e.key, e.value.width, e.value.height),
  ];
}

/// Fails with a clear message if the screen under test is the router's error page (a test that builds
/// a screen behind a stub router with no route for where the screen goes next measures that page, not
/// the screen; the inspector "home" case did so until stage 7.3b.4) or a red Flutter error box.
void expectNoErrorPage(WidgetTester tester, String where) {
  final routerError =
      find.textContaining('GoException').evaluate().isNotEmpty ||
      find.textContaining('no routes for location').evaluate().isNotEmpty ||
      find.textContaining('Page Not Found').evaluate().isNotEmpty;
  expect(
    routerError,
    isFalse,
    reason:
        '$where: the screen shows the router error page ("no routes for location"). '
        'The test would measure the error page, not the screen: add the missing route '
        'or sign in first.',
  );
  expect(
    find.byType(ErrorWidget).evaluate(),
    isEmpty,
    reason: '$where: the screen shows a Flutter error box, not the screen.',
  );
}
