const INITIATIVE_FILTERS = [
  { id: 'all', labelKey: 'filterAll' },
  { id: 'blagoustroystvo', labelKey: 'categoryBlag' },
  { id: 'transport', labelKey: 'categoryTransport' },
  { id: 'ecology', labelKey: 'categoryEcology' },
];

const TIMELINE_CHECK_ICON =
  '<svg viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path d="M3 8.5l3.2 3.2L13 4.8" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';

/** The five-step scale of the app (petition-timeline.js): label, date, state. */
function renderTrackingStepper(petition) {
  const steps = buildPetitionTimeline(petition);
  const stateText = {
    done: t('timelineDone'),
    current: t('timelineCurrent'),
    upcoming: t('timelineFuture'),
    implemented: t('timelineImplemented'),
    rejected: t('timelineRejected'),
  };
  return `
    <ol class="stepper" aria-label="${t('trackingTitle')}">
      ${steps
        .map((step) => {
          const mark =
            step.state === 'rejected' ? '✕' : step.state === 'implemented' ? TIMELINE_CHECK_ICON : '';
          return `
        <li class="stepper__item stepper__item--${step.state}">
          <div class="stepper__dot" aria-hidden="true">${mark}</div>
          <span class="stepper__label">${t(step.key)}<span class="sr-only"> — ${stateText[step.state]}</span></span>
          ${step.date ? `<span class="stepper__date">${ltrDate(step.date)}</span>` : ''}
        </li>`;
        })
        .join('')}
    </ol>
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
      <h2 class="initiative-card__title" id="card-title-${item.id}">${loc(item.title)}</h2>
      <p class="initiative-card__summary">${loc(item.summary)}</p>
      ${
        !hadSignatureCollection(item)
          ? ''
          : `<div class="initiative-card__progress">
        <div class="progress-track"><div class="progress-fill" style="width:${percent}%"></div></div>
        <span>${signaturesText(item)}</span>
      </div>`
      }
      ${
        item.status !== 'published' && publicResponseText(item)
          ? `<div class="initiative-card__response">
        <strong>${t(item.status === 'rejected' ? 'rejectionReasonTitle' : 'officialResponseTitle')}</strong>
        <p>${publicResponseText(item)}</p>
      </div>`
          : ''
      }
      <div class="initiative-card__footer">
        <span class="initiative-card__date">${formatDate(item.submittedAt)}</span>
        <a class="btn btn--secondary" id="card-link-${item.id}" href="${initiativeDetailPath(item.id)}" aria-labelledby="card-link-${item.id} card-title-${item.id}">${t('viewDetails')}</a>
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
