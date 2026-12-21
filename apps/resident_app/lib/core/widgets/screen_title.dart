import 'package:material_ui/material_ui.dart';

/// Title of a screen in the app bar. A long title wraps onto a second line
/// and is never cut with an ellipsis; the text itself is not shortened.
///
/// The line height is 1.15: two lines of the app bar font are then about 51 dp
/// high and sit inside the 56 dp bar with room to spare (with the font's own
/// line height they were 60 dp and touched the edges of the bar).
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  static const _lineHeight = 1.15;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(height: _lineHeight),
      maxLines: 2,
      softWrap: true,
      overflow: TextOverflow.visible,
    );
  }
}
