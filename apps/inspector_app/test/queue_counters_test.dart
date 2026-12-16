// Stage 6.2: every number on the inspector home screen equals the rows of the list
// (or filter) it stands for, and the count above each list equals its rows.
// A report sent to a field visit or closed as "not confirmed" leaves the new reports
// queue: it is counted nowhere in it and shown nowhere in it.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inspector_app/app/localization/app_localizations.dart';
import 'package:inspector_app/app/theme/app_theme.dart';
import 'package:inspector_app/core/utils/bidi.dart';
import 'package:inspector_app/features/auth/application/auth_controller.dart';
import 'package:inspector_app/features/auth/application/mock_inspector_auth_repository.dart';
import 'package:inspector_app/features/dispatch/application/dispatch_controller.dart';
import 'package:inspector_app/features/dispatch/presentation/screens/dispatch_queue_screen.dart';
import 'package:inspector_app/features/home/application/inspector_queue_stats.dart';
import 'package:inspector_app/features/home/presentation/screens/home_screen.dart';
import 'package:inspector_app/features/triage/application/inspector_triage_action.dart';
import 'package:inspector_app/features/triage/application/triage_controller.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_queue_screen.dart';
import 'package:inspector_app/shared/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/count_rows.dart';
import 'support/queues_ready.dart';

const _locales = ['ru', 'en', 'he', 'ar'];

/// A phone: the lists are counted on a screen this high, with scrolling.
const _phoneHeight = 640.0;

Future<ProviderContainer> _container(WidgetTester tester) async {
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
    container.read(dispatchControllerProvider);
    await awaitQueuesLoaded(container);
  });
  return container;
}

InspectorQueueStats _stats(ProviderContainer c) =>
    InspectorQueueStats.fromReports(c.read(triageControllerProvider).reports);

/// The invariant at the level of the data: tile = rows of its list or filter.
void _expectTilesEqualRows(ProviderContainer c) {
  final reports = c.read(triageControllerProvider).reports;
  final stats = _stats(c);
  List<Object> ids(Iterable<dynamic> rows) => [
    for (final r in rows) r.id as Object,
  ];
  int triage(TriageStatusFilter s, TriageTrustFilter t) =>
      TriageController.rowsFor(reports, s, t).length;
  int dispatch(DispatchStatusFilter f) =>
      DispatchController.rowsFor(reports, f).length;

  expect(
    stats.triageOpen,
    triage(TriageStatusFilter.all, TriageTrustFilter.all),
  );
  expect(
    stats.triageOpen,
    triage(TriageStatusFilter.triage, TriageTrustFilter.all) +
        triage(TriageStatusFilter.reviewRequired, TriageTrustFilter.all),
    reason: 'the filters "New" and "Needs review" add up to "All"',
  );
  expect(
    stats.lowTrust,
    triage(TriageStatusFilter.all, TriageTrustFilter.lowGeoConfidence),
  );
  expect(stats.dispatchAssigned, dispatch(DispatchStatusFilter.assigned));
  expect(stats.dispatchInField, dispatch(DispatchStatusFilter.inField));
  expect(stats.dispatchCompleted, dispatch(DispatchStatusFilter.completed));
  expect(
    dispatch(DispatchStatusFilter.all),
    stats.dispatchAssigned + stats.dispatchInField + stats.dispatchCompleted,
    reason: 'the filters of the visits list add up to "All"',
  );
  // nothing is in the queue and in the visits at once, closed reports are in neither
  final queue = ids(
    TriageController.rowsFor(
      reports,
      TriageStatusFilter.all,
      TriageTrustFilter.all,
    ),
  );
  final visits = ids(
    DispatchController.rowsFor(reports, DispatchStatusFilter.all),
  );
  expect(queue.toSet().intersection(visits.toSet()), isEmpty);
  for (final r in reports.where((r) => r.isClosed && !r.isDispatchQueueItem)) {
    expect(queue, isNot(contains(r.id)), reason: '${r.id} is closed');
  }
}

Future<void> _act(
  WidgetTester tester,
  ProviderContainer c,
  String id,
  InspectorTriageAction action,
) async {
  await tester.runAsync(
    () => c
        .read(triageControllerProvider)
        .applyAction(reportId: id, action: action),
  );
}

