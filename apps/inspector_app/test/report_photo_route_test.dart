// Stage 6.6: the photo of a report, the address card with "Route", the "Route" link of the
// field visits list and the merge window.
//  - the photo block is there only for a report whose seed has a coverImage (only e1);
//  - "Route" is there only for a report with coordinates (e2 has none) and hands geo:<lat>,<lon>
//    to the system; if no app opened it, the web map; if that failed too, a snack bar;
//  - the merge window starts empty, shows an example in the hint, and refuses an empty field
//    inside the window.
// url_launcher is replaced by a stub platform: nothing is really launched.
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/core/widgets/report_photo.dart';
import 'package:inspector_app/core/widgets/route_button.dart';
import 'package:inspector_app/features/triage/application/inspector_triage_action.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'support/app_harness.dart';

class _StubLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  _StubLauncher(this.accepts);

  final bool Function(String url) accepts;
  @override
  LinkDelegate? get linkDelegate => null;

  final launched = <String>[];
  final modes = <PreferredLaunchMode>[];

  @override
  Future<bool> canLaunch(String url) async => accepts(url);

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    modes.add(options.mode);
    return accepts(url);
  }
}

_StubLauncher _useLauncher(bool Function(String url) accepts) {
  final original = UrlLauncherPlatform.instance;
  final stub = _StubLauncher(accepts);
  UrlLauncherPlatform.instance = stub;
  addTearDown(() => UrlLauncherPlatform.instance = original);
  return stub;
}

void main() {
  test(
    'every cover image of an enforcement report is declared in pubspec.yaml',
    () {
      final seed =
          jsonDecode(File('assets/mock/seed.json').readAsStringSync())
              as Map<String, dynamic>;
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final covers = [
        for (final item in seed['enforcement'] as List<dynamic>)
          if ((item as Map<String, dynamic>)['coverImage'] != null)
            item['coverImage'] as String,
      ];
      expect(covers, isNotEmpty);
      for (final cover in covers) {
        expect(pubspec, contains('assets/mock/$cover'), reason: cover);
        expect(File('assets/mock/$cover').existsSync(), isTrue, reason: cover);
      }
    },
  );

  for (final code in testLocales) {
    testWidgets(
      'the photo block is only on the report with a photo (e1) ($code)',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final app = await startApp(tester, code);

        await app.open('/triage/e1');
        expect(find.byType(ReportPhotoBlock), findsOneWidget);
        final block = tester.widget<ReportPhotoBlock>(
          find.byType(ReportPhotoBlock),
        );
        expect(
          find.bySemanticsLabel(app.l10n.photoAlt(block.reportTitle)),
          findsOneWidget,
          reason: 'a meaningful description in the language of the screen',
        );
        // full-screen view and its close button
        await app.tap(find.byKey(const ValueKey('report-photo')));
        expect(find.byType(ReportPhotoViewer), findsOneWidget);
        await app.tap(find.byKey(const ValueKey('photo-close')));
        expect(find.byType(ReportPhotoViewer), findsNothing);
        await app.back();

        for (final id in ['e2', 'e3']) {
          await app.open('/triage/$id');
          expect(find.byType(ReportPhotoBlock), findsNothing, reason: id);
          await app.back();
        }
        await app.open('/dispatch/e4');
        expect(find.byType(ReportPhotoBlock), findsNothing, reason: 'e4');
        await app.back();

        // e1 as a field visit keeps its photo
        await app.act('e1', InspectorTriageAction.dispatchTask);
        await app.open('/dispatch/e1');
        expect(find.byType(ReportPhotoBlock), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets(
      '"Route" only with coordinates, hands over geo:, falls back to the web map ($code)',
      (tester) async {
        final stub = _useLauncher((_) => true);
        final app = await startApp(tester, code);

        // e1 has coordinates: the button is in the address card
        await app.open('/triage/e1');
        expect(find.byType(ReportAddressCard), findsOneWidget);
        await app.tap(find.text(app.l10n.routeAction));
        expect(stub.launched, hasLength(1));
        expect(
          stub.launched.single,
          startsWith('geo:32.819,34.998?q=32.819,34.998('),
        );
        expect(stub.modes.single, PreferredLaunchMode.externalApplication);
        await app.back();

        // e2 has no coordinates: the address card is there, the button is not
        await app.open('/triage/e2');
        expect(find.byType(ReportAddressCard), findsOneWidget);
        expect(find.text(app.l10n.routeAction), findsNothing);
        await app.back();
      },
    );

    testWidgets(
      'no app for geo: the web map opens; nothing opens: a message ($code)',
      (tester) async {
        final geoRefused = _useLauncher((url) => !url.startsWith('geo:'));
        final app = await startApp(tester, code);
        await app.open('/triage/e1');
        await app.tap(find.text(app.l10n.routeAction));
        expect(geoRefused.launched, hasLength(2));
        expect(geoRefused.launched.first, startsWith('geo:'));
        expect(
          geoRefused.launched.last,
          'https://www.google.com/maps/search/?api=1&query=32.819,34.998',
        );
        expect(find.text(app.l10n.routeFailed), findsNothing);

        final none = _useLauncher((_) => false);
        await app.tap(find.text(app.l10n.routeAction));
        expect(none.launched, hasLength(2));
        expect(find.text(app.l10n.routeFailed), findsOneWidget);
      },
    );

    testWidgets(
      'the field visits list has a "Route" link only for a visit with coordinates ($code)',
      (tester) async {
        final stub = _useLauncher((_) => true);
        final app = await startApp(tester, code);
        await app.act(
          'e2',
          InspectorTriageAction.dispatchTask,
        ); // no coordinates
        await app.open('/dispatch');
        expect(app.cards, 2, reason: 'e2 and e4');
        expect(
          find.byType(RouteLink),
          findsOneWidget,
          reason: 'only e4 has coordinates',
        );
        await app.tap(find.byType(RouteLink));
        expect(
          stub.launched.single,
          startsWith('geo:32.817,34.991?q=32.817,34.991('),
        );
        // the card of the visit has the button too
        await app.back();
        await app.open('/dispatch/e4');
        expect(find.text(app.l10n.routeAction), findsOneWidget);
      },
    );

    testWidgets(
      'merge window: empty field, example in the hint, empty value refused inside ($code)',
      (tester) async {
        final app = await startApp(tester, code);
        await app.open('/triage/e3');
        await app.tap(find.text(app.l10n.mergeCaseAction));
        final field = tester.widget<TextField>(find.byType(TextField).last);
        expect(
          field.controller!.text,
          isEmpty,
          reason: 'no ready-made technical text',
        );
        expect(find.textContaining('existing-case'), findsNothing);
        expect(find.text(app.l10n.mergeCaseIdHint), findsOneWidget);
        expect(find.text(app.l10n.mergeCaseIdLabel), findsOneWidget);

        await app.tap(find.text(app.l10n.confirmSensitiveAction));
        expect(find.text(app.l10n.mergeCaseIdRequired), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(app.l10n.mergeCaseDialogTitle),
          ),
          findsOneWidget,
          reason: 'the window stays',
        );

        await tester.enterText(find.byType(TextField).last, '104');
        await tester.pump();
        expect(find.text(app.l10n.mergeCaseIdRequired), findsNothing);
      },
    );
  }
}
