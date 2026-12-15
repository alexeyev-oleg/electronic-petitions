const COMPLAINT_FILTERS = [
  { id: 'all', labelKey: 'filterAll' },
  { id: 'triage', labelKey: 'filterReceived' },
  { id: 'in_progress', labelKey: 'filterInProgress' },
  { id: 'resolved', labelKey: 'filterResolved' },
];

const DEPARTMENT_OPTIONS = [
  { id: 'sanitation', labelKey: 'deptSanitation' },
  { id: 'lighting', labelKey: 'deptLighting' },
  { id: 'roads', labelKey: 'deptRoads' },
  { id: 'parks', labelKey: 'deptParks' },
];

function departmentLabel(key) {
  if (!key) {
    return t('deptNone');
  }
  const match = DEPARTMENT_OPTIONS.find((item) => item.id === key);
  return match ? t(match.labelKey) : key;
}

/** Department name in one given language (for notes stored in every language). */
function departmentLabelIn(key, localeId) {
  const match = DEPARTMENT_OPTIONS.find((item) => item.id === key);
  return match ? text4(match.labelKey)[localeId] : key;
}

function filterComplaints(complaints, filterId) {
  if (filterId === 'all') {
    return complaints;
  }
  return complaints.filter((item) => item.status === filterId);
}

function canOperateComplaints(role) {
  return ['operator', 'admin', 'supervisor'].includes(role);
}

function canReopenComplaint(role) {
  return ['supervisor', 'admin'].includes(role);
}

function complaintDetailPath(id) {
  return pagePath(`/complaint.html?id=${encodeURIComponent(id)}`);
}

function renderComplaintFilters(container, activeFilter, onChange) {
  container.innerHTML = COMPLAINT_FILTERS.map(
    (filter) => `
      <button type="button" class="filter-chip ${filter.id === activeFilter ? 'is-active' : ''}" data-filter="${filter.id}">${filter.id === activeFilter ? FILTER_CHECK_ICON : ''}
        ${t(filter.labelKey)}
      </button>`,
  ).join('');

  container.querySelectorAll('[data-filter]').forEach((button) => {
    button.addEventListener('click', () => onChange(button.getAttribute('data-filter')));
  });
}

function renderComplaintsTable(container, complaints, options = {}) {
  const { clickable = true } = options;
  if (complaints.length === 0) {
    container.innerHTML = `<p>${t('emptyComplaints')}</p>`;
    return;
  }

  container.innerHTML = `
    ${tableScrollOpen(t('tableComplaints'))}<table class="table">
      <thead>
        <tr>
          <th>${t('colNumber')}</th>
          <th>${t('colComplaint')}</th>
          <th>${t('colStatus')}</th>
          <th>${t('colDepartment')}</th>
          <th>${t('colAddress')}</th>
        </tr>
      </thead>
      <tbody>
        ${complaints
          .map((item) => {
            const rowClass = clickable ? 'table-row-link' : '';
            const attrs = clickable
              ? `class="${rowClass}" data-complaint-id="${item.id}"`
              : '';
            return `
          <tr ${attrs}>
            <td><bdi dir="ltr">${item.id}</bdi></td>
            <td>
              <strong>${loc(item.title)}</strong><br>
              <span class="text-meta">${formatDate(item.submittedAt)}</span>
            </td>
            <td><span class="${statusChipClass(item.status)}">${formatStatus(item.status)}</span></td>
            <td>${departmentLabel(item.department)}</td>
            <td>${loc(item.locationLabel)}</td>
          </tr>`;
          })
          .join('')}
      </tbody>
    </table></div>
  `;

  if (clickable) {
    container.querySelectorAll('[data-complaint-id]').forEach((row) => {
      row.addEventListener('click', () => {
        const id = row.getAttribute('data-complaint-id');
        window.location.href = complaintDetailPath(id);
      });
    });
  }
}

function applyComplaintAction({ complaintId, session, action, department, note }) {
  const complaint = GesherMockStore.findComplaintById(complaintId);
  if (!complaint) {
    return { ok: false, error: 'not_found' };
  }

  let patch = {};

  switch (action) {
    case 'assign_department':
      if (!canOperateComplaints(session.role)) {
        return { ok: false, error: 'forbidden' };
      }
      if (complaint.status !== 'triage') {
        return { ok: false, error: 'invalid_status' };
      }
      if (!department) {
        return { ok: false, error: 'department_required' };
      }
      patch = {
        status: 'in_progress',
        department,
        assignedOperatorLabel: session.displayName,
        operatorNote: note?.trim() || text4('noteAssigned', { dept: (id) => departmentLabelIn(department, id) }),
      };
      break;
    case 'resolve':
      if (!canOperateComplaints(session.role)) {
        return { ok: false, error: 'forbidden' };
      }
      if (complaint.status !== 'in_progress') {
        return { ok: false, error: 'invalid_status' };
      }
      if (!note || !note.trim()) {
        return { ok: false, error: 'note_required' };
      }
      patch = {
        status: 'resolved',
        resolutionNote: note.trim(),
      };
      break;
    case 'return_to_triage':
      if (!canReopenComplaint(session.role)) {
        return { ok: false, error: 'forbidden' };
      }
      if (!['in_progress', 'resolved'].includes(complaint.status)) {
        return { ok: false, error: 'invalid_status' };
      }
      patch = {
        status: 'triage',
        department: null,
        assignedOperatorLabel: null,
        resolutionNote: null,
        operatorNote: note?.trim() || text4('noteReturnedBySupervisor'),
      };
      break;
    default:
      return { ok: false, error: 'unknown_action' };
  }

  const updated = GesherMockStore.updateComplaint(complaintId, patch);
  GesherMockStore.appendAuditEntry({
    actorId: session.id,
    actorName: session.displayName,
    role: session.role,
    entityType: 'complaint',
    entityId: complaintId,
    action,
    note: note || department || null,
  });

  return { ok: true, complaint: updated };
}
