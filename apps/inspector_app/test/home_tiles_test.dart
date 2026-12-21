// Stage 6.6: the home screen of the inspector app follows the mockup. Four tiles of one width
// (2 x 2); each opens its own list with the filter it counts, and the number on the tile is the
// number of cards drawn in that list. The two link rows state their numbers in correct language.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/app/localization/app_localizations.dart';
import 'package:inspector_app/features/dispatch/application/dispatch_controller.dart';
import 'package:inspector_app/features/triage/application/inspector_triage_action.dart';
import 'package:inspector_app/features/triage/application/triage_controller.dart';

import 'support/app_harness.dart';

void main() {
  for (final code in testLocales) {
    testWidgets('a tile opens its list with its filter, tile = rows ($code)', (
      tester,
    ) async {
      final app = await startApp(tester, code);
      final l10n = app.l10n;
      // one visit is finished, so every tile has something to open
      await app.act('e4', InspectorTriageAction.validateWarning);
      await app.act('e1', InspectorTriageAction.dispatchTask);
      final triage = app.container.read(triageControllerProvider);
      final dispatch = app.container.read(dispatchControllerProvider);

      // The numbers on the tiles, read while the home screen is the open one.
      final numbers = {
        for (final id in ['newReports', 'lowTrust', 'assigned', 'completed'])
          id: app.tile(id),
      };
      expect(numbers, {
        'newReports': 2,
        'lowTrust': 1,
        'assigned': 1,
        'completed': 1,
      });

      // "New reports": the whole queue
      await app.tap(app.tileFinder('newReports'));
      expect(triage.statusFilter, TriageStatusFilter.all);
      expect(triage.trustFilter, TriageTrustFilter.all);
      expect(app.cards, numbers['newReports']);
      await app.back();

      // "Location not confirmed": the same list with the reliability filter
      await app.tap(app.tileFinder('lowTrust'));
      expect(triage.trustFilter, TriageTrustFilter.lowGeoConfidence);
      expect(app.cards, numbers['lowTrust']);
      expect(find.text(l10n.queueCountLabel(1)), findsOneWidget);
      await app.back();
      // the filter of a former visit does not stay: the first tile shows the whole queue again
      await app.tap(app.tileFinder('newReports'));
      expect(triage.trustFilter, TriageTrustFilter.all);
      expect(app.cards, 2);
      await app.back();

      // "Visit scheduled": visits, filter Assigned (e1 and nothing else: e4 is completed)
      await app.tap(app.tileFinder('assigned'));
      expect(dispatch.statusFilter, DispatchStatusFilter.assigned);
      expect(app.cards, numbers['assigned']);
      expect(find.text(l10n.dispatchCountLabel(1)), findsOneWidget);
      await app.back();

      // "Visits completed": filter Completed
      await app.tap(app.tileFinder('completed'));
      expect(dispatch.statusFilter, DispatchStatusFilter.completed);
      expect(app.cards, numbers['completed']);
      expect(find.text(l10n.dispatchCountLabel(1)), findsOneWidget);
      await app.back();

      // the rows below the tiles open the whole lists
      await app.tap(find.byKey(const ValueKey('home-row-dispatch')));
      expect(dispatch.statusFilter, DispatchStatusFilter.all);
      expect(app.cards, 2);
      await app.back();
    });

    testWidgets(
      'tiles have one width, 48 dp or more, and a name "number, caption" ($code)',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final app = await startApp(tester, code);
        final l10n = app.l10n;
        final sizes = [
          for (final id in ['newReports', 'lowTrust', 'assigned', 'completed'])
            tester.getSize(app.tileFinder(id)),
        ];
        for (final size in sizes) {
          expect(
            size.width,
            sizes.first.width,
            reason: 'tiles are of one width',
          );
          expect(size.height, greaterThanOrEqualTo(48));
        }
        final labels = {
          'newReports': l10n.kpiTriageOpen,
          'lowTrust': l10n.kpiLowTrust,
          'assigned': l10n.kpiDispatchAssigned,
          'completed': l10n.kpiDispatchDone,
        };
        for (final entry in labels.entries) {
          expect(
            find.bySemanticsLabel('${app.tile(entry.key)}, ${entry.value}'),
            findsOneWidget,
            reason: entry.key,
          );
        }
        semantics.dispose();
      },
    );
  }

  test('the verb of the home rows agrees with the number (ru, he)', () {
    final ru = AppLocalizations(const Locale('ru'));
    expect(ru.newReportsWaiting(1), '1 ждёт проверки');
    expect(ru.newReportsWaiting(3), '3 ждут проверки');
    expect(ru.newReportsWaiting(11), '11 ждут проверки');
    expect(ru.newReportsWaiting(21), '21 ждёт проверки');
    expect(
      ru.myDispatchSummary(assigned: 1, onSite: 0),
      '1 назначен, 0 на месте',
    );
    expect(
      ru.myDispatchSummary(assigned: 2, onSite: 1),
      '2 назначено, 1 на месте',
    );
    expect(
      ru.myDispatchSummary(assigned: 11, onSite: 0),
      '11 назначено, 0 на месте',
    );
    expect(
      ru.myDispatchSummary(assigned: 0, onSite: 0),
      '0 назначено, 0 на месте',
    );
    final he = AppLocalizations(const Locale('he'));
    expect(he.newReportsWaiting(1), '1 ממתין לבדיקה');
    expect(he.newReportsWaiting(3), '3 ממתינים לבדיקה');
    expect(he.myDispatchSummary(assigned: 1, onSite: 0), '1 הוקצה, 0 בשטח');
    expect(he.myDispatchSummary(assigned: 2, onSite: 0), '2 הוקצו, 0 בשטח');
    final en = AppLocalizations(const Locale('en'));
    expect(
      en.myDispatchSummary(assigned: 1, onSite: 2),
      '1 assigned, 2 on site',
    );
    final ar = AppLocalizations(const Locale('ar'));
    expect(ar.newReportsWaiting(3), '3 بانتظار المراجعة');
  });
}
