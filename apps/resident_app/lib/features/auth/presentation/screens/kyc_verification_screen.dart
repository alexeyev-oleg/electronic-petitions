import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_info_banner.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../shared/models/kyc_status.dart';
import '../../application/auth_controller.dart';
import '../../application/auth_validators.dart';
import '../../../../core/widgets/screen_title.dart';

class KycVerificationScreen extends ConsumerStatefulWidget {
  const KycVerificationScreen({super.key});

  @override
  ConsumerState<KycVerificationScreen> createState() =>
      _KycVerificationScreenState();
}

class _KycVerificationScreenState extends ConsumerState<KycVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _documentController = TextEditingController();
  var _documentCaptured = false;
  var _selfieCaptured = false;

  @override
  void dispose() {
    _documentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final user = auth.currentUser;
    final kycStatus = user?.kycStatus ?? KycStatus.notStarted;
    // Confirmed, or already with the staff: nothing left to send from here.
    final settled =
        kycStatus == KycStatus.approved ||
        kycStatus == KycStatus.pending ||
        kycStatus == KycStatus.manualReview;

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.kycVerificationTitle)),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          // The call to action only while there is something to do.
          if (kycStatus == KycStatus.notStarted ||
              kycStatus == KycStatus.rejected) ...[
            AppInfoBanner(message: l10n.kycVerificationHelp),
            const SizedBox(height: DsSpacing.md),
          ],
          AppSectionCard(
            title: l10n.kycStatusLabel,
            // The status is shown once: the chip, and at most one line under it.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppStatusChip(status: _statusChipValue(kycStatus)),
                if (_statusHint(l10n, kycStatus) case final hint?) ...[
                  const SizedBox(height: DsSpacing.sm),
                  Text(hint, style: DsText.body),
                ],
              ],
            ),
          ),
          if (!settled && user?.phoneVerified != true) ...[
            const SizedBox(height: DsSpacing.md),
            AppInfoBanner(
              message: l10n.phoneRequiredBeforeKyc,
              icon: Icons.phone_android_outlined,
            ),
            const SizedBox(height: DsSpacing.sm),
            FilledButton(
              onPressed: () => context.push('/auth/verify-phone'),
              child: Text(l10n.verifyPhoneAction),
            ),
          ] else if (!settled) ...[
            const SizedBox(height: DsSpacing.md),
            AppSectionCard(
              title: l10n.kycDocumentStepTitle,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _documentController,
                      enabled: !auth.isLoading,
                      validator: (value) =>
                          AuthValidators.documentNumber(value, l10n),
                      decoration: InputDecoration(
                        labelText: l10n.documentNumberLabel,
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                    ),
                    const SizedBox(height: DsSpacing.md),
                    OutlinedButton.icon(
                      onPressed: auth.isLoading
                          ? null
                          : () => setState(() => _documentCaptured = true),
                      icon: Icon(
                        _documentCaptured
                            ? Icons.check_circle_outline
                            : Icons.document_scanner_outlined,
                      ),
                      label: Text(l10n.simulateDocumentCapture),
                    ),
                    const SizedBox(height: DsSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: auth.isLoading
                          ? null
                          : () => setState(() => _selfieCaptured = true),
                      icon: Icon(
                        _selfieCaptured
                            ? Icons.check_circle_outline
                            : Icons.face_retouching_natural_outlined,
                      ),
                      label: Text(l10n.simulateSelfieCapture),
                    ),
                    const SizedBox(height: DsSpacing.md),
                    FilledButton(
                      onPressed:
                          auth.isLoading ||
                              !_documentCaptured ||
                              !_selfieCaptured
                          ? null
                          : _submitKyc,
                      child: auth.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.submitKycAction),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _submitKyc() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = ref.read(authControllerProvider);
    await auth.startKycSession();
    if (!mounted) return;

    final success = await auth.submitMockKyc(
      documentNumber: _documentController.text.trim(),
    );
    if (!mounted) return;

    if (!success) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage == 'document_invalid'
                ? l10n.documentNumberInvalid
                : l10n.loadErrorMessage,
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).kycApprovedNotice)),
    );
    context.pop();
  }

  String? _statusHint(AppLocalizations l10n, KycStatus status) {
    switch (status) {
      case KycStatus.approved:
        return l10n.kycApprovedHint;
      case KycStatus.pending:
      case KycStatus.manualReview:
        return l10n.kycCheckingHint;
      case KycStatus.rejected:
      case KycStatus.notStarted:
        return null;
    }
  }

  String _statusChipValue(KycStatus status) {
    switch (status) {
      case KycStatus.approved:
        return 'approved';
      case KycStatus.pending:
        return 'pending';
      case KycStatus.manualReview:
        return 'manual_review';
      case KycStatus.rejected:
        return 'rejected';
      case KycStatus.notStarted:
        return 'not_started';
    }
  }
}
