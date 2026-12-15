// Waits for the demo queue to be loaded: a state, not a pause.
//
// The queue provider reads the mock seed itself (real async) as soon as it is created. Tests used to
// wait a fixed 800 ms for that: too long on a fast machine, and a silent pass or a flaky failure on
// a slow one. This waits for the controller to say it is done, and fails loudly if it never does.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector_app/features/triage/application/triage_controller.dart';

/// Creates the queue controller (and with it the field visits list, which has no data of its own)
/// and returns it once its first load is finished with at least one report.
///
/// Call it inside `tester.runAsync`: the seed is read in real time, not in the test clock.
Future<TriageController> awaitQueuesLoaded(
  ProviderContainer container, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final triage = container.read(triageControllerProvider);

  bool done() => !triage.isLoading;
  if (!done()) {
    final ready = Completer<void>();
    void onChange() {
      if (done() && !ready.isCompleted) {
        ready.complete();
      }
    }

    triage.addListener(onChange);
    try {
      await ready.future.timeout(
        timeout,
        onTimeout: () => throw TestFailure(
          'The demo queue did not finish loading in ${timeout.inSeconds} s '
          '(isLoading is still true).',
        ),
      );
    } finally {
      triage.removeListener(onChange);
    }
  }
  if (triage.hasLoadError || triage.reports.isEmpty) {
    throw TestFailure(
      'The demo queue finished loading but has no reports '
      '(load error: ${triage.hasLoadError}, reports: ${triage.reports.length}).',
    );
  }
  return triage;
}
