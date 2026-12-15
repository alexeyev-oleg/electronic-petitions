import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../triage/application/triage_controller.dart';
import '../../triage/application/triage_report.dart';

enum DispatchStatusFilter { all, assigned, inField, completed }

// `ref.read` is safe only while the triage controller is never re-created: nothing in lib calls
// `invalidate` / `refresh` on it. If a session reset by `invalidate` ever appears, switch this
// provider to `ref.watch(triageControllerProvider)`, or the visits list would keep listening
// to the old controller and show stale rows.
final dispatchControllerProvider = ChangeNotifierProvider<DispatchController>(
  (ref) => DispatchController(triage: ref.read(triageControllerProvider)),
);

/// The field visits list. It has no data of its own: the reports are the ones
/// of the triage controller, so an action taken on any screen (assign a visit,
/// "not confirmed", merge) shows at once in the home numbers, the new reports
/// list and this list. Only the chosen filter is kept here.
class DispatchController extends ChangeNotifier {
  DispatchController({required TriageController triage}) : _triage = triage {
    _triage.addListener(notifyListeners);
  }

  final TriageController _triage;
  DispatchStatusFilter _statusFilter = DispatchStatusFilter.all;

  List<TriageReport> get reports => _triage.reports;
  bool get isLoading => _triage.isLoading;
  bool get hasLoadError => _triage.hasLoadError;
  DispatchStatusFilter get statusFilter => _statusFilter;

  List<TriageReport> get filteredReports =>
      rowsFor(_triage.reports, _statusFilter);

  /// Rows of the field visits list under a filter; the home screen counts
  /// its numbers with this too.
  static List<TriageReport> rowsFor(
    List<TriageReport> reports,
    DispatchStatusFilter statusFilter,
  ) {
    return [
      for (final report in reports)
        if (report.isDispatchQueueItem && _matchesStatus(report, statusFilter))
          report,
    ];
  }

  static bool _matchesStatus(
    TriageReport report,
    DispatchStatusFilter statusFilter,
  ) {
    final status = report.status.toLowerCase();
    switch (statusFilter) {
      case DispatchStatusFilter.all:
        return true;
      case DispatchStatusFilter.assigned:
        return status.contains('dispatch_task');
      case DispatchStatusFilter.inField:
        return status.contains('field_in_progress');
      case DispatchStatusFilter.completed:
        return status.contains('validated');
    }
  }

  void setStatusFilter(DispatchStatusFilter filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  Future<void> load() => _triage.load();

  TriageReport? findById(String id) {
    for (final item in _triage.reports) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _triage.removeListener(notifyListeners);
    super.dispose();
  }
}
