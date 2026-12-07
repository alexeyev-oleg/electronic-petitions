// Stage 3.4b: resident app screens follow the unified style.
// - the "submitted" status has one label per language (both codes share it);
// - a photo that cannot be drawn (the demo SVG) becomes a neutral placeholder tile,
//   never a blank gap and never a file name;
// - Arabic running text gets the 1.7 line height, headings keep the scale.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resident_app/app/localization/app_localizations.dart';
import 'package:resident_app/app/theme/app_theme.dart';
import 'package:resident_app/app/theme/design_tokens.dart';
import 'package:resident_app/core/models/localized_text.dart';
import 'package:resident_app/core/models/petition_attachment.dart';
import 'package:resident_app/core/widgets/app_petition_attachment_gallery.dart';

void main() {
  group('status label "submitted"', () {
    const expected = {
      'ru': 'Отправлено',
      'en': 'Submitted',
      'he': 'נשלח',
      'ar': 'تم الإرسال',
    };
    for (final entry in expected.entries) {
      test(
        '${entry.key}: one label for submitted and submitted_with_media',
        () {
          final l10n = AppLocalizations(Locale(entry.key));
          expect(l10n.localizedStatus('submitted'), entry.value);
          expect(l10n.localizedStatus('submitted_with_media'), entry.value);
          expect(
            l10n.localizedStatus('submitted'),
            isNot(AppLocalizations.unknownStatusLabel),
          );
        },
      );
    }
  });

  group('photo attachment that cannot be drawn', () {
    for (final locale in ['ru', 'he']) {
      testWidgets('missing asset shows the neutral placeholder ($locale)', (
        tester,
      ) async {
        const missingPath = 'assets/mock/media/missing.png';
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            locale: Locale(locale),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const Scaffold(
              body: AppPetitionAttachmentGallery(
                attachments: [
                  PetitionAttachment(
                    path: missingPath,
                    kind: PetitionAttachmentKind.photo,
                    displayName: LocalizedText({
                      'ru': 'Foto',
                      'he': 'Foto',
                      'en': 'Foto',
                    }),
                  ),
                ],
              ),
            ),
          ),
        );
        for (var i = 0; i < 20; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(
          find.byIcon(Icons.image_outlined),
          findsOneWidget,
          reason: 'placeholder glyph',
        );
        expect(
          find.textContaining('missing'),
          findsNothing,
          reason: 'no file name',
        );
        final glyph = tester.widget<Icon>(find.byIcon(Icons.image_outlined));
        expect(glyph.color, DsColors.textSecondary);
        final box = tester.widget<Container>(
          find
              .ancestor(
                of: find.byIcon(Icons.image_outlined),
                matching: find.byType(Container),
              )
              .first,
        );
        final decoration = box.decoration! as BoxDecoration;
        expect(decoration.color, DsColors.bg);
      });
    }
  });

  group('Arabic line height', () {
    test(
      'body text 1.7 in Arabic, headings and the default theme unchanged',
      () {
        final arabic = AppTheme.build(arabicText: true).textTheme;
        final other = AppTheme.build().textTheme;
        expect(arabic.bodyLarge!.height, DsFont.arabicLineHeight);
        expect(arabic.bodyMedium!.height, DsFont.arabicLineHeight);
        expect(arabic.headlineSmall!.height, other.headlineSmall!.height);
        expect(arabic.titleMedium!.height, other.titleMedium!.height);
        expect(other.bodyLarge!.height, 24 / 16);
      },
    );
  });
}
