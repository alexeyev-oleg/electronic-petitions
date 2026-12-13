// Stage 4.4: the four-step wizard for creating an initiative, on the real router
// and the real mock repository: the whole way to "under review", validation,
// drafts, the cover, accessibility and RTL in four languages.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/router/app_router.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/app/theme/design_tokens.dart';
import 'package:resident_app/core/models/device_location.dart';
import 'package:resident_app/core/models/localized_text.dart';
import 'package:resident_app/core/models/petition_attachment.dart';
import 'package:resident_app/core/services/location_capture_service.dart';
import 'package:resident_app/core/services/media_picker_service.dart';
import 'package:resident_app/core/services/petition_attachment_picker_service.dart';
import 'package:resident_app/features/auth/application/auth_controller.dart';
import 'package:resident_app/features/petitions/application/petition_form_data.dart';
import 'package:resident_app/features/petitions/application/petitions_controller.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_create_screen.dart';
import 'package:resident_app/features/petitions/presentation/screens/petition_detail_screen.dart';
import 'package:resident_app/features/petitions/presentation/widgets/create_step_indicator.dart';
import 'package:resident_app/features/requests/presentation/screens/my_requests_screen.dart';
import 'package:resident_app/features/complaints/presentation/screens/complaint_create_screen.dart';
import 'package:resident_app/features/complaints/presentation/screens/complaint_detail_screen.dart';
import 'package:resident_app/features/enforcement/presentation/screens/enforcement_report_create_screen.dart';
import 'package:resident_app/features/enforcement/presentation/screens/enforcement_report_detail_screen.dart';
import 'package:resident_app/features/location/presentation/screens/location_confirm_screen.dart';
import 'package:resident_app/features/complaints/application/complaints_controller.dart';
import 'package:resident_app/features/enforcement/application/enforcement_controller.dart';
import 'package:resident_app/shared/repositories/auth_repository_provider.dart';
import 'package:resident_app/shared/repositories/mock_auth_repository.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _locales = ['ru', 'en', 'he', 'ar'];

class _FakePicker extends PetitionAttachmentPickerService {
  _FakePicker() : super(mediaPicker: MediaPickerService());

  @override
  Future<List<PetitionAttachment>> pickPhotosFromGallery({
    required int remainingSlots,
  }) async => [
    for (final name in ['first.jpg', 'second.jpg'].take(remainingSlots))
      PetitionAttachment(
        path: '/tmp/$name',
        kind: PetitionAttachmentKind.photo,
        displayName: LocalizedText.user(name),
      ),
  ];
}

class _FakeLocation extends LocationCaptureService {
  @override
  Future<DeviceLocation?> captureCurrentLocation() async =>
      const DeviceLocation(latitude: 48.85, longitude: 2.35, geoMismatch: true);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

class _App {
  _App(this.tester, this.container, this.router);
  final WidgetTester tester;
  final ProviderContainer container;
  final GoRouter router;
}

/// Signed-in app on the real router, with the wizard open over "Обращения".
Future<_App> _pumpWizard(
  WidgetTester tester, {
  String locale = 'ru',
  double width = 411,
  String location = '/petitions/create',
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
      petitionAttachmentPickerServiceProvider.overrideWithValue(_FakePicker()),
      locationCaptureServiceProvider.overrideWithValue(_FakeLocation()),
    ],
  );
  addTearDown(container.dispose);
  final auth = container.read(authControllerProvider);
  await tester.runAsync(() async {
    await auth.ensureInitialized();
    await auth.signIn(email: 'resident@haifa.mock', password: 'x');
  });
  final router = buildAppRouter(auth: auth, initialLocation: '/requests');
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
  // Load the list in real time, so that saving later does not depend on timing.
  // The list loads in real time in the test zone; wait until it is there, so
  // that a late answer of this load cannot overwrite a draft saved later.
  // (Not inside runAsync: since 4.5 the tab also starts the complaint and
  // report loads, and awaiting the shared seed read there waits for them.)
  final petitions = container.read(petitionsControllerProvider);
  for (var i = 0; i < 100; i++) {
    if (!petitions.isLoading && petitions.petitions.isNotEmpty) {
      break;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await _settle(tester);
  router.push(location);
  await _settle(tester);
  return _App(tester, container, router);
}

AppLocalizations _l(String code) => AppLocalizations(Locale(code));

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).hitTestable();
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await _settle(tester);
}

Future<void> _fillStep1(WidgetTester tester, AppLocalizations l) async {
  await tester.enterText(find.byType(TextField).at(0), 'Новая лавочка у школы');
  await tester.enterText(
    find.byType(TextField).at(1),
    'Нужна лавочка у входа.',
  );
  await _tapText(tester, l.wizCategoryPick);
  await _tapText(tester, l.localizedCategory('transport'));
  await tester.pump();
}

