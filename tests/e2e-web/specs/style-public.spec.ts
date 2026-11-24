// 3.3b — public site follows docs/design/style.md: status chips by meaning, filter chips,
// buttons, solid header, back link without an arrow glyph.
import { expect, test } from '@playwright/test';
import { LOCALES, RTL_LOCALES, openPage } from './helpers';

for (const locale of LOCALES) {
  test(`status chips by meaning + filters ${locale}`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'initiatives.html', locale, 1440);
    await page.evaluate(() => document.fonts.ready);
    const r = await page.evaluate(() => {
      const css = (el: Element, p: string) => getComputedStyle(el).getPropertyValue(p).trim();
      const chip = (cls: string) => {
        const el = document.querySelector<HTMLElement>(`.chip.${cls}`);
        if (!el) return null;
        return {
          text: (el.textContent || '').trim(),
          color: getComputedStyle(el).color,
          bg: getComputedStyle(el).backgroundColor,
          dot: !!el.querySelector('.chip__dot'),
          dotBg: el.querySelector('.chip__dot') ? getComputedStyle(el.querySelector('.chip__dot')!).backgroundColor : '',
        };
      };
      const active = document.querySelector<HTMLElement>('.filter-chip.is-active');
      const header = document.getElementById('site-header')!;
      const primary = document.querySelector<HTMLElement>('.btn--primary');
      return {
        active: chip('chip--active'),
        success: chip('chip--success'),
        danger: chip('chip--danger'),
        legacy: document.querySelectorAll('.chip--implemented, .chip--rejected, .chip--warning').length,
        filterH: active ? active.getBoundingClientRect().height : 0,
        filterCheck: !!active?.querySelector('svg.filter-chip__check'),
        filterBg: active ? getComputedStyle(active).backgroundColor : '',
        otherChecks: document.querySelectorAll('.filter-chip:not(.is-active) svg').length,
        headerBg: getComputedStyle(header).backgroundColor,
        headerBlur: getComputedStyle(header).backdropFilter,
        btnRadius: primary ? getComputedStyle(primary).borderTopLeftRadius : '',
        btnH: primary ? primary.getBoundingClientRect().height : 0,
        fontFamily: getComputedStyle(document.body).fontFamily,
        tokenCheck: css(document.documentElement, '--g-color-action'),
      };
    });
    await context.close();

    expect(r.fontFamily).toContain('Rubik');
    // published = active (terracotta), implemented = success (green), rejected = danger (red)
    expect(r.active, 'published chip exists').not.toBeNull();
    expect(r.active!.color).toBe('rgb(143, 64, 34)');
    expect(r.active!.bg).toBe('rgb(248, 230, 220)');
    expect(r.active!.dotBg).toBe('rgb(198, 100, 60)');
    expect(r.active!.dot && r.active!.text.length > 0, 'dot and label together').toBe(true);
    if (r.success) {
      expect(r.success.color).toBe('rgb(30, 106, 65)');
      expect(r.success.text.length).toBeGreaterThan(0);
    }
    if (r.danger) {
      expect(r.danger.color).toBe('rgb(163, 38, 29)');
      expect(r.danger.bg).toBe('rgb(251, 229, 226)');
    }
    expect(r.legacy, 'old chip modifiers are gone').toBe(0);
    expect(r.filterH, 'filter chip is at least 44px high').toBeGreaterThanOrEqual(44);
    expect(r.filterCheck, 'selected filter has the check icon').toBe(true);
    expect(r.otherChecks, 'only the selected filter has it').toBe(0);
    expect(r.filterBg).toBe('rgb(248, 230, 220)');
    expect(r.headerBg, 'header is solid surface').toBe('rgb(255, 255, 255)');
    expect(r.headerBlur).toBe('none');
    expect(r.btnRadius, 'buttons use radius md').toBe('12px');
    expect(r.btnH).toBeGreaterThanOrEqual(48);
  });
}

