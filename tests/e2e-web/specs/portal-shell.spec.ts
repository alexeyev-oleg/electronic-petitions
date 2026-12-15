// Stage 6.5 — the staff portal as in the mockup: the "Overview" page, list tabs with counts on the chips,
// cards with "Print", photos and the map link, and the phone layout (top bar, menu panel, list cards).
// Numbers: a queue tile and a filter chip always equal the rows of the list they open.
import AxeBuilder from '@axe-core/playwright';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { Browser, BrowserContext, expect, Page, test } from '@playwright/test';
import { STAFF_LOCALE_KEY, type Locale } from './helpers';

const STAFF = '/staff';
const LOCALES = ['he', 'ar', 'en', 'ru'] as const;
const TAGS = ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'];
test.setTimeout(180_000);

const seed = JSON.parse(readFileSync(resolve(__dirname, '..', '..', '..', 'shared', 'mock', 'seed.json'), 'utf8'));
const PETITIONS: string[] = seed.petitions.map((x: { id: string }) => x.id);
const COMPLAINTS: { id: string; latitude: number | null; longitude: number | null }[] = seed.complaints;
const VIOLATIONS: { id: string; latitude: number | null; longitude: number | null }[] = seed.enforcement;
const PHOTO_IDS = new Set(['c1', 'e1']);

const STAFF_USERS = [
  { role: 'moderator', email: 'moderator@gesher.mock', tiles: 2 },
  { role: 'operator', email: 'operator@gesher.mock', tiles: 2 },
  { role: 'supervisor', email: 'supervisor@gesher.mock', tiles: 7 },
  { role: 'municipality_staff', email: 'staff@gesher.mock', tiles: 2 },
  { role: 'admin', email: 'admin@gesher.mock', tiles: 7 },
] as const;

type Session = { context: BrowserContext; page: Page };

async function signedIn(browser: Browser, locale: Locale, email: string, width = 1440, height = 900): Promise<Session> {
  const context = await browser.newContext({ viewport: { width, height } });
  await context.addInitScript(([key, value]) => localStorage.setItem(key, value), [STAFF_LOCALE_KEY, locale] as const);
  const page = await context.newPage();
  await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
  await page.fill('#email', email);
  await page.fill('#password', 'staff123');
  await Promise.all([page.waitForURL(/dashboard/), page.click('#login-form button[type=submit]')]);
  await page.waitForLoadState('networkidle');
  return { context, page };
}

const horizontalOverflow = (page: Page) =>
  page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);

/** Rows of the open list: table rows on wide screens, cards on phones. */
async function visibleRows(page: Page): Promise<number> {
  return page.evaluate(() => {
    const visible = (el: Element) => (el as HTMLElement).offsetParent !== null;
    const rows = [...document.querySelectorAll('#module-table tbody tr, #module-table .list-card')].filter(visible);
    return rows.length;
  });
}

const chipNumber = async (page: Page, filter: string) =>
  Number((await page.locator(`#module-filters [data-filter="${filter}"] .filter-chip__count`).innerText()).trim());

