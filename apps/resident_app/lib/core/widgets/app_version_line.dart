import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_localizations.dart';
import '../constants/app_build_info.dart';
import '../mock/seed_version_provider.dart';

/// "Version 0.2.0 (build 4) · demo data 1.7.0" (D-8). The demo data version
/// comes from the loaded seed; "—" if it cannot be read.
class AppVersionLine extends ConsumerWidget {
  const AppVersionLine({super.key, this.textAlign = TextAlign.center});

  final TextAlign textAlign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final seed = ref
        .watch(seedVersionProvider)
        .when(
          data: (version) => version,
          loading: () => '…',
          error: (_, __) => AppLocalizations.unknownStatusLabel,
        );

    return Text(
      l10n.appVersionLine(
        version: kAppVersionName,
        build: kAppBuildNumber,
        seed: seed,
      ),
      key: const Key('app-version-line'),
      style: Theme.of(context).textTheme.bodyMedium,
      textAlign: textAlign,
    );
  }
}
