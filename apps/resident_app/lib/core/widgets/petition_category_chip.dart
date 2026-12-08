import 'package:flutter/material.dart';

import '../../app/theme/design_tokens.dart';

/// Category label on a solid light background, laid over a cover image.
class PetitionCategoryChip extends StatelessWidget {
  const PetitionCategoryChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DsColors.surface,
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
