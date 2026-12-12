class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    required this.geoMismatch,
    this.accuracyMeters,
  });

  final double latitude;
  final double longitude;
  final bool geoMismatch;

  /// Horizontal accuracy reported by the phone, in metres, when known.
  final double? accuracyMeters;

  String get coordinatesLabel =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}
