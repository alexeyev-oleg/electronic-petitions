function enforcementIdFromQuery() {
  return new URLSearchParams(window.location.search).get('id');
}

function renderEnforcementDetail(container, report) {
  const coords =
    report.latitude != null && report.longitude != null
      ? `<bdi dir="ltr">${report.latitude.toFixed(4)}, ${report.longitude.toFixed(4)}</bdi>`
      : '—';

  const geoBanner = report.geoMismatch
    ? `
      <div class="banner banner--warning">
        <strong>${t('geoTitle')}</strong>
        <p class="mt-xs">${t('geoHint')}</p>
      </div>
    `
    : '';

  container.innerHTML = `
    ${geoBanner}
    <div class="detail-layout${itemPhotos(report).length ? ' detail-layout--photo' : ''}">
    <div class="detail-head">
      <div>
        <span class="${statusChipClass(report.status)}">${formatStatus(report.status)}</span>
        <span class="chip ms-xs">${trustLabel(report.trustLabel)}</span>
      </div>
      <span class="text-meta">${formatDate(report.submittedAt)}</span>
    </div>

    <p class="my-md">${loc(report.description)}</p>

    <dl class="meta-grid">
      <div><dt>${t('fieldNumber')}</dt><dd><bdi dir="ltr">${report.id}</bdi></dd></div>
      <div><dt>${t('fieldAddress')}</dt><dd>${loc(report.locationLabel)}${mapLinkHtml(report) ? ` ${mapLinkHtml(report)}` : ''}</dd></div>
      <div><dt>${t('fieldCoordinates')}</dt><dd>${coords}</dd></div>
      ${report.mergedCaseId ? `<div><dt>${t('fieldMergedCase')}</dt><dd><bdi dir="ltr">${report.mergedCaseId}</bdi></dd></div>` : ''}
      ${loc(report.actionNote) ? `<div><dt>${t('fieldCaseNote')}</dt><dd>${loc(report.actionNote)}</dd></div>` : ''}
      ${loc(report.oversightNote) ? `<div><dt>${t('fieldSupervisorNote')}</dt><dd>${loc(report.oversightNote)}</dd></div>` : ''}
    </dl>

    ${renderPhotoBlock(report)}
    </div>
  `;
}

function renderEnforcementActions(container, report, session) {
  if (!canOverseeEnforcement(session.role)) {
    container.innerHTML = `
      <div class="banner banner--muted">
        ${t('oversightOnly')}
      </div>
    `;
    return;
  }

  const parts = [];
  const closed = isEnforcementClosed(report.status);

  if (!closed && ['triage', 'review_required'].includes(report.status)) {
    parts.push(`
      <div>
        <h2 class="mt-0">${t('checkAndVisitTitle')}</h2>
        ${
          report.status === 'review_required'
            ? `
        <div class="field">
          <label for="manual-address">${t('correctedAddressLabel')}</label>
          <input id="manual-address" type="text" placeholder="${t('addressPlaceholder')}" class="input">
        </div>
        <div class="action-bar">
          <button class="btn btn--secondary" type="button" data-action="resolve_geo">${t('btnCorrectAddress')}</button>
        </div>
        <hr / class="divider">
        `
            : ''
        }
        <div class="field">
          <label for="dispatch-note">${t('commentOptional')}</label>
          <textarea id="dispatch-note" rows="2" class="input"></textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--primary" type="button" data-action="dispatch_task">${t('btnSchedule')}</button>
          <button class="btn btn--secondary" type="button" data-action="mark_invalid">${t('btnNotConfirmed')}</button>
        </div>
        <div class="field mt-md">
          <label for="merge-case-id">${t('caseNumberLabel')}</label>
          <input id="merge-case-id" type="text" placeholder="CASE-2024-001" dir="ltr" class="input">
        </div>
        <div class="action-bar">
          <button class="btn btn--secondary" type="button" data-action="merge_case">${t('btnMergeCase')}</button>
        </div>
      </div>
    `);
  }

  if (!closed && report.status === 'dispatch_task') {
    parts.push(`
      <div>
        <h2 class="mt-0">${t('outcomeTitle')}</h2>
        <div class="field">
          <label for="outcome-note">${t('commentOptional')}</label>
          <textarea id="outcome-note" rows="2" class="input"></textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--primary" type="button" data-action="validated_warning">${t('btnWarning')}</button>
          <button class="btn btn--primary" type="button" data-action="validated_fine">${t('btnFine')}</button>
          <button class="btn btn--secondary" type="button" data-action="validated_no_action">${t('btnNoMeasures')}</button>
        </div>
      </div>
    `);
  }

  if (closed && session.role === 'admin') {
    parts.push(`
      <div>
        <h2 class="mt-0">${t('adminTitle')}</h2>
        <div class="field">
          <label for="reopen-note">${t('returnReasonLabel')}</label>
          <textarea id="reopen-note" rows="2" class="input"></textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--secondary" type="button" data-action="reopen_to_triage">${t('btnReturnForReview')}</button>
        </div>
      </div>
    `);
  }

  if (parts.length === 0) {
    container.innerHTML = `
      <div class="banner banner--muted">
        ${t('noActionsViolation')}
      </div>
    `;
    return;
  }

  container.innerHTML = parts.join('<hr / class="divider">');

  container.querySelectorAll('[data-action]').forEach((button) => {
    button.addEventListener('click', () =>
      handleEnforcementAction(button.getAttribute('data-action'), report.id, session),
    );
  });
}

