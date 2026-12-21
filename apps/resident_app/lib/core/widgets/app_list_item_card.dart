import 'package:material_ui/material_ui.dart';

import 'app_status_chip.dart';
import '../../app/theme/design_tokens.dart';
import 'user_text.dart';

class AppListItemCard extends StatelessWidget {
  const AppListItemCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      hint: subtitle,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(DsRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DsSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserText(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: DsSpacing.xs),
                UserText(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: DsSpacing.sm),
                AppStatusChip(status: status),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
