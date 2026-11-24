import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/design_tokens.dart';
import '../../app/theme/app_spacing.dart';
import '../constants/app_links.dart';

abstract final class PetitionQrSheet {
  static Future<void> show(
    BuildContext context, {
    required String petitionId,
    required String title,
  }) {
    final l10n = AppLocalizations.of(context);
    final link = AppLinks.publicInitiativeUrl(petitionId);

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.petitionQrTitle,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                        color: DsColors.textSecondary,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: DsColors.surface,
                    borderRadius: BorderRadius.circular(DsRadius.lg),
                    border: Border.all(color: DsColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: QrImageView(
                      data: link,
                      version: QrVersions.auto,
                      size: 220,
                      // The QR keeps a plain light background (scan reliability).
                      backgroundColor: DsColors.surface,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: DsColors.text,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: DsColors.text,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SelectableText(
                  link,
                  textAlign: TextAlign.center,
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: link));
                    if (!sheetContext.mounted) return;
                    ScaffoldMessenger.of(sheetContext).showSnackBar(
                      SnackBar(content: Text(l10n.petitionLinkCopied)),
                    );
                  },
                  icon: const Icon(Icons.copy_outlined),
                  label: Text(l10n.copyPetitionLink),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
