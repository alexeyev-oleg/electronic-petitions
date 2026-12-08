import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/environment/app_environment.dart';
import '../../../../app/localization/app_localizations.dart';
import '../../../../core/mock/mock_local_store.dart';
import '../../../../core/mock/mock_snapshot_exporter.dart';
import '../../../../core/mock/mock_snapshot_importer.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/widgets/app_feature_tile.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../shared/models/kyc_status.dart';
import '../../../../shared/models/notification_preferences.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../complaints/application/complaints_controller.dart';
import '../../../enforcement/application/enforcement_controller.dart';
import '../../../notifications/application/app_notification.dart';
import '../../../notifications/application/notifications_controller.dart';
import '../../../notifications/presentation/notification_navigation.dart';
import '../../../petitions/application/petitions_controller.dart';
import '../../application/preferences_controller.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/language_names.dart';
import '../../../../shared/repositories/secure_storage_auth_repository.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final preferences = ref.watch(preferencesControllerProvider);
    final environment = ref.watch(appEnvironmentProvider);
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          AppSectionCard(
            title: l10n.accountInformation,
            child: Text(
              user?.email ?? '-',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: DsSpacing.sm),
          AppSectionCard(
            title: l10n.language,
            child: DropdownButtonFormField<String>(
              // Re-create when the locale changes so initialValue stays in sync.
              key: ValueKey(preferences.locale.languageCode),
              initialValue: preferences.locale.languageCode,
              items: AppLocalizations.supportedLocales.map((locale) {
                return DropdownMenuItem<String>(
                  value: locale.languageCode,
                  child: Text(_labelForLocale(locale.languageCode)),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                ref
                    .read(preferencesControllerProvider)
                    .setLocale(Locale(value));
              },
            ),
          ),
          const SizedBox(height: DsSpacing.sm),
          AppSectionCard(
            title: l10n.notificationPreferences,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.emailNotifications),
                  value: preferences.notificationPreferences.emailEnabled,
                  onChanged: (value) {
                    _updatePreferences(
                      ref,
                      preferences.notificationPreferences.copyWith(
                        emailEnabled: value,
                      ),
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.pushNotifications),
                  value: preferences.notificationPreferences.pushEnabled,
                  onChanged: (value) async {
                    await _updatePreferences(
                      ref,
                      preferences.notificationPreferences.copyWith(
                        pushEnabled: value,
                      ),
                    );
                    if (environment.enablePushScaffold) {
                      await ref
                          .read(pushNotificationServiceProvider)
                          .setEnabled(value);
                    }
                  },
                ),
              ],
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: DsSpacing.sm),
            AppSectionCard(
              title: l10n.secureVerificationTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    user.phoneVerified
                        ? '${l10n.phoneVerifiedLabel}: ${ltrIsolate(user.phoneNumber ?? '-')}'
                        : l10n.phoneVerificationBanner,
                  ),
                  const SizedBox(height: DsSpacing.sm),
                  Text('${l10n.kycStatusLabel}: ${_kycLabel(user.kycStatus, l10n)}'),
                  const SizedBox(height: DsSpacing.md),
                  OutlinedButton(
                    onPressed: () => context.push('/auth/verify-phone'),
                    child: Text(l10n.verifyPhoneCta),
                  ),
                  const SizedBox(height: DsSpacing.sm),
                  FilledButton(
                    onPressed: () => context.push('/auth/kyc'),
                    child: Text(l10n.startKycAction),
                  ),
                ],
              ),
            ),
          ],
          if (environment.usesMockApi) ...[
            const SizedBox(height: DsSpacing.sm),
            _DemoModeCard(showPushDemo: environment.enablePushScaffold),
          ],
          const SizedBox(height: DsSpacing.sm),
          AppFeatureTile(
            title: l10n.helpAndSupport,
            icon: Icons.help_outline,
            onTap: () => context.push('/profile/help'),
          ),
          // Temporary place for sign-out (it left the home header in 4.2);
          // the profile is redrawn in 4.5.
          const SizedBox(height: DsSpacing.md),
          OutlinedButton.icon(
            onPressed: ref.watch(authControllerProvider).isLoading
                ? null
                : () => ref.read(authControllerProvider).signOut(),
            icon: const Icon(Icons.logout),
            label: Text(l10n.logout),
          ),
        ],
      ),
    );
  }

  Future<void> _updatePreferences(
    WidgetRef ref,
    NotificationPreferences preferences,
  ) async {
    await ref
        .read(preferencesControllerProvider)
        .updateNotificationPreferences(preferences);
  }

  String _labelForLocale(String languageCode) =>
      nativeLanguageNames[languageCode] ?? languageCode;

  String _kycLabel(KycStatus status, AppLocalizations l10n) {
    switch (status) {
      case KycStatus.approved:
        return l10n.kycStatusApproved;
      case KycStatus.pending:
        return l10n.kycStatusPending;
      case KycStatus.manualReview:
        return l10n.kycStatusManualReview;
      case KycStatus.rejected:
        return l10n.kycStatusRejected;
      case KycStatus.notStarted:
        return l10n.kycStatusNotStarted;
    }
  }
}

/// Demo only: shows a test notification as if it came from the server.
class _SimulatePushButton extends ConsumerWidget {
  const _SimulatePushButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref
        .watch(preferencesControllerProvider)
        .notificationPreferences
        .pushEnabled;

