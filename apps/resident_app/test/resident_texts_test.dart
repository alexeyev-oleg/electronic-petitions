// Stage 4.6a: plain words instead of raw values, no coordinates, long titles
// wrap, the delete button of an attachment sits on the mirrored edge.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/core/models/device_location.dart';
import 'package:resident_app/core/models/localized_text.dart';
import 'package:resident_app/core/models/media_attachment.dart';
import 'package:resident_app/core/models/petition_attachment.dart';
import 'package:resident_app/core/services/location_capture_service.dart';
import 'package:resident_app/core/utils/geo_text.dart';
import 'package:resident_app/core/widgets/app_location_map_preview.dart';
import 'package:resident_app/core/widgets/app_media_attachment_editor.dart';
import 'package:resident_app/core/widgets/app_petition_attachment_editor.dart';
import 'package:resident_app/features/complaints/presentation/screens/complaint_create_screen.dart';
import 'package:resident_app/features/enforcement/presentation/screens/enforcement_report_create_screen.dart';

class _FakeLocation extends LocationCaptureService {
  @override
  Future<DeviceLocation?> captureCurrentLocation() async =>
      const DeviceLocation(
        latitude: 48.85661,
        longitude: 2.35222,
        geoMismatch: false,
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
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        locationCaptureServiceProvider.overrideWithValue(_FakeLocation()),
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

final _digitsWithDot = RegExp(r'\d+\.\d{3,}');

bool _showsCoordinates(WidgetTester tester) => find
    .byType(Text)
    .evaluate()
    .map((e) => (e.widget as Text).data ?? '')
    .any(_digitsWithDot.hasMatch);

Future<void> _loadRubik() async {
  final loader = FontLoader('Rubik');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/rubik/Rubik-$weight.ttf'));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadRubik);

  group('report reliability in plain words', () {
    for (final code in _langs) {
      test('$code: no raw codes', () {
        final l = AppLocalizations(Locale(code));
        final standard = l.trustLabelText('standard');
        final low = l.trustLabelText('low_geo_confidence');
        expect(standard, l.standardTrust);
        expect(low, l.lowGeoConfidence);
        expect(standard, isNot(low));
        for (final text in [standard, low]) {
          expect(text, isNot(contains('_')));
          expect(text, isNot('standard'));
        }
      });
    }

    test('ru wording', () {
      final l = AppLocalizations(const Locale('ru'));
      expect(l.trustLabelText('standard'), 'Обычная');
      expect(
        l.trustLabelText('low_geo_confidence'),
        'Место определено неточно',
      );
    });
  });

  group('geo text', () {
    test('raw coordinates are recognised', () {
      expect(isRawCoordinates('48.85661, 2.35222'), isTrue);
      expect(isRawCoordinates('-33.8, 151.2'), isTrue);
      expect(isRawCoordinates('ул. Герцля, 5'), isFalse);
      expect(isRawCoordinates('Herzl 5, 32.1'), isFalse);
    });

    for (final code in _langs) {
      test('$code: line has the words, accuracy only when known', () {
        final l = AppLocalizations(Locale(code));
        expect(geoCapturedLine(l), l.geoCaptured);
        final withAccuracy = geoCapturedLine(l, accuracyMeters: 24.6);
        expect(withAccuracy, contains(l.geoCaptured));
        expect(withAccuracy, contains('25'));
        expect(withAccuracy, isNot(contains('.')));
        // The sign stays glued to the number: one LTR isolate "±25".
        expect(withAccuracy, contains('\u2066±25\u2069'));
        expect(residentLocationLabel(l, '48.85, 2.35'), l.geoCaptured);
        expect(residentLocationLabel(l, 'Herzl 5'), 'Herzl 5');
      });
    }
  });

  group('location block', () {
    for (final code in _langs) {
      testWidgets('$code: no coordinates, only the words', (tester) async {
        await _pump(
          tester,
          const Scaffold(
            body: AppLocationMapPreview(
              locationLabel: '48.85661, 2.35222',
              latitude: 48.85661,
              longitude: 2.35222,
              geoMismatch: false,
            ),
          ),
          code,
        );
        expect(_showsCoordinates(tester), isFalse);
        expect(
          find.text(AppLocalizations(Locale(code)).geoCaptured),
          findsOneWidget,
        );
      });

      testWidgets('$code: an address stays, the words follow it', (
        tester,
      ) async {
        await _pump(
          tester,
          const Scaffold(
            body: AppLocationMapPreview(
              locationLabel: 'Herzl 5',
              latitude: 32.79,
              longitude: 34.98,
              geoMismatch: false,
            ),
          ),
          code,
        );
        expect(find.text('Herzl 5'), findsOneWidget);
        expect(
          find.text(AppLocalizations(Locale(code)).geoCaptured),
          findsOneWidget,
        );
        expect(_showsCoordinates(tester), isFalse);
      });
    }
  });

  group('create screens', () {
    for (final code in ['ru', 'he', 'ar']) {
      for (final entry in {
        'violation': const EnforcementReportCreateScreen(),
        'complaint': const ComplaintCreateScreen(),
      }.entries) {
        testWidgets(
          '${entry.key} ($code, 360 dp): title wraps, geo has no digits',
          (tester) async {
            await _pump(tester, entry.value, code);
            final l = AppLocalizations(Locale(code));
            final title = entry.key == 'violation'
                ? l.createEnforcementReport
                : l.createComplaint;
            final bar = find.descendant(
              of: find.byType(AppBar),
              matching: find.text(title),
            );
            expect(bar, findsOneWidget);
            final paragraph = tester.renderObject<RenderParagraph>(bar);
            expect(paragraph.didExceedMaxLines, isFalse);
            expect(paragraph.text.toPlainText(), title);

            await tester.tap(find.text(l.useCurrentLocation));
            await tester.pump(const Duration(milliseconds: 200));
            expect(_showsCoordinates(tester), isFalse);
            expect(find.textContaining(l.geoCaptured), findsOneWidget);
            expect(find.textContaining('25'), findsWidgets);
          },
        );
      }
    }
  });

  group('delete button of an attachment', () {
    // Distance of the button from the start edge of its preview, measured in
    // the reading direction: small in LTR means it is on the left.
    double leftOf(WidgetTester tester) {
      final button = tester.getRect(find.byIcon(Icons.close).first);
      return button.center.dx;
    }

    for (final code in ['ru', 'he', 'ar']) {
      final rtl = code != 'ru';
      testWidgets('media editor ($code)', (tester) async {
        await _pump(
          tester,
          Scaffold(
            body: AppMediaAttachmentEditor(
              attachments: const [
                MediaAttachment(path: '/none.mp4', kind: MediaKind.video),
              ],
              onPickPhotoCamera: () {},
              onPickPhotoGallery: () {},
              onPickVideoCamera: () {},
              onPickVideoGallery: () {},
              onRemove: (_) {},
            ),
          ),
          code,
        );
        final preview = tester.getRect(
          find.byIcon(Icons.videocam_outlined).last,
        );
        final button = leftOf(tester);
        final screen = tester.getSize(find.byType(Scaffold)).width;
        // The delete button is on the END edge of its tile: the right one in
        // ru, the left one in he/ar.
        if (rtl) {
          expect(preview.center.dx > screen / 2, isTrue);
          expect(button < preview.center.dx, isTrue);
        } else {
          expect(preview.center.dx < screen / 2, isTrue);
          expect(button > preview.center.dx, isTrue);
        }
      });

      testWidgets('petition editor ($code)', (tester) async {
        await _pump(
          tester,
          Scaffold(
            body: AppPetitionAttachmentEditor(
              attachments: [
                PetitionAttachment(
                  path: '/none.pdf',
                  kind: PetitionAttachmentKind.pdf,
                  displayName: LocalizedText.user('plan.pdf'),
                ),
              ],
              canAddMore: true,
              onPickPhotoCamera: () {},
              onPickPhotoGallery: () {},
              onPickFile: () {},
              onRemove: (_) {},
            ),
          ),
          code,
        );
        final tile = tester.getRect(find.text('plan.pdf'));
        final button = tester.getRect(find.byIcon(Icons.close)).center.dx;
        final screen = tester.getSize(find.byType(Scaffold)).width;
        // The button is on the outer edge of the tile, the one that follows
        // the reading direction: right of the tile in LTR is the END edge;
        // in he/ar the END edge is the left one.
        if (rtl) {
          expect(tile.center.dx > screen / 2, isTrue);
          expect(button < tile.center.dx, isTrue);
        } else {
          expect(tile.center.dx < screen / 2, isTrue);
          expect(button > tile.center.dx, isTrue);
        }
      });
    }
  });
}
