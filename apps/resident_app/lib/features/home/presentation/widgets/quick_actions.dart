import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';

/// "Quick actions": four square tiles in a row, icon on a tint, label in up to
/// two lines.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tiles = [
      _Tile(
        icon: Icons.how_to_vote_outlined,
        label: l10n.createPetition,
        onTap: () => context.push('/petitions/create'),
      ),
      _Tile(
        icon: Icons.assignment_outlined,
        label: l10n.myRequestsTitle,
        onTap: () => context.go('/requests'),
      ),
      _Tile(
        icon: Icons.local_police_outlined,
        label: l10n.enforcement,
        onTap: () => context.push('/enforcement/create'),
      ),
      _Tile(
        icon: Icons.report_problem_outlined,
        label: l10n.createSheetComplaint,
        onTap: () => context.push('/complaints/create'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.homeQuickActions,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: DsSpacing.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(width: DsSpacing.xxs),
                Expanded(child: tiles[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(DsRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 2,
              vertical: DsSpacing.sm,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  width: DsSize.touchApp,
                  height: DsSize.touchApp,
                  decoration: BoxDecoration(
                    color: DsColors.brandTint,
                    borderRadius: BorderRadius.circular(DsRadius.md),
                  ),
                  child: Icon(icon, color: DsColors.brand),
                ),
                const SizedBox(height: DsSpacing.xs),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.visible,
                  style: DsText.caption.copyWith(color: DsColors.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
