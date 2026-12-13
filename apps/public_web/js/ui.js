function renderLogo(target, inverse = false) {
  const letters = ['G', 'E', 'S', 'H', 'E', 'R'];
  const className = inverse ? 'logo logo--inverse' : 'logo';
  target.setAttribute('dir', 'ltr');
  target.innerHTML = letters
    .map((letter) => `<span class="logo__letter">${letter}</span><span class="logo__dot" aria-hidden="true"></span>`)
    .join('');
}

/** Numbers that must keep LTR order inside RTL text (e.g. "128 / 500", "26%"). */
function ltrNumber(html) {
  return `<bdi dir="ltr" class="num-ltr">${html}</bdi>`;
}

/** A date kept in one LTR run inside RTL text (the Arabic/Hebrew format adds direction marks, dropped here). */
function ltrDate(iso, className = '') {
  const text = formatDate(iso).replace(/[\u200e\u200f\u061c]/g, '');
  return `<bdi dir="ltr" class="num-ltr ${className}">${text}</bdi>`;
}

function formatNumber(value) {
  // Latin digits in every language (ar included), like dates.
  return new Intl.NumberFormat(DATE_LOCALES[getLocale()] || getLocale()).format(value);
}

function currentPageName() {
  const path = window.location.pathname.split('/').pop() || 'index.html';
  return path;
}

function navLink(path, label, active = false) {
  const current = active ? ' aria-current="page"' : '';
  return `<a class="site-nav__link ${active ? 'is-active' : ''}" href="${pagePath(path)}"${current}>${label}</a>`;
}

function renderSiteHeader() {
  const header = document.getElementById('site-header');
  if (!header) {
    return;
  }

  const page = currentPageName();
  header.innerHTML = `
    <div class="site-header__inner">
      <a class="site-brand" href="${pagePath('/index.html')}">
        <div class="logo-mark" aria-hidden="true">G</div>
        <div class="logo" id="header-logo" aria-hidden="true"></div>
        <span class="sr-only">GESHER</span>
      </a>
      <nav class="site-nav" id="site-nav" aria-label="${t('navMenu')}">
        <div class="site-nav__links">
          ${navLink('/index.html', t('navHome'), page === 'index.html')}
          ${navLink('/initiatives.html', t('navInitiatives'), page === 'initiatives.html' || page === 'initiative.html')}
          ${navLink('/how-it-works.html', t('navHow'), page === 'how-it-works.html')}
          ${navLink('/faq.html', t('navFaq'), page === 'faq.html')}
          ${navLink('/about.html', t('navAbout'), page === 'about.html')}
        </div>
        <a class="btn btn--primary site-header__cta" data-testid="header-cta" href="${pagePath('/download.html')}">${t('ctaDownload')}</a>
      </nav>
      <div class="site-header__actions">
        <label class="sr-only" for="locale-select">${t('localeLabel')}</label>
        <select id="locale-select" class="locale-select">
          <option value="ru">RU</option>
          <option value="en">EN</option>
          <option value="he">HE</option>
          <option value="ar">AR</option>
        </select>
      </div>
      <button
        type="button"
        class="nav-toggle"
        id="nav-toggle"
        aria-expanded="false"
        aria-controls="site-nav"
        aria-label="${t('navMenu')}"
      >
        <span class="nav-toggle__bar" aria-hidden="true"></span>
        <span class="nav-toggle__bar" aria-hidden="true"></span>
        <span class="nav-toggle__bar" aria-hidden="true"></span>
      </button>
    </div>
  `;

  renderLogo(document.getElementById('header-logo'));
  bindLocaleSelect(document.getElementById('locale-select'));
  bindNavToggle(header);
  renderDemoNotice(header);
}

/**
 * Single demo marker for the whole site: a thin line above the header that
 * links to demo-sync.html. Kept outside #site-header (the header has no demo
 * links; QA checks that).
 */
