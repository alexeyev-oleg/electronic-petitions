// Stage 4.1b: bottom menu of the resident app. Five places (Home, Initiatives, [+],
// My requests, Profile); each tab keeps its own stack; Android back goes one step back,
// then to Home, then leaves; the menu is hidden on creation screens; the "+" sheet opens
// the three existing creation screens.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/router/app_router.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/app/theme/design_tokens.dart';
import 'package:resident_app/core/widgets/app_bottom_nav.dart';
import 'package:resident_app/core/widgets/app_feature_tile.dart';
import 'package:resident_app/features/auth/application/auth_controller.dart';
import 'package:resident_app/features/auth/presentation/screens/auth_gate_screen.dart';
import 'package:resident_app/features/complaints/presentation/screens/complaint_create_screen.dart';
import 'package:resident_app/features/enforcement/presentation/screens/enforcement_report_create_screen.dart';
import 'package:resident_app/features/home/presentation/screens/home_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_create_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_detail_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petitions_list_screen.dart';
import 'package:resident_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:resident_app/features/requests/presentation/screens/my_requests_screen.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/mock_auth_repository.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (i > 8 && find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Signed-in app on the real router, starting at [location].
Future<GoRouter> _pumpApp(
  WidgetTester tester, {
  String location = '/home',
  String locale = 'ru',
  double width = 411,
}) async {
  tester.view.physicalSize = Size(width * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      authRepositoryProvider.overrideWithValue(
        MockAuthRepository(delay: Duration.zero),
      ),
    ],
  );
  addTearDown(container.dispose);
  final auth = container.read(authControllerProvider);
  await tester.runAsync(() async {
    await auth.ensureInitialized();
    await auth.signIn(email: 'resident@haifa.mock', password: 'x');
  });
  final router = buildAppRouter(auth: auth, initialLocation: location);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(arabicText: locale == 'ar'),
        locale: Locale(locale),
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
  return router;
}

AppLocalizations get _ru => AppLocalizations(const Locale('ru'));

Finder _navItem(String label) => find.descendant(
  of: find.byType(AppBottomNav),
  matching: find.bySemanticsLabel(label),
);

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(_navItem(label));
  await _settle(tester);
}

/// Android back button as the system sends it.
Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _settle(tester);
}

