import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_localizations.dart';
import '../../../../app/theme/design_tokens.dart';
import '../../../../core/widgets/app_list_item_card.dart';
import '../../../../core/widgets/app_list_state_view.dart';
import '../../application/petitions_controller.dart';

class PetitionsListScreen extends ConsumerStatefulWidget {
  const PetitionsListScreen({super.key});

  @override
  ConsumerState<PetitionsListScreen> createState() =>
      _PetitionsListScreenState();
}

class _PetitionsListScreenState extends ConsumerState<PetitionsListScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(petitionsControllerProvider).searchQuery;
    // Opened from the home search field: put the cursor in the search field.
    WidgetsBinding.instance.addPostFrameCallback((_) => _takeFocusRequest());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _takeFocusRequest() {
    if (!mounted || !ref.read(petitionsSearchFocusRequestProvider)) {
      return;
    }
    ref.read(petitionsSearchFocusRequestProvider.notifier).state = false;
    _searchController.text = ref.read(petitionsControllerProvider).searchQuery;
    _searchController.selection = TextSelection.collapsed(
      offset: _searchController.text.length,
    );
    _searchFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(petitionsSearchFocusRequestProvider, (_, requested) {
      if (requested) {
        // After the frame that switches the tab: an offstage field cannot focus.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _takeFocusRequest(),
        );
      }
    });
    final controller = ref.watch(petitionsControllerProvider);
    final petitions = controller.filteredPetitions;
    // "Supported by me" with nothing in it and nothing typed in the search: the
    // resident has not supported anything yet, which is not "no results".
    final noneSupported =
        controller.statusFilter == PetitionStatusFilter.supported &&
        controller.searchQuery.trim().isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.petitions),
        actions: [
          IconButton(
            onPressed: () => context.push('/petitions/create'),
            icon: const Icon(Icons.add),
            tooltip: l10n.createPetition,
          ),
          IconButton(
            onPressed: () => context.go('/requests?filter=petitions'),
            icon: const Icon(Icons.folder_copy_outlined),
            tooltip: l10n.myPetitions,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DsSpacing.md,
              DsSpacing.md,
              DsSpacing.md,
              DsSpacing.sm,
            ),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              onChanged: ref.read(petitionsControllerProvider).setSearchQuery,
              decoration: InputDecoration(
                labelText: l10n.searchPetitions,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: DsSpacing.md),
              children: [
                _FilterChip(
                  label: l10n.filterAll,
                  selected: controller.statusFilter == PetitionStatusFilter.all,
                  onSelected: () => ref
                      .read(petitionsControllerProvider)
                      .setStatusFilter(PetitionStatusFilter.all),
                ),
                _FilterChip(
                  label: l10n.filterPublished,
                  selected:
                      controller.statusFilter == PetitionStatusFilter.published,
                  onSelected: () => ref
                      .read(petitionsControllerProvider)
                      .setStatusFilter(PetitionStatusFilter.published),
                ),
                _FilterChip(
                  label: l10n.filterInReview,
                  selected:
                      controller.statusFilter == PetitionStatusFilter.inReview,
                  onSelected: () => ref
                      .read(petitionsControllerProvider)
                      .setStatusFilter(PetitionStatusFilter.inReview),
                ),
                _FilterChip(
                  label: l10n.filterDraft,
                  selected:
                      controller.statusFilter == PetitionStatusFilter.draft,
                  onSelected: () => ref
                      .read(petitionsControllerProvider)
                      .setStatusFilter(PetitionStatusFilter.draft),
                ),
                _FilterChip(
                  label: l10n.filterSupported,
                  selected:
                      controller.statusFilter == PetitionStatusFilter.supported,
                  onSelected: () => ref
                      .read(petitionsControllerProvider)
                      .setStatusFilter(PetitionStatusFilter.supported),
                ),
              ],
            ),
          ),
          const SizedBox(height: DsSpacing.sm),
          Expanded(
            child: AppListStateView(
              isLoading: controller.isLoading,
              hasLoadError: controller.hasLoadError,
              isEmpty: petitions.isEmpty,
              emptyMessage: noneSupported
                  ? l10n.petitionsEmptySupported
                  : l10n.noPetitionsMatch,
              emptyActionLabel: noneSupported
                  ? l10n.petitionsBrowse
                  : l10n.createPetition,
              onEmptyAction: noneSupported
                  ? () => ref
                        .read(petitionsControllerProvider)
                        .setStatusFilter(PetitionStatusFilter.all)
                  : () => context.push('/petitions/create'),
              onRetry: () => ref.read(petitionsControllerProvider).load(),
              child: ListView.separated(
                padding: const EdgeInsets.all(DsSpacing.md),
                itemCount: petitions.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: DsSpacing.sm),
                itemBuilder: (context, index) {
                  final petition = petitions[index];
                  return AppListItemCard(
                    title: petition.title.of(context),
                    subtitle:
                        '${l10n.signatureCountLabel}: ${petition.signatureCount}',
                    status: petition.status,
                    onTap: () => context.push(
                      petition.isDraft && petition.isOwnedByCurrentUser
                          ? '/petitions/create?draft=${petition.id}'
                          : '/petitions/${petition.id}',
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatefulWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  State<_FilterChip> createState() => _FilterChipState();
}

class _FilterChipState extends State<_FilterChip> {
  @override
  void initState() {
    super.initState();
    if (widget.selected) _bringIntoView();
  }

  @override
  void didUpdateWidget(_FilterChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) _bringIntoView();
  }

  // A filter chosen from outside (the "Supported" counter of the profile) may
  // sit off screen in the row; bring it into view.
  void _bringIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: const Duration(milliseconds: 200),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: DsSpacing.sm),
      child: FilterChip(
        label: Text(widget.label),
        selected: widget.selected,
        onSelected: (_) => widget.onSelected(),
      ),
    );
  }
}
