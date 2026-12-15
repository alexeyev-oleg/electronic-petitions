// Stage 6.2: every screen title of the inspector app fits the app bar at 360 dp in two
// lines at most, with no ellipsis and without shortening the text (like the resident
// app). Real screens, real app bars, all four languages. Stage 6.7: the screen is shown
// with its back arrow like on a phone, and the title block keeps 2 dp to spare in the bar.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inspector_app/app/localization/app_localizations.dart';
import 'package:inspector_app/app/theme/app_theme.dart';
import 'package:inspector_app/core/widgets/screen_title.dart';
import 'package:inspector_app/features/auth/application/auth_controller.dart';
import 'package:inspector_app/features/auth/application/mock_inspector_auth_repository.dart';
import 'package:inspector_app/features/auth/presentation/screens/login_screen.dart';
import 'package:inspector_app/features/dispatch/application/dispatch_controller.dart';
import 'package:inspector_app/features/dispatch/presentation/screens/dispatch_queue_screen.dart';
import 'package:inspector_app/features/dispatch/presentation/screens/dispatch_task_detail_screen.dart';
import 'package:inspector_app/features/help/presentation/screens/accessibility_statement_screen.dart';
import 'package:inspector_app/features/help/presentation/screens/help_screen.dart';
import 'package:inspector_app/features/home/presentation/screens/home_screen.dart';
import 'package:inspector_app/features/triage/application/triage_controller.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_queue_screen.dart';
import 'package:inspector_app/features/triage/presentation/screens/triage_report_detail_screen.dart';
import 'package:inspector_app/shared/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _langs = ['ru', 'en', 'he', 'ar'];

class _Screen {
  const _Screen(this.name, this.build, this.title);
  final String name;
  final Widget Function() build;
  final String Function(AppLocalizations) title;
}

/// Every screen with an app bar. The name is the screen.
final _screens = <_Screen>[
  _Screen('sign in', () => const LoginScreen(), (l) => l.signIn),
  _Screen('home', () => const HomeScreen(), (l) => l.inspectorHomeTitle),
  _Screen(
    'new reports',
    () => const TriageQueueScreen(),
    (l) => l.triageQueueTitle,
  ),
  _Screen(
    'report card',
    () => const TriageReportDetailScreen(reportId: 'e1'),
    (l) => l.triageReportDetail,
  ),
  _Screen(
    'field visits',
    () => const DispatchQueueScreen(),
    (l) => l.dispatchQueueTitle,
  ),
  _Screen(
    'field visit card',
    () => const DispatchTaskDetailScreen(taskId: 'e4'),
    (l) => l.dispatchTaskDetail,
  ),
  _Screen('help', () => const HelpScreen(), (l) => l.helpTitle),
  _Screen(
    'accessibility statement',
    () => const AccessibilityStatementScreen(),
    (l) => l.a11yStmtTitle,
  ),
];

Future<void> _loadRubik() async {
  final loader = FontLoader('Rubik');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/rubik/Rubik-$weight.ttf'));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadRubik);

  for (final code in _langs) {
    for (final screen in _screens) {
      testWidgets('${screen.name} ($code, 360 dp)', (tester) async {
        tester.view.physicalSize = const Size(360 * 3, 800 * 3);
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
          if (screen.name != 'sign in') {
            await auth.signIn(
              email: MockInspectorCredentials.email,
              password: MockInspectorCredentials.password,
            );
          }
          container.read(triageControllerProvider);
          container.read(dispatchControllerProvider);
          await Future<void>.delayed(const Duration(milliseconds: 800));
        });
        final title = screen.title(AppLocalizations(Locale(code)));
        final router = GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, __) => const SizedBox()),
            GoRoute(path: '/screen', builder: (_, __) => screen.build()),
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
        // The router has to have shown the first page before the screen is pushed on top
        // of it; otherwise the screen is the only page, has no back arrow, and its title
        // gets 72 dp more room than on a real phone (the 6.7 test missed the clipped
        // two-line titles of the inspector for exactly this reason).
        await tester.pump(const Duration(milliseconds: 100));
        router.push('/screen');
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 200));
        }
        // New in 6.6 (photo, address card with "Route", "Route" link in the visits list):
        // nothing overflows at 360 dp.
        expect(
          tester.takeException(),
          isNull,
          reason: '${screen.name} ($code) overflows at 360 dp',
        );
        expect(
          find.byType(BackButton),
          findsOneWidget,
          reason: '${screen.name} ($code): measured without the back arrow',
        );
        final finder = find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(ScreenTitle),
        );
        expect(
          finder,
          findsOneWidget,
          reason: 'the app bar title is a ScreenTitle',
        );
        final text = find.descendant(of: finder, matching: find.text(title));
        expect(text, findsOneWidget);
        final paragraph = tester.renderObject<RenderParagraph>(text);
        expect(paragraph.didExceedMaxLines, isFalse, reason: 'cut off: $title');
        expect(paragraph.text.toPlainText(), title);
        final fontSize = paragraph.text.style?.fontSize ?? 20;
        final lines =
            (tester.getSize(text).height /
                    fontSize /
                    (paragraph.text.style?.height ?? 1.2))
                .round();
        expect(lines, lessThanOrEqualTo(2));
        // The title block stays inside the 56 dp bar with at least 2 dp to spare on both
        // sides: a two-line title used to be 60 dp high and touched the bar edges.
        final bar = tester.getRect(find.byType(AppBar));
        final box = tester.getRect(text);
        expect(
          box.top - bar.top,
          greaterThanOrEqualTo(2),
          reason: '${screen.name} ($code): title touches the top of the bar',
        );
        expect(
          bar.bottom - box.bottom,
          greaterThanOrEqualTo(2),
          reason: '${screen.name} ($code): title touches the bottom of the bar',
        );
      });
    }
  }

  test('every app bar of the app uses ScreenTitle', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final text = file.readAsStringSync();
      for (final m in RegExp(r'AppBar\(([^;]{0,400})').allMatches(text)) {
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
