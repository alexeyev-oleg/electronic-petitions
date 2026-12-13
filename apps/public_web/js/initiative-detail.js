function initiativeIdFromQuery() {
  return new URLSearchParams(window.location.search).get('id');
}

function renderInitiativeDetail(petition) {
  const percent = signaturePercent(petition);
  const collected = hadSignatureCollection(petition);
  const timeLeft = collectionTimeText(petition);
  const facts = [
    petition.number ? t('petitionNumber').replace('{number}', ltrNumber(petition.number)) : '',
    petition.submittedAt
      ? t('submittedOn').replace('{date}', ltrDate(petition.submittedAt, 'initiative-detail__date'))
      : '',
    loc(petition.district),
  ].filter(Boolean);
  const host = document.getElementById('initiative-detail');
  if (!host) {
    return;
  }

  const pageUrl = gesherSiteUrl(
    `/initiative.html?id=${encodeURIComponent(petition.id)}`,
  );

  host.innerHTML = `
    <div class="initiative-detail__meta">
      ${statusChip(petition.status)}
      <span class="chip">${categoryLabel(petition.category)}</span>
    </div>
    <p class="initiative-detail__facts">${facts.join(' · ')}</p>
    ${timeLeft ? `<p class="initiative-detail__time-left">${timeLeft}</p>` : ''}

    <h1 class="initiative-detail__title">${loc(petition.title)}</h1>
    ${petition.coverImage ? `<img class="initiative-card__cover initiative-detail__cover" src="${mediaPath(petition.coverImage)}" alt="" />` : ''}
    <p class="initiative-detail__summary">${loc(petition.summary)}</p>

    <section class="detail-panel">
      <h2>${t('trackingTitle')}</h2>
      ${renderTrackingStepper(petition)}
    </section>

    ${
      collected
        ? `
    <section class="detail-panel">
      <h2>${t('timelineCollect')}</h2>
      <p>${signaturesText(petition)} (${ltrNumber(`${percent}%`)})</p>
      <div class="progress-track progress-track--lg"><div class="progress-fill" style="width:${percent}%"></div></div>
    </section>`
        : ''
    }

    ${
      publicResponseText(petition)
        ? `
    <section class="detail-panel detail-panel--highlight">
      <h2>${t(petition.status === 'rejected' ? 'rejectionReasonTitle' : 'officialResponseTitle')}</h2>
      <p>${publicResponseText(petition)}</p>
    </section>`
        : ''
    }

    ${petition.status === 'rejected' ? '' : renderShareActions(pageUrl, loc(petition.title))}

<section class="detail-panel detail-panel--cta" data-testid="app-cta">
      <p>${petition.status === 'published' ? t('appCtaSign') : t('appCtaFollow')}</p>
      <div class="store-buttons">
        <a class="btn btn--primary" href="${pagePath('/download.html')}">${t('ctaDownload')}</a>
        ${renderComingSoonStoreButtons()}
      </div>
    </section>
  `;

  bindInitiativeShareControls(pageUrl);
}

async function refreshInitiativeDetailPage() {
  const backLink = document.getElementById('back-to-list');
  if (backLink) {
    backLink.querySelector('.back-link__text').textContent = t('backToList');
    backLink.href = pagePath('/initiatives.html');
  }

  const id = initiativeIdFromQuery();
  const host = document.getElementById('initiative-detail');

  if (!id || !host) {
    if (host) {
      host.innerHTML = `<p>${t('initiativeNotFound')}</p>`;
    }
    return;
  }

  try {
    const seed = await loadPublicSeed();
    if (!arePublicInitiativesEnabled(seed.settings)) {
      host.innerHTML = `<p>${t('initiativesDisabled')}</p>`;
      return;
    }

    const petition = findInitiativeById(seed.petitions, id);
    if (!isPublicInitiative(petition)) {
      host.innerHTML = `<p>${t('initiativeNotFound')}</p>`;
      document.title = `G.E.S.H.E.R. — ${t('initiativeNotFound')}`;
      return;
    }

    document.title = `G.E.S.H.E.R. — ${loc(petition.title)}`;
    const imageUrl = petition.coverImage
      ? `${window.location.origin}${mediaPath(petition.coverImage)}`
      : defaultOgImageUrl();
    setPageMeta({
      title: `G.E.S.H.E.R. — ${loc(petition.title)}`,
      description: loc(petition.summary),
      imageUrl,
      type: 'article',
      canonicalPath: `/initiative.html?id=${encodeURIComponent(petition.id)}`,
    });
    renderInitiativeDetail(petition);
  } catch {
    host.innerHTML = `<p>${t('dataLoadError')}</p>`;
  }
}

window.onPublicLocaleChange = () => {
  refreshInitiativeDetailPage();
};

document.addEventListener('DOMContentLoaded', () => {
  initPublicShell();
  refreshInitiativeDetailPage();
});