function renderDemoNotice(header) {
  let notice = document.getElementById('demo-notice');
  if (!notice) {
    notice = document.createElement('div');
    notice.id = 'demo-notice';
    notice.className = 'demo-notice';
    notice.setAttribute('role', 'note');
    header.parentNode.insertBefore(notice, header);
  }
  // The last word of the text stays on one line with the link ("... вымышлены. Подробнее").
  const noticeText = t('demoNoticeText');
  const cut = noticeText.lastIndexOf(' ');
  const noticeHead = noticeText.slice(0, cut);
  const noticeTail = noticeText.slice(cut + 1);
  notice.innerHTML = `
    <div class="demo-notice__inner">
      <span class="demo-notice__text">${noticeHead} <span class="demo-notice__tail">${noticeTail} <a class="demo-notice__link" href="${pagePath('/demo-sync.html')}">${t('demoNoticeLink')}</a></span></span>
    </div>
  `;
}

/**
 * Compact menu (narrow screens): button toggles the panel; Escape, a link
 * click or a click outside closes it and focus returns to the button.
 * On wide screens CSS hides the button and always shows the nav.
 */
function bindNavToggle(header) {
  const toggle = header.querySelector('#nav-toggle');
  const nav = header.querySelector('#site-nav');
  if (!toggle || !nav) {
    return;
  }

  const isOpen = () => toggle.getAttribute('aria-expanded') === 'true';
  const setOpen = (open, { restoreFocus = false } = {}) => {
    toggle.setAttribute('aria-expanded', String(open));
    nav.classList.toggle('is-open', open);
    if (open) {
      // The panel precedes the button in DOM order: move focus into it so
      // Tab continues through the menu, not into the page.
      const first = nav.querySelector('a');
      if (first) {
        first.focus();
      }
    } else if (restoreFocus) {
      toggle.focus();
    }
  };

  toggle.addEventListener('click', () => setOpen(!isOpen()));

  header.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && isOpen()) {
      event.preventDefault();
      setOpen(false, { restoreFocus: true });
    }
  });

  nav.addEventListener('click', (event) => {
    if (event.target.closest('a') && isOpen()) {
      setOpen(false);
    }
  });

  document.addEventListener('click', (event) => {
    if (isOpen() && !header.contains(event.target)) {
      setOpen(false);
    }
  });
}

function renderSiteFooter() {
  const footer = document.getElementById('site-footer');
  if (!footer) {
    return;
  }

  footer.innerHTML = `
    <div class="site-footer__inner">
      <h2 class="sr-only">${t('footerNavTitle')}</h2>
      <div class="site-footer__grid">
        <div class="site-footer__brand">
          <a class="site-footer__logo" href="${pagePath('/index.html')}">
            <div class="logo-mark logo-mark--light" aria-hidden="true">G</div>
            <div class="logo logo--inverse" id="footer-logo" aria-hidden="true"></div>
            <span class="sr-only">GESHER</span>
          </a>
          <p class="site-footer__tagline">${t('heroTagline')}</p>
        </div>
        <div>
          <h3>${t('footerCitizen')}</h3>
          <ul>
            <li><a href="${pagePath('/initiatives.html')}">${t('navInitiatives')}</a></li>
            <li><a href="${pagePath('/how-it-works.html')}">${t('navHow')}</a></li>
            <li><a href="${pagePath('/faq.html')}">${t('navFaq')}</a></li>
          </ul>
        </div>
        <div>
          <h3>${t('footerStaff')}</h3>
          <ul>
            <li><a href="${pagePath(window.GESHER_PUBLIC_CONFIG.staffPortalPath)}">${t('ctaStaff')}</a></li>
            <li><a href="${pagePath('/demo-sync.html')}">${t('navDemoSync')}</a></li>
            <li><a href="${pagePath('/about.html')}">${t('navAbout')}</a></li>
          </ul>
        </div>
        <div>
          <h3>${t('footerLegal')}</h3>
          <ul>
            <li><a href="${pagePath('/contact.html')}">${t('navContact')}</a></li>
            <li><a href="${pagePath('/privacy.html')}">${t('navPrivacy')}</a></li>
            <li><a href="${pagePath('/accessibility.html')}">${t('navAccessibility')}</a></li>
            <li><a href="${pagePath('/download.html')}">${t('navDownload')}</a></li>
          </ul>
        </div>
      </div>
      <div class="site-footer__bottom">${t('footerNote')}</div>
    </div>
  `;

  renderLogo(document.getElementById('footer-logo'), true);
}

