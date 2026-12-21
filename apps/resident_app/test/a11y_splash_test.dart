// Stage 7.3b.3b: the splash screen (the first screen of the app, shown for 1.2 s) meets the same three
// accessibility guidelines as the other screens: text contrast, 48 dp tap targets, tap labels, in
// four languages. It is a separate file because the screen moves on by itself after 1.2 s, and the
// shared helper of the other screens waits longer than that. A failing screen is a real finding.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/router/app_router.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/features/auth/application/auth_controller.dart';
import 'package:resident_app/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/mock_auth_repository.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/app_harness.dart' show testLocales;
import 'support/tap_sizes.dart';

void main() {
  for (final code in testLocales) {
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
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(
              MockAuthRepository(delay: Duration.zero),
            ),
          ],
        );
        addTearDown(container.dispose);
        final auth = container.read(authControllerProvider);
        await tester.runAsync(auth.ensureInitialized);
        final router = buildAppRouter(auth: auth, initialLocation: '/');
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
        // 300 ms: the screen is drawn and has not moved on yet (it does after 1.2 s).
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

        // Let the screen finish its own timer, so no timer is left pending.
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 1));
      } finally {
        semantics.dispose();
      }
    });
  }
}
