const ADMIN_SECTIONS = [
  { id: 'staff', labelKey: 'adminSectionStaff' },
  { id: 'settings', labelKey: 'adminSectionSettings' },
  { id: 'audit', labelKey: 'adminSectionAudit' },
];

const AUDIT_ENTITY_FILTERS = [
  { id: 'all', labelKey: 'filterAll' },
  { id: 'petition', labelKey: 'auditFilterPetitions' },
  { id: 'complaint', labelKey: 'auditFilterComplaints' },
  { id: 'enforcement', labelKey: 'auditFilterViolations' },
  { id: 'system', labelKey: 'entitySystem' },
];

const ENTITY_TYPE_KEYS = {
  petition: 'entityPetition',
  complaint: 'entityComplaint',
  enforcement: 'entityViolation',
  system: 'entitySystem',
};

// What the administrator last looked at: kept when the language changes and the section is drawn again.
const _adminView = { section: 'staff', auditFilter: 'all' };

function canAdmin(role) {
  return role === 'admin';
}

function auditActionLabel(action) {
  const key = `audit.${action}`;
  return t(key) !== key ? t(key) : formatStatus(action);
}

function entityTypeLabel(entityType) {
  return ENTITY_TYPE_KEYS[entityType] ? t(ENTITY_TYPE_KEYS[entityType]) : entityType;
}

function formatAuditTimestamp(iso) {
  return formatDateTime(iso);
}

/** Entry comment: text of every language, or the department key written by the portal. */
function auditNoteText(note) {
  if (!note) {
    return '—';
  }
  if (typeof note === 'string' && DEPARTMENT_OPTIONS.some((item) => item.id === note)) {
    return departmentLabel(note);
  }
  return loc(note);
}

function filterAuditEntries(entries, filterId) {
  if (filterId === 'all') {
    return entries;
  }
  return entries.filter((item) => item.entityType === filterId);
}

function renderAdminSectionNav(container, activeSection, onChange) {
  container.innerHTML = ADMIN_SECTIONS.map(
    (section) => `
      <button type="button" class="filter-chip ${section.id === activeSection ? 'is-active' : ''}" data-admin-section="${section.id}">${section.id === activeSection ? FILTER_CHECK_ICON : ''}
        ${t(section.labelKey)}
      </button>`,
  ).join('');

  container.querySelectorAll('[data-admin-section]').forEach((button) => {
    button.addEventListener('click', () => onChange(button.getAttribute('data-admin-section')));
  });
}

function renderStaffTable(container) {
  const users = GesherMockStore.getStaffUsers();
  container.innerHTML = `
    <h2 class="mt-0">${t('staffTitle')}</h2>
    <p class="section-lead">
      ${t('staffLead')}
    </p>
    ${tableScrollOpen(t('tableStaff'))}<table class="table">
      <thead>
        <tr>
          <th>${t('colName')}</th>
          <th>${t('colEmail')}</th>
          <th>${t('colRole')}</th>
          <th>${t('colStaffNumber')}</th>
        </tr>
      </thead>
      <tbody>
        ${users
          .map(
            (user) => `
          <tr>
            <td><strong>${loc(user.displayName)}</strong></td>
            <td><bdi dir="ltr">${user.email}</bdi></td>
            <td><span class="chip">${roleLabel(user.role)}</span></td>
            <td><bdi dir="ltr">${user.badgeId}</bdi></td>
          </tr>`,
          )
          .join('')}
      </tbody>
    </table></div>
  `;
}

function settingsToggleRow(id, label, description, checked) {
  return `
    <label class="settings-toggle" for="${id}">
      <div>
        <strong>${label}</strong>
        <p class="hint">${description}</p>
      </div>
      <input id="${id}" type="checkbox" ${checked ? 'checked' : ''} />
    </label>
  `;
}

