import '../../../core/models/petition_attachment.dart';
import '../../../core/models/localized_text.dart';

/// One passed step of a petition: the status it entered and when (seed >= 1.8.0).
class PetitionStatusEntry {
  const PetitionStatusEntry({required this.status, required this.at});

  final String status;
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'status': status,
    'at': at.toUtc().toIso8601String(),
  };

  /// Returns null for a broken record (no status or no readable date).
  static PetitionStatusEntry? tryParse(Object? json) {
    if (json is! Map) {
      return null;
    }
    final status = json['status'];
    final at = DateTime.tryParse(json['at'] as String? ?? '');
    if (status is! String || status.isEmpty || at == null) {
      return null;
    }
    return PetitionStatusEntry(status: status, at: at);
  }
}

class Petition {
  const Petition({
    required this.id,
    required this.title,
    required this.summary,
    required this.status,
    required this.signatureCount,
    required this.signatureGoal,
    required this.isOwnedByCurrentUser,
    this.signedByCurrentUser = false,
    this.attachments = const [],
    this.submittedAt,
    this.category,
    this.coverImage,
    this.officialResponse,
    this.rejectionReason,
    this.moderationNote,
    this.number,
    this.district,
    this.collectUntil,
    this.statusHistory = const [],
    this.address,
    this.latitude,
    this.longitude,
    this.draftStep,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText summary;
  final String status;
  final int signatureCount;
  final int signatureGoal;
  final bool isOwnedByCurrentUser;
  final bool signedByCurrentUser;
  final List<PetitionAttachment> attachments;

  /// From seed >= 1.7.0; null for legacy records.
  final DateTime? submittedAt;

  /// Seed key such as `blagoustroystvo` or `transport`; null if not set.
  final String? category;

  /// Path relative to the media folder, e.g. `media/p1-park-lighting.png`.
  final String? coverImage;

  /// Municipality answer, rejection reason and moderator note (per language).
  final LocalizedText? officialResponse;
  final LocalizedText? rejectionReason;
  final LocalizedText? moderationNote;

  /// From seed >= 1.8.0: public number such as `2026-0001`.
  final String? number;

  /// From seed >= 1.8.0: neighbourhood, per language.
  final LocalizedText? district;

  /// From seed >= 1.8.0: last day of the signature collection.
  final DateTime? collectUntil;

  /// From seed >= 1.8.0: dates of the passed steps, oldest first.
  final List<PetitionStatusEntry> statusHistory;

  /// Written by the creation wizard (stage 4.4): address or landmark, device
  /// coordinates and, for a draft, the wizard step (0-3) to open it on.
  final String? address;
  final double? latitude;
  final double? longitude;
  final int? draftStep;

  bool get isDraft => status == 'draft';

  /// Date of the last change of status: the newest history entry, else the
  /// submission date; null for records without any date.
  DateTime? get lastChangedAt {
    DateTime? latest = submittedAt;
    for (final entry in statusHistory) {
      if (latest == null || entry.at.isAfter(latest)) {
        latest = entry.at;
      }
    }
    return latest;
  }

  double get signatureProgress {
    if (signatureGoal <= 0) {
      return 0;
    }
    return (signatureCount / signatureGoal).clamp(0, 1);
  }

  Petition copyWith({int? signatureCount, bool? signedByCurrentUser}) {
    return Petition(
      id: id,
      title: title,
      summary: summary,
      status: status,
      signatureCount: signatureCount ?? this.signatureCount,
      signatureGoal: signatureGoal,
      isOwnedByCurrentUser: isOwnedByCurrentUser,
      signedByCurrentUser: signedByCurrentUser ?? this.signedByCurrentUser,
      attachments: attachments,
      submittedAt: submittedAt,
      category: category,
      coverImage: coverImage,
      officialResponse: officialResponse,
      rejectionReason: rejectionReason,
      moderationNote: moderationNote,
      number: number,
      district: district,
      collectUntil: collectUntil,
      statusHistory: statusHistory,
      address: address,
      latitude: latitude,
      longitude: longitude,
      draftStep: draftStep,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title.toJson(),
      'summary': summary.toJson(),
      'status': status,
      'signatureCount': signatureCount,
      'signatureGoal': signatureGoal,
      'isOwnedByCurrentUser': isOwnedByCurrentUser,
      'signedByCurrentUser': signedByCurrentUser,
      'attachments': attachments.map((item) => item.toJson()).toList(),
      if (submittedAt != null)
        'submittedAt': submittedAt!.toUtc().toIso8601String(),
      if (category != null) 'category': category,
      if (coverImage != null) 'coverImage': coverImage,
      if (officialResponse != null)
        'officialResponse': officialResponse!.toJson(),
      if (rejectionReason != null) 'rejectionReason': rejectionReason!.toJson(),
      if (moderationNote != null) 'moderationNote': moderationNote!.toJson(),
      if (number != null) 'number': number,
      if (district != null) 'district': district!.toJson(),
      if (collectUntil != null) 'collectUntil': _dateOnly(collectUntil!),
      if (statusHistory.isNotEmpty)
        'statusHistory': statusHistory.map((item) => item.toJson()).toList(),
      if (address != null) 'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (draftStep != null) 'draftStep': draftStep,
    };
  }

  factory Petition.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'] as List<dynamic>?;
    final rawHistory = json['statusHistory'] as List<dynamic>?;
    return Petition(
      id: json['id'] as String,
      title: LocalizedText.fromJson(json['title']),
      summary: LocalizedText.fromJson(json['summary']),
      status: json['status'] as String,
      signatureCount: json['signatureCount'] as int? ?? 0,
      signatureGoal: json['signatureGoal'] as int? ?? 500,
      isOwnedByCurrentUser: json['isOwnedByCurrentUser'] as bool? ?? false,
      signedByCurrentUser: json['signedByCurrentUser'] as bool? ?? false,
      submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? ''),
      category: _nonEmpty(json['category']),
      coverImage: _nonEmpty(json['coverImage']),
      officialResponse: LocalizedText.fromJsonOrNull(json['officialResponse']),
      rejectionReason: LocalizedText.fromJsonOrNull(json['rejectionReason']),
      moderationNote: LocalizedText.fromJsonOrNull(json['moderationNote']),
      number: _nonEmpty(json['number']),
      district: LocalizedText.fromJsonOrNull(json['district']),
      collectUntil: DateTime.tryParse(json['collectUntil'] as String? ?? ''),
      address: _nonEmpty(json['address']),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      draftStep: json['draftStep'] as int?,
      statusHistory: rawHistory == null
          ? const []
          : [
              for (final item in rawHistory)
                if (PetitionStatusEntry.tryParse(item) case final entry?) entry,
            ],
      attachments: rawAttachments == null
          ? const []
          : rawAttachments
                .map(
                  (item) =>
                      PetitionAttachment.fromJson(item as Map<String, dynamic>),
                )
                .toList(),
    );
  }

  /// `yyyy-MM-dd`: the collection end is a calendar day, not a moment, so it
  /// must not shift with the time zone.
  static String _dateOnly(DateTime date) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)}';
  }

  static String? _nonEmpty(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;
}
