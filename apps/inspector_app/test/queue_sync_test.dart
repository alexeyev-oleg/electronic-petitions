// Stage 6.2 v2: the home numbers and the rows of the lists agree after actions taken on the
// report card, also when the field visits list was opened BEFORE the action (v1 kept a second
// copy of the data in the visits list and showed 1 row while the home screen said 2).
// The test goes through the screens: it counts the cards drawn in the lists.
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
import 'package:inspector_app/features/triage/application/triage_controller.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_queue_screen.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_report_detail_screen.dart';
import 'package:inspector_app/shared/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _locales = ['ru', 'en', 'he', 'ar'];

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }
}

class _App {
  _App(this.tester, this.l10n, this.router);
  final WidgetTester tester;
  final AppLocalizations l10n;
  final GoRouter router;

  Future<void> open(String path) async {
    router.push(path);
    await _settle(tester);
  }

  Future<void> back() async {
    router.pop();
    await _settle(tester);
  }

  /// A number on a home tile.
  int tile(String label) {
    final column = find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first;
    final text = tester
        .widget<Text>(
          find.descendant(of: column, matching: find.byType(Text)).first,
        )
        .data!;
    return int.parse(text);
  }

  /// The number in a home list row: "Field visits · 2" or "New reports · N reports".
  Finder row(String title) =>
      find.textContaining('$title · ', findRichText: true);

  Future<void> tap(Finder finder) async {
    await tester.tap(finder.first);
    await _settle(tester);
  }

  /// Rows drawn in the open list.
  int get cards => find.byType(Card).evaluate().length;

  /// Press an action button on the report card and confirm it with the demo code.
  Future<void> act(String label) async {
    await tester.tap(find.text(label));
    await _settle(tester);
    await confirmWithCode();
  }

  Future<void> confirmWithCode() async {
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.pump();
    await tester.tap(find.text(l10n.confirmSensitiveAction).last);
    await _settle(tester);
  }
}

Future<_App> _start(WidgetTester tester, String code) async {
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
    // Only the report queue is read here, as the home screen does.
    // The field visits list is NOT created in advance: the screens create it.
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
  await _settle(tester);
  return _App(tester, AppLocalizations(Locale(code)), router);
}

void main() {
  for (final code in _locales) {
    testWidgets(
      'visits opened first, then "Schedule field visit" from the report card: '
      'tile, "Field visits · N" and the rows agree ($code)',
      (tester) async {
        final app = await _start(tester, code);
        final l10n = app.l10n;

        // Demo data: one visit. Open the visits list and come back (this is what v1 got wrong).
        expect(app.tile(l10n.kpiDispatchActive), 1);
        await app.tap(app.row(l10n.dispatchQueueTitle));
        expect(app.cards, 1, reason: 'one visit in the demo data');
        await app.back();

        // Schedule a visit from the report card.
        await app.open('/triage/e3');
        await app.act(l10n.dispatchTaskAction);
        await app.back();

        expect(app.tile(l10n.kpiDispatchActive), 2);
        expect(app.row(l10n.dispatchQueueTitle), findsOneWidget);
        expect(
          find.textContaining(
            '${l10n.dispatchQueueTitle} · 2',
            findRichText: true,
          ),
          findsOneWidget,
        );

        // The list shows as many rows as the tile and the line say.
        await app.tap(app.row(l10n.dispatchQueueTitle));
        expect(
          app.cards,
          2,
          reason: 'rows of the visits list = tile "Active visits"',
        );
        expect(find.text(l10n.queueCountLabel(2)), findsOneWidget);
        await app.back();

        // A second visit: 3 everywhere.
        await app.open('/triage/e2');
        await app.act(l10n.dispatchTaskAction);
        await app.back();
        expect(app.tile(l10n.kpiDispatchActive), 3);
        await app.tap(app.row(l10n.dispatchQueueTitle));
        expect(app.cards, 3);
        expect(find.text(l10n.queueCountLabel(3)), findsOneWidget);
        await app.back();
      },
    );

    testWidgets(
      '"not confirmed" and "merge" from the report card: the new reports '
      'list, its count and the home number agree ($code)',
      (tester) async {
        final app = await _start(tester, code);
        final l10n = app.l10n;

        // Open both lists first, so both exist before the actions.
        await app.tap(app.row(l10n.dispatchQueueTitle));
        await app.back();
        await app.tap(app.row(l10n.triageQueueTitle));
        expect(app.cards, 3);
        await app.back();
        expect(app.tile(l10n.kpiTriageOpen), 3);

        await app.open('/triage/e1');
        await app.act(l10n.markInvalidAction);
        await app.back();
        expect(app.tile(l10n.kpiTriageOpen), 2);
        await app.tap(app.row(l10n.triageQueueTitle));
        expect(app.cards, 2, reason: '"not confirmed" leaves the queue');
        expect(find.text(l10n.queueCountLabel(2)), findsOneWidget);
        await app.back();

        // Merge with an existing report: the case number is asked in a window, then the code.
        await app.open('/triage/e3');
        await tester.tap(find.text(l10n.mergeCaseAction));
        await _settle(tester);
        await tester.tap(find.text(l10n.confirmSensitiveAction).last);
        await _settle(tester);
        await app.confirmWithCode();
        await app.back();
        expect(app.tile(l10n.kpiTriageOpen), 1);
        await app.tap(app.row(l10n.triageQueueTitle));
        expect(app.cards, 1);
        expect(find.text(l10n.queueCountLabel(1)), findsOneWidget);
        await app.back();

        // The visits list did not change: still the one visit.
        expect(app.tile(l10n.kpiDispatchActive), 1);
        await app.tap(app.row(l10n.dispatchQueueTitle));
        expect(app.cards, 1);
      },
    );
  }
}
