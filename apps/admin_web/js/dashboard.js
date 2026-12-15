/*
 * Workspace page. One page, several views chosen by the address hash:
 *   #overview (default)            welcome, queue tiles, recent actions
 *   #petitions | #complaints | #enforcement [/<filter>]   a list with filter chips
 *   #admin                         administration (administrator only)
 * The menu links, the queue tiles and the filter chips are plain links to these addresses.
 */
const BANNER_HIDDEN_KEY = 'gesher_staff_banner_hidden_';
// Who sees "Recent actions" on the overview: the roles that may read the action log (the administrator).
const RECENT_ACTIONS_ROLES = ['admin'];
// Action-log entity of each section (for "entries of the sections of the role").
const SECTION_ENTITY = { petitions: 'petition', complaints: 'complaint', enforcement: 'enforcement', admin: 'system' };

let _session = null;
let _modules = [];
let _activeModuleId = null;
let _petitionNav = {
  items: [],
  selectedIndex: 0,
  keyHandler: null,
};

function teardownPetitionKeyboardNav() {
  if (_petitionNav.keyHandler) {
    document.removeEventListener('keydown', _petitionNav.keyHandler);
    _petitionNav.keyHandler = null;
  }
  _petitionNav.items = [];
  _petitionNav.selectedIndex = 0;
}

function openPetitionAtIndex(index) {
  const petition = _petitionNav.items[index];
  if (!petition) {
    return;
  }
  window.location.href = petitionDetailPath(petition.id);
}

function setupPetitionKeyboardNav(table, petitions) {
  teardownPetitionKeyboardNav();
  if (!petitions.length || !['moderator', 'admin', 'supervisor'].includes(_session.role)) {
    return;
  }

  _petitionNav.items = petitions;
  _petitionNav.selectedIndex = 0;

  function focusRow(moveFocus) {
    table.querySelectorAll('[data-row-index]').forEach((row) => {
      const index = Number(row.getAttribute('data-row-index'));
      row.classList.toggle('is-focused', index === _petitionNav.selectedIndex);
    });
    const activeRow = table.querySelector(`[data-row-index="${_petitionNav.selectedIndex}"]`);
    if (moveFocus && activeRow) {
      activeRow.focus();
    }
  }

  _petitionNav.keyHandler = (event) => {
    if (_activeModuleId !== 'petitions') {
      return;
    }
    const tag = (event.target && event.target.tagName) || '';
    if (['INPUT', 'TEXTAREA', 'SELECT'].includes(tag)) {
      return;
    }

    if (event.key === 'j') {
      event.preventDefault();
      _petitionNav.selectedIndex = Math.min(
        _petitionNav.items.length - 1,
        _petitionNav.selectedIndex + 1,
      );
      focusRow(true);
      return;
    }

    if (event.key === 'k') {
      event.preventDefault();
      _petitionNav.selectedIndex = Math.max(0, _petitionNav.selectedIndex - 1);
      focusRow(true);
      return;
    }

    if (event.key === 'Enter') {
      event.preventDefault();
      openPetitionAtIndex(_petitionNav.selectedIndex);
    }
  };

  document.addEventListener('keydown', _petitionNav.keyHandler);
  focusRow(false);
}