/// The real brand font, so label widths are the shipped ones (the test
/// environment otherwise falls back to a font with square glyphs).
Future<void> _loadRubik() async {
  final loader = FontLoader('Rubik');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/rubik/Rubik-$weight.ttf'));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadRubik);

  testWidgets('menu shows the five places and starts on Home', (tester) async {
    await _pumpApp(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(AppBottomNav), findsOneWidget);
    for (final label in [
      _ru.homeTitle,
      _ru.petitions,
      _ru.tabCreate,
      _ru.tabMyRequests,
      _ru.tabProfile,
    ]) {
      expect(_navItem(label), findsOneWidget, reason: label);
    }
  });

  // 4.1b v3: short labels, 12 sp, one line, never clipped at 360 dp / textScale 1.
  for (final code in ['ru', 'en', 'he', 'ar']) {
    testWidgets('menu labels are not clipped at 360 dp ($code)', (
      tester,
    ) async {
      await _pumpApp(tester, locale: code, width: 360);
      final labels = find.descendant(
        of: find.byType(AppBottomNav),
        matching: find.byType(Text),
      );
      expect(labels, findsNWidgets(5));
      for (final element in labels.evaluate()) {
        final text = element.widget as Text;
        final style = DefaultTextStyle.of(element).style.merge(text.style);
        expect(style.fontSize, 12);
        final painter = TextPainter(
          text: TextSpan(text: text.data, style: style),
          textDirection: Directionality.of(element),
          maxLines: 1,
        )..layout();
        final rendered = tester.renderObject<RenderParagraph>(
          find.byWidget(text),
        );
        expect(
          rendered.size.width,
          closeTo(painter.width, 0.5),
          reason: '"${text.data}" ($code) is cut by the layout',
        );
        expect(rendered.didExceedMaxLines, isFalse, reason: text.data);
        expect(
          painter.width,
          lessThanOrEqualTo(360 / 5 + 12),
          reason: '"${text.data}" ($code) is too wide for the bar',
        );
      }
      // neighbouring labels never touch (4 dp apart at least)
      final rects = [
        for (final e in labels.evaluate())
          tester.getRect(find.byWidget(e.widget)),
      ]..sort((a, b) => a.left.compareTo(b.left));
      for (var i = 1; i < rects.length; i++) {
        expect(
          rects[i].left - rects[i - 1].right,
          greaterThanOrEqualTo(4),
          reason: 'labels $i-1 and $i ($code) are too close: $rects',
        );
      }
    });
  }

  testWidgets('labels share one baseline, the "+" stays inside the bar', (
    tester,
  ) async {
    await _pumpApp(tester, width: 360);
    final labels = find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.byType(Text),
    );
    final tops = {
      for (final e in labels.evaluate())
        tester.getTopLeft(find.byWidget(e.widget)).dy,
    };
    expect(tops, hasLength(1), reason: 'label tops: $tops');
    final bar = tester.getRect(find.byType(AppBottomNav));
    final plus = tester.getRect(find.byIcon(Icons.add));
    final circle = tester.getRect(
      find
          .ancestor(
            of: find.byIcon(Icons.add),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(circle.top, greaterThanOrEqualTo(bar.top));
    expect(circle.height, AppBottomNav.iconRowHeight);
    expect(plus.center.dy, closeTo(circle.center.dy, 0.5));
  });

  testWidgets('the home tiles that duplicate the menu are gone', (
    tester,
  ) async {
    await _pumpApp(tester);
    final tiles = find.descendant(
      of: find.byType(HomeScreen),
      matching: find.byType(InkWell),
    );
    expect(tiles, findsWidgets);
    expect(
      find.descendant(
        of: find.byType(HomeScreen),
        matching: find.text(_ru.petitions),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(HomeScreen),
        matching: find.text(_ru.tabProfile),
      ),
      findsNothing,
    );
    // 4.2: the tiles of the old home are gone too (the bell, quick actions and
    // the "My requests" tab replace them); see home_screen_test.dart.
    expect(find.byType(AppFeatureTile), findsNothing);
  });

  testWidgets('tabs switch screens', (tester) async {
    await _pumpApp(tester);
    await _tapTab(tester, _ru.petitions);
    expect(find.byType(PetitionsListScreen), findsOneWidget);
    await _tapTab(tester, _ru.tabMyRequests);
    expect(find.byType(MyRequestsScreen), findsOneWidget);
    await _tapTab(tester, _ru.tabProfile);
    expect(find.byType(ProfileScreen), findsOneWidget);
    await _tapTab(tester, _ru.homeTitle);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the selected tab is marked in semantics', (tester) async {
    await _pumpApp(tester);
    final handle = tester.ensureSemantics();
    bool selected(String label) =>
        tester
            .getSemantics(_navItem(label))
            .getSemanticsData()
            .flagsCollection
            .isSelected ==
        ui.Tristate.isTrue;
    expect(selected(_ru.homeTitle), isTrue);
    expect(selected(_ru.petitions), isFalse);
    await _tapTab(tester, _ru.petitions);
    expect(selected(_ru.petitions), isTrue);
    expect(selected(_ru.homeTitle), isFalse);
    handle.dispose();
  });

  testWidgets('every tab keeps its own stack', (tester) async {
    await _pumpApp(tester);
    await _tapTab(tester, _ru.petitions);
    // open a petition card inside the Initiatives stack
    await tester.tap(find.byType(InkWell).at(0));
    await _settle(tester);
    // the list may be empty while loading; open the card by route if no tile was hit
    if (find.byType(PetitionDetailScreen).evaluate().isEmpty) {
      GoRouter.of(
        tester.element(find.byType(AppBottomNav)),
      ).push('/petitions/p1');
      await _settle(tester);
    }
    expect(find.byType(PetitionDetailScreen), findsOneWidget);
    expect(
      find.byType(AppBottomNav),
      findsOneWidget,
      reason: 'menu on a viewing screen',
    );

    await _tapTab(tester, _ru.tabProfile);
    expect(find.byType(ProfileScreen), findsOneWidget);
    await _tapTab(tester, _ru.petitions);
    expect(
      find.byType(PetitionDetailScreen),
      findsOneWidget,
      reason: 'stack kept',
    );

    // a second tap on the active tab goes back to the root of the tab
    await _tapTab(tester, _ru.petitions);
    expect(find.byType(PetitionDetailScreen), findsNothing);
    expect(find.byType(PetitionsListScreen), findsOneWidget);
  });

  testWidgets('back: one step in a stack, then Home, then leave', (
    tester,
  ) async {
    final router = await _pumpApp(tester);
    await _tapTab(tester, _ru.petitions);
    router.push('/petitions/p1');
    await _settle(tester);
    expect(find.byType(PetitionDetailScreen), findsOneWidget);

    await _systemBack(tester); // inside the stack: one step back
    expect(find.byType(PetitionsListScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await _systemBack(tester); // root of another tab: Home
    expect(find.byType(HomeScreen), findsOneWidget);

    // on Home the system gets the back press (the app would close)
    final handled = await tester.binding.handlePopRoute();
    await tester.pump();
    expect(handled, isFalse, reason: 'nothing left to pop on Home');
  });

  testWidgets('creation screens hide the menu', (tester) async {
    final router = await _pumpApp(tester);
    for (final entry in {
      '/petitions/create': PetitionCreateScreen,
      '/complaints/create': ComplaintCreateScreen,
      '/enforcement/create': EnforcementReportCreateScreen,
    }.entries) {
      router.push(entry.key);
      await _settle(tester);
      expect(
        find.byType(AppBottomNav).hitTestable(),
        findsNothing,
        reason: entry.key,
      );
      expect(
        find.byType(_typeOf(entry.value)),
        findsOneWidget,
        reason: entry.key,
      );
      await _systemBack(tester);
      expect(
        find.byType(AppBottomNav),
        findsOneWidget,
        reason: '${entry.key} closed',
      );
    }
  });

  testWidgets('"+" opens the sheet with three entries', (tester) async {
    await _pumpApp(tester);
    await tester.tap(_navItem(_ru.tabCreate));
    await _settle(tester);
    expect(find.text(_ru.createSheetTitle), findsOneWidget);
    for (final text in [
      _ru.createSheetPetition,
      _ru.createSheetPetitionHint,
      _ru.createSheetComplaint,
      _ru.createSheetComplaintHint,
      _ru.createSheetViolation,
      _ru.createSheetViolationHint,
    ]) {
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(text),
        ),
        findsOneWidget,
        reason: text,
      );
    }
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(_ru.createSheetComplaint),
      ),
    );
    await _settle(tester);
    expect(find.byType(ComplaintCreateScreen), findsOneWidget);
    expect(
      find.text(_ru.createSheetTitle),
      findsNothing,
      reason: 'sheet closed',
    );
  });

  for (final entry in {
    'createSheetPetition': PetitionCreateScreen,
    'createSheetViolation': EnforcementReportCreateScreen,
  }.entries) {
    testWidgets('sheet entry ${entry.key} opens its screen', (tester) async {
      await _pumpApp(tester);
      await tester.tap(_navItem(_ru.tabCreate));
      await _settle(tester);
      final label = entry.key == 'createSheetPetition'
          ? _ru.createSheetPetition
          : _ru.createSheetViolation;
      await tester.tap(find.text(label));
      await _settle(tester);
      expect(find.byType(_typeOf(entry.value)), findsOneWidget);
    });
  }

  testWidgets('"My requests" is one list with the four filters', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _tapTab(tester, _ru.tabMyRequests);
    expect(find.byType(MyRequestsScreen), findsOneWidget);
    for (final label in [
      _ru.filterAll,
      _ru.petitions,
      _ru.complaints,
      _ru.requestsFilterViolations,
    ]) {
      expect(
        find.widgetWithText(FilterChip, label),
        findsOneWidget,
        reason: label,
      );
    }
    // The old three links are gone.
    expect(find.byType(AppFeatureTile), findsNothing);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });

  testWidgets('signed out, a tab address leads to sign-in', (tester) async {
    tester.view.physicalSize = const Size(411 * 3, 900 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(
          MockAuthRepository(delay: Duration.zero),
        ),
      ],
    );
    addTearDown(container.dispose);
    final auth = container.read(authControllerProvider);
    await tester.runAsync(auth.ensureInitialized);
    final router = buildAppRouter(auth: auth, initialLocation: '/home');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('ru'),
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
    expect(find.byType(AuthGateScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(
      find.byType(AppBottomNav),
      findsNothing,
      reason: 'no menu on sign-in',
    );

    await tester.runAsync(
      () => auth.signIn(email: 'resident@haifa.mock', password: 'x'),
    );
    await _settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget, reason: 'signed in: Home');
    expect(find.byType(AppBottomNav), findsOneWidget);

    await tester.runAsync(auth.signOut);
    await _settle(tester);
    expect(
      find.byType(AuthGateScreen),
      findsOneWidget,
      reason: 'signed out again',
    );
  });

  // Accessibility guidelines for screens with the menu, in all four languages:
  // contrast (measured on the frame), tap size 48 dp, tap target labels.
  for (final code in ['ru', 'en', 'he', 'ar']) {
    for (final screen in ['/home', '/petitions', '/requests', 'sheet']) {
      testWidgets('menu on $screen ($code): contrast, tap size, tap labels', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await _pumpApp(
          tester,
          location: screen == 'sheet' ? '/home' : screen,
          locale: code,
        );
        if (screen == 'sheet') {
          await tester.tap(
            find.descendant(
              of: find.byType(AppBottomNav),
              matching: find.bySemanticsLabel(
                AppLocalizations(Locale(code)).tabCreate,
              ),
            ),
          );
          await _settle(tester);
        }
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
          semantics.dispose();
        }
        expect(problems, isEmpty);
      });
    }
  }

  test('the plus button is white on the action colour with at least 4.5:1', () {
    double lum(Color c) {
      double ch(double v) => v <= 0.03928
          ? v / 12.92
          : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
      return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
    }

    final a = lum(DsColors.onAction), b = lum(DsColors.action);
    expect(
      (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05),
      greaterThanOrEqualTo(4.5),
    );
  });
}

Type _typeOf(Type t) => t;
