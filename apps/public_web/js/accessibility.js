function renderAccessibilityPage() {
  const host = document.getElementById('accessibility-content');
  if (!host) {
    return;
  }
  const c = ACCESSIBILITY_CONTENT[getLocale()] || ACCESSIBILITY_CONTENT.ru;
  // "To be confirmed" is a visible warning chip, never small grey text.
  const pending = `<span class="chip chip--review"><span class="chip__dot" aria-hidden="true"></span>${c.pending}</span>`;

  const section = (s) => `
    <section class="detail-panel">
      <h2>${s.title}</h2>
      ${(s.paragraphs || []).map((p) => `<p>${p}</p>`).join('')}
      ${s.items ? `<ul class="statement-list">${s.items.map((i) => `<li>${i}</li>`).join('')}</ul>` : ''}
      ${s.fields ? `<dl class="statement-fields">${s.fields.map((f) => `<div><dt>${f}</dt><dd>${pending}</dd></div>`).join('')}</dl>` : ''}
      ${s.date ? `<p>${ltrDate(`${s.date}T00:00:00Z`)}</p>` : ''}
    </section>`;

  host.innerHTML = `
    <h1>${c.title}</h1>
    <p class="lead">${c.intro}</p>
    <p class="banner banner--warning" data-testid="pending-notice">${c.notice}</p>
    ${c.sections.map(section).join('')}
  `;

  setPageMeta({
    title: t('accessibilityMetaTitle'),
    description: t('accessibilityMetaDescription'),
    canonicalPath: '/accessibility.html',
  });
}

window.onPublicLocaleChange = () => {
  renderAccessibilityPage();
};

document.addEventListener('DOMContentLoaded', () => {
  initPublicShell();
  renderAccessibilityPage();
});