Future<void> _pump(
  WidgetTester tester,
  ProviderContainer container,
  String code,
  Widget Function() home, {
  // Tiles need the whole home screen; the lists are counted on a phone-high screen.
  double height = 2400,
}) async {
  tester.view.physicalSize = Size(360 * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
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
          routes: [GoRoute(path: '/', builder: (_, __) => home())],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

String _tile(WidgetTester tester, String id) =>
    tester.widget<Text>(find.byKey(ValueKey('home-tile-$id-value'))).data!;

int _visits(ProviderContainer c) => DispatchController.rowsFor(
  c.read(triageControllerProvider).reports,
  DispatchStatusFilter.all,
).length;

Future<void> _expectHomeMatchesLists(
  WidgetTester tester,
  ProviderContainer c,
  String code,
) async {
  final l10n = AppLocalizations(Locale(code));
  final stats = _stats(c);
  await _pump(tester, c, code, () => const HomeScreen());
  expect(_tile(tester, 'newReports'), '${stats.triageOpen}');
  expect(_tile(tester, 'lowTrust'), '${stats.lowTrust}');
  expect(_tile(tester, 'assigned'), '${stats.dispatchAssigned}');
  expect(_tile(tester, 'completed'), '${stats.dispatchCompleted}');
  expect(
    find.text(
      l10n.myDispatchSummary(
        assigned: stats.dispatchAssigned,
        onSite: stats.dispatchInField,
      ),
    ),
    findsOneWidget,
  );
  expect(
    find.text(l10n.newReportsWaiting(stats.triageOpen)),
    findsOneWidget,
  );

  // the new reports list: the count above it is its rows, for every filter
  await _pump(
    tester,
    c,
    code,
    () => const TriageQueueScreen(),
    height: _phoneHeight,
  );
  final triage = c.read(triageControllerProvider);
  for (final status in TriageStatusFilter.values) {
    for (final trust in TriageTrustFilter.values) {
      triage.setStatusFilter(status);
      triage.setTrustFilter(trust);
      await tester.pump();
      final rows = TriageController.rowsFor(
        triage.reports,
        status,
        trust,
      ).length;
      expect(
        find.text(l10n.queueCountLabel(rows)),
        findsOneWidget,
        reason: '$status $trust',
      );
      final shown = await rowsOnScreen(tester, find.byType(Card));
      expect(
        shown.reachable.length,
        rows,
        reason: 'rows of $status $trust that can be reached on a phone',
      );
      expect(shown.present, shown.reachable, reason: 'every row can be tapped');
    }
  }
  triage.setStatusFilter(TriageStatusFilter.all);
  triage.setTrustFilter(TriageTrustFilter.all);
  expect(triage.filteredReports.length, stats.triageOpen);

  await _pump(
    tester,
    c,
    code,
    () => const DispatchQueueScreen(),
    height: _phoneHeight,
  );
  final dispatch = c.read(dispatchControllerProvider);
  for (final filter in DispatchStatusFilter.values) {
    dispatch.setStatusFilter(filter);
    await tester.pump();
    final rows = DispatchController.rowsFor(dispatch.reports, filter).length;
    expect(
      find.text(l10n.dispatchCountLabel(rows)),
      findsOneWidget,
      reason: '$filter',
    );
    final shown = await rowsOnScreen(tester, find.byType(Card));
    expect(
      shown.reachable.length,
      rows,
      reason: 'rows of $filter that can be reached on a phone',
    );
    expect(shown.present, shown.reachable, reason: 'every row can be tapped');
  }
  // every filter chip carries the number of rows under it
  for (final filter in DispatchStatusFilter.values) {
    final chip = tester.widget<FilterChip>(
      find.byKey(ValueKey('dispatch-filter-${filter.name}')),
    );
    final rows = DispatchController.rowsFor(dispatch.reports, filter).length;
    expect(
      ((chip.label as Text).data)!.endsWith(ltrIsolate('$rows')),
      isTrue,
      reason: 'chip $filter shows $rows',
    );
  }
  dispatch.setStatusFilter(DispatchStatusFilter.all);
}

void main() {
  testWidgets(
    'fresh demo data: 3 new, 1 location not confirmed, 1 visit, 0 on site, 0 done',
    (tester) async {
      final c = await _container(tester);
      final s = _stats(c);
      expect(
        [
          s.triageOpen,
          s.lowTrust,
          s.dispatchAssigned,
          s.dispatchInField,
          s.dispatchCompleted,
          _visits(c),
        ],
        [3, 1, 1, 0, 0, 1],
      );
      // the new reports list shows the same 3, not 4: the report that is already a visit is not in it
      expect(c.read(triageControllerProvider).filteredReports.length, 3);
      _expectTilesEqualRows(c);
    },
  );

  testWidgets(
    '"not confirmed", a field visit and a visit outcome keep every number equal to its list',
    (tester) async {
      final c = await _container(tester);
      await _act(tester, c, 'e1', InspectorTriageAction.markInvalid);
      _expectTilesEqualRows(c);
      expect(
        _stats(c).triageOpen,
        2,
        reason: '"not confirmed" closes the report: it leaves the queue',
      );
      expect(
        c.read(triageControllerProvider).filteredReports.map((r) => r.id),
        isNot(contains('e1')),
      );

      await _act(tester, c, 'e3', InspectorTriageAction.dispatchTask);
      _expectTilesEqualRows(c);
      expect(_stats(c).triageOpen, 1);
      expect(_stats(c).dispatchAssigned, 2);

      await _act(tester, c, 'e4', InspectorTriageAction.validateWarning);
      _expectTilesEqualRows(c);
      expect(_stats(c).dispatchCompleted, 1);
      expect(_visits(c), 2);

      await _act(tester, c, 'e2', InspectorTriageAction.markInvalid);
      _expectTilesEqualRows(c);
      expect(_stats(c).triageOpen, 0);
      expect(
        _stats(c).lowTrust,
        0,
        reason: 'a closed report is not "location not confirmed" any more',
      );
    },
  );

  for (final code in _locales) {
    testWidgets('home numbers and the counts above the lists agree ($code)', (
      tester,
    ) async {
      final c = await _container(tester);
      await _expectHomeMatchesLists(tester, c, code);
      await _act(tester, c, 'e1', InspectorTriageAction.markInvalid);
      await _act(tester, c, 'e3', InspectorTriageAction.dispatchTask);
      await _expectHomeMatchesLists(tester, c, code);
    });
  }
}
