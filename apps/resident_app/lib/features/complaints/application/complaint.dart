import '../../../core/models/media_attachment.dart';
import '../../../core/models/localized_text.dart';

class Complaint {
  const Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.locationLabel,
    this.latitude,
    this.longitude,
    this.geoMismatch = false,
    this.mediaAttachments = const [],
    this.submittedAt,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final String status;
  final LocalizedText locationLabel;
  final double? latitude;
  final double? longitude;
  final bool geoMismatch;
  final List<MediaAttachment> mediaAttachments;

  /// When the complaint was sent; null for old records without a date.
  final DateTime? submittedAt;

  bool get hasMedia => mediaAttachments.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title.toJson(),
      'description': description.toJson(),
      'status': status,
      'locationLabel': locationLabel.toJson(),
      'latitude': latitude,
      'longitude': longitude,
      'geoMismatch': geoMismatch,
      'mediaAttachments': mediaAttachments
          .map((item) => item.toJson())
          .toList(),
      if (submittedAt != null)
        'submittedAt': submittedAt!.toUtc().toIso8601String(),
    };
  }

  factory Complaint.fromJson(Map<String, dynamic> json) {
    final media = json['mediaAttachments'] as List<dynamic>? ?? const [];
    return Complaint(
      id: json['id'] as String,
      title: LocalizedText.fromJson(json['title']),
      description: LocalizedText.fromJson(json['description']),
      status: json['status'] as String,
      locationLabel: LocalizedText.fromJson(json['locationLabel']),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      geoMismatch: json['geoMismatch'] as bool? ?? false,
      mediaAttachments: media
          .map((item) => MediaAttachment.fromJson(item as Map<String, dynamic>))
          .toList(),
      submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? ''),
    );
  }
}
