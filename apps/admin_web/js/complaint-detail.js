function complaintIdFromQuery() {
  return new URLSearchParams(window.location.search).get('id');
}

function renderComplaintDetail(container, complaint) {
  const coords =
    complaint.latitude != null && complaint.longitude != null
      ? `<bdi dir="ltr">${complaint.latitude.toFixed(4)}, ${complaint.longitude.toFixed(4)}</bdi>`
      : '—';

  container.innerHTML = `
    <div class="detail-layout${itemPhotos(complaint).length ? ' detail-layout--photo' : ''}">
    <div class="detail-head">
      <div>
        <span class="${statusChipClass(complaint.status)}">${formatStatus(complaint.status)}</span>
        <span class="chip ms-xs">${departmentLabel(complaint.department)}</span>
      </div>
      <span class="text-meta">${formatDate(complaint.submittedAt)}</span>
    </div>

    <p class="my-md">${loc(complaint.description)}</p>

    <dl class="meta-grid">
      <div><dt>${t('fieldNumber')}</dt><dd><bdi dir="ltr">${complaint.id}</bdi></dd></div>
      <div><dt>${t('fieldAddress')}</dt><dd>${loc(complaint.locationLabel)}${mapLinkHtml(complaint) ? ` ${mapLinkHtml(complaint)}` : ''}</dd></div>
      <div><dt>${t('fieldCoordinates')}</dt><dd>${coords}</dd></div>
      ${loc(complaint.assignedOperatorLabel) ? `<div><dt>${t('fieldOperator')}</dt><dd>${loc(complaint.assignedOperatorLabel)}</dd></div>` : ''}
      ${loc(complaint.operatorNote) ? `<div><dt>${t('fieldOperatorNote')}</dt><dd>${loc(complaint.operatorNote)}</dd></div>` : ''}
      ${loc(complaint.resolutionNote) ? `<div><dt>${t('fieldResolution')}</dt><dd>${loc(complaint.resolutionNote)}</dd></div>` : ''}
    </dl>
    ${renderPhotoBlock(complaint)}
    </div>
  `;
}

function departmentSelectHtml(selectedId) {
  const options = DEPARTMENT_OPTIONS.map(
    (item) =>
      `<option value="${item.id}" ${item.id === selectedId ? 'selected' : ''}>${t(item.labelKey)}</option>`,
  ).join('');
  return `
    <select id="complaint-department" class="input">
      <option value="">${t('chooseDepartment')}</option>
      ${options}
    </select>
  `;
}

function renderComplaintActions(container, complaint, session) {
  const parts = [];

  if (canOperateComplaints(session.role) && complaint.status === 'triage') {
    parts.push(`
      <div>
        <h2 class="mt-0">${t('assignTitle')}</h2>
        <div class="field">
          <label for="complaint-department">${t('responsibleDepartment')}</label>
          ${departmentSelectHtml(complaint.department)}
        </div>
        <div class="field">
          <label for="operator-note">${t('commentOptional')}</label>
          <textarea id="operator-note" rows="2" class="input">${loc(complaint.operatorNote)}</textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--primary" type="button" data-action="assign_department">${t('btnAssign')}</button>
        </div>
      </div>
    `);
  }

  if (canOperateComplaints(session.role) && complaint.status === 'in_progress') {
    parts.push(`
      <div>
        <h2 class="mt-0">${t('closeComplaintTitle')}</h2>
        <div class="field">
          <label for="resolution-note">${t('resolutionLabel')}</label>
          <textarea id="resolution-note" rows="3" class="input">${loc(complaint.resolutionNote)}</textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--primary" type="button" data-action="resolve">${t('btnMarkResolved')}</button>
        </div>
      </div>
    `);
  }

  if (canReopenComplaint(session.role) && ['in_progress', 'resolved'].includes(complaint.status)) {
    parts.push(`
      <div>
        <h2 class="mt-0">${t('supervisionTitle')}</h2>
        <div class="field">
          <label for="reopen-note">${t('returnReasonLabel')}</label>
          <textarea id="reopen-note" rows="2" class="input"></textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--secondary" type="button" data-action="return_to_triage">${t('btnReturnForReview')}</button>
        </div>
      </div>
    `);
  }

  if (parts.length === 0) {
    container.innerHTML = `
      <div class="banner banner--muted">
        ${t('noActionsComplaint')}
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
    messageEl.textContent = t('errDepartment');
    return;
  }

  if (action === 'resolve' && !resolutionNote.trim()) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = t('errResolution');
    return;
  }

  const confirmKey = action === 'return_to_triage' ? 'confirm.return_complaint' : `confirm.${action}`;
  const confirmed = await confirmStaffOtp(t('confirmPrefix', { action: t(confirmKey) }));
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
    messageEl.textContent = t('actionFailed');
    return;
  }

  setMessageTone(messageEl, 'success');
  messageEl.textContent = t('actionSaved');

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

  renderLogo(document.getElementById('sidebar-logo'), true);
  GesherI18n.mountSwitcher(document.getElementById('locale-host'));
  document.getElementById('sign-out-btn').addEventListener('click', signOutStaff);
  attachPrintButton('print-btn');

  // Drawn again when the language changes; what the user typed in the action fields is kept.
  function draw() {
    const back = document.getElementById('back-link');
    back.href = listHref('complaints', 'all');
    document.getElementById('back-link-text').textContent = t('backToComplaints');
    GesherShell.mount(session, { activeId: 'complaints', barTitle: () => t('barComplaint', { id: complaintId }) });
    const complaint = GesherMockStore.findComplaintById(complaintId);
    document.getElementById('user-name').textContent = loc(session.displayName);
    document.getElementById('role-chip').textContent = roleLabel(session.role);
    if (!complaint) {
      document.getElementById('complaint-detail').innerHTML = `<p>${t('complaintNotFound')}</p>`;
      return;
    }
    document.getElementById('complaint-title').textContent = loc(complaint.title);
    document.getElementById('complaint-subtitle').innerHTML = `${t('colNumber')} <bdi dir="ltr">${complaint.id}</bdi>`;
    renderComplaintDetail(document.getElementById('complaint-detail'), complaint);
    GesherI18n.redrawKeepingFields(document.getElementById('complaint-actions'), () =>
      renderComplaintActions(document.getElementById('complaint-actions'), complaint, session),
    );
  }

  GesherI18n.onChange(() => {
    document.getElementById('action-message').textContent = '';
    draw();
  });
  draw();
});
