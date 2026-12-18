import 'dart:convert';

import '../../features/notifications/application/app_notification.dart';
import 'mock_local_store.dart';
import 'shared_seed_bridge.dart';

enum MockSnapshotImportError { invalidJson, invalidFormat, versionMismatch }

class MockSnapshotImportResult {
  const MockSnapshotImportResult._({
    required this.ok,
    this.error,
    this.snapshotVersion,
    this.currentVersion,
  });

  final bool ok;
  final MockSnapshotImportError? error;

  /// Set for [MockSnapshotImportError.versionMismatch].
  final String? snapshotVersion;
  final String? currentVersion;

  factory MockSnapshotImportResult.success() =>
      const MockSnapshotImportResult._(ok: true);

  factory MockSnapshotImportResult.failure(MockSnapshotImportError error) =>
      MockSnapshotImportResult._(ok: false, error: error);

  factory MockSnapshotImportResult.versionMismatch({
    required String snapshotVersion,
    required String currentVersion,
  }) => MockSnapshotImportResult._(
    ok: false,
    error: MockSnapshotImportError.versionMismatch,
    snapshotVersion: snapshotVersion,
    currentVersion: currentVersion,
  );
}

/// Snapshots are compatible within the same major.minor seed version (1.7.x).
bool isCompatibleSeedVersion(String? snapshotVersion, String currentVersion) {
  if (snapshotVersion == null || snapshotVersion.isEmpty) {
    return false;
  }
  String majorMinor(String version) => version.split('.').take(2).join('.');
  return majorMinor(snapshotVersion) == majorMinor(currentVersion);
}

class MockSnapshotImporter {
  const MockSnapshotImporter._();

  static Future<MockSnapshotImportResult> importResidentSnapshot({
    required MockLocalStore store,
    required String jsonText,
  }) async {
    final Map<String, dynamic> root;
    try {
      root = jsonDecode(jsonText) as Map<String, dynamic>;
    } catch (_) {
      return MockSnapshotImportResult.failure(
        MockSnapshotImportError.invalidJson,
      );
    }

    if (root['format'] != 'gesher_mock_snapshot') {
      return MockSnapshotImportResult.failure(
        MockSnapshotImportError.invalidFormat,
      );
    }

    final assetVersion = await SharedSeedBridge.seedVersion();
    final snapshotVersion = root['seedVersion'] as String?;
    if (!isCompatibleSeedVersion(snapshotVersion, assetVersion)) {
      return MockSnapshotImportResult.versionMismatch(
        snapshotVersion: snapshotVersion ?? '?',
        currentVersion: assetVersion,
      );
    }

    final data = root['data'] as Map<String, dynamic>? ?? const {};
    await store.savePetitions(SharedSeedBridge.toPetitions(data));
    await store.saveComplaints(SharedSeedBridge.toComplaints(data));
    await store.saveEnforcementReports(
      SharedSeedBridge.toEnforcementReports(data),
    );

    final notifications = data['notifications'] as List<dynamic>?;
    if (notifications != null) {
      final items = notifications
          .map((item) => AppNotification.fromJson(item as Map<String, dynamic>))
          .toList();
      await store.saveNotifications(items);
    }

    return MockSnapshotImportResult.success();
  }
}
