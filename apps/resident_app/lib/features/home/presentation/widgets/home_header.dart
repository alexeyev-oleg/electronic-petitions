import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/gesher_brand_mark.dart';
import '../../../notifications/application/notifications_controller.dart';

/// Top of the home screen: the brand ("G." and G.E.S.H.E.R.) and the bell with
/// the number of unread notifications. The bell sits at the end of the row, so
/// it is on the left in Hebrew and Arabic.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unread = ref
        .watch(notificationsControllerProvider)
        .items
        .where((item) => !item.isRead)
        .length;

    return Row(
      children: [
        ExcludeSemantics(
          child: Row(
            textDirection:
                TextDirection.ltr, // the brand always reads G. then name
            children: [
              const GesherBrandMark(size: 32, showWordmark: false),
              const SizedBox(width: DsSpacing.xs),
              Text(
                'G.E.S.H.E.R.',
                // without this the final dot jumps to the start in he/ar (bidi)
                textDirection: TextDirection.ltr,
                style: DsText.cardTitle.copyWith(
                  color: DsColors.text,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Semantics(
          button: true,
          label: unread > 0
              ? l10n.notificationsUnreadLabel(unread)
              : l10n.inbox,
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(DsRadius.pill),
            onTap: () => context.push('/home/inbox'),
            child: SizedBox.square(
              dimension: DsSize.touchApp,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.notifications_outlined, size: 26),
                  if (unread > 0)
                    PositionedDirectional(
                      top: 4,
                      end: 4,
                      child: _UnreadBadge(count: unread),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DsColors.action,
        borderRadius: BorderRadius.circular(DsRadius.pill),
        border: Border.all(color: DsColors.surface, width: 2),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: DsText.caption.copyWith(
          color: DsColors.onAction,
          fontSize: 11,
          height: 1.1,
        ),
      ),
    );
  }
}