// ---------------------------------------------------------------------------------------------
test.describe('overview', () => {
  test('is the first page after sign-in for every role; the menu has no numbers', async ({ browser }) => {
    for (const user of STAFF_USERS) {
      const { context, page } = await signedIn(browser, 'ru', user.email);
      await expect(page.locator('#page-title')).toHaveText('Обзор');
      await expect(page.locator('#view-overview')).toBeVisible();
      await expect(page.locator('#view-module')).toBeHidden();
      await expect(page.locator('#sidebar-nav a').first()).toHaveAttribute('data-module', 'overview');
      await expect(page.locator('#sidebar-nav a.is-active')).toHaveText('Обзор');
      const nav = (await page.locator('#sidebar-nav').innerText()).replace(/\s+/g, ' ');
      expect(nav, `${user.role}: no numbers in the menu`).not.toMatch(/\d/);
      await expect(page.locator('#kpi-panel a.kpi-card'), `${user.role} tiles`).toHaveCount(user.tiles);
      await context.close();
    }
  });

  test('the welcome banner hides for this staff member only and stays hidden', async ({ browser }) => {
    const first = await signedIn(browser, 'ru', 'moderator@gesher.mock');
    await expect(first.page.locator('#role-banner')).toBeVisible();
    await expect(first.page.locator('#role-banner')).toContainText('Добро пожаловать');
    await first.page.click('#hide-banner');
    await expect(first.page.locator('#role-banner')).toBeHidden();
    await expect(first.page.locator('#queues-heading')).toBeFocused();
    await first.page.reload({ waitUntil: 'networkidle' });
    await expect(first.page.locator('#role-banner')).toBeHidden();
    // Another person on the same browser still sees it.
    await first.page.evaluate(() => localStorage.removeItem('gesher_staff_session'));
    await first.page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
    await first.page.fill('#email', 'supervisor@gesher.mock');
    await first.page.fill('#password', 'staff123');
    await Promise.all([first.page.waitForURL(/dashboard/), first.page.click('#login-form button[type=submit]')]);
    await expect(first.page.locator('#role-banner')).toBeVisible();
    await first.context.close();
  });

  test('recent actions: only for the role that reads the action log, at most 5, newest first', async ({ browser }) => {
    const admin = await signedIn(browser, 'ru', 'admin@gesher.mock');
    const items = admin.page.locator('#recent-list .recent-list li');
    const count = await items.count();
    expect(count).toBeGreaterThan(0);
    expect(count).toBeLessThanOrEqual(5);
    await admin.context.close();
    for (const email of ['moderator@gesher.mock', 'operator@gesher.mock', 'supervisor@gesher.mock', 'staff@gesher.mock']) {
      const other = await signedIn(browser, 'ru', email);
      await expect(other.page.locator('#recent-card'), email).toBeHidden();
      await other.context.close();
    }
  });

  test('list tabs have no welcome and no queues; the title and a subtitle stay', async ({ browser }) => {
    const { context, page } = await signedIn(browser, 'ru', 'supervisor@gesher.mock');
    for (const section of ['petitions', 'complaints', 'enforcement']) {
      await page.goto(`${STAFF}/dashboard.html#${section}`, { waitUntil: 'networkidle' });
      await expect(page.locator('#view-module')).toBeVisible();
      await expect(page.locator('#view-overview')).toBeHidden();
      await expect(page.locator('#role-banner')).toBeHidden();
      await expect(page.locator('#queues-heading')).toBeHidden();
      await expect(page.locator('#page-subtitle')).not.toBeEmpty();
      await expect(page.locator('#sidebar-nav a.is-active')).toHaveAttribute('data-module', section);
    }
    await context.close();
  });
});

