// Stage 4.2: the resident home screen (header with the bell, greeting, search,
// verification banner, recommended strip, quick actions).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/core/models/localized_text.dart';
import 'package:resident_app/core/widgets/app_feature_tile.dart';
import 'package:resident_app/core/widgets/gesher_brand_mark.dart';
import 'package:resident_app/core/widgets/app_info_banner.dart';
import 'package:resident_app/features/home/presentation/widgets/home_header.dart';
import 'package:resident_app/features/home/presentation/widgets/home_search_field.dart';
import 'package:resident_app/features/home/presentation/widgets/quick_actions.dart';
import 'package:resident_app/features/home/presentation/widgets/recommended_strip.dart';
import 'package:resident_app/features/notifications/application/notifications_controller.dart';
import 'package:resident_app/features/notifications/presentation/screens/inbox_screen.dart';
import 'package:resident_app/features/petitions/application/petition.dart';
import 'package:resident_app/features/petitions/application/petitions_controller.dart';
import 'package:resident_app/features/petitions/application/petition_form_data.dart';
import 'package:resident_app/features/petitions/application/petitions_repository.dart';
import 'package:resident_app/shared/repositories/secure_storage_auth_repository.dart';

import 'package:resident_app/app/router/app_router.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/features/auth/application/auth_controller.dart';
import 'package:resident_app/features/auth/presentation/screens/auth_gate_screen.dart';
import 'package:resident_app/features/complaints/presentation/screens/complaint_create_screen.dart';
import 'package:resident_app/features/enforcement/presentation/screens/enforcement_report_create_screen.dart';
import 'package:resident_app/features/home/presentation/screens/home_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_create_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_detail_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petitions_list_screen.dart';
import 'package:resident_app/features/requests/presentation/screens/my_requests_screen.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/mock_auth_repository.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (i > 25 && find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// A petitions repository with a fixed list (the rest is not needed here).
class _FakePetitions implements PetitionsRepository {
  _FakePetitions(this.items);
  final List<Petition> items;

  @override
  Future<List<Petition>> fetchPetitions() async => items;
  @override
  Future<List<Petition>> fetchMyPetitions() async => const [];
  @override
  Future<Petition?> fetchPetitionById(String id) async =>
      items.where((p) => p.id == id).firstOrNull;
  @override
  Future<Petition> createPetition(PetitionFormData data, {String? draftId}) =>
      throw UnimplementedError();
  @override
  Future<Petition> saveDraft(PetitionFormData data) =>
      throw UnimplementedError();
  @override
  Future<Petition> updateDraft(String draftId, PetitionFormData data) =>
      throw UnimplementedError();
  @override
  Future<void> deleteDraft(String draftId) => throw UnimplementedError();
  @override
  Future<Petition> signPetition(String petitionId) =>
      throw UnimplementedError();
}

Petition _petition(
  String id, {
  String status = 'published',
  int count = 10,
  int goal = 100,
  String? cover,
  String? category = 'transport',
}) => Petition(
  id: id,
  title: LocalizedText({
    'ru': 'Инициатива $id',
    'en': 'Initiative $id',
    'he': 'יוזמה $id',
    'ar': 'مبادرة $id',
  }),
  summary: LocalizedText.user('x'),
  status: status,
  signatureCount: count,
  signatureGoal: goal,
  isOwnedByCurrentUser: false,
  category: category,
  coverImage: cover,
);

/// The two published initiatives of the demo seed (p1, p3) and a few others.
final _seedLike = [
  Petition(
    id: 'p1',
    title: const LocalizedText({
      'ru': 'Освещение в районном парке',
      'he': 'תאורה בגן השכונתי',
    }),
    summary: LocalizedText.user('x'),
    status: 'published',
    signatureCount: 128,
    signatureGoal: 500,
    isOwnedByCurrentUser: false,
    category: 'blagoustroystvo',
    coverImage: 'media/p1-park-lighting.png',
  ),
  Petition(
    id: 'p3',
    title: const LocalizedText({'ru': 'Ремонт плитки на набережной'}),
    summary: LocalizedText.user('x'),
    status: 'published',
    signatureCount: 64,
    signatureGoal: 400,
    isOwnedByCurrentUser: false,
    category: 'blagoustroystvo',
    coverImage: 'media/p3-promenade.png',
  ),
  _petition('p2', status: 'moderation_review', count: 12, goal: 300),
  _petition('p7', status: 'municipal_review', count: 318, goal: 300),
];

