import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a route to a report address in a navigation app.
///
/// 1. `geo:<lat>,<lon>?q=<lat>,<lon>(<address>)` with [LaunchMode.externalApplication]:
///    Android itself offers the installed apps (Waze, Google Maps, Moovit …); the app only
///    hands over the coordinates of the report the inspector has chosen.
/// 2. If no app opened the geo link: `https://www.google.com/maps/search/?api=1&query=<lat>,<lon>`.
/// 3. If that did not open either: returns false and the caller says so to the inspector.
///
/// Nothing is sent anywhere before the inspector presses the button.
class RouteLauncher {
  const RouteLauncher._();

  static Uri geoUri(double lat, double lon, String address) {
    final point = '${_coordinate(lat)},${_coordinate(lon)}';
    // Built as text: Uri(queryParameters:) would escape the brackets and the comma.
    return Uri.parse('geo:$point?q=$point(${Uri.encodeComponent(address)})');
  }

  static Uri webUri(double lat, double lon) => Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${_coordinate(lat)},${_coordinate(lon)}',
  );

  static Future<bool> open({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    if (await _launch(geoUri(latitude, longitude, address))) {
      return true;
    }
    return _launch(webUri(latitude, longitude));
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static String _coordinate(double value) => value.toString();
}
