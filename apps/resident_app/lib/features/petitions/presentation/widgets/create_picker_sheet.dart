import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/design_tokens.dart';

class PickerOption<T> {
  const PickerOption(this.value, this.label);

  final T value;
  final String label;
}

/// Bottom sheet with a single-choice list; returns the picked value or null.
Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required List<PickerOption<T>> options,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                DsSpacing.md,
                0,
                DsSpacing.md,
                DsSpacing.xs,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: DsText.cardTitle.copyWith(color: DsColors.text),
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final option in options)
                    ListTile(
                      minTileHeight: DsSize.touchApp,
                      title: Text(
                        option.label,
                        style: DsText.body.copyWith(
                          color: option.value == selected
                              ? DsColors.action
                              : DsColors.text,
                        ),
                      ),
                      selected: option.value == selected,
                      selectedColor: DsColors.action,
                      trailing: option.value == selected
                          ? const Icon(Icons.check, color: DsColors.action)
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(option.value),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
