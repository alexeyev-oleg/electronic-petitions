// Stage 6.1: the accessibility statement inside the resident app. It opens from the
// Settings menu, shows every section and the "to be confirmed" chips in all four
// languages at 360 dp without overflow, and every text exists in every language.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/core/constants/app_links.dart';
import 'package:resident_app/features/help/presentation/screens/accessibility_statement_screen.dart';
import 'package:resident_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/mock_auth_repository.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _langs = ['ru', 'en', 'he', 'ar'];

Future<void> _pump(
  WidgetTester tester,
  String code,
  Widget Function() home, {
  double height = 800,
}) async {
  tester.view.physicalSize = Size(360 * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      authRepositoryProvider.overrideWithValue(
        MockAuthRepository(delay: Duration.zero),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(arabicText: code == 'ar'),
        locale: Locale(code),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, __) => home()),
            GoRoute(
              path: '/profile/help/accessibility',
              builder: (_, __) => const AccessibilityStatementScreen(),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  test(
    'every statement text exists in all four languages and is not the English one',
    () {
      final table = AppLocalizations.debugTable;
      final keys = table['en']!.keys
          .where((k) => k.startsWith('a11yStmt'))
          .toList();
      expect(keys.length, greaterThan(20));
      for (final code in _langs) {
        for (final key in keys) {
          final value = table[code]![key];
          expect(value, isNotNull, reason: '$code is missing $key');
          expect(value, isNotEmpty);
          if (code != 'en' && !{'a11yStmtDate'}.contains(key)) {
            expect(
              value,
              isNot(table['en']![key]),
              reason: '$code $key is still English',
            );
          }
        }
      }
    },
  );

  test('Hebrew marks open details "להשלמה", not the ambiguous "בבירור"', () {
    expect(AppLocalizations(const Locale('he')).a11yStmtPending, 'להשלמה');
  });

  for (final code in _langs) {
    testWidgets('opens from the Settings menu ($code)', (tester) async {
      await _pump(tester, code, () => const SettingsScreen(), height: 2400);
      final l10n = AppLocalizations(Locale(code));
      final tile = find.text(l10n.a11yStmtTitle);
      expect(tile, findsOneWidget);
      await tester.tap(tile);
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(AccessibilityStatementScreen), findsOneWidget);
      expect(find.text(l10n.a11yStmtIntro), findsOneWidget);
    });

    testWidgets(
      'all sections and the notice at 360 dp without overflow ($code)',
      (tester) async {
        // a tall window builds the whole list at once
        await _pump(
          tester,
          code,
          () => const AccessibilityStatementScreen(),
          height: 6000,
        );
        final l10n = AppLocalizations(Locale(code));
        for (final text in [
          l10n.a11yStmtIntro,
          l10n.a11yStmtNotice,
          l10n.a11yStmtSecDone,
          l10n.a11yStmtDone1,
          l10n.a11yStmtDone4,
          l10n.a11yStmtSecChecked,
          l10n.a11yStmtChecked,
          l10n.a11yStmtSecLimits,
          l10n.a11yStmtLim1,
          l10n.a11yStmtLim5,
          l10n.a11yStmtSecReport,
          l10n.a11yStmtReport,
          l10n.a11yStmtSecCoord,
          l10n.a11yStmtSecDate,
          l10n.a11yStmtSiteLead,
        ]) {
          expect(find.text(text), findsOneWidget, reason: text);
        }
        expect(
          find.byKey(AccessibilityStatementScreen.noticeKey),
          findsOneWidget,
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'no overflow or layout error',
        );
      },
    );

    testWidgets('five "to be confirmed" chips ($code)', (tester) async {
      await _pump(
        tester,
        code,
        () => const AccessibilityStatementScreen(),
        height: 6000,
      );
      final l10n = AppLocalizations(Locale(code));
      // 2 contact fields + 3 coordinator fields
      expect(find.widgetWithText(Chip, l10n.a11yStmtPending), findsNWidgets(5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the site link shows the address at a readable size ($code)', (
      tester,
    ) async {
      await _pump(
        tester,
        code,
        () => const AccessibilityStatementScreen(),
        height: 6000,
      );
      final shown = AppLinks.accessibilityStatementDisplay;
      final button = find.widgetWithText(TextButton, shown);
      expect(button, findsOneWidget);
      expect(
        find.ancestor(of: find.text(shown), matching: find.byType(FittedBox)),
        findsNothing,
        reason: 'the address is not scaled down to fit one line',
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == shown,
        ),
      );
      expect(paragraph.text.toPlainText(), shown);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(paragraph.text.style?.fontSize ?? 14, greaterThanOrEqualTo(12));
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      expect(tester.getRect(find.text(shown)).right, lessThanOrEqualTo(360));
      expect(
        tester.widget<Text>(find.text(shown)).textDirection,
        TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
