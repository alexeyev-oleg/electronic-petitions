import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/design_tokens.dart';

/// Bottom menu of the resident app: Home · Initiatives · [+] · My requests · Profile.
///
/// The middle item is not a tab: it is a round action-colour button that opens the
/// "create" sheet. [currentIndex] counts the four tabs only (0 home,
/// 1 initiatives, 2 my requests, 3 profile).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTab,
    required this.onCreate,
  });

  final int currentIndex;
  final ValueChanged<int> onTab;
  final VoidCallback onCreate;

  /// Height of the bar content, above the system inset: an icon row of
  /// [iconRowHeight] (the round "+" fills it) and a one-line label below.
  static const barHeight = 72.0;

  /// Height of the icon row shared by all five items.
  static const iconRowHeight = 48.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      _NavItem(
        icon: Icons.home_outlined,
        label: l10n.homeTitle,
        selected: currentIndex == 0,
        onTap: () => onTab(0),
      ),
      _NavItem(
        icon: Icons.how_to_vote_outlined,
        label: l10n.petitions,
        selected: currentIndex == 1,
        onTap: () => onTab(1),
      ),
      _CreateItem(label: l10n.tabCreate, onTap: onCreate),
      _NavItem(
        icon: Icons.assignment_outlined,
        label: l10n.tabMyRequests,
        selected: currentIndex == 2,
        onTap: () => onTab(2),
      ),
      _NavItem(
        icon: Icons.person_outline,
        label: l10n.tabProfile,
        selected: currentIndex == 3,
        onTap: () => onTab(3),
      ),
    ];

    return Material(
      color: DsColors.surface,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: DsColors.border, width: DsSize.borderWidth),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: barHeight,
            child: Row(
              children: [for (final item in items) Expanded(child: item)],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Active: brand icon on a soft pill, label in the link colour (4.5:1 on the
    // panel). Inactive: secondary text colour for both.
    final labelColor = selected ? DsColors.link : DsColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: _ItemColumn(
          icon: Container(
            width: 56,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? DsColors.brandTint : null,
              borderRadius: BorderRadius.circular(DsRadius.pill),
            ),
            child: Icon(
              icon,
              size: 24,
              color: selected ? DsColors.brand : DsColors.textSecondary,
            ),
          ),
          label: label,
          labelColor: labelColor,
        ),
      ),
    );
  }
}

class _CreateItem extends StatelessWidget {
  const _CreateItem({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  /// Diameter of the round button.
  static const diameter = AppBottomNav.iconRowHeight;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: _ItemColumn(
          icon: Container(
            width: diameter,
            height: diameter,
            decoration: const BoxDecoration(
              color: DsColors.action,
              shape: BoxShape.circle,
            ),
            // The action colour (not the lighter brand one): the circle fills
            // most of the item, and the contrast check measures the whole item,
            // so white on it has to reach 4.5:1.
            child: const Icon(Icons.add, color: DsColors.onAction),
          ),
          label: label,
          labelColor: DsColors.textSecondary,
        ),
      ),
    );
  }
}

/// Icon row of a fixed height plus a one-line label, so the labels of all
/// five items share one baseline.
/// One line of [DsText.caption].
const _labelHeight = 16.0;

class _ItemColumn extends StatelessWidget {
  const _ItemColumn({
    required this.icon,
    required this.label,
    required this.labelColor,
  });

  final Widget icon;
  final String label;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: AppBottomNav.iconRowHeight,
          child: Center(child: icon),
        ),
        // The label keeps its natural width: when it is wider than its fifth of
        // the bar (Russian "Инициативы" at 360 dp) it spills into the free space
        // beside the neighbouring short labels instead of being cut.
        SizedBox(
          width: double.infinity,
          height: _labelHeight,
          child: OverflowBox(
            minWidth: 0,
            maxWidth: double.infinity,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: DsText.caption.copyWith(color: labelColor),
            ),
          ),
        ),
      ],
    );
  }
}
