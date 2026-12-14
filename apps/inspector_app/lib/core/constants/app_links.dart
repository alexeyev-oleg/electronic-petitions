abstract final class AppLinks {
  static const publicWebUrl =
      'https://alexeyev-oleg.github.io/electronic-petitions/';

  /// The accessibility statement of the website (opens in the browser).
  static String get accessibilityStatementUrl =>
      '${publicWebUrl.endsWith('/') ? publicWebUrl : '$publicWebUrl/'}accessibility.html';

  /// The same address as shown to a person: no scheme.
  static String get accessibilityStatementDisplay =>
      accessibilityStatementUrl.replaceFirst(RegExp(r'^https?://'), '');
}
