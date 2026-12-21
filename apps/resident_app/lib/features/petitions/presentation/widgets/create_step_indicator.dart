import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';

/// Row of numbered circles of the creation wizard: the current one filled, passed
/// ones with a check, the rest outlined. A circle up to [maxReached] is tappable.
/// The row follows the reading direction (right to left in he/ar).
class CreateStepIndicator extends StatelessWidget {
  const CreateStepIndicator({
    super.key,
    required this.current,
    required this.maxReached,
    required this.labels,
    required this.onSelect,
  });

  final int current;
  final int maxReached;
  final List<String> labels;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = labels.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpacing.md),
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 2,
                  color: i <= maxReached ? DsColors.action : DsColors.border,
                ),
              ),
            _StepCircle(
              index: i,
              current: current,
              passed: i < current,
              enabled: i <= maxReached,
              label: '${l10n.stepOf(i + 1, total)}, ${labels[i]}',
              onTap: () => onSelect(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.index,
    required this.current,
    required this.passed,
    required this.enabled,
    required this.label,
    required this.onTap,
  });

  final int index;
  final int current;
  final bool passed;
  final bool enabled;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCurrent = index == current;
    final filled = isCurrent || passed;
    final circle = Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? DsColors.action : DsColors.surface,
        border: Border.all(
          color: filled ? DsColors.action : DsColors.borderStrong,
          width: DsSize.borderWidth,
        ),
      ),
      child: passed
          ? const Icon(Icons.check, size: 18, color: DsColors.onAction)
          : Text(
              '${index + 1}',
              style: DsText.label.copyWith(
                color: isCurrent ? DsColors.onAction : DsColors.textSecondary,
              ),
            ),
    );
    return Semantics(
      button: enabled && !isCurrent,
      selected: isCurrent,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: InkResponse(
        onTap: enabled ? onTap : null,
        radius: DsSize.touchApp / 2,
        child: SizedBox(
          width: DsSize.touchApp,
          height: DsSize.touchApp,
          child: Center(child: circle),
        ),
      ),
    );
  }
}
