import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_info_banner.dart';
import '../../../../shared/models/app_user.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../petitions/application/petition_action.dart';
import '../widgets/home_header.dart';
import '../widgets/home_search_field.dart';
import '../widgets/quick_actions.dart';
import '../widgets/recommended_strip.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).currentUser;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(DsSpacing.md),
          children: [
            const HomeHeader(),
            const SizedBox(height: DsSpacing.md),
            Semantics(
              header: true,
              child: Text(
                l10n.homeGreeting,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: DsSpacing.md),
            const HomeSearchField(),
            // At most one verification banner, in plain words, for the next
            // step only: e-mail → phone → identity (stage 2.1).
            if (_verificationBanner(user, l10n) case final banner?) ...[
              const SizedBox(height: DsSpacing.md),
              banner,
            ],
            const SizedBox(height: DsSpacing.lg),
            const RecommendedStrip(),
            const SizedBox(height: DsSpacing.lg),
            const QuickActions(),
            const SizedBox(height: DsSpacing.md),
          ],
        ),
      ),
    );
  }
}

/// The next check only, by the same rule as the profile block and the
/// initiative card; nothing once all of them are passed.
Widget? _verificationBanner(AppUser? user, AppLocalizations l10n) {
  if (user == null) {
    return null;
  }
  switch (nextCheckAction(user)) {
    case PetitionAction.needEmail:
      return AppInfoBanner(
        message: l10n.emailVerificationPending,
        icon: Icons.mark_email_unread_outlined,
      );
    case PetitionAction.needPhone:
      return AppInfoBanner(
        message: l10n.phoneVerificationBanner,
        icon: Icons.phone_android_outlined,
      );
    case PetitionAction.needKyc:
      return AppInfoBanner(
        message: l10n.kycRequiredBanner,
        icon: Icons.verified_user_outlined,
      );
    default:
      return null;
  }
}
