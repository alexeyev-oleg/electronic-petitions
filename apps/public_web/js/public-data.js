async function loadPublicSeed() {
  const response = await fetch(assetPath('/mock/seed.json'));
  if (!response.ok) {
    throw new Error(`Failed to load seed: ${response.status}`);
  }
  return response.json();
}

function arePublicInitiativesEnabled(settings) {
  if (!settings) {
    return true;
  }
  return settings.publicPetitionsEnabled !== false;
}

/**
 * Public numbers are computed from the seed, never stored (stage 2.2):
 * initiatives — everything except drafts; under review — moderation_review;
 * implemented — implemented; votes — the signatures of every initiative where signatures were really
 * collected (hadSignatureCollection in petition-timeline.js: published, municipal review, implemented,
 * rejected after publication), the same condition as the signature block on the card.
 */
function computePublicStats(petitions) {
  const items = petitions || [];
  const count = (status) => items.filter((item) => item.status === status).length;
  return {
    initiativesSubmitted: items.filter((item) => item.status !== 'draft').length,
    underReview: count('moderation_review'),
    implemented: count('implemented'),
    citizenVotes: items
      .filter(hadSignatureCollection)
      .reduce((sum, item) => sum + (Number(item.signatureCount) || 0), 0),
  };
}

function getPublishedInitiatives(petitions) {
  return (petitions || []).filter((item) => item.status === 'published');
}

/**
 * Statuses shown on the public site, in list order: collecting signatures,
 * then under municipal review, then implemented, then rejected (decision of the municipality). Drafts and
 * moderation stay private.
 */
const PUBLIC_STATUS_ORDER = ['published', 'municipal_review', 'implemented', 'rejected'];

function isPublicInitiative(petition) {
  return Boolean(petition) && PUBLIC_STATUS_ORDER.includes(petition.status);
}

/** Public list: grouped by PUBLIC_STATUS_ORDER, newest first inside a group. */
function getPublicInitiatives(petitions) {
  return (petitions || [])
    .filter(isPublicInitiative)
    .sort(
      (a, b) =>
        PUBLIC_STATUS_ORDER.indexOf(a.status) - PUBLIC_STATUS_ORDER.indexOf(b.status) ||
        String(b.submittedAt || '').localeCompare(String(a.submittedAt || '')),
    );
}

// Label keys of the statuses shown on the public site. The colour comes from
// the meaning in status-map.js (generated from shared/design/tokens.json).
const STATUS_CHIPS = {
  published: { key: 'statusPublished' },
  municipal_review: { key: 'statusMunicipalReview' },
  implemented: { key: 'statusImplemented' },
  rejected: { key: 'statusRejected' },
};

function statusChip(status) {
  const chip = STATUS_CHIPS[status];
  if (!chip) {
    return '';
  }
  const meaning = gesherStatusMeaning(status);
  return `<span class="chip chip--${meaning}"><span class="chip__dot" aria-hidden="true"></span>${t(chip.key)}</span>`;
}

/** "128 of 500 signatures" in the UI language (Latin digits). */
function signaturesText(petition) {
  return t('signaturesOfGoal')
    .replace('{count}', formatNumber(petition.signatureCount || 0))
    .replace('{goal}', formatNumber(petition.signatureGoal || 0));
}

/** Municipality's answer: the reason for rejected, the response otherwise. */
function publicResponseText(petition) {
  if (petition.status === 'rejected') {
    return loc(petition.rejectionReason);
  }
  return loc(petition.officialResponse);
}

function findInitiativeById(petitions, id) {
  return (petitions || []).find((item) => item.id === id) || null;
}

function signaturePercent(petition) {
  if (!petition.signatureGoal) {
    return 0;
  }
  return Math.min(100, Math.round((petition.signatureCount / petition.signatureGoal) * 100));
}

const CATEGORY_KEYS = {
  blagoustroystvo: 'categoryBlag',
  transport: 'categoryTransport',
  ecology: 'categoryEcology',
};

function categoryLabel(key) {
  const i18nKey = CATEGORY_KEYS[key];
  return i18nKey ? t(i18nKey) : key;
}

function initiativeDetailPath(id) {
  return pagePath(`/initiative.html?id=${encodeURIComponent(id)}`);
}

function mediaPath(relativePath) {
  if (!relativePath) {
    return '';
  }
  const normalized = relativePath.startsWith('media/')
    ? relativePath
    : `media/${relativePath}`;
  return assetPath(`/${normalized}`);
}

function filterInitiativesByCategory(initiatives, filterId) {
  if (filterId === 'all') {
    return initiatives;
  }
  return initiatives.filter((item) => item.category === filterId);
}
