import 'package:material_ui/material_ui.dart';

import '../../app/theme/design_tokens.dart';

/// Cover from the mock media folder; a neutral block when there is none.
class PetitionCover extends StatelessWidget {
  const PetitionCover({super.key, required this.path});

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
