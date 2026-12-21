// Stage 7.3b.3b: every screen of the resident app, and the states that open over a screen (sheets,
// a dialog, wizard steps, one detail page per status of the demo data), meets Flutter's accessibility
// guidelines in four languages: text contrast, tap target size (androidTapTargetGuideline, 48 x 48 dp;
// it is stricter than the 44 of the web rule, so 44 is not checked separately) and tap target labels.
// It runs on the real router and the real repositories on assets/mock/seed.json, like the first
// test of this kind (a11y_guidelines_test.dart, six screens). A failing case is a real finding:
// do not weaken the check.
//
// Limit of the contrast part (known, not hidden): textContrastGuideline reads one semantics node at a
// time and compares the two most frequent colours of its rectangle. When Flutter merges a whole card
// into one node ("About the app", the identity check), light text inside it is not caught: with the
// paragraph of "About the app" painted #E8E8E8 on the white card the guideline stays green in all four
// languages (tried on 2026-12-20, then undone). A colour written as a literal in the code is caught
// by scripts/check-app-style.sh, and the colour pairs of the design tokens by the token check; this
// test does not replace them for text inside a merged card.
//
// Limit of the tap target check (known, not hidden): Flutter's androidTapTargetGuideline does not
// measure a target that touches the edge of the screen, nor one that touches the edge of a scrollable
// ancestor (a full-width row or card of a list): see _isAtBoundary and the lines before it in
// flutter_test/lib/src/accessibility.dart, Flutter 3.47.2 (the gap taken as "touching" is 0.001).
// So buttons at the edge of the screen (for example in the app bar) and rows that fill the whole width
// of a list are not measured by that guideline. Since stage 7.3b.4 this test also measures every tap
// target itself (support/tap_sizes.dart), with no exception for the edge, on a tall view.
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/core/content/shared_faq_bridge.dart';
import 'package:resident_app/core/models/location_confirm_payload.dart';
import 'package:resident_app/features/enforcement/application/enforcement_report_draft.dart';
import 'package:resident_app/features/shell/presentation/create_sheet.dart';

import 'support/app_harness.dart';
import 'support/tap_sizes.dart';

class _Case {
  _Case(
    this.name,
    this.route, {
    required this.ready,
    this.signedIn = true,
    this.verified = false,
    this.extra,
    this.act,
  });

  final String name;
  final String route;
  final bool signedIn;

  /// The resident has passed the phone and identity checks (the sign button needs them).
  final bool verified;
  final Object? extra;

  /// Brings the screen to the state under test (a step, a sheet, a dialog).
  final Future<void> Function(WidgetTester tester, AppLocalizations l)? act;

  /// What must be on the screen for the case to measure the screen it names and not a loading
  /// indicator, an error page or an empty frame: a label of the check and the finder that must find
  /// something (the title of the screen, its main element). Checked by [_expectReady].
  final Map<String, Finder> Function(AppLocalizations l, String code) ready;
}

Future<void> _tapText(WidgetTester tester, String text) async {
  // The widget may be below the fold of a list; scroll to it first.
  final finder = find.text(text);
  expect(finder, findsWidgets, reason: 'a "$text" to tap');
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await settle(tester);
}

Future<void> _fillStep1(WidgetTester tester, AppLocalizations l) async {
  await tester.enterText(find.byType(TextField).at(0), 'Новая лавочка у школы');
  await tester.enterText(
    find.byType(TextField).at(1),
    'Нужна лавочка у входа.',
  );
  await _tapText(tester, l.wizCategoryPick);
  await _tapText(tester, l.localizedCategory('transport'));
}

Future<void> _toStep2(WidgetTester tester, AppLocalizations l) async {
  await _fillStep1(tester, l);
  await _tapText(tester, l.wizNext);
}

