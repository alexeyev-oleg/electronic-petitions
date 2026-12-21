import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/user_text.dart';

/// A block in the colour of a status meaning: a short title and a text.
/// Used for the municipality answer (success), the rejection reason (danger)
/// and the plain notes of the initiative card.
class PetitionNoticeBlock extends StatelessWidget {
  const PetitionNoticeBlock({
    super.key,
    required this.colors,
    required this.message,
    this.title,
    this.icon,
  });

  final DsStatusColors colors;
  final String? title;
  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(DsRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              ExcludeSemantics(child: Icon(icon, size: 20, color: colors.fg)),
              const SizedBox(width: DsSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: DsText.label.copyWith(color: colors.fg),
                    ),
                    const SizedBox(height: DsSpacing.xxs),
                  ],
                  UserText(
                    message,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: colors.fg),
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
