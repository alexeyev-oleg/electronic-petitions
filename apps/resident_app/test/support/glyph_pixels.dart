// Looks at the pixels of an icon, not at the widget tree.
//
// A COPY: the same file lives in apps/inspector_app/test/support and apps/resident_app/test/support.
// Keep the two byte for byte equal (a change goes into both).
//
// The tree can say "one icon, mirrored once" while the arrow on the screen points the wrong way.
// This helper paints the screen into an image, cuts out the rectangle of the icon and tells which
// way a chevron ">" points: its tip is the part of the glyph that is farthest along the arrow.
//
// In `flutter test` the icon font is not loaded by default and every icon is painted as a filled
// block (the Ahem test font). A block has no tip, so [loadMaterialIcons] must be called first;
// without it [chevronDirection] stops with a clear message instead of guessing a direction.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads MaterialIcons from the Flutter cache so that icons are painted with their real shapes.
///
/// The path comes from FLUTTER_ROOT (set by `flutter test`), or, when it is not set, from the place of
/// the test runner, which lives inside the same Flutter checkout (bin/cache/artifacts/...).
Future<void> loadMaterialIcons() async {
  final file = File(
    '${_flutterRoot()}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (!file.existsSync()) {
    throw TestFailure('MaterialIcons font not found at ${file.path}');
  }
  final bytes = await file.readAsBytes();
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

String _flutterRoot() {
  final fromEnv = Platform.environment['FLUTTER_ROOT'];
  if (fromEnv != null && fromEnv.isNotEmpty) {
    return fromEnv;
  }
  // .../<flutter>/bin/cache/artifacts/engine/<platform>/flutter_tester
  var dir = File(Platform.resolvedExecutable).parent;
  while (dir.parent.path != dir.path) {
    if (Directory(
      '${dir.path}/bin/cache/artifacts/material_fonts',
    ).existsSync()) {
      return dir.path;
    }
    dir = dir.parent;
  }
  throw TestFailure(
    'Cannot find the Flutter root: FLUTTER_ROOT is not set and the test runner '
    '(${Platform.resolvedExecutable}) is not inside a Flutter checkout.',
  );
}

enum ChevronDirection { left, right }

/// The way the chevron drawn in [iconRect] (logical pixels, in the coordinates of the boundary
/// with [boundaryKey]) points on the screen.
///
/// The boundary is a `RepaintBoundary(key: boundaryKey)` the test puts around the whole app.
Future<ChevronDirection> chevronDirection(
  WidgetTester tester,
  GlobalKey boundaryKey,
  Rect iconRect,
) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
  );
  const pixelRatio = 4.0;
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return (image.width, image.height, bytes!);
  });
  final (width, height, bytes) = data!;

  final x0 = (iconRect.left * pixelRatio).floor().clamp(0, width - 1);
  final x1 = (iconRect.right * pixelRatio).ceil().clamp(1, width);
  final y0 = (iconRect.top * pixelRatio).floor().clamp(0, height - 1);
  final y1 = (iconRect.bottom * pixelRatio).ceil().clamp(1, height);

  int channel(int x, int y, int c) => bytes.getUint8((y * width + x) * 4 + c);
  // The background is the colour of the corner of the rectangle; ink is what differs from it.
  bool isInk(int x, int y) {
    var diff = 0;
    for (var c = 0; c < 3; c++) {
      diff += (channel(x, y, c) - channel(x0, y0, c)).abs();
    }
    return diff > 90;
  }

  var count = 0;
  var minX = x1, maxX = x0, minY = y1, maxY = y0;
  final rows = <int, List<int>>{};
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      if (isInk(x, y)) {
        count++;
        minX = x < minX ? x : minX;
        maxX = x > maxX ? x : maxX;
        minY = y < minY ? y : minY;
        maxY = y > maxY ? y : maxY;
        rows.putIfAbsent(y, () => []).add(x);
      }
    }
  }
  if (count == 0) {
    throw TestFailure(
      'No ink in the icon rectangle $iconRect: nothing is painted there.',
    );
  }
  final boxArea = (maxX - minX + 1) * (maxY - minY + 1);
  if (count / boxArea > 0.85) {
    throw TestFailure(
      'The icon in $iconRect is a filled box, not a chevron (${(100 * count / boxArea).round()}% of its '
      'bounding box is ink). The icon font is probably not loaded: call loadMaterialIcons() first.',
    );
  }

  double meanX(Iterable<int> ys) {
    var sum = 0, n = 0;
    for (final y in ys) {
      for (final x in rows[y] ?? const <int>[]) {
        sum += x;
        n++;
      }
    }
    return n == 0 ? double.nan : sum / n;
  }

  // ">" : the ends of the strokes (top and bottom rows) are at the back, the tip is in the middle row.
  final span = maxY - minY + 1;
  final third = span ~/ 3;
  final top = meanX([for (var y = minY; y < minY + third; y++) y]);
  final bottom = meanX([for (var y = maxY - third + 1; y <= maxY; y++) y]);
  final middle = meanX([for (var y = minY + third; y <= maxY - third; y++) y]);
  final ends = (top + bottom) / 2;
  final shift = (middle - ends) / pixelRatio; // logical pixels
  if (shift.abs() < 0.5) {
    throw TestFailure(
      'The glyph in $iconRect has no tip: its middle is ${shift.toStringAsFixed(2)} dp from its ends. '
      'It is not a chevron, or the icon font is not loaded (call loadMaterialIcons() first).',
    );
  }
  return shift > 0 ? ChevronDirection.right : ChevronDirection.left;
}
