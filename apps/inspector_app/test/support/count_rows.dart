// Counts the rows of a list as a person on a phone can reach them.
//
// A COPY: the same file lives in apps/inspector_app/test/support and apps/resident_app/test/support.
// Keep the two byte for byte equal (a change goes into both).
//
// A test on a screen 2400 dp high draws every row at once, so a row that cannot be scrolled to, or
// that a panel covers, still "exists". Here the list is dragged from the top to the bottom on the
// screen the test has set (a phone height), as a finger does, and a row counts only when, at some scroll position, it
// is mostly on the screen and a tap at the centre of its visible part lands on that row.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class RowsOnScreen {
  RowsOnScreen(this.reachable, this.present);

  /// Titles of the rows that could be tapped.
  final Set<String> reachable;

  /// Titles of the rows that were built at some scroll position, tappable or not.
  final Set<String> present;
}

bool _isWithin(RenderObject target, RenderObject ancestor) {
  for (RenderObject? o = target; o != null; o = o.parent) {
    if (identical(o, ancestor)) {
      return true;
    }
  }
  return false;
}

/// [rows] finds one widget per row (for example `find.byType(Card)`); the title of a row is the first
/// text inside it, unless [titleWithin] says where the title is (a finder of the `Text` widgets that
/// carry it, for example the Text inside a title widget of its own). The nearest Scrollable above the
/// rows that scrolls along [axis] is dragged
/// (vertical for a list, horizontal for a strip of cards).
Future<RowsOnScreen> rowsOnScreen(
  WidgetTester tester,
  Finder rows, {
  Axis axis = Axis.vertical,
  Finder? titleWithin,
}) async {
  final reachable = <String>{};
  final present = <String>{};
  if (rows.evaluate().isEmpty) {
    return RowsOnScreen(reachable, present);
  }
  final screen =
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
  final scrollables = find.ancestor(
    of: rows.first,
    matching: find.byWidgetPredicate(
      (w) => w is Scrollable && axisDirectionToAxis(w.axisDirection) == axis,
    ),
  );
  final scrollable = tester.state<ScrollableState>(scrollables.first);
  final position = scrollable.position;

  Future<void> look() async {
    for (final element in rows.evaluate().toList()) {
      final box = element.renderObject! as RenderBox;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      final title = tester
          .widget<Text>(
            find
                .descendant(
                  of: find.byWidget(element.widget),
                  matching: titleWithin ?? find.byType(Text),
                )
                .first,
          )
          .data!;
      present.add(title);
      final visible = rect.intersect(screen);
      final shown = axis == Axis.vertical ? visible.height : visible.width;
      final whole = axis == Axis.vertical ? rect.height : rect.width;
      if (visible.isEmpty || shown < whole * 0.6) {
        continue;
      }
      final hit = tester.hitTestOnBinding(visible.center);
      if (hit.path.any(
        (entry) =>
            entry.target is RenderObject &&
            _isWithin(entry.target as RenderObject, box),
      )) {
        reachable.add(title);
      }
    }
  }

  // Back to the top with the program (a person scrolls up by hand too), then down the way a finger
  // does it: by dragging. A list that does not scroll (a list with physics that forbid it) does not
  // move under a drag, and the rows below the screen stay out of reach.
  position.jumpTo(position.minScrollExtent);
  await tester.pump();
  final list = scrollables.first;
  while (true) {
    await look();
    if (position.pixels >= position.maxScrollExtent - 0.5) {
      break;
    }
    final before = position.pixels;
    final step = -position.viewportDimension * 0.5;
    // The finger moves against the direction in which the content grows (to the left in a
    // left-to-right strip, to the right in a right-to-left one).
    final sign = switch (scrollable.axisDirection) {
      AxisDirection.down || AxisDirection.right => 1.0,
      AxisDirection.up || AxisDirection.left => -1.0,
    };
    final move = step * sign;
    await tester.drag(
      list,
      axis == Axis.vertical ? Offset(0, move) : Offset(move, 0),
    );
    await tester.pump();
    if ((position.pixels - before).abs() < 0.5) {
      break; // the list did not move: nothing more can be reached
    }
  }
  return RowsOnScreen(reachable, present);
}
