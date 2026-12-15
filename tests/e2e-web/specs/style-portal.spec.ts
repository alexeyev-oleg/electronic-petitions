// 3.3c — staff portal follows docs/design/style.md: tokens and Rubik, status chips by meaning,
// 48px fields with borderStrong, scrim under modals, no inline styles, no horizontal scroll.
import { expect, test, type Page } from '@playwright/test';
import { oddFontWeights, textContrastProblems } from './contrast-scan';
import { openPortalSection, staffLocaleState } from './helpers';

const STAFF = '/staff';

// These checks were written for the Russian portal: it is opened in Russian (the portal starts in Hebrew).
test.use({ storageState: staffLocaleState('ru') });

async function signIn(page: Page, email = 'admin@gesher.mock') {
  await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
  await page.fill('#email', email);
  await page.fill('#password', 'staff123');
  await Promise.all([page.waitForURL(/dashboard/), page.click('button[type=submit]')]);
  await page.waitForLoadState('networkidle');
}

type Shot = { name: string; open: (page: Page) => Promise<void> };
const SCREENS: Shot[] = [
  { name: 'login', open: async (p) => void (await p.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' })) },
  { name: 'dashboard: overview', open: async () => {} },
  { name: 'dashboard: initiatives', open: async (p) => openPortalSection(p, 'petitions') },
  { name: 'dashboard: complaints', open: async (p) => openPortalSection(p, 'complaints') },
  { name: 'dashboard: enforcement', open: async (p) => openPortalSection(p, 'enforcement') },
  { name: 'dashboard: admin', open: async (p) => openPortalSection(p, 'admin') },
  { name: 'petition', open: async (p) => void (await p.goto(`${STAFF}/petition.html?id=p2`, { waitUntil: 'networkidle' })) },
  { name: 'complaint', open: async (p) => void (await p.goto(`${STAFF}/complaint.html?id=c1`, { waitUntil: 'networkidle' })) },
  { name: 'enforcement', open: async (p) => void (await p.goto(`${STAFF}/enforcement.html?id=e1`, { waitUntil: 'networkidle' })) },
];

for (const width of [1440, 390]) {
  test.describe(`portal ${width}px`, () => {
    for (const shot of SCREENS) {
      test(`${shot.name}: text contrast, weights, no inline styles, no sideways scroll`, async ({ browser }) => {
        const context = await browser.newContext({ viewport: { width, height: 900 } });
        const page = await context.newPage();
        const errors: string[] = [];
        page.on('pageerror', (e) => errors.push(String(e)));
        if (shot.name === 'login') await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
        else {
          await signIn(page);
          await shot.open(page);
        }
        await page.waitForLoadState('networkidle');
        await page.waitForTimeout(200);

        expect(await textContrastProblems(page), 'texts below AA contrast').toEqual([]);
        expect(await oddFontWeights(page), 'text outside 400/500/600').toEqual([]);

        const m = await page.evaluate(() => ({
          inline: [...document.querySelectorAll('[style]')].map((e) => `${e.tagName.toLowerCase()}[style="${e.getAttribute('style')}"]`),
          overflow: document.documentElement.scrollWidth - document.documentElement.clientWidth,
          font: getComputedStyle(document.body).fontFamily,
          arrows: /[←-⇿]/.test(document.body.textContent || ''),
        }));
        expect(m.font).toContain('Rubik');
        expect(m.inline.filter((s) => !/^div\[style="width:[\d.]+%"\]$/.test(s)), 'inline style attributes').toEqual([]);
        expect(m.overflow, 'horizontal overflow').toBe(0);
        expect(m.arrows, 'no arrow glyphs in texts').toBe(false);
        expect(errors).toEqual([]);
        await context.close();
      });
    }
  });
}

test('status chips follow the meaning map; filters and fields follow style.md', async ({ page }) => {
  await signIn(page);
  await openPortalSection(page, 'petitions');
  const r = await page.evaluate(() => {
    const chip = (label: string) => {
      const el = [...document.querySelectorAll<HTMLElement>('#module-table .chip')].find((c) => (c.textContent || '').trim() === label);
      if (!el) return null;
      return {
        cls: el.className,
        color: getComputedStyle(el).color,
        bg: getComputedStyle(el).backgroundColor,
        dot: getComputedStyle(el, '::before').backgroundColor,
        transform: getComputedStyle(el).textTransform,
      };
    };
    const active = document.querySelector<HTMLElement>('.filter-chip.is-active')!;
    return {
      published: chip('Опубликовано'),
      review: chip('На проверке'),
      draft: chip('Черновик'),
      implemented: chip('Реализовано'),
      rejected: chip('Отклонено'),
      filterH: active.getBoundingClientRect().height,
      filterCheck: !!active.querySelector('svg.filter-chip__check'),
      filterBg: getComputedStyle(active).backgroundColor,
    };
  });
  expect(r.published!.cls).toContain('chip--active');
  expect(r.published!.color).toBe('rgb(143, 64, 34)');
  expect(r.published!.dot).toBe('rgb(198, 100, 60)');
  expect(r.review!.cls).toContain('chip--review');
  expect(r.draft!.cls).toContain('chip--neutral');
  expect(r.implemented!.cls).toContain('chip--success');
  expect(r.rejected!.cls).toContain('chip--danger');
  expect(r.rejected!.bg).toBe('rgb(251, 229, 226)');
  expect(r.published!.transform, 'no lowercase on chips').toBe('none');
  expect(r.filterH).toBeGreaterThanOrEqual(44);
  expect(r.filterCheck).toBe(true);
  expect(r.filterBg).toBe('rgb(248, 230, 220)');
});

test('petition form fields and modal scrim', async ({ page }) => {
  await signIn(page, 'moderator@gesher.mock');
  await page.goto(`${STAFF}/petition.html?id=p2`, { waitUntil: 'networkidle' });
  const f = await page.evaluate(() => {
    const ta = document.querySelector<HTMLElement>('textarea.input')!;
    const cs = getComputedStyle(ta);
    const label = document.querySelector<HTMLLabelElement>(`label[for="${ta.id}"]`)!;
    return {
      radius: cs.borderTopLeftRadius,
      border: cs.borderTopColor,
      width: cs.borderTopWidth,
      labelAbove: label.getBoundingClientRect().bottom <= ta.getBoundingClientRect().top + 1,
      btnH: document.querySelector<HTMLElement>('.action-bar .btn')!.getBoundingClientRect().height,
      btnRadius: getComputedStyle(document.querySelector('.action-bar .btn')!).borderTopLeftRadius,
    };
  });
  expect(f.radius).toBe('8px');
  expect(f.border).toBe('rgb(138, 132, 125)');
  expect(f.width).toBe('1px');
  expect(f.labelAbove, 'label above the field').toBe(true);
  expect(f.btnH).toBeGreaterThanOrEqual(48);
  expect(f.btnRadius).toBe('12px');

  await page.evaluate(() => void (window as any).confirmStaffOtp('Проверка'));
  const scrim = await page.evaluate(() => getComputedStyle(document.querySelector('.modal-backdrop')!).backgroundColor);
  expect(scrim).toBe('rgba(43, 43, 43, 0.45)');
  expect(await textContrastProblems(page)).toEqual([]);
  await page.fill('#otp-input', '000000');
  await page.keyboard.press('Enter');
  const err = await page.evaluate(() => {
    const e = document.getElementById('otp-error')!;
    return { text: e.textContent, color: getComputedStyle(e).color };
  });
  expect(err.text).toContain('Неверный');
  expect(err.color, 'error text colour').toBe('rgb(179, 38, 30)');
});

test('login: errorOnInverse on the dark panel', async ({ page }) => {
  await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
  await page.fill('#password', 'wrong-password');
  await page.click('button[type=submit]');
  await expect(page.locator('#login-error')).not.toHaveText('');
  const c = await page.evaluate(() => ({
    color: getComputedStyle(document.getElementById('login-error')!).color,
    panel: getComputedStyle(document.querySelector('.auth-panel')!).backgroundColor,
    hint: getComputedStyle(document.querySelector('.auth-hint')!).color,
  }));
  expect(c.color).toBe('rgb(255, 180, 168)');
  expect(c.panel).toBe('rgb(43, 43, 43)');
  expect(c.hint).toBe('rgb(201, 197, 192)');
});

test('overview counters: 4 + 3 columns on desktop, a list of rows on a phone, caption 14/20', async ({ browser }) => {
  const grid = async (width: number) => {
    const context = await browser.newContext({ viewport: { width, height: 900 } });
    const page = await context.newPage();
    await signIn(page);
    const r = await page.evaluate(() => {
      const cards = [...document.querySelectorAll('.kpi-card')].map((c) => c.getBoundingClientRect());
      const span = document.querySelector('.kpi-card span')!;
      const cs = getComputedStyle(span);
      return {
        n: cards.length,
        columns: new Set(cards.map((c) => Math.round(c.left))).size,
        rows: cards.map((c) => Math.round(c.top)).filter((t, i, a) => a.indexOf(t) === i).map((t) => cards.filter((c) => Math.round(c.top) === t).length),
        font: cs.fontSize,
        line: cs.lineHeight,
      };
    });
    await context.close();
    return r;
  };
  const wide = await grid(1440);
  expect(wide.n).toBe(7);
  expect(wide.columns).toBe(4);
  expect(wide.rows, 'no orphan: 4 + 3').toEqual([4, 3]);
  expect(wide.font).toBe('14px');
  expect(wide.line).toBe('20px');
  const phone = await grid(390);
  expect(phone.columns, 'one column of rows').toBe(1);
});

test('overview counters on a phone: no dangling one- or two-letter word at the end of a caption line', async ({ browser }) => {
  const context = await browser.newContext({ viewport: { width: 390, height: 900 } });
  const page = await context.newPage();
  await signIn(page);
  const r = await page.evaluate(() => {
    const spans = [...document.querySelectorAll<HTMLElement>('.kpi-card span')];
    const lastWords: string[] = [];
    for (const span of spans) {
      const node = span.firstChild as Text;
      const text = node.textContent || '';
      const range = document.createRange();
      const lines: string[] = [];
      let start = 0;
      let top: number | null = null;
      for (let i = 0; i < text.length; i++) {
        range.setStart(node, i);
        range.setEnd(node, i + 1);
        const t = Math.round(range.getBoundingClientRect().top);
        if (top === null) top = t;
        if (t !== top && text[i] !== ' ' && text[i] !== '\u00a0') {
          lines.push(text.slice(start, i).trim());
          start = i;
          top = t;
        }
      }
      lines.push(text.slice(start).trim());
      lastWords.push(...lines.map((l) => l.split(/\s+/).pop() || ''));
    }
    return {
      plainSpaceAfterShort: spans.map((s) => s.textContent || '').filter((t) => /(^|\s)[А-Яа-яЁё]{1,2} /.test(t)),
      lastWords,
      hasNbsp: spans.some((s) => (s.textContent || '').includes('\u00a0')),
    };
  });
  await context.close();
  expect(r.hasNbsp).toBe(true);
  expect(r.plainSpaceAfterShort, 'no ordinary space after a short word').toEqual([]);
  for (const w of r.lastWords) expect(w.replace(/[^А-Яа-яЁё]/g, '').length, `line ends with "${w}"`).toBeGreaterThan(2);
});

test('overview counters on a phone: rows of a single list, number first, no overflow', async ({ browser }) => {
  for (const [lang, dir] of [['ru', 'ltr'], ['he', 'rtl']] as const) {
    const context = await browser.newContext({ viewport: { width: 390, height: 900 } });
    const page = await context.newPage();
    await signIn(page);
    if (dir === 'rtl') await page.evaluate(() => document.documentElement.setAttribute('dir', 'rtl'));
    const r = await page.evaluate(() => {
      const grid = document.querySelector('.kpi-grid')!.getBoundingClientRect();
      const rows = [...document.querySelectorAll<HTMLElement>('.kpi-card')];
      return {
        heights: rows.map((c) => c.getBoundingClientRect().height),
        radius: rows.map((c) => getComputedStyle(c).borderRadius),
        sep: rows.map((c) => getComputedStyle(c).borderBlockStartWidth),
        numFirst: rows.every((c) => {
          const n = c.querySelector('strong')!.getBoundingClientRect();
          const t = c.querySelector('span')!.getBoundingClientRect();
          return document.dir === 'rtl' ? n.left >= t.right - 1 : n.right <= t.left + 1;
        }),
        numWidths: new Set(rows.map((c) => Math.round(c.querySelector('strong')!.getBoundingClientRect().width))).size,
        numSize: getComputedStyle(rows[0].querySelector('strong')!).fontSize,
        capSize: getComputedStyle(rows[0].querySelector('span')!).fontSize,
        inside: rows.every((c) => c.getBoundingClientRect().right <= grid.right + 1 && c.getBoundingClientRect().left >= grid.left - 1),
        overflow: document.documentElement.scrollWidth > document.documentElement.clientWidth,
      };
    });
    await context.close();
    const tag = `${lang}/${dir}`;
    expect(r.heights.length, tag).toBe(7);
    for (const h of r.heights) expect(h, `${tag} row height`).toBeGreaterThanOrEqual(44);
    expect(Math.min(...r.heights), `${tag} min-height 56`).toBeGreaterThanOrEqual(56);
    expect(new Set(r.radius), `${tag} rows have no own radius`).toEqual(new Set(['0px']));
    expect(r.sep.slice(1), `${tag} separators`).toEqual(Array(6).fill('1px'));
    expect(r.numFirst, `${tag} number at the start`).toBe(true);
    expect(r.numWidths, `${tag} fixed number column`).toBe(1);
    expect(r.numSize).toBe('22px');
    expect(r.capSize).toBe('16px');
    expect(r.inside, tag).toBe(true);
    expect(r.overflow, `${tag} no horizontal overflow`).toBe(false);
  }
});

test('table row: selected row is a fill, the ring only on keyboard focus; counts never wrap', async ({ page }) => {
  await signIn(page);
  await openPortalSection(page, 'petitions');
  const r = await page.evaluate(() => {
    const row = document.querySelector<HTMLElement>('.table-row-link.is-focused')!;
    const cs = getComputedStyle(row);
    const num = row.querySelector<HTMLElement>('td.num')!;
    const ncs = getComputedStyle(num);
    return {
      bg: cs.backgroundColor,
      outline: cs.outlineStyle,
      ws: ncs.whiteSpace,
      nums: ncs.fontVariantNumeric,
      oneLine: num.querySelector('bdi')!.getBoundingClientRect().height < 30,
    };
  });
  expect(r.bg).toBe('rgb(244, 242, 239)');
  expect(r.outline, 'no permanent ring on the selected row').toBe('none');
  expect(r.ws).toBe('nowrap');
  expect(r.nums).toContain('tabular-nums');
  expect(r.oneLine, '"128 / 500" stays on one line').toBe(true);
  await page.keyboard.press('j');
  const ring = await page.evaluate(() => {
    const el = document.activeElement as HTMLElement;
    return { isRow: el.classList.contains('table-row-link') || !!el.closest('.table-row-link'), outline: getComputedStyle(el).outlineStyle };
  });
  expect(ring.isRow, 'j moves focus to a row').toBe(true);
  expect(ring.outline, 'ring on keyboard focus').toBe('solid');
});

test('keyboard hint: kbd is set in Rubik, not a system monospace; shown on the initiatives list of a wide screen only', async ({ page, browser }) => {
  await signIn(page);
  await openPortalSection(page, 'petitions');
  await expect(page.locator('#keyboard-hint')).toBeVisible();
  const small = await browser.newContext({ viewport: { width: 390, height: 900 } });
  const phone = await small.newPage();
  await signIn(phone);
  await openPortalSection(phone, 'petitions');
  await expect(phone.locator('#keyboard-hint')).toBeHidden();
  await small.close();
  await page.evaluate(() => document.fonts.ready);
  const fams = await page.evaluate(() => [...document.querySelectorAll('.keyboard-hint kbd')].map((k) => getComputedStyle(k).fontFamily));
  expect(fams.length).toBe(3);
  for (const f of fams) {
    expect(f).toContain('Rubik');
    expect(f).not.toMatch(/mono|menlo|courier/i);
  }
});

test('neutral banner on the enforcement page (a role without oversight)', async ({ page }) => {
  await signIn(page, 'moderator@gesher.mock');
  await page.goto(`${STAFF}/enforcement.html?id=e1`, { waitUntil: 'networkidle' });
  const b = await page.evaluate(() => {
    const el = document.querySelector('.banner--muted')!;
    const cs = getComputedStyle(el);
    return { bg: cs.backgroundColor, border: cs.borderTopColor, w: cs.borderTopWidth, color: cs.color };
  });
  expect(b.bg).toBe('rgb(236, 233, 228)');
  expect(b.border).toBe('rgb(228, 224, 218)');
  expect(b.w).toBe('1px');
  expect(b.color).toBe('rgb(43, 43, 43)');
});
