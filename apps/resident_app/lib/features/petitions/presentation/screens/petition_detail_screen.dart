import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_info_banner.dart';
import '../../../../core/widgets/app_petition_attachment_gallery.dart';
import '../../../../core/widgets/app_sensitive_action_sheet.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/petition_category_chip.dart';
import '../../../../core/widgets/petition_cover_image.dart';
import '../../../../core/widgets/petition_share_sheet.dart';
import '../../../../core/widgets/user_text.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/petition.dart';
import '../../application/petition_action.dart';
import '../../application/petition_timeline.dart';
import '../../application/petitions_controller.dart';
import '../widgets/petition_notice_block.dart';
import '../../../../core/widgets/screen_title.dart';

class PetitionDetailScreen extends ConsumerWidget {
  const PetitionDetailScreen({super.key, required this.petitionId});

  final String petitionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.watch(petitionsControllerProvider);
    final user = ref.watch(authControllerProvider).currentUser;
    final petition = controller.findById(petitionId);

    if (petition == null) {
      return Scaffold(
        appBar: AppBar(title: ScreenTitle(l10n.petitions)),
        body: Center(child: Text(l10n.petitionNotFound)),
      );
    }

    final action = resolvePetitionAction(petition, user);
    final category = l10n.localizedCategory(petition.category);
    final cover = petition.coverImage;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    final submitted = petition.submittedAt;
    final district = petition.district?.of(context) ?? '';

    // The cover is already shown at the top: do not repeat it as an attachment.
    final coverName = cover?.split('/').last;
    final extraAttachments = petition.attachments
        .where((a) => coverName == null || a.path.split('/').last != coverName)
        .toList();

