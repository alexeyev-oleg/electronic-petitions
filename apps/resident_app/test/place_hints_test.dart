// Stage 4.6b-a: "outside the city" depends on the point only; the address hint
// under the switch is shown whole.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/core/models/device_location.dart';
import 'package:resident_app/core/services/location_capture_service.dart';
import 'package:resident_app/core/widgets/app_location_map_preview.dart';
import 'package:resident_app/features/complaints/presentation/screens/complaint_create_screen.dart';
import 'package:resident_app/features/enforcement/presentation/screens/enforcement_report_create_screen.dart';

class _At extends LocationCaptureService {
  _At(this.latitude, this.longitude);
  final double latitude;
  final double longitude;

  @override
  Future<DeviceLocation?> captureCurrentLocation() async => DeviceLocation(
    latitude: latitude,
    longitude: longitude,
    geoMismatch: !isWithinHaifaRegion(latitude, longitude),
    accuracyMeters: 20,
  );
}

const _haifa = [32.794, 34.989];
const _paris = [48.8566, 2.3522];

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  String locale, {
  List<double> at = _haifa,
}) async {
  tester.view.physicalSize = const Size(360 * 3, 1800 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        locationCaptureServiceProvider.overrideWithValue(_At(at[0], at[1])),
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

Future<void> _loadRubik() async {
  final loader = FontLoader('Rubik');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/rubik/Rubik-$weight.ttf'));
  }
  await loader.load();
}

Future<void> _useLocation(WidgetTester tester, AppLocalizations l) async {
  await tester.tap(find.text(l.useCurrentLocation));
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _switchOn(WidgetTester tester) async {
  final toggle = find.byType(SwitchListTile);
  await tester.ensureVisible(toggle);
  await tester.tap(toggle);
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  setUpAll(_loadRubik);

  test('the city boundary is a function of the point alone', () {
    expect(isPointInHaifa(_haifa[0], _haifa[1]), isTrue);
    expect(isPointInHaifa(_paris[0], _paris[1]), isFalse);
  });

  for (final code in ['ru', 'en', 'he', 'ar']) {
    final l = AppLocalizations(Locale(code));

    testWidgets('violation ($code): a point in Haifa + the switch -> no '
        '"outside the city", the hint is whole', (tester) async {
      await _pump(tester, const EnforcementReportCreateScreen(), code);
      await _useLocation(tester, l);
      expect(find.text(l.geoMismatchDetected), findsNothing);
      await _switchOn(tester);
      expect(find.text(l.geoMismatchDetected), findsNothing);

      final hint = find.text(l.manualAddressRequiredNotice);
      expect(hint, findsOneWidget);
      await tester.ensureVisible(hint);
      final paragraph = tester.renderObject<RenderParagraph>(hint);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(paragraph.text.toPlainText(), l.manualAddressRequiredNotice);
    });

    testWidgets('violation ($code): a point outside the city -> the message', (
      tester,
    ) async {
      await _pump(
        tester,
        const EnforcementReportCreateScreen(),
        code,
        at: _paris,
      );
      await _useLocation(tester, l);
      expect(find.text(l.geoMismatchDetected), findsOneWidget);
    });

    testWidgets(
      'complaint ($code): outside the city -> message and whole hint',
      (tester) async {
        await _pump(tester, const ComplaintCreateScreen(), code, at: _paris);
        await _useLocation(tester, l);
        expect(find.text(l.geoMismatchDetected), findsOneWidget);
        final hint = find.text(l.manualAddressRequiredNotice);
        await tester.ensureVisible(hint);
        expect(
          tester.renderObject<RenderParagraph>(hint).didExceedMaxLines,
          isFalse,
        );
      },
    );

    testWidgets('preview ($code): flagged point in Haifa has no message', (
      tester,
    ) async {
      await _pump(
        tester,
        const Scaffold(
          body: AppLocationMapPreview(
            locationLabel: 'Herzl 5',
            latitude: 32.794,
            longitude: 34.989,
            geoMismatch: true,
          ),
        ),
        code,
      );
      expect(find.text(l.geoMismatchDetected), findsNothing);
    });

    testWidgets('preview ($code): a point outside the city has the message', (
      tester,
    ) async {
      await _pump(
        tester,
        const Scaffold(
          body: AppLocationMapPreview(
            locationLabel: 'Rue 5',
            latitude: 48.8566,
            longitude: 2.3522,
            geoMismatch: true,
          ),
        ),
        code,
      );
      expect(find.text(l.geoMismatchDetected), findsOneWidget);
    });
  }
}
