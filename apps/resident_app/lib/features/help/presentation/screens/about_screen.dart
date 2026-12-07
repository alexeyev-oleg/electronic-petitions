import 'package:flutter/material.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_brand_header.dart';
import '../../../../core/widgets/app_info_banner.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/app_version_line.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aboutApp),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          AppSectionCard(
            child: Column(
              children: [
                AppBrandHeader(
                  subtitle: l10n.brandTagline,
                  compact: true,
                ),
                const SizedBox(height: DsSpacing.md),
                Text(
                  l10n.aboutDescription,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: DsSpacing.md),
                const AppVersionLine(),
              ],
            ),
          ),
          const SizedBox(height: DsSpacing.sm),
          AppInfoBanner(message: l10n.mockModeNotice),
        ],
      ),
    );
  }
}
