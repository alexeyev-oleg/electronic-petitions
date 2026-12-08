import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../petitions/application/petition.dart';
import '../../../petitions/application/petitions_controller.dart';

/// "Recommended for you": a horizontal strip of the most signed published
/// initiatives (see [recommendPetitions]) with a link to the whole list.
class RecommendedStrip extends ConsumerWidget {
  const RecommendedStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final petitions = recommendPetitions(
      ref.watch(petitionsControllerProvider).petitions,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.homeRecommended,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.go('/petitions'),
              child: Text(l10n.homeSeeAll),
            ),
          ],
        ),
        const SizedBox(height: DsSpacing.xs),
        if (petitions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DsSpacing.sm),
            child: Text(
              l10n.homeNoRecommended,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final petition in petitions)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: DsSpacing.sm,
                      ),
                      child: RecommendedCard(petition: petition),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class RecommendedCard extends StatelessWidget {
  const RecommendedCard({super.key, required this.petition});

  final Petition petition;

  static const width = 260.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final goal = petition.signatureGoal;
    final share = goal <= 0 ? 0.0 : petition.signatureCount / goal;
    final category = l10n.localizedCategory(petition.category);

    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/petitions/${petition.id}'),
          child: Padding(
            padding: const EdgeInsets.all(DsSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(DsRadius.md),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _Cover(path: petition.coverImage),
                        if (category.isNotEmpty)
                          PositionedDirectional(
                            top: DsSpacing.xs,
                            start: DsSpacing.xs,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: DsColors.surface,
                                borderRadius: BorderRadius.circular(
                                  DsRadius.pill,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: DsSpacing.xs,
                                  vertical: DsSpacing.xxs,
                                ),
                                child: Text(
                                  category,
                                  style: DsText.caption.copyWith(
                                    color: DsColors.text,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: DsSpacing.xs),
                Text(
                  petition.title.of(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                const SizedBox(height: DsSpacing.xs),
                Text(
                  l10n.signaturesOfGoal(petition.signatureCount, goal),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: DsSpacing.xxs),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(DsRadius.pill),
                        child: LinearProgressIndicator(
                          value: share.clamp(0.0, 1.0),
                          minHeight: DsSize.progressHeight,
                          color: DsColors.brand,
                          backgroundColor: DsColors.border,
                        ),
                      ),
                    ),
                    const SizedBox(width: DsSpacing.xs),
                    Text(
                      '${(share * 100).round()}%',
                      style: DsText.caption.copyWith(color: DsColors.text),
                    ),
                  ],
                ),
                const SizedBox(height: DsSpacing.xxs),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cover from the mock media folder; a neutral block when there is none.
class _Cover extends StatelessWidget {
  const _Cover({required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: DsColors.brandTint,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 32,
          color: DsColors.textSecondary,
        ),
      ),
    );
    if (path == null) {
      return placeholder;
    }
    return Image.asset(
      'assets/mock/$path',
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}
