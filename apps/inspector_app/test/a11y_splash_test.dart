// Stage 7.3b.3b: the splash screen of the inspector app (shown for 0.9 s) meets the same three
// accessibility guidelines as the other screens: text contrast, 48 dp tap targets, tap labels, in
// four languages. The older a11y_guidelines_test.dart covers the eight other screens; the splash is
// a separate file because it moves on by itself after 0.9 s. A failing screen is a real finding.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inspector_app/app/localization/app_localizations.dart';
import 'package:inspector_app/app/theme/app_theme.dart';
import 'package:inspector_app/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:inspector_app/shared/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/tap_sizes.dart';

void main() {
  for (final code in const ['ru', 'en', 'he', 'ar']) {
    testWidgets('splash ($code): contrast, tap size, tap labels', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        tester.view.physicalSize = const Size(411 * 3, 900 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);
        // The splash goes to /login (signed out) after 0.9 s: the stub keeps that route valid.
        final router = GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
            GoRoute(
              path: '/login',
              builder: (_, __) => const Scaffold(body: SizedBox()),
            ),
          ],
        );
        addTearDown(router.dispose);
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
              routerConfig: router,
            ),
          ),
        );
        // 300 ms: the screen is drawn and has not moved on yet (it does after 0.9 s).
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(SplashScreen), findsOneWidget);
        expectNoErrorPage(tester, 'splash ($code)');

        final problems = <String>[];
        for (final entry in {
          'textContrastGuideline': textContrastGuideline,
          'androidTapTargetGuideline': androidTapTargetGuideline,
          'labeledTapTargetGuideline': labeledTapTargetGuideline,
        }.entries) {
          final result = await entry.value.evaluate(tester);
          if (!result.passed) {
            problems.add('${entry.key}: ${result.reason}');
          }
        }
        expect(problems, isEmpty);

        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 1));
      } finally {
        semantics.dispose();
      }
    });
  }
}
