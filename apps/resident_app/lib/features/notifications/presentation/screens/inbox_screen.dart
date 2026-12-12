import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_list_state_view.dart';
import '../../application/notifications_controller.dart';
import '../notification_navigation.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/user_text.dart';

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.watch(notificationsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inbox)),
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
            final item = controller.items[index];
            final hasDeepLink =
                item.deepLink != null && item.deepLink!.isNotEmpty;

            return Semantics(
              button: hasDeepLink,
              label: item.title.of(context),
              hint: hasDeepLink
                  ? l10n.openNotificationAction
                  : item.body.of(context),
              child: Card(
                child: ListTile(
                  title: UserText(item.title.of(context)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserText(item.body.of(context)),
                      Text(
                        formatShortDate(
                          item.createdAt,
                          Localizations.localeOf(context).languageCode,
                        ),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: item.isRead
                      // The jump stays inside the app: a chevron, as in the other
                      // lists. Icons.chevron_right mirrors itself in he/ar.
                      ? (hasDeepLink ? const Icon(Icons.chevron_right) : null)
                      : const Icon(Icons.mark_email_unread_outlined),
                  onTap: () {
                    ref
                        .read(notificationsControllerProvider)
                        .markAsRead(item.id);
                    if (hasDeepLink) {
                      openNotificationDeepLink(context, item);
                    }
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
