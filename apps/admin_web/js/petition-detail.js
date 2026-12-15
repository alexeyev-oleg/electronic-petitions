function petitionIdFromQuery() {
  return new URLSearchParams(window.location.search).get('id');
}

function signaturePercent(petition) {
  if (!petition.signatureGoal) {
    return 0;
  }
  return Math.min(100, Math.round((petition.signatureCount / petition.signatureGoal) * 100));
}

function renderPetitionDetail(container, petition) {
  const percent = signaturePercent(petition);
  const signatures = t('signaturesOfGoal', {
    count: `<bdi dir="ltr"><strong>${formatNumber(petition.signatureCount)}</strong></bdi>`,
    goal: `<bdi dir="ltr">${formatNumber(petition.signatureGoal)}</bdi>`,
    percent: `<bdi dir="ltr">${percent}%</bdi>`,
  });
  container.innerHTML = `
    <div class="detail-head">
      <div>
        <span class="${statusChipClass(petition.status)}">${formatStatus(petition.status)}</span>
        <span class="chip ms-xs">${categoryLabel(petition.category)}</span>
      </div>
      <span class="text-meta">${formatDate(petition.submittedAt)}</span>
    </div>

    <p class="my-md">${loc(petition.summary)}</p>

    <div>
      ${signatures}
      <div class="progress-track"><div class="progress-fill" style="width:${percent}%"></div></div>
    </div>

    <dl class="meta-grid">
      <div><dt>${t('fieldNumber')}</dt><dd><bdi dir="ltr">${petition.id}</bdi></dd></div>
      ${loc(petition.moderationNote) ? `<div><dt>${t('fieldModerationNote')}</dt><dd>${loc(petition.moderationNote)}</dd></div>` : ''}
      ${loc(petition.rejectionReason) ? `<div><dt>${t('fieldRejectionReason')}</dt><dd>${loc(petition.rejectionReason)}</dd></div>` : ''}
      ${loc(petition.officialResponse) ? `<div><dt>${t('fieldOfficialResponse')}</dt><dd>${loc(petition.officialResponse)}</dd></div>` : ''}
    </dl>
  `;
}

function renderPetitionActions(container, petition, session) {
  const parts = [];

  if (canModerate(session.role) && ['draft', 'moderation_review'].includes(petition.status)) {
    parts.push(`
      <div>
        <h2 class="mt-0">${t('moderationTitle')}</h2>
        <div class="field">
          <label for="moderation-note">${t('moderationNoteLabel')}</label>
          <textarea id="moderation-note" rows="3" class="input">${loc(petition.moderationNote)}</textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--primary" type="button" data-action="approve">${t('btnPublish')}</button>
          <button class="btn btn--secondary" type="button" data-action="request_changes">${t('btnRequestChanges')}</button>
          <button class="btn btn--secondary" type="button" data-action="reject">${t('btnReject')}</button>
        </div>
      </div>
    `);
  }

  if (canPublishResponse(session.role) && petition.status === 'published') {
    parts.push(`
      <div>
        <h2 class="mt-0">${t('officialTitle')}</h2>
        <div class="field">
          <label for="official-response">${t('responseLabel')}</label>
          <textarea id="official-response" rows="4" class="input">${loc(petition.officialResponse)}</textarea>
        </div>
        <div class="action-bar">
          <button class="btn btn--primary" type="button" data-action="official_response">${t('btnSaveResponse')}</button>
        </div>
      </div>
    `);
  }

  if (parts.length === 0) {
    container.innerHTML = `
      <div class="banner banner--muted">
        ${t('noActionsPetition')}
      </div>
    `;
    return;
  }

  container.innerHTML = parts.join('<hr / class="divider">');

  container.querySelectorAll('[data-action]').forEach((button) => {
    button.addEventListener('click', () =>
      handlePetitionAction(button.getAttribute('data-action'), petition.id, session),
    );
  });
}

async function handlePetitionAction(action, petitionId, session) {
  const messageEl = document.getElementById('action-message');
  messageEl.textContent = '';

  const moderationNote = document.getElementById('moderation-note')?.value || '';
  const officialResponse = document.getElementById('official-response')?.value || '';
  const note = action === 'official_response' ? officialResponse : moderationNote;

  if (action === 'request_changes' && !note.trim()) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = t('errChangesNote');
    return;
  }

  if (action === 'official_response' && !note.trim()) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = t('errResponseText');
    return;
  }

  const confirmed = await confirmStaffOtp(t('confirmPrefix', { action: t(`confirm.${action}`) }));
  if (!confirmed) {
    return;
  }

  const result = applyPetitionAction({
    petitionId,
    session,
    action,
    note,
  });

  if (!result.ok) {
    setMessageTone(messageEl, 'error');
    messageEl.textContent = t('actionFailed');
    return;
  }

  setMessageTone(messageEl, 'success');
  messageEl.textContent = t('actionSaved');

  document.getElementById('petition-title').textContent = loc(result.petition.title);
  renderPetitionDetail(document.getElementById('petition-detail'), result.petition);
  renderPetitionActions(document.getElementById('petition-actions'), result.petition, session);
}

document.addEventListener('DOMContentLoaded', async () => {
  const session = await requireStaffSession();
  if (!session) {
    return;
  }

  const petitionId = petitionIdFromQuery();
  if (!petitionId) {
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
    back.href = listHref('petitions', 'all');
    document.getElementById('back-link-text').textContent = t('backToPetitions');
    GesherShell.mount(session, { activeId: 'petitions', barTitle: () => t('barPetition', { id: petitionId }) });
    const petition = GesherMockStore.findPetitionById(petitionId);
    document.getElementById('user-name').textContent = loc(session.displayName);
    document.getElementById('role-chip').textContent = roleLabel(session.role);
    if (!petition) {
      document.getElementById('petition-detail').innerHTML = `<p>${t('petitionNotFound')}</p>`;
      return;
    }
    document.getElementById('petition-title').textContent = loc(petition.title);
    document.getElementById('petition-subtitle').innerHTML = `${t('colNumber')} <bdi dir="ltr">${petition.id}</bdi>`;
    renderPetitionDetail(document.getElementById('petition-detail'), petition);
    GesherI18n.redrawKeepingFields(document.getElementById('petition-actions'), () =>
      renderPetitionActions(document.getElementById('petition-actions'), petition, session),
    );
  }

  GesherI18n.onChange(() => {
    document.getElementById('action-message').textContent = '';
    draw();
  });
  draw();
});
