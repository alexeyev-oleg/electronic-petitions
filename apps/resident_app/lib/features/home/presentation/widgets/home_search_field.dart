import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../petitions/application/petitions_controller.dart';

/// "Find an initiative": looks like the search field of the Initiatives tab,
/// but is a button: a tap opens that tab with the cursor in its search field.
/// A query already typed there is shown here and carried back.
class HomeSearchField extends ConsumerWidget {
  const HomeSearchField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final query = ref.watch(petitionsControllerProvider).searchQuery;
    final empty = query.trim().isEmpty;

    return Semantics(
      button: true,
      label: l10n.homeSearchHint,
      value: empty ? null : query,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(DsRadius.md),
        onTap: () {
          ref.read(petitionsSearchFocusRequestProvider.notifier).state = true;
          context.go('/petitions');
        },
        child: InputDecorator(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search)),
          child: Text(
            empty ? l10n.homeSearchHint : query,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DsText.body.copyWith(
              color: empty ? DsColors.textSecondary : DsColors.text,
            ),
          ),
        ),
      ),
    );
  }
}