// ---------------------------------------------------------------------------------------------
test.describe('queue tiles and filter chips equal the rows of the list', () => {
  for (const locale of LOCALES) {
    test(`${locale}: every tile and every chip, all roles (1440)`, async ({ browser }) => {
      for (const user of STAFF_USERS) {
        const { context, page } = await signedIn(browser, locale, user.email);
        const tiles = page.locator('#kpi-panel a.kpi-card');
        const total = await tiles.count();
        for (let i = 0; i < total; i += 1) {
          // Each visit starts from the overview: the tile is a link to its list with the filter.
          await page.goto(`${STAFF}/dashboard.html#overview`, { waitUntil: 'networkidle' });
          const tile = page.locator('#kpi-panel a.kpi-card').nth(i);
          const number = Number((await tile.locator('strong').innerText()).trim());
          const section = (await tile.getAttribute('data-tile-module'))!;
          const filter = (await tile.getAttribute('data-tile-filter'))!;
          await tile.click();
          await expect(page.locator('#view-module')).toBeVisible();
          await expect(page.locator(`#module-filters [data-filter="${filter}"].is-active`)).toHaveCount(1);
          expect(await visibleRows(page), `${locale} ${user.role} tile ${section}/${filter}`).toBe(number);
          expect(await chipNumber(page, filter), `${locale} ${user.role} chip of tile ${section}/${filter}`).toBe(number);
        }
        // Every chip of every list the role may open.
        const sections = await page.locator('#sidebar-nav a[data-module]:not([data-module="overview"]):not([data-module="admin"])').evaluateAll(
          (links) => links.map((a) => a.getAttribute('data-module')),
        );
        for (const section of sections) {
          await page.goto(`${STAFF}/dashboard.html#${section}`, { waitUntil: 'networkidle' });
          const filters = await page.locator('#module-filters [data-filter]').evaluateAll((chips) => chips.map((c) => c.getAttribute('data-filter')));
          for (const filter of filters) {
            await page.locator(`#module-filters [data-filter="${filter}"]`).click();
            await expect(page.locator(`#module-filters [data-filter="${filter}"].is-active`)).toHaveCount(1);
            const shown = await visibleRows(page);
            const empty = await page.locator('#module-table > p').count();
            expect(shown, `${locale} ${user.role} ${section}/${filter}`).toBe(await chipNumber(page, filter));
            if (shown === 0) expect(empty).toBe(1);
          }
        }
        await context.close();
      }
    });
  }

  test('ru, phone: the cards are the rows (390)', async ({ browser }) => {
    const { context, page } = await signedIn(browser, 'ru', 'admin@gesher.mock', 390);
    for (const section of ['petitions', 'complaints', 'enforcement']) {
      await page.goto(`${STAFF}/dashboard.html#${section}`, { waitUntil: 'networkidle' });
      const filters = await page.locator('#module-filters [data-filter]').evaluateAll((chips) => chips.map((c) => c.getAttribute('data-filter')));
      for (const filter of filters) {
        await page.locator(`#module-filters [data-filter="${filter}"]`).click();
        await expect(page.locator(`#module-filters [data-filter="${filter}"].is-active`)).toHaveCount(1);
        expect(await visibleRows(page), `${section}/${filter}`).toBe(await chipNumber(page, filter!));
      }
    }
    await context.close();
  });

  test('a tile opens the list with its filter in the address, and the sidebar link resets to "All"', async ({ browser }) => {
    const { context, page } = await signedIn(browser, 'ru', 'admin@gesher.mock');
    await page.locator('#kpi-panel a.kpi-card[data-tile-module="enforcement"][data-tile-filter="review_required"]').click();
    await expect(page).toHaveURL(/dashboard\.html#enforcement\/review_required$/);
    await page.locator('#sidebar-nav a[data-module="enforcement"]').click();
    await expect(page.locator('#module-filters [data-filter="all"].is-active')).toHaveCount(1);
    await context.close();
  });
});

// ---------------------------------------------------------------------------------------------
test.describe('cards', () => {
  test('"Print" is on the three cards and the print layout drops the menu, bars and buttons', async ({ browser }) => {
    for (const locale of ['ru', 'he'] as const) {
      for (const width of [1440, 390]) {
        const { context, page } = await signedIn(browser, locale, 'admin@gesher.mock', width);
        for (const url of ['petition.html?id=p2', 'complaint.html?id=c1', 'enforcement.html?id=e1']) {
          await page.goto(`${STAFF}/${url}`, { waitUntil: 'networkidle' });
          await expect(page.locator('#print-btn'), `${url} ${width}`).toBeVisible();
          await page.emulateMedia({ media: 'print' });
          for (const hidden of ['.sidebar', '.mobile-bar', '.back-link', '.topbar__meta', '.btn', '.action-bar']) {
            for (const el of await page.locator(hidden).all()) {
              await expect(el, `${locale} ${url} ${width} print: ${hidden}`).toBeHidden();
            }
          }
          await expect(page.locator('#nav-drawer')).toBeHidden();
          await expect(page.locator('.print-only')).toBeVisible();
          await page.emulateMedia({ media: 'screen' });
        }
        await context.close();
      }
    }
  });

  test('photos only where the data has them (e1, c1); alt on every photo in 4 languages; opens full size in a new tab', async ({ browser }) => {
    for (const locale of LOCALES) {
      const { context, page } = await signedIn(browser, locale, 'admin@gesher.mock');
      const cards = [
        ...PETITIONS.map((id) => `petition.html?id=${id}`),
        ...COMPLAINTS.map((x) => `complaint.html?id=${x.id}`),
        ...VIOLATIONS.map((x) => `enforcement.html?id=${x.id}`),
      ];
      for (const url of cards) {
        const id = url.split('=')[1];
        await page.goto(`${STAFF}/${url}`, { waitUntil: 'networkidle' });
        const block = page.locator('.photo-block');
        if (PHOTO_IDS.has(id) && !url.startsWith('petition')) {
          await expect(block, `${locale} ${url}`).toHaveCount(1);
          await expect(block.locator('h2')).toContainText('(1)');
          const img = block.locator('img');
          const alt = (await img.getAttribute('alt')) || '';
          expect(alt.length, `${locale} ${url} alt`).toBeGreaterThan(15);
          const link = block.locator('a');
          await expect(link).toHaveAttribute('target', '_blank');
          expect(await link.getAttribute('rel')).toContain('noopener');
          expect((await link.getAttribute('aria-label')) || '').toContain(alt);
          expect(await img.evaluate((el: HTMLImageElement) => el.complete && el.naturalWidth > 0), `${locale} ${url} loaded`).toBe(true);
        } else {
          await expect(block, `${locale} ${url}`).toHaveCount(0);
        }
      }
      await context.close();
    }
    const { context, page } = await signedIn(browser, 'ru', 'admin@gesher.mock');
    await page.goto(`${STAFF}/enforcement.html?id=e1`, { waitUntil: 'networkidle' });
    const [popup] = await Promise.all([page.waitForEvent('popup'), page.locator('.photo-block a').click()]);
    expect(popup.url()).toMatch(/media\/e1-sidewalk-parking\.png$/);
    await popup.close();
    await context.close();
  });

  test('the "photos are in the inspector app" text is gone', async ({ browser }) => {
    for (const locale of LOCALES) {
      const { context, page } = await signedIn(browser, locale, 'admin@gesher.mock');
      for (const url of ['enforcement.html?id=e1', 'enforcement.html?id=e2', 'complaint.html?id=c1']) {
        await page.goto(`${STAFF}/${url}`, { waitUntil: 'networkidle' });
        const text = await page.locator('#enforcement-detail, #complaint-detail').innerText();
        expect(text, `${locale} ${url}`).not.toMatch(/приложени\S+ инспектора|inspector app|אפליקציית הפקח|تطبيق المفتش/);
      }
      await context.close();
    }
  });

  test('"Open on the map" only with coordinates, the right address, new tab, named in the page language', async ({ browser }) => {
    const names: Record<Locale, string> = {
      ru: 'Открыть на карте, откроется в новой вкладке',
      en: 'Open on the map, opens in a new tab',
      he: 'פתיחה במפה, נפתח בלשונית חדשה',
      ar: 'فتح على الخريطة، يفتح في علامة تبويب جديدة'.replace('،', ','),
    };
    for (const locale of LOCALES) {
      const { context, page } = await signedIn(browser, locale, 'admin@gesher.mock');
      const items = [
        ...COMPLAINTS.map((x) => ({ url: `complaint.html?id=${x.id}`, ...x })),
        ...VIOLATIONS.map((x) => ({ url: `enforcement.html?id=${x.id}`, ...x })),
        ...PETITIONS.map((id) => ({ url: `petition.html?id=${id}`, id, latitude: null, longitude: null })),
      ];
      for (const item of items) {
        await page.goto(`${STAFF}/${item.url}`, { waitUntil: 'networkidle' });
        const link = page.locator('.map-link');
        if (item.latitude != null && item.longitude != null) {
          await expect(link, `${locale} ${item.url}`).toHaveCount(1);
          await expect(link).toHaveAttribute('href', `https://www.google.com/maps/search/?api=1&query=${item.latitude},${item.longitude}`);
          await expect(link).toHaveAttribute('target', '_blank');
          expect(await link.getAttribute('rel')).toContain('noopener');
          const label = (await link.getAttribute('aria-label')) || '';
          expect(label.replace('،', ',')).toBe(names[locale]);
        } else {
          await expect(link, `${locale} ${item.url}`).toHaveCount(0);
        }
      }
      await context.close();
    }
  });

  test('the "back to the list" link leads to the list of the card section', async ({ browser }) => {
    const { context, page } = await signedIn(browser, 'ru', 'admin@gesher.mock');
    for (const [url, section] of [
      ['petition.html?id=p2', 'petitions'],
      ['complaint.html?id=c1', 'complaints'],
      ['enforcement.html?id=e1', 'enforcement'],
    ]) {
      await page.goto(`${STAFF}/${url}`, { waitUntil: 'networkidle' });
      await expect(page.locator('#sidebar-nav a.is-active')).toHaveAttribute('data-module', section);
      await page.locator('#back-link').click();
      await expect(page).toHaveURL(new RegExp(`dashboard\\.html#${section}$`));
      await expect(page.locator('#view-module')).toBeVisible();
    }
    await context.close();
  });
});

// ---------------------------------------------------------------------------------------------
test.describe('phone layout', () => {
  test('the sidebar gives way to the top bar at the portal breakpoint (768 and 390), and is back at 1440', async ({ browser }) => {
    for (const width of [390, 768]) {
      const { context, page } = await signedIn(browser, 'ru', 'admin@gesher.mock', width);
      await expect(page.locator('.sidebar')).toBeHidden();
      await expect(page.locator('.mobile-bar')).toBeVisible();
      await expect(page.locator('#mobile-bar-title')).toHaveText('Обзор');
      await expect(page.locator('.topbar--list')).toBeHidden();
      await expect(page.locator('#menu-btn')).toHaveAttribute('aria-controls', 'nav-drawer');
      await context.close();
    }
    const wide = await signedIn(browser, 'ru', 'admin@gesher.mock', 1440);
    await expect(wide.page.locator('.sidebar')).toBeVisible();
    await expect(wide.page.locator('.mobile-bar')).toBeHidden();
    await expect(wide.page.locator('.list-card')).toHaveCount(0);
    await wide.context.close();
  });

  for (const locale of ['he', 'en'] as const) {
    test(`${locale}: the menu works from the keyboard — open, Tab goes round, Esc closes, focus returns`, async ({ browser }) => {
      const { context, page } = await signedIn(browser, locale, 'admin@gesher.mock', 390);
      const button = page.locator('#menu-btn');
      await expect(button).toHaveAttribute('aria-expanded', 'false');
      await expect(page.locator('#nav-drawer')).toBeHidden();

      await button.focus();
      await page.keyboard.press('Enter');
      await expect(button).toHaveAttribute('aria-expanded', 'true');
      await expect(page.locator('#nav-drawer')).toBeVisible();
      const inside = () => page.evaluate(() => !!document.activeElement?.closest('#nav-drawer-panel'));
      expect(await inside(), 'focus moved inside').toBe(true);
      // The page behind does not scroll.
      expect(await page.evaluate(() => getComputedStyle(document.body).overflow)).toBe('hidden');
      // The panel holds the sections, the name and role, the language switch and "Sign out".
      await expect(page.locator('#drawer-nav a')).toHaveCount(5);
      await expect(page.locator('#drawer-who')).not.toBeEmpty();
      await expect(page.locator('#locale-select-drawer')).toBeVisible();
      await expect(page.locator('#drawer-sign-out')).toBeVisible();
      // The panel opens at the start edge: right in Hebrew, left in English.
      const box = (await page.locator('#nav-drawer-panel').boundingBox())!;
      if (locale === 'he') expect(box.x + box.width).toBeGreaterThanOrEqual(389);
      else expect(box.x).toBeLessThanOrEqual(1);

      // Tab goes round: more presses than elements, focus never leaves the panel.
      for (let i = 0; i < 14; i += 1) {
        await page.keyboard.press('Tab');
        expect(await inside(), `Tab ${i}`).toBe(true);
      }
      for (let i = 0; i < 14; i += 1) {
        await page.keyboard.press('Shift+Tab');
        expect(await inside(), `Shift+Tab ${i}`).toBe(true);
      }

      await page.keyboard.press('Escape');
      await expect(page.locator('#nav-drawer')).toBeHidden();
      await expect(button).toHaveAttribute('aria-expanded', 'false');
      await expect(button).toBeFocused();
      expect(await page.evaluate(() => getComputedStyle(document.body).overflow)).not.toBe('hidden');

      // The close button does the same.
      await button.click();
      await expect(page.locator('#nav-drawer')).toBeVisible();
      await page.locator('.nav-drawer__close').click();
      await expect(page.locator('#nav-drawer')).toBeHidden();
      await expect(button).toBeFocused();

      // A section link goes to its list and the menu is closed.
      await button.click();
      await page.locator('#drawer-nav a[data-drawer-module="complaints"]').click();
      await expect(page.locator('#nav-drawer')).toBeHidden();
      await expect(page.locator('#view-module')).toBeVisible();
      await expect(page.locator('#sidebar-nav a.is-active')).toHaveAttribute('data-module', 'complaints');
      await context.close();
    });
  }

  // The mechanism behind the trap: focus that lands outside the open panel (WebKit does not Tab to
  // links, so Tab cannot be the only guard) is brought back inside. Checked with focus() calls,
  // which do not depend on how the browser treats Tab.
  test('focus moved outside the open menu is brought back inside; closed menu lets it go', async ({ browser }) => {
    const { context, page } = await signedIn(browser, 'ru', 'admin@gesher.mock', 390);
    const inside = () => page.evaluate(() => !!document.activeElement?.closest('#nav-drawer-panel'));
    await page.locator('#menu-btn').click();
    await expect(page.locator('#nav-drawer')).toBeVisible();
    for (const target of ['#menu-btn', '#mobile-bar-title', 'body', '#view-overview a, #view-overview button']) {
      await page.evaluate((selector) => {
        const el = document.querySelector<HTMLElement>(selector);
        if (el) {
          el.setAttribute('tabindex', el.getAttribute('tabindex') ?? '-1');
          el.focus();
        }
      }, target);
      expect(await inside(), `focus() on ${target} is returned to the panel`).toBe(true);
    }
    await page.keyboard.press('Escape');
    await expect(page.locator('#nav-drawer')).toBeHidden();
    await expect(page.locator('#menu-btn')).toBeFocused();
    await page.evaluate(() => document.querySelector<HTMLElement>('#mobile-bar-title')!.focus());
    expect(await inside(), 'with the menu closed focus stays where it was put').toBe(false);
    await context.close();
  });

  test('the language is switched inside the menu; the menu stays open and the page changes', async ({ browser }) => {
    const { context, page } = await signedIn(browser, 'ru', 'admin@gesher.mock', 390);
    await page.locator('#menu-btn').click();
    await page.selectOption('#locale-select-drawer', 'he');
    await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
    await expect(page.locator('#nav-drawer')).toBeVisible();
    await expect(page.locator('#drawer-sign-out')).toHaveText('יציאה');
    await expect(page.locator('#drawer-nav a').first()).toHaveText('סקירה');
    await context.close();
  });

  test('the action buttons of a card are full-width and stacked on a phone', async ({ browser }) => {
    const { context, page } = await signedIn(browser, 'ru', 'admin@gesher.mock', 390);
    await page.goto(`${STAFF}/enforcement.html?id=e1`, { waitUntil: 'networkidle' });
    const buttons = page.locator('#enforcement-actions .action-bar .btn');
    const count = await buttons.count();
    expect(count).toBeGreaterThan(1);
    const boxes = [];
    for (let i = 0; i < count; i += 1) boxes.push((await buttons.nth(i).boundingBox())!);
    const container = (await page.locator('#enforcement-actions').boundingBox())!;
    for (const box of boxes) expect(box.width).toBeGreaterThan(container.width * 0.8);
    for (let i = 1; i < boxes.length; i += 1) {
      if (boxes[i].y > boxes[i - 1].y) continue;
      // Buttons of one bar are never side by side.
      expect(Math.abs(boxes[i].x - boxes[i - 1].x), 'side by side').toBeLessThan(2);
    }
    await context.close();
  });

  test('a list card is one link: title, details, status chip and number', async ({ browser }) => {
    const { context, page } = await signedIn(browser, 'ru', 'admin@gesher.mock', 390);
    await page.goto(`${STAFF}/dashboard.html#enforcement`, { waitUntil: 'networkidle' });
    const card = page.locator('#module-table .list-card').first();
    await expect(card).toHaveAttribute('href', /enforcement\.html\?id=e1$/);
    await expect(card.locator('.list-card__title')).not.toBeEmpty();
    await expect(card.locator('.list-card__meta')).toContainText('Дерех Алленби, 8');
    await expect(card.locator('.chip')).toBeVisible();
    await expect(card.locator('.list-card__id')).toContainText('e1');
    await expect(page.locator('#module-table .table-scroll')).toBeHidden();
    await card.click();
    await expect(page).toHaveURL(/enforcement\.html\?id=e1$/);
    await context.close();
  });
});

// ---------------------------------------------------------------------------------------------
test.describe('no sideways scroll', () => {
  for (const width of [390, 768, 1440]) {
    for (const locale of LOCALES) {
      test(`${locale} ${width}: every portal page`, async ({ browser }) => {
        const { context, page } = await signedIn(browser, locale, 'admin@gesher.mock', width);
        const pages = [
          'dashboard.html#overview',
          'dashboard.html#petitions',
          'dashboard.html#complaints',
          'dashboard.html#enforcement',
          'dashboard.html#enforcement/review_required',
          'dashboard.html#admin',
          'petition.html?id=p2',
          'complaint.html?id=c1',
          'enforcement.html?id=e1',
          'enforcement.html?id=e2',
        ];
        for (const url of pages) {
          await page.goto(`${STAFF}/${url}`, { waitUntil: 'networkidle' });
          if (url === 'dashboard.html#admin') {
            for (const section of ['staff', 'settings', 'audit']) {
              await page.click(`[data-admin-section="${section}"]`);
              expect(await horizontalOverflow(page), `${locale} ${width} admin ${section}`).toBeLessThanOrEqual(0);
            }
          }
          expect(await horizontalOverflow(page), `${locale} ${width} ${url}`).toBeLessThanOrEqual(0);
        }
        await context.close();
      });
    }
  }
});

// ---------------------------------------------------------------------------------------------
test.describe('axe on the new layout (Hebrew and Arabic)', () => {
  for (const locale of ['he', 'ar'] as const) {
    for (const width of [390, 1440]) {
      test(`${locale} ${width}: overview, lists, cards${width === 390 ? ', open menu' : ''}`, async ({ browser }) => {
        const { context, page } = await signedIn(browser, locale, 'admin@gesher.mock', width);
        const urls = [
          'dashboard.html#overview',
          'dashboard.html#petitions',
          'dashboard.html#complaints',
          'dashboard.html#enforcement',
          'petition.html?id=p2',
          'complaint.html?id=c1',
          'enforcement.html?id=e1',
          'enforcement.html?id=e2',
        ];
        const problems: string[] = [];
        const scan = async (name: string) => {
          const result = await new AxeBuilder({ page }).withTags(TAGS).analyze();
          for (const v of result.violations) problems.push(`${name}: ${v.id} — ${v.nodes.slice(0, 2).map((n) => n.target.join(' ')).join('; ')}`);
        };
        for (const url of urls) {
          await page.goto(`${STAFF}/${url}`, { waitUntil: 'networkidle' });
          await scan(url);
        }
        if (width === 390) {
          await page.goto(`${STAFF}/dashboard.html#overview`, { waitUntil: 'networkidle' });
          await page.click('#menu-btn');
          await scan('open menu');
        }
        expect(problems.join('\n')).toBe('');
        await context.close();
      });
    }
  }
});
