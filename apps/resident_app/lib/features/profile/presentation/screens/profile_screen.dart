import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_info_banner.dart';
import '../../../../core/widgets/app_section_card.dart';
import '../../../../core/widgets/gesher_brand_mark.dart';
import '../../../../shared/models/app_user.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../complaints/application/complaints_controller.dart';
import '../../../enforcement/application/enforcement_controller.dart';
import '../../../notifications/application/app_notification.dart';
import '../../../notifications/application/notifications_controller.dart';
import '../../../notifications/presentation/notification_navigation.dart';
import '../../../petitions/application/petition_action.dart';
import '../../../../core/widgets/user_text.dart';
import '../../../petitions/application/petitions_controller.dart';

/// Profile: who the resident is, how far the checks are, three counters and
/// the latest notifications. Language, demo tools, help and sign-out live on
/// the settings screen (the gear).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile),
        actions: [
          IconButton(
            onPressed: () => context.push('/profile/settings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settingsTitle,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.md),
        children: [
          if (user != null) ...[
            _Header(user: user),
            const SizedBox(height: DsSpacing.md),
          ],
          const _Counters(),
          if (user != null && nextCheckAction(user) != null) ...[
            const SizedBox(height: DsSpacing.md),
            _NextCheck(action: nextCheckAction(user)!),
          ],
          const SizedBox(height: DsSpacing.md),
          const _LatestNotifications(),
        ],
      ),
    );
  }
}

/// Circle with the brand mark, the e-mail (or the phone when there is no
/// e-mail) and one verification badge.
class _Header extends StatelessWidget {
  const _Header({required this.user});

  final AppUser user;

  /// E-mail, e-mail confirmed, phone confirmed and identity approved.
  static bool isVerified(AppUser user) =>
      user.emailVerified &&
      !user.needsPhoneVerification &&
      !user.needsKycVerification;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verified = isVerified(user);
    final colors = verified ? DsStatus.success : DsStatus.review;
    final main = user.email.isNotEmpty ? user.email : (user.phoneNumber ?? '-');
    final showPhone =
        user.email.isNotEmpty && user.phoneVerified && user.phoneNumber != null;

