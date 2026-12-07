import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_feature_tile.dart';

/// Temporary "My requests" tab (stage 4.1): three links to the existing lists.
/// The real screen with filters replaces it in stage 4.5.
class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myRequestsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          AppFeatureTile(
            title: l10n.myPetitions,
            icon: Icons.how_to_vote_outlined,
            onTap: () => context.push('/requests/petitions'),
          ),
          const SizedBox(height: DsSpacing.sm),
          AppFeatureTile(
            title: l10n.myComplaints,
            icon: Icons.report_problem_outlined,
            onTap: () => context.push('/requests/complaints'),
          ),
          const SizedBox(height: DsSpacing.sm),
          AppFeatureTile(
            title: l10n.myViolationReports,
            icon: Icons.local_police_outlined,
            onTap: () => context.push('/requests/enforcement'),
          ),
        ],
      ),
    );
  }
}
