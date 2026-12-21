import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../application/app_notification.dart';

void openNotificationDeepLink(
  BuildContext context,
  AppNotification notification,
) {
  final deepLink = notification.deepLink;
  if (deepLink == null || deepLink.isEmpty) {
    return;
  }
  // Pushed, not "go": the card opens on top of the screen the resident came
  // from (notifications or profile), so "Back" returns there.
  context.push(_currentPath(deepLink));
}

/// Seed deep links keep the pre-4.1 paths; lists of the resident's own
/// requests now live under `/requests`.
String _currentPath(String deepLink) {
  for (final section in const ['complaints', 'enforcement']) {
    if (deepLink.startsWith('/$section/')) {
      return '/requests$deepLink';
    }
  }
  return deepLink;
}
