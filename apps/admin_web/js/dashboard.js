function renderSidebarNav(modules, activeId) {
  const nav = document.getElementById('sidebar-nav');
  nav.innerHTML = modules
    .map(
      (item) => `
      <a href="#" class="sidebar__link ${item.id === activeId ? 'is-active' : ''}" data-module="${item.id}">
        ${item.label}
      </a>`,
    )
    .join('');

  nav.querySelectorAll('[data-module]').forEach((link) => {
    link.addEventListener('click', (event) => {
      event.preventDefault();
      const moduleId = link.getAttribute('data-module');
      showModule(moduleId);
    });
  });
}

let _session = null;
// Filter chosen in each module: kept when the language changes and the list is drawn again.
const _moduleFilters = { petitions: 'all', complaints: 'all', enforcement: 'all' };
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

function showModule(moduleId) {
  const module = _modules.find((item) => item.id === moduleId) || _modules[0];
  if (!module) {
    return;
  }

  _activeModuleId = module.id;
  teardownPetitionKeyboardNav();

  document.getElementById('page-title').textContent = module.label;
  // The block heading names what the block holds: queues for the three work modules,
  // the administration tab has its own sub-tabs (staff, settings, audit) with their headings.
  document.getElementById('module-heading').textContent =
    module.id === 'admin' ? t('moduleAdmin') : t('queueByRole');
  document.getElementById('page-subtitle').textContent = t('roleSubtitle', { role: roleLabel(_session.role) });

  const keyboardHint = document.getElementById('keyboard-hint');
  if (keyboardHint) {
    const showKeys =
      module.id === 'petitions' && ['moderator', 'admin', 'supervisor'].includes(_session.role);
    keyboardHint.hidden = !showKeys;
    keyboardHint.innerHTML = t('keyboardHint', {
      j: '<kbd>j</kbd>',
      k: '<kbd>k</kbd>',
      enter: '<kbd>Enter</kbd>',
    });
  }

  const table = document.getElementById('module-table');
  if (module.id === 'petitions') {
    const filtersHost = document.getElementById('module-filters');
    let activeFilter = _moduleFilters[module.id];

    function renderList() {
      const items = filterPetitions(GesherMockStore.getPetitions(), activeFilter);
      renderPetitionFilters(filtersHost, activeFilter, (filterId) => {
        activeFilter = filterId;
        _moduleFilters.petitions = filterId;
        _petitionNav.selectedIndex = 0;
        renderList();
      });
      renderPetitionsTable(table, items, { selectedIndex: _petitionNav.selectedIndex });
      setupPetitionKeyboardNav(table, items);
    }

    filtersHost.hidden = false;
    renderList();
  } else if (module.id === 'complaints') {
    const filtersHost = document.getElementById('module-filters');
    let activeFilter = _moduleFilters[module.id];

    function renderList() {
      const items = filterComplaints(GesherMockStore.getComplaints(), activeFilter);
      renderComplaintFilters(filtersHost, activeFilter, (filterId) => {
        activeFilter = filterId;
        _moduleFilters.complaints = filterId;
        renderList();
      });
      renderComplaintsTable(table, items);
    }

    filtersHost.hidden = false;
    renderList();
  } else if (module.id === 'enforcement') {
    const filtersHost = document.getElementById('module-filters');
    let activeFilter = _moduleFilters[module.id];

    function renderList() {
      const items = filterEnforcement(GesherMockStore.getEnforcement(), activeFilter);
      renderEnforcementFilters(filtersHost, activeFilter, (filterId) => {
        activeFilter = filterId;
        _moduleFilters.enforcement = filterId;
        renderList();
      });
      renderEnforcementTable(table, items);
    }

    filtersHost.hidden = false;
    renderList();
  } else if (module.id === 'admin') {
    document.getElementById('module-filters').hidden = true;
    renderAdminModule(table, _session);
  } else {
    document.getElementById('module-filters').hidden = true;
    table.innerHTML = `<p>${t('moduleNotFound')}</p>`;
  }

  renderSidebarNav(_modules, module.id);
}

function renderPage() {
  document.getElementById('user-name').textContent = loc(_session.displayName);
  document.getElementById('role-chip').textContent = roleLabel(_session.role);

  const banner = document.getElementById('role-banner');
  banner.innerHTML = `
    <strong>${t('welcome', { name: loc(_session.displayName) })}</strong>
    <p class="mt-xs">${t('demoBanner')}</p>
  `;

  renderQueueKpis(
    document.getElementById('kpi-panel'),
    GesherMockStore.getQueueKpis(),
    _session.role,
  );

  _modules = modulesForRole(_session.role);
  if (_modules.length === 0) {
    document.getElementById('module-table').innerHTML = `<p>${t('noModules')}</p>`;
    return;
  }

  showModule(_activeModuleId || _modules[0].id);
}

document.addEventListener('DOMContentLoaded', async () => {
  _session = await requireStaffSession();
  if (!_session) {
    return;
  }

  renderLogo(document.getElementById('sidebar-logo'), true);
  GesherI18n.mountSwitcher(document.getElementById('locale-host'));
  document.getElementById('sign-out-btn').addEventListener('click', signOutStaff);

  // The language can change at any moment: draw the page again, the open module and its filter stay.
  GesherI18n.onChange(renderPage);
  renderPage();
});