class _Pumped {
  _Pumped(this.router, this.container, this.auth);
  final GoRouter router;
  final ProviderContainer container;
  final AuthController auth;
}

/// Signed-in app on the real router, at /home.
Future<_Pumped> _pumpHome(
  WidgetTester tester, {
  String locale = 'ru',
  double width = 411,
  List<Petition>? petitions,
  bool phoneVerified = false,
  bool kycDone = false,
  bool allRead = false,
}) async {
  tester.view.physicalSize = Size(width * 3, 1800 * 3);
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
      if (petitions != null)
        petitionsRepositoryProvider.overrideWithValue(
          _FakePetitions(petitions),
        ),
    ],
  );
  addTearDown(container.dispose);
  final auth = container.read(authControllerProvider);
  await tester.runAsync(() async {
    await auth.ensureInitialized();
    await auth.signIn(email: 'resident@haifa.mock', password: 'x');
    if (phoneVerified || kycDone) {
      await auth.verifyPhoneOtp(
        phoneNumber: '+972501234567',
        otpCode: SecureStorageAuthRepository.mockOtpCode,
      );
    }
    if (kycDone) {
      await auth.submitMockKyc(documentNumber: '12345678');
    }
  });
  final router = buildAppRouter(auth: auth, initialLocation: '/home');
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
  // The seed loads through real I/O: wait until the strip has its cards.
  for (
    var i = 0;
    i < 80 && find.byType(RecommendedCard).evaluate().isEmpty;
    i++
  ) {
    if (petitions != null) {
      break;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (allRead) {
    final notifications = container.read(notificationsControllerProvider);
    await tester.runAsync(() async {
      for (final item in List.of(notifications.items)) {
        await notifications.markAsRead(item.id);
      }
    });
    await tester.pump();
  }
  return _Pumped(router, container, auth);
}

AppLocalizations _l(String code) => AppLocalizations(Locale(code));

Future<void> _loadRubik() async {
  final loader = FontLoader('Rubik');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/rubik/Rubik-$weight.ttf'));
  }
  await loader.load();
}

Finder _inHome(Finder f) =>
    find.descendant(of: find.byType(HomeScreen), matching: f);

