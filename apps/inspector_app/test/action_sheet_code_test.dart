// Stage 6.2: a wrong confirmation code is shown inside the sheet, under the field
// (errorText), in all four languages. A snackbar used to be shown under the sheet and
// could not be seen. The sheet stays open; a right code closes it with "confirmed".
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/features/triage/application/inspector_triage_action.dart';
import 'package:inspector_app/app/localization/app_localizations.dart';
import 'package:inspector_app/app/theme/app_theme.dart';
import 'package:inspector_app/core/widgets/app_inspector_action_sheet.dart';

const _langs = ['ru', 'en', 'he', 'ar'];

void main() {
  for (final code in _langs) {
    testWidgets(
      'wrong code: the error is under the field, inside the sheet ($code)',
      (tester) async {
        final l10n = AppLocalizations(Locale(code));
        bool? result;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.build(arabicText: code == 'ar'),
              locale: Locale(code),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () async =>
                          result = await AppInspectorActionSheet.show(
                            context,
                            title: 'T',
                            message: 'M',
                          ),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(
          find.text(l10n.otpInvalid),
          findsNothing,
          reason: 'no error before the first try',
        );

        await tester.enterText(find.byType(TextField), '000000');
        await tester.tap(
          find.widgetWithText(FilledButton, l10n.confirmSensitiveAction),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // the sheet is still open and the text is inside it, under the field
        final sheet = find.byType(BottomSheet);
        expect(sheet, findsOneWidget);
        final error = find.descendant(
          of: sheet,
          matching: find.text(l10n.otpInvalid),
        );
        expect(
          error,
          findsOneWidget,
          reason: 'the message is inside the sheet',
        );
        expect(
          find.byType(SnackBar),
          findsNothing,
          reason: 'not in a snackbar under the sheet',
        );
        final field = tester.getRect(find.byType(TextField));
        expect(
          tester.getTopLeft(error).dy,
          greaterThanOrEqualTo(field.bottom - 24),
        );
        expect(
          tester.getBottomRight(error).dy,
          lessThanOrEqualTo(tester.getBottomRight(find.byType(BottomSheet)).dy),
        );
        // on screen, not behind the keyboard or off the bottom
        expect(
          tester.getRect(error).bottom,
          lessThanOrEqualTo(
            tester.view.physicalSize.height / tester.view.devicePixelRatio,
          ),
        );

        // typing again removes the message
        await tester.enterText(find.byType(TextField), '1');
        await tester.pump();
        expect(find.text(l10n.otpInvalid), findsNothing);

        // the right code closes the sheet with "confirmed"
        await tester.enterText(
          find.byType(TextField),
          InspectorMockSecurity.mockOtpCode,
        );
        await tester.tap(
          find.widgetWithText(FilledButton, l10n.confirmSensitiveAction),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(result, isTrue);
      },
    );
  }
}
