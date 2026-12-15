// Shared set-up of the stage 6.6 widget tests: a signed-in inspector, the real demo data,
// real screens behind a router, a 360 dp phone.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inspector_app/app/localization/app_localizations.dart';
import 'package:inspector_app/app/theme/app_theme.dart';
import 'package:inspector_app/features/auth/application/auth_controller.dart';
import 'package:inspector_app/features/auth/application/mock_inspector_auth_repository.dart';
import 'package:inspector_app/features/dispatch/presentation/screens/dispatch_queue_screen.dart';
import 'package:inspector_app/features/dispatch/presentation/screens/dispatch_task_detail_screen.dart';
import 'package:inspector_app/features/home/presentation/screens/home_screen.dart';
import 'package:inspector_app/features/triage/application/inspector_triage_action.dart';
import 'package:inspector_app/features/triage/application/triage_controller.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_queue_screen.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_report_detail_screen.dart';
import 'package:inspector_app/shared/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const testLocales = ['ru', 'en', 'he', 'ar'];

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }
}

class TestApp {
  TestApp(this.tester, this.l10n, this.router, this.container);

  final WidgetTester tester;
  final AppLocalizations l10n;
  final GoRouter router;
  final ProviderContainer container;

  Future<void> open(String path) async {
    router.push(path);
    await settle(tester);
  }

  Future<void> back() async {
    router.pop();
    await settle(tester);
  }

  Future<void> tap(Finder finder) async {
    await tester.tap(finder.first);
    await settle(tester);
  }

  /// A number on a home tile: newReports, lowTrust, assigned, completed.
  int tile(String id) => int.parse(
    tester.widget<Text>(find.byKey(ValueKey('home-tile-$id-value'))).data!,
  );

  Finder tileFinder(String id) => find.byKey(ValueKey('home-tile-$id'));

  /// Rows drawn in the open list.
  int get cards => find.byType(Card).evaluate().length;

  /// A report action taken directly on the data (as the card buttons do after the code).
  Future<void> act(String id, InspectorTriageAction action) async {
    await tester.runAsync(
      () => container
          .read(triageControllerProvider)
          .applyAction(reportId: id, action: action),
    );
    await settle(tester);
  }
}

Future<TestApp> startApp(WidgetTester tester, String code) async {
  tester.view.physicalSize = const Size(360 * 3, 2400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  await tester.runAsync(() async {
    final auth = container.read(authControllerProvider);
    await auth.ensureInitialized();
    await auth.signIn(
      email: MockInspectorCredentials.email,
      password: MockInspectorCredentials.password,
    );
    container.read(triageControllerProvider);
    await Future<void>.delayed(const Duration(milliseconds: 800));
  });
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/triage', builder: (_, __) => const TriageQueueScreen()),
      GoRoute(
        path: '/triage/:reportId',
        builder: (_, state) => TriageReportDetailScreen(
          reportId: state.pathParameters['reportId']!,
        ),
      ),
      GoRoute(
        path: '/dispatch',
        builder: (_, __) => const DispatchQueueScreen(),
      ),
      GoRoute(
        path: '/dispatch/:taskId',
        builder: (_, state) =>
            DispatchTaskDetailScreen(taskId: state.pathParameters['taskId']!),
      ),
    ],
  );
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
  await settle(tester);
  return TestApp(tester, AppLocalizations(Locale(code)), router, container);
}
