import '../../dispatch/application/dispatch_controller.dart';
import '../../triage/application/triage_controller.dart';
import '../../triage/application/triage_report.dart';

/// Numbers on the home screen. Every one is the number of rows of the list
/// (or filter) it stands for, counted by the same code the lists use:
/// - [triageOpen]: "New reports", filter "All" (open reports only: a report
///   sent to a field visit or closed as "not confirmed" has left the queue);
/// - [lowTrust]: "New reports", filter "Location not confirmed";
/// - [dispatchActive]: "Field visits", filters "Assigned" + "On site";
/// - [dispatchCompleted]: "Field visits", filter "Completed";
/// - [dispatchTotal]: "Field visits", filter "All".
class InspectorQueueStats {
  const InspectorQueueStats({
    required this.triageOpen,
    required this.lowTrust,
    required this.dispatchActive,
    required this.dispatchCompleted,
    required this.dispatchTotal,
  });

  final int triageOpen;
  final int lowTrust;
  final int dispatchActive;
  final int dispatchCompleted;
  final int dispatchTotal;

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
      dispatchActive:
          dispatch(DispatchStatusFilter.assigned) +
          dispatch(DispatchStatusFilter.inField),
      dispatchCompleted: dispatch(DispatchStatusFilter.completed),
      dispatchTotal: dispatch(DispatchStatusFilter.all),
    );
  }
}
