import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

/// Reading direction of text a person typed, judged by its content.
/// Returns null when the text has no letters to judge by (digits, symbols,
/// empty): such text follows the interface.
TextDirection? userTextDirection(String text) {
  final direction = intl.Bidi.estimateDirectionOfText(text);
  if (direction == intl.TextDirection.RTL) {
    return TextDirection.rtl;
  }
  if (direction == intl.TextDirection.LTR) {
    return TextDirection.ltr;
  }
  return null;
}

/// Alignment of user text: always to the start of the interface, whatever the
/// direction of the text itself.
TextAlign userTextAlign(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? TextAlign.right
    : TextAlign.left;

/// Text that a resident or the municipality wrote (title, description, address,
/// answer, rejection reason, moderator comment). It is laid out in the
/// direction of its own content, so an English sentence stays left to right
/// inside a Hebrew interface and the full stop stays at the end. The block as a
/// whole keeps the start of the interface.
class UserText extends StatelessWidget {
  const UserText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
        textDirection: userTextDirection(text),
        textAlign: userTextAlign(context),
      ),
    );
  }
}