function renderSettingsPanel(container, session) {
  const settings = GesherMockStore.getSettings();

  container.innerHTML = `
    <h2 class="mt-0">${t('settingsTitle')}</h2>
    <form id="settings-form" class="settings-form">
      ${settingsToggleRow(
        'setting-maintenance',
        t('settingMaintenance'),
        t('settingMaintenanceHint'),
        settings.maintenanceMode,
      )}
      ${settingsToggleRow(
        'setting-public-petitions',
        t('settingPublic'),
        t('settingPublicHint'),
        settings.publicPetitionsEnabled,
      )}
      ${settingsToggleRow(
        'setting-require-otp',
        t('settingRequireCode'),
        t('settingRequireCodeHint'),
        settings.requireOtpForStaffActions,
      )}
      ${settingsToggleRow(
        'setting-otp-hint',
        t('settingCodeHint'),
        t('settingCodeHintText'),
        settings.mockOtpHintVisible,
      )}
      <div class="field">
        <label for="setting-locale">${t('settingLocale')}</label>
        <select id="setting-locale" class="input input--narrow" aria-describedby="setting-locale-hint">
          ${GesherI18n.LOCALES.map(
            (item) =>
              `<option value="${item.id}" lang="${item.id}" ${settings.defaultLocale === item.id ? 'selected' : ''}>${item.name}</option>`,
          ).join('')}
        </select>
        <p class="hint" id="setting-locale-hint">${t('settingLocaleHint')}</p>
      </div>
      <div class="action-bar">
        <button class="btn btn--primary" type="submit">${t('btnSaveSettings')}</button>
      </div>
      <p id="settings-message" class="form-message"></p>
    </form>

    <hr / class="divider divider--xl">

    <section id="demo-data" class="demo-data" aria-labelledby="demo-data-title">
    <h2 id="demo-data-title">${t('demoDataTitle')}</h2>
    <p class="section-lead">
      ${t('demoDataLead')}
    </p>
    <div class="action-bar">
      <button class="btn btn--secondary" type="button" id="export-mock-btn">${t('btnExport')}</button>
      <label class="btn btn--secondary">
        ${t('btnImport')}
        <input id="import-mock-file" type="file" accept="application/json,.json" hidden />
      </label>
    </div>
    <p id="sync-message" class="form-message"></p>

    <hr / class="divider divider--xl">

    <h2>${t('resetTitle')}</h2>
    <p class="section-lead">
      ${t('resetLead')}
    </p>
    <div class="action-bar">
      <button class="btn btn--secondary" type="button" id="reset-mock-btn">${t('btnReset')}</button>
      <button class="btn btn--secondary" type="button" id="clear-audit-btn">${t('btnClearAudit')}</button>
    </div>
    <p id="danger-message" class="form-message"></p>
    </section>
  `;

  container.querySelector('#settings-form').addEventListener('submit', (event) => {
    event.preventDefault();
    handleSaveSettings(session, container);
  });

  container.querySelector('#reset-mock-btn').addEventListener('click', () => {
    handleResetMockData(session, container);
  });

  container.querySelector('#clear-audit-btn').addEventListener('click', () => {
    handleClearAuditLog(session, container);
  });

  container.querySelector('#export-mock-btn').addEventListener('click', () => {
    handleExportMock(container);
  });

  container.querySelector('#import-mock-file').addEventListener('change', (event) => {
    handleImportMock(event, session, container);
  });
}

function handleExportMock(root) {
  const messageEl = root.querySelector('#sync-message');
  messageEl.textContent = '';

  const blob = new Blob([GesherMockStore.exportSnapshot()], { type: 'application/json' });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = `gesher-mock-${GesherMockStore.readData().version || 'snapshot'}.json`;
  link.click();
  URL.revokeObjectURL(url);

  setMessageTone(messageEl, 'success');
  messageEl.textContent = t('exportDone');
}

async function handleImportMock(event, session, root) {
  const messageEl = root.querySelector('#sync-message');
  messageEl.textContent = '';

  const input = event.target;
  const file = input.files && input.files[0];
  if (!file) {
    return;
  }

  const confirmed = await confirmStaffOtp(t('confirmImport'));
  if (!confirmed) {
    input.value = '';
    return;
  }

  try {
    const text = await file.text();
    const result = GesherMockStore.importSnapshot(text);
    if (!result.ok) {
      setMessageTone(messageEl, 'error');
      messageEl.textContent =
        result.error === 'version_mismatch'
          ? t('importVersionMismatch', { file: result.snapshotVersion, current: result.currentVersion })
          : t('importFailed');
      input.value = '';
      return;
    }

    GesherMockStore.appendAuditEntry({
      actorId: session.id,
      actorName: session.displayName,
      role: session.role,
      entityType: 'system',
      entityId: 'mock-store',
      action: 'import_snapshot',
      note: file.name,
    });

    setMessageTone(messageEl, 'success');
    messageEl.textContent = t('importDone');
  } catch {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = t('importUnreadable');
  }

  input.value = '';
}

async function handleSaveSettings(session, root) {
  const messageEl = root.querySelector('#settings-message');
  messageEl.textContent = '';

  const confirmed = await confirmStaffOtp(t('confirmSaveSettings'));
  if (!confirmed) {
    return;
  }

  const patch = {
    maintenanceMode: root.querySelector('#setting-maintenance').checked,
    publicPetitionsEnabled: root.querySelector('#setting-public-petitions').checked,
    requireOtpForStaffActions: root.querySelector('#setting-require-otp').checked,
    mockOtpHintVisible: root.querySelector('#setting-otp-hint').checked,
    defaultLocale: root.querySelector('#setting-locale').value,
  };

  GesherMockStore.updateSettings(patch);
  GesherMockStore.appendAuditEntry({
    actorId: session.id,
    actorName: session.displayName,
    role: session.role,
    entityType: 'system',
    entityId: 'portal-settings',
    action: 'settings_update',
    note: text4('noteSettingsSaved'),
  });

  // Without a personal choice the portal follows the default: switch at once (the section is drawn again,
  // so the message is written into the new one, in the new language).
  GesherI18n.refresh();
  const savedEl = document.getElementById('settings-message') || messageEl;
  setMessageTone(savedEl, 'success');
  savedEl.textContent = t('settingsSaved');
}

