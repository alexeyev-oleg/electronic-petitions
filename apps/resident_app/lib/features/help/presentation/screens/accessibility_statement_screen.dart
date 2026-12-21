import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/constants/app_links.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/widgets/screen_title.dart';

/// Accessibility statement of the app (Israeli accessibility regulations ask for
/// one inside the app too). Only what a test or a manual check confirms is
/// stated; contacts that are not known yet are marked "to be confirmed" with a
/// chip and a notice, as on the website. Texts live in the app's localization.
class AccessibilityStatementScreen extends StatelessWidget {
  const AccessibilityStatementScreen({super.key});

  /// Key for tests: the notice about contacts still to be confirmed.
  static const noticeKey = Key('a11y-statement-notice');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final done = [
      l10n.a11yStmtDone1,
      l10n.a11yStmtDone2,
      l10n.a11yStmtDone3,
      l10n.a11yStmtDone4,
    ];
    final limits = [
      l10n.a11yStmtLim1,
      l10n.a11yStmtLim2,
      l10n.a11yStmtLim3,
      l10n.a11yStmtLim4,
      l10n.a11yStmtLim5,
    ];

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.a11yStmtTitle)),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          Text(
            l10n.a11yStmtIntro,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: DsSpacing.md),
          _PendingNotice(key: noticeKey, message: l10n.a11yStmtNotice),
          const SizedBox(height: DsSpacing.md),
          _Section(title: l10n.a11yStmtSecDone, bullets: done),
          _Section(
            title: l10n.a11yStmtSecChecked,
            paragraphs: [l10n.a11yStmtChecked],
          ),
          _Section(title: l10n.a11yStmtSecLimits, bullets: limits),
          _Section(
            title: l10n.a11yStmtSecReport,
            paragraphs: [l10n.a11yStmtReport],
            pending: [l10n.a11yStmtFieldEmail, l10n.a11yStmtFieldPhone],
          ),
          _Section(
            title: l10n.a11yStmtSecCoord,
            pending: [
              l10n.a11yStmtFieldName,
              l10n.a11yStmtFieldPhone,
              l10n.a11yStmtFieldEmail,
            ],
          ),
          _Section(
            title: l10n.a11yStmtSecDate,
            paragraphs: [ltrIsolate(l10n.a11yStmtDate)],
          ),
          const _SiteLink(),
        ],
      ),
    );
  }
}

/// Warning block: same meaning colours as the "review" status chip.
class _PendingNotice extends StatelessWidget {
  const _PendingNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DsSpacing.md),
      decoration: BoxDecoration(
        color: DsStatus.review.bg,
        borderRadius: BorderRadius.circular(DsRadius.md),
        border: Border.all(color: DsStatus.review.dot),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: DsStatus.review.fg,
            size: 20,
          ),
          const SizedBox(width: DsSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: DsStatus.review.fg),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    this.paragraphs = const [],
    this.bullets = const [],
    this.pending = const [],
  });

  final String title;
  final List<String> paragraphs;
  final List<String> bullets;

  /// Field names whose value is still to be confirmed.
  final List<String> pending;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: DsSpacing.sm),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.titleMedium),
              ),
              const SizedBox(height: DsSpacing.sm),
              for (final text in paragraphs) ...[
                Text(text),
                const SizedBox(height: DsSpacing.xs),
              ],
              for (final text in bullets)
                Padding(
                  padding: const EdgeInsets.only(bottom: DsSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: ExcludeSemantics(
                          child: SizedBox.square(
                            dimension: 6,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: DsColors.textSecondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: DsSpacing.sm),
                      Expanded(child: Text(text)),
                    ],
                  ),
                ),
              for (final label in pending)
                Padding(
                  padding: const EdgeInsets.only(bottom: DsSpacing.xs),
                  child: Row(
                    children: [
                      Expanded(child: Text(label)),
                      Chip(
                        label: Text(l10n.a11yStmtPending),
                        labelStyle: DsText.label.copyWith(
                          color: DsStatus.review.fg,
                        ),
                        backgroundColor: DsStatus.review.bg,
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The statement of the website opens in the browser, outside the app.
class _SiteLink extends StatelessWidget {
  const _SiteLink();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.a11yStmtSiteLead),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(AppLinks.accessibilityStatementUrl),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new, size: 18),
            // An address reads left to right in every interface language. It is
            // shown at the normal size; on a narrow screen it wraps onto a second line
            // (Flutter breaks it at the hyphen) and is never scaled down to an unreadable
            // size.
            label: Text(
              AppLinks.accessibilityStatementDisplay,
              textDirection: TextDirection.ltr,
              semanticsLabel: l10n.a11yStmtSiteAction,
            ),
          ),
        ),
      ],
    );
  }
}
