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

/** Opening tag of a list table: it is a table on wide screens and gives way to the card list on phones. */
function listTableOpen(label) {
  return `<div class="table-scroll list-table" tabindex="0" role="region" aria-label="${label}">`;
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

/**
 * Queue tiles of the overview. Each tile is a link to its list with a filter, and its number is the
 * number of rows that list shows under that filter: the same filter function counts both
 * (countListRows). A tile exists only for sections the role can open.
 */
const QUEUE_TILES = [
  { module: 'petitions', filter: 'moderation_review', labelKey: 'kpiPetitionsReview' },
  { module: 'petitions', filter: 'draft', labelKey: 'kpiDrafts' },
  { module: 'complaints', filter: 'triage', labelKey: 'kpiNewComplaints' },
  { module: 'complaints', filter: 'in_progress', labelKey: 'kpiComplaintsInProgress' },
  { module: 'enforcement', filter: 'triage', labelKey: 'kpiNewViolations' },
  { module: 'enforcement', filter: 'dispatch_task', labelKey: 'kpiAwaitingVisit' },
  { module: 'enforcement', filter: 'review_required', labelKey: 'kpiAddressCheck' },
];

/** The lists of the three work sections: their filters, rows and the filter function. */
const LIST_SECTIONS = {
  petitions: {
    filters: () => PETITION_FILTERS,
    items: () => GesherMockStore.getPetitions(),
    apply: (items, filterId) => filterPetitions(items, filterId),
  },
  complaints: {
    filters: () => COMPLAINT_FILTERS,
    items: () => GesherMockStore.getComplaints(),
    apply: (items, filterId) => filterComplaints(items, filterId),
  },
  enforcement: {
    filters: () => ENFORCEMENT_FILTERS,
    items: () => GesherMockStore.getEnforcement(),
    apply: (items, filterId) => filterEnforcement(items, filterId),
  },
};

/** Rows of a list under a filter: the one number for a tile, a filter chip and the table itself. */
function countListRows(moduleId, filterId) {
  const section = LIST_SECTIONS[moduleId];
  return section ? section.apply(section.items(), filterId).length : 0;
}

/** Address of a list page: dashboard.html#petitions/moderation_review ("all" is the bare section). */
function listHref(moduleId, filterId) {
  const base = `${pagePath('/dashboard.html')}#${moduleId}`;
  return filterId && filterId !== 'all' ? `${base}/${filterId}` : base;
}

const ARROW_ICON =
  '<svg class="kpi-card__arrow" viewBox="0 0 20 20" aria-hidden="true" focusable="false"><path d="M7.5 4.5L13 10l-5.5 5.5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';

function renderQueueTiles(container, role) {
  const sections = new Set(modulesForRole(role).map((item) => item.id));
  const tiles = QUEUE_TILES.filter((tile) => sections.has(tile.module));

  container.innerHTML = `
    <div class="kpi-grid">
      ${tiles
        .map((tile) => {
          const count = countListRows(tile.module, tile.filter);
          // The caption agrees with the number ("1 инициатива", "2 инициативы", "5 инициатив").
          return `
        <a class="kpi-card kpi-card--link" href="${listHref(tile.module, tile.filter)}" data-tile-module="${tile.module}" data-tile-filter="${tile.filter}">
          <strong>${formatNumber(count)}</strong>
          <span>${glueShortWords(tPlural(tile.labelKey, count))}</span>
          ${ARROW_ICON}
        </a>`;
        })
        .join('')}
    </div>
    <p class="kpi-meta">${t('kpiDemoNote')}</p>
  `;
}

/**
 * Filter chips with the number of rows under each filter. A chip is a link to the same list with
 * that filter, so the choice is in the address (back button, bookmarks).
 */
function renderFilterChips(container, moduleId, activeFilter) {
  const filters = LIST_SECTIONS[moduleId].filters();
  container.innerHTML = filters
    .map((filter) => {
      const active = filter.id === activeFilter;
      return `<a class="filter-chip${active ? ' is-active' : ''}" href="${listHref(moduleId, filter.id)}" data-filter="${filter.id}"${active ? ' aria-current="true"' : ''}>${active ? FILTER_CHECK_ICON : ''}${t(filter.labelKey)} <span class="filter-chip__count"><bdi dir="ltr">${formatNumber(countListRows(moduleId, filter.id))}</bdi></span></a>`;
    })
    .join('');
}

/**
 * List rows as cards (phones): one link with the title, a line of details, the status chip and the number.
 * rows: [{ href, title, meta: [text, ...], status, id }]
 */
function renderCardList(rows, label) {
  return `
    <ul class="card-list" aria-label="${label}">
      ${rows
        .map(
          (row) => `
        <li>
          <a class="list-card" href="${row.href}" data-card-id="${row.id}">
            <strong class="list-card__title">${row.title}</strong>
            <span class="list-card__meta">${row.meta
              .filter(Boolean)
              .map((part) => `<span class="list-card__part">${part}</span>`)
              .join(' ')}</span>
            <span class="list-card__foot">
              <span class="${statusChipClass(row.status)}">${formatStatus(row.status)}</span>
              <span class="list-card__id">${t('colNumber')} <bdi dir="ltr">${row.id}</bdi></span>
            </span>
          </a>
        </li>`,
        )
        .join('')}
    </ul>
  `;
}

/** Photos of a complaint or a violation report (the cover picture and photo attachments). */
function itemPhotos(item) {
  const paths = [];
  if (item.coverImage) {
    paths.push(item.coverImage);
  }
  for (const attachment of item.attachments || []) {
    if (attachment.kind === 'photo' && attachment.path) {
      paths.push(attachment.path);
    }
  }
  const seen = new Set();
  const photos = [];
  for (const path of paths) {
    const name = path.split('/').pop();
    if (seen.has(name)) {
      continue;
    }
    seen.add(name);
    const base = name.replace(/\.[a-z0-9]+$/i, '');
    const altKey = `photoAlt.${base}`;
    photos.push({ src: assetPath(`/media/${name}`), alt: t(altKey) !== altKey ? t(altKey) : t('photoAltGeneric') });
  }
  return photos;
}

/** "Photos (N)" block; nothing when the item has no photos. Each photo opens full size in a new tab. */
function renderPhotoBlock(item) {
  const photos = itemPhotos(item);
  if (photos.length === 0) {
    return '';
  }
  return `
    <section class="photo-block" aria-labelledby="photos-heading">
      <h2 class="photo-block__title" id="photos-heading">${t('photosHeading', { n: formatNumber(photos.length) })}</h2>
      <ul class="photo-grid">
        ${photos
          .map(
            (photo) => `
        <li>
          <a href="${photo.src}" target="_blank" rel="noopener" aria-label="${photo.alt}, ${t('opensInNewTab')}">
            <img src="${photo.src}" alt="${photo.alt}" loading="lazy">
          </a>
        </li>`,
          )
          .join('')}
      </ul>
    </section>
  `;
}

const MAP_ICON =
  '<svg class="map-link__icon" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path d="M5 11l6-6M6 5h5v5" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>';

/** "Open on the map" link; only when the item has coordinates (the address goes to Google on click). */
function mapLinkHtml(item) {
  if (item.latitude == null || item.longitude == null) {
    return '';
  }
  const url = `https://www.google.com/maps/search/?api=1&query=${item.latitude},${item.longitude}`;
  return `<a class="map-link" href="${url}" target="_blank" rel="noopener" aria-label="${t('openOnMap')}, ${t('opensInNewTab')}">${t('openOnMap')}${MAP_ICON}</a>`;
}

function attachPrintButton(buttonId) {
  const button = document.getElementById(buttonId);
  if (!button) {
    return;
  }
  button.addEventListener('click', () => window.print());
}

