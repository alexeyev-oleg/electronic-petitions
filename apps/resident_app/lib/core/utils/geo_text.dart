import '../../app/localization/app_localizations.dart';

final _rawCoordinates = RegExp(r'^\s*-?\d{1,3}\.\d+\s*,\s*-?\d{1,3}\.\d+\s*$');

/// True when a stored location label is only "lat, lon" (no address typed).
bool isRawCoordinates(String label) => _rawCoordinates.hasMatch(label);

/// What the resident reads instead of the numbers: "Location detected" and the
/// accuracy when it is known ("±25 m"). The coordinates stay in the data.
String geoCapturedLine(AppLocalizations l10n, {double? accuracyMeters}) {
  if (accuracyMeters == null || accuracyMeters <= 0) {
    return l10n.geoCaptured;
  }
  final accuracy = l10n.geoAccuracy(accuracyMeters.round());
  return '${l10n.geoCaptured} ($accuracy)';
}

/// A stored location label for the resident: raw coordinates are replaced.
String residentLocationLabel(AppLocalizations l10n, String label) =>
    isRawCoordinates(label) ? l10n.geoCaptured : label;
