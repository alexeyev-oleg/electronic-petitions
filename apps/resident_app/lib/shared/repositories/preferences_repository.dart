import 'package:material_ui/material_ui.dart';

import '../models/notification_preferences.dart';

abstract class PreferencesRepository {
  /// The language the resident chose in Settings, or null if never chosen.
  Future<Locale?> getLocale();
  Future<void> saveLocale(Locale locale);

  Future<NotificationPreferences> getNotificationPreferences();
  Future<void> saveNotificationPreferences(NotificationPreferences preferences);

  Future<bool> isOnboardingCompleted();
  Future<void> completeOnboarding();
}
