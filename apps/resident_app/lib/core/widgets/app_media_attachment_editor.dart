import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_localizations.dart';
import '../models/media_attachment.dart';
import 'attachment_pick_tiles.dart';
import '../../app/theme/design_tokens.dart';

class AppMediaAttachmentEditor extends StatelessWidget {
  const AppMediaAttachmentEditor({
    super.key,
    required this.attachments,
    required this.onPickPhotoCamera,
    required this.onPickPhotoGallery,
    required this.onPickVideoCamera,
    required this.onPickVideoGallery,
    required this.onRemove,
  });

  final List<MediaAttachment> attachments;
  final VoidCallback onPickPhotoCamera;
  final VoidCallback onPickPhotoGallery;
  final VoidCallback onPickVideoCamera;
  final VoidCallback onPickVideoGallery;
  final ValueChanged<int> onRemove;

  bool get canAddMore => attachments.length < mediaMaxAttachments;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = [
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
        icon: Icons.videocam_outlined,
        label: l10n.takeVideo,
        onPressed: onPickVideoCamera,
      ),
      AttachmentPickAction(
        icon: Icons.video_library_outlined,
        label: l10n.pickVideoFromGallery,
        onPressed: onPickVideoGallery,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.attachMedia, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: DsSpacing.sm),
        Text(
          l10n.petitionAttachmentCount(attachments.length, mediaMaxAttachments),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: DsSpacing.sm),
        AttachmentPickTiles(actions: actions, enabled: canAddMore),
        if (!canAddMore) ...[
          const SizedBox(height: DsSpacing.xs),
          Text(
            l10n.petitionAttachmentMaxReached(mediaMaxAttachments),
            style: DsText.bodySmall.copyWith(color: DsColors.textSecondary),
          ),
        ],
        if (attachments.isNotEmpty) ...[
          const SizedBox(height: DsSpacing.sm),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: attachments.length,
              separatorBuilder: (_, __) => const SizedBox(width: DsSpacing.sm),
              itemBuilder: (context, index) {
                final attachment = attachments[index];
                return Stack(
                  children: [
                    attachment.isVideo
                        ? Container(
                            width: 112,
                            height: 112,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(DsRadius.md),
                              border: Border.all(
                                color: Theme.of(context).dividerColor,
                              ),
                            ),
                            child: const Icon(
                              Icons.videocam_outlined,
                              size: 36,
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(DsRadius.md),
                            child: Image.file(
                              File(attachment.path),
                              width: 112,
                              height: 112,
                              fit: BoxFit.cover,
                            ),
                          ),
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
