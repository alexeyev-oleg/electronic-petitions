import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/initial_locale.dart';
import 'package:resident_app/features/profile/application/preferences_controller.dart';
import 'package:resident_app/shared/repositories/mock_preferences_repository.dart';

Future<PreferencesController> _launch(
  MockPreferencesRepository repo,
  List<Locale> phone,
) async {
  final controller = PreferencesController(
    repository: repo,
    deviceLocales: phone,
  );
  await controller.ensureInitialized();
  return controller;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('resolveInitialLocale', () {
    for (final code in ['he', 'ar', 'ru', 'en']) {
      test('phone in $code gives $code', () {
        expect(
          resolveInitialLocale(
            savedCode: null,
            deviceLocales: [Locale(code, 'IL')],
          ).languageCode,
          code,
        );
      });
    }

    test('legacy Android code iw is Hebrew', () {
      expect(
        resolveInitialLocale(
          savedCode: null,
          deviceLocales: const [Locale('iw', 'IL')],
        ).languageCode,
        'he',
      );
    });

    test('first supported language in the phone list is used', () {
      expect(
        resolveInitialLocale(
          savedCode: null,
          deviceLocales: const [Locale('fr'), Locale('ar'), Locale('en')],
        ).languageCode,
        'ar',
      );
    });

    test('unsupported phone language or empty list falls back to English', () {
      expect(
        resolveInitialLocale(
          savedCode: null,
          deviceLocales: const [Locale('am'), Locale('es')],
        ).languageCode,
        'en',
      );
      expect(
        resolveInitialLocale(
          savedCode: null,
          deviceLocales: const [],
        ).languageCode,
        'en',
      );
    });

    test('a saved choice wins over the phone', () {
      expect(
        resolveInitialLocale(
          savedCode: 'ru',
          deviceLocales: const [Locale('he')],
        ).languageCode,
        'ru',
      );
    });

    test('an unknown saved code is ignored', () {
      expect(
        resolveInitialLocale(
          savedCode: 'xx',
          deviceLocales: const [Locale('ar')],
        ).languageCode,
        'ar',
      );
    });
  });

  group('PreferencesController', () {
    test('first launch follows the phone and saves nothing', () async {
      final repo = MockPreferencesRepository();
      final controller = await _launch(repo, const [Locale('he', 'IL')]);
      expect(controller.locale.languageCode, 'he');
      expect(await repo.getLocale(), isNull);
    });

    test('without a choice every launch follows the phone', () async {
      final repo = MockPreferencesRepository();
      expect(
        (await _launch(repo, const [Locale('he')])).locale.languageCode,
        'he',
      );
      expect(
        (await _launch(repo, const [Locale('ar')])).locale.languageCode,
        'ar',
      );
      expect(
        (await _launch(repo, const [Locale('fr')])).locale.languageCode,
        'en',
      );
    });

    test(
      'a choice made in Settings beats the phone on the next launch',
      () async {
        final repo = MockPreferencesRepository();
        final first = await _launch(repo, const [Locale('he')]);
        await first.setLocale(const Locale('ru'));
        expect(first.locale.languageCode, 'ru');

        final second = await _launch(repo, const [Locale('ar')]);
        expect(second.locale.languageCode, 'ru');
      },
    );
  });
}
