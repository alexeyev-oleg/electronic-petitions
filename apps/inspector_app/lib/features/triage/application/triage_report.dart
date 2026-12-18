import '../../../core/models/localized_text.dart';

class TriageReport {
  const TriageReport({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.locationLabel,
    required this.geoMismatch,
    required this.trustLabel,
    required this.submittedAt,
    this.latitude,
    this.longitude,
    this.coverImage,
    this.actionNote,
    this.oversightNote,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final String status;
  final LocalizedText locationLabel;
  final bool geoMismatch;
  final String trustLabel;
  final DateTime submittedAt;
  final double? latitude;
  final double? longitude;

  /// Asset path of the report photo (demo data: `assets/mock/media/e1-….png`), null when the report has none.
  final String? coverImage;
  final LocalizedText? actionNote;
  final LocalizedText? oversightNote;

  bool get hasPhoto => coverImage != null && coverImage!.isNotEmpty;

  /// The address can be opened in a navigation app only when the report has coordinates.
  bool get hasCoordinates => latitude != null && longitude != null;

  bool get canApplyTriageActions {
    final normalized = status.toLowerCase();
    return normalized.contains('triage') || normalized.contains('review');
  }

  bool get canValidateOutcome {
    final normalized = status.toLowerCase();
    return normalized.contains('dispatch') ||
        normalized.contains('field_in_progress');
  }

  bool get canStartFieldVisit => status.toLowerCase().contains('dispatch_task');

  bool get isDispatchQueueItem {
    final normalized = status.toLowerCase();
    return normalized.contains('dispatch') ||
        normalized.contains('field_in_progress') ||
        normalized.contains('validated');
  }

  /// Belongs to the "New reports" queue: still waiting for a triage decision.
  /// A report that went to a field visit or was closed ("not confirmed",
  /// merged) has left the queue.
  bool get isTriageQueueItem => canApplyTriageActions && !isDispatchQueueItem;

  bool get isClosed {
    final normalized = status.toLowerCase();
    return normalized.contains('invalid') ||
        normalized.contains('merged') ||
        normalized.contains('validated');
  }

  TriageReport copyWith({
    String? status,
    String? actionNote,
    String? oversightNote,
  }) {
    return TriageReport(
      id: id,
      title: title,
      description: description,
      status: status ?? this.status,
      locationLabel: locationLabel,
      geoMismatch: geoMismatch,
      trustLabel: trustLabel,
      submittedAt: submittedAt,
      latitude: latitude,
      longitude: longitude,
      coverImage: coverImage,
      // Notes typed by the inspector are stored as user text (one language).
      actionNote: actionNote != null
          ? LocalizedText.user(actionNote)
          : this.actionNote,
      oversightNote: oversightNote != null
          ? LocalizedText.user(oversightNote)
          : this.oversightNote,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title.toJson(),
      'description': description.toJson(),
      'status': status,
      'locationLabel': locationLabel.toJson(),
      'geoMismatch': geoMismatch,
      'trustLabel': trustLabel,
      'submittedAt': submittedAt.toUtc().toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'coverImage': coverImage,
      'actionNote': actionNote?.toJson(),
      'oversightNote': oversightNote?.toJson(),
    };
  }

  factory TriageReport.fromJson(Map<String, dynamic> json) {
    return TriageReport(
      id: json['id'] as String,
      title: LocalizedText.fromJson(json['title']),
      description: LocalizedText.fromJson(json['description']),
      status: json['status'] as String,
      locationLabel: LocalizedText.fromJson(json['locationLabel']),
      geoMismatch: json['geoMismatch'] as bool? ?? false,
      trustLabel: json['trustLabel'] as String,
      submittedAt: parseSeedDate(json['submittedAt']),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      coverImage: json['coverImage'] as String?,
      actionNote: LocalizedText.fromJsonOrNull(json['actionNote']),
      oversightNote: LocalizedText.fromJsonOrNull(json['oversightNote']),
    );
  }
}

/// ISO 8601 from seed >= 1.7.0; legacy records (relative labels) get epoch 0.
DateTime parseSeedDate(Object? value) =>
    DateTime.tryParse(value as String? ?? '') ??
    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
