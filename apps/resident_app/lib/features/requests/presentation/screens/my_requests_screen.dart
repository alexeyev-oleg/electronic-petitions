import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_list_state_view.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/user_text.dart';
import '../../../complaints/application/complaints_controller.dart';
import '../../../enforcement/application/enforcement_controller.dart';
import '../../../petitions/application/petitions_controller.dart';
import '../../../shell/presentation/create_sheet.dart';
import '../../application/request_item.dart';
import '../../../../core/widgets/screen_title.dart';

/// The "My requests" tab: every initiative, complaint and violation report of
/// the resident in one list, newest change first, with filter chips.
class MyRequestsScreen extends ConsumerStatefulWidget {
  const MyRequestsScreen({super.key, this.initialFilter = RequestFilter.all});

  final RequestFilter initialFilter;

  @override
  ConsumerState<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends ConsumerState<MyRequestsScreen> {
  late RequestFilter _filter = widget.initialFilter;

  @override
  void didUpdateWidget(MyRequestsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A link (notification, redirect of an old route) asks for another filter.
    if (oldWidget.initialFilter != widget.initialFilter) {
      _filter = widget.initialFilter;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final petitions = ref.watch(petitionsControllerProvider);
    final complaints = ref.watch(complaintsControllerProvider);
    final reports = ref.watch(enforcementControllerProvider);
    final all = ref.watch(myRequestsProvider);
    final kinds = _filter.kinds;
    final items = [
      for (final item in all)
        if (kinds.isEmpty || kinds.contains(item.kind)) item,
    ];
    final empty = _emptyOf(context, _filter);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.myRequestsTitle)),
      body: Column(
        children: [
          SizedBox(
            height: DsSize.touchApp + DsSpacing.xs,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: DsSpacing.md,
                vertical: DsSpacing.xxs,
              ),
              children: [
                for (final filter in RequestFilter.chips)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: DsSpacing.xs,
                    ),
                    child: FilterChip(
                      label: Text(_filterLabel(l10n, filter)),
                      selected:
                          _filter == filter ||
                          (_filter == RequestFilter.reports &&
                              filter.kinds.length == 1 &&
                              RequestFilter.reports.kinds.containsAll(
                                filter.kinds,
                              )),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AppListStateView(
              isLoading:
                  petitions.isLoading ||
                  complaints.isLoading ||
                  reports.isLoading,
              hasLoadError:
                  petitions.hasLoadError ||
                  complaints.hasLoadError ||
                  reports.hasLoadError,
              isEmpty: items.isEmpty,
              emptyMessage: empty.message,
              emptyActionLabel: empty.actionLabel,
              onEmptyAction: () => empty.onAction(context),
              onRetry: () {
                ref.read(petitionsControllerProvider).load();
                ref.read(complaintsControllerProvider).load();
                ref.read(enforcementControllerProvider).load();
              },
              child: ListView.separated(
                padding: const EdgeInsets.all(DsSpacing.md),
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: DsSpacing.sm),
                itemBuilder: (context, index) => RequestCard(
                  item: items[index],
                  onTap: () => context.push(items[index].route),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _filterLabel(AppLocalizations l10n, RequestFilter filter) =>
      switch (filter) {
        RequestFilter.all => l10n.filterAll,
        RequestFilter.petitions => l10n.petitions,
        RequestFilter.complaints => l10n.complaints,
        RequestFilter.violations => l10n.requestsFilterViolations,
        // No chip of its own (both chips are selected); never asked for.
        RequestFilter.reports => l10n.complaints,
      };

  _Empty _emptyOf(BuildContext context, RequestFilter filter) {
    final l10n = AppLocalizations.of(context);
    return switch (filter) {
      RequestFilter.all => _Empty(
        l10n.requestsEmptyAll,
        l10n.tabCreate,
        (context) => showCreateSheet(context),
      ),
      RequestFilter.petitions => _Empty(
        l10n.noPetitionsYet,
        l10n.createPetition,
        (context) => context.push('/petitions/create'),
      ),
      RequestFilter.complaints => _Empty(
        l10n.emptyComplaints,
        l10n.createComplaint,
        (context) => context.push('/complaints/create'),
      ),
      RequestFilter.reports => _Empty(
        l10n.requestsEmptyReports,
        l10n.createComplaint,
        (context) => context.push('/complaints/create'),
      ),
      RequestFilter.violations => _Empty(
        l10n.emptyEnforcementReports,
        l10n.createEnforcementReport,
        (context) => context.push('/enforcement/create'),
      ),
    };
  }
}

class _Empty {
  const _Empty(this.message, this.actionLabel, this.onAction);

  final String message;
  final String actionLabel;
  final void Function(BuildContext context) onAction;
}

/// One row: icon of the kind, title, status chip, date of the last change.
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.item, required this.onTap});

  final RequestItem item;
  final VoidCallback onTap;

  static IconData iconOf(RequestKind kind) => switch (kind) {
    RequestKind.petition => Icons.how_to_vote_outlined,
    RequestKind.complaint => Icons.report_problem_outlined,
    RequestKind.violation => Icons.local_police_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = item.title.of(context);
    final changed = item.changedAt;
    final date = changed == null
        ? null
        : ltrIsolate(
            formatShortDate(
              changed,
              Localizations.localeOf(context).languageCode,
            ),
          );
    final kindLabel = switch (item.kind) {
      RequestKind.petition => l10n.createSheetPetition,
      RequestKind.complaint => l10n.createSheetComplaint,
      RequestKind.violation => l10n.createSheetViolation,
    };

    return Semantics(
      button: true,
      label: title,
      hint: [kindLabel, l10n.localizedStatus(item.status), ?date].join(', '),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(DsRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DsSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: DsSize.touchApp,
                  height: DsSize.touchApp,
                  decoration: BoxDecoration(
                    color: DsColors.brandTint,
                    borderRadius: BorderRadius.circular(DsRadius.md),
                  ),
                  child: Icon(iconOf(item.kind), color: DsColors.brand),
                ),
                const SizedBox(width: DsSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserText(
                        title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: DsSpacing.xs),
                      Wrap(
                        spacing: DsSpacing.xs,
                        runSpacing: DsSpacing.xxs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AppStatusChip(status: item.status),
                          if (date != null)
                            Text(
                              date,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
