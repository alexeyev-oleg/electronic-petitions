import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/petition_category_chip.dart';
import '../../../../core/widgets/petition_cover_image.dart';
import '../../../../core/widgets/user_text.dart';
import '../../application/petition_form_data.dart';

/// Step 4 of the wizard: everything entered, as a mini-card. Each block has its
/// own "Edit" that leads back to the step where it was filled in.
class PetitionReviewCard extends StatelessWidget {
  const PetitionReviewCard({
    super.key,
    required this.data,
    required this.onEdit,
  });

  final PetitionFormData data;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cover = data.coverImage;
    final category = data.category == null
        ? ''
        : l10n.localizedCategory(data.category);
    final address = data.address.trim();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: DsColors.surface,
        borderRadius: BorderRadius.circular(DsRadius.lg),
        border: Border.all(color: DsColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DsRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (cover != null)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: PetitionCoverImage(path: cover),
              ),
            _Block(
              onEdit: () => onEdit(0),
              editLabel: '${l10n.wizEdit}, ${l10n.wizStep1}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category.isNotEmpty) ...[
                    PetitionCategoryChip(
                      label: category,
                      background: DsColors.brandTint,
                    ),
                    const SizedBox(height: DsSpacing.xs),
                  ],
                  UserText(data.title.trim(), style: DsText.cardTitle),
                  const SizedBox(height: DsSpacing.xs),
                  UserText(data.summary.trim(), style: DsText.body),
                ],
              ),
            ),
            const Divider(height: 1),
            _Block(
              onEdit: () => onEdit(1),
              editLabel: '${l10n.wizEdit}, ${l10n.wizStep2}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.district?.of(context) ?? '', style: DsText.label),
                  const SizedBox(height: DsSpacing.xxs),
                  UserText(
                    address.isEmpty ? l10n.wizNoAddress : address,
                    style: DsText.bodySmall.copyWith(
                      color: DsColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _Block(
              onEdit: () => onEdit(2),
              editLabel: '${l10n.wizEdit}, ${l10n.wizStep3}',
              child: data.attachments.isEmpty
                  ? Text(
                      l10n.wizNoFiles,
                      style: DsText.bodySmall.copyWith(
                        color: DsColors.textSecondary,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final item in data.attachments)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: DsSpacing.xxs,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  item.isPhoto
                                      ? Icons.image_outlined
                                      : Icons.attach_file,
                                  size: 20,
                                  color: DsColors.textSecondary,
                                ),
                                const SizedBox(width: DsSpacing.xs),
                                Expanded(
                                  child: Text(
                                    item.displayName.of(context),
                                    style: DsText.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.child,
    required this.onEdit,
    required this.editLabel,
  });

  final Widget child;
  final VoidCallback onEdit;
  final String editLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        DsSpacing.md,
        DsSpacing.sm,
        DsSpacing.xs,
        DsSpacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: DsSpacing.xs),
              child: child,
            ),
          ),
          Semantics(
            label: editLabel,
            button: true,
            excludeSemantics: true,
            onTap: onEdit,
            child: TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(
                minimumSize: const Size(DsSize.touchApp, DsSize.touchApp),
                foregroundColor: DsColors.link,
              ),
              child: Text(l10n.wizEdit),
            ),
          ),
        ],
      ),
    );
  }
}
