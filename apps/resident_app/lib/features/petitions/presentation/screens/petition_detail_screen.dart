import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_info_banner.dart';
import '../../../../core/widgets/app_petition_attachment_gallery.dart';
import '../../../../core/widgets/app_sensitive_action_sheet.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/petition_qr_sheet.dart';
import '../../../../core/widgets/petition_share_sheet.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/petitions_controller.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/date_format.dart';

class PetitionDetailScreen extends ConsumerWidget {
  const PetitionDetailScreen({
    super.key,
    required this.petitionId,
  });

  final String petitionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.watch(petitionsControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final user = auth.currentUser;
    final petition = controller.findById(petitionId);

    if (petition == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.petitions)),
        body: Center(child: Text(l10n.petitionNotFound)),
      );
    }

    final canSign =
        user?.canSignPetitions == true && !petition.signedByCurrentUser;
    final progress = petition.signatureProgress;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.petitionDetail),
        actions: [
          IconButton(
            tooltip: l10n.sharePetitionTitle,
            onPressed: () => PetitionShareSheet.show(
              context,
              petitionId: petition.id,
              title: petition.title.of(context),
            ),
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: l10n.petitionQrTitle,
            onPressed: () => PetitionQrSheet.show(
              context,
              petitionId: petition.id,
              title: petition.title.of(context),
            ),
            icon: const Icon(Icons.qr_code_2_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            petition.title.of(context),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppStatusChip(status: petition.status),
          ),
          if (petition.submittedAt != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.submittedOn(
                formatShortDate(
                  petition.submittedAt!,
                  Localizations.localeOf(context).languageCode,
                ),
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (petition.signedByCurrentUser) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Chip(
                avatar: const Icon(Icons.check_circle_outline, size: 18),
                label: Text(l10n.petitionSignedLabel),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(petition.summary.of(context)),
          if (petition.attachments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            AppPetitionAttachmentGallery(attachments: petition.attachments),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            '${l10n.signatureCountLabel}: ${ltrIsolate('${petition.signatureCount} / ${petition.signatureGoal}')}',
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(DsRadius.pill),
            // Track, fill and height come from the progress theme (8 high).
            child: LinearProgressIndicator(value: progress),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${(progress * 100).round()}%',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (user != null && !user.canSignPetitions) ...[
            const SizedBox(height: AppSpacing.md),
            AppInfoBanner(message: l10n.kycRequiredBanner),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: () => context.push('/auth/kyc'),
              child: Text(l10n.startKycAction),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => PetitionShareSheet.show(
                    context,
                    petitionId: petition.id,
                    title: petition.title.of(context),
                  ),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l10n.sharePetitionAction),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => PetitionQrSheet.show(
                    context,
                    petitionId: petition.id,
                    title: petition.title.of(context),
                  ),
                  icon: const Icon(Icons.qr_code_2_outlined),
                  label: Text(l10n.showPetitionQrAction),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            button: true,
            label: canSign ? l10n.signPetitionAction : l10n.betaSignaturePlaceholder,
            enabled: canSign,
            child: FilledButton(
              onPressed: canSign
                  ? () => _signPetition(context, ref, petitionId)
                  : null,
              child: Text(
                petition.signedByCurrentUser
                    ? l10n.petitionSignedLabel
                    : canSign
                        ? l10n.signPetitionAction
                        : l10n.betaSignaturePlaceholder,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signPetition(
    BuildContext context,
    WidgetRef ref,
    String petitionId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppSensitiveActionSheet.show(
      context,
      ref: ref,
      title: l10n.sensitiveActionTitle,
      message: l10n.sensitiveActionMessage,
    );
    if (!confirmed || !context.mounted) return;

    final updated = await ref
        .read(petitionsControllerProvider)
        .signPetition(petitionId);
    if (!context.mounted) return;

    if (updated == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.loadErrorMessage)),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.petitionSignedNotice)),
    );
  }
}