async function handleResetMockData(session, root) {
  const messageEl = root.querySelector('#danger-message');
  messageEl.textContent = '';

  const confirmed = await confirmStaffOtp(t('confirmReset'));
  if (!confirmed) {
    return;
  }

  GesherMockStore.resetData();
  GesherMockStore.appendAuditEntry({
    actorId: session.id,
    actorName: session.displayName,
    role: session.role,
    entityType: 'system',
    entityId: 'mock-store',
    action: 'reset_mock_data',
    note: text4('noteDemoReset'),
  });

  setMessageTone(messageEl, 'success');
  messageEl.textContent = t('resetDone');
}

async function handleClearAuditLog(session, root) {
  const messageEl = root.querySelector('#danger-message');
  messageEl.textContent = '';

  const confirmed = await confirmStaffOtp(t('confirmClearAudit'));
  if (!confirmed) {
    return;
  }

  GesherMockStore.clearAuditLog();
  GesherMockStore.appendAuditEntry({
    actorId: session.id,
    actorName: session.displayName,
    role: session.role,
    entityType: 'system',
    entityId: 'audit-log',
    action: 'clear_audit_log',
    note: null,
  });

  setMessageTone(messageEl, 'success');
  messageEl.textContent = t('clearDone');

  const auditHost = root.closest('[data-admin-root]')?.querySelector('[data-admin-audit-host]');
  if (auditHost && auditHost._refreshAudit) {
    auditHost._refreshAudit();
  }
}

function renderAuditFilters(container, activeFilter, onChange) {
  container.innerHTML = AUDIT_ENTITY_FILTERS.map(
    (filter) => `
      <button type="button" class="filter-chip ${filter.id === activeFilter ? 'is-active' : ''}" data-audit-filter="${filter.id}">${filter.id === activeFilter ? FILTER_CHECK_ICON : ''}
        ${t(filter.labelKey)}
      </button>`,
  ).join('');

  container.querySelectorAll('[data-audit-filter]').forEach((button) => {
    button.addEventListener('click', () => onChange(button.getAttribute('data-audit-filter')));
  });
}

function renderAuditTable(container, entries) {
  if (entries.length === 0) {
    container.innerHTML = `<p>${t('emptyAudit')}</p>`;
    return;
  }

  container.innerHTML = `
    ${tableScrollOpen(t('tableAudit'))}<table class="table table--compact">
      <thead>
        <tr>
          <th>${t('colTime')}</th>
          <th>${t('colStaffMember')}</th>
          <th>${t('colObject')}</th>
          <th>${t('colAction')}</th>
          <th>${t('colComment')}</th>
        </tr>
      </thead>
      <tbody>
        ${entries
          .map(
            (entry) => `
          <tr>
            <td class="nowrap">${formatAuditTimestamp(entry.at)}</td>
            <td>
              <strong>${loc(entry.actorName)}</strong><br>
              <span class="text-meta--sm">${roleLabel(entry.role)}</span>
            </td>
            <td>
              ${entityTypeLabel(entry.entityType)}<br>
              <span class="text-meta--sm"><bdi dir="ltr">${entry.entityId}</bdi></span>
            </td>
            <td>${auditActionLabel(entry.action)}</td>
            <td class="cell-note">${auditNoteText(entry.note)}</td>
          </tr>`,
          )
          .join('')}
      </tbody>
    </table></div>
  `;
}

function renderAuditPanel(container) {
  const filtersHost = document.createElement('div');
  filtersHost.className = 'filter-row';
  const tableHost = document.createElement('div');
  tableHost.setAttribute('data-admin-audit-host', '');

  container.innerHTML = `
    <h2 class="mt-0">${t('adminSectionAudit')}</h2>
    <p class="section-lead">
      ${t('auditLead')}
    </p>
  `;
  container.appendChild(filtersHost);
  container.appendChild(tableHost);

  function refreshAudit() {
    const items = filterAuditEntries(GesherMockStore.getAuditLog(), _adminView.auditFilter);
    renderAuditFilters(filtersHost, _adminView.auditFilter, (filterId) => {
      _adminView.auditFilter = filterId;
      refreshAudit();
    });
    renderAuditTable(tableHost, items);
  }

  tableHost._refreshAudit = refreshAudit;
  refreshAudit();
}

function renderAdminModule(container, session) {
  if (!canAdmin(session.role)) {
    container.innerHTML = `<p>${t('adminOnly')}</p>`;
    return;
  }

  const navHost = document.createElement('div');
  navHost.className = 'filter-row';
  navHost.classList.add('mb-md');

  const contentHost = document.createElement('div');
  contentHost.setAttribute('data-admin-root', '');

  container.innerHTML = '';
  container.appendChild(navHost);
  container.appendChild(contentHost);

  function renderSection() {
    renderAdminSectionNav(navHost, _adminView.section, (sectionId) => {
      _adminView.section = sectionId;
      renderSection();
    });

    if (_adminView.section === 'staff') {
      renderStaffTable(contentHost);
      return;
    }

    if (_adminView.section === 'settings') {
      renderSettingsPanel(contentHost, session);
      return;
    }

    renderAuditPanel(contentHost);
  }

  renderSection();
}
