import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/mock/mock_local_store.dart';
import '../../../core/models/petition_attachment.dart';
import 'mock_petitions_repository.dart';
import 'petition.dart';
import 'petitions_repository.dart';

enum PetitionStatusFilter {
  all,
  published,
  inReview,
  draft,
}

/// Set by the home search field: the Initiatives tab then puts the cursor in
/// its search field (and clears the flag).
final petitionsSearchFocusRequestProvider = StateProvider<bool>((ref) => false);

/// Most signed first, by the share of the goal: published only, at most [limit].
List<Petition> recommendPetitions(List<Petition> petitions, {int limit = 5}) {
  double share(Petition p) =>
      p.signatureGoal <= 0 ? 0 : p.signatureCount / p.signatureGoal;
  final published = [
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
  (ref) => PetitionsController(
    repository: ref.watch(petitionsRepositoryProvider),
  )..load(),
);

class PetitionsController extends ChangeNotifier {
  PetitionsController({
    required PetitionsRepository repository,
  }) : _repository = repository;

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

  Future<Petition> createPetition({
    required String title,
    required String summary,
    List<PetitionAttachment> attachments = const [],
  }) async {
    final created = await _repository.createPetition(
      title: title,
      summary: summary,
      attachments: attachments,
    );
    _petitions = [created, ..._petitions];
    notifyListeners();
    return created;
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
