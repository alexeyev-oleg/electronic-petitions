import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/initial_locale.dart';
import '../../../shared/models/notification_preferences.dart';
import '../../../shared/repositories/preferences_repository.dart';
import '../../../shared/repositories/preferences_repository_provider.dart';

final preferencesControllerProvider =
    ChangeNotifierProvider<PreferencesController>((ref) {
      final repository = ref.watch(preferencesRepositoryProvider);
      return PreferencesController(
        repository: repository,
        deviceLocales: WidgetsBinding.instance.platformDispatcher.locales,
      );
    });

class PreferencesController extends ChangeNotifier {
  PreferencesController({
    required PreferencesRepository repository,
    required List<Locale> deviceLocales,
  }) : _repository = repository,
       _deviceLocales = deviceLocales {
    _locale = resolveInitialLocale(
      savedCode: null,
      deviceLocales: deviceLocales,
    );
  }

  final PreferencesRepository _repository;
  final List<Locale> _deviceLocales;

  late Locale _locale;
  NotificationPreferences _notificationPreferences =
      const NotificationPreferences(emailEnabled: true, pushEnabled: true);
  bool _onboardingCompleted = false;
  bool _isLoading = true;
  Future<void>? _initFuture;

  Locale get locale => _locale;
  NotificationPreferences get notificationPreferences =>
      _notificationPreferences;
  bool get onboardingCompleted => _onboardingCompleted;
  bool get isLoading => _isLoading;

  Future<void> ensureInitialized() {
    return _initFuture ??= _initialize();
  }

  Future<void> _initialize() async {
    _isLoading = true;
    notifyListeners();

    final saved = await _repository.getLocale();
    _locale = resolveInitialLocale(
      savedCode: saved?.languageCode,
      deviceLocales: _deviceLocales,
    );
    _notificationPreferences = await _repository.getNotificationPreferences();
    _onboardingCompleted = await _repository.isOnboardingCompleted();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    await _repository.saveLocale(locale);
  }

  Future<void> updateNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    _notificationPreferences = preferences;
    notifyListeners();
    await _repository.saveNotificationPreferences(preferences);
  }

  Future<void> completeOnboarding() async {
    _onboardingCompleted = true;
    notifyListeners();
    await _repository.completeOnboarding();
  }
}
