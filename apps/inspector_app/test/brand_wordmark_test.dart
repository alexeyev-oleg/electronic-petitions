import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/core/widgets/gesher_brand_mark.dart';

// The wordmark is always LTR: in he/ar the final dot must stay at the right.
void main() {
  for (final code in ['en', 'he', 'ar']) {
    testWidgets('GesherBrandMark wordmark is LTR ($code)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(code),
          supportedLocales: [Locale(code)],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const Scaffold(body: Center(child: GesherBrandMark())),
        ),
      );
      final text = find.text('G.E.S.H.E.R.');
      expect(text, findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)).first,
      );
      expect(paragraph.textDirection, TextDirection.ltr);
      final first = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 1),
      );
      final last = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 11, extentOffset: 12),
      );
      expect(last.single.left, greaterThan(first.single.left));
    });
  }
}
