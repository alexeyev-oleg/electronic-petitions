// Stage 4.3: the initiative card (one main action per state, days left) and the
// status screen (five-step scale), in four languages.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/core/models/localized_text.dart';
import 'package:resident_app/core/models/petition_attachment.dart';
import 'package:resident_app/core/widgets/app_petition_attachment_gallery.dart';
import 'package:resident_app/core/utils/clock.dart';
import 'package:resident_app/core/utils/date_format.dart';
import 'package:resident_app/features/auth/application/auth_controller.dart';
import 'package:resident_app/features/petitions/application/petition.dart';
import 'package:resident_app/features/petitions/application/petition_action.dart';
import 'package:resident_app/features/petitions/application/petition_timeline.dart';
import 'package:resident_app/features/petitions/application/petitions_controller.dart';
import 'package:resident_app/features/petitions/application/petition_form_data.dart';
import 'package:resident_app/features/petitions/application/petitions_repository.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_detail_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_status_screen.dart';
import 'package:resident_app/features/petitions/presentation/widgets/petition_notice_block.dart';
import 'package:resident_app/shared/models/app_user.dart';
import 'package:resident_app/shared/models/kyc_status.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/mock_auth_repository.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:resident_app/shared/repositories/secure_storage_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _locales = ['ru', 'en', 'he', 'ar'];

/// The demo seed itself: p1 ... p7 exactly as the app shows them.
Map<String, Petition> _seed() {
  final json = jsonDecode(File('assets/mock/seed.json').readAsStringSync());
  return {
    for (final item in (json['petitions'] as List).cast<Map<String, dynamic>>())
      item['id'] as String: Petition.fromJson(item),
  };
}

Petition _with(
  Petition p, {
  bool signed = false,
  String? status,
  List<PetitionAttachment>? attachments,
}) => Petition(
  id: p.id,
  title: p.title,
  summary: p.summary,
  status: status ?? p.status,
  signatureCount: p.signatureCount,
  signatureGoal: p.signatureGoal,
  isOwnedByCurrentUser: p.isOwnedByCurrentUser,
  signedByCurrentUser: signed,
  attachments: attachments ?? p.attachments,
  submittedAt: p.submittedAt,
  category: p.category,
  coverImage: p.coverImage,
  officialResponse: p.officialResponse,
  rejectionReason: p.rejectionReason,
  moderationNote: p.moderationNote,
  number: p.number,
  district: p.district,
  collectUntil: p.collectUntil,
  statusHistory: p.statusHistory,
);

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

/// How far the resident has got with the checks.
enum _Checks { none, phone, all }

final _today = DateTime(2026, 12, 7);

Future<void> _pump(
  WidgetTester tester,
  Petition petition, {
  required Widget Function() screen,
  String locale = 'ru',
  _Checks checks = _Checks.all,
  DateTime? now,
  double width = 411,
  double height = 2400,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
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
      petitionsRepositoryProvider.overrideWithValue(_FakePetitions([petition])),
      clockProvider.overrideWithValue(() => now ?? _today),
    ],
  );
  addTearDown(container.dispose);
  final auth = container.read(authControllerProvider);
  await tester.runAsync(() async {
    await auth.ensureInitialized();
    await auth.signIn(email: 'resident@haifa.mock', password: 'x');
    if (checks != _Checks.none) {
      await auth.verifyPhoneOtp(
        phoneNumber: '+972501234567',
        otpCode: SecureStorageAuthRepository.mockOtpCode,
      );
    }
    if (checks == _Checks.all) {
      await auth.submitMockKyc(documentNumber: '12345678');
    }
  });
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
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, __) => screen()),
            GoRoute(
              path: '/petitions/:petitionId/status',
              builder: (_, s) => PetitionStatusScreen(
                petitionId: s.pathParameters['petitionId']!,
              ),
            ),
            GoRoute(
              path: '/auth/verify-phone',
              builder: (_, __) => const Text('verify-phone-screen'),
            ),
            GoRoute(
              path: '/auth/kyc',
              builder: (_, __) => const Text('kyc-screen'),
            ),
          ],
        ),
      ),
    ),
  );
  // The controller loads the list asynchronously through the fake repository.
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _pumpCard(
  WidgetTester tester,
  Petition p, {
  String locale = 'ru',
  _Checks checks = _Checks.all,
  DateTime? now,
}) => _pump(
  tester,
  p,
  screen: () => PetitionDetailScreen(petitionId: p.id),
  locale: locale,
  checks: checks,
  now: now,
);

