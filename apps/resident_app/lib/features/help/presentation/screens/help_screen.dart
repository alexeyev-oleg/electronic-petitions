import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_feature_tile.dart';
import '../../../../core/widgets/screen_title.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.helpAndSupport)),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          AppFeatureTile(
            title: l10n.helpFaq,
            icon: Icons.quiz_outlined,
            onTap: () => context.push('/profile/help/faq'),
          ),
          const SizedBox(height: DsSpacing.sm),
          AppFeatureTile(
            title: l10n.contactFeedbackTitle,
            icon: Icons.mail_outline,
            onTap: () => context.push('/profile/help/contact'),
          ),
          const SizedBox(height: DsSpacing.sm),
          AppFeatureTile(
            title: l10n.aboutApp,
            icon: Icons.info_outline,
            onTap: () => context.push('/profile/help/about'),
          ),
        ],
      ),
    );
  }
}
