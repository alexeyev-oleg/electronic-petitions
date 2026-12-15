import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/screen_title.dart';
import '../../../../core/widgets/app_list_item_card.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/widgets/app_list_state_view.dart';
import '../../../../core/widgets/route_button.dart';
import '../../application/dispatch_controller.dart';

class DispatchQueueScreen extends ConsumerWidget {
  const DispatchQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.watch(dispatchControllerProvider);
    final reports = controller.filteredReports;

    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(l10n.dispatchQueueTitle),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DsSpacing.md,
              DsSpacing.md,
              DsSpacing.md,
              DsSpacing.xs,
            ),
            child: Text(
              l10n.dispatchCountLabel(reports.length),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DsSpacing.md),
            child: Wrap(
              spacing: DsSpacing.xs,
              runSpacing: DsSpacing.xs,
              children: [
                for (final entry in [
                  (DispatchStatusFilter.all, l10n.filterAll),
                  (DispatchStatusFilter.assigned, l10n.filterDispatchAssigned),
                  (DispatchStatusFilter.inField, l10n.filterDispatchInField),
                  (
                    DispatchStatusFilter.completed,
                    l10n.filterDispatchCompleted,
                  ),
                ])
                  FilterChip(
                    key: ValueKey('dispatch-filter-${entry.$1.name}'),
                    // The number is the number of rows under this filter.
                    label: Text(
                      '${entry.$2} ${ltrIsolate('${DispatchController.rowsFor(controller.reports, entry.$1).length}')}',
                    ),
                    selected: controller.statusFilter == entry.$1,
                    onSelected: (_) => ref
                        .read(dispatchControllerProvider)
                        .setStatusFilter(entry.$1),
                  ),
              ],
            ),
          ),
          const SizedBox(height: DsSpacing.sm),
          Expanded(
            child: AppListStateView(
              isLoading: controller.isLoading,
              hasLoadError: controller.hasLoadError,
              isEmpty: reports.isEmpty,
              emptyMessage: l10n.emptyDispatchQueue,
              onRetry: () => ref.read(dispatchControllerProvider).load(),
              child: ListView.separated(
                padding: const EdgeInsets.all(DsSpacing.md),
                itemCount: reports.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: DsSpacing.sm),
                itemBuilder: (context, index) {
                  final report = reports[index];
                  return AppListItemCard(
                    title: report.title.of(context),
                    subtitle:
                        '${report.locationLabel.of(context)} · ${l10n.trustValue(report.trustLabel)}',
                    status: report.status,
                    footerAction: report.hasCoordinates
                        ? RouteLink(
                            latitude: report.latitude!,
                            longitude: report.longitude!,
                            address: report.locationLabel.of(context),
                          )
                        : null,
                    onTap: () => context.push('/dispatch/${report.id}'),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
