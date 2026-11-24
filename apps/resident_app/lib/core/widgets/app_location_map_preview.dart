import 'package:flutter/material.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/design_tokens.dart';
import '../../app/theme/app_spacing.dart';
import '../utils/bidi.dart';

class AppLocationMapPreview extends StatelessWidget {
  const AppLocationMapPreview({
    super.key,
    required this.locationLabel,
    this.latitude,
    this.longitude,
    this.geoMismatch = false,
  });

  final String locationLabel;
  final double? latitude;
  final double? longitude;
  final bool geoMismatch;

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
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.locationLabel,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  locationLabel,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (latitude != null && longitude != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${l10n.deviceCoordinates}: ${ltrIsolate('${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}')}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (geoMismatch) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.geoMismatchDetected,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: DsColors.error,
                        ),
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
