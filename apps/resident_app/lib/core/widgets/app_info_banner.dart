import 'package:flutter/material.dart';

import '../../app/theme/design_tokens.dart';
import '../../app/theme/app_spacing.dart';

class AppInfoBanner extends StatelessWidget {
  const AppInfoBanner({
    super.key,
    required this.message,
    this.icon = Icons.info_outline,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: DsColors.brandTint,
        borderRadius: BorderRadius.circular(DsRadius.md),
        border: Border.all(color: DsColors.brand),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: DsColors.brand, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: DsColors.text,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
