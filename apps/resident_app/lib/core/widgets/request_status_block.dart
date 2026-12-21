import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/design_tokens.dart';
import '../utils/date_format.dart';
import 'app_status_chip.dart';

/// Status part of a complaint or violation report card: the submission date
/// (only when the record has one), the status chip and one sentence on what
/// the status means. There is no public number for these records yet.
class RequestStatusBlock extends StatelessWidget {
  const RequestStatusBlock({
    super.key,
    required this.status,
    required this.submittedAt,
  });

  final String status;
  final DateTime? submittedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    final date = submittedAt;
    final hint = l10n.statusHint(status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: DsSpacing.sm,
          runSpacing: DsSpacing.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (date != null)
              Text(
                l10n.requestSubmittedOn(formatShortDate(date, locale)),
                style: textTheme.bodyMedium?.copyWith(
                  color: DsColors.textSecondary,
                ),
              ),
            AppStatusChip(status: status),
          ],
        ),
        if (hint != null) ...[
          const SizedBox(height: DsSpacing.xs),
          Text(hint, style: textTheme.bodyMedium),
        ],
      ],
    );
  }
}
