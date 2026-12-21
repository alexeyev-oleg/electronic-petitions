import 'package:material_ui/material_ui.dart';

import '../../app/theme/design_tokens.dart';

/// Category label on a solid light background, laid over a cover image.
class PetitionCategoryChip extends StatelessWidget {
  const PetitionCategoryChip({
    super.key,
    required this.label,
    this.background = DsColors.surface,
  });

  final String label;

  /// Solid white over a cover; a tint where there is no picture behind it.
  final Color background;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(DsRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DsSpacing.xs,
          vertical: DsSpacing.xxs,
        ),
        child: Text(
          label,
          style: DsText.caption.copyWith(color: DsColors.text),
        ),
      ),
    );
  }
}
