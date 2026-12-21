import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_localizations.dart';
import '../models/petition_attachment.dart';
import 'attachment_pick_tiles.dart';
import '../../app/theme/design_tokens.dart';

class AppPetitionAttachmentEditor extends StatelessWidget {
  const AppPetitionAttachmentEditor({
    super.key,
    required this.attachments,
    required this.canAddMore,
    required this.onPickPhotoCamera,
    required this.onPickPhotoGallery,
    required this.onPickFile,
    required this.onRemove,
  });

  final List<PetitionAttachment> attachments;
  final bool canAddMore;
  final VoidCallback onPickPhotoCamera;
  final VoidCallback onPickPhotoGallery;
  final VoidCallback onPickFile;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.petitionAttachmentsTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: DsSpacing.xs),
        Text(
          l10n.petitionAttachmentsHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: DsSpacing.sm),
        Text(
          l10n.petitionAttachmentCount(
            attachments.length,
            petitionMaxAttachments,
          ),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: DsSpacing.sm),
        AttachmentPickTiles(
          enabled: canAddMore,
          actions: [
            AttachmentPickAction(
              icon: Icons.photo_camera,
              label: l10n.takePhoto,
              onPressed: onPickPhotoCamera,
            ),
            AttachmentPickAction(
              icon: Icons.photo_library,
              label: l10n.pickFromGallery,
              onPressed: onPickPhotoGallery,
            ),
            AttachmentPickAction(
              icon: Icons.attach_file,
              label: l10n.attachPetitionFile,
              onPressed: onPickFile,
            ),
          ],
        ),
        if (!canAddMore) ...[
          const SizedBox(height: DsSpacing.xs),
          Text(
            l10n.petitionAttachmentMaxReached(petitionMaxAttachments),
            style: DsText.bodySmall.copyWith(color: DsColors.textSecondary),
          ),
        ],
        if (attachments.isNotEmpty) ...[
          const SizedBox(height: DsSpacing.sm),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: attachments.length,
              separatorBuilder: (_, __) => const SizedBox(width: DsSpacing.sm),
              itemBuilder: (context, index) {
                final attachment = attachments[index];
                return Stack(
                  children: [
                    _AttachmentPreview(attachment: attachment),
                    // `end`, not `right`: in he/ar the button sits on the
                    // mirrored edge.
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.errorContainer,
                        ),
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () => onRemove(index),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({required this.attachment});

  final PetitionAttachment attachment;

  @override
  Widget build(BuildContext context) {
    if (attachment.isPhoto) {
      final file = File(attachment.path);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(DsRadius.md),
          child: Image.file(file, width: 120, height: 120, fit: BoxFit.cover),
        );
      }
    }

    return Container(
      width: 120,
      height: 120,
      padding: const EdgeInsets.all(DsSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DsRadius.md),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_iconForKind(attachment.kind), size: 32),
          const SizedBox(height: DsSpacing.xs),
          Text(
            attachment.displayName.of(context),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }

  IconData _iconForKind(PetitionAttachmentKind kind) {
    switch (kind) {
      case PetitionAttachmentKind.photo:
        return Icons.image_outlined;
      case PetitionAttachmentKind.pdf:
        return Icons.picture_as_pdf_outlined;
      case PetitionAttachmentKind.doc:
        return Icons.description_outlined;
      case PetitionAttachmentKind.excel:
        return Icons.table_chart_outlined;
    }
  }
}