Future<void> _pumpStatus(
  WidgetTester tester,
  Petition p, {
  String locale = 'ru',
}) => _pump(
  tester,
  p,
  screen: () => PetitionStatusScreen(petitionId: p.id),
  locale: locale,
);

AppLocalizations _l(String code) => AppLocalizations(Locale(code));

void main() {
  final seed = _seed();
  final p1 = seed['p1']!;
  final p2 = seed['p2']!;
  final p3 = seed['p3']!;
  final p5 = seed['p5']!;
  final p6 = seed['p6']!;
  final p7 = seed['p7']!;
  final draft = seed['p4']!; // the seed draft

  group('main action by state (resolvePetitionAction)', () {
    const ready = AppUser(
      id: 'u',
      email: 'a@b.c',
      phoneVerified: true,
      kycStatus: KycStatus.approved,
    );
    const phoneOnly = AppUser(id: 'u', email: 'a@b.c', phoneVerified: true);
    const nothing = AppUser(id: 'u', email: 'a@b.c');
    const noEmail = AppUser(id: 'u', email: 'a@b.c', emailVerified: false);

    test(
      'published: support, then checks in order e-mail, phone, identity',
      () {
        expect(resolvePetitionAction(p1, ready), PetitionAction.support);
        expect(resolvePetitionAction(p1, phoneOnly), PetitionAction.needKyc);
        expect(resolvePetitionAction(p1, nothing), PetitionAction.needPhone);
        expect(resolvePetitionAction(p1, noEmail), PetitionAction.needEmail);
      },
    );
    test('published and signed: supported, whatever the checks', () {
      expect(
        resolvePetitionAction(_with(p1, signed: true), ready),
        PetitionAction.supported,
      );
      expect(
        resolvePetitionAction(_with(p1, signed: true), nothing),
        PetitionAction.supported,
      );
    });
    test('other states say a note and never ask for checks', () {
      expect(resolvePetitionAction(p2, ready), PetitionAction.moderationNote);
      expect(resolvePetitionAction(p2, nothing), PetitionAction.moderationNote);
      expect(resolvePetitionAction(draft, ready), PetitionAction.draftNote);
      expect(resolvePetitionAction(p7, ready), PetitionAction.municipalNote);
    });
    test('closed states: no action and no checks, even unsigned', () {
      for (final user in [ready, nothing, phoneOnly, noEmail]) {
        expect(resolvePetitionAction(p5, user), PetitionAction.none);
        expect(resolvePetitionAction(p6, user), PetitionAction.none);
      }
    });
    test('no user: nothing to offer', () {
      expect(resolvePetitionAction(p1, null), PetitionAction.none);
    });
  });

  group('signature card and attachments (v4)', () {
    final ru = _l('ru');
    for (final p in [p1, p5, p7]) {
      testWidgets('${p.id}: collection happened, the card is shown', (
        tester,
      ) async {
        await _pumpCard(tester, p, checks: _Checks.none);
        expect(
          find.text(ru.signaturesOfGoal(p.signatureCount, p.signatureGoal)),
          findsOneWidget,
        );
        expect(find.text(ru.statusDetailsLink), findsOneWidget);
      });
    }
    for (final p in [p2, draft, p6]) {
      testWidgets('${p.id}: no collection, no card, only the link', (
        tester,
      ) async {
        await _pumpCard(tester, p, checks: _Checks.none);
        expect(
          find.text(ru.signaturesOfGoal(p.signatureCount, p.signatureGoal)),
          findsNothing,
        );
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(find.text(ru.statusDetailsLink), findsOneWidget);
      });
    }
    test('rejected after publication counts as collected', () {
      final late = Petition(
        id: p6.id,
        title: p6.title,
        summary: p6.summary,
        status: 'rejected',
        signatureCount: 90,
        signatureGoal: 300,
        isOwnedByCurrentUser: false,
        category: p6.category,
        statusHistory: [
          ...p6.statusHistory,
          PetitionStatusEntry(status: 'published', at: DateTime(2026, 9, 16)),
        ],
      );
      expect(hadSignatureCollection(late), isTrue);
      expect(hadSignatureCollection(p6), isFalse);
    });
    testWidgets('an attachment equal to the cover is not repeated', (
      tester,
    ) async {
      await _pumpCard(tester, p1);
      expect(find.byType(AppPetitionAttachmentGallery), findsNothing);
      expect(find.text('Вложения'), findsNothing);
    });
    testWidgets('another attachment is still shown', (tester) async {
      final other = PetitionAttachment(
        path: 'assets/mock/media/other.png',
        kind: PetitionAttachmentKind.photo,
        displayName: const LocalizedText({'ru': 'Другое', 'en': 'Other'}),
      );
      await _pumpCard(
        tester,
        _with(p1, attachments: [...p1.attachments, other]),
      );
      expect(find.byType(AppPetitionAttachmentGallery), findsOneWidget);
    });
    testWidgets('the status link keeps a tap area of 48 dp', (tester) async {
      await _pumpCard(tester, p2, checks: _Checks.none);
      final size = tester.getSize(
        find.ancestor(
          of: find.text(ru.statusDetailsLink),
          matching: find.byType(TextButton),
        ),
      );
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });

  group('days left', () {
    test('daysUntil counts calendar days', () {
      final end = DateTime(2026, 12, 10);
      expect(daysUntil(end, DateTime(2026, 12, 7, 23, 59)), 3);
      expect(daysUntil(end, DateTime(2026, 12, 10, 8)), 0);
      expect(daysUntil(end, DateTime(2026, 12, 11)), -1);
    });

    const cases = <String, Map<int, String>>{
      'ru': {
        1: 'Остался 1 день',
        2: 'Осталось 2 дня',
        4: 'Осталось 4 дня',
        5: 'Осталось 5 дней',
        11: 'Осталось 11 дней',
        12: 'Осталось 12 дней',
        21: 'Остался 21 день',
        22: 'Осталось 22 дня',
        25: 'Осталось 25 дней',
        111: 'Осталось 111 дней',
      },
      'en': {1: '1 day left', 2: '2 days left', 58: '58 days left'},
      'he': {
        1: 'נותר יום אחד',
        2: 'נותרו יומיים',
        3: 'נותרו 3 ימים',
        58: 'נותרו 58 ימים',
      },
      'ar': {
        1: 'تبقّى يوم واحد',
        2: 'تبقّى يومان',
        3: 'تبقّت 3 أيام',
        10: 'تبقّت 10 أيام',
        11: 'تبقّى 11 يومًا',
        58: 'تبقّى 58 يومًا',
        100: 'تبقّى 100 يومًا',
      },
    };
    for (final entry in cases.entries) {
      test('word forms (${entry.key})', () {
        final l = _l(entry.key);
        entry.value.forEach(
          (n, text) => expect(l.daysLeft(n), text, reason: '$n'),
        );
      });
    }

    for (final code in _locales) {
      testWidgets('published p1 shows days left ($code)', (tester) async {
        await _pumpCard(tester, p1, locale: code);
        // 07.12.2026 -> 03.02.2027 = 58 days
        expect(find.text(_l(code).daysLeft(58)), findsOneWidget);
      });
    }
    for (final code in _locales) {
      testWidgets('the last day: its own phrase, not "0 days" ($code)', (
        tester,
      ) async {
        await _pumpCard(
          tester,
          p1,
          locale: code,
          now: DateTime(2027, 2, 3, 18),
        );
        expect(find.text(_l(code).lastDayToSign), findsOneWidget);
        expect(find.text(_l(code).daysLeft(0)), findsNothing);
      });
    }
    test('last day wording', () {
      expect(_l('ru').lastDayToSign, 'Последний день сбора подписей');
      expect(_l('en').lastDayToSign, 'Last day to sign');
      expect(_l('he').lastDayToSign, 'היום האחרון לחתימה');
      expect(_l('ar').lastDayToSign, 'اليوم الأخير لجمع التوقيعات');
    });
    testWidgets('the period is over: collection ended', (tester) async {
      await _pumpCard(tester, p1, now: DateTime(2027, 3, 1));
      expect(find.text('Сбор подписей завершён'), findsOneWidget);
      expect(find.textContaining('Осталось'), findsNothing);
    });
    for (final code in _locales) {
      test('collection ended wording ($code)', () {
        expect(_l(code).collectionEnded, isNotEmpty);
      });
    }
    testWidgets('closed and in-review initiatives show no days', (
      tester,
    ) async {
      for (final p in [p5, p6, p7, p2]) {
        await _pumpCard(tester, p);
        expect(find.textContaining('Остал'), findsNothing, reason: p.id);
        expect(find.text('Сбор подписей завершён'), findsNothing, reason: p.id);
      }
    });
  });

  group('card: one main block per state (ru)', () {
    testWidgets('published, checks passed: support button, share below', (
      tester,
    ) async {
      await _pumpCard(tester, p1);
      expect(find.text('Поддержать инициативу'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.text('Поделиться'), findsOneWidget); // secondary button
      final support = tester.getTopLeft(find.byType(FilledButton)).dy;
      final share = tester.getTopLeft(find.byType(OutlinedButton)).dy;
      expect(share, greaterThan(support));
      expect(find.textContaining('Чтобы поддержать'), findsNothing);
    });
    testWidgets('no phone: one block and the phone button, no grey button', (
      tester,
    ) async {
      await _pumpCard(tester, p1, checks: _Checks.none);
      expect(
        find.text('Чтобы поддержать инициативу, подтвердите телефон.'),
        findsOneWidget,
      );
      expect(find.text('Подтвердить телефон'), findsOneWidget);
      expect(find.text('Поддержать инициативу'), findsNothing);
      expect(find.text('Пройти проверку личности'), findsNothing);
      final disabled = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .where((b) => b.onPressed == null);
      expect(disabled, isEmpty);
      await tester.tap(find.text('Подтвердить телефон'));
      await tester.pumpAndSettle();
      expect(find.text('verify-phone-screen'), findsOneWidget);
    });
    testWidgets('phone only: identity check block and button', (tester) async {
      await _pumpCard(tester, p1, checks: _Checks.phone);
      expect(
        find.text('Чтобы поддержать инициативу, пройдите проверку личности.'),
        findsOneWidget,
      );
      expect(find.text('Пройти проверку личности'), findsOneWidget);
      expect(find.text('Подтвердить телефон'), findsNothing);
      await tester.tap(find.text('Пройти проверку личности'));
      await tester.pumpAndSettle();
      expect(find.text('kyc-screen'), findsOneWidget);
    });
    testWidgets('signed: "Вы поддержали", no button, no hidden check hint', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpCard(tester, _with(p1, signed: true), checks: _Checks.none);
      expect(find.text('Вы поддержали'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Подписать можно')), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Чтобы поддержать')), findsNothing);
      semantics.dispose();
    });
    testWidgets('moderation_review: note, no signature controls', (
      tester,
    ) async {
      await _pumpCard(tester, p2, checks: _Checks.none);
      expect(
        find.text(
          'Инициатива на проверке, подписи откроются после публикации.',
        ),
        findsOneWidget,
      );
      expect(find.byType(FilledButton), findsNothing);
      expect(find.textContaining('подтвердите'), findsNothing);
    });
    testWidgets('draft: "visible only to you"', (tester) async {
      await _pumpCard(tester, draft, checks: _Checks.none);
      expect(find.text('Черновик виден только вам.'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });
    testWidgets('municipal_review: signatures collected', (tester) async {
      await _pumpCard(tester, p7);
      expect(
        find.text('Подписи собраны. Муниципалитет готовит ответ.'),
        findsOneWidget,
      );
      expect(find.byType(FilledButton), findsNothing);
    });
    testWidgets('implemented: municipality answer, no signing, no checks', (
      tester,
    ) async {
      await _pumpCard(tester, p5, checks: _Checks.none);
      expect(find.text('Ответ муниципалитета'), findsOneWidget);
      expect(
        find.textContaining('Переход и светофор установлены'),
        findsOneWidget,
      );
      expect(find.byType(FilledButton), findsNothing);
      expect(find.textContaining('подтвердите'), findsNothing);
      expect(find.text('Поддержать инициативу'), findsNothing);
      final block = tester.widget<PetitionNoticeBlock>(
        find.ancestor(
          of: find.text('Ответ муниципалитета'),
          matching: find.byType(PetitionNoticeBlock),
        ),
      );
      expect(block.colors.bg, const Color(0xFFE2F1E7)); // success
    });
    testWidgets('rejected: reason in danger colours, no signing', (
      tester,
    ) async {
      await _pumpCard(tester, p6, checks: _Checks.none);
      expect(find.text('Причина отказа'), findsOneWidget);
      expect(find.textContaining('Плату за парковку'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.textContaining('подтвердите'), findsNothing);
      final block = tester.widget<PetitionNoticeBlock>(
        find.ancestor(
          of: find.text('Причина отказа'),
          matching: find.byType(PetitionNoticeBlock),
        ),
      );
      expect(block.colors.bg, const Color(0xFFFBE5E2)); // danger
    });
    testWidgets('published with an official response (p3) shows both', (
      tester,
    ) async {
      await _pumpCard(tester, p3);
      expect(find.text('Поддержать инициативу'), findsOneWidget);
      expect(find.text('Ответ муниципалитета'), findsOneWidget);
    });
    testWidgets('own initiative shows the moderator comment', (tester) async {
      final own = Petition(
        id: 'm1',
        title: LocalizedText.user('Тест'),
        summary: LocalizedText.user('x'),
        status: 'moderation_review',
        signatureCount: 0,
        signatureGoal: 100,
        isOwnedByCurrentUser: true,
        moderationNote: LocalizedText.user('Уточните адрес'),
      );
      await _pumpCard(tester, own);
      expect(find.text('Комментарий модератора'), findsOneWidget);
      expect(find.text('Уточните адрес'), findsOneWidget);
    });
  });

  group('card: header and facts', () {
    testWidgets(
      'header has back and share, no QR icon; QR is in the share sheet',
      (tester) async {
        await _pumpCard(tester, p1);
        expect(find.byIcon(Icons.qr_code_2_outlined), findsNothing);
        await tester.tap(find.byTooltip('Поделиться инициативой'));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.qr_code_2_outlined), findsOneWidget);
      },
    );
    testWidgets('number line, status chip, district, no heart counter', (
      tester,
    ) async {
      await _pumpCard(tester, p1);
      final date = formatShortDate(p1.submittedAt!, 'ru');
      expect(find.textContaining('№'), findsOneWidget);
      expect(find.textContaining('2026-0001'), findsOneWidget);
      expect(find.textContaining('Подана'), findsOneWidget);
      expect(find.textContaining(date), findsOneWidget);
      expect(find.text('Хайфа, Кармель'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsNothing);
      expect(find.text('128 из 500 подписей'), findsOneWidget);
      expect(find.text('26%'), findsOneWidget);
    });
    testWidgets('the link opens the status screen', (tester) async {
      await _pumpCard(tester, p1);
      await tester.tap(find.text('Подробнее о статусе'));
      await tester.pumpAndSettle();
      expect(find.byType(PetitionStatusScreen), findsOneWidget);
    });
    testWidgets('no cover: no placeholder image, category as a plain chip', (
      tester,
    ) async {
      final bare = Petition(
        id: 'n1',
        title: LocalizedText.user('Без обложки'),
        summary: LocalizedText.user('x'),
        status: 'published',
        signatureCount: 1,
        signatureGoal: 10,
        isOwnedByCurrentUser: false,
        category: 'transport',
      );
      await _pumpCard(tester, bare);
      expect(find.byType(Image), findsNothing);
      expect(find.text('Транспорт'), findsOneWidget);
    });
    testWidgets('cover is 16:9 across the full width', (tester) async {
      await _pumpCard(tester, p1);
      final size = tester.getSize(find.byType(Image).first);
      expect(size.width, 411);
      expect(size.height, closeTo(411 * 9 / 16, 1));
    });
  });

  group('status scale (buildTimeline)', () {
    String describe(Petition p) => buildTimeline(p)
        .map((s) => '${s.number}:${s.state.name}${s.date != null ? '*' : ''}')
        .join(' ');

    test('p1 published: 1-2 passed, 3 current', () {
      expect(describe(p1), '1:done* 2:done* 3:current* 4:upcoming 5:upcoming');
    });
    test('p2 moderation: 1 passed, 2 current', () {
      expect(
        describe(p2),
        '1:done* 2:current* 3:upcoming 4:upcoming 5:upcoming',
      );
    });
    test('p7 municipal review: 4 current', () {
      expect(describe(p7), '1:done* 2:done* 3:done* 4:current* 5:upcoming');
    });
    test('p5 implemented: closes as implemented with its date', () {
      expect(describe(p5), '1:done* 2:done* 3:done* 4:done* 5:implemented*');
    });
    test('p6 rejected on moderation: the scale breaks at step 2', () {
      final steps = buildTimeline(p6);
      expect(
        describe(p6),
        '1:done* 2:rejected* 3:upcoming 4:upcoming 5:upcoming',
      );
      expect(steps[1].date, p6.statusHistory.last.at); // date of the rejection
    });
    test('rejected after publication closes at step 5', () {
      final late = Petition(
        id: 'r',
        title: LocalizedText.user('t'),
        summary: LocalizedText.user('s'),
        status: 'rejected',
        signatureCount: 1,
        signatureGoal: 2,
        isOwnedByCurrentUser: false,
        statusHistory: [
          PetitionStatusEntry(
            status: 'moderation_review',
            at: DateTime(2026, 1, 1),
          ),
          PetitionStatusEntry(status: 'published', at: DateTime(2026, 1, 3)),
          PetitionStatusEntry(status: 'rejected', at: DateTime(2026, 2, 1)),
        ],
      );
      expect(describe(late), '1:done 2:done* 3:done* 4:done 5:rejected*');
    });
    test('draft: step 1 current, no date', () {
      expect(
        describe(draft),
        '1:current 2:upcoming 3:upcoming 4:upcoming 5:upcoming',
      );
    });
    test('step dates come from the history', () {
      final steps = buildTimeline(p1);
      expect(steps[1].date, p1.statusHistory[0].at);
      expect(steps[2].date, p1.statusHistory[1].at);
    });
  });

  group('status screen', () {
    testWidgets('p1: five steps, current block "Идёт сбор подписей" (ru)', (
      tester,
    ) async {
      await _pumpStatus(tester, p1);
      expect(find.text('Статус инициативы'), findsOneWidget);
      expect(find.text('Освещение в районном парке'), findsOneWidget);
      for (final label in [
        'Подача',
        'Модерация',
        'Сбор подписей',
        'Рассмотрение',
        'Ответ',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Идёт сбор подписей'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2)); // passed steps
    });
    testWidgets(
      'p6: scale ends at "Отклонено" on step 2, text in danger colours',
      (tester) async {
        await _pumpStatus(tester, p6);
        expect(find.text('Отклонено'), findsOneWidget);
        expect(find.text('Инициатива отклонена'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle), findsOneWidget); // only step 1
        final block = tester.widget<PetitionNoticeBlock>(
          find.byType(PetitionNoticeBlock),
        );
        expect(block.colors.bg, const Color(0xFFFBE5E2));
      },
    );
    testWidgets('p7: step 4 current', (tester) async {
      await _pumpStatus(tester, p7);
      expect(find.text('Рассмотрение муниципалитетом'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    });
    testWidgets('p5: "Реализовано" closes the scale, success block', (
      tester,
    ) async {
      await _pumpStatus(tester, p5);
      expect(find.text('Реализовано'), findsOneWidget);
      expect(find.text('Инициатива реализована'), findsOneWidget);
    });
    testWidgets('draft: "Черновик ещё не подан", no submission date', (
      tester,
    ) async {
      await _pumpStatus(tester, draft);
      expect(find.text('Черновик ещё не подан'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(find.textContaining('Подана'), findsNothing);
      // The number and the creation date instead (seed p4: 15.11.2026).
      expect(
        find.textContaining(_l('ru').draftCreatedOn('15.11.2026')),
        findsOneWidget,
      );
    });
    testWidgets('draft card: "Черновик от <date>" instead of "Подана"', (
      tester,
    ) async {
      await _pumpCard(tester, draft, checks: _Checks.none);
      expect(
        find.textContaining(_l('ru').draftCreatedOn('15.11.2026')),
        findsOneWidget,
      );
      expect(find.textContaining('Подана'), findsNothing);
    });
    testWidgets('step semantics: "Шаг 2 из 5, Модерация, пройден <date>"', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpStatus(tester, p1);
      final date = formatShortDate(p1.statusHistory[0].at, 'ru');
      expect(
        find.bySemanticsLabel(
          RegExp('^Шаг 2 из 5, Модерация, пройден .*$date'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          RegExp('^Шаг 3 из 5, Сбор подписей, текущий шаг'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('^Шаг 5 из 5, Ответ, впереди')),
        findsOneWidget,
      );
      semantics.dispose();
    });
    for (final code in ['he', 'ar']) {
      testWidgets('scale is mirrored in $code: the numbers sit at the right', (
        tester,
      ) async {
        await _pumpStatus(tester, p1, locale: code);
        final one = tester.getCenter(find.text('1'));
        expect(one.dx, greaterThan(411 / 2));
      });
    }
    testWidgets('LTR: the numbers sit at the left', (tester) async {
      await _pumpStatus(tester, p1);
      expect(tester.getCenter(find.text('1')).dx, lessThan(411 / 2));
    });
    for (final code in _locales) {
      test('status texts exist in $code', () {
        final l = _l(code);
        for (final t in [
          l.statusTextDraftTitle,
          l.statusTextModerationTitle,
          l.statusTextPublishedTitle,
          l.statusTextMunicipalTitle,
          l.statusTextImplementedTitle,
          l.statusTextRejectedTitle,
          l.stepSubmit,
          l.stepModeration,
          l.stepCollect,
          l.stepReview,
          l.stepAnswer,
        ]) {
          expect(t, isNotEmpty);
        }
        expect(l.stepOf(2, 5), contains('2'));
      });
    }
  });

  group('accessibility guidelines', () {
    Future<void> check(WidgetTester tester) async {
      final semantics = tester.ensureSemantics();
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
    }

    for (final code in _locales) {
      testWidgets('card p1, can support ($code)', (tester) async {
        await _pumpCard(tester, p1, locale: code);
        await check(tester);
      });
      testWidgets('card p1, needs phone ($code)', (tester) async {
        await _pumpCard(tester, p1, locale: code, checks: _Checks.none);
        await check(tester);
      });
      testWidgets('card p5, municipality answer ($code)', (tester) async {
        await _pumpCard(tester, p5, locale: code);
        await check(tester);
      });
      testWidgets('card p6, rejection reason ($code)', (tester) async {
        await _pumpCard(tester, p6, locale: code);
        await check(tester);
      });
      for (final id in ['p1', 'p5', 'p6', 'p7', 'p4']) {
        testWidgets('status $id ($code)', (tester) async {
          await _pumpStatus(tester, seed[id]!, locale: code);
          await check(tester);
        });
      }
    }
  });
}
