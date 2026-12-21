import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/design_tokens.dart';

/// Cover of an initiative: a demo picture from `assets/mock/` (relative path)
/// or a photo the resident picked (absolute file path).
class PetitionCoverImage extends StatelessWidget {
  const PetitionCoverImage({super.key, required this.path, this.placeholder});

  final String path;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final fallback = placeholder ?? const ColoredBox(color: DsColors.brandTint);
    Widget errorBuilder(BuildContext _, Object __, StackTrace? ___) => fallback;
    if (path.startsWith('/')) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: errorBuilder,
      );
    }
    return Image.asset(
      path.startsWith('assets/') ? path : 'assets/mock/$path',
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: errorBuilder,
    );
  }
}
