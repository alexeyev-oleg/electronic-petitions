import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/design_tokens.dart';

/// What the "+" button can create, with the screen each entry opens.
enum CreateKind {
  petition('/petitions/create', Icons.how_to_vote_outlined),
  complaint('/complaints/create', Icons.report_problem_outlined),
  violation('/enforcement/create', Icons.local_police_outlined);

  const CreateKind(this.route, this.icon);

  final String route;
  final IconData icon;
}

/// Sheet with the three things a resident can create. Each entry opens the
/// existing creation screen; those screens decide what an unverified user sees.
Future<void> showCreateSheet(BuildContext context) {
  final router = GoRouter.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => CreateSheet(
      onSelected: (kind) {
        Navigator.of(sheetContext).pop();
        router.push(kind.route);
      },
    ),
  );
}

class CreateSheet extends StatelessWidget {
  const CreateSheet({super.key, required this.onSelected});

  final ValueChanged<CreateKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = {
      CreateKind.petition: (
        l10n.createSheetPetition,
        l10n.createSheetPetitionHint,
      ),
      CreateKind.complaint: (
        l10n.createSheetComplaint,
        l10n.createSheetComplaintHint,
      ),
      CreateKind.violation: (
        l10n.createSheetViolation,
        l10n.createSheetViolationHint,
      ),
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          DsSpacing.md,
          0,
          DsSpacing.md,
          DsSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.createSheetTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: DsSpacing.sm),
            for (final entry in entries.entries)
              ListTile(
                minTileHeight: DsSize.touchApp,
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: DsSize.touchApp,
                  height: DsSize.touchApp,
                  decoration: BoxDecoration(
                    color: DsColors.brandTint,
                    borderRadius: BorderRadius.circular(DsRadius.md),
                  ),
                  child: Icon(entry.key.icon, color: DsColors.brand),
                ),
                title: Text(entry.value.$1),
                subtitle: Text(entry.value.$2),
                onTap: () => onSelected(entry.key),
              ),
          ],
        ),
      ),
    );
  }
}
