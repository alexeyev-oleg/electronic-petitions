import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/user_text.dart';
import '../../application/app_notification.dart';
import '../../application/notifications_controller.dart';
import '../notification_navigation.dart';

/// One notification: kind icon, title, optional text, date, a dot while it is
/// unread and a chevron when it leads somewhere. Shared by the profile preview
/// and the notifications screen. A tap marks it read, then follows the link.
class NotificationRow extends ConsumerWidget {
  const NotificationRow({super.key, required this.item, this.showBody = false});

  final AppNotification item;

  /// The notifications screen shows the text; the profile preview does not.
  final bool showBody;

  static IconData iconOf(AppNotification item) {
    final link = item.deepLink ?? '';
    if (link.startsWith('/petitions')) return Icons.how_to_vote_outlined;
    if (link.startsWith('/complaints')) return Icons.report_problem_outlined;
    if (link.startsWith('/enforcement')) return Icons.local_police_outlined;
    return Icons.notifications_none;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hasDeepLink = item.deepLink != null && item.deepLink!.isNotEmpty;
    final date = ltrIsolate(
      formatShortDate(
        item.createdAt,
        Localizations.localeOf(context).languageCode,
      ),
    );
    final theme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: item.title.of(context),
      hint: hasDeepLink ? l10n.openNotificationAction : date,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(DsRadius.lg),
          onTap: () {
            ref.read(notificationsControllerProvider).markAsRead(item.id);
            if (hasDeepLink) {
              openNotificationDeepLink(context, item);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(DsSpacing.sm),
            child: Row(
              children: [
                Icon(iconOf(item), color: DsColors.brand),
                const SizedBox(width: DsSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserText(item.title.of(context), style: theme.titleSmall),
                      if (showBody) ...[
                        const SizedBox(height: DsSpacing.xxs),
                        UserText(
                          item.body.of(context),
                          style: theme.bodyMedium,
                        ),
                      ],
                      if (showBody) const SizedBox(height: DsSpacing.xxs),
                      Text(date, style: theme.bodySmall),
                    ],
                  ),
                ),
                if (!item.isRead)
                  const Padding(
                    padding: EdgeInsetsDirectional.only(start: DsSpacing.xs),
                    child: ExcludeSemantics(
                      child: Icon(Icons.circle, size: 8, color: DsColors.brand),
                    ),
                  ),
                // Icons.chevron_right mirrors itself in he/ar.
                if (hasDeepLink)
                  const Icon(
                    Icons.chevron_right,
                    color: DsColors.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
