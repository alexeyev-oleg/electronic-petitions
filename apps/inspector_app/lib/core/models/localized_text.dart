import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Resident-facing content from the mock seed (>= 1.7.0) is stored per
/// language: `{"ru": "...", "en": "...", "he": "...", "ar": "..."}`.
///
/// The language is chosen when the text is shown (not when it is loaded),
/// so switching the app language updates content immediately.
/// Fallback: UI language → en → ru → any non-empty value.
///
/// User-entered text (a petition or complaint created in the app) has one
/// language only; it is stored under [userKey] and shown as is everywhere.
@immutable
class LocalizedText {
  const LocalizedText(this.values);

  /// Text typed by the user in the app: not translated, shown as is.
  LocalizedText.user(String text) : values = {userKey: text};

  static const userKey = 'und';
  static const empty = LocalizedText({});

  final Map<String, String> values;

  /// Accepts the seed object, a plain string (legacy data, user text) or null.
  factory LocalizedText.fromJson(Object? json) {
    if (json == null) {
      return empty;
    }
    if (json is String) {
      return LocalizedText.user(json);
    }
    if (json is Map) {
      return LocalizedText({
        for (final entry in json.entries)
          if (entry.value is String && (entry.value as String).isNotEmpty)
            entry.key as String: entry.value as String,
      });
    }
    return empty;
  }

  /// Nullable variant for optional fields (official response, notes).
  static LocalizedText? fromJsonOrNull(Object? json) {
    final text = LocalizedText.fromJson(json);
    return text.isEmpty ? null : text;
  }

  Map<String, String> toJson() => values;

  bool get isEmpty => values.values.every((value) => value.isEmpty);

  bool get isNotEmpty => !isEmpty;

  String resolve(String languageCode) {
    for (final code in [languageCode, 'en', 'ru']) {
      final value = values[code];
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    for (final value in values.values) {
      if (value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  /// Resolves to the current app language.
  String of(BuildContext context) =>
      resolve(Localizations.localeOf(context).languageCode);

  /// True if any language variant contains [query] (case-insensitive).
  bool contains(String query) {
    final needle = query.toLowerCase();
    return values.values.any((value) => value.toLowerCase().contains(needle));
  }

  @override
  bool operator ==(Object other) =>
      other is LocalizedText && mapEquals(other.values, values);

  @override
  int get hashCode => Object.hashAll(
        values.entries.map((entry) => Object.hash(entry.key, entry.value)),
      );

  @override
  String toString() => resolve('en');
}
