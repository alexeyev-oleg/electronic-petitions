/*
 * The five-step status scale of an initiative. One module for the whole site
 * (list, card, later the home page). Rules are a port of
 * apps/resident_app/lib/features/petitions/application/petition_timeline.dart:
 * keep the two in step. Classic script: defines globals only.
 *
 * Steps: submit, moderation, collect, review, answer.
 * States: done, current, upcoming, implemented (closing, success),
 * rejected (closing, danger).
 */

const PETITION_STEP_KEYS = [
  'timelineSubmit',
  'timelineModeration',
  'timelineCollect',
  'timelineReview',
  'timelineAnswer',
];

function _petitionHistoryDate(petition, status) {
  const entry = (petition.statusHistory || []).find((item) => item.status === status);
  return entry ? entry.at || null : null;
}

function _petitionWasPublished(petition) {
  return (petition.statusHistory || []).some(
    (item) => item.status === 'published' || item.status === 'municipal_review',
  );
}

/** [{ key, state, date }] x 5 for a petition, as the app builds them. */
function buildPetitionTimeline(petition) {
  const dates = [
    petition.submittedAt || _petitionHistoryDate(petition, 'draft'),
    _petitionHistoryDate(petition, 'moderation_review'),
    _petitionHistoryDate(petition, 'published'),
    _petitionHistoryDate(petition, 'municipal_review'),
    _petitionHistoryDate(petition, 'implemented') || _petitionHistoryDate(petition, 'rejected'),
  ];

  let current;
  let closing = 'current';
  switch (petition.status) {
    case 'draft':
      current = 0;
      dates[0] = null;
      break;
    case 'moderation_review':
      current = 1;
      break;
    case 'published':
      current = 2;
      break;
    case 'municipal_review':
      current = 3;
      break;
    case 'implemented':
      current = 4;
      closing = 'implemented';
      break;
    case 'rejected':
      closing = 'rejected';
      if (_petitionWasPublished(petition)) {
        current = 4;
      } else {
        current = 1;
        dates[1] = _petitionHistoryDate(petition, 'rejected') || dates[1];
      }
      break;
    default:
      current = 1;
  }

  return PETITION_STEP_KEYS.map((key, index) => ({
    key,
    date: index <= current ? dates[index] : null,
    state: index < current ? 'done' : index === current ? closing : 'upcoming',
  }));
}

/**
 * True when signatures were collected: published, under municipal review,
 * implemented, or rejected after publication. Elsewhere (moderation, a
 * rejection on moderation) the signature numbers are not shown.
 */
function hadSignatureCollection(petition) {
  switch (petition.status) {
    case 'published':
    case 'municipal_review':
    case 'implemented':
      return true;
    case 'rejected':
      return _petitionWasPublished(petition);
    default:
      return false;
  }
}

/** Whole calendar days from `now` to the `collectUntil` date (negative: over). */
function petitionDaysUntil(endIso, now) {
  const end = new Date(endIso);
  if (!endIso || Number.isNaN(end.getTime())) {
    return null;
  }
  const last = Date.UTC(end.getUTCFullYear(), end.getUTCMonth(), end.getUTCDate());
  const today = Date.UTC(now.getFullYear(), now.getMonth(), now.getDate());
  return Math.round((last - today) / 86400000);
}

/** Key of the plural form of "N days left" for the language. */
function daysLeftKey(locale, n) {
  if (locale === 'ru') {
    if (n % 10 === 1 && n % 100 !== 11) return 'daysLeftOne';
    if (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 12 || n % 100 > 14)) return 'daysLeftFew';
    return 'daysLeftMany';
  }
  if (locale === 'he') {
    return n === 1 ? 'daysLeftOne' : n === 2 ? 'daysLeftTwo' : 'daysLeftMany';
  }
  if (locale === 'ar') {
    if (n === 1) return 'daysLeftOne';
    if (n === 2) return 'daysLeftTwo';
    return (n % 100 >= 3 && n % 100 <= 10) || n === 0 ? 'daysLeftFew' : 'daysLeftMany';
  }
  return n === 1 ? 'daysLeftOne' : 'daysLeftMany';
}

/** "N days left" / last day / collection over, only while the collection runs. */
function collectionTimeText(petition, now = new Date()) {
  if (petition.status !== 'published' || !petition.collectUntil) {
    return '';
  }
  const days = petitionDaysUntil(petition.collectUntil, now);
  if (days === null) {
    return '';
  }
  if (days < 0) return t('collectionEnded');
  if (days === 0) return t('lastDayToSign');
  return t(daysLeftKey(getLocale(), days)).replace('{n}', formatNumber(days));
}
