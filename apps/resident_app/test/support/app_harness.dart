// Set-up of the stage 7.3a2 widget tests: a signed-in resident, the real repositories on the real demo
// data (assets/mock/seed.json), real screens behind the real router, a 360 dp phone.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/router/app_router.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/features/auth/application/auth_controller.dart';
import 'package:resident_app/features/complaints/application/complaints_controller.dart';
import 'package:resident_app/features/enforcement/application/enforcement_controller.dart';
import 'package:resident_app/features/notifications/application/notifications_controller.dart';
import 'package:resident_app/features/petitions/application/petitions_controller.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/mock_auth_repository.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:resident_app/shared/repositories/secure_storage_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'tap_sizes.dart';

const testLocales = ['ru', 'en', 'he', 'ar'];

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (i > 10 && find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  expectNoErrorPage(tester, 'settle');
}

/// Loads the four lists of the demo data (the screens do it themselves when they open; here all of
/// them are needed whichever screen is open) on the real clock (the mock store reads preferences and
/// the asset bundle), and fails with a clear message if they are not there within 10 s.
Future<void> awaitDataLoaded(WidgetTester tester, ProviderContainer c) async {
  final petitions = c.read(petitionsControllerProvider);
  final complaints = c.read(complaintsControllerProvider);
  final reports = c.read(enforcementControllerProvider);
  final notes = c.read(notificationsControllerProvider);
  bool ready() =>
      petitions.petitions.isNotEmpty &&
      complaints.complaints.isNotEmpty &&
      reports.reports.isNotEmpty &&
      notes.items.isNotEmpty &&
      !petitions.isLoading &&
      !complaints.isLoading &&
      !reports.isLoading &&
      !notes.isLoading;
  await tester.runAsync(() async {
    await Future.wait([
      petitions.load(),
      complaints.load(),
      reports.load(),
      notes.load(),
    ]);
    for (var i = 0; i < 200 && !ready(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  });
  expect(ready(), isTrue, reason: 'the demo data did not load within 10 s');
}

class ResidentApp {
  ResidentApp(this.tester, this.router, this.container, this.auth);

  final WidgetTester tester;
  final GoRouter router;
  final ProviderContainer container;
  final AuthController auth;

  Future<void> open(String path, {Object? extra}) async {
    router.go(path, extra: extra);
    await settle(tester);
  }
}

/// [height] is the screen height in dp ([width] dp wide). The default is a phone (360 x 640); pass a
/// tall one to draw a whole list at once. [boundary] puts a RepaintBoundary with this key around the
/// app, for tests that read pixels. [overrides] replace providers (the default is none: real
/// repositories on the demo data). [verified] passes the phone and identity checks of the signed-in resident (the sign button needs both). [signedIn] false opens the app before sign-in (onboarding, login).
Future<ResidentApp> startResident(
  WidgetTester tester,
  String code, {
  String route = '/home',
  double width = 360,
  double height = 640,
  GlobalKey? boundary,
  List<Override> overrides = const [],
  bool signedIn = true,
  bool verified = false,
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
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  final auth = container.read(authControllerProvider);
  await tester.runAsync(() async {
    await auth.ensureInitialized();
    if (signedIn) {
      await auth.signIn(email: 'resident@haifa.mock', password: 'x');
      if (verified) {
        await auth.verifyPhoneOtp(
          phoneNumber: '+972501234567',
          otpCode: SecureStorageAuthRepository.mockOtpCode,
        );
        await auth.submitMockKyc(documentNumber: '12345678');
      }
    }
  });
  final router = buildAppRouter(auth: auth, initialLocation: route);
  addTearDown(router.dispose);
  Widget app = UncontrolledProviderScope(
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
  );
  if (boundary != null) {
    app = RepaintBoundary(key: boundary, child: app);
  }
  await tester.pumpWidget(app);
  await awaitDataLoaded(tester, container);
  await settle(tester);
  return ResidentApp(tester, router, container, auth);
}
