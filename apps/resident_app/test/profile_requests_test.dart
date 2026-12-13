// Stage 4.5: the short profile, the settings screen and the common
// "My requests" list with filters.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/router/app_router.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/core/models/localized_text.dart';
import 'package:resident_app/core/models/media_attachment.dart';
import 'package:resident_app/core/widgets/app_feature_tile.dart';
import 'package:resident_app/features/auth/application/auth_controller.dart';
import 'package:resident_app/features/auth/presentation/screens/auth_gate_screen.dart';
import 'package:resident_app/features/auth/presentation/screens/kyc_verification_screen.dart';
import 'package:resident_app/features/auth/presentation/screens/phone_verification_screen.dart';
import 'package:resident_app/features/complaints/application/complaint.dart';
import 'package:resident_app/features/complaints/application/complaints_controller.dart';
import 'package:resident_app/features/complaints/application/complaints_repository.dart';
import 'package:resident_app/features/complaints/presentation/screens/complaint_create_screen.dart';
import 'package:resident_app/features/enforcement/application/enforcement_controller.dart';
import 'package:resident_app/features/enforcement/application/enforcement_report.dart';
import 'package:resident_app/features/enforcement/application/enforcement_repository.dart';
import 'package:resident_app/features/enforcement/presentation/screens/enforcement_report_create_screen.dart';
import 'package:resident_app/features/notifications/application/app_notification.dart';
import 'package:resident_app/features/notifications/application/notifications_controller.dart';
import 'package:resident_app/features/notifications/presentation/screens/inbox_screen.dart';
import 'package:resident_app/features/notifications/presentation/widgets/notification_row.dart';
import 'package:resident_app/features/petitions/application/petition.dart';
import 'package:resident_app/features/petitions/application/petition_action.dart';
import 'package:resident_app/features/petitions/application/petition_form_data.dart';
import 'package:resident_app/features/petitions/application/petitions_controller.dart';
import 'package:resident_app/features/petitions/application/petitions_repository.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_create_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_detail_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petitions_list_screen.dart';
import 'package:resident_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:resident_app/features/notifications/application/notifications_repository.dart';
import 'package:resident_app/features/requests/application/request_item.dart';
import 'package:resident_app/core/models/location_confirm_payload.dart';
import 'package:resident_app/features/petitions/presentation/widgets/petition_list_card.dart';
import 'package:resident_app/core/widgets/app_status_chip.dart';
import 'package:resident_app/features/requests/presentation/screens/my_requests_screen.dart';
import 'package:resident_app/features/shell/presentation/create_sheet.dart';
import 'package:resident_app/shared/models/app_user.dart';
import 'package:resident_app/shared/models/kyc_status.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/mock_auth_repository.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:resident_app/shared/repositories/secure_storage_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class _FakeComplaints implements ComplaintsRepository {
  _FakeComplaints(this.items);
  final List<Complaint> items;

  @override
  Future<List<Complaint>> fetchComplaints() async => items;
  @override
  Future<Complaint?> fetchComplaintById(String id) async =>
      items.where((c) => c.id == id).firstOrNull;
  @override
  Future<Complaint> createComplaint({
    required String title,
    required String description,
    required String locationLabel,
    required bool geoMismatch,
    double? latitude,
    double? longitude,
    required List<MediaAttachment> mediaAttachments,
  }) => throw UnimplementedError();
}

class _FakeReports implements EnforcementRepository {
  _FakeReports(this.items);
  final List<EnforcementReport> items;

  @override
  Future<List<EnforcementReport>> fetchReports() async => items;
  @override
  Future<EnforcementReport?> fetchReportById(String id) async =>
      items.where((r) => r.id == id).firstOrNull;
  @override
  Future<EnforcementReport> createReport({
    required String title,
    required String description,
    required String locationLabel,
    required bool geoMismatch,
    double? latitude,
    double? longitude,
    required List<MediaAttachment> mediaAttachments,
  }) => throw UnimplementedError();
}

class _FakeNotifications implements NotificationsRepository {
  _FakeNotifications(this.items);
  final List<AppNotification> items;

  @override
  Future<List<AppNotification>> fetchNotifications() async => items;
  @override
  Future<void> markAsRead(String id) async {}
}

LocalizedText _t(String text) => LocalizedText.user(text);

Petition _petition(
  String id,
  String title, {
  String status = 'published',
  bool mine = true,
  bool signed = false,
  DateTime? at,
  int? draftStep,
}) => Petition(
  id: id,
  title: _t(title),
  summary: _t('summary'),
  status: status,
  signatureCount: 10,
  signatureGoal: 100,
  isOwnedByCurrentUser: mine,
  signedByCurrentUser: signed,
  submittedAt: at,
  draftStep: draftStep,
);

Complaint _complaint(String id, String title, DateTime? at) => Complaint(
  id: id,
  title: _t(title),
  description: _t('d'),
  status: 'triage',
  locationLabel: _t('l'),
  submittedAt: at,
);

EnforcementReport _report(String id, String title, DateTime? at) =>
    EnforcementReport(
      id: id,
      title: _t(title),
      description: _t('d'),
      status: 'triage',
      locationLabel: _t('l'),
      geoMismatch: false,
      trustLabel: 'standard',
      submittedAt: at,
    );

