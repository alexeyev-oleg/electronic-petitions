function renderHeroCopy() {
  const heroTitle = document.getElementById('hero-title');
  const heroSubtitle = document.getElementById('hero-subtitle');
  const ctaDownload = document.getElementById('cta-download');
  const ctaBrowser = document.getElementById('cta-browser');

  if (heroTitle) {
    // "Your voice. Your city." — the full stops take the brand colour.
    heroTitle.innerHTML = t('heroTagline').replace(/\./g, '<span class="accent-dot">.</span>');
  }
  if (heroSubtitle) {
    heroSubtitle.textContent = t('heroSubtitle');
  }
  if (ctaDownload) {
    ctaDownload.textContent = t('ctaDownload');
    ctaDownload.href = pagePath(window.GESHER_PUBLIC_CONFIG.mockAppLinks.android);
  }
  if (ctaBrowser) {
    ctaBrowser.textContent = t('ctaBrowser');
    ctaBrowser.href = pagePath(window.GESHER_PUBLIC_CONFIG.mockAppLinks.browser);
  }
}

const HOME_ARROW_ICON =
  '<svg class="icon-chevron" viewBox="0 0 20 20" aria-hidden="true" focusable="false"><path d="M7.5 4.5L13 10l-5.5 5.5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';

// Plain line icons (24x24, currentColor), the same drawing style as the icons already on the site.
const STAT_ICONS = {
  initiatives:
    '<path d="M6 3.5h9l3 3V20.5H6z"/><path d="M14.5 3.5v4h4"/><path d="M9 12h6M9 15.5h6"/>',
  review:
    '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
  implemented:
    '<circle cx="12" cy="12" r="8.5"/><path d="M8 12.3l2.8 2.8L16.2 9.5"/>',
  votes:
    '<path d="M4 20.5c.8-3.6 3.8-5.5 8-5.5s7.2 1.9 8 5.5"/><circle cx="12" cy="8.5" r="3.5"/>',
};

function statIcon(name) {
  return `<svg class="stat-card__icon" viewBox="0 0 24 24" aria-hidden="true" focusable="false" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">${STAT_ICONS[name]}</svg>`;
}

function renderStats(stats) {
  const host = document.getElementById('stats-panel');
  if (!host) {
    return;
  }

  const card = (icon, value, label) => `
      <div class="stat-card">
        ${statIcon(icon)}
        <p class="stat-card__body"><strong>${formatNumber(value)}</strong> <span>${label}</span></p>
      </div>`;

  host.innerHTML = `
    <h2>${t('statsTitle')}</h2>
    <div class="stat-grid">
      ${card('initiatives', stats.initiativesSubmitted, t('statInitiatives'))}
      ${card('review', stats.underReview, t('statReview'))}
      ${card('implemented', stats.implemented, t('statImplemented'))}
      ${card('votes', stats.citizenVotes, t('statVotes'))}
    </div>
  `;
}

/** "How an initiative goes": the five steps of the status scale, no dates, one line each. */
function renderHowPanel() {
  const host = document.getElementById('how-panel');
  if (!host) {
    return;
  }
  const steps = PETITION_STEP_KEYS.map(
    (key, index) => `
      <li class="how-steps__item">
        <span class="how-steps__num" aria-hidden="true">${index + 1}</span>
        <strong class="how-steps__label">${t(key)}</strong>
        <span class="how-steps__hint">${t(`howHint${index + 1}`)}</span>
      </li>`,
  ).join('');

  host.innerHTML = `
    <div class="home-card__head">
      <h2>${t('howTitle')}</h2>
      <a class="home-link" href="${pagePath('/how-it-works.html')}">${t('howMore')}${HOME_ARROW_ICON}</a>
    </div>
    <ol class="how-steps">${steps}</ol>
  `;
}

function renderFeedCard(item) {
  const percent = signaturePercent(item);
  const timeLeft = collectionTimeText(item);
  const collected = hadSignatureCollection(item);
  // The title comes first in the source (so a screen reader names the link by it) and the chips are moved above it by CSS `order`;
  // the link name lists the visible text in source order (WCAG 2.5.3, label in name).
  const nameParts = [`feed-title-${item.id}`, `feed-meta-${item.id}`, collected ? `feed-sign-${item.id}` : '', timeLeft ? `feed-time-${item.id}` : '']
    .filter(Boolean)
    .join(' ');
  const cover = item.coverImage
    ? `<img class="initiative-card__cover" src="${mediaPath(item.coverImage)}" alt="" loading="lazy" />`
    : '';
  return `
    <li class="feed__item">
    <a class="feed-card" href="${initiativeDetailPath(item.id)}" aria-labelledby="${nameParts}">
      ${cover}
      <div class="feed-card__body">
        <h3 class="feed-card__title" id="feed-title-${item.id}">${loc(item.title)}</h3>
        <div class="initiative-card__meta" id="feed-meta-${item.id}">
          <span class="chip">${categoryLabel(item.category)}</span>
          ${statusChip(item.status)}
        </div>
        ${
          collected
            ? `<div class="initiative-card__progress">
          <div class="progress-track"><div class="progress-fill" style="width:${percent}%"></div></div>
          <span id="feed-sign-${item.id}">${signaturesText(item)}</span>
        </div>`
            : ''
        }
        ${timeLeft ? `<span class="feed-card__time-left" id="feed-time-${item.id}">${timeLeft}</span>` : ''}
      </div>
    </a>
    </li>`;
}

