abstract final class AppLinks {
  static const publicWebUrl =
      'https://alexeyev-oleg.github.io/electronic-petitions/';

  /// The address as shown to a person: no scheme, no trailing slash.
  static String get publicWebDisplay => publicWebUrl
      .replaceFirst(RegExp(r'^https?://'), '')
      .replaceFirst(RegExp(r'/+$'), '');

  /// The accessibility statement of the website (opens in the browser).
  static String get accessibilityStatementUrl =>
      '${publicWebUrl.endsWith('/') ? publicWebUrl : '$publicWebUrl/'}accessibility.html';

  /// The same address as shown to a person: no scheme.
  static String get accessibilityStatementDisplay =>
      accessibilityStatementUrl.replaceFirst(RegExp(r'^https?://'), '');

  /// Public initiative page used for share links and QR codes.
  static String publicInitiativeUrl(String petitionId) {
    final base = publicWebUrl.endsWith('/')
        ? publicWebUrl.substring(0, publicWebUrl.length - 1)
        : publicWebUrl;
    return '$base/initiative.html?id=${Uri.encodeComponent(petitionId)}';
  }
}
