import '../../../core/models/localized_text.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
    this.deepLink,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText body;
  final DateTime createdAt;
  final bool isRead;
  final String? deepLink;

  AppNotification copyWith({
    String? id,
    LocalizedText? title,
    LocalizedText? body,
    DateTime? createdAt,
    bool? isRead,
    String? deepLink,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      deepLink: deepLink ?? this.deepLink,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title.toJson(),
      'body': body.toJson(),
      'createdAt': createdAt.toUtc().toIso8601String(),
      'isRead': isRead,
      if (deepLink != null) 'deepLink': deepLink,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      title: LocalizedText.fromJson(json['title']),
      body: LocalizedText.fromJson(json['body']),
      // Legacy (seed < 1.7.0) records had only a relative label.
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      isRead: json['isRead'] as bool? ?? false,
      deepLink: json['deepLink'] as String?,
    );
  }
}