AppNotification _note(String id, String title, DateTime at, {String? link}) =>
    AppNotification(
      id: id,
      title: _t(title),
      body: _t('body $id'),
      createdAt: at,
      isRead: false,
      deepLink: link,
    );

DateTime _d(int day) => DateTime.utc(2026, 11, day, 9);

/// Initiatives (newest change: p-new), a complaint and a violation report in
/// between, and an old one without a date.
List<Petition> _somePetitions() => [
  _petition('p1', 'Освещение двора', at: _d(10)),
  _petition('p2', 'Новая лавочка', status: 'draft', at: _d(20), draftStep: 2),
  _petition('p3', 'Чужая инициатива', mine: false, signed: true, at: _d(5)),
];

class _Pumped {
  _Pumped(this.router, this.container, this.auth);
  final GoRouter router;
  final ProviderContainer container;
  final AuthController auth;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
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

/// Signs the resident in with the phone confirmed and the given check status.
class _KycRepo extends MockAuthRepository {
  _KycRepo(this.status) : super(delay: Duration.zero);
  final KycStatus status;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async => (await super.signIn(email: email, password: password)).copyWith(
    phoneNumber: '+972501234567',
    phoneVerified: true,
    kycStatus: status,
  );
}

Future<_Pumped> _pump(
  WidgetTester tester, {
  String route = '/profile',
  String locale = 'ru',
  double width = 411,
  bool phone = false,
  bool kyc = false,
  KycStatus? kycStatus,
  List<Petition>? petitions,
  List<Complaint>? complaints,
  List<EnforcementReport>? reports,
  List<AppNotification>? notifications,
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
        kycStatus == null
            ? MockAuthRepository(delay: Duration.zero)
            : _KycRepo(kycStatus),
      ),
      petitionsRepositoryProvider.overrideWithValue(
        _FakePetitions(petitions ?? _somePetitions()),
      ),
      complaintsRepositoryProvider.overrideWithValue(
        _FakeComplaints(
          complaints ?? [_complaint('c1', 'Яма на дороге', _d(15))],
        ),
      ),
      enforcementRepositoryProvider.overrideWithValue(
        _FakeReports(reports ?? [_report('e1', 'Машина на газоне', _d(12))]),
      ),
      notificationsRepositoryProvider.overrideWithValue(
        _FakeNotifications(
          notifications ??
              [
                _note('n1', 'Первое', _d(1), link: '/petitions/p1'),
                _note('n2', 'Второе', _d(2)),
                _note('n3', 'Третье', _d(3), link: '/complaints/c1'),
                _note('n4', 'Четвёртое', _d(4), link: '/enforcement/e1'),
              ],
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  final auth = container.read(authControllerProvider);
  await tester.runAsync(() async {
    await auth.ensureInitialized();
    await auth.signIn(email: 'resident@haifa.mock', password: 'x');
    if (phone || kyc) {
      await auth.verifyPhoneOtp(
        phoneNumber: '+972501234567',
        otpCode: SecureStorageAuthRepository.mockOtpCode,
      );
    }
    if (kyc) {
      await auth.submitMockKyc(documentNumber: '12345678');
    }
  });
  final router = buildAppRouter(auth: auth, initialLocation: route);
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

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester);
}

Finder _filterChip(String label) => find.widgetWithText(FilterChip, label);

bool _selected(WidgetTester tester, String label) =>
    tester.widget<FilterChip>(_filterChip(label)).selected;

/// Texts of the request cards, top to bottom.
List<String> _cardTitles(WidgetTester tester, List<String> known) {
  final found = <(double, String)>[];
  for (final title in known) {
    for (final element in find.text(title).evaluate()) {
      found.add((tester.getTopLeft(find.byWidget(element.widget)).dy, title));
    }
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final f in found) f.$2];
}

void main() {
  setUpAll(_loadRubik);

  group('profile header and badge', () {
    testWidgets('no checks passed: one badge "Проверка не завершена"', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.text(_l('ru').profileBadgeIncomplete), findsOneWidget);
      expect(find.text(_l('ru').profileBadgeVerified), findsNothing);
      // The main line is the e-mail; there is no name.
      expect(
        tester.widget<Text>(find.byKey(const Key('profile-main-line'))).data,
        contains('resident@haifa.mock'),
      );
    });

    testWidgets(
      'phone confirmed, identity not: still incomplete, phone shown',
      (tester) async {
        await _pump(tester, phone: true);
        expect(find.text(_l('ru').profileBadgeIncomplete), findsOneWidget);
        expect(find.byKey(const Key('profile-phone-line')), findsOneWidget);
      },
    );

    testWidgets('everything passed: "Проверенный житель"', (tester) async {
      await _pump(tester, kyc: true);
      expect(find.text(_l('ru').profileBadgeVerified), findsOneWidget);
      expect(find.text(_l('ru').profileBadgeIncomplete), findsNothing);
    });

    test('verified needs e-mail, phone and identity', () {
      const user = AppUser(id: 'u', email: 'a@b.c');
      expect(nextCheckAction(user), PetitionAction.needPhone);
      expect(
        nextCheckAction(user.copyWith(emailVerified: false)),
        PetitionAction.needEmail,
      );
      expect(
        nextCheckAction(user.copyWith(phoneVerified: true)),
        PetitionAction.needKyc,
      );
      expect(
        nextCheckAction(
          user.copyWith(phoneVerified: true, kycStatus: KycStatus.approved),
        ),
        isNull,
      );
    });
  });

  group('checks block', () {
    testWidgets('phone first, with one button that opens the phone screen', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.byKey(const Key('profile-checks')), findsOneWidget);
      expect(find.text(_l('ru').profileNeedPhone), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, _l('ru').startKycAction),
        findsNothing,
      );
      await _tap(
        tester,
        find.widgetWithText(FilledButton, _l('ru').verifyPhoneAction),
      );
      expect(find.byType(PhoneVerificationScreen), findsOneWidget);
    });

    testWidgets('after the phone: the identity check button', (tester) async {
      await _pump(tester, phone: true);
      expect(find.text(_l('ru').profileNeedKyc), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, _l('ru').verifyPhoneAction),
        findsNothing,
      );
      await _tap(
        tester,
        find.widgetWithText(FilledButton, _l('ru').startKycAction),
      );
      expect(find.byType(KycVerificationScreen), findsOneWidget);
    });

    testWidgets('after everything: no block, no buttons', (tester) async {
      await _pump(tester, kyc: true);
      expect(find.byKey(const Key('profile-checks')), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.text(_l('ru').verifyPhoneAction), findsNothing);
      expect(find.text(_l('ru').startKycAction), findsNothing);
    });

    testWidgets('the identity screen shows the status once', (tester) async {
      await _pump(tester, route: '/auth/kyc', phone: true);
      expect(find.byType(KycVerificationScreen), findsOneWidget);
      expect(
        find.text(_l('ru').localizedStatus('not_started')),
        findsOneWidget,
      );
    });
  });

  group('counters', () {
    testWidgets('values: supported, created with drafts, requests', (
      tester,
    ) async {
      await _pump(tester);
      String valueIn(String key) =>
          tester.getSemantics(find.byKey(Key(key))).label;
      final handle = tester.ensureSemantics();
      expect(
        valueIn('counter-supported'),
        '${_l('ru').profileStatSupported}: 1',
      );
      expect(valueIn('counter-created'), '${_l('ru').profileStatCreated}: 2');
      expect(valueIn('counter-requests'), '${_l('ru').profileStatRequests}: 2');
      handle.dispose();
    });

    testWidgets('every counter equals the rows of the list it opens', (
      tester,
    ) async {
      final p = await _pump(tester);
      final handle = tester.ensureSemantics();
      int valueOf(String key) => int.parse(
        tester.getSemantics(find.byKey(Key(key))).label.split(': ').last,
      );
      final supported = valueOf('counter-supported');
      final created = valueOf('counter-created');
      final requests = valueOf('counter-requests');
      handle.dispose();
      // The fixture has a draft among the resident's initiatives: it counts.
      expect(created, 2);

      await _tap(tester, find.byKey(const Key('counter-supported')));
      expect(find.byType(PetitionListCard), findsNWidgets(supported));

      p.router.go('/profile');
      await _settle(tester);
      await _tap(tester, find.byKey(const Key('counter-created')));
      expect(find.byType(RequestCard), findsNWidgets(created));

      p.router.go('/profile');
      await _settle(tester);
      await _tap(tester, find.byKey(const Key('counter-requests')));
      expect(find.byType(RequestCard), findsNWidgets(requests));
    });

    testWidgets('each counter leads to its own list', (tester) async {
      final p = await _pump(tester);
      await _tap(tester, find.byKey(const Key('counter-created')));
      expect(find.byType(MyRequestsScreen), findsOneWidget);
      expect(_selected(tester, _l('ru').petitions), isTrue);

      p.router.go('/profile');
      await _settle(tester);
      await _tap(tester, find.byKey(const Key('counter-requests')));
      // Complaints and violation reports together: both chips are selected.
      expect(_selected(tester, _l('ru').complaints), isTrue);
      expect(_selected(tester, _l('ru').requestsFilterViolations), isTrue);
      expect(_selected(tester, _l('ru').petitions), isFalse);
      expect(_selected(tester, _l('ru').filterAll), isFalse);
      expect(find.text('Яма на дороге'), findsOneWidget);
      expect(find.text('Машина на газоне'), findsOneWidget);
      expect(find.text('Освещение двора'), findsNothing);

      p.router.go('/profile');
      await _settle(tester);
      await _tap(tester, find.byKey(const Key('counter-supported')));
      expect(find.byType(PetitionsListScreen), findsOneWidget);
      expect(find.text('Чужая инициатива'), findsOneWidget);
      expect(find.text('Освещение двора'), findsNothing);
    });
  });

  testWidgets('the "Supported by me" chip is brought into view (360 dp)', (
    tester,
  ) async {
    final p = await _pump(tester, route: '/petitions', width: 360);
    p.container
        .read(petitionsControllerProvider)
        .setStatusFilter(PetitionStatusFilter.supported);
    await _settle(tester);
    final chip = find.widgetWithText(FilterChip, _l('ru').filterSupported);
    expect(tester.widget<FilterChip>(chip).selected, isTrue);
    final rect = tester.getRect(chip);
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(360));
  });

  group('"Supported by me" with nothing supported', () {
    for (final code in ['ru', 'en', 'he', 'ar']) {
      testWidgets('own text, the button returns to "All" ($code)', (
        tester,
      ) async {
        final l = _l(code);
        final p = await _pump(
          tester,
          route: '/petitions',
          locale: code,
          petitions: [
            _petition('p1', 'Освещение двора', mine: true, at: _d(3)),
          ],
        );
        p.container
            .read(petitionsControllerProvider)
            .setStatusFilter(PetitionStatusFilter.supported);
        await _settle(tester);
        expect(find.text(l.petitionsEmptySupported), findsOneWidget);
        expect(find.text(l.noPetitionsMatch), findsNothing);
        // No way into creation from here: the only action is to browse.
        expect(find.text(l.createPetition), findsNothing);
        await _tap(tester, find.text(l.petitionsBrowse));
        expect(find.byType(PetitionsListScreen), findsOneWidget);
        expect(_selected(tester, l.filterAll), isTrue);
        expect(find.text('Освещение двора'), findsOneWidget);
      });
    }

    testWidgets('a search that finds nothing keeps the usual text', (
      tester,
    ) async {
      final l = _l('ru');
      final p = await _pump(
        tester,
        route: '/petitions',
        petitions: [_petition('p1', 'Освещение двора', mine: true, at: _d(3))],
      );
      final c = p.container.read(petitionsControllerProvider)
        ..setStatusFilter(PetitionStatusFilter.supported)
        ..setSearchQuery('нет такого');
      expect(c.filteredPetitions, isEmpty);
      await _settle(tester);
      expect(find.text(l.noPetitionsMatch), findsOneWidget);
      expect(find.text(l.petitionsEmptySupported), findsNothing);
    });
  });

  group('identity check screen', () {
    // status -> (call to action on top, a line under the chip, the form)
    final cases = <KycStatus, (bool, String?, bool)>{
      KycStatus.notStarted: (true, null, true),
      KycStatus.pending: (false, 'checking', false),
      KycStatus.manualReview: (false, 'checking', false),
      KycStatus.approved: (false, 'approved', false),
      KycStatus.rejected: (true, null, true),
    };
    for (final entry in cases.entries) {
      testWidgets('${entry.key.name}: one status, no contradicting banner', (
        tester,
      ) async {
        final l = _l('ru');
        await _pump(tester, route: '/auth/kyc', kycStatus: entry.key);
        final (callToAction, hint, form) = entry.value;
        // The status is shown once: one chip, and never the old second banner.
        expect(find.byType(AppStatusChip), findsOneWidget);
        expect(find.text(l.kycApprovedNotice), findsNothing);
        expect(
          find.text(l.kycVerificationHelp),
          callToAction ? findsOneWidget : findsNothing,
        );
        expect(
          find.text(l.kycApprovedHint),
          hint == 'approved' ? findsOneWidget : findsNothing,
        );
        expect(
          find.text(l.kycCheckingHint),
          hint == 'checking' ? findsOneWidget : findsNothing,
        );
        // No document block, and no resubmit button, once it is confirmed or
        // with the staff.
        expect(
          find.text(l.submitKycAction),
          form ? findsOneWidget : findsNothing,
        );
        expect(
          find.text(l.kycDocumentStepTitle),
          form ? findsOneWidget : findsNothing,
        );
      });
    }
  });

  group('latest notifications', () {
    testWidgets('three newest, newest first', (tester) async {
      await _pump(tester);
      expect(find.text('Четвёртое'), findsOneWidget);
      expect(find.text('Третье'), findsOneWidget);
      expect(find.text('Второе'), findsOneWidget);
      expect(find.text('Первое'), findsNothing);
      expect(_cardTitles(tester, ['Четвёртое', 'Третье', 'Второе']), [
        'Четвёртое',
        'Третье',
        'Второе',
      ]);
    });

    testWidgets('"Все" opens the notifications screen', (tester) async {
      await _pump(tester);
      await _tap(tester, find.widgetWithText(TextButton, _l('ru').homeSeeAll));
      expect(find.byType(InboxScreen), findsOneWidget);
    });

    testWidgets('a tap acts like on the notifications screen', (tester) async {
      await _pump(tester);
      await _tap(tester, find.text('Четвёртое'));
      // /enforcement/e1 is the violation report card inside the tab.
      expect(find.text('Машина на газоне'), findsWidgets);
    });

    testWidgets(
      'notification rows: kind icon, dot while unread, chevron only with a link',
      (tester) async {
        await _pump(tester, route: '/home/inbox');
        expect(find.byType(InboxScreen), findsOneWidget);
        expect(find.byIcon(Icons.open_in_new), findsNothing);
        expect(find.byIcon(Icons.mark_email_unread_outlined), findsNothing);
        // Kind icons: initiative, complaint, violation, no link at all.
        Finder inRows(IconData icon) => find.descendant(
          of: find.byType(NotificationRow),
          matching: find.byIcon(icon),
        );
        expect(inRows(Icons.how_to_vote_outlined), findsOneWidget);
        expect(inRows(Icons.report_problem_outlined), findsOneWidget);
        expect(inRows(Icons.local_police_outlined), findsOneWidget);
        expect(inRows(Icons.notifications_none), findsOneWidget);
        // Every row is unread: four dots; three of them lead somewhere.
        expect(find.byIcon(Icons.circle), findsNWidgets(4));
        expect(find.byIcon(Icons.chevron_right), findsNWidgets(3));
        // The text of the notification is on this screen.
        expect(find.text('body n1'), findsOneWidget);
        // Opening one marks it read: its dot goes, the chevron stays.
        await _tap(tester, find.text('Первое'));
        await _tap(tester, find.byType(BackButton));
        expect(find.byType(InboxScreen), findsOneWidget);
        expect(find.byIcon(Icons.circle), findsNWidgets(3));
        expect(find.byIcon(Icons.chevron_right), findsNWidgets(3));
      },
    );

    // "Back" from a card opened by a notification returns to where the
    // resident came from, whichever tab the card lives in.
    for (final entry in {
      'Первое': 'p1', // initiative
      'Третье': 'c1', // complaint
      'Четвёртое': 'e1', // violation report
    }.entries) {
      for (final from in ['/profile', '/home/inbox']) {
        testWidgets('${entry.key} from $from: Back returns to $from', (
          tester,
        ) async {
          final p = await _pump(tester, route: from);
          if (from == '/profile' && entry.key == 'Первое') {
            // The profile shows only the three newest.
            await _tap(
              tester,
              find.widgetWithText(TextButton, _l('ru').homeSeeAll),
            );
            expect(find.byType(InboxScreen), findsOneWidget);
          }
          final viaAll = from == '/profile' && entry.key == 'Первое';
          await _tap(tester, find.text(entry.key));
          expect(find.byType(InboxScreen), findsNothing);
          await _tap(tester, find.byType(BackButton));
          if (viaAll) {
            // Opened from the full list: back to the full list.
            expect(find.byType(InboxScreen), findsOneWidget);
          } else {
            expect(p.router.routerDelegate.currentConfiguration.uri.path, from);
          }
        });
      }
    }

    // Text of the resident or the municipality follows its own content, not
    // the interface (stage 4.6a).
    TextDirection? directionOf(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).textDirection;

    for (final route in ['/home/inbox', '/profile']) {
      testWidgets('notification text keeps its own direction ($route)', (
        tester,
      ) async {
        await _pump(
          tester,
          route: route,
          locale: 'he',
          notifications: [
            _note('n1', 'Your initiative was published', _d(1)),
            _note('n2', 'היוזמה שלך פורסמה', _d(2)),
          ],
        );
        expect(
          directionOf(tester, 'Your initiative was published'),
          TextDirection.ltr,
        );
        expect(directionOf(tester, 'היוזמה שלך פורסמה'), TextDirection.rtl);
      });
    }

    testWidgets('inbox body follows its own direction too', (tester) async {
      await _pump(
        tester,
        route: '/home/inbox',
        locale: 'he',
        notifications: [_note('n1', 'Title', _d(1))],
      );
      expect(directionOf(tester, 'body n1'), TextDirection.ltr);
    });

    testWidgets('complaint and violation cards: own direction', (tester) async {
      await _pump(
        tester,
        route: '/requests/complaints/c1',
        locale: 'he',
        complaints: [_complaint('c1', 'Broken street lamp', _d(15))],
      );
      expect(directionOf(tester, 'Broken street lamp'), TextDirection.ltr);
      await _pump(
        tester,
        route: '/requests/enforcement/e1',
        locale: 'he',
        reports: [_report('e1', 'Car on the lawn', _d(12))],
      );
      expect(directionOf(tester, 'Car on the lawn'), TextDirection.ltr);
    });

    testWidgets('violation card shows the reliability in words', (
      tester,
    ) async {
      await _pump(
        tester,
        route: '/requests/enforcement/e1',
        reports: [_report('e1', 'Машина на газоне', _d(12))],
      );
      final l = _l('ru');
      expect(
        find.textContaining('${l.trustLevelLabel}: Обычная'),
        findsOneWidget,
      );
      expect(find.textContaining('standard'), findsNothing);
    });

    testWidgets('no notifications: one line', (tester) async {
      await _pump(tester, notifications: const []);
      expect(find.byKey(const Key('profile-no-notifications')), findsOneWidget);
      expect(find.text(_l('ru').profileNoNotifications), findsOneWidget);
    });
  });

  group('settings', () {
    testWidgets('the gear opens it; all items are there', (tester) async {
      await _pump(tester);
      await _tap(tester, find.byTooltip(_l('ru').settingsTitle));
      expect(find.byType(SettingsScreen), findsOneWidget);
      final l = _l('ru');
      expect(find.text(l.language), findsWidgets);
      expect(find.text(l.notificationPreferences), findsOneWidget);
      expect(find.byKey(const Key('demo-mode-section')), findsOneWidget);
      for (final title in [
        l.helpAndSupport,
        l.helpFaq,
        l.aboutApp,
        l.contactFeedbackTitle,
      ]) {
        await tester.ensureVisible(find.widgetWithText(AppFeatureTile, title));
        expect(find.widgetWithText(AppFeatureTile, title), findsOneWidget);
      }
      expect(find.widgetWithText(OutlinedButton, l.logout), findsOneWidget);
    });

    testWidgets('the profile itself no longer has the long tail', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.byKey(const Key('demo-mode-section')), findsNothing);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.byType(AppFeatureTile), findsNothing);
      expect(
        find.widgetWithText(OutlinedButton, _l('ru').logout),
        findsNothing,
      );
    });

    testWidgets('"Выйти" signs out', (tester) async {
      final p = await _pump(tester, route: '/profile/settings');
      await _tap(tester, find.widgetWithText(OutlinedButton, _l('ru').logout));
      expect(find.byType(AuthGateScreen), findsOneWidget);
      expect(p.auth.isAuthenticated, isFalse);
    });

    testWidgets('help items open their screens', (tester) async {
      await _pump(tester, route: '/profile/settings');
      await _tap(tester, find.widgetWithText(AppFeatureTile, _l('ru').helpFaq));
      expect(find.text(_l('ru').helpFaq), findsWidgets);
    });
  });

  group('my requests', () {
    final known = [
      'Освещение двора',
      'Новая лавочка',
      'Яма на дороге',
      'Машина на газоне',
    ];

    testWidgets('all of mine, newest change first, with a date', (
      tester,
    ) async {
      await _pump(tester, route: '/requests');
      expect(_cardTitles(tester, known), [
        'Новая лавочка',
        'Яма на дороге',
        'Машина на газоне',
        'Освещение двора',
      ]);
      // The other person's initiative is not mine.
      expect(find.text('Чужая инициатива'), findsNothing);
      expect(find.textContaining('20.11.2026'), findsOneWidget);
      expect(_selected(tester, _l('ru').filterAll), isTrue);
    });

    testWidgets('records without a date go last', (tester) async {
      await _pump(
        tester,
        route: '/requests',
        complaints: [
          _complaint('c0', 'Без даты', null),
          _complaint('c1', 'Яма на дороге', _d(15)),
        ],
      );
      expect(
        _cardTitles(tester, ['Яма на дороге', 'Без даты', 'Новая лавочка']),
        ['Новая лавочка', 'Яма на дороге', 'Без даты'],
      );
    });

    testWidgets('each filter shows only its kind', (tester) async {
      await _pump(tester, route: '/requests');
      final l = _l('ru');
      await _tap(tester, _filterChip(l.petitions));
      expect(_cardTitles(tester, known), ['Новая лавочка', 'Освещение двора']);
      await _tap(tester, _filterChip(l.complaints));
      expect(_cardTitles(tester, known), ['Яма на дороге']);
      await _tap(tester, _filterChip(l.requestsFilterViolations));
      expect(_cardTitles(tester, known), ['Машина на газоне']);
      await _tap(tester, _filterChip(l.filterAll));
      expect(_cardTitles(tester, known), hasLength(4));
    });

    testWidgets('a link with ?filter= opens that filter', (tester) async {
      final p = await _pump(tester, route: '/requests?filter=violations');
      expect(_selected(tester, _l('ru').requestsFilterViolations), isTrue);
      p.router.go('/requests?filter=complaints');
      await _settle(tester);
      expect(_selected(tester, _l('ru').complaints), isTrue);
    });

    testWidgets('?filter=reports with nothing: one phrase, complaint button', (
      tester,
    ) async {
      await _pump(
        tester,
        route: '/requests?filter=reports',
        complaints: const [],
        reports: const [],
      );
      expect(find.text(_l('ru').requestsEmptyReports), findsOneWidget);
      await _tap(
        tester,
        find.widgetWithText(FilledButton, _l('ru').createComplaint),
      );
      expect(find.byType(ComplaintCreateScreen), findsOneWidget);
    });

    testWidgets('a chip tap leaves the combined filter', (tester) async {
      await _pump(tester, route: '/requests?filter=reports');
      await _tap(tester, _filterChip(_l('ru').complaints));
      expect(_selected(tester, _l('ru').complaints), isTrue);
      expect(_selected(tester, _l('ru').requestsFilterViolations), isFalse);
      expect(find.text('Машина на газоне'), findsNothing);
    });

    testWidgets('old list routes lead to the list with the filter', (
      tester,
    ) async {
      final p = await _pump(tester, route: '/requests');
      for (final (path, label) in [
        ('/requests/petitions', _l('ru').petitions),
        ('/requests/complaints', _l('ru').complaints),
        ('/requests/enforcement', _l('ru').requestsFilterViolations),
      ]) {
        p.router.go(path);
        await _settle(tester);
        expect(find.byType(MyRequestsScreen), findsOneWidget, reason: path);
        expect(_selected(tester, label), isTrue, reason: path);
      }
    });

    testWidgets('a tap opens the card of its kind', (tester) async {
      await _pump(tester, route: '/requests');
      await _tap(tester, find.text('Освещение двора'));
      expect(find.byType(PetitionDetailScreen), findsOneWidget);
    });

    testWidgets('a draft opens the wizard on its saved step', (tester) async {
      await _pump(tester, route: '/requests');
      await _tap(tester, find.text('Новая лавочка'));
      final screen = tester.widget<PetitionCreateScreen>(
        find.byType(PetitionCreateScreen),
      );
      expect(screen.draftId, 'p2');
    });

    testWidgets('empty filters: one phrase and a button for that kind', (
      tester,
    ) async {
      await _pump(
        tester,
        route: '/requests',
        petitions: const [],
        complaints: const [],
        reports: const [],
      );
      final l = _l('ru');
      expect(find.text(l.requestsEmptyAll), findsOneWidget);
      await _tap(tester, find.widgetWithText(FilledButton, l.tabCreate));
      expect(find.byType(CreateSheet), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await _settle(tester);

      for (final (chip, message, action, screen) in [
        (l.petitions, l.noPetitionsYet, l.createPetition, PetitionCreateScreen),
        (
          l.complaints,
          l.emptyComplaints,
          l.createComplaint,
          ComplaintCreateScreen,
        ),
        (
          l.requestsFilterViolations,
          l.emptyEnforcementReports,
          l.createEnforcementReport,
          EnforcementReportCreateScreen,
        ),
      ]) {
        await _tap(tester, _filterChip(chip));
        expect(find.text(message), findsOneWidget, reason: chip);
        await _tap(tester, find.widgetWithText(FilledButton, action));
        expect(find.byType(screen), findsOneWidget, reason: chip);
        // Back to the list for the next kind.
        tester.element(find.byType(screen)).pop();
        await _settle(tester);
      }
    });

    test('sortRequests: newest first, undated last, stable', () {
      RequestItem item(String id, DateTime? at) => RequestItem(
        kind: RequestKind.complaint,
        id: id,
        title: _t(id),
        status: 'triage',
        changedAt: at,
      );
      final sorted = sortRequests([
        item('x', null),
        item('a', _d(1)),
        item('y', null),
        item('b', _d(9)),
        item('c', _d(9)),
      ]);
      expect([for (final i in sorted) i.id], ['b', 'c', 'a', 'x', 'y']);
    });

    test('Petition.lastChangedAt: newest history entry', () {
      final p = Petition(
        id: 'p',
        title: _t('t'),
        summary: _t('s'),
        status: 'published',
        signatureCount: 0,
        signatureGoal: 1,
        isOwnedByCurrentUser: true,
        submittedAt: _d(1),
        statusHistory: [
          PetitionStatusEntry(status: 'draft', at: _d(1)),
          PetitionStatusEntry(status: 'published', at: _d(7)),
        ],
      );
      expect(p.lastChangedAt, _d(7));
    });
  });

  // Accessibility guidelines and narrow screens, four languages.
  for (final code in ['ru', 'en', 'he', 'ar']) {
    for (final route in ['/profile', '/requests', '/profile/settings']) {
      testWidgets('$route ($code): contrast, tap size, tap labels', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await _pump(tester, route: route, locale: code, phone: true);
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

  for (final code in ['ru', 'ar']) {
    for (final route in ['/profile', '/requests', '/profile/settings']) {
      testWidgets('360 dp ($code) $route: no overflow', (tester) async {
        await _pump(tester, route: route, locale: code, width: 360);
        expect(tester.takeException(), isNull);
        final size = tester.view.physicalSize / tester.view.devicePixelRatio;
        final texts = find
            .byType(Text)
            .evaluate()
            .where(
              (e) => find
                  .ancestor(
                    of: find.byWidget(e.widget),
                    matching: find.byType(FilterChip),
                  )
                  .evaluate()
                  .isEmpty,
            );
        for (final element in texts) {
          final rect = tester.getRect(find.byWidget(element.widget));
          expect(rect.left, greaterThanOrEqualTo(-0.5));
          expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
        }
      });
    }
  }

  testWidgets('RTL: counters follow the reading direction (he)', (
    tester,
  ) async {
    await _pump(tester, locale: 'he');
    final supported = tester.getCenter(
      find.byKey(const Key('counter-supported')),
    );
    final requests = tester.getCenter(
      find.byKey(const Key('counter-requests')),
    );
    expect(supported.dx, greaterThan(requests.dx));
  });

  group('4.6b-2: the screens stage 4 had not touched', () {
    for (final code in ['ru', 'en', 'he', 'ar']) {
      testWidgets('initiatives list ($code, 360 dp): compact cards', (
        tester,
      ) async {
        await _pump(tester, route: '/petitions', locale: code, width: 360);
        final l = _l(code);
        expect(tester.takeException(), isNull);
        // No "+" and no folder in the app bar.
        final bar = find.byType(AppBar);
        expect(
          find.descendant(of: bar, matching: find.byIcon(Icons.add)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: bar,
            matching: find.byIcon(Icons.folder_copy_outlined),
          ),
          findsNothing,
        );
        final cards = find.byType(PetitionListCard);
        expect(cards, findsWidgets);
        // The published initiative shows "N of M" and the bar; the draft shows
        // no signature numbers at all.
        final published = find.ancestor(
          of: find.text('Освещение двора'),
          matching: cards,
        );
        expect(
          find.descendant(
            of: published,
            matching: find.text(l.signaturesOfGoal(10, 100)),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: published,
            matching: find.byType(LinearProgressIndicator),
          ),
          findsOneWidget,
        );
        final draft = find.ancestor(
          of: find.text('Новая лавочка'),
          matching: cards,
        );
        expect(
          find.descendant(
            of: draft,
            matching: find.text(l.signaturesOfGoal(10, 100)),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: draft,
            matching: find.byType(LinearProgressIndicator),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: draft,
            matching: find.textContaining(l.signatureCountLabel),
          ),
          findsNothing,
        );
      });

      testWidgets('notifications ($code, 360 dp): no overflow', (tester) async {
        await _pump(tester, route: '/home/inbox', locale: code, width: 360);
        expect(tester.takeException(), isNull);
        expect(find.byType(NotificationRow), findsNWidgets(4));
      });

      testWidgets('complaint card ($code, 360 dp): date and status sentence', (
        tester,
      ) async {
        final l = _l(code);
        await _pump(
          tester,
          route: '/requests/complaints/c1',
          locale: code,
          width: 360,
        );
        expect(tester.takeException(), isNull);
        expect(
          find.text(
            l.requestSubmittedOn(
              '15.11.2026'.replaceAll(
                '.',
                (code == 'en' || code == 'ar') ? '/' : '.',
              ),
            ),
          ),
          findsOneWidget,
        );
        expect(find.text(l.statusHint('triage')!), findsOneWidget);
      });

      testWidgets('violation card ($code, 360 dp): no banner once sent', (
        tester,
      ) async {
        final l = _l(code);
        await _pump(
          tester,
          route: '/requests/enforcement/e1',
          locale: code,
          width: 360,
          reports: [
            EnforcementReport(
              id: 'e1',
              title: _t('Машина на газоне'),
              description: _t('d'),
              status: 'review_required',
              locationLabel: _t('l'),
              geoMismatch: true,
              trustLabel: 'low_geo_confidence',
              submittedAt: _d(12),
            ),
          ],
        );
        expect(tester.takeException(), isNull);
        expect(find.text(l.manualAddressRequiredNotice), findsNothing);
        expect(find.text(l.statusHint('review_required')!), findsOneWidget);
        // The reliability line stays.
        expect(
          find.textContaining(l.trustLabelText('low_geo_confidence')),
          findsOneWidget,
        );
      });
    }

    for (final code in ['en', 'ru', 'he', 'ar']) {
      test(
        'requestSubmittedOn ($code): label differs from the status chip word',
        () {
          final l = _l(code);
          final label = l.requestSubmittedOn('').trim();
          final chip = l.localizedStatus('submitted');
          expect(label.startsWith(chip), isFalse);
        },
      );
    }

    testWidgets('en: date line is "Date submitted", not the chip word', (
      tester,
    ) async {
      final l = _l('en');
      await _pump(
        tester,
        route: '/requests/complaints/c1',
        locale: 'en',
        width: 360,
        complaints: [
          Complaint(
            id: 'c1',
            title: _t('Broken street lamp'),
            description: _t('d'),
            status: 'submitted',
            locationLabel: _t('l'),
            submittedAt: _d(13),
          ),
        ],
      );
      expect(find.text(l.localizedStatus('submitted')), findsOneWidget);
      expect(find.textContaining('Date submitted: '), findsOneWidget);
      expect(find.textContaining('Submitted:'), findsNothing);
    });

    testWidgets('a record without a date shows no date line at all', (
      tester,
    ) async {
      final l = _l('ru');
      await _pump(
        tester,
        route: '/requests/complaints/c1',
        complaints: [_complaint('c1', 'Яма на дороге', null)],
      );
      expect(find.textContaining(l.requestSubmittedOn('')), findsNothing);
      expect(find.textContaining('Дата подачи'), findsNothing);
      expect(find.textContaining('—'), findsNothing);
      // The status sentence is still there.
      expect(find.text(l.statusHint('triage')!), findsOneWidget);

      await _pump(
        tester,
        route: '/requests/enforcement/e1',
        reports: [_report('e1', 'Машина на газоне', null)],
      );
      expect(find.textContaining('Дата подачи'), findsNothing);
      expect(find.textContaining('—'), findsNothing);
    });

    test('every status of a complaint or a report has a sentence', () {
      for (final code in ['ru', 'en', 'he', 'ar']) {
        final l = _l(code);
        for (final status in [
          'submitted',
          'submitted_with_media',
          'triage',
          'review_required',
          'dispatch_task',
          'field_in_progress',
          'in_progress',
          'resolved',
          'validated',
          'validated_warning',
          'validated_fine',
          'validated_no_action',
          'merged',
          'merged_with_existing_case',
          'rejected',
          'invalid',
        ]) {
          expect(l.statusHint(status), isNotNull, reason: '$code $status');
        }
        expect(l.statusHint('something_else'), isNull);
      }
    });

    for (final code in ['ru', 'en', 'he', 'ar']) {
      testWidgets(
        'confirm the place ($code, 360 dp): "±N" glued to the number',
        (tester) async {
          final p = await _pump(tester, locale: code, width: 360);
          p.router.push(
            '/location/confirm',
            extra: const LocationConfirmPayload(
              locationLabel: '32.79000, 34.99000',
              latitude: 32.79,
              longitude: 34.99,
              geoMismatch: false,
              accuracyMeters: 25,
            ),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull);
          expect(find.textContaining('\u2066±25\u2069'), findsOneWidget);
          expect(find.textContaining('32.79'), findsNothing);
        },
      );
    }
  });
}
