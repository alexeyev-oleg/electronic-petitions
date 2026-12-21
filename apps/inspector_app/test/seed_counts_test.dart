// Numbers on the home screen and rows of the lists, checked against a count made from the demo
// data itself (shared/mock/seed.json) by the rules written in the documentation, not by the
// expressions the app uses (queue_counters_test.dart checks that the app agrees with itself;
// this one checks that it is right).
//
// Where each rule comes from:
// - "New reports" holds the open reports: status `triage` or `review_required`
//   (docs/mobile/user-guides/inspector-triage.md, "Open the Triage Queue"; statuses: docs/content/glossary.md).
// - "Location not confirmed" is the part of the queue whose reliability is `low_geo_confidence`
//   (docs/content/glossary.md, "Report reliability values"; docs/mobile/user-guides/inspector-triage.md).
// - Field visits: Assigned = `dispatch_task`, On site = `field_in_progress`, Completed = the three outcomes
//   `validated_warning`, `validated_fine`, `validated_no_action` (the bare `validated` of the glossary is a
//   general status, not an outcome)
//   (docs/mobile/user-guides/inspector-dispatch.md); "All" is their sum.
// - Titles of the rows are the localized titles of the seed.
// Rows are counted on a phone-high screen with scrolling and a tap check (support/count_rows.dart).
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/features/dispatch/application/dispatch_controller.dart';
import 'package:inspector_app/features/triage/application/triage_controller.dart';

import 'support/app_harness.dart';
import 'support/count_rows.dart';

class _Report {
  _Report(this.id, this.status, this.trust, this.titles);

  final String id;
  final String status;
  final String trust;
  final Map<String, String> titles;
}

List<_Report> _seed() {
  final json =
      jsonDecode(File('../../shared/mock/seed.json').readAsStringSync())
          as Map<String, dynamic>;
  return [
    for (final e in json['enforcement'] as List<dynamic>)
      _Report(
        e['id'] as String,
        e['status'] as String,
        e['trustLabel'] as String,
        (e['title'] as Map<String, dynamic>).cast<String, String>(),
      ),
  ];
}

bool _inQueue(_Report r) =>
    r.status == 'triage' || r.status == 'review_required';
bool _lowGeo(_Report r) => r.trust == 'low_geo_confidence';

Set<String> _titles(Iterable<_Report> rows, String code) => {
  for (final r in rows) r.titles[code]!,
};

const _locales = ['ru', 'en', 'he', 'ar'];

/// Outcomes of a field visit (docs/content/glossary.md; the docs of the visits list only these).
const _outcomes = {
  'validated_warning',
  'validated_fine',
  'validated_no_action',
};

void main() {
  final seed = _seed();

  test('the count itself reads the seed (not 0 = 0 after a broken read)', () {
    // The current demo data: e1, e2, e3 wait in the queue (one with an unconfirmed location),
    // e4 is a visit that has been assigned.
    expect(seed.map((r) => r.id), ['e1', 'e2', 'e3', 'e4']);
    // A row is told from the others by its title (support/count_rows.dart), so titles must not repeat.
    for (final code in _locales) {
      expect(
        seed.map((r) => r.titles[code]).toSet().length,
        seed.length,
        reason:
            'two reports have the same title in $code: their rows would count as one',
      );
    }
    expect(seed.where(_inQueue).length, 3);
    expect(seed.where((r) => _inQueue(r) && _lowGeo(r)).length, 1);
    expect(seed.where((r) => r.status == 'dispatch_task').length, 1);
    expect(seed.where((r) => r.status == 'field_in_progress').length, 0);
    expect(seed.where((r) => _outcomes.contains(r.status)).length, 0);
  });

  for (final code in _locales) {
    testWidgets('home tiles equal the count from the seed ($code)', (
      tester,
    ) async {
      final app = await startApp(tester, code);
      expect(app.tile('newReports'), seed.where(_inQueue).length);
      expect(
        app.tile('lowTrust'),
        seed.where((r) => _inQueue(r) && _lowGeo(r)).length,
      );
      expect(
        app.tile('assigned'),
        seed.where((r) => r.status == 'dispatch_task').length,
      );
      expect(
        app.tile('completed'),
        seed.where((r) => _outcomes.contains(r.status)).length,
      );
      final queue = seed.where(_inQueue).length;
      expect(find.text(app.l10n.newReportsWaiting(queue)), findsOneWidget);
    });

    testWidgets(
      'the lists show the rows of the seed, reachable on a phone ($code)',
      (tester) async {
        final app = await startApp(tester, code, height: 640);
        final cards = find.byType(Card);

        // New reports: every combination of the status and reliability filters
        await app.open('/triage');
        final triage = app.container.read(triageControllerProvider);
        final statuses = {
          TriageStatusFilter.all: (_Report r) => true,
          TriageStatusFilter.triage: (_Report r) => r.status == 'triage',
          TriageStatusFilter.reviewRequired: (_Report r) =>
              r.status == 'review_required',
        };
        final trusts = {
          TriageTrustFilter.all: (_Report r) => true,
          TriageTrustFilter.standard: (_Report r) => r.trust == 'standard',
          TriageTrustFilter.lowGeoConfidence: _lowGeo,
        };
        for (final s in statuses.entries) {
          for (final t in trusts.entries) {
            triage.setStatusFilter(s.key);
            triage.setTrustFilter(t.key);
            await tester.pump();
            final expected = seed.where(
              (r) => _inQueue(r) && s.value(r) && t.value(r),
            );
            expect(
              find.text(app.l10n.queueCountLabel(expected.length)),
              findsOneWidget,
              reason: 'count above the list: ${s.key} ${t.key}',
            );
            final shown = await rowsOnScreen(tester, cards);
            expect(
              shown.reachable,
              _titles(expected, code),
              reason: '${s.key} ${t.key}',
            );
            expect(
              shown.present,
              shown.reachable,
              reason: 'every row can be tapped',
            );
          }
        }
        triage.setStatusFilter(TriageStatusFilter.all);
        triage.setTrustFilter(TriageTrustFilter.all);

        // Field visits
        await app.back();
        await app.open('/dispatch');
        final dispatch = app.container.read(dispatchControllerProvider);
        final visits = {
          DispatchStatusFilter.all: (_Report r) =>
              r.status == 'dispatch_task' ||
              r.status == 'field_in_progress' ||
              _outcomes.contains(r.status),
          DispatchStatusFilter.assigned: (_Report r) =>
              r.status == 'dispatch_task',
          DispatchStatusFilter.inField: (_Report r) =>
              r.status == 'field_in_progress',
          DispatchStatusFilter.completed: (_Report r) =>
              _outcomes.contains(r.status),
        };
        for (final f in visits.entries) {
          dispatch.setStatusFilter(f.key);
          await tester.pump();
          final expected = seed.where(f.value);
          expect(
            find.text(app.l10n.dispatchCountLabel(expected.length)),
            findsOneWidget,
            reason: 'count above the visits: ${f.key}',
          );
          final shown = await rowsOnScreen(tester, cards);
          expect(shown.reachable, _titles(expected, code), reason: '${f.key}');
          expect(
            shown.present,
            shown.reachable,
            reason: 'every visit can be tapped',
          );
        }
      },
    );
  }
}