const BRAND_TEXT = 'G.E.S.H.E.R.';
const LRI = '\u2066';
const PDI = '\u2069';

/** Plain-text contexts (<title>, meta): isolate the brand with LRI…PDI. */
function isolateBrandText(text) {
  if (!text || !isRtlLocale() || !text.includes(BRAND_TEXT) || text.includes(LRI)) {
    return text;
  }
  return text.split(BRAND_TEXT).join(`${LRI}${BRAND_TEXT}${PDI}`);
}

/**
 * In he/ar the brand inside a sentence must stay LTR, or its final dot (and
 * a following "?") jumps to the wrong side (stage 2.5). One mechanism for all
 * texts — i18n strings, seed content and FAQ — wraps the brand in
 * <bdi dir="ltr"> in text nodes, including content rendered later.
 */
function isolateBrandIn(root) {
  if (!isRtlLocale() || !root) {
    return;
  }
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {
    acceptNode(node) {
      if (!node.nodeValue.includes(BRAND_TEXT)) {
        return NodeFilter.FILTER_REJECT;
      }
      const parent = node.parentElement;
      if (!parent || parent.closest('bdi, .logo, script, style, title, code')) {
        return NodeFilter.FILTER_REJECT;
      }
      return NodeFilter.FILTER_ACCEPT;
    },
  });
  const nodes = [];
  while (walker.nextNode()) {
    nodes.push(walker.currentNode);
  }
  nodes.forEach((node) => {
    const parts = node.nodeValue.split(BRAND_TEXT);
    const fragment = document.createDocumentFragment();
    parts.forEach((part, index) => {
      if (part) {
        fragment.appendChild(document.createTextNode(part));
      }
      if (index < parts.length - 1) {
        const bdi = document.createElement('bdi');
        bdi.dir = 'ltr';
        bdi.className = 'brand-name';
        bdi.textContent = BRAND_TEXT;
        fragment.appendChild(bdi);
      }
    });
    node.replaceWith(fragment);
  });
}

function startBrandIsolation() {
  isolateBrandIn(document.body);
  document.title = isolateBrandText(document.title);
  const observer = new MutationObserver((mutations) => {
    mutations.forEach((mutation) => {
      mutation.addedNodes.forEach((node) => {
        if (node.nodeType === Node.ELEMENT_NODE) {
          isolateBrandIn(node);
        } else if (node.nodeType === Node.TEXT_NODE && node.parentNode) {
          isolateBrandIn(node.parentNode);
        }
      });
    });
  });
  observer.observe(document.body, { childList: true, subtree: true });
  const titleEl = document.querySelector('title');
  if (titleEl) {
    new MutationObserver(() => {
      const isolated = isolateBrandText(document.title);
      if (isolated !== document.title) {
        document.title = isolated;
      }
    }).observe(titleEl, { childList: true, characterData: true, subtree: true });
  }
}

/**
 * "Skip to main content": the first focusable element of every page, visible only on focus.
 * It is the first child of <body>, before the demo notice and the header.
 */
function renderSkipLink() {
  let link = document.getElementById('skip-link');
  if (!link) {
    link = document.createElement('a');
    link.id = 'skip-link';
    link.className = 'skip-link';
    link.href = '#main-content';
    link.addEventListener('click', (event) => {
      const main = document.getElementById('main-content');
      if (main) {
        event.preventDefault();
        main.focus();
        main.scrollIntoView();
      }
    });
    document.body.insertBefore(link, document.body.firstChild);
  }
  link.textContent = t('skipToContent');
}

function initPublicShell() {
  initLocale();
  renderSkipLink();
  renderSiteHeader();
  renderSiteFooter();
  startBrandIsolation();

  window.addEventListener('gesher:localechange', () => {
    renderSkipLink();
    renderSiteHeader();
    renderSiteFooter();
    if (typeof window.onPublicLocaleChange === 'function') {
      window.onPublicLocaleChange();
    }
  });
}
