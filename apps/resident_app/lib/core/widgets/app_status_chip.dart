import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/design_tokens.dart';

/// Status chip: dark text on a light tint plus a decorative dot, by status meaning
/// (docs/design/style.md, Statuses). The label always carries the meaning.
class AppStatusChip extends StatelessWidget {
  const AppStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = DsStatus.colorsOf(status);
    final label = AppLocalizations.of(context).localizedStatus(status);

    return Chip(
      avatar: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(color: colors.dot, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 8),
        ),
      ),
      label: Text(label),
      labelStyle: DsText.label.copyWith(color: colors.fg),
      backgroundColor: colors.bg,
      side: BorderSide.none,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}
