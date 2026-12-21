import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/petition_category_chip.dart';
import '../../../../core/widgets/petition_cover.dart';
import '../../../../core/widgets/user_text.dart';
import '../../application/petition.dart';
import '../../application/petition_timeline.dart';

/// A row of the initiatives list: a compact version of the "Recommended"
/// card of the home screen. The signature bar appears only where a collection
/// was open ([hadSignatureCollection]); a draft shows no signature numbers.
class PetitionListCard extends StatelessWidget {
  const PetitionListCard({
    super.key,
    required this.petition,
    required this.onTap,
  });

  final Petition petition;
  final VoidCallback onTap;

  static const thumbSize = 88.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = l10n.localizedCategory(petition.category);
    final showSignatures = hadSignatureCollection(petition);
    final goal = petition.signatureGoal;
    final share = goal <= 0 ? 0.0 : petition.signatureCount / goal;
    final title = petition.title.of(context);

    return Semantics(
      button: true,
      label: title,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DsSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (petition.coverImage != null) ...[
                  SizedBox(
                    width: thumbSize,
                    height: thumbSize,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(DsRadius.md),
                      child: PetitionCover(path: petition.coverImage),
                    ),
                  ),
                  const SizedBox(width: DsSpacing.sm),
                ],
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: DsSpacing.xxs,
                    ),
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
                        UserText(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        if (showSignatures) ...[
                          const SizedBox(height: DsSpacing.xs),
                          Text(
                            l10n.signaturesOfGoal(
                              petition.signatureCount,
                              goal,
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: DsSpacing.xxs),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(DsRadius.pill),
                            child: LinearProgressIndicator(
                              value: share.clamp(0.0, 1.0),
                              minHeight: DsSize.progressHeight,
                              color: DsColors.brand,
                              backgroundColor: DsColors.border,
                            ),
                          ),
                        ],
                        const SizedBox(height: DsSpacing.xs),
                        AppStatusChip(status: petition.status),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
