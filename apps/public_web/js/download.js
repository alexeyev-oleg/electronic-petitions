function renderFeatureList(text) {
  return `<ul class="info-steps">${text
    .split('|')
    .map((item) => `<li>${item.trim()}</li>`)
    .join('')}</ul>`;
}

/**
 * Download page for residents (stage 2.6): what the app does, honest store
 * placeholders, and how pilot participants get the install file. Build steps
 * for developers live in docs/mobile/build-apk.md, not here.
 */
function renderDownloadPage() {
  const host = document.getElementById('download-content');
  if (!host) {
    return;
  }

  host.innerHTML = `
    <h1>${t('downloadTitle')}</h1>
    <p class="lead">${t('downloadIntro')}</p>

    <section class="detail-panel">
      <h2>${t('downloadFeaturesTitle')}</h2>
      ${renderFeatureList(t('downloadFeaturesList'))}
    </section>

    <div id="stores"></div>
    ${renderStoreButtonsPanel()}

    <section class="detail-panel detail-panel--highlight">
      <h2>${t('downloadPilotTitle')}</h2>
      <p>${t('downloadPilotText')}</p>
    </section>

    <p class="info-note">${t('downloadMockNotice')}</p>
  `;

  setPageMeta({
    title: t('downloadMetaTitle'),
    description: t('downloadMetaDescription'),
    canonicalPath: '/download.html',
  });
}

window.onPublicLocaleChange = () => {
  renderDownloadPage();
};

document.addEventListener('DOMContentLoaded', () => {
  initPublicShell();
  renderDownloadPage();
});
