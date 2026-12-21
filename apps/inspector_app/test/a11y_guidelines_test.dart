// Stage 3.5a: the main screens of the inspector app meet Flutter's accessibility guidelines
// in all four languages: text contrast (textContrastGuideline, measured on the rendered
// frame), tap target size (androidTapTargetGuideline, 48 x 48 dp) and tap target labels
// (labeledTapTargetGuideline). A failing screen is a real finding: do not weaken the check.
// Since stage 7.3b.4 every tap target is also measured by our own walk of the semantics tree
// (support/tap_sizes.dart): Flutter's guideline skips a target that touches the edge of the screen or
// of a scrollable, ours does not (docs/ci.md). A test that finds the router's error page instead of
// the screen fails with a clear message.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inspector_app/app/localization/app_localizations.dart';
import 'package:inspector_app/app/theme/app_theme.dart';
import 'package:inspector_app/features/auth/application/auth_controller.dart';
import 'package:inspector_app/features/auth/application/mock_inspector_auth_repository.dart';
import 'package:inspector_app/features/auth/presentation/screens/login_screen.dart';
import 'package:inspector_app/features/dispatch/presentation/screens/dispatch_queue_screen.dart';
import 'package:inspector_app/features/dispatch/presentation/screens/dispatch_task_detail_screen.dart';
import 'package:inspector_app/features/help/presentation/screens/accessibility_statement_screen.dart';
import 'package:inspector_app/features/help/presentation/screens/help_screen.dart';
import 'package:inspector_app/features/home/presentation/screens/home_screen.dart';
import 'package:inspector_app/features/triage/application/inspector_triage_action.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_queue_screen.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_report_detail_screen.dart';
import 'package:inspector_app/shared/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/queues_ready.dart';
import 'support/tap_sizes.dart';

const _locales = ['ru', 'en', 'he', 'ar'];

class _Screen {
  const _Screen(
    this.name,
    this.build, {
    this.dispatch = false,
    this.signedIn = false,
  });
  final String name;
  final Widget Function() build;

  /// The inspector is signed in first. The home screen sends a signed-out user to /login, a route
  /// this test's router does not have: until stage 7.3b.4 the "home" case measured the router's error
  /// page and not the home screen.
  final bool signedIn;

  /// Move report e1 into the dispatch queue first (the field task card needs it).
  final bool dispatch;
}

final _screens = <_Screen>[
  _Screen('login', () => const LoginScreen()),
  _Screen('home', () => const HomeScreen(), signedIn: true),
  _Screen('triage queue', () => const TriageQueueScreen()),
  _Screen('report card', () => const TriageReportDetailScreen(reportId: 'e1')),
  _Screen(
    'field task card',
    () => const DispatchTaskDetailScreen(taskId: 'e1'),
    dispatch: true,
  ),
  _Screen(
    'field visits list',
    () => const DispatchQueueScreen(),
    dispatch: true,
  ),
  _Screen('help', () => const HelpScreen()),
  _Screen(
    'accessibility statement',
    () => const AccessibilityStatementScreen(),
  ),
];

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 50));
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
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);
        // The queue provider loads the mock seed itself (real async): wait for it.
        await tester.runAsync(() async {
          if (screen.signedIn) {
            final auth = container.read(authControllerProvider);
            await auth.ensureInitialized();
            await auth.signIn(
              email: MockInspectorCredentials.email,
              password: MockInspectorCredentials.password,
            );
          }
          final triage = await awaitQueuesLoaded(container);
          if (screen.dispatch) {
            await triage.applyAction(
              reportId: 'e1',
              action: InspectorTriageAction.dispatchTask,
            );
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
        expectNoErrorPage(tester, '${screen.name} ($code)');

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

        // Own measurement without the edge exception (support/tap_sizes.dart), on a tall view.
        tester.view.physicalSize = const Size(411 * 3, 3000 * 3);
        await tester.pump(const Duration(milliseconds: 300));
        final small = await smallTapTargets(tester);
        expect(
          small,
          isEmpty,
          reason:
              '${screen.name} ($code): tap targets under 48 dp, edge included',
        );
      });
    }
  }
}
