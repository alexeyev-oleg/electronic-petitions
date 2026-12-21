import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/user_text.dart';
import '../../application/petition.dart';
import '../../application/petition_timeline.dart';
import '../../application/petitions_controller.dart';
import '../widgets/petition_notice_block.dart';
import '../../../../core/widgets/screen_title.dart';

/// "Initiative status": a vertical five-step scale and, under it, what the
/// current step means in plain words.
class PetitionStatusScreen extends ConsumerWidget {
  const PetitionStatusScreen({super.key, required this.petitionId});

  final String petitionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final petition = ref
        .watch(petitionsControllerProvider)
        .findById(petitionId);

    if (petition == null) {
      return Scaffold(
        appBar: AppBar(title: ScreenTitle(l10n.petitionStatusTitle)),
        body: Center(child: Text(l10n.petitionNotFound)),
      );
    }

    final locale = Localizations.localeOf(context).languageCode;
    final submitted = petition.submittedAt;
    final steps = buildTimeline(petition);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.petitionStatusTitle)),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          UserText(petition.title.of(context), style: textTheme.headlineSmall),
          const SizedBox(height: DsSpacing.xs),
          Text(
            [
              if (petition.number != null)
                l10n.petitionNumber(petition.number!),
              if (submitted != null)
                petition.isDraft
                    ? l10n.draftCreatedOn(formatShortDate(submitted, locale))
                    : l10n.submittedOn(formatShortDate(submitted, locale)),
            ].join(' · '),
            style: textTheme.bodyMedium?.copyWith(
              color: DsColors.textSecondary,
            ),
          ),
          const SizedBox(height: DsSpacing.lg),
          for (var i = 0; i < steps.length; i++)
            _StepRow(
              step: steps[i],
              next: i + 1 < steps.length ? steps[i + 1] : null,
            ),
          const SizedBox(height: DsSpacing.md),
          _CurrentStepBlock(petition: petition),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.next});

  final PetitionStep step;
  final PetitionStep? next;

  static const _circle = 32.0;

  String _label(AppLocalizations l10n) {
    switch (step.state) {
      case PetitionStepState.implemented:
        return l10n.statusImplemented;
      case PetitionStepState.rejected:
        return l10n.statusRejected;
      default:
        break;
    }
    switch (step.kind) {
      case PetitionStepKind.submit:
        return l10n.stepSubmit;
      case PetitionStepKind.moderation:
        return l10n.stepModeration;
      case PetitionStepKind.collect:
        return l10n.stepCollect;
      case PetitionStepKind.review:
        return l10n.stepReview;
      case PetitionStepKind.answer:
        return l10n.stepAnswer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final label = _label(l10n);
    final date = step.date == null ? null : formatShortDate(step.date!, locale);

    final Color? fill;
    switch (step.state) {
      case PetitionStepState.implemented:
        fill = DsStatus.success.fg;
      case PetitionStepState.rejected:
        fill = DsStatus.danger.fg;
      case PetitionStepState.upcoming:
        fill = null;
      default:
        fill = DsColors.action;
    }
    final upcoming = step.state == PetitionStepState.upcoming;
    final bold = step.state != PetitionStepState.done && !upcoming;
    final labelColor = step.state == PetitionStepState.implemented
        ? DsStatus.success.fg
        : step.state == PetitionStepState.rejected
        ? DsStatus.danger.fg
        : upcoming
        ? DsColors.textSecondary
        : DsColors.text;
    // The line below leads on only when this step is passed and the next one
    // was reached; after a rejection on moderation it is grey.
    final lineOn =
        step.isPassed &&
        step.state != PetitionStepState.rejected &&
        next != null &&
        next!.state != PetitionStepState.upcoming;
    final isLast = next == null;

    final state = switch (step.state) {
      PetitionStepState.done ||
      PetitionStepState.implemented ||
      PetitionStepState.rejected => l10n.stepDone,
      PetitionStepState.current => l10n.stepCurrent,
      PetitionStepState.upcoming => l10n.stepFuture,
    };
    final semantic = [
      l10n.stepOf(step.number, PetitionStepKind.values.length),
      label,
      if (date != null) '$state ${ltrIsolate(date)}' else state,
    ].join(', ');

    return Semantics(
      container: true,
      label: semantic,
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: _circle,
              child: Column(
                children: [
                  Container(
                    width: _circle,
                    height: _circle,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fill,
                      shape: BoxShape.circle,
                      border: upcoming
                          ? Border.all(
                              color: DsColors.textSecondary,
                              width: 1.5,
                            )
                          : null,
                    ),
                    child: Text(
                      '${step.number}',
                      style: DsText.label.copyWith(
                        color: upcoming
                            ? DsColors.textSecondary
                            : DsColors.onAction,
                      ),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: lineOn ? DsColors.action : DsColors.border,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: DsSpacing.sm),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  top: DsSpacing.xxs,
                  bottom: isLast ? 0 : DsSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style:
                          (bold
                                  ? Theme.of(context).textTheme.titleSmall
                                  : Theme.of(context).textTheme.bodyLarge)
                              ?.copyWith(color: labelColor),
                    ),
                    if (date != null)
                      Text(
                        ltrIsolate(date),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: DsColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (step.state == PetitionStepState.done)
              const Padding(
                padding: EdgeInsets.only(top: DsSpacing.xs),
                child: Icon(
                  Icons.check_circle,
                  size: 22,
                  color: DsColors.action,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What the current step means, in the colour of the status meaning.
class _CurrentStepBlock extends StatelessWidget {
  const _CurrentStepBlock({required this.petition});

  final Petition petition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (String title, String body) = switch (petition.status) {
      'draft' => (l10n.statusTextDraftTitle, l10n.statusTextDraftBody),
      'published' => (
        l10n.statusTextPublishedTitle,
        l10n.statusTextPublishedBody,
      ),
      'municipal_review' => (
        l10n.statusTextMunicipalTitle,
        l10n.statusTextMunicipalBody,
      ),
      'implemented' => (
        l10n.statusTextImplementedTitle,
        l10n.statusTextImplementedBody,
      ),
      'rejected' => (l10n.statusTextRejectedTitle, l10n.statusTextRejectedBody),
      _ => (l10n.statusTextModerationTitle, l10n.statusTextModerationBody),
    };
    return PetitionNoticeBlock(
      colors: DsStatus.colorsOf(petition.status),
      title: title,
      message: body,
    );
  }
}
