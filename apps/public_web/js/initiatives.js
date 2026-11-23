const INITIATIVE_FILTERS = [
  { id: 'all', labelKey: 'filterAll' },
  { id: 'blagoustroystvo', labelKey: 'categoryBlag' },
  { id: 'transport', labelKey: 'categoryTransport' },
  { id: 'ecology', labelKey: 'categoryEcology' },
];

const TRACKING_STEPS = [
  'stepSubmitted',
  'stepModeration',
  'stepPublished',
  'stepSignatures',
  'stepResponse',
  'stepImplemented',
];

function getTrackingStepState(petition) {
  const states = TRACKING_STEPS.map((key) => ({ key, status: 'upcoming' }));

  // Final decisions: every step is passed; a rejection ends on its own step.
  if (petition.status === 'implemented' || petition.status === 'rejected') {
    states.forEach((step) => {
      step.status = 'done';
    });
    if (petition.status === 'rejected') {
      // Neutral final step: a decision, not a success.
      states[states.length - 1].key = 'stepRejected';
      states[states.length - 1].status = 'rejected';
    }
    return states;
  }

  states[0].status = 'done';
  states[1].status = 'done';
  states[2].status = 'done';

  const signaturesComplete = petition.signatureCount >= petition.signatureGoal;
  const hasResponse = Boolean(publicResponseText(petition));

  if (hasResponse) {
    states[3].status = 'done';
    states[4].status = 'done';
    states[5].status = 'upcoming';
  } else if (signaturesComplete) {
    states[3].status = 'done';
    states[4].status = 'current';
  } else {
    states[3].status = 'current';
  }

  return states;
}

function renderTrackingStepper(petition) {
  const steps = getTrackingStepState(petition);
  return `
    <div class="stepper" aria-label="${t('trackingTitle')}">
      ${steps
        .map(
          (step) => `
        <div class="stepper__item stepper__item--${step.status}">
          <div class="stepper__dot" aria-hidden="true">${step.status === 'rejected' ? '✕' : ''}</div>
          <span class="stepper__label">${t(step.key)}</span>
        </div>`,
        )
        .join('')}
    </div>
  `;
}

// Check mark of the selected filter (Rubik has no ✓ glyph, so it is an icon).
const FILTER_CHECK_ICON =
  '<svg class="filter-chip__check" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path d="M3 8.5l3.2 3.2L13 4.8" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';

function renderInitiativeFilters(container, activeFilter, onChange) {
  container.innerHTML = INITIATIVE_FILTERS.map(
    (filter) => `
      <button type="button" class="filter-chip ${filter.id === activeFilter ? 'is-active' : ''}" data-filter="${filter.id}">
        ${filter.id === activeFilter ? FILTER_CHECK_ICON : ''}${t(filter.labelKey)}
      </button>`,
  ).join('');

  container.querySelectorAll('[data-filter]').forEach((button) => {
    button.addEventListener('click', () => onChange(button.getAttribute('data-filter')));
  });
}

function renderInitiativeCard(item) {
  const percent = signaturePercent(item);
  const cover = item.coverImage
    ? `<img class="initiative-card__cover" src="${mediaPath(item.coverImage)}" alt="" loading="lazy" />`
    : '';
  return `
    <article class="initiative-card">
      ${cover}
      <div class="initiative-card__meta">
        ${statusChip(item.status)}
        <span class="chip">${categoryLabel(item.category)}</span>
      </div>
      <h2 class="initiative-card__title">${loc(item.title)}</h2>
      <p class="initiative-card__summary">${loc(item.summary)}</p>
      ${
        item.status === 'rejected'
          ? ''
          : `<div class="initiative-card__progress">
        <div class="progress-track"><div class="progress-fill" style="width:${percent}%"></div></div>
        <span>${signaturesText(item)}</span>
      </div>`
      }
      ${
        item.status !== 'published' && publicResponseText(item)
          ? `<div class="initiative-card__response">
        <strong>${t('officialResponseTitle')}</strong>
        <p>${publicResponseText(item)}</p>
      </div>`
          : ''
      }
      <div class="initiative-card__footer">
        <span class="initiative-card__date">${formatDate(item.submittedAt)}</span>
        <a class="btn btn--secondary" href="${initiativeDetailPath(item.id)}">${t('viewDetails')}</a>
      </div>
    </article>
  `;
}

function renderInitiativeGrid(container, initiatives) {
  if (initiatives.length === 0) {
    container.innerHTML = `<p class="empty-state">${t('emptyInitiatives')}</p>`;
    return;
  }

  container.innerHTML = `
    <div class="initiative-grid">
      ${initiatives.map((item) => renderInitiativeCard(item)).join('')}
    </div>
  `;
}

function renderInitiativesPageHeading() {
  const title = document.getElementById('initiatives-title');
  const subtitle = document.getElementById('initiatives-subtitle');
  if (title) {
    title.textContent = t('initiativesTitle');
  }
  if (subtitle) {
    subtitle.textContent = t('initiativesSubtitle');
  }
}

let _activeFilter = 'all';
let _publishedInitiatives = [];

async function refreshInitiativesPage() {
  renderInitiativesPageHeading();
  document.title = `G.E.S.H.E.R. — ${t('initiativesTitle')}`;

  const filtersHost = document.getElementById('initiative-filters');
  const listHost = document.getElementById('initiative-list');
  const disabledHost = document.getElementById('initiatives-disabled');

  if (!filtersHost || !listHost) {
    return;
  }

  try {
    const seed = await loadPublicSeed();
    if (!arePublicInitiativesEnabled(seed.settings)) {
      filtersHost.style.display = 'none';
      listHost.innerHTML = '';
      if (disabledHost) {
        disabledHost.hidden = false;
        disabledHost.textContent = t('initiativesDisabled');
      }
      return;
    }

    if (disabledHost) {
      disabledHost.hidden = true;
    }

    _publishedInitiatives = getPublicInitiatives(seed.petitions);
    filtersHost.style.display = 'flex';

    function renderList() {
      const items = filterInitiativesByCategory(_publishedInitiatives, _activeFilter);
      renderInitiativeFilters(filtersHost, _activeFilter, (filterId) => {
        _activeFilter = filterId;
        renderList();
      });
      renderInitiativeGrid(listHost, items);
    }

    renderList();
  } catch {
    listHost.innerHTML = `<p>${t('dataLoadError')}</p>`;
  }
}

window.onPublicLocaleChange = () => {
  refreshInitiativesPage();
};

document.addEventListener('DOMContentLoaded', () => {
  initPublicShell();
  refreshInitiativesPage();
});