void main() {
  setUpAll(_loadRubik);

  group('recommendPetitions', () {
    test('published only, most signed share first, at most five', () {
      final list = [
        _petition('a', count: 10, goal: 100), // 10 %
        _petition('b', count: 90, goal: 100), // 90 %
        _petition('c', count: 500, goal: 500, status: 'implemented'),
        _petition('d', count: 50, goal: 100), // 50 %
        _petition('e', status: 'draft', count: 99),
        _petition('f', count: 30, goal: 60), // 50 %, fewer signatures than d
        _petition('g', count: 1, goal: 100),
        _petition('h', count: 2, goal: 100),
        _petition('i', count: 3, goal: 100),
      ];
      final ids = [for (final p in recommendPetitions(list)) p.id];
      expect(ids, ['b', 'd', 'f', 'a', 'i']);
      expect(recommendPetitions(list, limit: 2), hasLength(2));
      expect(recommendPetitions(const []), isEmpty);
    });

    test('goal 0 counts as no progress, not as an error', () {
      final ids = [
        for (final p in recommendPetitions([
          _petition('z', count: 5, goal: 0),
          _petition('y', count: 1, goal: 10),
        ]))
          p.id,
      ];
      expect(ids, ['y', 'z']);
    });
  });

  testWidgets('home shows the blocks top to bottom, old tiles are gone', (
    tester,
  ) async {
    final l = _l('ru');
    await _pumpHome(tester);
    expect(find.byType(HomeHeader), findsOneWidget);
    expect(_inHome(find.text('G.E.S.H.E.R.')), findsOneWidget);
    expect(_inHome(find.text(l.homeGreeting)), findsOneWidget);
    expect(_inHome(find.text(l.homeSearchHint)), findsOneWidget);
    expect(_inHome(find.text(l.homeRecommended)), findsOneWidget);
    expect(_inHome(find.text(l.homeSeeAll)), findsOneWidget);
    expect(_inHome(find.text(l.homeQuickActions)), findsOneWidget);
    // top to bottom
    double y(Finder f) => tester.getTopLeft(f.first).dy;
    expect(
      y(find.text(l.homeGreeting)),
      lessThan(y(find.text(l.homeSearchHint))),
    );
    expect(
      y(find.text(l.homeSearchHint)),
      lessThan(y(find.text(l.homeRecommended))),
    );
    expect(
      y(find.text(l.homeRecommended)),
      lessThan(y(find.text(l.homeQuickActions))),
    );
    // no e-mail, no sign-out and none of the old tiles on the screen
    expect(find.textContaining('@'), findsNothing);
    expect(_inHome(find.text(l.logout)), findsNothing);
    expect(_inHome(find.byType(AppFeatureTile)), findsNothing);
    expect(_inHome(find.text(l.complaints)), findsNothing);
  });

  group('verification banner', () {
    testWidgets('phone first', (tester) async {
      await _pumpHome(tester);
      expect(find.byType(AppInfoBanner), findsOneWidget);
      expect(find.text(_l('ru').phoneVerificationBanner), findsOneWidget);
    });
    testWidgets('then identity', (tester) async {
      await _pumpHome(tester, phoneVerified: true);
      expect(find.byType(AppInfoBanner), findsOneWidget);
      expect(find.text(_l('ru').kycRequiredBanner), findsOneWidget);
    });
    testWidgets('none when everything is done', (tester) async {
      await _pumpHome(tester, kycDone: true);
      expect(find.byType(AppInfoBanner), findsNothing);
    });
  });

  group('wordmark', () {
    // The wordmark is always LTR: in he/ar the final dot must stay at the right.
    void expectLtrWordmark(WidgetTester tester, Finder within) {
      final text = find.descendant(
        of: within,
        matching: find.text('G.E.S.H.E.R.'),
      );
      expect(text, findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)).first,
      );
      expect(paragraph.textDirection, TextDirection.ltr);
      final first = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 1),
      );
      final last = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 11, extentOffset: 12),
      );
      expect(last.single.left, greaterThan(first.single.left));
    }

    for (final code in ['ru', 'he', 'ar']) {
      testWidgets('home header ($code)', (tester) async {
        await _pumpHome(tester, locale: code);
        expectLtrWordmark(tester, find.byType(HomeHeader));
      });
      testWidgets('GesherBrandMark ($code)', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(code),
            supportedLocales: [Locale(code)],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const Scaffold(body: Center(child: GesherBrandMark())),
          ),
        );
        expectLtrWordmark(tester, find.byType(GesherBrandMark));
      });
    }
  });

  group('bell', () {
    testWidgets('shows the number of unread notifications', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpHome(tester);
      expect(
        find.descendant(of: find.byType(HomeHeader), matching: find.text('2')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Уведомления, 2 новых'), findsOneWidget);
      semantics.dispose();
    });
    testWidgets('no badge without unread, plain label', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpHome(tester, allRead: true);
      expect(
        find.descendant(of: find.byType(HomeHeader), matching: find.text('2')),
        findsNothing,
      );
      expect(find.bySemanticsLabel('Уведомления'), findsOneWidget);
      semantics.dispose();
    });
    testWidgets('opens the notifications', (tester) async {
      await _pumpHome(tester);
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await _settle(tester);
      expect(find.byType(InboxScreen), findsOneWidget);
    });
    test('Russian count wording', () {
      final l = _l('ru');
      expect(l.notificationsUnreadLabel(1), 'Уведомления, 1 новое');
      expect(l.notificationsUnreadLabel(2), 'Уведомления, 2 новых');
      expect(l.notificationsUnreadLabel(11), 'Уведомления, 11 новых');
      expect(l.notificationsUnreadLabel(21), 'Уведомления, 21 новое');
    });
    test('Hebrew and Arabic count wording', () {
      final he = _l('he');
      expect(he.notificationsUnreadLabel(1), 'התראות, 1 חדשה');
      expect(he.notificationsUnreadLabel(2), 'התראות, 2 חדשות');
      expect(he.notificationsUnreadLabel(11), 'התראות, 11 חדשות');
      final ar = _l('ar');
      expect(ar.notificationsUnreadLabel(1), 'الإشعارات، جديد واحد');
      expect(ar.notificationsUnreadLabel(2), 'الإشعارات، جديدان');
      expect(ar.notificationsUnreadLabel(3), 'الإشعارات، 3 جديدة');
      expect(ar.notificationsUnreadLabel(10), 'الإشعارات، 10 جديدة');
      expect(ar.notificationsUnreadLabel(11), 'الإشعارات، 11 جديدًا');
      expect(_l('en').notificationsUnreadLabel(1), 'Notifications, 1 new');
    });
    testWidgets('sits at the end of the row: left in Hebrew', (tester) async {
      await _pumpHome(tester, locale: 'he');
      final bell = tester.getCenter(find.byIcon(Icons.notifications_outlined));
      expect(bell.dx, lessThan(100));
      final brand = tester.getCenter(find.text('G.E.S.H.E.R.'));
      expect(brand.dx, greaterThan(205)); // the brand is at the start: right
    });
  });

  group('recommended strip', () {
    testWidgets(
      'seed: the two published initiatives, most signed share first',
      (tester) async {
        await _pumpHome(tester, petitions: _seedLike);
        final cards = find.byType(RecommendedCard);
        expect(cards, findsNWidgets(2));
        expect(
          find.descendant(
            of: cards.first,
            matching: find.text('Освещение в районном парке'),
          ),
          findsOneWidget,
        );
        expect(find.text('128 из 500 подписей'), findsOneWidget);
        expect(find.text('26%'), findsOneWidget);
        expect(find.text('64 из 400 подписей'), findsOneWidget);
        // category chip is a text on a solid surface, not on the picture
        expect(find.text('Благоустройство'), findsWidgets);
      },
    );

    testWidgets('card opens the initiative', (tester) async {
      await _pumpHome(tester, petitions: _seedLike);
      await tester.tap(find.byType(RecommendedCard).first);
      await _settle(tester);
      expect(find.byType(PetitionDetailScreen), findsOneWidget);
    });

    testWidgets('"All" goes to the Initiatives tab', (tester) async {
      await _pumpHome(tester, petitions: _seedLike);
      await tester.tap(find.text(_l('ru').homeSeeAll));
      await _settle(tester);
      expect(find.byType(PetitionsListScreen), findsOneWidget);
    });

    testWidgets('no cover: neutral placeholder; no published: short text', (
      tester,
    ) async {
      await _pumpHome(tester, petitions: [_petition('n1')]);
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      expect(find.byType(RecommendedCard), findsOneWidget);
    });

    testWidgets('empty list', (tester) async {
      await _pumpHome(tester, petitions: [_petition('d1', status: 'draft')]);
      expect(find.byType(RecommendedCard), findsNothing);
      expect(find.text(_l('ru').homeNoRecommended), findsOneWidget);
    });

    testWidgets('at most five cards', (tester) async {
      await _pumpHome(
        tester,
        petitions: [for (var i = 0; i < 8; i++) _petition('m$i', count: i + 1)],
      );
      expect(find.byType(RecommendedCard), findsNWidgets(5));
    });

    testWidgets('mirrored in RTL: the first card is at the right', (
      tester,
    ) async {
      await _pumpHome(tester, locale: 'he', petitions: _seedLike);
      final first = tester.getTopLeft(find.byType(RecommendedCard).first).dx;
      expect(first, greaterThan(100)); // starts at the right edge
    });
  });

  group('search field', () {
    testWidgets('tap opens Initiatives with the cursor in the search', (
      tester,
    ) async {
      await _pumpHome(tester);
      await tester.tap(find.text(_l('ru').homeSearchHint));
      await _settle(tester);
      expect(find.byType(PetitionsListScreen), findsOneWidget);
      final field = tester.widget<TextField>(
        find.descendant(
          of: find.byType(PetitionsListScreen),
          matching: find.byType(TextField),
        ),
      );
      expect(field.focusNode?.hasFocus, isTrue);
    });

    testWidgets('a new entry from Home starts a new search', (tester) async {
      final p = await _pumpHome(tester);
      await tester.tap(find.text(_l('ru').homeSearchHint));
      await _settle(tester);
      final list = find.descendant(
        of: find.byType(PetitionsListScreen),
        matching: find.byType(TextField),
      );
      await tester.enterText(list, 'парк');
      await tester.pump();
      expect(p.container.read(petitionsControllerProvider).searchQuery, 'парк');
      p.router.go('/home');
      await _settle(tester);
      // back on Home the field shows the hint, not the old query
      expect(
        find.descendant(
          of: find.byType(HomeSearchField),
          matching: find.text('парк'),
        ),
        findsNothing,
      );
      expect(find.text(_l('ru').homeSearchHint), findsOneWidget);
      await tester.tap(find.byType(HomeSearchField));
      await _settle(tester);
      final field = tester.widget<TextField>(list);
      expect(field.controller?.text, isEmpty);
      expect(p.container.read(petitionsControllerProvider).searchQuery, isEmpty);
      expect(field.focusNode?.hasFocus, isTrue);
    });
  });

  group('quick actions', () {
    for (final c in [
      ('createPetition', PetitionCreateScreen),
      ('myRequestsTitle', MyRequestsScreen),
      ('enforcement', EnforcementReportCreateScreen),
      ('createSheetComplaint', ComplaintCreateScreen),
    ]) {
      testWidgets('${c.$1} opens its place', (tester) async {
        final l = _l('ru');
        final label = {
          'createPetition': l.createPetition,
          'myRequestsTitle': l.myRequestsTitle,
          'enforcement': l.enforcement,
          'createSheetComplaint': l.createSheetComplaint,
        }[c.$1]!;
        await _pumpHome(tester);
        await tester.tap(
          find.descendant(
            of: find.byType(QuickActions),
            matching: find.text(label),
          ),
        );
        await _settle(tester);
        expect(find.byType(c.$2), findsOneWidget);
      });
    }
  });

  // Labels are not cut and every tile is a 48 dp target at 360 dp, all languages.
  for (final code in ['ru', 'en', 'he', 'ar']) {
    testWidgets('quick action labels fit at 360 dp ($code)', (tester) async {
      await _pumpHome(tester, locale: code, width: 360);
      final tiles = find.descendant(
        of: find.byType(QuickActions),
        matching: find.byType(InkWell),
      );
      expect(tiles, findsNWidgets(4));
      for (final element in tiles.evaluate()) {
        final size = tester.getSize(find.byWidget(element.widget));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
      final labels = find.descendant(
        of: find.byType(QuickActions),
        matching: find.byType(Text),
      );
      for (final element in labels.evaluate()) {
        final text = element.widget as Text;
        if (text.maxLines != 2) {
          continue; // the section title
        }
        final render = tester.renderObject<RenderParagraph>(
          find.byWidget(text),
        );
        expect(
          render.didExceedMaxLines,
          isFalse,
          reason: '${text.data} ($code)',
        );
        final box = tester.getRect(find.byWidget(text));
        final tile = tester.getRect(
          find
              .ancestor(of: find.byWidget(text), matching: find.byType(InkWell))
              .first,
        );
        expect(
          box.left,
          greaterThanOrEqualTo(tile.left - 0.5),
          reason: '${text.data} ($code)',
        );
        expect(
          box.right,
          lessThanOrEqualTo(tile.right + 0.5),
          reason: '${text.data} ($code)',
        );
        // no single word is wider than the tile (it would be broken or cut)
        for (final word in text.data!.split(' ')) {
          final painter = TextPainter(
            text: TextSpan(text: word, style: text.style),
            textDirection: Directionality.of(element),
          )..layout();
          expect(
            painter.width,
            lessThanOrEqualTo(tile.width - 4),
            reason: '"$word" ($code)',
          );
        }
      }
    });
  }

  // Accessibility guidelines for the home screen, four languages, including a
  // frame where the strip is scrolled to its last card.
  for (final code in ['ru', 'en', 'he', 'ar']) {
    for (final scrolled in [false, true]) {
      testWidgets(
        'home ($code${scrolled ? ', strip scrolled' : ''}): contrast, tap size, tap labels',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await _pumpHome(
            tester,
            locale: code,
            petitions: [
              for (var i = 0; i < 5; i++)
                _petition(
                  'a$i',
                  count: 50 + i,
                  cover: 'media/p1-park-lighting.png',
                  category: 'blagoustroystvo',
                ),
            ],
          );
          if (scrolled) {
            await tester.drag(
              find.byType(RecommendedCard).first,
              const Offset(-600, 0),
            );
            await tester.pump(const Duration(milliseconds: 500));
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
        },
      );
    }
  }

  testWidgets('profile has the temporary sign-out button', (tester) async {
    final p = await _pumpHome(tester);
    p.router.go('/profile');
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.widgetWithText(OutlinedButton, _l('ru').logout),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(OutlinedButton, _l('ru').logout));
    await _settle(tester);
    expect(find.byType(AuthGateScreen), findsOneWidget);
  });
}
