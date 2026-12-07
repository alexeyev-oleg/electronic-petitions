/*
 * GENERATED FILE - DO NOT EDIT BY HAND.
 * Source: shared/design/tokens.json. Generator: scripts/generate-design-tokens.py.
 * Change a value in the source, then run the generator.
 * Classic script: defines two globals, GESHER_STATUS_MEANING and gesherStatusMeaning().
 */

const GESHER_STATUS_MEANING = Object.freeze({
  draft: 'neutral',
  merged: 'neutral',
  merged_with_existing_case: 'neutral',
  validated_no_action: 'neutral',
  not_started: 'neutral',
  moderation_review: 'review',
  municipal_review: 'review',
  triage: 'review',
  review_required: 'review',
  pending: 'review',
  manual_review: 'review',
  submitted: 'review',
  submitted_with_media: 'review',
  published: 'active',
  in_progress: 'active',
  dispatch_task: 'active',
  field_in_progress: 'active',
  implemented: 'success',
  resolved: 'success',
  validated: 'success',
  validated_warning: 'success',
  validated_fine: 'success',
  approved: 'success',
  rejected: 'danger',
  invalid: 'danger',
});

/** Meaning of a status key: neutral | review | active | success | danger. Unknown keys are neutral. */
function gesherStatusMeaning(statusKey) {
  const key = String(statusKey || '').trim().toLowerCase();
  if (Object.prototype.hasOwnProperty.call(GESHER_STATUS_MEANING, key)) {
    return GESHER_STATUS_MEANING[key];
  }
  if (typeof console !== 'undefined') console.warn('Unknown status key: ' + statusKey);
  return 'neutral';
}
