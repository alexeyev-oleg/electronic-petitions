import 'petition.dart';
import 'petition_form_data.dart';

abstract class PetitionsRepository {
  Future<List<Petition>> fetchPetitions();
  Future<List<Petition>> fetchMyPetitions();
  Future<Petition?> fetchPetitionById(String id);

  /// Sends the initiative to moderation (status `moderation_review`). With
  /// [draftId] the draft record becomes the submitted initiative.
  Future<Petition> createPetition(PetitionFormData data, {String? draftId});

  /// A new draft; the data may be incomplete.
  Future<Petition> saveDraft(PetitionFormData data);
  Future<Petition> updateDraft(String draftId, PetitionFormData data);
  Future<void> deleteDraft(String draftId);
  Future<Petition> signPetition(String petitionId);
}
