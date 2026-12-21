import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/environment/app_environment.dart';
import '../../app/localization/app_localizations.dart';
import '../../app/theme/design_tokens.dart';
import '../../features/triage/application/inspector_triage_action.dart';

class AppInspectorActionSheet {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final showDemoHint = ProviderScope.containerOf(
      context,
    ).read(demoHintsVisibleProvider);

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _CodeSheet(
        title: title,
        message: message,
        showDemoHint: showDemoHint,
      ),
    );

    return confirmed ?? false;
  }
}

/// Confirmation code sheet. The wrong-code message is shown under the field
/// inside the sheet (errorText): a snackbar would be drawn under the sheet.
/// The controller belongs to the state, so it is disposed after the sheet has
/// finished closing.
class _CodeSheet extends StatefulWidget {
  const _CodeSheet({
    required this.title,
    required this.message,
    required this.showDemoHint,
  });

  final String title;
  final String message;
  final bool showDemoHint;

  @override
  State<_CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends State<_CodeSheet> {
  final _otpController = TextEditingController();
  bool _codeIsWrong = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_otpController.text.trim() != InspectorMockSecurity.mockOtpCode) {
      setState(() => _codeIsWrong = true);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: DsSpacing.md,
        right: DsSpacing.md,
        top: DsSpacing.md,
        bottom: MediaQuery.of(context).viewInsets.bottom + DsSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: DsSpacing.sm),
          Text(widget.message),
          if (widget.showDemoHint) ...[
            const SizedBox(height: DsSpacing.sm),
            Text(
              l10n.mockOtpHint(InspectorMockSecurity.mockOtpCode),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: DsSpacing.md),
          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            maxLength: 6,
            onChanged: (_) {
              if (_codeIsWrong) setState(() => _codeIsWrong = false);
            },
            decoration: InputDecoration(
              labelText: l10n.otpCodeLabel,
              prefixIcon: const Icon(Icons.pin_outlined),
              errorText: _codeIsWrong ? l10n.otpInvalid : null,
            ),
          ),
          const SizedBox(height: DsSpacing.md),
          FilledButton(
            onPressed: _submit,
            child: Text(l10n.confirmSensitiveAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
        ],
      ),
    );
  }
}