    return Column(
      children: [
        Container(
          width: DsSize.avatar,
          height: DsSize.avatar,
          decoration: const BoxDecoration(
            color: DsColors.brandTint,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const ExcludeSemantics(
            child: GesherBrandMark(
              size: DsSize.avatarMark,
              showWordmark: false,
            ),
          ),
        ),
        const SizedBox(height: DsSpacing.sm),
        Text(
          ltrIsolate(main),
          key: const Key('profile-main-line'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (showPhone) ...[
          const SizedBox(height: DsSpacing.xxs),
          Text(
            ltrIsolate(user.phoneNumber!),
            key: const Key('profile-phone-line'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: DsSpacing.xs),
        Chip(
          key: const Key('profile-badge'),
          avatar: ExcludeSemantics(
            child: Icon(
              verified ? Icons.verified_outlined : Icons.hourglass_empty,
              size: 16,
              color: colors.fg,
            ),
          ),
          label: Text(
            verified ? l10n.profileBadgeVerified : l10n.profileBadgeIncomplete,
          ),
          labelStyle: DsText.label.copyWith(color: colors.fg),
          backgroundColor: colors.bg,
          side: BorderSide.none,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

/// Three counters in a row; a tap leads to the list behind the number.
class _Counters extends ConsumerWidget {
  const _Counters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final petitions = ref.watch(petitionsControllerProvider);
    final complaints = ref.watch(complaintsControllerProvider);
    final reports = ref.watch(enforcementControllerProvider);
    // Drafts count: they are initiatives of the resident and sit in the list.
    final created = petitions.myPetitions.length;
    final requests = complaints.complaints.length + reports.reports.length;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Counter(
              key: const Key('counter-supported'),
              value: petitions.supportedCount,
              label: l10n.profileStatSupported,
              onTap: () {
                ref
                    .read(petitionsControllerProvider)
                    .setStatusFilter(PetitionStatusFilter.supported);
                context.go('/petitions');
              },
            ),
          ),
          const SizedBox(width: DsSpacing.xs),
          Expanded(
            child: _Counter(
              key: const Key('counter-created'),
              value: created,
              label: l10n.profileStatCreated,
              onTap: () => context.go('/requests?filter=petitions'),
            ),
          ),
          const SizedBox(width: DsSpacing.xs),
          Expanded(
            child: _Counter(
              key: const Key('counter-requests'),
              value: requests,
              label: l10n.profileStatRequests,
              // Complaints and violation reports together.
              onTap: () => context.go('/requests?filter=reports'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({
    super.key,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label: $value',
      excludeSemantics: true,
      onTap: onTap,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(DsRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DsSpacing.xs,
              vertical: DsSpacing.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ltrIsolate('$value'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: DsSpacing.xxs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The next check to pass, with one button; the same rule as on the
/// initiative card. Not shown once everything is passed.
class _NextCheck extends StatelessWidget {
  const _NextCheck({required this.action});

  final PetitionAction action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (action == PetitionAction.needEmail) {
      return AppSectionCard(
        key: const Key('profile-checks'),
        title: l10n.secureVerificationTitle,
        child: AppInfoBanner(
          message: l10n.emailVerificationPending,
          icon: Icons.mark_email_unread_outlined,
        ),
      );
    }
    final isPhone = action == PetitionAction.needPhone;
    return AppSectionCard(
      key: const Key('profile-checks'),
      title: l10n.secureVerificationTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(isPhone ? l10n.profileNeedPhone : l10n.profileNeedKyc),
          const SizedBox(height: DsSpacing.sm),
          FilledButton(
            onPressed: () =>
                context.push(isPhone ? '/auth/verify-phone' : '/auth/kyc'),
            child: Text(isPhone ? l10n.verifyPhoneAction : l10n.startKycAction),
          ),
        ],
      ),
    );
  }
}

/// Header "Notifications" with "All", the three latest ones, or one line.
class _LatestNotifications extends ConsumerWidget {
  const _LatestNotifications();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = [...ref.watch(notificationsControllerProvider).items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final latest = items.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.inbox,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.push('/home/inbox'),
              child: Text(l10n.homeSeeAll),
            ),
          ],
        ),
        const SizedBox(height: DsSpacing.xs),
        if (latest.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DsSpacing.sm),
            child: Text(
              l10n.profileNoNotifications,
              key: const Key('profile-no-notifications'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          for (final item in latest) ...[
            _NotificationRow(item: item),
            const SizedBox(height: DsSpacing.xs),
          ],
      ],
    );
  }
}

class _NotificationRow extends ConsumerWidget {
  const _NotificationRow({required this.item});

  final AppNotification item;

  static IconData iconOf(AppNotification item) {
    final link = item.deepLink ?? '';
    if (link.startsWith('/petitions')) return Icons.how_to_vote_outlined;
    if (link.startsWith('/complaints')) return Icons.report_problem_outlined;
    if (link.startsWith('/enforcement')) return Icons.local_police_outlined;
    return Icons.notifications_none;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hasDeepLink = item.deepLink != null && item.deepLink!.isNotEmpty;
    final date = ltrIsolate(
      formatShortDate(
        item.createdAt,
        Localizations.localeOf(context).languageCode,
      ),
    );

    return Semantics(
      button: true,
      label: item.title.of(context),
      hint: hasDeepLink ? l10n.openNotificationAction : date,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(DsRadius.lg),
          // Same as on the notifications screen: mark as read, then follow the link.
          onTap: () {
            ref.read(notificationsControllerProvider).markAsRead(item.id);
            if (hasDeepLink) {
              openNotificationDeepLink(context, item);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(DsSpacing.sm),
            child: Row(
              children: [
                Icon(iconOf(item), color: DsColors.brand),
                const SizedBox(width: DsSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserText(
                        item.title.of(context),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(date, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                if (!item.isRead)
                  const ExcludeSemantics(
                    child: Icon(Icons.circle, size: 8, color: DsColors.brand),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
