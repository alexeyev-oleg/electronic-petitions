/*
 * Portal shell (stage 6.5): the section menu that every portal page shares.
 *  - wide screens: the sidebar (its links are drawn here);
 *  - phones (up to the portal breakpoint): a dark top bar with the logo, the page title and a menu button;
 *    the button opens a panel with the sections, the name and role, the language switch and "Sign out".
 *
 * The menu panel is a modal dialog: focus moves inside and stays there, Esc and the close button
 * shut it and give the focus back to the menu button, the page behind does not scroll;
 * focus that lands outside the panel (focusin) is brought back inside.
 * Needs i18n.js, auth.js (roleLabel, modulesForRole) and ui.js (renderLogo).
 */
(function (global) {
  const MENU_ICON =
    '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M4 7h16M4 12h16M4 17h16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>';
  const CLOSE_ICON =
    '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M6 6l12 12M18 6L6 18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>';
  const FOCUSABLE = 'a[href], button:not([disabled]), select:not([disabled]), input:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])';

  let _session = null;
  let _state = { activeId: 'overview', barTitle: () => '', barIsHeading: false };
  let _menuButton = null;
  let _drawer = null;
  let _panel = null;
  let _mounted = false;

  /** Sections of the menu: the overview first, then what the role may open. */
  function navItems(role) {
    return [{ id: 'overview', label: t('navOverview') }, ...modulesForRole(role)];
  }

  function sectionHref(id) {
    return `${pagePath('/dashboard.html')}#${id}`;
  }

  /** attr: data-module for the sidebar, data-drawer-module for the phone menu (the two never share a selector). */
  function navLinksHtml(activeId, attr) {
    return navItems(_session.role)
      .map(
        (item) =>
          `<a href="${sectionHref(item.id)}" class="sidebar__link${item.id === activeId ? ' is-active' : ''}" ${attr}="${item.id}"${item.id === activeId ? ' aria-current="page"' : ''}>${item.label}</a>`,
      )
      .join('');
  }

  function isOpen() {
    return Boolean(_drawer) && !_drawer.hidden;
  }

  function openMenu() {
    if (!_drawer || isOpen()) {
      return;
    }
    _drawer.hidden = false;
    _menuButton.setAttribute('aria-expanded', 'true');
    document.body.classList.add('is-menu-open');
    const first = _panel.querySelector('[data-menu-close]');
    if (first) {
      first.focus();
    }
  }

  function closeMenu(options = {}) {
    if (!isOpen()) {
      return;
    }
    _drawer.hidden = true;
    _menuButton.setAttribute('aria-expanded', 'false');
    document.body.classList.remove('is-menu-open');
    if (options.returnFocus !== false) {
      _menuButton.focus();
    }
  }

  /**
   * Tab goes round inside the open panel. The next control is chosen here, not by the browser:
   * WebKit skips links on Tab (and lets focus fall to the page behind after the last field), so
   * the browser's own order cannot be trusted to stay inside.
   */
  function trapTab(event) {
    const items = Array.from(_panel.querySelectorAll(FOCUSABLE)).filter((el) => el.offsetParent !== null);
    if (items.length === 0) {
      return;
    }
    event.preventDefault();
    const at = items.indexOf(document.activeElement);
    let next;
    if (at === -1) {
      next = event.shiftKey ? items[items.length - 1] : items[0];
    } else {
      next = items[(at + (event.shiftKey ? -1 : 1) + items.length) % items.length];
    }
    next.focus();
  }

  /**
   * Focus that lands outside the open panel (WebKit does not Tab to links, a script or a
   * screen reader can focus anything) is brought back to the first control of the panel.
   * Tab is handled in trapTab; this covers every other way focus can leave.
   */
  function keepFocusInside(event) {
    if (!isOpen() || _panel.contains(event.target)) {
      return;
    }
    const first = _panel.querySelector('[data-menu-close]');
    if (first) {
      first.focus();
    }
  }

  function onKeydown(event) {
    if (!isOpen()) {
      return;
    }
    if (event.key === 'Escape') {
      event.preventDefault();
      closeMenu();
    } else if (event.key === 'Tab') {
      trapTab(event);
    }
  }

  function build() {
    const shell = document.querySelector('.app-shell');
    const bar = document.createElement('header');
    bar.className = 'mobile-bar';
    bar.innerHTML = `
      <span class="logo logo--inverse mobile-bar__mark" aria-hidden="true"><span class="logo__letter">G</span><span class="logo__dot"></span></span>
      <p class="mobile-bar__title" id="mobile-bar-title"></p>
      <button type="button" class="mobile-bar__menu" id="menu-btn" aria-expanded="false" aria-controls="nav-drawer">${MENU_ICON}</button>
    `;
    shell.insertBefore(bar, shell.firstChild);
    _menuButton = bar.querySelector('#menu-btn');

    _drawer = document.createElement('div');
    _drawer.className = 'nav-drawer';
    _drawer.id = 'nav-drawer';
    _drawer.hidden = true;
    _drawer.innerHTML = `
      <div class="nav-drawer__backdrop" data-menu-close></div>
      <div class="nav-drawer__panel" role="dialog" aria-modal="true" id="nav-drawer-panel">
        <div class="nav-drawer__head">
          <div class="logo logo--inverse" id="drawer-logo" aria-label="G.E.S.H.E.R."></div>
          <button type="button" class="nav-drawer__close" data-menu-close>${CLOSE_ICON}</button>
        </div>
        <p class="nav-drawer__who" id="drawer-who"></p>
        <nav class="sidebar__nav" id="drawer-nav"></nav>
        <div class="locale-host" id="drawer-locale-host"></div>
        <button type="button" class="btn btn--secondary" id="drawer-sign-out"></button>
      </div>
    `;
    document.body.appendChild(_drawer);
    _panel = _drawer.querySelector('#nav-drawer-panel');
    renderLogo(_drawer.querySelector('#drawer-logo'), true);
    GesherI18n.mountSwitcher(_drawer.querySelector('#drawer-locale-host'), 'locale-select-drawer');

    _menuButton.addEventListener('click', () => (isOpen() ? closeMenu() : openMenu()));
    _drawer.querySelectorAll('[data-menu-close]').forEach((el) => el.addEventListener('click', () => closeMenu()));
    _drawer.querySelector('#drawer-sign-out').addEventListener('click', signOutStaff);
    // A link to the page that is already open only changes the hash: the menu has to close itself.
    _drawer.querySelector('#drawer-nav').addEventListener('click', (event) => {
      if (event.target.closest('a')) {
        closeMenu({ returnFocus: false });
      }
    });
    document.addEventListener('keydown', onKeydown);
    document.addEventListener('focusin', keepFocusInside);
    // Back on a wide screen: nothing is left open behind the sidebar.
    window.matchMedia('(min-width: 961px)').addEventListener('change', (query) => {
      if (query.matches) {
        closeMenu({ returnFocus: false });
      }
    });
  }

  function update() {
    const { activeId } = _state;
    const nav = document.getElementById('sidebar-nav');
    if (nav) {
      nav.innerHTML = navLinksHtml(activeId, 'data-module');
    }
    document.getElementById('drawer-nav').innerHTML = navLinksHtml(activeId, 'data-drawer-module');
    const title = document.getElementById('mobile-bar-title');
    title.textContent = _state.barTitle();
    // The workspace has no heading in its own top bar on a phone: the bar title is its page heading.
    if (_state.barIsHeading) {
      title.setAttribute('role', 'heading');
      title.setAttribute('aria-level', '1');
    } else {
      title.removeAttribute('role');
      title.removeAttribute('aria-level');
    }
    document.getElementById('drawer-who').textContent = t('signedInAs', {
      name: loc(_session.displayName),
      role: roleLabel(_session.role),
    });
    document.getElementById('drawer-sign-out').textContent = t('signOut');
    _menuButton.setAttribute('aria-label', t('menuButton'));
    _drawer.querySelectorAll('.nav-drawer__close').forEach((el) => el.setAttribute('aria-label', t('menuClose')));
    _panel.setAttribute('aria-label', t('menuButton'));
    document.getElementById('drawer-nav').setAttribute('aria-label', t('navLabel'));
  }

  /**
   * state: { activeId, barTitle, barIsHeading } — activeId is the highlighted section, barTitle() the phone bar title,
   * barIsHeading makes that title the page heading (workspace pages, whose own heading is hidden on phones).
   * Can be called again on every redraw (language change, another section).
   */
  function mount(session, state) {
    _session = session;
    _state = { ..._state, ...state };
    if (!_mounted) {
      build();
      _mounted = true;
    }
    update();
  }

  global.GesherShell = { mount, closeMenu, openMenu };
})(window);
