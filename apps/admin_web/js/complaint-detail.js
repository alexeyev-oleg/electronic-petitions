function complaintIdFromQuery() {
  return new URLSearchParams(window.location.search).get('id');
}

function renderComplaintDetail(container, complaint) {
  const coords =
    complaint.latitude != null && complaint.longitude != null
      ? `${complaint.latitude.toFixed(4)}, ${complaint.longitude.toFixed(4)}`
      : '—';

  container.innerHTML = `
    <div class="detail-head">
      <div>
        <span class="${statusChipClass(complaint.status)}">${formatStatus(complaint.status)}</span>
        <span class="chip ms-xs">${departmentLabel(complaint.department)}</span>
      </div>
      <span class="text-meta">${formatDate(complaint.submittedAt)}</span>
    </div>

    <p class="my-md">${loc(complaint.description)}</p>

    <dl class="meta-grid">
      <div><dt>Номер</dt><dd>${complaint.id}</dd></div>
      <div><dt>Адрес</dt><dd>${loc(complaint.locationLabel)}</dd></div>
      <div><dt>Координаты</dt><dd>${coords}</dd></div>
      ${loc(complaint.assignedOperatorLabel) ? `<div><dt>Оператор</dt><dd>${loc(complaint.assignedOperatorLabel)}</dd></div>` : ''}
      ${loc(complaint.operatorNote) ? `<div><dt>Заметка оператора</dt><dd>${loc(complaint.operatorNote)}</dd></div>` : ''}
      ${loc(complaint.resolutionNote) ? `<div><dt>Решение</dt><dd>${loc(complaint.resolutionNote)}</dd></div>` : ''}
    </dl>
  `;
}

function departmentSelectHtml(selectedId) {
  const options = DEPARTMENT_OPTIONS.map(
    (item) =>
      `<option value="${item.id}" ${item.id === selectedId ? 'selected' : ''}>${item.label}</option>`,
  ).join('');
  return `
    <select id="complaint-department" class="input">
      <option value="">Выберите отдел</option>
      ${options}
    </select>
  `;
}

function renderComplaintActions(container, complaint, session) {
  const parts = [];

  if (canOperateComplaints(session.role) && complaint.status === 'triage') {
    parts.push(`
      <div>
        <h2 class="mt-0">Назначение в отдел</h2>
        <div class="field">
          <label for="complaint-department">Ответственный отдел</label>
          ${departmentSelectHtml(complaint.department)}
        </div>
        <div class="field">
          <label for="operator-note">Комментарий (необязательно)</label>
          <textarea id="operator-note" rows="2" class="input">${complaint.operatorNote || ''}</textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--primary" type="button" data-action="assign_department">Назначить и взять в работу</button>
        </div>
      </div>
    `);
  }

  if (canOperateComplaints(session.role) && complaint.status === 'in_progress') {
    parts.push(`
      <div>
        <h2 class="mt-0">Закрытие жалобы</h2>
        <div class="field">
          <label for="resolution-note">Описание решения</label>
          <textarea id="resolution-note" rows="3" class="input">${complaint.resolutionNote || ''}</textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--primary" type="button" data-action="resolve">Отметить решённой</button>
        </div>
      </div>
    `);
  }

  if (canReopenComplaint(session.role) && ['in_progress', 'resolved'].includes(complaint.status)) {
    parts.push(`
      <div>
        <h2 class="mt-0">Супервизия</h2>
        <div class="field">
          <label for="reopen-note">Причина возврата (необязательно)</label>
          <textarea id="reopen-note" rows="2" class="input"></textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--secondary" type="button" data-action="return_to_triage">Вернуть на проверку</button>
        </div>
      </div>
    `);
  }

  if (parts.length === 0) {
    container.innerHTML = `
      <div class="banner banner--muted">
        Для текущей роли и статуса жалобы действия недоступны.
      </div>
    `;
    return;
  }

  container.innerHTML = parts.join('<hr / class="divider">');

  container.querySelectorAll('[data-action]').forEach((button) => {
    button.addEventListener('click', () =>
      handleComplaintAction(button.getAttribute('data-action'), complaint.id, session),
    );
  });
}

async function handleComplaintAction(action, complaintId, session) {
  const messageEl = document.getElementById('action-message');
  messageEl.textContent = '';

  const department = document.getElementById('complaint-department')?.value || '';
  const operatorNote = document.getElementById('operator-note')?.value || '';
  const resolutionNote = document.getElementById('resolution-note')?.value || '';
  const reopenNote = document.getElementById('reopen-note')?.value || '';

  if (action === 'assign_department' && !department) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = 'Выберите отдел для назначения.';
    return;
  }

  if (action === 'resolve' && !resolutionNote.trim()) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = 'Укажите описание решения.';
    return;
  }

  const actionLabels = {
    assign_department: 'назначить жалобу в отдел и взять в работу',
    resolve: 'отметить жалобу решённой',
    return_to_triage: 'вернуть жалобу на проверку',
  };

  const confirmed = await confirmStaffOtp(`Подтвердите действие: ${actionLabels[action]}.`);
  if (!confirmed) {
    return;
  }

  const result = applyComplaintAction({
    complaintId,
    session,
    action,
    department: department || null,
    note: action === 'resolve' ? resolutionNote : action === 'return_to_triage' ? reopenNote : operatorNote,
  });

  if (!result.ok) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = 'Не удалось выполнить действие.';
    return;
  }

  setMessageTone(messageEl, 'success');
  messageEl.textContent = 'Действие сохранено.';

  document.getElementById('complaint-title').textContent = loc(result.complaint.title);
  renderComplaintDetail(document.getElementById('complaint-detail'), result.complaint);
  renderComplaintActions(document.getElementById('complaint-actions'), result.complaint, session);
}

document.addEventListener('DOMContentLoaded', async () => {
  const session = await requireStaffSession();
  if (!session) {
    return;
  }

  const complaintId = complaintIdFromQuery();
  if (!complaintId) {
    window.location.href = pagePath('/dashboard.html');
    return;
  }

  const complaint = GesherMockStore.findComplaintById(complaintId);
  if (!complaint) {
    document.getElementById('complaint-detail').innerHTML = '<p>Жалоба не найдена.</p>';
    return;
  }

  renderLogo(document.getElementById('sidebar-logo'), true);
  document.getElementById('user-name').textContent = session.displayName;
  document.getElementById('role-chip').textContent = roleLabel(session.role);
  document.getElementById('complaint-title').textContent = loc(complaint.title);
  document.getElementById('complaint-subtitle').textContent = `№ ${complaint.id}`;

  document.getElementById('back-dashboard').href = pagePath('/dashboard.html');
  document.getElementById('sign-out-btn').addEventListener('click', signOutStaff);
  attachPrintButton('print-btn');

  renderComplaintDetail(document.getElementById('complaint-detail'), complaint);
  renderComplaintActions(document.getElementById('complaint-actions'), complaint, session);
});
