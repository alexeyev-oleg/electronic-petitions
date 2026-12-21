import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/screen_title.dart';
import '../../../../core/widgets/app_info_banner.dart';
import '../../../../core/widgets/app_inspector_action_sheet.dart';
import '../../../../core/widgets/report_photo.dart';
import '../../../../core/widgets/route_button.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../triage/application/inspector_triage_action.dart';
import '../../../triage/application/triage_controller.dart';
import '../../application/dispatch_controller.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/date_format.dart';

class DispatchTaskDetailScreen extends ConsumerStatefulWidget {
  const DispatchTaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<DispatchTaskDetailScreen> createState() =>
      _DispatchTaskDetailScreenState();
}

class _DispatchTaskDetailScreenState
    extends ConsumerState<DispatchTaskDetailScreen> {
  var _isApplying = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.watch(dispatchControllerProvider);
    ref.watch(triageControllerProvider);
    final report =
        ref.read(dispatchControllerProvider).findById(widget.taskId) ??
        ref.read(triageControllerProvider).findById(widget.taskId);

    if (report == null || !report.isDispatchQueueItem) {
      return Scaffold(
        appBar: AppBar(title: ScreenTitle(l10n.dispatchQueueTitle)),
        body: Center(child: Text(l10n.dispatchTaskNotFound)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.dispatchTaskDetail)),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          Text(
            report.title.of(context),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: DsSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppStatusChip(status: report.status),
          ),
          if (report.hasPhoto) ...[
            const SizedBox(height: DsSpacing.md),
            ReportPhotoBlock(
              assetPath: report.coverImage!,
              reportTitle: report.title.of(context),
            ),
          ],
          const SizedBox(height: DsSpacing.md),
          Text(report.description.of(context)),
          const SizedBox(height: DsSpacing.md),
          ReportAddressCard(
            address: report.locationLabel.of(context),
            coordinates: report.hasCoordinates
                ? ltrIsolate(
                    '${report.latitude!.toStringAsFixed(3)}, ${report.longitude!.toStringAsFixed(3)}',
                  )
                : null,
            latitude: report.latitude,
            longitude: report.longitude,
          ),
          const SizedBox(height: DsSpacing.sm),
          Text(
            '${l10n.trustLevelLabel}: ${l10n.trustValue(report.trustLabel)}',
          ),
          const SizedBox(height: DsSpacing.sm),
          Text(
            '${l10n.submittedAtLabel}: ${formatShortDate(report.submittedAt, Localizations.localeOf(context).languageCode)}',
          ),
          if (report.actionNote != null && report.actionNote!.isNotEmpty) ...[
            const SizedBox(height: DsSpacing.sm),
            Text('${l10n.actionNoteLabel}: ${report.actionNote!.of(context)}'),
          ],
          if (report.oversightNote != null &&
              report.oversightNote!.isNotEmpty) ...[
            const SizedBox(height: DsSpacing.sm),
            Text(
              '${l10n.oversightNoteLabel}: ${report.oversightNote!.of(context)}',
            ),
          ],
          if (report.geoMismatch) ...[
            const SizedBox(height: DsSpacing.md),
            AppInfoBanner(message: l10n.geoMismatchNotice),
          ],
          if (report.isClosed) ...[
            const SizedBox(height: DsSpacing.lg),
            AppInfoBanner(message: l10n.reportClosedNotice),
          ] else ...[
            const SizedBox(height: DsSpacing.lg),
            Text(
              l10n.dispatchActionsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: DsSpacing.sm),
            if (report.canStartFieldVisit) ...[
              FilledButton(
                onPressed: _isApplying
                    ? null
                    : () => _runAction(InspectorTriageAction.startFieldVisit),
                child: Text(l10n.startFieldVisitAction),
              ),
              const SizedBox(height: DsSpacing.sm),
            ],
            if (report.canValidateOutcome) ...[
              Text(
                l10n.validatedOutcomeTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: DsSpacing.sm),
              OutlinedButton(
                onPressed: _isApplying
                    ? null
                    : () => _runAction(InspectorTriageAction.validateWarning),
                child: Text(l10n.validateWarningAction),
              ),
              const SizedBox(height: DsSpacing.sm),
              OutlinedButton(
                onPressed: _isApplying
                    ? null
                    : () => _runAction(InspectorTriageAction.validateFine),
                child: Text(l10n.validateFineAction),
              ),
              const SizedBox(height: DsSpacing.sm),
              OutlinedButton(
                onPressed: _isApplying
                    ? null
                    : () => _runAction(InspectorTriageAction.validateNoAction),
                child: Text(l10n.validateNoActionAction),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _runAction(InspectorTriageAction action) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppInspectorActionSheet.show(
      context,
      title: l10n.sensitiveActionTitle,
      message: l10n.sensitiveActionMessage,
    );
    if (!confirmed || !mounted) {
      return;
    }

    setState(() => _isApplying = true);
    final updated = await ref
        .read(triageControllerProvider)
        .applyAction(reportId: widget.taskId, action: action);
    if (!mounted) {
      return;
    }
    setState(() => _isApplying = false);

    if (updated == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.actionFailedMessage)));
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.actionAppliedNotice)));
  }
}
