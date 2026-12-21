import 'package:material_ui/material_ui.dart';

import '../../app/theme/design_tokens.dart';

/// Glyph on a brandTint plate: the one icon style for tiles and rows. Colour is
/// reserved for statuses, so every glyph is brand on brandTint (3.28:1) and the
/// glyphs differ by shape only.
class AppGlyphBadge extends StatelessWidget {
  const AppGlyphBadge({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: DsSize.touchApp,
      height: DsSize.touchApp,
      decoration: BoxDecoration(
        color: DsColors.brandTint,
        borderRadius: BorderRadius.circular(DsRadius.md),
      ),
      child: Icon(icon, color: DsColors.brand),
    );
  }
}
