class LocationConfirmPayload {
  const LocationConfirmPayload({
    required this.locationLabel,
    this.latitude,
    this.longitude,
    required this.geoMismatch,
    this.accuracyMeters,
  });

  final String locationLabel;
  final double? latitude;
  final double? longitude;
  final bool geoMismatch;
  final double? accuracyMeters;
}
