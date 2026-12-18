import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/mock/mock_local_store.dart';
import 'mock_petitions_repository.dart';
import 'petition.dart';
import 'petition_form_data.dart';
import 'petitions_repository.dart';

enum PetitionStatusFilter {
  all,
  published,
  inReview,
  draft,

  /// Initiatives the resident has signed.
  supported,
}

/// Set by the home search field: the Initiatives tab then puts the cursor in
/// its search field (and clears the flag).
final petitionsSearchFocusRequestProvider = StateProvider<bool>((ref) => false);

/// Most signed first, by the share of the goal: published only, at most [limit].
List<Petition> recommendPetitions(List<Petition> petitions, {int limit = 5}) {
  double share(Petition p) =>
      p.signatureGoal <= 0 ? 0 : p.signatureCount / p.signatureGoal;
  final published =
      [
        for (final petition in petitions)
          if (petition.status.toLowerCase().trim() == 'published') petition,
      ]..sort((a, b) {
        final byShare = share(b).compareTo(share(a));
        return byShare != 0
            ? byShare
            : b.signatureCount.compareTo(a.signatureCount);
      });
  return published.take(limit).toList();
}

final petitionsRepositoryProvider = Provider<PetitionsRepository>(
  (ref) => MockPetitionsRepository(ref.watch(mockLocalStoreProvider)),
);

final petitionsControllerProvider = ChangeNotifierProvider<PetitionsController>(
  (ref) =>
      PetitionsController(repository: ref.watch(petitionsRepositoryProvider))
        ..load(),
);

class PetitionsController extends ChangeNotifier {
  PetitionsController({required PetitionsRepository repository})
    : _repository = repository;

  final PetitionsRepository _repository;

  List<Petition> _petitions = const [];
  bool _isLoading = false;
  bool _hasLoadError = false;
  String _searchQuery = '';
  PetitionStatusFilter _statusFilter = PetitionStatusFilter.all;

  List<Petition> get petitions => _petitions;
  bool get isLoading => _isLoading;
  bool get hasLoadError => _hasLoadError;
  String get searchQuery => _searchQuery;
  PetitionStatusFilter get statusFilter => _statusFilter;
  List<Petition> get myPetitions =>
      _petitions.where((item) => item.isOwnedByCurrentUser).toList();
  int get supportedCount =>
      _petitions.where((item) => item.signedByCurrentUser).length;

  List<Petition> get filteredPetitions {
    final query = _searchQuery.trim().toLowerCase();
    return [
      for (final petition in _petitions)
        if (_matchesFilter(petition) &&
            (query.isEmpty ||
                petition.title.contains(query) ||
                petition.summary.contains(query)))
          petition,
    ];
  }

  bool _matchesFilter(Petition petition) {
    final status = petition.status.toLowerCase();
    switch (_statusFilter) {
      case PetitionStatusFilter.all:
        return true;
      case PetitionStatusFilter.published:
        return status.contains('published');
      case PetitionStatusFilter.inReview:
        return status.contains('moderation') || status.contains('review');
      case PetitionStatusFilter.draft:
        return status.contains('draft');
      case PetitionStatusFilter.supported:
        return petition.signedByCurrentUser;
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setStatusFilter(PetitionStatusFilter filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _hasLoadError = false;
    notifyListeners();

    try {
      _petitions = await _repository.fetchPetitions();
    } catch (_) {
      _hasLoadError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Petition? findById(String id) {
    for (final item in _petitions) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  Future<Petition> createPetition(
    PetitionFormData data, {
    String? draftId,
  }) async {
    final created = await _repository.createPetition(data, draftId: draftId);
    _replaceOrAdd(created);
    return created;
  }

  /// Saves the wizard as a draft: a new one, or [draftId] updated.
  Future<Petition> saveDraft(PetitionFormData data, {String? draftId}) async {
    final saved = draftId == null
        ? await _repository.saveDraft(data)
        : await _repository.updateDraft(draftId, data);
    _replaceOrAdd(saved);
    return saved;
  }

  Future<void> deleteDraft(String draftId) async {
    await _repository.deleteDraft(draftId);
    _petitions = [
      for (final item in _petitions)
        if (item.id != draftId) item,
    ];
    notifyListeners();
  }

  void _replaceOrAdd(Petition petition) {
    final exists = _petitions.any((item) => item.id == petition.id);
    _petitions = exists
        ? [
            for (final item in _petitions)
              if (item.id == petition.id) petition else item,
          ]
        : [petition, ..._petitions];
    notifyListeners();
  }

  Future<Petition?> signPetition(String petitionId) async {
    try {
      final updated = await _repository.signPetition(petitionId);
      _petitions = [
        for (final item in _petitions)
          if (item.id == petitionId) updated else item,
      ];
      notifyListeners();
      return updated;
    } catch (_) {
      return null;
    }
  }
}