async function handleEnforcementAction(action, reportId, session) {
  const messageEl = document.getElementById('action-message');
  messageEl.textContent = '';

  const dispatchNote = document.getElementById('dispatch-note')?.value || '';
  const manualAddress = document.getElementById('manual-address')?.value || '';
  const mergeCaseId = document.getElementById('merge-case-id')?.value || '';
  const outcomeNote = document.getElementById('outcome-note')?.value || '';
  const reopenNote = document.getElementById('reopen-note')?.value || '';

  if (action === 'resolve_geo' && !manualAddress.trim()) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = t('errAddress');
    return;
  }

  if (action === 'merge_case' && !mergeCaseId.trim()) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = t('errCaseNumber');
    return;
  }

  const confirmed = await confirmStaffOtp(t('confirmPrefix', { action: t(`confirm.${action}`) }));
  if (!confirmed) {
    return;
  }

  const note =
    action === 'validated_warning' || action === 'validated_fine' || action === 'validated_no_action'
      ? outcomeNote
      : dispatchNote || reopenNote;

  const result = applyEnforcementAction({
    reportId,
    session,
    action,
    note,
    mergedCaseId: mergeCaseId || null,
    manualAddress: manualAddress || null,
  });

  if (!result.ok) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = t('actionFailed');
    return;
  }

  setMessageTone(messageEl, 'success');
  messageEl.textContent = t('actionSaved');

  document.getElementById('enforcement-title').textContent = loc(result.report.title);
  renderEnforcementDetail(document.getElementById('enforcement-detail'), result.report);
  renderEnforcementActions(document.getElementById('enforcement-actions'), result.report, session);
}

document.addEventListener('DOMContentLoaded', async () => {
  const session = await requireStaffSession();
  if (!session) {
    return;
  }

  const reportId = enforcementIdFromQuery();
  if (!reportId) {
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
    back.href = listHref('enforcement', 'all');
    document.getElementById('back-link-text').textContent = t('backToViolations');
    GesherShell.mount(session, { activeId: 'enforcement', barTitle: () => t('barViolation', { id: reportId }) });
    const report = GesherMockStore.findEnforcementById(reportId);
    document.getElementById('user-name').textContent = loc(session.displayName);
    document.getElementById('role-chip').textContent = roleLabel(session.role);
    if (!report) {
      document.getElementById('enforcement-detail').innerHTML = `<p>${t('reportNotFound')}</p>`;
      return;
    }
    document.getElementById('enforcement-title').textContent = loc(report.title);
    document.getElementById('enforcement-subtitle').innerHTML = `${t('colNumber')} <bdi dir="ltr">${report.id}</bdi>`;
    renderEnforcementDetail(document.getElementById('enforcement-detail'), report);
    GesherI18n.redrawKeepingFields(document.getElementById('enforcement-actions'), () =>
      renderEnforcementActions(document.getElementById('enforcement-actions'), report, session),
    );
  }

  GesherI18n.onChange(() => {
    document.getElementById('action-message').textContent = '';
    draw();
  });
  draw();
});
