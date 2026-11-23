import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'shared_seed_bridge.dart';

/// Version of the demo data actually bundled with the app
/// (`assets/mock/seed.json`), not the build-time constant.
final seedVersionProvider = FutureProvider<String>(
  (ref) => SharedSeedBridge.seedVersion(),
);
