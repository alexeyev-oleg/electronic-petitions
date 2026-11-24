// Stage 3.4a: status chips follow the unified palette (docs/design/style.md, Statuses).
// Every status key maps to a meaning whose dark text on its light tint is >= 4.5:1,
// an unknown key falls back to neutral, and AppStatusChip really uses those colours.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/app/localization/app_localizations.dart';
import 'package:inspector_app/app/theme/app_theme.dart';
import 'package:inspector_app/app/theme/design_tokens.dart';
import 'package:inspector_app/core/widgets/app_status_chip.dart';

const _minContrast = 4.5;

double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('every status key resolves to a meaning with fg on bg >= 4.5:1', () {
    final keys = <String>{
      ...DsStatus.keyMeaning.keys,
      'submitted',
      'submitted_with_media',
      'something_unknown',
      '',
    };
    for (final key in keys) {
      final c = DsStatus.colorsOf(key);
      expect(
        _contrast(c.fg, c.bg),
        greaterThanOrEqualTo(_minContrast),
        reason: 'status "$key"',
      );
    }
    for (final meaning in DsStatusMeaning.values) {
      final c = DsStatus.byMeaning[meaning]!;
      expect(
        _contrast(c.fg, c.bg),
        greaterThanOrEqualTo(_minContrast),
        reason: '$meaning',
      );
    }
  });

  test(
    'the new report statuses read as "review"; an unknown key is neutral',
    () {
      expect(DsStatus.meaningOf('submitted'), DsStatusMeaning.review);
      expect(
        DsStatus.meaningOf('submitted_with_media'),
        DsStatusMeaning.review,
      );
      expect(DsStatus.meaningOf('something_unknown'), DsStatusMeaning.neutral);
      expect(DsStatus.meaningOf(' Published '), DsStatusMeaning.active);
    },
  );

  for (final locale in ['en', 'he', 'ru', 'ar']) {
    testWidgets('AppStatusChip uses the meaning colours ($locale)', (
      tester,
    ) async {
      const keys = [
        'draft',
        'triage',
        'published',
        'resolved',
        'rejected',
        'submitted',
        'something_unknown',
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(),
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Column(
              children: [for (final k in keys) AppStatusChip(status: k)],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final chips = tester.widgetList<Chip>(find.byType(Chip)).toList();
      expect(chips.length, keys.length);
      for (var i = 0; i < keys.length; i++) {
        final colors = DsStatus.colorsOf(keys[i]);
        expect(chips[i].backgroundColor, colors.bg, reason: keys[i]);
        expect(chips[i].labelStyle?.color, colors.fg, reason: keys[i]);
        expect(
          chips[i].side,
          BorderSide.none,
          reason: 'no border on a status chip',
        );
      }
    });
  }
}
