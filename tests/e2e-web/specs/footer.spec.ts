// Stage 5.3 — the site footer on every public page:
//  - >= 1100 px: four columns in one row: brand (mark, wordmark, tagline), residents, municipality, legal;
//    in RTL the same order runs from the right; a fifth link only lengthens its column;
//  - tablet 2x2, phone one column; links lead where they should; bottom line; no subscription, no social links.
import { expect, test } from '@playwright/test';
import { LOCALES, PAGES, RTL_LOCALES, openPage, type Locale } from './helpers';

const TAGLINE: Record<Locale, string> = {
  ru: 'Ваш голос. Ваш город.',
  en: 'Your voice. Your city.',
  he: 'הקול שלך. העיר שלך.',
  ar: 'صوتك. مدينتك.',
};
const NOTE: Record<Locale, string> = {
  ru: 'G.E.S.H.E.R. · демонстрационная версия',
  en: 'G.E.S.H.E.R. · demo version',
  he: 'G.E.S.H.E.R. · גרסת הדגמה',
  ar: 'G.E.S.H.E.R. · نسخة تجريبية',
};
// Link targets per column (after the brand column).
const COLUMNS = [
  ['initiatives.html', 'how-it-works.html', 'faq.html'],
  ['staff/index.html', 'demo-sync.html', 'about.html'],
  ['contact.html', 'privacy.html', 'accessibility.html', 'download.html'],
];

async function columns(page: import('@playwright/test').Page) {
  return page.evaluate(() => {
    const cols = Array.from(document.querySelectorAll<HTMLElement>('#site-footer .site-footer__grid > div'));
    return {
      rects: cols.map((c) => {
        const r = c.getBoundingClientRect();
        return { left: r.left, right: r.right, top: r.top, width: r.width };
      }),
      hrefs: cols.map((c) => Array.from(c.querySelectorAll('a')).map((a) => (a.getAttribute('href') || '').replace(/^.*?\/((?:staff\/)?[a-z-]+\.html).*$/, '$1'))),
      inputs: document.querySelectorAll('#site-footer input, #site-footer form, #site-footer textarea').length,
      external: Array.from(document.querySelectorAll('#site-footer a')).filter((a) => /^https?:/.test(a.getAttribute('href') || '')).length,
      bottom: (document.querySelector('.site-footer__bottom')?.textContent || '').trim(),
      tagline: (document.querySelector('.site-footer__tagline')?.textContent || '').trim(),
      mark: !!document.querySelector('#site-footer .logo-mark'),
      wordmark: (document.getElementById('footer-logo')?.textContent || '').replace(/\s/g, ''),
      dir: document.documentElement.dir,
      overflow: document.documentElement.scrollWidth - document.documentElement.clientWidth,
    };
  });
}

for (const locale of LOCALES) {
  const rtl = (RTL_LOCALES as readonly string[]).includes(locale);
  test(`footer: four columns in one row on every page, 1440 [${locale}]`, async ({ browser }) => {
    test.setTimeout(240_000);
    const problems: string[] = [];
    for (const path of PAGES) {
      const { context, page } = await openPage(browser, path, locale, 1440);
      const f = await columns(page);
      await context.close();
      const where = `${path}`;
      if (f.rects.length !== 4) problems.push(`${where}: ${f.rects.length} columns`);
      else {
        if (new Set(f.rects.map((r) => Math.round(r.top))).size !== 1) problems.push(`${where}: columns not in one row`);
        const xs = f.rects.map((r) => r.left);
        const sorted = [...xs].sort((a, b) => (rtl ? b - a : a - b));
        if (xs.join() !== sorted.join()) problems.push(`${where}: order along the line is not brand, residents, municipality, legal`);
      }
      COLUMNS.forEach((hrefs, i) => {
        if (JSON.stringify(f.hrefs[i + 1]) !== JSON.stringify(hrefs)) problems.push(`${where}: column ${i + 2} links ${f.hrefs[i + 1]}`);
      });
      if (!f.mark || f.wordmark !== 'G.E.S.H.E.R.'.replace(/\./g, '')) problems.push(`${where}: brand mark/wordmark (${f.mark}, ${f.wordmark})`);
      if (f.tagline !== TAGLINE[locale]) problems.push(`${where}: tagline "${f.tagline}"`);
      if (f.bottom !== NOTE[locale]) problems.push(`${where}: bottom line "${f.bottom}"`);
      if (f.inputs) problems.push(`${where}: subscription form in the footer`);
      if (f.overflow) problems.push(`${where}: sideways scroll ${f.overflow}`);
    }
    expect(problems, problems.join('\n')).toEqual([]);
  });

  test(`footer: a fifth link does not break the row [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'about.html', locale, 1440);
    await page.evaluate(() => {
      const ul = document.querySelectorAll('#site-footer .site-footer__grid > div')[3].querySelector('ul')!;
      const li = document.createElement('li');
      li.innerHTML = '<a href="#">Accessibility statement test link</a>';
      ul.append(li);
    });
    const f = await columns(page);
    await context.close();
    expect(f.rects.length).toBe(4);
    expect(new Set(f.rects.map((r) => Math.round(r.top))).size, 'still one row').toBe(1);
    expect(f.overflow).toBe(0);
  });

  test(`footer: 2x2 on a tablet, one column on a phone [${locale}]`, async ({ browser }) => {
    const tablet = await openPage(browser, 'index.html', locale, 1024);
    const t = await columns(tablet.page);
    await tablet.context.close();
    expect(new Set(t.rects.map((r) => Math.round(r.top))).size, 'two rows').toBe(2);
    expect(new Set(t.rects.map((r) => Math.round(r.left))).size, 'two columns').toBe(2);
    const phone = await openPage(browser, 'index.html', locale, 390);
    const p = await columns(phone.page);
    await phone.context.close();
    expect(new Set(p.rects.map((r) => Math.round(r.left))).size, 'one column').toBe(1);
    expect(p.overflow).toBe(0);
  });
}
