// Stage 4.7a: every screen title fits the app bar on 360 dp in two lines at
// most, with no ellipsis and without shortening the text.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/core/widgets/screen_title.dart';

const _langs = ['ru', 'en', 'he', 'ar'];

/// Every title that an AppBar of the app shows. The name is the screen.
Map<String, String Function(AppLocalizations)> get _titles => {
  'complaints (complaint list state)': (l) => l.complaints,
  'complaint card': (l) => l.complaintDetail,
  'complaint create': (l) => l.createComplaint,
  'identity check': (l) => l.kycVerificationTitle,
  'phone check': (l) => l.phoneVerificationTitle,
  'forgot password': (l) => l.forgotPassword,
  'confirm location': (l) => l.confirmLocationTitle,
  'my requests': (l) => l.myRequestsTitle,
  'initiatives': (l) => l.petitions,
  'initiative create': (l) => l.createPetition,
  'initiative status': (l) => l.petitionStatusTitle,
  'profile': (l) => l.profile,
  'settings': (l) => l.settingsTitle,
  'violations (list state)': (l) => l.enforcement,
  'violation card': (l) => l.enforcementReportDetail,
  'violation create': (l) => l.createEnforcementReport,
  'evidence review': (l) => l.reviewEvidence,
  'inbox': (l) => l.inbox,
  'contacts': (l) => l.contactFeedbackTitle,
  'faq': (l) => l.helpFaq,
  'about': (l) => l.aboutApp,
  'help': (l) => l.helpAndSupport,
  'accessibility statement': (l) => l.a11yStmtTitle,
};

Future<void> _loadRubik() async {
  final loader = FontLoader('Rubik');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/rubik/Rubik-$weight.ttf'));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadRubik);

  final twoLines = <String>[];

  for (final code in _langs) {
    for (final entry in _titles.entries) {
      testWidgets('${entry.key} ($code, 360 dp)', (tester) async {
        tester.view.physicalSize = const Size(360 * 3, 800 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final l10n = AppLocalizations(Locale(code));
        final title = entry.value(l10n);
        await tester.pumpWidget(
          MaterialApp(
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
            home: Navigator(
              pages: [
                const MaterialPage<void>(child: SizedBox()),
                MaterialPage<void>(
                  child: Scaffold(
                    // The back arrow is there; the profile also has a gear.
                    appBar: AppBar(
                      title: ScreenTitle(title),
                      actions: entry.key == 'profile'
                          ? [
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.settings_outlined),
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ],
              onDidRemovePage: (_) {},
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        final finder = find.descendant(
          of: find.byType(AppBar),
          matching: find.text(title),
        );
        expect(finder, findsOneWidget);
        final paragraph = tester.renderObject<RenderParagraph>(finder);
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(paragraph.text.toPlainText(), title);
        final lines =
            (tester.getSize(finder).height /
                    (paragraph.text.style?.fontSize ?? 20) /
                    (paragraph.text.style?.height ?? 1.2))
                .round();
        if (lines > 1) twoLines.add('${entry.key} / $code');
        // The title block stays inside the 56 dp bar with at least 2 dp to spare on both
        // sides: a two-line title used to be 60 dp high and touched the bar edges.
        final bar = tester.getRect(find.byType(AppBar));
        final box = tester.getRect(finder);
        expect(
          box.top - bar.top,
          greaterThanOrEqualTo(2),
          reason: '${entry.key} ($code): title touches the top of the bar',
        );
        expect(
          bar.bottom - box.bottom,
          greaterThanOrEqualTo(2),
          reason: '${entry.key} ($code): title touches the bottom of the bar',
        );
      });
    }
  }

  tearDownAll(() {
    // ignore: avoid_print
    print('TWO LINES: ${twoLines.isEmpty ? 'none' : twoLines.join('; ')}');
  });

  test('every app bar of the app uses ScreenTitle', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final text = file.readAsStringSync();
      final bar = RegExp(r'AppBar\(([^;]{0,400})').allMatches(text);
      for (final m in bar) {
        final head = m.group(1)!;
        final titleAt = head.indexOf('title:');
        if (titleAt != -1 &&
            !head.substring(titleAt).startsWith('title: ScreenTitle(')) {
          offenders.add(file.path);
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
