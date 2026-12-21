import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_location_map_preview.dart';
import '../../../../core/widgets/app_media_gallery.dart';
import '../../../../core/widgets/request_status_block.dart';
import '../../application/complaints_controller.dart';
import '../../../../core/widgets/user_text.dart';
import '../../../../core/widgets/screen_title.dart';

class ComplaintDetailScreen extends ConsumerWidget {
  const ComplaintDetailScreen({super.key, required this.complaintId});

  final String complaintId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.watch(complaintsControllerProvider);
    final complaint = controller.findById(complaintId);

    if (complaint == null) {
      return Scaffold(
        appBar: AppBar(title: ScreenTitle(l10n.complaints)),
        body: Center(child: Text(l10n.complaintNotFound)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.complaintDetail)),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          UserText(
            complaint.title.of(context),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: DsSpacing.sm),
          RequestStatusBlock(
            status: complaint.status,
            submittedAt: complaint.submittedAt,
          ),
          const SizedBox(height: DsSpacing.md),
          UserText(complaint.description.of(context)),
          const SizedBox(height: DsSpacing.md),
          AppLocationMapPreview(
            locationLabel: complaint.locationLabel.of(context),
            latitude: complaint.latitude,
            longitude: complaint.longitude,
            geoMismatch: complaint.geoMismatch,
          ),
          if (complaint.hasMedia) ...[
            const SizedBox(height: DsSpacing.md),
            AppMediaGallery(attachments: complaint.mediaAttachments),
          ],
        ],
      ),
    );
  }
}
