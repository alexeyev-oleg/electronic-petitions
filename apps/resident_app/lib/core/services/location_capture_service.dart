import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../models/device_location.dart';

final locationCaptureServiceProvider = Provider<LocationCaptureService>(
  (_) => LocationCaptureService(),
);

const double _haifaMinLatitude = 32.70;
const double _haifaMaxLatitude = 32.90;
const double _haifaMinLongitude = 34.90;
const double _haifaMaxLongitude = 35.10;

/// Whether the point lies inside the city boundary (the Haifa box). The only
/// input is the point itself: the "location may be inaccurate" switch has no
/// say in whether a place is outside the city.
bool isPointInHaifa(double latitude, double longitude) {
  return latitude >= _haifaMinLatitude &&
      latitude <= _haifaMaxLatitude &&
      longitude >= _haifaMinLongitude &&
      longitude <= _haifaMaxLongitude;
}

class LocationCaptureService {
  static const double haifaMinLatitude = _haifaMinLatitude;
  static const double haifaMaxLatitude = _haifaMaxLatitude;
  static const double haifaMinLongitude = _haifaMinLongitude;
  static const double haifaMaxLongitude = _haifaMaxLongitude;

  bool isWithinHaifaRegion(double latitude, double longitude) =>
      isPointInHaifa(latitude, longitude);

  Future<DeviceLocation?> captureCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    return DeviceLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
      geoMismatch: !isPointInHaifa(position.latitude, position.longitude),
    );
  }
}
