import '../../../core/models/media_attachment.dart';
import '../../../core/models/localized_text.dart';

class EnforcementReport {
  const EnforcementReport({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.locationLabel,
    required this.geoMismatch,
    required this.trustLabel,
    this.latitude,
    this.longitude,
    this.mediaAttachments = const [],
    this.submittedAt,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final String status;
  final LocalizedText locationLabel;
  final bool geoMismatch;
  final String trustLabel;
  final double? latitude;
  final double? longitude;
  final List<MediaAttachment> mediaAttachments;

  /// When the report was sent; null for old records without a date.
  final DateTime? submittedAt;

  bool get hasMedia => mediaAttachments.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title.toJson(),
      'description': description.toJson(),
      'status': status,
      'locationLabel': locationLabel.toJson(),
      'geoMismatch': geoMismatch,
      'trustLabel': trustLabel,
      'latitude': latitude,
      'longitude': longitude,
      'mediaAttachments': mediaAttachments
          .map((item) => item.toJson())
          .toList(),
      if (submittedAt != null)
        'submittedAt': submittedAt!.toUtc().toIso8601String(),
    };
  }

  factory EnforcementReport.fromJson(Map<String, dynamic> json) {
    final media = json['mediaAttachments'] as List<dynamic>? ?? const [];
    return EnforcementReport(
      id: json['id'] as String,
      title: LocalizedText.fromJson(json['title']),
      description: LocalizedText.fromJson(json['description']),
      status: json['status'] as String,
      locationLabel: LocalizedText.fromJson(json['locationLabel']),
      geoMismatch: json['geoMismatch'] as bool? ?? false,
      trustLabel: json['trustLabel'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      mediaAttachments: media
          .map((item) => MediaAttachment.fromJson(item as Map<String, dynamic>))
          .toList(),
      submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? ''),
    );
  }
}