Future<void> _fillStep2(WidgetTester tester, AppLocalizations l) async {
  await _tapText(tester, l.wizDistrictPick);
  await _tapText(tester, petitionDistricts[2].resolve(l.locale.languageCode));
}

PetitionsController _controller(_App app) =>
    app.container.read(petitionsControllerProvider);

void main() {
  setUpAll(() async {
    final loader = FontLoader('Rubik');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/rubik/Rubik-$weight.ttf'));
    }
    await loader.load();
    // The demo seed is read through the cached rootBundle; warm it here, in the
    // real zone, so that no test waits for a read started inside another one.
    await rootBundle.loadString('assets/mock/seed.json');
  });

  testWidgets('all four steps lead to "under review"', (tester) async {
    final l = _l('ru');
    final app = await _pumpWizard(tester);
    expect(find.text(l.wizTitleLabel), findsWidgets);

    await _fillStep1(tester, l);
    await _tapText(tester, l.wizNext);
    expect(find.text(l.wizDistrictLabel), findsWidgets);

    await _fillStep2(tester, l);
    await _tapText(tester, l.wizNext);
    expect(find.text(l.wizCoverHint), findsOneWidget);

    // A photo is not required, but here one is added.
    await _tapText(tester, l.pickFromGallery);
    await _tapText(tester, l.wizNext);

    // Review: every block, the next-steps line and the send button.
    expect(find.text('Новая лавочка у школы'), findsOneWidget);
    expect(find.text(l.wizEdit), findsNWidgets(3));
    expect(find.text(l.wizWhatNext), findsOneWidget);

    await _tapText(tester, l.wizSubmit);
    final created = _controller(app).myPetitions.first;
    expect(created.status, 'moderation_review');
    expect(created.category, 'transport');
    expect(created.coverImage, '/tmp/first.jpg');
    expect(created.attachments.length, 2);
    expect(find.byType(PetitionDetailScreen), findsOneWidget);
    expect(find.text(l.statusModerationReview), findsWidgets);

    // Back leads to "Мои инициативы" / "Обращения", not into the wizard.
    app.router.pop();
    await _settle(tester);
    expect(find.text(l.wizTitleLabel), findsNothing);
  });

  testWidgets('step 1: errors only after an attempt, counter 1000', (
    tester,
  ) async {
    final l = _l('ru');
    await _pumpWizard(tester);
    expect(find.text(l.wizErrTitle), findsNothing);

    await tester.tap(find.text(l.wizNext));
    await _settle(tester);
    expect(find.text(l.wizErrTitle), findsOneWidget);
    expect(find.text(l.wizErrCategory), findsOneWidget);
    expect(find.text(l.wizCategoryPick), findsOneWidget);
    expect(find.text(l.wizErrSummary), findsOneWidget);
    // Still on step 1.
    expect(find.text(l.wizCategoryLabel), findsWidgets);

    await tester.enterText(find.byType(TextField).at(1), 'я' * 1100);
    await tester.pump();
    expect(find.textContaining('1000/1000'), findsOneWidget);
  });

  testWidgets(
    'step 2: the district is required; the device location asks for an address',
    (tester) async {
      final l = _l('ru');
      await _pumpWizard(tester);
      await _fillStep1(tester, l);
      await _tapText(tester, l.wizNext);

      await tester.tap(find.text(l.wizNext));
      await _settle(tester);
      expect(find.text(l.wizErrDistrict), findsOneWidget);
      expect(find.text(l.wizDistrictPick), findsOneWidget);

      await _fillStep2(tester, l);
      await _tapText(tester, l.useCurrentLocation);
      expect(find.text(l.wizGeoOutside), findsOneWidget);
      // Out of the city: the address becomes required.
      await tester.tap(find.text(l.wizNext));
      await _settle(tester);
      expect(find.text(l.wizCoverHint), findsNothing);
      await tester.enterText(find.byType(TextField).first, 'ул. Герцля, 5');
      await _tapText(tester, l.wizNext);
      expect(find.text(l.wizCoverHint), findsOneWidget);
    },
  );

  testWidgets(
    'a step circle leads back to a passed step; forward only when filled',
    (tester) async {
      final l = _l('ru');
      await _pumpWizard(tester);
      await _fillStep1(tester, l);
      await _tapText(tester, l.wizNext);
      await tester.tap(
        find.bySemanticsLabel(RegExp('^${l.stepOf(1, 4)}')).first,
      );
      await _settle(tester);
      expect(find.text(l.wizTitleLabel), findsWidgets);
      // The third circle is not reachable: step 2 is not filled.
      await tester.tap(find.byType(InkResponse).at(2));
      await _settle(tester);
      expect(find.text(l.wizCoverHint), findsNothing);
    },
  );

  testWidgets('empty form: back closes without a dialog', (tester) async {
    final l = _l('ru');
    await _pumpWizard(tester);
    await tester.tap(find.byType(BackButton));
    await _settle(tester);
    expect(find.text(l.wizDraftTitle), findsNothing);
    expect(find.byType(PetitionCreateScreen), findsNothing);
  });

  testWidgets('draft: save, reopen on the same step, add, send', (
    tester,
  ) async {
    final l = _l('ru');
    final app = await _pumpWizard(tester);
    await _fillStep1(tester, l);
    await _tapText(tester, l.wizNext);
    await _fillStep2(tester, l);
    await _tapText(tester, l.wizNext); // now on step 3

    // "Назад" twice to step 1, then the dialog.
    await _tapText(tester, l.wizBack);
    await _tapText(tester, l.wizBack);
    await tester.tap(find.byType(BackButton));
    await _settle(tester);
    expect(find.text(l.wizDraftTitle), findsOneWidget);
    await _tapText(tester, l.wizDraftContinue);
    expect(find.text(l.wizTitleLabel), findsWidgets);

    await tester.tap(find.byType(BackButton));
    await _settle(tester);
    await _tapText(tester, l.wizDraftSave);
    // The store answers in real time; wait for it instead of guessing.
    for (var i = 0; i < 50; i++) {
      if (_controller(app).myPetitions.any(
        (p) => p.isDraft && p.title.resolve('und') == 'Новая лавочка у школы',
      )) {
        break;
      }
      await _settle(tester);
    }

    final drafts = _controller(
      app,
    ).myPetitions.where((p) => p.isDraft).toList();
    final draft = drafts.firstWhere(
      (p) => p.title.resolve('und') == 'Новая лавочка у школы',
    );
    expect(draft.statusHistory.single.status, 'draft');
    expect(find.byType(PetitionCreateScreen), findsNothing);

    // It is listed under "Мои инициативы" and opens with the fields filled.
    app.router.push('/requests/petitions');
    await _settle(tester);
    expect(find.text('Новая лавочка у школы'), findsOneWidget);
    await _tapText(tester, 'Новая лавочка у школы');
    expect(
      tester
          .widget<PetitionCreateScreen>(find.byType(PetitionCreateScreen))
          .draftId,
      draft.id,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
      'Новая лавочка у школы',
    );

    // Move on to the review and send it: the draft becomes the initiative.
    await _tapText(tester, l.wizNext);
    await _tapText(tester, l.wizNext);
    await _tapText(tester, l.wizNext);
    await _tapText(tester, l.wizSubmit);
    final sent = _controller(app).findById(draft.id)!;
    expect(sent.status, 'moderation_review');
    expect(sent.number, draft.number);
  });

  testWidgets('draft dialog: "Удалить" drops the draft', (tester) async {
    final l = _l('ru');
    final app = await _pumpWizard(tester);
    final before = _controller(app).petitions.length;
    await tester.enterText(find.byType(TextField).at(0), 'Черновик на выброс');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text(l.wizDraftTitle), findsOneWidget);
    await _tapText(tester, l.wizDraftDelete);
    expect(_controller(app).petitions.length, before);
    expect(find.byType(PetitionCreateScreen), findsNothing);
  });

  testWidgets('the first photo is the cover; removing it moves the cover', (
    tester,
  ) async {
    const first = PetitionAttachment(
      path: '/a.pdf',
      kind: PetitionAttachmentKind.pdf,
      displayName: LocalizedText({'und': 'a.pdf'}),
    );
    const photoB = PetitionAttachment(
      path: '/b.jpg',
      kind: PetitionAttachmentKind.photo,
      displayName: LocalizedText({'und': 'b.jpg'}),
    );
    const photoC = PetitionAttachment(
      path: '/c.jpg',
      kind: PetitionAttachmentKind.photo,
      displayName: LocalizedText({'und': 'c.jpg'}),
    );
    expect(
      const PetitionFormData(attachments: [first, photoB, photoC]).coverImage,
      '/b.jpg',
    );
    expect(const PetitionFormData(attachments: [first]).coverImage, isNull);
  });

  for (final code in _locales) {
    for (final step in [0, 1, 2, 3]) {
      testWidgets('step ${step + 1} ($code): contrast, tap size, tap labels', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final l = _l(code);
        await _pumpWizard(tester, locale: code);
        if (step >= 1) {
          await tester.enterText(find.byType(TextField).at(0), 'Title');
          await tester.enterText(find.byType(TextField).at(1), 'Text');
          await _tapText(tester, l.wizCategoryPick);
          await _tapText(tester, l.localizedCategory('transport'));
          await _tapText(tester, l.wizNext);
        }
        if (step >= 2) {
          await _tapText(tester, l.wizDistrictPick);
          await _tapText(tester, petitionDistricts[0].resolve(code));
          await _tapText(tester, l.wizNext);
        }
        if (step >= 3) {
          await _tapText(tester, l.wizNext);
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

    testWidgets('step circles follow the reading direction ($code)', (
      tester,
    ) async {
      await _pumpWizard(tester, locale: code);
      final first = tester.getCenter(
        find.descendant(
          of: find.byType(CreateStepIndicator),
          matching: find.text('1'),
        ),
      );
      final fourth = tester.getCenter(
        find.descendant(
          of: find.byType(CreateStepIndicator),
          matching: find.text('4'),
        ),
      );
      if (code == 'he' || code == 'ar') {
        expect(first.dx, greaterThan(fourth.dx));
      } else {
        expect(first.dx, lessThan(fourth.dx));
      }
    });
  }

  for (final code in ['ru', 'ar']) {
    testWidgets('360 dp ($code): no clipping on any step', (tester) async {
      final l = _l(code);
      await _pumpWizard(tester, locale: code, width: 360);
      expect(tester.takeException(), isNull);
      await tester.enterText(find.byType(TextField).at(0), 'Title' * 20);
      await tester.enterText(find.byType(TextField).at(1), 'Text ' * 100);
      await _tapText(tester, l.wizCategoryPick);
      await _tapText(tester, l.localizedCategory('ecology'));
      await _tapText(tester, l.wizNext);
      expect(tester.takeException(), isNull);
      await _tapText(tester, l.wizDistrictPick);
      await _tapText(tester, petitionDistricts[4].resolve(code));
      expect(tester.takeException(), isNull);
      await _tapText(tester, l.wizNext);
      expect(tester.takeException(), isNull);
      await _tapText(tester, l.pickFromGallery);
      expect(tester.takeException(), isNull);
      await _tapText(tester, l.wizNext);
      expect(tester.takeException(), isNull);
      expect(find.text(l.wizSubmit), findsOneWidget);
    });
  }

  // ---- direction of user text (4.4 v2) -----------------------------------

  /// Reading direction of the Text that shows [text] (the widest match).
  TextDirection? shownDirection(WidgetTester tester, String text) {
    final widget = tester.widget<Text>(find.text(text).first);
    return widget.textDirection;
  }

  Future<void> toReview(
    WidgetTester tester,
    AppLocalizations l,
    String title,
    String summary,
  ) async {
    await tester.enterText(find.byType(TextField).at(0), title);
    await tester.enterText(find.byType(TextField).at(1), summary);
    await _tapText(tester, l.wizCategoryPick);
    await _tapText(tester, l.localizedCategory('transport'));
    await _tapText(tester, l.wizNext);
    await _fillStep2(tester, l);
    await _tapText(tester, l.wizNext);
    await _tapText(tester, l.wizNext);
  }

  const english = 'Please add two benches at the entrance.';
  const hebrew = 'נא להוסיף שני ספסלים בכניסה.';

  testWidgets('he interface, English text: the review shows it left to right', (
    tester,
  ) async {
    final l = _l('he');
    await _pumpWizard(tester, locale: 'he');
    await toReview(tester, l, 'Benches', english);
    expect(shownDirection(tester, english), TextDirection.ltr);
    expect(shownDirection(tester, 'Benches'), TextDirection.ltr);
    // The block still starts at the start of the interface (the right edge).
    final text = tester.widget<Text>(find.text(english).first);
    expect(text.textAlign, TextAlign.right);
    // The labels of the interface keep their own direction.
    expect(
      Directionality.of(tester.element(find.text(l.wizSubmit).first)),
      TextDirection.rtl,
    );
  });

  testWidgets('ru interface, Hebrew text: the review shows it right to left', (
    tester,
  ) async {
    final l = _l('ru');
    await _pumpWizard(tester);
    await toReview(tester, l, 'Скамейки', hebrew);
    expect(shownDirection(tester, hebrew), TextDirection.rtl);
    expect(shownDirection(tester, 'Скамейки'), TextDirection.ltr);
    final text = tester.widget<Text>(find.text(hebrew).first);
    expect(text.textAlign, TextAlign.left);
  });

  testWidgets('input fields follow the direction of what is typed', (
    tester,
  ) async {
    await _pumpWizard(tester, locale: 'he');
    final field = find.byType(TextField).at(1);
    await tester.enterText(field, english);
    await tester.pump();
    expect(tester.widget<TextField>(field).textDirection, TextDirection.ltr);
    await tester.enterText(field, hebrew);
    await tester.pump();
    expect(tester.widget<TextField>(field).textDirection, TextDirection.rtl);
    await tester.enterText(field, '');
    await tester.pump();
    expect(tester.widget<TextField>(field).textDirection, isNull);
  });

  testWidgets('step errors do not repeat the hint', (tester) async {
    for (final code in _locales) {
      final l = _l(code);
      expect(l.wizErrCategory, isNot(l.wizCategoryPick), reason: code);
      expect(l.wizErrDistrict, isNot(l.wizDistrictPick), reason: code);
    }
  });

  testWidgets('draft dialog: "Delete" is in the error colour', (tester) async {
    final l = _l('ru');
    await _pumpWizard(tester);
    await tester.enterText(find.byType(TextField).at(0), 'Черновик');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await _settle(tester);
    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, l.wizDraftDelete),
    );
    final color = button.style?.foregroundColor?.resolve({});
    expect(color, DsColors.error);
    // The order stays: save, delete, keep editing.
    final save = tester.getTopLeft(find.text(l.wizDraftSave)).dy;
    final del = tester.getTopLeft(find.text(l.wizDraftDelete)).dy;
    final keep = tester.getTopLeft(find.text(l.wizDraftContinue)).dy;
    expect(save, lessThan(del));
    expect(del, lessThan(keep));
  });

  // ---- v3: drafts from any step, hints, 5/5, back to the review ----------

  Future<void> goToStep(
    WidgetTester tester,
    AppLocalizations l,
    int step,
  ) async {
    if (step >= 1) {
      await _fillStep1(tester, l);
      await _tapText(tester, l.wizNext);
    }
    if (step >= 2) {
      await _fillStep2(tester, l);
      await _tapText(tester, l.wizNext);
    }
    if (step >= 3) {
      await _tapText(tester, l.wizNext);
    }
  }

  /// A marker that is on screen only on the given step.
  String marker(AppLocalizations l, int step) =>
      [l.wizTitleLabel, l.wizDistrictLabel, l.wizCoverHint, l.wizSubmit][step];

  for (final step in [1, 2, 3]) {
    testWidgets('draft saved from step ${step + 1} opens on the same step', (
      tester,
    ) async {
      final l = _l('ru');
      final app = await _pumpWizard(tester);
      await goToStep(tester, l, step);
      expect(find.text(marker(l, step)), findsWidgets);

      // The arrow in the app bar leaves from any step, with the dialog.
      await tester.tap(find.byType(BackButton));
      await _settle(tester);
      expect(find.text(l.wizDraftTitle), findsOneWidget);
      await _tapText(tester, l.wizDraftSave);
      for (var i = 0; i < 50; i++) {
        if (_controller(app).myPetitions.any((p) => p.isDraft)) {
          break;
        }
        await _settle(tester);
      }
      final draft = _controller(app).myPetitions.firstWhere((p) => p.isDraft);
      expect(draft.draftStep, step);
      expect(find.byType(PetitionCreateScreen), findsNothing);

      app.router.push('/requests/petitions');
      await _settle(tester);
      await _tapText(tester, 'Новая лавочка у школы');
      expect(find.text(marker(l, step)), findsWidgets);
      // Fields are kept: the review shows them, step 1 holds the title.
      if (step == 3) {
        expect(find.text('Новая лавочка у школы'), findsOneWidget);
      }
    });
  }

  // Stage 4.7b-fix (D2): after sending, the card of the new record opens in the
  // "Requests" tab; "Back" leads to its list; no form or location screen stays.
  for (final complaint in [true, false]) {
    testWidgets(
      'after ${complaint ? 'a complaint' : 'a violation report'} the card opens in Requests',
      (tester) async {
        final l = _l('ru');
        await _pumpWizard(
          tester,
          location: complaint ? '/complaints/create' : '/enforcement/create',
        );
        await tester.enterText(find.byType(TextField).at(0), 'Яма у школы');
        await tester.enterText(find.byType(TextField).at(1), 'Яма на дороге.');
        await tester.enterText(find.byType(TextField).at(2), 'Herzl 5');
        await tester.pump();
        Future<void> tapButton(String label) async {
          final button = find.widgetWithText(FilledButton, label);
          await tester.ensureVisible(button);
          await tester.pump();
          await tester.tap(button);
          await _settle(tester);
        }

        await tapButton(complaint ? l.createComplaint : l.reviewEvidence);
        expect(find.byType(LocationConfirmScreen), findsOneWidget);
        await tapButton(l.confirmLocationAction);
        if (!complaint) {
          await tapButton(l.submitReport);
        }
        await _settle(tester);

        expect(
          find.byType(
            complaint ? ComplaintDetailScreen : EnforcementReportDetailScreen,
          ),
          findsOneWidget,
        );
        expect(find.text('Яма у школы'), findsWidgets);
        for (final gone in [
          ComplaintCreateScreen,
          EnforcementReportCreateScreen,
          LocationConfirmScreen,
        ]) {
          expect(
            find.byType(gone, skipOffstage: false),
            findsNothing,
            reason: '$gone',
          );
        }

        // "Back" leads to the list of "Requests", not to a form or elsewhere.
        await tester.binding.handlePopRoute();
        await _settle(tester);
        expect(find.byType(MyRequestsScreen), findsOneWidget);
        expect(find.text('Яма у школы'), findsOneWidget);
      },
    );
  }

  // D1: the status phrase of a sent complaint has no grammatical gender.
  test('statusHint_submitted: one neutral phrase', () {
    expect(
      _l('ru').statusHint('submitted'),
      'Отправлено. Ожидает рассмотрения сотрудником.',
    );
    expect(
      _l('en').statusHint('submitted'),
      'Sent. Awaiting review by a staff member.',
    );
    expect(
      _l('he').statusHint('triage'),
      'התקבל. אנשי הצוות מחליטים מי יטפל בפנייה.',
    );
  });

  // Stage 4.7b-fix (D3): "All" is the union of the three filters, by ids and
  // by the number of rows, whatever the resident has done before.
  Future<Map<String, List<String>>> rowsOfFilters(
    WidgetTester tester,
    AppLocalizations l,
    _App app,
  ) async {
    // Tall view: the list builds its rows lazily, only the visible ones.
    tester.view.physicalSize = const Size(411 * 3, 6000 * 3);
    app.router.go('/requests');
    await _settle(tester);
    final result = <String, List<String>>{};
    for (final entry in {
      'all': l.filterAll,
      'petitions': l.petitions,
      'complaints': l.complaints,
      'violations': l.requestsFilterViolations,
    }.entries) {
      await tester.tap(
        find.widgetWithText(FilterChip, entry.value),
        warnIfMissed: false,
      );
      await _settle(tester);
      result[entry.key] = [
        for (final card in tester.widgetList<RequestCard>(
          find.byType(RequestCard),
        ))
          '${card.item.kind.name}:${card.item.id}',
      ];
    }
    return result;
  }

  void expectUnion(Map<String, List<String>> rows, _App app) {
    final union = {
      ...rows['petitions']!,
      ...rows['complaints']!,
      ...rows['violations']!,
    };
    expect(rows['all']!.toSet(), union);
    expect(
      rows['all']!.length,
      rows['petitions']!.length +
          rows['complaints']!.length +
          rows['violations']!.length,
    );
    expect(rows['all']!.toSet().length, rows['all']!.length);
    // The seed draft is in the list.
    expect(rows['all'], contains('petition:p4'));
    expect(rows['petitions'], contains('petition:p4'));
  }

  testWidgets('"All" equals the three filters after every step', (
    tester,
  ) async {
    final l = _l('ru');
    final app = await _pumpWizard(tester);
    var rows = await rowsOfFilters(tester, l, app);
    expectUnion(rows, app);

    // Own initiative, sent.
    app.router.go('/requests');
    await _settle(tester);
    app.router.push('/petitions/create');
    await _settle(tester);
    await _fillStep1(tester, l);
    await _tapText(tester, l.wizNext);
    await _fillStep2(tester, l);
    await _tapText(tester, l.wizNext);
    await _tapText(tester, l.wizNext);
    await _tapText(tester, l.wizSubmit);
    rows = await rowsOfFilters(tester, l, app);
    expectUnion(rows, app);
    final afterSend = rows['all']!.length;

    // The seed draft: out of step 2 and open again.
    app.router.push('/petitions/create?draft=p4');
    await _settle(tester);
    await _tapText(tester, l.wizNext);
    await tester.tap(find.byType(BackButton));
    await _settle(tester);
    await _tapText(tester, l.wizDraftSave);
    await _settle(tester);
    rows = await rowsOfFilters(tester, l, app);
    expectUnion(rows, app);
    expect(rows['all']!.length, afterSend);

    // A complaint and a violation report.
    final container = app.container;
    await tester.runAsync(() async {
      await container
          .read(complaintsControllerProvider)
          .createComplaint(
            title: 'Яма',
            description: 'Яма на дороге',
            locationLabel: 'Herzl 5',
            geoMismatch: false,
            mediaAttachments: const [],
          );
      await container
          .read(enforcementControllerProvider)
          .createReport(
            title: 'Парковка',
            description: 'На тротуаре',
            locationLabel: 'Herzl 5',
            geoMismatch: false,
            mediaAttachments: const [],
          );
    });
    rows = await rowsOfFilters(tester, l, app);
    expectUnion(rows, app);
    expect(rows['all']!.length, afterSend + 2);

    // On a phone screen the list builds only the visible rows (so a count of
    // what is on screen is lower than the list); the draft is further down.
    tester.view.physicalSize = const Size(360 * 3, 800 * 3);
    app.router.go('/requests');
    await _settle(tester);
    await tester.tap(find.widgetWithText(FilterChip, l.filterAll));
    await _settle(tester);
    final built = find.byType(RequestCard).evaluate().length;
    expect(built, lessThan(rows['all']!.length));
    await tester.scrollUntilVisible(
      find.text('Велопарковки в центре города'),
      300,
      scrollable: find.descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Велопарковки в центре города'), findsOneWidget);
  });

  // Stage 4.7a v2: an opened draft shows its text in the interface language.
  for (final entry in {
    'ru': [
      'Велопарковки в центре города',
      'Поставить надёжные велопарковки у библиотек, поликлиник и других общественных зданий.',
    ],
    'he': [
      'חניות אופניים במרכז העיר',
      'להציב חניות אופניים בטוחות ליד ספריות, מרפאות ומבני ציבור אחרים.',
    ],
    'ar': [
      'مواقف دراجات في وسط المدينة',
      'وضع مواقف آمنة للدراجات قرب المكتبات والعيادات والمباني العامة الأخرى.',
    ],
  }.entries) {
    testWidgets('seed draft opens in the wizard in ${entry.key}', (
      tester,
    ) async {
      await _pumpWizard(
        tester,
        locale: entry.key,
        location: '/petitions/create?draft=p4',
      );
      expect(find.byType(PetitionCreateScreen), findsOneWidget);
      final fields = find.byType(TextField);
      expect(
        tester.widget<TextField>(fields.at(0)).controller!.text,
        entry.value[0],
      );
      expect(
        tester.widget<TextField>(fields.at(1)).controller!.text,
        entry.value[1],
      );
    });

    testWidgets('own draft comes back as typed in ${entry.key}', (
      tester,
    ) async {
      final l = _l(entry.key);
      final app = await _pumpWizard(tester, locale: entry.key);
      await _fillStep1(tester, l);
      await tester.tap(find.byType(BackButton));
      await _settle(tester);
      await _tapText(tester, l.wizDraftSave);
      for (var i = 0; i < 50; i++) {
        if (_controller(app).myPetitions.any(
          (p) => p.title.resolve('und') == 'Новая лавочка у школы',
        )) {
          break;
        }
        await _settle(tester);
      }
      final draft = _controller(app).myPetitions.firstWhere(
        (p) => p.title.resolve('und') == 'Новая лавочка у школы',
      );
      app.router.go('/petitions/create?draft=${draft.id}');
      await _settle(tester);
      final fields = find.byType(TextField);
      expect(
        tester.widget<TextField>(fields.at(0)).controller!.text,
        'Новая лавочка у школы',
      );
      expect(
        tester.widget<TextField>(fields.at(1)).controller!.text,
        'Нужна лавочка у входа.',
      );
    });
  }

  // Stage 4.7a: a draft opened from the "Initiatives" tab (filter "Drafts")
  // behaves like one opened from "Requests".
  for (final step in [1, 3]) {
    testWidgets('draft from the Initiatives tab opens on step ${step + 1}', (
      tester,
    ) async {
      final l = _l('ru');
      final app = await _pumpWizard(tester);
      await goToStep(tester, l, step);
      await tester.tap(find.byType(BackButton));
      await _settle(tester);
      await _tapText(tester, l.wizDraftSave);
      for (var i = 0; i < 50; i++) {
        if (_controller(app).myPetitions.any((p) => p.isDraft)) {
          break;
        }
        await _settle(tester);
      }
      expect(find.byType(PetitionCreateScreen), findsNothing);

      app.router.go('/petitions');
      await _settle(tester);
      // The chip sits behind the edge of the row: scroll it into view first.
      await tester.ensureVisible(find.text(l.filterDraft));
      await tester.pump();
      await tester.tap(find.text(l.filterDraft));
      await _settle(tester);
      expect(find.text('Освещение в районном парке'), findsNothing);
      await _tapText(tester, 'Новая лавочка у школы');
      expect(find.byType(PetitionCreateScreen), findsOneWidget);
      expect(find.text(marker(l, step)), findsWidgets);

      // The arrow leaves with the draft dialog; "Continue" stays in the wizard.
      await tester.tap(find.byType(BackButton));
      await _settle(tester);
      expect(find.text(l.wizDraftTitle), findsOneWidget);
      await _tapText(tester, l.wizDraftContinue);
      expect(find.text(marker(l, step)), findsWidgets);

      // The system back goes one step back, not out of the wizard.
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.byType(PetitionCreateScreen), findsOneWidget);
      expect(find.text(marker(l, step - 1)), findsWidgets);

      // Back on the first step, the arrow saves and returns to the list.
      for (var i = step - 1; i > 0; i--) {
        await tester.binding.handlePopRoute();
        await _settle(tester);
      }
      await tester.tap(find.byType(BackButton));
      await _settle(tester);
      await _tapText(tester, l.wizDraftSave);
      expect(find.byType(PetitionCreateScreen), findsNothing);
      expect(find.text(l.petitions), findsWidgets);
    });
  }

  testWidgets('system back: one step back on steps 2-4, the dialog on step 1', (
    tester,
  ) async {
    final l = _l('ru');
    await _pumpWizard(tester);
    await goToStep(tester, l, 2);
    expect(find.text(l.wizCoverHint), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text(l.wizDraftTitle), findsNothing);
    expect(find.text(l.wizDistrictLabel), findsWidgets);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text(l.wizTitleLabel), findsWidgets);
    expect(find.text(l.wizDraftTitle), findsNothing);
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text(l.wizDraftTitle), findsOneWidget);
  });

  for (final code in ['ru', 'en']) {
    testWidgets('step 2 outside the city ($code): own hint, required address', (
      tester,
    ) async {
      final l = _l(code);
      await _pumpWizard(tester, locale: code);
      await _fillStep1(tester, l);
      await _tapText(tester, l.wizNext);
      await _fillStep2(tester, l);
      expect(find.text(l.wizAddressLabel), findsOneWidget);
      await _tapText(tester, l.useCurrentLocation);

      // The hint is the initiative's own: no word about a photo, wraps fully.
      expect(find.text(l.wizGeoOutside), findsOneWidget);
      expect(l.wizGeoOutside.toLowerCase(), isNot(contains('photo')));
      expect(l.wizGeoOutside.toLowerCase(), isNot(contains('фото')));
      expect(tester.takeException(), isNull);
      final hint = tester.widget<Text>(find.text(l.wizGeoOutside));
      expect(hint.overflow, isNull);
      expect(hint.maxLines, isNull);
      // The label no longer says "optional".
      expect(find.text(l.wizAddressLabel), findsNothing);
      expect(find.text(l.wizAddressRequiredLabel), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'ул. Герцля, 5');
      await tester.pump();
      expect(find.text(l.wizGeoOutside), findsNothing);
    });
  }

  testWidgets('step 3 at 5/5: buttons look disabled, a note says why', (
    tester,
  ) async {
    final l = _l('ru');
    await _pumpWizard(tester);
    await goToStep(tester, l, 2);
    expect(find.text(l.petitionAttachmentMaxReached(5)), findsNothing);
    for (var i = 0; i < 3; i++) {
      await _tapText(tester, l.pickFromGallery);
    }
    expect(find.text(l.petitionAttachmentMaxReached(5)), findsOneWidget);
    for (final label in [
      l.takePhoto,
      l.pickFromGallery,
      l.attachPetitionFile,
    ]) {
      final button = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, label),
      );
      expect(button.onPressed, isNull, reason: label);
      final style = button.style!;
      expect(
        style.backgroundColor?.resolve({WidgetState.disabled}),
        DsColors.border,
        reason: label,
      );
    }
  });

  testWidgets(
    '"Edit" on the review: the next button leads back to the review',
    (tester) async {
      final l = _l('ru');
      await _pumpWizard(tester);
      await goToStep(tester, l, 3);
      expect(find.text(l.wizSubmit), findsOneWidget);
      // The first "Edit" opens step 1; the button now says "To review".
      await _tapText(tester, l.wizEdit);
      expect(find.text(l.wizSubmit), findsNothing);
      expect(find.text(l.wizToReview), findsOneWidget);
      expect(find.text(l.wizNext), findsNothing);
      await _tapText(tester, l.wizToReview);
      expect(find.text(l.wizSubmit), findsOneWidget);
    },
  );
}
