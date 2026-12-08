import '../../../shared/models/app_user.dart';
import 'petition.dart';

/// The one main thing the initiative card offers or says in its current state.
enum PetitionAction {
  /// Published, not signed, checks passed: the support button.
  support,

  /// Published and already supported by the user.
  supported,

  /// Published, but the next check is not passed: e-mail, phone or identity.
  needEmail,
  needPhone,
  needKyc,

  /// Plain notes for states without signatures.
  moderationNote,
  draftNote,
  municipalNote,

  /// Closed (implemented, rejected) or unknown: no action, no checks.
  none,
}

PetitionAction resolvePetitionAction(Petition petition, AppUser? user) {
  switch (petition.status) {
    case 'moderation_review':
      return PetitionAction.moderationNote;
    case 'draft':
      return PetitionAction.draftNote;
    case 'municipal_review':
      return PetitionAction.municipalNote;
    case 'published':
      if (petition.signedByCurrentUser) {
        return PetitionAction.supported;
      }
      if (user == null) {
        return PetitionAction.none;
      }
      if (!user.emailVerified) {
        return PetitionAction.needEmail;
      }
      if (user.needsPhoneVerification) {
        return PetitionAction.needPhone;
      }
      if (user.needsKycVerification) {
        return PetitionAction.needKyc;
      }
      return PetitionAction.support;
    default:
      return PetitionAction.none;
  }
}
