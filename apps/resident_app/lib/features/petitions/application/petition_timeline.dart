import 'petition.dart';

/// The five steps of the status scale, in order.
enum PetitionStepKind { submit, moderation, collect, review, answer }

enum PetitionStepState {
  /// Passed.
  done,

  /// Where the initiative is now.
  current,

  /// Not reached (yet).
  upcoming,

  /// Final step of an implemented initiative.
  implemented,

  /// The step at which the initiative was rejected.
  rejected,
}

class PetitionStep {
  const PetitionStep({required this.kind, required this.state, this.date});

  final PetitionStepKind kind;
  final PetitionStepState state;

  /// When the initiative entered this step; null for a step not reached or
  /// without a record in the status history.
  final DateTime? date;

  int get number => kind.index + 1;

  /// A passed step or a closing one: the scale line continues behind it.
  bool get isPassed =>
      state == PetitionStepState.done ||
      state == PetitionStepState.implemented ||
      state == PetitionStepState.rejected;
}

DateTime? _dateOf(Petition p, String status) {
  for (final entry in p.statusHistory) {
    if (entry.status == status) {
      return entry.at;
    }
  }
  return null;
}

/// Builds the five-step scale for [petition] from its status and history.
///
/// Draft: step 1 is current. Implemented: all passed, the last one closes the
/// scale as implemented. Rejected on moderation: the scale breaks at step 2;
/// rejected later: it closes at step 5.
List<PetitionStep> buildTimeline(Petition petition) {
  final status = petition.status;
  final dates = <DateTime?>[
    petition.submittedAt ?? _dateOf(petition, 'draft'),
    _dateOf(petition, 'moderation_review'),
    _dateOf(petition, 'published'),
    _dateOf(petition, 'municipal_review'),
    _dateOf(petition, 'implemented') ?? _dateOf(petition, 'rejected'),
  ];

  int current;
  var closing = PetitionStepState.current;
  switch (status) {
    case 'draft':
      current = 0;
      dates[0] = null; // not submitted: no date
    case 'moderation_review':
      current = 1;
    case 'published':
      current = 2;
    case 'municipal_review':
      current = 3;
    case 'implemented':
      current = 4;
      closing = PetitionStepState.implemented;
    case 'rejected':
      final wasPublished = petition.statusHistory.any(
        (e) => e.status == 'published' || e.status == 'municipal_review',
      );
      current = wasPublished ? 4 : 1;
      closing = PetitionStepState.rejected;
      if (!wasPublished) {
        dates[1] = _dateOf(petition, 'rejected') ?? dates[1];
      }
    default:
      current = 1;
  }

  return [
    for (final kind in PetitionStepKind.values)
      PetitionStep(
        kind: kind,
        date: kind.index <= current ? dates[kind.index] : null,
        state: kind.index < current
            ? PetitionStepState.done
            : kind.index == current
            ? closing
            : PetitionStepState.upcoming,
      ),
  ];
}

/// True when signatures were collected for [petition]: it is published, under
/// municipal review, implemented, or rejected after publication. A draft, an
/// initiative on moderation and one rejected on moderation never opened the
/// collection, so its signature numbers are not shown.
bool hadSignatureCollection(Petition petition) {
  switch (petition.status) {
    case 'published':
    case 'municipal_review':
    case 'implemented':
      return true;
    case 'rejected':
      return petition.statusHistory.any(
        (e) => e.status == 'published' || e.status == 'municipal_review',
      );
    default:
      return false;
  }
}
