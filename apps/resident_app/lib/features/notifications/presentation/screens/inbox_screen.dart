import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_list_state_view.dart';
import '../../application/notifications_controller.dart';
import '../widgets/notification_row.dart';
import '../../../../core/widgets/screen_title.dart';

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.watch(notificationsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.inbox)),
      body: AppListStateView(
        isLoading: controller.isLoading,
        hasLoadError: controller.hasLoadError,
        isEmpty: controller.items.isEmpty,
        emptyMessage: l10n.noNotificationsYet,
        onRetry: () => ref.read(notificationsControllerProvider).load(),
        child: ListView.separated(
          padding: const EdgeInsets.all(DsSpacing.md),
          itemCount: controller.items.length,
          separatorBuilder: (_, __) => const SizedBox(height: DsSpacing.sm),
          itemBuilder: (context, index) {
            return NotificationRow(
              item: controller.items[index],
              showBody: true,
            );
          },
        ),
      ),
    );
  }
}
