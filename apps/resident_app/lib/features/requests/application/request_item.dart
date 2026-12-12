import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/localized_text.dart';
import '../../complaints/application/complaints_controller.dart';
import '../../enforcement/application/enforcement_controller.dart';
import '../../petitions/application/petitions_controller.dart';

/// What the "My requests" tab can show.
enum RequestKind { petition, complaint, violation }

/// Filter chips of the tab: all, or one kind.
enum RequestFilter {
  all,
  petitions,
  complaints,
  violations,

  /// Complaints and violation reports together. Not a chip of its own: it
  /// comes from `?filter=reports` (the "Requests" counter of the profile) and
  /// shows both the "Complaints" and the "Violations" chips as selected.
  reports;

  /// Value of the `filter` query parameter of `/requests`.
  String get queryValue => this == all ? 'all' : name;

  static RequestFilter fromQuery(String? value) {
    for (final filter in values) {
      if (filter.name == value) {
        return filter;
      }
    }
    // Old `/requests/enforcement` style names.
    if (value == 'enforcement') {
      return violations;
    }
    return all;
  }

  /// Kinds this filter lets through; empty means every kind.
  Set<RequestKind> get kinds => switch (this) {
    all => const {},
    petitions => const {RequestKind.petition},
    complaints => const {RequestKind.complaint},
    violations => const {RequestKind.violation},
    reports => const {RequestKind.complaint, RequestKind.violation},
  };

  /// The filters that have a chip, in order.
  static const chips = [all, petitions, complaints, violations];
}

/// One row of the common list: a resident's own initiative, complaint or
/// violation report.
class RequestItem {
  const RequestItem({
    required this.kind,
    required this.id,
    required this.title,
    required this.status,
    this.changedAt,
  });

  final RequestKind kind;
  final String id;
  final LocalizedText title;
  final String status;

  /// Date of the last change; null for records without a date.
  final DateTime? changedAt;

  bool get isDraft => kind == RequestKind.petition && status == 'draft';

  /// Where a tap leads. A draft opens the wizard (on its saved step).
  String get route => switch (kind) {
    RequestKind.petition =>
      isDraft ? '/petitions/create?draft=$id' : '/requests/petitions/$id',
    RequestKind.complaint => '/requests/complaints/$id',
    RequestKind.violation => '/requests/enforcement/$id',
  };
}

/// All of the resident's requests, newest change first; records without a
/// date go last in their original order.
List<RequestItem> sortRequests(Iterable<RequestItem> items) {
  final list = items.toList();
  final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
  indexed.sort((a, b) {
    final da = a.$2.changedAt;
    final db = b.$2.changedAt;
    if (da == null && db == null) {
      return a.$1.compareTo(b.$1);
    }
    if (da == null) {
      return 1;
    }
    if (db == null) {
      return -1;
    }
    final byDate = db.compareTo(da);
    return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
  });
  return [for (final entry in indexed) entry.$2];
}

/// Everything the resident has created, merged from the three controllers.
final myRequestsProvider = Provider<List<RequestItem>>((ref) {
  final petitions = ref.watch(petitionsControllerProvider).myPetitions;
  final complaints = ref.watch(complaintsControllerProvider).complaints;
  final reports = ref.watch(enforcementControllerProvider).reports;
  return sortRequests([
    for (final p in petitions)
      RequestItem(
        kind: RequestKind.petition,
        id: p.id,
        title: p.title,
        status: p.status,
        changedAt: p.lastChangedAt,
      ),
    for (final c in complaints)
      RequestItem(
        kind: RequestKind.complaint,
        id: c.id,
        title: c.title,
        status: c.status,
        changedAt: c.submittedAt,
      ),
    for (final r in reports)
      RequestItem(
        kind: RequestKind.violation,
        id: r.id,
        title: r.title,
        status: r.status,
        changedAt: r.submittedAt,
      ),
  ]);
});
