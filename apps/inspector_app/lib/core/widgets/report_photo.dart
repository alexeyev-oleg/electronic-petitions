import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/design_tokens.dart';

/// The photo of a report (only when the report has one). A tap opens it full screen.
class ReportPhotoBlock extends StatelessWidget {
  const ReportPhotoBlock({
    super.key,
    required this.assetPath,
    required this.reportTitle,
  });

  final String assetPath;
  final String reportTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final alt = l10n.photoAlt(reportTitle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.photoHeading, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: DsSpacing.sm),
        Semantics(
          container: true,
          button: true,
          label: alt,
          hint: l10n.photoOpenHint,
          excludeSemantics: true,
          onTap: () => _open(context, alt),
          child: InkWell(
            key: const ValueKey('report-photo'),
            borderRadius: BorderRadius.circular(DsRadius.md),
            onTap: () => _open(context, alt),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(DsRadius.md),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: DsColors.brandTint,
                    child: Icon(
                      Icons.image_outlined,
                      color: DsColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _open(BuildContext context, String alt) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => ReportPhotoViewer(assetPath: assetPath, alt: alt),
      ),
    );
  }
}

/// Full-screen view of the photo; the close button returns to the card.
class ReportPhotoViewer extends StatelessWidget {
  const ReportPhotoViewer({
    super.key,
    required this.assetPath,
    required this.alt,
  });

  final String assetPath;
  final String alt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: DsColors.inverse,
      appBar: AppBar(
        backgroundColor: DsColors.inverse,
        foregroundColor: DsColors.onInverse,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            key: const ValueKey('photo-close'),
            icon: const Icon(Icons.close),
            tooltip: l10n.photoClose,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: InteractiveViewer(
            child: Semantics(
              image: true,
              label: alt,
              child: Image.asset(assetPath, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }
}
