import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_brand_header.dart';
import '../../../../core/widgets/app_feature_tile.dart';
import '../../../../core/widgets/app_glyph_badge.dart';
import '../../../../core/widgets/language_menu_button.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../triage/application/triage_controller.dart';
import '../../application/inspector_queue_stats.dart';
import '../../../../core/utils/bidi.dart';

enum _HomeMenuAction { signOut }

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final user = auth.currentUser;
    final triage = ref.watch(triageControllerProvider);
    final stats = InspectorQueueStats.fromReports(triage.reports);

    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go('/login');
        }
      });
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.inspectorHomeTitle, maxLines: 1),
        actions: [
          const LanguageMenuButton(),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: l10n.openHelpAction,
            onPressed: () => context.push('/help'),
          ),
          PopupMenuButton<_HomeMenuAction>(
            tooltip: MaterialLocalizations.of(context).showMenuTooltip,
            enabled: !auth.isLoading,
            onSelected: (_) async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) {
                context.go('/login');
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _HomeMenuAction.signOut,
                child: Text(l10n.signOutAction),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Center(
            child: AppBrandHeader(
              compact: true,
              subtitle: l10n.inspectorAppBadge,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            user.fullName.isEmpty ? l10n.inspectorDefaultName : user.fullName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.inspectorHomeSubtitle),
          const SizedBox(height: AppSpacing.md),
          _KpiSection(stats: stats, l10n: l10n),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: const AppGlyphBadge(icon: Icons.badge_outlined),
              title: Text(l10n.badgeIdLabel),
              subtitle: Text(ltrIsolate(user.badgeId)),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppFeatureTile(
            title: l10n.openTriageQueueAction,
            subtitle:
                '${l10n.triageQueueTitle} · ${l10n.queueCountLabel(stats.triageOpen)}',
            icon: Icons.inbox_outlined,
            onTap: () => context.push('/triage'),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppFeatureTile(
            title: l10n.openDispatchQueueAction,
            subtitle: '${l10n.dispatchQueueTitle} · ${stats.dispatchActive}',
            icon: Icons.directions_walk_outlined,
            onTap: () => context.push('/dispatch'),
          ),
        ],
      ),
    );
  }
}

class _KpiSection extends StatelessWidget {
  const _KpiSection({
    required this.stats,
    required this.l10n,
  });

  final InspectorQueueStats stats;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.kpiSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _KpiChip(label: l10n.kpiTriageOpen, value: stats.triageOpen),
                _KpiChip(label: l10n.kpiLowTrust, value: stats.lowTrust),
                _KpiChip(
                  label: l10n.kpiDispatchActive,
                  value: stats.dispatchActive,
                ),
                _KpiChip(
                  label: l10n.kpiDispatchDone,
                  value: stats.dispatchCompleted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiChip extends StatelessWidget {
  const _KpiChip({
    required this.label,
    required this.value,
  });

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: DsColors.brandTint,
        borderRadius: BorderRadius.circular(DsRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