function updateFeedArrows(track, prev, next) {
  const max = track.scrollWidth - track.clientWidth;
  const pos = Math.abs(track.scrollLeft);
  prev.disabled = pos <= 1;
  next.disabled = pos >= max - 1;
}

/** Scroll the feed by about one screen towards the end of the line (right in LTR, left in RTL). */
function bindFeedArrows(host) {
  const track = host.querySelector('.feed__track');
  const prev = host.querySelector('[data-feed="prev"]');
  const next = host.querySelector('[data-feed="next"]');
  if (!track || !prev || !next) {
    return;
  }
  const rtl = document.documentElement.dir === 'rtl';
  const step = (sign) => () =>
    track.scrollBy({ left: sign * (rtl ? -1 : 1) * track.clientWidth * 0.85, behavior: 'smooth' });
  prev.addEventListener('click', step(-1));
  next.addEventListener('click', step(1));
  // Tab onto a half-hidden card brings the whole card into view. It is aligned to the start edge, which is a
  // snap point (scroll-padding keeps the focus ring clear); "nearest" would be pulled back by the snapping.
  track.addEventListener('focusin', (event) => {
    const card = event.target.closest('.feed__item');
    if (!card) {
      return;
    }
    const box = track.getBoundingClientRect();
    const rect = card.getBoundingClientRect();
    if (rect.left < box.left || rect.right > box.right) {
      card.scrollIntoView({ block: 'nearest', inline: 'start' });
    }
  });
  const update = () => updateFeedArrows(track, prev, next);
  track.addEventListener('scroll', update, { passive: true });
  window.addEventListener('resize', update);
  update();
}

/** "Current initiatives": the public order (collecting, review, implemented, rejected), newest first. */
function renderFeed(petitions) {
  const host = document.getElementById('feed-panel');
  if (!host) {
    return;
  }
  const items = getPublicInitiatives(petitions);
  if (items.length === 0) {
    host.hidden = true;
    return;
  }
  host.hidden = false;
  host.innerHTML = `
    <div class="home-card feed">
      <div class="home-card__head">
        <h2>${t('feedTitle')}</h2>
        <a class="home-link" href="${pagePath('/initiatives.html')}">${t('feedAll')}${HOME_ARROW_ICON}</a>
      </div>
      <div class="feed__scroller">
        <ul class="feed__track" role="list" aria-label="${t('feedTitle')}">
          ${items.map(renderFeedCard).join('')}
        </ul>
        <button type="button" class="feed__arrow feed__arrow--prev" data-feed="prev" aria-label="${t('feedPrev')}">${HOME_ARROW_ICON}</button>
        <button type="button" class="feed__arrow feed__arrow--next" data-feed="next" aria-label="${t('feedNext')}">${HOME_ARROW_ICON}</button>
      </div>
    </div>
  `;
  bindFeedArrows(host);
}

async function renderHomePage() {
  renderHeroCopy();
  renderHowPanel();
  setPageMeta({
    title: t('homeMetaTitle'),
    description: t('homeMetaDescription'),
    canonicalPath: '/index.html',
  });

  try {
    const seed = await loadPublicSeed();
    renderStats(computePublicStats(seed.petitions));
    if (arePublicInitiativesEnabled(seed.settings)) {
      renderFeed(seed.petitions || []);
    } else {
      const feed = document.getElementById('feed-panel');
      if (feed) {
        feed.hidden = true;
      }
    }
  } catch {
    const statsHost = document.getElementById('stats-panel');
    if (statsHost) {
      statsHost.innerHTML = `<p>${t('dataLoadError')}</p>`;
    }
  }
}

window.onPublicLocaleChange = () => {
  renderHomePage();
};

document.addEventListener('DOMContentLoaded', () => {
  initPublicShell();
  renderHomePage();
});
