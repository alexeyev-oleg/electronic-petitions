import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design_tokens.dart';

/// App theme built from the generated design tokens (docs/design/style.md).
/// The resident and the inspector app keep this file identical.
class AppTheme {
  /// One system bar style for every screen: a transparent status bar with dark
  /// icons, the same the app bars set. Screens without an app bar (sign-in,
  /// onboarding) would otherwise keep the grey system default.
  static const SystemUiOverlayStyle systemOverlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  /// [arabicText]: Arabic running text gets the taller line height of the style
  /// (docs/design/style.md, Typography); headings and labels keep the scale.
  static ThemeData build({bool arabicText = false}) {
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: DsColors.action,
      onPrimary: DsColors.onAction,
      primaryContainer: DsColors.brandTint,
      onPrimaryContainer: DsColors.text,
      // The old teal secondary is gone; a neutral stands in until screens stop using it.
      secondary: DsColors.textSecondary,
      onSecondary: DsColors.surface,
      secondaryContainer: DsColors.brandTint,
      onSecondaryContainer: DsColors.text,
      error: DsColors.error,
      onError: DsColors.surface,
      errorContainer: DsStatus.danger.bg,
      onErrorContainer: DsStatus.danger.fg,
      surface: DsColors.surface,
      onSurface: DsColors.text,
      onSurfaceVariant: DsColors.textSecondary,
      surfaceTint: const Color(0x00000000),
      surfaceContainerLowest: DsColors.surface,
      surfaceContainerLow: DsColors.surface,
      surfaceContainer: DsColors.surface,
      surfaceContainerHigh: DsColors.surface,
      surfaceContainerHighest: DsColors.bg,
      // outline draws checkboxes, switches and radio borders: it must stay >= 3:1.
      outline: DsColors.borderStrong,
      outlineVariant: DsColors.border,
      shadow: DsColors.text,
      scrim: DsColors.scrim,
      inverseSurface: DsColors.inverse,
      onInverseSurface: DsColors.onInverse,
      inversePrimary: DsColors.brandOnInverse,
    );

    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: DsFont.family,
    );

    final textTheme = base.textTheme
        .merge(_textTheme)
        .apply(bodyColor: DsColors.text, displayColor: DsColors.text)
        .copyWith(
          // Secondary text and metadata: the default text of a bare Text().
          bodyMedium: DsText.bodySmall.copyWith(color: DsColors.textSecondary),
        );
    final bodyTheme = arabicText ? _withArabicLineHeight(textTheme) : textTheme;

    const focusRing = BorderSide(
      color: DsColors.focus,
      width: DsSize.focusRingWidth,
    );
    const lineStrong = BorderSide(
      color: DsColors.borderStrong,
      width: DsSize.borderWidth,
    );
    const errorLine = BorderSide(
      color: DsColors.error,
      width: DsSize.errorBorderWidth,
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DsRadius.md),
    );

    return base.copyWith(
      scaffoldBackgroundColor: DsColors.bg,
      textTheme: bodyTheme,
      primaryTextTheme: bodyTheme,
      focusColor: DsColors.focus.withValues(alpha: 0.12),
      dividerColor: DsColors.border,
      dividerTheme: const DividerThemeData(
        color: DsColors.border,
        thickness: DsSize.borderWidth,
        space: DsSize.borderWidth,
      ),
      iconTheme: const IconThemeData(color: DsColors.text),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: DsColors.bg,
        surfaceTintColor: const Color(0x00000000),
        foregroundColor: DsColors.text,
        titleTextStyle: DsText.section.copyWith(color: DsColors.text),
      ),
      cardTheme: CardThemeData(
        color: DsColors.surface,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DsRadius.lg),
          side: const BorderSide(
            color: DsColors.border,
            width: DsSize.borderWidth,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DsColors.surface,
        labelStyle: DsText.label.copyWith(color: DsColors.textSecondary),
        floatingLabelStyle: DsText.label.copyWith(color: DsColors.text),
        hintStyle: DsText.body.copyWith(color: DsColors.textSecondary),
        helperStyle: DsText.caption.copyWith(color: DsColors.textSecondary),
        errorStyle: DsText.caption.copyWith(color: DsColors.error),
        border: _inputBorder(lineStrong),
        enabledBorder: _inputBorder(lineStrong),
        focusedBorder: _inputBorder(focusRing),
        errorBorder: _inputBorder(errorLine),
        focusedErrorBorder: _inputBorder(errorLine),
        disabledBorder: _inputBorder(
          const BorderSide(color: DsColors.border, width: DsSize.borderWidth),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DsSpacing.md,
          vertical: DsSpacing.sm,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size.fromHeight(DsSize.controlHeight),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: const WidgetStatePropertyAll(DsText.button),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return DsColors.border;
            if (states.contains(WidgetState.pressed)) {
              return DsColors.actionPressed;
            }
            return DsColors.action;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? DsColors.textSecondary
                : DsColors.onAction,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? focusRing
                : BorderSide.none,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(0, DsSize.controlHeight),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: const WidgetStatePropertyAll(DsText.button),
          backgroundColor: const WidgetStatePropertyAll(DsColors.surface),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? DsColors.textSecondary
                : DsColors.text,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.focused) ? focusRing : lineStrong,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(0, DsSize.controlHeightSmall),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: const WidgetStatePropertyAll(DsText.button),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? DsColors.textSecondary
                : DsColors.link,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? focusRing
                : BorderSide.none,
          ),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: DsColors.text,
        textColor: DsColors.text,
        contentPadding: EdgeInsets.symmetric(
          horizontal: DsSpacing.md,
          vertical: DsSpacing.xxs,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: DsColors.surface,
        surfaceTintColor: const Color(0x00000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DsRadius.lg),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: DsColors.surface,
        surfaceTintColor: Color(0x00000000),
        modalBarrierColor: DsColors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DsRadius.lg),
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DsColors.brand,
        linearTrackColor: DsColors.border,
        linearMinHeight: DsSize.progressHeight,
        circularTrackColor: Color(0x00000000),
      ),
      chipTheme: _chipTheme(bodyTheme),
    );
  }

  static TextTheme _withArabicLineHeight(TextTheme t) => t.copyWith(
        bodyLarge: t.bodyLarge?.copyWith(height: DsFont.arabicLineHeight),
        bodyMedium: t.bodyMedium?.copyWith(height: DsFont.arabicLineHeight),
        bodySmall: t.bodySmall?.copyWith(height: DsFont.arabicLineHeight),
      );

  /// Text scale from docs/design/style.md (column "Flutter TextTheme").
  static final TextTheme _textTheme = TextTheme(
    headlineSmall: DsText.byTextThemeSlot['headlineSmall'],
    titleLarge: DsText.byTextThemeSlot['titleLarge'],
    titleMedium: DsText.byTextThemeSlot['titleMedium'],
    bodyLarge: DsText.byTextThemeSlot['bodyLarge'],
    bodyMedium: DsText.byTextThemeSlot['bodyMedium'],
    labelLarge: DsText.byTextThemeSlot['labelLarge'],
    labelSmall: DsText.byTextThemeSlot['labelSmall'],
  );

  static OutlineInputBorder _inputBorder(BorderSide side) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(DsRadius.sm),
    borderSide: side,
  );

  /// Chips are pills. Unselected: surface fill, strong border; selected: brandTint
  /// fill, brand border, text label and a check mark (white on terracotta fails AA).
  /// The label style must extend the merged text theme: a bare [TextStyle] in
  /// [ChipThemeData.labelStyle] replaces the Material 3 default entirely.
  static ChipThemeData _chipTheme(TextTheme textTheme) {
    final labelStyle = (textTheme.labelLarge ?? const TextStyle()).copyWith(
      color: DsColors.text,
    );

    return ChipThemeData(
      shape: const StadiumBorder(),
      side: WidgetStateBorderSide.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const BorderSide(color: DsColors.brand)
            : const BorderSide(color: DsColors.borderStrong),
      ),
      backgroundColor: DsColors.surface,
      selectedColor: DsColors.brandTint,
      checkmarkColor: DsColors.text,
      labelStyle: labelStyle,
      secondaryLabelStyle: labelStyle,
    );
  }
}