for (const locale of LOCALES) {
  test(`back link: icon, no arrow glyph, mirrored in RTL ${locale}`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'initiative.html?id=p3', locale, 1440);
    await page.evaluate(() => document.fonts.ready);
    const r = await page.evaluate(() => {
      const a = document.getElementById('back-to-list')!;
      const icon = a.querySelector('.back-link__icon')!;
      return {
        text: (a.textContent || '').trim(),
        transform: getComputedStyle(icon).transform,
        h: a.getBoundingClientRect().height,
        dir: document.documentElement.dir,
      };
    });
    await context.close();
    expect(r.text.length).toBeGreaterThan(0);
    expect(r.text, 'no arrow characters in the text').not.toMatch(/[←-⇿]/);
    expect(r.h).toBeGreaterThanOrEqual(44);
    if ((RTL_LOCALES as readonly string[]).includes(locale)) expect(r.transform, 'chevron mirrored').toBe('matrix(-1, 0, 0, 1, 0, 0)');
    else expect(r.transform).toBe('none');
  });
}

// Weights follow docs/design/style.md: display/title/section/cardTitle 600, button/label 500,
// body 400, active menu link 600. The wordmark (.logo, .logo-mark) stays 700.
const SCAN_PAGES = ['index.html', 'initiatives.html', 'initiative.html?id=p3', 'how-it-works.html', 'faq.html', 'about.html', 'contact.html', 'download.html'];
for (const locale of LOCALES) {
  for (const path of SCAN_PAGES) {
    test(`font weights ${locale} ${path}`, async ({ browser }) => {
      const { context, page } = await openPage(browser, path, locale, 1440);
      await page.evaluate(() => document.fonts.ready);
      const r = await page.evaluate(() => {
        const w = (el: Element | null) => (el ? Number(getComputedStyle(el).fontWeight) : null);
        const odd: string[] = [];
        const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
        const seen = new Set<Element>();
        for (let n = walker.nextNode(); n; n = walker.nextNode()) {
          const el = n.parentElement;
          if (!el || seen.has(el) || !(n.textContent || '').trim()) continue;
          seen.add(el);
          if (el.closest('script,style,.logo,.logo-mark,[hidden],.sr-only')) continue;
          const rect = el.getBoundingClientRect();
          if (rect.width === 0 || rect.height === 0) continue;
          const weight = Number(getComputedStyle(el).fontWeight);
          if (![400, 500, 600].includes(weight)) odd.push(`${el.tagName.toLowerCase()}.${String(el.className).split(' ')[0]} = ${weight}`);
        }
        return {
          odd,
          body: w(document.body),
          h1: w(document.querySelector('h1')),
          h2: w(document.querySelector('main h2, .section-heading h2, .initiative-card__title')),
          h3: w(document.querySelector('main h3')),
          btn: w(document.querySelector('.btn')),
          chip: w(document.querySelector('.chip')),
          filter: w(document.querySelector('.filter-chip')),
          nav: w(document.querySelector('.site-nav__link:not([aria-current="page"])')),
          active: w(document.querySelector('.site-nav__link[aria-current="page"]')),
          title: w(document.querySelector('.initiative-detail__title')),
        };
      });
      await context.close();
      expect(r.odd, 'text outside 400/500/600').toEqual([]);
      expect(r.body).toBe(400);
      if (r.h1) expect(r.h1, 'h1').toBe(600);
      if (r.h2) expect(r.h2, 'h2').toBe(600);
      if (r.h3) expect(r.h3, 'h3').toBe(600);
      if (r.title) expect(r.title).toBe(600);
      if (r.btn) expect(r.btn, '.btn').toBe(500);
      if (r.chip) expect(r.chip, '.chip').toBe(500);
      if (r.filter) expect(r.filter, '.filter-chip').toBe(500);
      if (r.nav) expect(r.nav, 'menu link').toBe(500);
      if (r.active) expect(r.active, 'active menu link').toBe(600);
    });
  }
}

