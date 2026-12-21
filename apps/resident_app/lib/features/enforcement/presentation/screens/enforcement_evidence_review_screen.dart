import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_info_banner.dart';
import '../../../../core/widgets/app_location_map_preview.dart';
import '../../../../core/widgets/app_media_gallery.dart';
import '../../application/enforcement_controller.dart';
import '../../application/enforcement_report_draft.dart';
import '../../../../core/widgets/user_text.dart';
import '../../../../core/widgets/screen_title.dart';

class EnforcementEvidenceReviewScreen extends ConsumerWidget {
  const EnforcementEvidenceReviewScreen({super.key, required this.draft});

  final EnforcementReportDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.reviewEvidence)),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          UserText(
            draft.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: DsSpacing.sm),
          UserText(draft.description),
          const SizedBox(height: DsSpacing.md),
          AppLocationMapPreview(
            locationLabel: draft.locationLabel,
            latitude: draft.latitude,
            longitude: draft.longitude,
            geoMismatch: draft.geoMismatch,
          ),
          if (draft.hasMedia) ...[
            const SizedBox(height: DsSpacing.md),
            AppMediaGallery(attachments: draft.mediaAttachments),
          ],
          const SizedBox(height: DsSpacing.sm),
          Text(
            '${l10n.trustLevelLabel}: ${draft.geoMismatch ? l10n.lowGeoConfidence : l10n.standardTrust}',
          ),
          if (draft.geoMismatch) ...[
            const SizedBox(height: DsSpacing.md),
            AppInfoBanner(message: l10n.manualAddressRequiredNotice),
          ],
          const SizedBox(height: DsSpacing.lg),
          FilledButton(
            onPressed: () => _submit(context, ref),
            child: Text(l10n.submitReport),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final router = GoRouter.of(context);
    final created = await ref
        .read(enforcementControllerProvider)
        .createReport(
          title: draft.title,
          description: draft.description,
          locationLabel: draft.locationLabel,
          geoMismatch: draft.geoMismatch,
          latitude: draft.latitude,
          longitude: draft.longitude,
          mediaAttachments: draft.mediaAttachments,
        );

    if (!context.mounted) {
      return;
    }

    // The card of the new report inside "Requests"; "Back" leads to the list.
    router.go('/requests');
    router.push('/requests/enforcement/${created.id}');
  }
}