/** Section and filter from the address hash; an unknown or forbidden section opens the overview. */
function parseRoute() {
  const [moduleId, filterId] = window.location.hash.replace(/^#/, '').split('/');
  const allowed = _modules.some((item) => item.id === moduleId);
  if (!allowed) {
    return { moduleId: 'overview', filterId: 'all' };
  }
  const section = LIST_SECTIONS[moduleId];
  const known = section ? section.filters().some((filter) => filter.id === filterId) : false;
  return { moduleId, filterId: known ? filterId : 'all' };
}

function bannerHidden() {
  return localStorage.getItem(BANNER_HIDDEN_KEY + _session.id) === '1';
}

function renderBanner() {
  const banner = document.getElementById('role-banner');
  if (bannerHidden()) {
    banner.hidden = true;
    banner.innerHTML = '';
    return;
  }
  banner.hidden = false;
  banner.innerHTML = `
    <p class="banner__text"><strong>${t('welcome', { name: loc(_session.displayName) })}.</strong> ${t('demoBanner')}</p>
    <button type="button" class="link-button" id="hide-banner" aria-label="${t('hideBannerLabel')}">${t('hideBanner')}</button>
  `;
  document.getElementById('hide-banner').addEventListener('click', () => {
    localStorage.setItem(BANNER_HIDDEN_KEY + _session.id, '1');
    banner.hidden = true;
    banner.innerHTML = '';
    // The focused button is gone: keep the keyboard user in the page, at the next block.
    const heading = document.getElementById('queues-heading');
    heading.setAttribute('tabindex', '-1');
    heading.focus();
  });
}

function renderRecentActions() {
  const card = document.getElementById('recent-card');
  if (!RECENT_ACTIONS_ROLES.includes(_session.role)) {
    card.hidden = true;
    return;
  }
  const entities = new Set(_modules.map((item) => SECTION_ENTITY[item.id]).filter(Boolean));
  const entries = GesherMockStore.getAuditLog()
    .filter((entry) => entities.has(entry.entityType))
    .slice()
    .sort((a, b) => String(b.at).localeCompare(String(a.at)))
    .slice(0, 5);

  card.hidden = false;
  document.getElementById('recent-heading').textContent = t('recentActionsHeading');
  document.getElementById('recent-list').innerHTML =
    entries.length === 0
      ? `<p>${t('emptyAudit')}</p>`
      : `<ul class="recent-list">${entries
          .map(
            (entry) => `
        <li>
          <span class="recent-list__when">${formatAuditTimestamp(entry.at)}</span>
          <span class="recent-list__who">${loc(entry.actorName)}</span>
          <span class="recent-list__what">${auditActionLabel(entry.action)} · ${entityTypeLabel(entry.entityType)} <bdi dir="ltr">${entry.entityId}</bdi></span>
        </li>`,
          )
          .join('')}</ul>`;
}

function renderOverview() {
  document.getElementById('page-title').textContent = t('navOverview');
  document.getElementById('page-subtitle').textContent = t('roleSubtitle', { role: roleLabel(_session.role) });
  renderBanner();
  document.getElementById('queues-heading').textContent = t('queuesHeading');
  renderQueueTiles(document.getElementById('kpi-panel'), _session.role);
  renderRecentActions();
}

const MODULE_SUBTITLE = {
  petitions: 'subtitlePetitions',
  complaints: 'subtitleComplaints',
  enforcement: 'subtitleViolations',
  admin: 'subtitleAdmin',
};

function renderModule(module, filterId) {
  document.getElementById('page-title').textContent = module.label;
  document.getElementById('page-subtitle').textContent = t(MODULE_SUBTITLE[module.id]);

  const heading = document.getElementById('module-heading');
  heading.textContent = t('moduleAdmin');
  heading.hidden = module.id !== 'admin';

  const keyboardHint = document.getElementById('keyboard-hint');
  const showKeys = module.id === 'petitions' && ['moderator', 'admin', 'supervisor'].includes(_session.role);
  keyboardHint.hidden = !showKeys;
  keyboardHint.innerHTML = t('keyboardHint', {
    j: '<kbd>j</kbd>',
    k: '<kbd>k</kbd>',
    enter: '<kbd>Enter</kbd>',
  });

  const filtersHost = document.getElementById('module-filters');
  const table = document.getElementById('module-table');
  const section = LIST_SECTIONS[module.id];

  if (section) {
    const items = section.apply(section.items(), filterId);
    filtersHost.hidden = false;
    renderFilterChips(filtersHost, module.id, filterId);
    if (module.id === 'petitions') {
      renderPetitionsTable(table, items, { selectedIndex: _petitionNav.selectedIndex });
      setupPetitionKeyboardNav(table, items);
    } else if (module.id === 'complaints') {
      renderComplaintsTable(table, items);
    } else {
      renderEnforcementTable(table, items);
    }
  } else if (module.id === 'admin') {
    filtersHost.hidden = true;
    renderAdminModule(table, _session);
  } else {
    filtersHost.hidden = true;
    table.innerHTML = `<p>${t('moduleNotFound')}</p>`;
  }
}

function renderPage() {
  document.getElementById('user-name').textContent = loc(_session.displayName);
  document.getElementById('role-chip').textContent = roleLabel(_session.role);

  _modules = modulesForRole(_session.role);
  const { moduleId, filterId } = parseRoute();
  const isOverview = moduleId === 'overview';
  const previous = _activeModuleId;
  _activeModuleId = moduleId;
  teardownPetitionKeyboardNav();
  if (previous !== moduleId) {
    window.scrollTo(0, 0);
  }

  document.getElementById('view-overview').hidden = !isOverview;
  document.getElementById('view-module').hidden = isOverview;

  const module = _modules.find((item) => item.id === moduleId);
  const barTitle = isOverview ? t('navOverview') : module.label;
  GesherShell.mount(_session, { activeId: moduleId, barTitle: () => barTitle, barIsHeading: true });

  if (isOverview) {
    renderOverview();
  } else {
    renderModule(module, filterId);
  }
}

document.addEventListener('DOMContentLoaded', async () => {
  _session = await requireStaffSession();
  if (!_session) {
    return;
  }

  renderLogo(document.getElementById('sidebar-logo'), true);
  GesherI18n.mountSwitcher(document.getElementById('locale-host'));
  document.getElementById('sign-out-btn').addEventListener('click', signOutStaff);

  // The language can change at any moment, and the address can change with a menu link, a tile or a chip:
  // the page is drawn again each time and the open section and its filter stay.
  GesherI18n.onChange(renderPage);
  window.addEventListener('hashchange', renderPage);
  renderPage();
});
