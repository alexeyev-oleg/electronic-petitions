import 'package:material_ui/material_ui.dart';

import '../../app/theme/design_tokens.dart';
import 'app_status_chip.dart';

class AppListItemCard extends StatelessWidget {
  const AppListItemCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onTap,
    this.trailing,
    this.footerAction,
  });

  final String title;
  final String subtitle;
  final String status;
  final VoidCallback onTap;
  final Widget? trailing;

  /// Link at the end of the status line (the "Route" link of a field visit).
  final Widget? footerAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(DsRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: DsSpacing.xs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: DsSpacing.sm),
                    if (footerAction == null)
                      AppStatusChip(status: status)
                    else
                      // Wrap, not Row: at 360 dp a long status and the link do not
                      // fit side by side, so the link goes to the next line.
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: DsSpacing.sm,
                        children: [
                          AppStatusChip(status: status),
                          footerAction!,
                        ],
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
