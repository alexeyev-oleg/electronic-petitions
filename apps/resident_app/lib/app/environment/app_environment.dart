import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppFlavor {
  mock,
  dev,
  staging,
  prod,
}

class AppEnvironment {
  const AppEnvironment({
    required this.flavor,
    required this.displayName,
    required this.apiBaseUrl,
    required this.usesMockApi,
    this.enableAnalytics = false,
    this.enableCrashReporting = false,
    this.enablePushScaffold = false,
  });

  final AppFlavor flavor;
  final String displayName;
  final String apiBaseUrl;
  final bool usesMockApi;
  final bool enableAnalytics;
  final bool enableCrashReporting;
  final bool enablePushScaffold;

  /// Corner "Demo" ribbon: demo builds only, never dev/staging/prod (D-10).
  bool get showsDemoRibbon => flavor == AppFlavor.mock;
}

final appEnvironmentProvider = Provider<AppEnvironment>(
  (_) => const AppEnvironment(
    flavor: AppFlavor.mock,
    displayName: 'Mock',
    apiBaseUrl: 'http://localhost.mock',
    usesMockApi: true,
  ),
);

/// One switch for every demo hint (login hint, confirmation code hint): shown
/// only in builds that run on demo data.
final demoHintsVisibleProvider = Provider<bool>(
  (ref) => ref.watch(appEnvironmentProvider).usesMockApi,
);
