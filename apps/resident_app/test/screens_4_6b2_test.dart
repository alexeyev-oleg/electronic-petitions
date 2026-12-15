// Stage 4.6b-2: the attachment block of the complaint and violation forms,
// the address error, the onboarding card and the link on the contacts screen.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/core/constants/app_links.dart';
import 'package:resident_app/core/models/device_location.dart';
import 'package:resident_app/core/models/media_attachment.dart';
import 'package:resident_app/core/services/location_capture_service.dart';
import 'package:resident_app/core/widgets/app_media_attachment_editor.dart';
import 'package:resident_app/core/widgets/app_petition_attachment_editor.dart';
import 'package:resident_app/features/complaints/presentation/screens/complaint_create_screen.dart';
import 'package:resident_app/features/enforcement/presentation/screens/enforcement_report_create_screen.dart';
import 'package:resident_app/features/help/presentation/screens/contact_feedback_screen.dart';
import 'package:resident_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:resident_app/shared/repositories/preferences_repository_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OutsideLocation extends LocationCaptureService {
  @override
  Future<DeviceLocation?> captureCurrentLocation() async =>
      const DeviceLocation(
        latitude: 48.85661,
        longitude: 2.35222,
        geoMismatch: true,
        accuracyMeters: 25,
      );
}

const _langs = ['ru', 'en', 'he', 'ar'];

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  String locale, {
  double width = 360,
}) async {
  tester.view.physicalSize = Size(width * 3, 1800 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        locationCaptureServiceProvider.overrideWithValue(_OutsideLocation()),
      ],
      child: MaterialApp(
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
        home: home,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

Widget _editor(List<MediaAttachment> items) => Scaffold(
  body: SingleChildScrollView(
    child: AppMediaAttachmentEditor(
      attachments: items,
      onPickPhotoCamera: () {},
      onPickPhotoGallery: () {},
      onPickVideoCamera: () {},
      onPickVideoGallery: () {},
      onRemove: (_) {},
    ),
  ),
);

List<OutlinedButton> _buttons(WidgetTester tester) =>
    tester.widgetList<OutlinedButton>(find.byType(OutlinedButton)).toList();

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
    final l = AppLocalizations(Locale(code));

    testWidgets('media block ($code, 360 dp): count, equal buttons', (
      tester,
    ) async {
      await _pump(tester, _editor(const []), code);
      expect(tester.takeException(), isNull);
      expect(
        find.text(l.petitionAttachmentCount(0, mediaMaxAttachments)),
        findsOneWidget,
      );
      final buttons = find.byType(OutlinedButton);
      expect(buttons, findsNWidgets(4));
      expect(_buttons(tester).every((b) => b.onPressed != null), isTrue);
      final widths = [
        for (var i = 0; i < 4; i++) tester.getSize(buttons.at(i)).width,
      ];
      expect(widths.every((w) => (w - widths.first).abs() < 0.5), isTrue);
      expect(
        find.text(l.petitionAttachmentMaxReached(mediaMaxAttachments)),
        findsNothing,
      );
    });

    testWidgets('media block ($code): at the limit the buttons are off', (
      tester,
    ) async {
      final full = [
        for (var i = 0; i < mediaMaxAttachments; i++)
          const MediaAttachment(path: '/none.mp4', kind: MediaKind.video),
      ];
      await _pump(tester, _editor(full), code);
      expect(tester.takeException(), isNull);
      expect(_buttons(tester).every((b) => b.onPressed == null), isTrue);
      expect(
        find.text(l.petitionAttachmentMaxReached(mediaMaxAttachments)),
        findsOneWidget,
      );
    });

    for (final entry in {
      'complaint': const ComplaintCreateScreen(),
      'violation': const EnforcementReportCreateScreen(),
    }.entries) {
      testWidgets('${entry.key} form ($code, 360 dp): block and address error', (
        tester,
      ) async {
        await _pump(tester, entry.value, code);
        expect(tester.takeException(), isNull);
        expect(find.byType(AppMediaAttachmentEditor), findsOneWidget);

        await tester.tap(find.text(l.useCurrentLocation));
        await tester.pump(const Duration(milliseconds: 200));
        // Outside the city: the hint under the address asks for it.
        expect(find.text(l.manualAddressRequiredNotice), findsOneWidget);
        expect(find.text(l.manualAddressRequired), findsNothing);

        final submit = entry.key == 'complaint'
            ? l.createComplaint
            : l.reviewEvidence;
        final button = find.widgetWithText(FilledButton, submit);
        await tester.ensureVisible(button);
        await tester.pump();
        await tester.tap(button);
        // The hint fades out while the error fades in: let it finish.
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 500));
        // After a try the error replaces the hint: no repetition, no snackbar.
        expect(find.text(l.manualAddressRequired), findsOneWidget);
        expect(find.text(l.manualAddressRequiredNotice), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('onboarding ($code, 360 dp): one welcome, card centred', (
      tester,
    ) async {
      await _pump(tester, const OnboardingScreen(), code);
      expect(tester.takeException(), isNull);
      // The first page keeps the mark, the tagline and a plain welcome.
      expect(find.text(l.onboardingSlideWelcomeTitle), findsOneWidget);
      expect(l.onboardingSlideWelcomeTitle, isNot(contains('G.E.S.H.E.R.')));
      expect(find.text(l.brandTagline), findsOneWidget);

      // Next page: the content sits in the middle of the card.
      await tester.tap(find.widgetWithText(FilledButton, l.onboardingNext));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 100));
      final card = tester.getRect(find.byType(Card).first);
      final top = tester.getTopLeft(find.byIcon(Icons.how_to_vote_outlined)).dy;
      final bottom = tester
          .getBottomLeft(find.text(l.onboardingSlidePetitionsBody))
          .dy;
      final above = top - card.top;
      final below = card.bottom - bottom;
      expect(
        (above - below).abs() < 24,
        isTrue,
        reason: 'above $above, below $below',
      );
    });

    testWidgets('contacts ($code, 360 dp): the site address is a readable link', (
      tester,
    ) async {
      await _pump(tester, const ContactFeedbackScreen(), code);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final shown = AppLinks.publicWebDisplay;
      expect(shown, 'alexeyev-oleg.github.io/electronic-petitions');
      expect(shown.startsWith('/'), isFalse);
      expect(shown.endsWith('/'), isFalse);
      final label = find.widgetWithText(TextButton, shown);
      expect(label, findsOneWidget);
      // Read left to right, at the normal size: never scaled down to fit one line
      // (a FittedBox made the address unreadably small); on a narrow screen it wraps.
      final text = tester.widget<Text>(
        find.descendant(of: label, matching: find.text(shown)),
      );
      expect(text.textDirection, TextDirection.ltr);
      expect(
        find.ancestor(of: find.text(shown), matching: find.byType(FittedBox)),
        findsNothing,
      );
      final paragraph = tester.renderObject<RenderParagraph>(find.text(shown));
      expect(paragraph.text.toPlainText(), shown);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(
        paragraph.text.style?.fontSize ?? 14,
        greaterThanOrEqualTo(12),
        reason: 'the address is drawn at a readable size',
      );
      expect(tester.getSize(label).height, greaterThanOrEqualTo(48));
      expect(tester.getRect(find.text(shown)).right, lessThanOrEqualTo(360));
    });

    testWidgets('attachment tiles ($code, 360 dp): one look in every form', (
      tester,
    ) async {
      final l = AppLocalizations(Locale(code));
      for (final full in [false, true]) {
        await _pump(
          tester,
          Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  AppPetitionAttachmentEditor(
                    attachments: const [],
                    canAddMore: !full,
                    onPickPhotoCamera: () {},
                    onPickPhotoGallery: () {},
                    onPickFile: () {},
                    onRemove: (_) {},
                  ),
                ],
              ),
            ),
          ),
          code,
        );
        expect(tester.takeException(), isNull);
        final camera = tester.getRect(
          find.widgetWithText(OutlinedButton, l.takePhoto),
        );
        final gallery = tester.getRect(
          find.widgetWithText(OutlinedButton, l.pickFromGallery),
        );
        final file = tester.getRect(
          find.widgetWithText(OutlinedButton, l.attachPetitionFile),
        );
        // Two equal tiles in a row, the odd third one takes the whole row.
        expect(camera.width, gallery.width);
        expect(camera.height, gallery.height);
        expect(camera.top, gallery.top);
        expect(file.top, greaterThan(camera.bottom));
        expect(file.width, closeTo(camera.width * 2 + 8, 1.5));
        expect(file.left, closeTo(math.min(camera.left, gallery.left), 0.5));
        for (final label in [
          l.takePhoto,
          l.pickFromGallery,
          l.attachPetitionFile,
        ]) {
          final button = tester.widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, label),
          );
          expect(button.onPressed == null, full, reason: label);
        }
      }
    });
  }
}