Future<void> _toStep3(WidgetTester tester, AppLocalizations l) async {
  await _toStep2(tester, l);
  await _tapText(tester, l.wizDistrictPick);
  await tester.tap(find.byType(ListTile).first);
  await settle(tester);
  await _tapText(tester, l.wizNext);
}

Map<String, dynamic> _seed() =>
    jsonDecode(File('../../shared/mock/seed.json').readAsStringSync())
        as Map<String, dynamic>;

List<String> _petitionIds() => [
  for (final p in (_seed()['petitions'] as List).cast<Map<String, dynamic>>())
    p['id'] as String,
];

/// The title of a petition of the demo data in the language of the test, as the screens show it.
String _petitionTitle(String id, String code) {
  final p = (_seed()['petitions'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['id'] == id);
  final title = p['title'] as Map<String, dynamic>;
  return (title[code] ?? title['en']) as String;
}

/// The first question of the mobile FAQ in the language of the test (the screen is the list of them).
String _firstFaqQuestion(String code) {
  final faq =
      jsonDecode(File('../../shared/content/faq.json').readAsStringSync())
          as Map<String, dynamic>;
  for (final item in (faq['items'] as List).cast<Map<String, dynamic>>()) {
    if (!(item['surfaces'] as List).contains('mobile')) continue;
    final text = item['text'] as Map<String, dynamic>;
    final q =
        ((text[code] ?? text['en']) as Map<String, dynamic>)['question']
            as String;
    // The screen puts marks around the brand name: take a question without it.
    if (!q.contains('G.E.S.H.E.R')) {
      return q;
    }
  }
  throw StateError('no mobile FAQ question without the brand name');
}

Map<String, Finder> Function(AppLocalizations, String) _text(
  String Function(AppLocalizations l) title,
) =>
    (l, code) => {'title "${title(l)}"': find.text(title(l))};

Map<String, Finder> Function(AppLocalizations, String) _petition(String id) =>
    (l, code) => {
      'title of $id "${_petitionTitle(id, code)}"': find.text(
        _petitionTitle(id, code),
      ),
    };

List<_Case> _cases() => [
  // Before sign-in
  _Case(
    'onboarding',
    '/onboarding',
    signedIn: false,
    ready: _text((l) => l.onboardingSlideWelcomeTitle),
  ),
  _Case(
    'forgot password',
    '/forgot-password',
    signedIn: false,
    ready: _text((l) => l.forgotPassword),
  ),
  // Signed in: tabs and their screens
  _Case('inbox', '/home/inbox', ready: _text((l) => l.inbox)),
  _Case('my requests', '/requests', ready: _text((l) => l.myRequestsTitle)),
  _Case(
    'own initiative in requests',
    '/requests/petitions/p2',
    ready: _petition('p2'),
  ),
  _Case(
    'complaint detail',
    '/requests/complaints/c1',
    ready: _text((l) => l.complaintDetail),
  ),
  _Case(
    'violation detail',
    '/requests/enforcement/e1',
    ready: _text((l) => l.enforcementReportDetail),
  ),
  _Case('profile', '/profile', ready: _text((l) => l.profile)),
  _Case('settings', '/profile/settings', ready: _text((l) => l.settingsTitle)),
  _Case(
    'faq',
    '/profile/help/faq',
    act: _waitFaq,
    ready: (l, code) => {
      'title "${l.helpFaq}"': find.text(l.helpFaq),
      'first question "${_firstFaqQuestion(code)}"': find.text(
        _firstFaqQuestion(code),
      ),
    },
  ),
  _Case('about', '/profile/help/about', ready: _text((l) => l.aboutApp)),
  _Case(
    'contacts and feedback',
    '/profile/help/contact',
    ready: _text((l) => l.contactFeedbackTitle),
  ),
  // Verification and creation
  _Case(
    'phone verification',
    '/auth/verify-phone',
    ready: _text((l) => l.phoneVerificationTitle),
  ),
  _Case(
    'identity verification',
    '/auth/kyc',
    ready: _text((l) => l.kycVerificationTitle),
  ),
  _Case(
    'complaint create',
    '/complaints/create',
    ready: _text((l) => l.createComplaint),
  ),
  _Case(
    'violation create',
    '/enforcement/create',
    ready: _text((l) => l.createEnforcementReport),
  ),
  _Case(
    'violation evidence review',
    '/enforcement/review',
    extra: const EnforcementReportDraft(
      title: 'Машина на газоне',
      description: 'Стоит на газоне у дома.',
      locationLabel: 'Haifa',
      geoMismatch: false,
    ),
    ready: _text((l) => l.reviewEvidence),
  ),
  _Case(
    'location confirm',
    '/location/confirm',
    extra: const LocationConfirmPayload(
      locationLabel: 'Haifa',
      latitude: 32.8,
      longitude: 34.99,
      geoMismatch: false,
    ),
    ready: _text((l) => l.confirmLocationTitle),
  ),
  // The wizard: every step, the two pickers, the leave dialog
  _Case(
    'wizard step 1',
    '/petitions/create',
    ready: (l, code) => {
      'title "${l.createPetition}"': find.text(l.createPetition),
      'the title field': find.byType(TextField),
    },
  ),
  _Case(
    'wizard category picker',
    '/petitions/create',
    act: _openCategory,
    ready: (l, code) => {
      'a category in the list "${l.localizedCategory('transport')}"': find.text(
        l.localizedCategory('transport'),
      ),
      'list rows': find.byType(ListTile),
    },
  ),
  _Case(
    'wizard step 2',
    '/petitions/create',
    act: (t, l) => _toStep2(t, l),
    ready: (l, code) => {
      'the district field "${l.wizDistrictPick}"': find.text(l.wizDistrictPick),
    },
  ),
  _Case(
    'wizard district picker',
    '/petitions/create',
    act: _openDistrict,
    ready: (l, code) => {'list rows': find.byType(ListTile)},
  ),
  _Case(
    'wizard step 3',
    '/petitions/create',
    act: (t, l) => _toStep3(t, l),
    ready: _text((l) => l.createPetition),
  ),
  _Case(
    'wizard step 4 (review)',
    '/petitions/create',
    act: _toReview,
    ready: (l, code) => {
      'the title typed in step 1': find.text('Новая лавочка у школы'),
    },
  ),
  _Case(
    'wizard leave dialog',
    '/petitions/create',
    act: _openLeaveDialog,
    ready: (l, code) => {'the dialog': find.byType(AlertDialog)},
  ),
  // One detail page per status of the demo data, and the status scale
  for (final id in _petitionIds())
    _Case('petition $id', '/petitions/$id', ready: _petition(id)),
  _Case(
    'petition status scale',
    '/petitions/p1/status',
    ready: _text((l) => l.petitionStatusTitle),
  ),
  _Case(
    'petition p1, checks passed',
    '/petitions/p1',
    verified: true,
    ready: _petition('p1'),
  ),
  // Sheets over a screen
  _Case(
    'create sheet',
    '/home',
    act: _openCreateSheet,
    ready: (l, code) => {
      'the sheet entry "${l.createSheetComplaint}"': find.text(
        l.createSheetComplaint,
      ),
      'the sheet entry "${l.createSheetViolation}"': find.text(
        l.createSheetViolation,
      ),
    },
  ),
  _Case(
    'share sheet',
    '/petitions/p1',
    act: _openShareSheet,
    ready: _text((l) => l.sharePetitionTitle),
  ),
  _Case(
    'sign confirmation sheet',
    '/petitions/p1',
    verified: true,
    act: _openSignSheet,
    ready: _text((l) => l.sensitiveActionTitle),
  ),
];

/// The FAQ screen loads its text from an asset when it opens: wait until the questions are there.
Future<void> _waitFaq(WidgetTester tester, AppLocalizations l) async {
  for (var i = 0; i < 50; i++) {
    if (find.byType(ExpansionTile).evaluate().isNotEmpty) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Fails, naming the case and what is missing, if the screen is not the one the case means to
/// measure (a loading indicator, an empty frame, another screen). A loading indicator on the screen
/// is not forbidden (cards with pictures have one): the main content must be there as well.
void _expectReady(
  WidgetTester tester,
  _Case c,
  AppLocalizations l,
  String code,
) {
  final missing = [
    for (final e in c.ready(l, code).entries)
      if (e.value.evaluate().isEmpty) e.key,
  ];
  final spinners = find.byType(CircularProgressIndicator).evaluate().length;
  expect(
    missing,
    isEmpty,
    reason:
        '${c.name} ($code): the screen is not ready to be measured, missing: ${missing.join('; ')} '
        '(loading indicators on screen: $spinners). The test would measure a loading screen, not the screen.',
  );
}

Future<void> _openCategory(WidgetTester tester, AppLocalizations l) async {
  await _tapText(tester, l.wizCategoryPick);
}

Future<void> _openDistrict(WidgetTester tester, AppLocalizations l) async {
  await _toStep2(tester, l);
  await _tapText(tester, l.wizDistrictPick);
}

Future<void> _toReview(WidgetTester tester, AppLocalizations l) async {
  await _toStep3(tester, l);
  await _tapText(tester, l.wizNext);
}

Future<void> _openLeaveDialog(WidgetTester tester, AppLocalizations l) async {
  await tester.enterText(find.byType(TextField).at(0), 'Новая лавочка у школы');
  await tester.pump();
  await tester.tap(find.byType(BackButton).first);
  await settle(tester);
  expect(find.byType(AlertDialog), findsOneWidget);
}

Future<void> _openCreateSheet(WidgetTester tester, AppLocalizations l) async {
  final context = tester.element(find.byType(Scaffold).first);
  // ignore: unawaited_futures
  showCreateSheet(context);
  await settle(tester);
}

Future<void> _openShareSheet(WidgetTester tester, AppLocalizations l) async {
  await _tapText(tester, l.sharePetitionAction);
}

Future<void> _openSignSheet(WidgetTester tester, AppLocalizations l) async {
  await _tapText(tester, l.petitionSupportAction);
}

void main() {
  for (final code in testLocales) {
    for (final c in _cases()) {
      testWidgets('${c.name} ($code): contrast, tap size, tap labels', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        try {
          final l = AppLocalizations(Locale(code));
          // A string asset read through rootBundle is cached for the whole test process; the cached
          // future of an earlier test is never completed in this test's fake-async zone (the FAQ
          // then stayed a spinner in every language after the first). Drop it before each case.
          rootBundle.evict(SharedFaqBridge.assetPath);
          final app = await startResident(
            tester,
            code,
            route: c.extra == null ? c.route : (c.signedIn ? '/home' : '/'),
            width: 411,
            height: 900,
            signedIn: c.signedIn,
            verified: c.verified,
          );
          if (c.extra != null) {
            await app.open(c.route, extra: c.extra);
          }
          await c.act?.call(tester, l);
          _expectReady(tester, c, l, code);
          expectNoErrorPage(tester, '${c.name} ($code)');

          // All three guidelines are evaluated, so one failure does not hide the others.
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

          // Own measurement without the edge exception (see support/tap_sizes.dart): the same screen
          // on a tall view, so that nothing is cut off by scrolling; horizontal strips are scrolled.
          tester.view.physicalSize = const Size(411 * 3, 3000 * 3);
          await tester.pump(const Duration(milliseconds: 300));
          final small = await smallTapTargets(tester);
          expect(
            small,
            isEmpty,
            reason: '${c.name} ($code): tap targets under 48 dp, edge included',
          );
        } finally {
          semantics.dispose(); // must be released inside the test body
        }
      });
    }
  }
}
