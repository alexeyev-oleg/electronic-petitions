import 'dart:async';

import '../../../core/mock/mock_id_helper.dart';
import '../../../core/mock/mock_local_store.dart';
import '../../../core/models/petition_attachment.dart';
import 'petition.dart';
import 'petition_form_data.dart';
import 'petitions_repository.dart';
import '../../../core/models/localized_text.dart';

class MockPetitionsRepository implements PetitionsRepository {
  MockPetitionsRepository(this._store);

  final MockLocalStore _store;

  @override
  Future<Petition> createPetition(
    PetitionFormData data, {
    String? draftId,
  }) async {
    if (!data.isCompleteForSubmit) {
      throw ArgumentError('petition_incomplete');
    }
    _validateAttachments(data.attachments);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final items = await _store.readPetitions();
    final now = DateTime.now().toUtc();
    final old = draftId == null
        ? null
        : items.where((item) => item.id == draftId).firstOrNull;
    final created = _build(
      data,
      id: old?.id ?? MockIdHelper.nextId('p', items.map((item) => item.id)),
      status: 'moderation_review',
      number: old?.number ?? _nextNumber(items, now),
      at: now,
      history: [PetitionStatusEntry(status: 'moderation_review', at: now)],
    );
    await _store.savePetitions(
      old == null
          ? [created, ...items]
          : [
              for (final item in items)
                if (item.id == old.id) created else item,
            ],
    );
    return created;
  }

  @override
  Future<Petition> saveDraft(PetitionFormData data) async {
    _validateAttachments(data.attachments);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final items = await _store.readPetitions();
    final now = DateTime.now().toUtc();
    final created = _build(
      data,
      id: MockIdHelper.nextId('p', items.map((item) => item.id)),
      status: 'draft',
      number: _nextNumber(items, now),
      at: now,
      history: [PetitionStatusEntry(status: 'draft', at: now)],
    );
    await _store.savePetitions([created, ...items]);
    return created;
  }

  @override
  Future<Petition> updateDraft(String draftId, PetitionFormData data) async {
    _validateAttachments(data.attachments);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final items = await _store.readPetitions();
    final index = items.indexWhere((item) => item.id == draftId);
    if (index == -1 || !items[index].isDraft) {
      throw StateError('Draft not found');
    }
    final old = items[index];
    final updated = _build(
      data,
      id: old.id,
      status: 'draft',
      number: old.number,
      at: old.submittedAt ?? DateTime.now().toUtc(),
      history: old.statusHistory,
    );
    final all = [...items];
    all[index] = updated;
    await _store.savePetitions(all);
    return updated;
  }

  @override
  Future<void> deleteDraft(String draftId) async {
    final items = await _store.readPetitions();
    await _store.savePetitions([
      for (final item in items)
        if (!(item.id == draftId && item.isDraft)) item,
    ]);
  }

  Petition _build(
    PetitionFormData data, {
    required String id,
    required String status,
    required String? number,
    required DateTime at,
    required List<PetitionStatusEntry> history,
  }) {
    final address = data.address.trim();
    return Petition(
      id: id,
      title: LocalizedText.user(data.title.trim()),
      summary: LocalizedText.user(data.summary.trim()),
      status: status,
      signatureCount: 0,
      signatureGoal: 500,
      isOwnedByCurrentUser: true,
      attachments: List<PetitionAttachment>.from(data.attachments),
      submittedAt: at,
      category: data.category,
      coverImage: data.coverImage,
      number: number,
      district: data.district,
      statusHistory: history,
      address: address.isEmpty ? null : address,
      latitude: data.latitude,
      longitude: data.longitude,
      draftStep: status == 'draft' ? data.step : null,
    );
  }

  /// Public number `year-0001`: one more than the highest of that year.
  String _nextNumber(List<Petition> items, DateTime now) {
    final prefix = '${now.year}-';
    var highest = 0;
    for (final item in items) {
      final number = item.number;
      if (number != null && number.startsWith(prefix)) {
        final value = int.tryParse(number.substring(prefix.length)) ?? 0;
        if (value > highest) {
          highest = value;
        }
      }
    }
    return '$prefix${(highest + 1).toString().padLeft(4, '0')}';
  }

  @override
  Future<Petition> signPetition(String petitionId) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final items = await _store.readPetitions();
    final index = items.indexWhere((item) => item.id == petitionId);
    if (index == -1) {
      throw StateError('Petition not found');
    }

    final petition = items[index];
    if (petition.signedByCurrentUser) {
      return petition;
    }

    final updatedPetition = petition.copyWith(
      signatureCount: petition.signatureCount + 1,
      signedByCurrentUser: true,
    );
    final updated = [...items];
    updated[index] = updatedPetition;
    await _store.savePetitions(updated);
    return updatedPetition;
  }

  @override
  Future<Petition?> fetchPetitionById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final items = await _store.readPetitions();
    for (final item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  @override
  Future<List<Petition>> fetchPetitions() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return _store.fetchPetitions();
  }

  @override
  Future<List<Petition>> fetchMyPetitions() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final items = await _store.readPetitions();
    return items.where((item) => item.isOwnedByCurrentUser).toList();
  }

  void _validateAttachments(List<PetitionAttachment> attachments) {
    final limitError = PetitionAttachment.validateAttachmentCount(
      attachments.length,
    );
    if (limitError != null) {
      throw ArgumentError(limitError);
    }

    for (final attachment in attachments) {
      final kindError = PetitionAttachment.validateKind(attachment.kind);
      if (kindError != null) {
        throw ArgumentError(kindError);
      }
    }
  }
}
