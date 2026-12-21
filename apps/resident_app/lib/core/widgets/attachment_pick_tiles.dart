import 'package:material_ui/material_ui.dart';

import '../../app/theme/design_tokens.dart';

/// One way to add an attachment: an icon over a label.
class AttachmentPickAction {
  const AttachmentPickAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// The attachment buttons of every create form: equal tiles, two in a row, an
/// odd last tile takes the whole row. When [enabled] is false all tiles look
/// disabled (grey fill, no outline).
class AttachmentPickTiles extends StatelessWidget {
  const AttachmentPickTiles({
    super.key,
    required this.actions,
    required this.enabled,
  });

  final List<AttachmentPickAction> actions;
  final bool enabled;

  /// Disabled buttons must look disabled: a grey fill, no outline.
  static final ButtonStyle buttonStyle =
      OutlinedButton.styleFrom(
        disabledBackgroundColor: DsColors.border,
        disabledForegroundColor: DsColors.textSecondary,
        padding: const EdgeInsets.symmetric(
          horizontal: DsSpacing.xs,
          vertical: DsSpacing.sm,
        ),
      ).copyWith(
        side: WidgetStateProperty.resolveWith<BorderSide?>(
          (states) =>
              states.contains(WidgetState.disabled) ? BorderSide.none : null,
        ),
      );

  Widget _tile(AttachmentPickAction action) {
    return OutlinedButton(
      onPressed: enabled ? action.onPressed : null,
      style: buttonStyle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(action.icon),
          const SizedBox(height: DsSpacing.xxs),
          Text(action.label, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < actions.length; row += 2) ...[
          if (row > 0) const SizedBox(height: DsSpacing.xs),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _tile(actions[row])),
                if (row + 1 < actions.length) ...[
                  const SizedBox(width: DsSpacing.xs),
                  Expanded(child: _tile(actions[row + 1])),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
