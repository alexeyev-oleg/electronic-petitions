// Stage 4.6a: phone and identity checks: one status, no leftover call to
// action, back to where they were opened from, and the checks kept per e-mail.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/router/app_router.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/features/auth/application/auth_controller.dart';
import 'package:resident_app/features/auth/presentation/screens/kyc_verification_screen.dart';
import 'package:resident_app/features/auth/presentation/screens/phone_verification_screen.dart';
import 'package:resident_app/shared/models/kyc_status.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:resident_app/shared/repositories/secure_storage_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Pumped {
  _Pumped(this.router, this.auth, this.l10n);
  final GoRouter router;
  final AuthController auth;
  final AppLocalizations l10n;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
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

Future<_Pumped> _pump(
  WidgetTester tester, {
  required String route,
  String locale = 'ru',
  String email = 'resident@haifa.mock',
}) async {
  tester.view.physicalSize = const Size(411 * 3, 1800 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      authRepositoryProvider.overrideWithValue(
        SecureStorageAuthRepository(
          storage: const FlutterSecureStorage(),
          delay: Duration.zero,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  final auth = container.read(authControllerProvider);
  await tester.runAsync(() async {
    await auth.ensureInitialized();
    await auth.signIn(email: email, password: 'x');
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
  return _Pumped(router, auth, AppLocalizations(Locale(locale)));
}

/// The repository talks to (mock) storage on the real clock.
Future<void> _phoneConfirmed(WidgetTester tester, _Pumped p) async {
  await tester.runAsync(
    () =>
        p.auth.verifyPhoneOtp(phoneNumber: '+972501234567', otpCode: '123456'),
  );
  await _settle(tester);
}

Future<void> _verifyPhoneOnScreen(WidgetTester tester, _Pumped p) async {
  await tester.enterText(find.byType(TextFormField).first, '+972501234567');
  await tester.tap(find.text(p.l10n.sendOtpAction));
  await _settle(tester);
  await tester.enterText(find.byType(TextFormField).last, '123456');
  await tester.tap(find.text(p.l10n.verifyPhoneAction));
  await _settle(tester);
}

Future<void> _passKycOnScreen(WidgetTester tester, _Pumped p) async {
  await tester.enterText(find.byType(TextFormField).first, '12345678');
  await tester.tap(find.text(p.l10n.simulateDocumentCapture));
  await tester.pump();
  await tester.tap(find.text(p.l10n.simulateSelfieCapture));
  await tester.pump();
  await tester.ensureVisible(find.text(p.l10n.submitKycAction));
  await tester.tap(find.text(p.l10n.submitKycAction));
  await _settle(tester);
}

void main() {
  setUpAll(() async {
    // Warm the bundle cache: the first read inside a test never completes.
    TestWidgetsFlutterBinding.ensureInitialized();
    await rootBundle.loadString('assets/mock/seed.json');
  });

  group('phone screen', () {
    testWidgets('before: call to action and demo code; after: status once', (
      tester,
    ) async {
      final p = await _pump(tester, route: '/auth/verify-phone');
      expect(find.text(p.l10n.phoneVerificationHelp), findsOneWidget);
      expect(
        find.text(p.l10n.mockOtpHint(SecureStorageAuthRepository.mockOtpCode)),
        findsOneWidget,
      );
      await _phoneConfirmed(tester, p);
      expect(find.text(p.l10n.phoneVerificationHelp), findsNothing);
      expect(find.text(p.l10n.mockOtpHint('123456')), findsNothing);
      expect(find.textContaining(p.l10n.phoneVerifiedLabel), findsOneWidget);
    });
  });

  group('back to where they were opened from', () {
    testWidgets('phone: profile -> phone -> verify -> profile', (tester) async {
      final p = await _pump(tester, route: '/profile');
      await tester.tap(find.text(p.l10n.verifyPhoneAction));
      await _settle(tester);
      expect(find.byType(PhoneVerificationScreen), findsOneWidget);
      await _verifyPhoneOnScreen(tester, p);
      expect(find.byType(PhoneVerificationScreen), findsNothing);
      expect(find.byKey(const Key('profile-checks')), findsOneWidget);
    });

    testWidgets('identity: profile -> check -> submit -> profile', (
      tester,
    ) async {
      final p = await _pump(tester, route: '/profile');
      await _phoneConfirmed(tester, p);
      await tester.tap(find.text(p.l10n.startKycAction));
      await _settle(tester);
      expect(find.byType(KycVerificationScreen), findsOneWidget);
      await _passKycOnScreen(tester, p);
      expect(p.auth.currentUser!.kycStatus, KycStatus.approved);
      expect(find.byType(KycVerificationScreen), findsNothing);
    });
  });

  group('home banner follows the state', () {
    testWidgets('phone -> identity -> nothing', (tester) async {
      final p = await _pump(tester, route: '/home');
      expect(find.text(p.l10n.phoneVerificationBanner), findsOneWidget);
      expect(find.text(p.l10n.kycRequiredBanner), findsNothing);

      await _phoneConfirmed(tester, p);
      expect(find.text(p.l10n.phoneVerificationBanner), findsNothing);
      expect(find.text(p.l10n.kycRequiredBanner), findsOneWidget);

      await tester.runAsync(
        () => p.auth.submitMockKyc(documentNumber: '12345678'),
      );
      await _settle(tester);
      expect(find.text(p.l10n.phoneVerificationBanner), findsNothing);
      expect(find.text(p.l10n.kycRequiredBanner), findsNothing);
    });
  });

  group('checks are kept per e-mail', () {
    testWidgets('sign out and in again with the same e-mail', (tester) async {
      final p = await _pump(tester, route: '/profile');
      await _phoneConfirmed(tester, p);
      await tester.runAsync(
        () => p.auth.submitMockKyc(documentNumber: '12345678'),
      );
      await tester.runAsync(() async {
        await p.auth.signOut();
        await p.auth.signIn(email: 'resident@haifa.mock', password: 'x');
      });
      final user = p.auth.currentUser!;
      expect(user.phoneVerified, isTrue);
      expect(user.kycStatus, KycStatus.approved);
      // Upper case is the same e-mail.
      await tester.runAsync(() async {
        await p.auth.signOut();
        await p.auth.signIn(email: 'Resident@Haifa.mock', password: 'x');
      });
      expect(p.auth.currentUser!.phoneVerified, isTrue);
      // Another e-mail starts clean.
      await tester.runAsync(() async {
        await p.auth.signOut();
        await p.auth.signIn(email: 'other@haifa.mock', password: 'x');
      });
      expect(p.auth.currentUser!.phoneVerified, isFalse);
      expect(p.auth.currentUser!.kycStatus, KycStatus.notStarted);
    });
  });
}
