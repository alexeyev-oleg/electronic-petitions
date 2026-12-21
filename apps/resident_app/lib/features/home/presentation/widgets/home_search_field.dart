import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../petitions/application/petitions_controller.dart';

/// "Find an initiative": looks like the search field of the Initiatives tab,
/// but is a button: a tap opens that tab with the cursor in its search field.
/// Each entry from Home starts a new search: the old query is cleared, and
/// this field always shows the hint.
class HomeSearchField extends ConsumerWidget {
  const HomeSearchField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.homeSearchHint,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(DsRadius.md),
        onTap: () {
          ref.read(petitionsControllerProvider).setSearchQuery('');
          ref.read(petitionsSearchFocusRequestProvider.notifier).state = true;
          context.go('/petitions');
        },
        child: InputDecorator(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search)),
          child: Text(
            l10n.homeSearchHint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DsText.body.copyWith(color: DsColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
