import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_localizations.dart';
import '../services/location_capture_service.dart';
import '../utils/geo_text.dart';
import '../../app/theme/design_tokens.dart';
import 'user_text.dart';

class AppLocationMapPreview extends StatelessWidget {
  const AppLocationMapPreview({
    super.key,
    required this.locationLabel,
    this.latitude,
    this.longitude,
    this.geoMismatch = false,
    this.accuracyMeters,
  });

  final String locationLabel;
  final double? latitude;
  final double? longitude;
  final bool geoMismatch;

  /// Accuracy of the captured point, when known: shown as "(±N m)".
  final double? accuracyMeters;

  /// "Outside the city" depends on the point only, never on the
  /// "location may be inaccurate" switch that also raises [geoMismatch].
  bool get _outsideCity =>
      geoMismatch &&
      latitude != null &&
      longitude != null &&
      !isPointInHaifa(latitude!, longitude!);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: DsColors.surface,
        borderRadius: BorderRadius.circular(DsRadius.lg),
        border: Border.all(color: DsColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 160,
            decoration: const BoxDecoration(color: DsColors.bg),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.map_outlined,
                  size: 72,
                  color: DsColors.borderStrong,
                ),
                Icon(
                  Icons.location_on,
                  size: 42,
                  color: geoMismatch ? DsColors.error : DsColors.action,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(DsSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.locationLabel,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: DsSpacing.xs),
                UserText(
                  isRawCoordinates(locationLabel)
                      ? geoCapturedLine(l10n, accuracyMeters: accuracyMeters)
                      : locationLabel,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                // No numbers for the resident; the coordinates stay in the
                // data for the inspector. A label that was only coordinates
                // already reads "Location detected" above.
                if (latitude != null &&
                    longitude != null &&
                    !isRawCoordinates(locationLabel)) ...[
                  const SizedBox(height: DsSpacing.xs),
                  Text(
                    geoCapturedLine(l10n, accuracyMeters: accuracyMeters),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (_outsideCity) ...[
                  const SizedBox(height: DsSpacing.sm),
                  Text(
                    l10n.geoMismatchDetected,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: DsColors.error),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
