// Stage 3.4c: inspector app screens follow the unified style.
// - menu paths separate steps with a chevron and spaces, never an arrow (Rubik has no
//   arrows): " › " in ru/en; in he/ar " ‹ " (bidi does not mirror the chevron in running
//   text, so the RTL languages write the left-pointing one);
// - Arabic running text gets the 1.7 line height, headings keep the scale, and
//   app.dart really passes it by locale;
// - the status chip on a detail screen sits at the start edge (left in LTR, right in RTL).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/app/localization/app_localizations.dart';
import 'package:inspector_app/app/theme/app_theme.dart';
import 'package:inspector_app/app/theme/design_tokens.dart';
import 'package:inspector_app/core/widgets/app_status_chip.dart';
import 'package:inspector_app/features/dispatch/presentation/screens/dispatch_task_detail_screen.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_report_detail_screen.dart';
import 'package:inspector_app/features/triage/application/inspector_triage_action.dart';
import 'package:inspector_app/features/triage/application/triage_controller.dart';
import 'package:inspector_app/shared/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _codes = ['en', 'he', 'ru', 'ar'];

Widget _app(ProviderContainer container, String code, Widget home) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.build(),
        locale: Locale(code),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: home,
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('menu paths use the chevron', () {
    const chevron = {'ru': '›', 'en': '›', 'he': '‹', 'ar': '‹'};
    for (final code in _codes) {
      test(
        '$code: menu paths have "${chevron[code]}" with spaces and no arrows',
        () {
          final l10n = AppLocalizations(Locale(code));
          final own = chevron[code]!;
          final other = own == '›' ? '‹' : '›';
          for (final text in [l10n.faqAnswerSync, l10n.demoLoadFromFileHelp]) {
            expect(text, contains(' $own '));
            expect(text, isNot(contains(other)));
            expect(text, isNot(contains('→')));
            expect(text, isNot(contains('←')));
          }
        },
      );
    }

    test('no string of any language carries an arrow', () {
      for (final entry in AppLocalizations.debugTable.entries) {
        for (final value in entry.value.entries) {
          expect(
            value.value,
            isNot(matches(RegExp('[→←]'))),
            reason: '${entry.key}.${value.key}',
          );
        }
      }
    });
  });

  test('home title is the short "Home" in every language', () {
    const expected = {
      'ru': 'Главная',
      'en': 'Home',
      'he': 'בית',
      'ar': 'الرئيسية',
    };
    for (final entry in expected.entries) {
      expect(
        AppLocalizations(Locale(entry.key)).inspectorHomeTitle,
        entry.value,
      );
    }
  });

  group('Arabic line height', () {
    test(
      'body text 1.7 in Arabic, headings and the default theme unchanged',
      () {
        final arabic = AppTheme.build(arabicText: true).textTheme;
        final other = AppTheme.build().textTheme;
        expect(arabic.bodyLarge!.height, DsFont.arabicLineHeight);
        expect(arabic.bodyMedium!.height, DsFont.arabicLineHeight);
        expect(arabic.bodySmall!.height, DsFont.arabicLineHeight);
        expect(arabic.headlineSmall!.height, other.headlineSmall!.height);
        expect(arabic.titleMedium!.height, other.titleMedium!.height);
        expect(other.bodyLarge!.height, 24 / 16);
      },
    );
  });

  group('status chip at the start edge on detail screens', () {
    for (final code in ['ru', 'he']) {
      for (final dispatch in [false, true]) {
        final name = dispatch ? 'dispatch task' : 'report';
        testWidgets('$name ($code)', (tester) async {
          tester.view.physicalSize = const Size(411 * 3, 900 * 3);
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);
          SharedPreferences.setMockInitialValues({});
          final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
          final container = ProviderContainer(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          );
          addTearDown(container.dispose);
          // The provider loads the queue itself (real async); let it finish first.
          await tester.runAsync(() async {
            final triage = container.read(triageControllerProvider);
            await Future<void>.delayed(const Duration(milliseconds: 800));
            if (dispatch) {
              // move a seed report into the dispatch queue
              await triage.applyAction(
                reportId: 'e1',
                action: InspectorTriageAction.dispatchTask,
              );
            }
          });
          await tester.pumpWidget(
            _app(
              container,
              code,
              dispatch
                  ? const DispatchTaskDetailScreen(taskId: 'e1')
                  : const TriageReportDetailScreen(reportId: 'e1'),
            ),
          );
          await _settle(tester);
          final chip = find.byType(AppStatusChip);
          expect(chip, findsOneWidget);
          final rect = tester.getRect(chip);
          if (code == 'he') {
            expect(
              rect.right,
              closeTo(411 - 16, 1.0),
              reason: 'RTL: chip at the right edge',
            );
          } else {
            expect(
              rect.left,
              closeTo(16, 1.0),
              reason: 'LTR: chip at the left edge',
            );
          }
          expect(rect.width, lessThan(300), reason: 'chip is not stretched');
        });
      }
    }
  });
}