test('home: "Impact together" sits on the page background, cards stay readable', async ({ browser }) => {
  const { context, page } = await openPage(browser, 'index.html', 'ru', 1440);
  const r = await page.evaluate(() => {
    const s = document.getElementById('stats-panel')!;
    const card = s.querySelector('.stat-card')!;
    const cs = getComputedStyle(card);
    return {
      bg: getComputedStyle(s).backgroundColor,
      cardBg: cs.backgroundColor,
      border: cs.borderTopColor,
      borderW: cs.borderTopWidth,
      shadow: cs.boxShadow,
      pageBg: getComputedStyle(document.body).backgroundColor,
    };
  });
  await context.close();
  expect(r.bg, 'section has no own fill').toBe('rgba(0, 0, 0, 0)');
  expect(r.pageBg).toBe('rgb(244, 242, 239)');
  expect(r.cardBg).toBe('rgb(255, 255, 255)');
  expect(r.border).toBe('rgb(228, 224, 218)');
  expect(r.borderW).toBe('1px');
  expect(r.shadow).not.toBe('none');
});

for (const locale of LOCALES) {
  test(`phone 390: share block is a 2-column grid, QR button full width ${locale}`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'initiative.html?id=p3', locale, 390);
    const r = await page.evaluate(() => {
      const box = (el: Element) => el.getBoundingClientRect();
      const panel = document.querySelector('.share-actions')!.closest('.detail-panel')!;
      const btns = [...document.querySelectorAll('.share-actions .btn')].map(box);
      const qr = box(document.getElementById('toggle-initiative-qr')!);
      const inner = box(panel);
      return {
        lefts: [...new Set(btns.map((b) => Math.round(b.left)))].length,
        widths: btns.map((b) => Math.round(b.width)),
        rows: [...new Set(btns.map((b) => Math.round(b.top)))].length,
        n: btns.length,
        qrW: Math.round(qr.width),
        panelInner: Math.round(inner.width),
        ovfl: document.documentElement.scrollWidth - document.documentElement.clientWidth,
      };
    });
    await context.close();
    expect(r.n).toBe(4);
    expect(r.lefts, 'two columns').toBe(2);
    expect(r.rows, 'two rows').toBe(2);
    expect(Math.max(...r.widths) - Math.min(...r.widths), `equal widths ${r.widths}`).toBeLessThanOrEqual(1);
    expect(r.qrW, 'QR button spans the block').toBeGreaterThanOrEqual(r.panelInner - 2 * 24 - 2);
    expect(r.ovfl).toBe(0);
  });
}

test('demo page: the seed version is set in Rubik with tabular digits, not monospace', async ({ browser }) => {
  const { context, page } = await openPage(browser, 'demo-sync.html', 'ru', 1440);
  await page.evaluate(() => document.fonts.ready);
  const c = await page.evaluate(() => {
    const el = document.querySelector('.mock-beta-banner__version code')!;
    const cs = getComputedStyle(el);
    return { family: cs.fontFamily, nums: cs.fontVariantNumeric };
  });
  await context.close();
  expect(c.family).toContain('Rubik');
  expect(c.family).not.toMatch(/mono|menlo/i);
  expect(c.nums).toContain('tabular-nums');
});

test('code-like elements on every public page are set in Rubik, never a system monospace', async ({ browser }) => {
  const pages = ['index.html', 'initiatives.html', 'initiative.html?id=p3', 'how-it-works.html', 'faq.html', 'about.html', 'contact.html', 'download.html', 'privacy.html', 'demo-sync.html'];
  let seen = 0;
  for (const path of pages) {
    const { context, page } = await openPage(browser, path, 'ru', 1440);
    await page.evaluate(() => document.fonts.ready);
    const fams = await page.evaluate(() =>
      [...document.querySelectorAll('code, kbd, samp, pre, tt')].map((el) => getComputedStyle(el).fontFamily),
    );
    await context.close();
    seen += fams.length;
    for (const f of fams) {
      expect(f, `${path}: ${f}`).toContain('Rubik');
      expect(f, path).not.toMatch(/mono|menlo|courier/i);
    }
  }
  expect(seen, 'the scan met at least one code element').toBeGreaterThan(0);
});
