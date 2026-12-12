import 'dart:ui';

import 'app_localizations.dart';

/// Used only when the phone language is not supported (French, Amharic,
/// Spanish ...): newcomers read English more easily than Hebrew.
const fallbackLocale = Locale('en');

/// App language: saved choice → phone language (if supported) → English.
///
/// A saved choice always wins. Without one the phone language is read again on
/// every launch, so a phone switched to another language is followed.
Locale resolveInitialLocale({
  required String? savedCode,
  required List<Locale> deviceLocales,
}) {
  if (savedCode != null && _isSupported(savedCode)) {
    return Locale(savedCode);
  }
  for (final device in deviceLocales) {
    // Android reports Hebrew as the legacy code "iw".
    final code = device.languageCode == 'iw' ? 'he' : device.languageCode;
    if (_isSupported(code)) {
      return Locale(code);
    }
  }
  return fallbackLocale;
}

bool _isSupported(String code) => AppLocalizations.supportedLocales.any(
  (locale) => locale.languageCode == code,
);