    return OutlinedButton.icon(
      onPressed: enabled ? () => _simulatePush(context, ref, l10n) : null,
      icon: const Icon(Icons.notifications_active_outlined),
      label: Text(l10n.simulatePushAction),
    );
  }

  void _simulatePush(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final items = ref.read(notificationsControllerProvider).items;
    AppNotification? target;
    for (final item in items) {
      if (item.deepLink != null && item.deepLink!.isNotEmpty && !item.isRead) {
        target = item;
        break;
      }
    }
    target ??= () {
      for (final item in items) {
        if (item.deepLink != null && item.deepLink!.isNotEmpty) {
          return item;
        }
      }
      return null;
    }();

    if (target == null) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${target.title.of(context)}: ${target.body.of(context)}'),
        action: SnackBarAction(
          label: l10n.openNotificationAction,
          onPressed: () => openNotificationDeepLink(context, target!),
        ),
      ),
    );
  }
}

class _DemoModeCard extends ConsumerStatefulWidget {
  const _DemoModeCard({required this.showPushDemo});

  /// Key for QA: the only place in the app where demo tools live.
  static const sectionKey = Key('demo-mode-section');

  final bool showPushDemo;

  @override
  ConsumerState<_DemoModeCard> createState() => _DemoModeCardState();
}

class _DemoModeCardState extends ConsumerState<_DemoModeCard> {
  bool _simulateLoadError = false;
  String? _importMessage;
  bool _importSuccess = false;

  @override
  void initState() {
    super.initState();
    _simulateLoadError = ref.read(mockLocalStoreProvider).simulateLoadError;
  }

  Future<void> _reloadFeatureLists() async {
    await Future.wait([
      ref.read(complaintsControllerProvider).load(),
      ref.read(enforcementControllerProvider).load(),
      ref.read(petitionsControllerProvider).load(),
      ref.read(notificationsControllerProvider).load(),
    ]);
  }

  Future<void> _onSimulateLoadErrorChanged(bool value) async {
    await ref.read(mockLocalStoreProvider).setSimulateLoadError(value);
    setState(() => _simulateLoadError = value);
    await _reloadFeatureLists();
  }

  Future<void> _onExportSnapshot() async {
    final l10n = AppLocalizations.of(context);
    try {
      final jsonText = await MockSnapshotExporter.exportResidentSnapshot(
        store: ref.read(mockLocalStoreProvider),
      );
      final saved = await FilePicker.platform.saveFile(
        fileName:
            'gesher-mock-${DateTime.now().toUtc().toIso8601String().replaceAll(':', '-')}.json',
        bytes: utf8.encode(jsonText),
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );

      if (!mounted) {
        return;
      }

      if (saved == null) {
        return;
      }

      setState(() {
        _importSuccess = true;
        _importMessage = l10n.exportMockSnapshotSuccess;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _importSuccess = false;
        _importMessage = l10n.exportMockSnapshotFailed;
      });
    }
  }

  Future<void> _onImportSnapshot() async {
    final l10n = AppLocalizations.of(context);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    final bytes = result.files.single.bytes;
    if (bytes == null) {
      setState(() {
        _importSuccess = false;
        _importMessage = l10n.importMockSnapshotFailed;
      });
      return;
    }

    final String jsonText;
    try {
      jsonText = utf8.decode(bytes);
    } on FormatException {
      setState(() {
        _importSuccess = false;
        _importMessage = l10n.importMockSnapshotFailed;
      });
      return;
    }

    final importResult = await MockSnapshotImporter.importResidentSnapshot(
      store: ref.read(mockLocalStoreProvider),
      jsonText: jsonText,
    );

    if (!importResult.ok) {
      setState(() {
        _importSuccess = false;
        _importMessage =
            importResult.error == MockSnapshotImportError.versionMismatch
                ? l10n.snapshotVersionMismatch(
                    importResult.snapshotVersion ?? '?',
                    importResult.currentVersion ?? '?',
                  )
                : l10n.importMockSnapshotFailed;
      });
      return;
    }

    await _reloadFeatureLists();
    if (!mounted) {
      return;
    }
    setState(() {
      _importSuccess = true;
      _importMessage = l10n.importMockSnapshotSuccess;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppSectionCard(
      key: _DemoModeCard.sectionKey,
      title: l10n.demoModeTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.demoModeIntro),
          const SizedBox(height: DsSpacing.sm),
          Text(l10n.mockOtpHint(SecureStorageAuthRepository.mockOtpCode)),
          const SizedBox(height: DsSpacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.simulateLoadError),
            subtitle: Text(l10n.simulateLoadErrorHelp),
            value: _simulateLoadError,
            onChanged: _onSimulateLoadErrorChanged,
          ),
          const SizedBox(height: DsSpacing.sm),
          Text(l10n.importMockSnapshotHelp),
          const SizedBox(height: DsSpacing.sm),
          OutlinedButton.icon(
            onPressed: _onImportSnapshot,
            icon: const Icon(Icons.upload_file_outlined),
            label: Text(l10n.importMockSnapshot),
          ),
          const SizedBox(height: DsSpacing.sm),
          Text(l10n.exportMockSnapshotHelp),
          const SizedBox(height: DsSpacing.sm),
          OutlinedButton.icon(
            onPressed: _onExportSnapshot,
            icon: const Icon(Icons.download_outlined),
            label: Text(l10n.exportMockSnapshot),
          ),
          if (widget.showPushDemo) ...[
            const SizedBox(height: DsSpacing.sm),
            const _SimulatePushButton(),
          ],
          if (_importMessage != null) ...[
            const SizedBox(height: DsSpacing.sm),
            Text(
              _importMessage!,
              style: TextStyle(
                color: _importSuccess ? DsStatus.success.fg : DsColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
