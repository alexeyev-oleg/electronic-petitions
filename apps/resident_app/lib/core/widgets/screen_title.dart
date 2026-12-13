import 'package:flutter/material.dart';

/// Title of a screen in the app bar. A long title wraps onto a second line
/// and is never cut with an ellipsis; the text itself is not shortened.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 2,
      softWrap: true,
      overflow: TextOverflow.visible,
    );
  }
}
