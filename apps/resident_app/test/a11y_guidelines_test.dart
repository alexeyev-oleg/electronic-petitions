// Stage 3.5a: the main screens of the resident app meet Flutter's accessibility guidelines
// in all four languages: text contrast (textContrastGuideline, measured on the rendered
// frame), tap target size (androidTapTargetGuideline, 48 x 48 dp) and tap target labels
// (labeledTapTargetGuideline). A failing screen is a real finding: do not weaken the check.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/features/auth/application/auth_controller.dart';
import 'package:resident_app/features/auth/presentation/screens/auth_gate_screen.dart';
import 'package:resident_app/features/help/presentation/screens/accessibility_statement_screen.dart';
import 'package:resident_app/features/help/presentation/screens/help_screen.dart';
import 'package:resident_app/features/home/presentation/screens/home_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_detail_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petitions_list_screen.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/mock_auth_repository.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _locales = ['ru', 'en', 'he', 'ar'];

class _Screen {
  const _Screen(this.name, this.build, {this.signedIn = true});
  final String name;
  final Widget Function() build;
  final bool signedIn;
}

final _screens = <_Screen>[
  _Screen('login', () => const AuthGateScreen(), signedIn: false),
  _Screen('home', () => const HomeScreen()),
  _Screen('petitions list', () => const PetitionsListScreen()),
  _Screen('petition card', () => const PetitionDetailScreen(petitionId: 'p2')),
  _Screen('help', () => const HelpScreen()),
  _Screen(
    'accessibility statement',
    () => const AccessibilityStatementScreen(),
  ),
];

/// The mock seed loads through real async I/O and shows a spinner meanwhile.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    // at least 1 s of fake time: the mock repository answers after a 350 ms timer
    if (i > 20 && find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  // Not pumpAndSettle: a looping animation (cursor, shimmer) would never let it finish.
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  for (final code in _locales) {
    for (final screen in _screens) {
      testWidgets('${screen.name} ($code): contrast, tap size, tap labels', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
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
        // Initialise the session before the screen exists: AuthGateScreen would otherwise
        // notify the provider while the tree is building.
        await tester.runAsync(() async {
          final auth = container.read(authControllerProvider);
          await auth.ensureInitialized();
          if (screen.signedIn) {
            await auth.signIn(email: 'resident@haifa.mock', password: 'x');
          }
        });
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
                  GoRoute(path: '/', builder: (_, __) => screen.build()),
                ],
              ),
            ),
          ),
        );
        await _settle(tester);

        // All three guidelines are evaluated, so one failure does not hide the others.
        final problems = <String>[];
        try {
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
        } finally {
          semantics.dispose(); // must be released inside the test body
        }
        expect(problems, isEmpty);
      });
    }
  }
}
