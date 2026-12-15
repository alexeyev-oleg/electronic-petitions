function renderLogo(target, inverse = false) {
  const letters = ['G', 'E', 'S', 'H', 'E', 'R'];
  const className = inverse ? 'logo logo--inverse' : 'logo';
  target.innerHTML = letters
    .map((letter) => `<span class="logo__letter">${letter}</span><span class="logo__dot"></span>`)
    .join('');
}

/** Opening tag of a horizontally scrollable table wrapper: keyboard-focusable and named. */
function tableScrollOpen(label) {
  return `<div class="table-scroll" tabindex="0" role="region" aria-label="${label}">`;
}

// Chip colour comes from the status meaning (status-map.js, generated from shared/design/tokens.json).
function statusChipClass(status) {
  return `chip chip--${gesherStatusMeaning(status)}`;
}

// Result line of a form: colour is switched by the is-success / is-error classes.
function setMessageTone(el, tone) {
  el.classList.toggle('is-error', tone === 'error');
  el.classList.toggle('is-success', tone === 'success');
}

// Check mark of the selected filter chip (Rubik has no check glyph, so it is an icon).
const FILTER_CHECK_ICON =
  '<svg class="filter-chip__check" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path d="M3 8.5l3.2 3.2L13 4.8" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';

/** Status label in the interface language (glossary words, see i18n.js). Unknown keys: the key without underscores. */
function formatStatus(status) {
  const key = (status || '').toLowerCase().trim();
  if (key && Object.prototype.hasOwnProperty.call(STATUS_KEYS, key)) {
    return t(`status.${key}`);
  }
  return (status || '').replaceAll('_', ' ');
}

const STATUS_KEYS = Object.fromEntries(
  [
    'draft', 'moderation_review', 'published', 'municipal_review', 'implemented', 'rejected',
    'triage', 'in_progress', 'resolved', 'review_required', 'dispatch_task', 'field_in_progress',
    'validated', 'merged', 'merged_with_existing_case', 'invalid', 'validated_warning',
    'validated_fine', 'validated_no_action',
  ].map((key) => [key, true]),
);

// Short prepositions and conjunctions (1-2 letters) are glued to the next word with U+00A0,
// so a caption never wraps with a dangling "о", "в", "на"... at the end of a line.
function glueShortWords(text) {
  return String(text).replace(/(?<=^|\s)([А-Яа-яЁёA-Za-z]{1,2})\s+/g, '$1\u00a0');
}

function renderQueueKpis(container, kpis, role) {
  const cards = [];

  if (['moderator', 'admin', 'supervisor', 'municipality_staff'].includes(role)) {
    cards.push(
      { value: kpis.petitionsModeration, label: t('kpiPetitionsReview') },
      { value: kpis.petitionsDraft, label: t('kpiDrafts') },
    );
  }
  if (['operator', 'admin', 'supervisor'].includes(role)) {
    cards.push(
      { value: kpis.complaintsTriage, label: t('kpiNewComplaints') },
      { value: kpis.complaintsInProgress, label: t('kpiComplaintsInProgress') },
    );
  }
  if (['supervisor', 'admin'].includes(role)) {
    cards.push(
      { value: kpis.enforcementTriage, label: t('kpiNewViolations') },
      { value: kpis.enforcementDispatch, label: t('kpiAwaitingVisit') },
    );
  }

  cards.push({ value: kpis.slaAttention, label: t('kpiAttention') });

  container.innerHTML = `
    <div class="kpi-grid">
      ${cards
        .map(
          (card) => `
        <div class="kpi-card">
          <strong>${card.value}</strong>
          <span>${glueShortWords(card.label)}</span>
        </div>`,
        )
        .join('')}
    </div>
    <p class="kpi-meta">${t('kpiDemoNote')}</p>
  `;
}

function attachPrintButton(buttonId) {
  const button = document.getElementById(buttonId);
  if (!button) {
    return;
  }
  button.addEventListener('click', () => window.print());
}

