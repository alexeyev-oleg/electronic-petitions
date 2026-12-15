import '../../dispatch/application/dispatch_controller.dart';
import '../../triage/application/triage_controller.dart';
import '../../triage/application/triage_report.dart';

/// Numbers on the home screen. Every one is the number of rows of the list
/// (or filter) it stands for, counted by the same code the lists use:
/// - [triageOpen]: "New reports", filter "All" (open reports only: a report
///   sent to a field visit or closed as "not confirmed" has left the queue);
/// - [lowTrust]: "New reports", filter "Location not confirmed";
/// - [dispatchAssigned]: "Field visits", filter "Assigned";
/// - [dispatchInField]: "Field visits", filter "On site";
/// - [dispatchCompleted]: "Field visits", filter "Completed".
class InspectorQueueStats {
  const InspectorQueueStats({
    required this.triageOpen,
    required this.lowTrust,
    required this.dispatchAssigned,
    required this.dispatchInField,
    required this.dispatchCompleted,
  });

  final int triageOpen;
  final int lowTrust;
  final int dispatchAssigned;
  final int dispatchInField;
  final int dispatchCompleted;

  factory InspectorQueueStats.fromReports(List<TriageReport> reports) {
    int triage(TriageTrustFilter trust) => TriageController.rowsFor(
      reports,
      TriageStatusFilter.all,
      trust,
    ).length;
    int dispatch(DispatchStatusFilter filter) =>
        DispatchController.rowsFor(reports, filter).length;

    return InspectorQueueStats(
      triageOpen: triage(TriageTrustFilter.all),
      lowTrust: triage(TriageTrustFilter.lowGeoConfidence),
      dispatchAssigned: dispatch(DispatchStatusFilter.assigned),
      dispatchInField: dispatch(DispatchStatusFilter.inField),
      dispatchCompleted: dispatch(DispatchStatusFilter.completed),
    );
  }
}
