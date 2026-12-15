import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/screen_title.dart';
import '../../../../core/widgets/app_brand_header.dart';
import '../../../../core/widgets/app_feature_tile.dart';
import '../../../../core/widgets/app_glyph_badge.dart';
import '../../../../core/widgets/language_menu_button.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../dispatch/application/dispatch_controller.dart';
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
        title: ScreenTitle(l10n.inspectorHomeTitle),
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
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          Center(
            child: AppBrandHeader(
              compact: true,
              subtitle: l10n.inspectorAppBadge,
            ),
          ),
          const SizedBox(height: DsSpacing.md),
          Text(
            user.fullName.isEmpty ? l10n.inspectorDefaultName : user.fullName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: DsSpacing.sm),
          Text(l10n.inspectorHomeSubtitle),
          const SizedBox(height: DsSpacing.md),
          _HomeTiles(stats: stats),
          const SizedBox(height: DsSpacing.md),
          AppFeatureTile(
            key: const ValueKey('home-row-triage'),
            title: l10n.triageQueueTitle,
            subtitle: l10n.newReportsWaiting(stats.triageOpen),
            icon: Icons.inbox_outlined,
            onTap: () => _openTriage(context, ref),
          ),
          const SizedBox(height: DsSpacing.sm),
          AppFeatureTile(
            key: const ValueKey('home-row-dispatch'),
            title: l10n.myDispatchTitle,
            subtitle: l10n.myDispatchSummary(
              assigned: stats.dispatchAssigned,
              onSite: stats.dispatchInField,
            ),
            icon: Icons.directions_walk_outlined,
            onTap: () => _openDispatch(context, ref, DispatchStatusFilter.all),
          ),
          const SizedBox(height: DsSpacing.md),
          Card(
            child: ListTile(
              leading: const AppGlyphBadge(icon: Icons.badge_outlined),
              title: Text(l10n.badgeIdLabel),
              subtitle: Text(ltrIsolate(user.badgeId)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every way into a list sets the filters first, so the rows are the ones the number counted.
void _openTriage(
  BuildContext context,
  WidgetRef ref, {
  TriageTrustFilter trust = TriageTrustFilter.all,
}) {
  final triage = ref.read(triageControllerProvider);
  triage.setStatusFilter(TriageStatusFilter.all);
  triage.setTrustFilter(trust);
  context.push('/triage');
}

void _openDispatch(
  BuildContext context,
  WidgetRef ref,
  DispatchStatusFilter filter,
) {
  ref.read(dispatchControllerProvider).setStatusFilter(filter);
  context.push('/dispatch');
}

/// Four tiles of one width (2 x 2). Each opens its list with the filter it counts.
class _HomeTiles extends ConsumerWidget {
  const _HomeTiles({required this.stats});

  final InspectorQueueStats stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tiles = [
      _HomeTile(
        id: 'newReports',
        label: l10n.kpiTriageOpen,
        value: stats.triageOpen,
        onTap: () => _openTriage(context, ref),
      ),
      _HomeTile(
        id: 'lowTrust',
        label: l10n.kpiLowTrust,
        value: stats.lowTrust,
        onTap: () => _openTriage(
          context,
          ref,
          trust: TriageTrustFilter.lowGeoConfidence,
        ),
      ),
      _HomeTile(
        id: 'assigned',
        label: l10n.kpiDispatchAssigned,
        value: stats.dispatchAssigned,
        onTap: () =>
            _openDispatch(context, ref, DispatchStatusFilter.assigned),
      ),
      _HomeTile(
        id: 'completed',
        label: l10n.kpiDispatchDone,
        value: stats.dispatchCompleted,
        onTap: () =>
            _openDispatch(context, ref, DispatchStatusFilter.completed),
      ),
    ];
    return Column(
      children: [
        for (var row = 0; row < tiles.length; row += 2) ...[
          if (row > 0) const SizedBox(height: DsSpacing.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[row]),
                const SizedBox(width: DsSpacing.sm),
                Expanded(child: tiles[row + 1]),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.id,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String id;
  final String label;
  final int value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      // Name: the number and the caption, as one phrase.
      label: '$value, $label',
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          key: ValueKey('home-tile-$id'),
          borderRadius: BorderRadius.circular(DsRadius.lg),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 96),
            child: Padding(
              padding: const EdgeInsets.all(DsSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$value',
                          key: ValueKey('home-tile-$id-value'),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: DsColors.action,
                          ),
                        ),
                        const SizedBox(height: DsSpacing.xs),
                        Text(label, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: DsColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
