import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/screen_title.dart';
import '../../../../core/widgets/app_feature_tile.dart';
import '../../../../core/widgets/app_version_line.dart';
import '../../../../core/widgets/gesher_brand_mark.dart';
import '../widgets/demo_mode_section.dart';
import '../../../../app/environment/app_environment.dart';

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    final items = [
      _HelpItem(l10n.faqQuestionOtp, l10n.faqAnswerOtp),
      _HelpItem(l10n.faqQuestionTriage, l10n.faqAnswerTriage),
      _HelpItem(l10n.faqQuestionDispatch, l10n.faqAnswerDispatch),
      _HelpItem(l10n.faqQuestionSync, l10n.faqAnswerSync),
      _HelpItem(l10n.faqQuestionIds, l10n.faqAnswerIds),
    ];

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(l10n.helpTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          Center(
            child: GesherBrandMark(
              size: 64,
              tagline: l10n.inspectorAppBadge,
            ),
          ),
          const SizedBox(height: DsSpacing.md),
          if (ref.watch(appEnvironmentProvider).usesMockApi) ...[
            const DemoModeSection(),
            const SizedBox(height: DsSpacing.md),
          ],
          ...items.map((item) {
            return Card(
              margin: const EdgeInsets.only(bottom: DsSpacing.sm),
              child: ExpansionTile(
                title: Text(
                  item.question,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DsSpacing.md,
                      0,
                      DsSpacing.md,
                      DsSpacing.md,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(item.answer),
                    ),
                  ),
                ],
              ),
            );
          }),
          AppFeatureTile(
            title: l10n.a11yStmtTitle,
            icon: Icons.accessibility_new,
            onTap: () => context.push('/help/accessibility'),
          ),
          const SizedBox(height: DsSpacing.md),
          const AppVersionLine(),
        ],
      ),
    );
  }
}

class _HelpItem {
  const _HelpItem(this.question, this.answer);

  final String question;
  final String answer;
}