    void share() => PetitionShareSheet.show(
      context,
      petitionId: petition.id,
      title: petition.title.of(context),
    );

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l10n.sharePetitionTitle,
            onPressed: share,
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: DsSpacing.lg),
        children: [
          if (cover != null)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PetitionCoverImage(path: cover),
                  if (category.isNotEmpty)
                    PositionedDirectional(
                      top: DsSpacing.sm,
                      start: DsSpacing.md,
                      child: PetitionCategoryChip(label: category),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(DsSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (cover == null && category.isNotEmpty) ...[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: DsColors.brandTint,
                        borderRadius: BorderRadius.circular(DsRadius.pill),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DsSpacing.xs,
                          vertical: DsSpacing.xxs,
                        ),
                        child: Text(
                          category,
                          style: DsText.caption.copyWith(color: DsColors.text),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: DsSpacing.sm),
                ],
                Semantics(
                  header: true,
                  child: UserText(
                    petition.title.of(context),
                    style: textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: DsSpacing.xs),
                Wrap(
                  spacing: DsSpacing.sm,
                  runSpacing: DsSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (petition.number != null || submitted != null)
                      Text(
                        [
                          if (petition.number != null)
                            l10n.petitionNumber(petition.number!),
                          if (submitted != null)
                            petition.isDraft
                                ? l10n.draftCreatedOn(
                                    formatShortDate(submitted, locale),
                                  )
                                : l10n.submittedOn(
                                    formatShortDate(submitted, locale),
                                  ),
                        ].join(' · '),
                        style: textTheme.bodyMedium?.copyWith(
                          color: DsColors.textSecondary,
                        ),
                      ),
                    AppStatusChip(status: petition.status),
                  ],
                ),
                if (district.isNotEmpty) ...[
                  const SizedBox(height: DsSpacing.xs),
                  Row(
                    children: [
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: DsColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: DsSpacing.xxs),
                      Expanded(
                        child: Text(district, style: textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: DsSpacing.md),
                UserText(petition.summary.of(context)),
                const SizedBox(height: DsSpacing.md),
                if (hadSignatureCollection(petition))
                  _SignaturesCard(petition: petition)
                else
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _StatusLink(petition: petition),
                  ),
                const SizedBox(height: DsSpacing.md),
                _ActionBlock(petition: petition, action: action),
                if (petition.officialResponse != null &&
                    petition.status != 'implemented') ...[
                  const SizedBox(height: DsSpacing.sm),
                  PetitionNoticeBlock(
                    colors: DsStatus.success,
                    icon: Icons.account_balance_outlined,
                    title: l10n.petitionOfficialResponseTitle,
                    message: petition.officialResponse!.of(context),
                  ),
                ],
                if (petition.isOwnedByCurrentUser &&
                    petition.moderationNote != null) ...[
                  const SizedBox(height: DsSpacing.sm),
                  PetitionNoticeBlock(
                    colors: DsStatus.review,
                    icon: Icons.rate_review_outlined,
                    title: l10n.petitionModeratorNoteTitle,
                    message: petition.moderationNote!.of(context),
                  ),
                ],
                const SizedBox(height: DsSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: share,
                    icon: const Icon(Icons.share_outlined),
                    label: Text(l10n.sharePetitionAction),
                  ),
                ),
                if (extraAttachments.isNotEmpty) ...[
                  const SizedBox(height: DsSpacing.md),
                  AppPetitionAttachmentGallery(attachments: extraAttachments),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "128 of 500 signatures", percent, bar; for a published initiative also the
/// days left; a link to the status screen.
class _SignaturesCard extends ConsumerWidget {
  const _SignaturesCard({required this.petition});

  final Petition petition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progress = petition.signatureProgress;
    final end = petition.collectUntil;
    String? timeLeft;
    if (petition.status == 'published' && end != null) {
      final days = daysUntil(end, ref.watch(clockProvider)());
      timeLeft = days < 0
          ? l10n.collectionEnded
          : days == 0
          ? l10n.lastDayToSign
          : l10n.daysLeft(days);
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.signaturesOfGoal(
                      petition.signatureCount,
                      petition.signatureGoal,
                    ),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: DsSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(DsRadius.pill),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: DsSize.progressHeight,
                color: DsColors.brand,
                backgroundColor: DsColors.border,
              ),
            ),
            const SizedBox(height: DsSpacing.xs),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: DsSpacing.md,
                alignment: timeLeft == null
                    ? WrapAlignment.end
                    : WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (timeLeft != null)
                    Text(
                      timeLeft,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  _StatusLink(petition: petition),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The single main thing for the current state of the initiative.
class _ActionBlock extends ConsumerWidget {
  const _ActionBlock({required this.petition, required this.action});

  final Petition petition;
  final PetitionAction action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case PetitionAction.support:
        return FilledButton(
          onPressed: () => _sign(context, ref),
          child: Text(l10n.petitionSupportAction),
        );
      case PetitionAction.supported:
        return PetitionNoticeBlock(
          colors: DsStatus.success,
          icon: Icons.check_circle_outline,
          message: l10n.petitionSupportedLabel,
        );
      case PetitionAction.needEmail:
        return AppInfoBanner(
          message: l10n.emailVerificationPending,
          icon: Icons.mark_email_unread_outlined,
        );
      case PetitionAction.needPhone:
        return _NeedCheck(
          message: l10n.petitionNeedPhone,
          buttonLabel: l10n.verifyPhoneAction,
          route: '/auth/verify-phone',
        );
      case PetitionAction.needKyc:
        return _NeedCheck(
          message: l10n.petitionNeedKyc,
          buttonLabel: l10n.startKycAction,
          route: '/auth/kyc',
        );
      case PetitionAction.moderationNote:
        return PetitionNoticeBlock(
          colors: DsStatus.review,
          icon: Icons.hourglass_empty,
          message: l10n.petitionOnModeration,
        );
      case PetitionAction.draftNote:
        return PetitionNoticeBlock(
          colors: DsStatus.neutral,
          icon: Icons.edit_note_outlined,
          message: l10n.petitionDraftNote,
        );
      case PetitionAction.municipalNote:
        return PetitionNoticeBlock(
          colors: DsStatus.review,
          icon: Icons.account_balance_outlined,
          message: l10n.petitionMunicipalNote,
        );
      case PetitionAction.none:
        if (petition.status == 'implemented' &&
            petition.officialResponse != null) {
          return PetitionNoticeBlock(
            colors: DsStatus.success,
            icon: Icons.account_balance_outlined,
            title: l10n.petitionOfficialResponseTitle,
            message: petition.officialResponse!.of(context),
          );
        }
        if (petition.status == 'rejected' && petition.rejectionReason != null) {
          return PetitionNoticeBlock(
            colors: DsStatus.danger,
            icon: Icons.block_outlined,
            title: l10n.petitionRejectionTitle,
            message: petition.rejectionReason!.of(context),
          );
        }
        return const SizedBox.shrink();
    }
  }

  Future<void> _sign(BuildContext context, WidgetRef ref) async {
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
        .signPetition(petition.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated == null ? l10n.loadErrorMessage : l10n.petitionSignedNotice,
        ),
      ),
    );
  }
}

/// One block: why signing is not open yet, and the button of the next check.
class _NeedCheck extends StatelessWidget {
  const _NeedCheck({
    required this.message,
    required this.buttonLabel,
    required this.route,
  });

  final String message;
  final String buttonLabel;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppInfoBanner(message: message, icon: Icons.verified_user_outlined),
        const SizedBox(height: DsSpacing.sm),
        FilledButton(
          onPressed: () => context.push(route),
          child: Text(buttonLabel),
        ),
      ],
    );
  }
}

/// "More about the status ›", aligned to the start edge; the tap area stays
/// at least 48 dp high while the text keeps no extra horizontal padding.
class _StatusLink extends StatelessWidget {
  const _StatusLink({required this.petition});

  final Petition petition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextButton(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
        alignment: AlignmentDirectional.centerStart,
      ),
      onPressed: () => context.push('/petitions/${petition.id}/status'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(l10n.statusDetailsLink)),
          const Icon(Icons.chevron_right, size: 20),
        ],
      ),
    );
  }
}
