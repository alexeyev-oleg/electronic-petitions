import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/environment/app_environment.dart';
import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/mock/mock_local_store.dart';
import '../../../../core/mock/mock_snapshot_importer.dart';
import '../../../auth/application/mock_inspector_auth_repository.dart';
import '../../../dispatch/application/dispatch_controller.dart';
import '../../../triage/application/triage_controller.dart';

/// Help → "Demo mode": the only place in the inspector app with demo tools
/// (stage 2.1): demo sign-in and loading demo data saved in the staff portal.
class DemoModeSection extends ConsumerStatefulWidget {
  const DemoModeSection({super.key = sectionKey});

  /// Key for QA.
  static const sectionKey = Key('demo-mode-section');

  @override
  ConsumerState<DemoModeSection> createState() => _DemoModeSectionState();
}

class _DemoModeSectionState extends ConsumerState<DemoModeSection> {
  String? _importMessage;
  bool _importSuccess = false;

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
        _importMessage = l10n.demoLoadFailed;
      });
      return;
    }

    final String jsonText;
    try {
      jsonText = utf8.decode(bytes);
    } on FormatException {
      setState(() {
        _importSuccess = false;
        _importMessage = l10n.demoLoadFailed;
      });
      return;
    }

    final importResult = await MockSnapshotImporter.importInspectorSnapshot(
      store: ref.read(mockLocalStoreProvider),
      jsonText: jsonText,
    );

    if (!importResult.ok) {
      setState(() {
        _importSuccess = false;
        _importMessage =
            importResult.error == MockSnapshotImportError.versionMismatch
                ? l10n.demoVersionMismatch(
                    importResult.snapshotVersion ?? '?',
                    importResult.currentVersion ?? '?',
                  )
                : l10n.demoLoadFailed;
      });
      return;
    }

    await Future.wait([
      ref.read(triageControllerProvider).load(),
      ref.read(dispatchControllerProvider).load(),
    ]);
    if (!mounted) {
      return;
    }
    setState(() {
      _importSuccess = true;
      _importMessage = l10n.demoLoadSuccess;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showHints = ref.watch(demoHintsVisibleProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.demoModeTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.demoModeIntro),
            if (showHints) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.demoCredentialsHint(
                  MockInspectorCredentials.email,
                  MockInspectorCredentials.password,
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.demoLoadFromFileHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _onImportSnapshot,
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(l10n.demoLoadFromFileAction),
            ),
            if (_importMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _importMessage!,
                style: TextStyle(
                  color: _importSuccess
                      ? AppColors.statusSuccess
                      : AppColors.statusWarning,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
