import 'package:flutter/material.dart';

import '../../app/theme/design_tokens.dart';
import '../../app/theme/app_spacing.dart';

class AppFeatureTile extends StatelessWidget {
  const AppFeatureTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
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
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: DsColors.brandTint,
                    borderRadius: BorderRadius.circular(DsRadius.md),
                  ),
                  // One colour for every tile: colour is reserved for statuses,
                  // tiles differ by the shape of the glyph (brand on brandTint 3.28:1).
                  child: Icon(icon, color: DsColors.brand),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                  color: DsColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
