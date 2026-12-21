import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/design_tokens.dart';
import '../utils/route_launcher.dart';

/// Opens the route and, if nothing could open it, tells the inspector in a snack bar.
Future<void> openRouteWithMessage(
  BuildContext context, {
  required double latitude,
  required double longitude,
  required String address,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context).routeFailed;
  final opened = await RouteLauncher.open(
    latitude: latitude,
    longitude: longitude,
    address: address,
  );
  if (!opened) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// The "Route" link in a list card (at least 48 dp tall to press).
class RouteLink extends StatelessWidget {
  const RouteLink({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  final double latitude;
  final double longitude;
  final String address;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextButton.icon(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, DsSize.controlHeight),
      ),
      onPressed: () => openRouteWithMessage(
        context,
        latitude: latitude,
        longitude: longitude,
        address: address,
      ),
      icon: const Icon(Icons.near_me_outlined, size: 18),
      label: Text(
        l10n.routeAction,
        semanticsLabel: l10n.routeToAddress(address),
      ),
    );
  }
}

/// The address of a report in its own card; the "Route" button is there only when the report has
/// coordinates (a report without them has an address in words only).
class ReportAddressCard extends StatelessWidget {
  const ReportAddressCard({
    super.key,
    required this.address,
    this.coordinates,
    this.latitude,
    this.longitude,
  });

  final String address;

  /// Coordinates as text (already isolated for RTL), shown under the address.
  final String? coordinates;
  final double? latitude;
  final double? longitude;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lat = latitude;
    final lon = longitude;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.addressLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: DsColors.textSecondary,
              ),
            ),
            Text(address, style: theme.textTheme.titleMedium),
            if (coordinates != null) ...[
              const SizedBox(height: DsSpacing.xxs),
              Text(
                '${l10n.coordinatesLabel}: $coordinates',
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (lat != null && lon != null) ...[
              const SizedBox(height: DsSpacing.sm),
              FilledButton.icon(
                onPressed: () => openRouteWithMessage(
                  context,
                  latitude: lat,
                  longitude: lon,
                  address: address,
                ),
                icon: const Icon(Icons.near_me_outlined),
                label: Text(l10n.routeAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
