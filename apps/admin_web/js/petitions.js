const PETITION_FILTERS = [
  { id: 'all', labelKey: 'filterAll' },
  { id: 'draft', labelKey: 'filterDrafts' },
  { id: 'moderation_review', labelKey: 'filterModeration' },
  { id: 'published', labelKey: 'filterPublished' },
  { id: 'municipal_review', labelKey: 'filterMunicipal' },
  { id: 'implemented', labelKey: 'filterImplemented' },
  { id: 'rejected', labelKey: 'filterRejected' },
];

const CATEGORY_KEYS = {
  blagoustroystvo: 'catUrban',
  transport: 'catTransport',
  ecology: 'catEcology',
};

function categoryLabel(key) {
  return CATEGORY_KEYS[key] ? t(CATEGORY_KEYS[key]) : key;
}

function filterPetitions(petitions, filterId) {
  if (filterId === 'all') {
    return petitions;
  }
  return petitions.filter((item) => item.status === filterId);
}

function canModerate(role) {
  return ['moderator', 'admin', 'supervisor'].includes(role);
}

function canPublishResponse(role) {
  return ['municipality_staff', 'admin'].includes(role);
}

function petitionDetailPath(id) {
  return pagePath(`/petition.html?id=${encodeURIComponent(id)}`);
}

function renderPetitionFilters(container, activeFilter, onChange) {
  container.innerHTML = PETITION_FILTERS.map(
    (filter) => `
      <button type="button" class="filter-chip ${filter.id === activeFilter ? 'is-active' : ''}" data-filter="${filter.id}">${filter.id === activeFilter ? FILTER_CHECK_ICON : ''}
        ${t(filter.labelKey)}
      </button>`,
  ).join('');

  container.querySelectorAll('[data-filter]').forEach((button) => {
    button.addEventListener('click', () => onChange(button.getAttribute('data-filter')));
  });
}

function renderPetitionsTable(container, petitions, options = {}) {
  const { clickable = true, selectedIndex = -1 } = options;
  if (petitions.length === 0) {
    container.innerHTML = `<p>${t('emptyPetitions')}</p>`;
    return;
  }

  container.innerHTML = `
    <div class="table-scroll"><table class="table" data-keyboard-table="petitions">
      <thead>
        <tr>
          <th>${t('colNumber')}</th>
          <th>${t('colInitiative')}</th>
          <th>${t('colCategory')}</th>
          <th>${t('colStatus')}</th>
          <th class="num">${t('colSignatures')}</th>
        </tr>
      </thead>
      <tbody>
        ${petitions
          .map((item, index) => {
            const rowClass = [
              clickable ? 'table-row-link' : '',
              index === selectedIndex ? 'is-focused' : '',
            ]
              .filter(Boolean)
              .join(' ');
            const attrs = clickable
              ? `class="${rowClass}" data-petition-id="${item.id}" data-row-index="${index}" tabindex="0"`
              : '';
            return `
          <tr ${attrs}>
            <td><bdi dir="ltr">${item.id}</bdi></td>
            <td>
              <strong>${loc(item.title)}</strong><br>
              <span class="text-meta">${loc(item.summary)}</span>
            </td>
            <td>${categoryLabel(item.category)}</td>
            <td><span class="${statusChipClass(item.status)}">${formatStatus(item.status)}</span></td>
            <td class="num"><bdi dir="ltr">${formatNumber(item.signatureCount)} / ${formatNumber(item.signatureGoal)}</bdi></td>
          </tr>`;
          })
          .join('')}
      </tbody>
    </table></div>
  `;

  if (clickable) {
    container.querySelectorAll('[data-petition-id]').forEach((row) => {
      row.addEventListener('click', () => {
        const id = row.getAttribute('data-petition-id');
        window.location.href = petitionDetailPath(id);
      });
    });
  }
}

function applyPetitionAction({ petitionId, session, action, note }) {
  const petition = GesherMockStore.findPetitionById(petitionId);
  if (!petition) {
    return { ok: false, error: 'not_found' };
  }

  let patch = {};
  switch (action) {
    case 'approve':
      if (!canModerate(session.role)) {
        return { ok: false, error: 'forbidden' };
      }
      if (!['draft', 'moderation_review'].includes(petition.status)) {
        return { ok: false, error: 'invalid_status' };
      }
      patch = { status: 'published', moderationNote: note || null };
      break;
    case 'reject':
      if (!canModerate(session.role)) {
        return { ok: false, error: 'forbidden' };
      }
      patch = { status: 'rejected', rejectionReason: note || text4('noteRejected') };
      break;
    case 'request_changes':
      if (!canModerate(session.role)) {
        return { ok: false, error: 'forbidden' };
      }
      if (!note || !note.trim()) {
        return { ok: false, error: 'note_required' };
      }
      patch = { status: 'draft', moderationNote: note.trim() };
      break;
    case 'official_response':
      if (!canPublishResponse(session.role)) {
        return { ok: false, error: 'forbidden' };
      }
      if (petition.status !== 'published') {
        return { ok: false, error: 'invalid_status' };
      }
      if (!note || !note.trim()) {
        return { ok: false, error: 'note_required' };
      }
      patch = { officialResponse: note.trim() };
      break;
    default:
      return { ok: false, error: 'unknown_action' };
  }

  const updated = GesherMockStore.updatePetition(petitionId, patch);
  GesherMockStore.appendAuditEntry({
    actorId: session.id,
    actorName: session.displayName,
    role: session.role,
    entityType: 'petition',
    entityId: petitionId,
    action,
    note: note || null,
  });

  return { ok: true, petition: updated };
}
