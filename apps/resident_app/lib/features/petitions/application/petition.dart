import '../../../core/models/petition_attachment.dart';
import '../../../core/models/localized_text.dart';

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

  double get signatureProgress {
    if (signatureGoal <= 0) {
      return 0;
    }
    return (signatureCount / signatureGoal).clamp(0, 1);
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
    };
  }

  factory Petition.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'] as List<dynamic>?;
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
}
