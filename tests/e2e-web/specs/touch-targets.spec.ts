// Stage 7.3b.4: every control of the public site is at least 44 x 44 px (project rule: the token
// --g-size-touch-web; see docs/design/style.md, "Touch targets"). On all 11 pages, at 390 (phone) and
// 1280 (desktop), in Russian and Hebrew (the longest and the right-to-left layout).
//
// One exception, found by the structure of the page and not by a class name: a link that runs inside a
// sentence (it is displayed inline and the block around it holds other words). Such a link wraps with the
// text and has no box of its own to enlarge (WCAG 2.5.8 "inline" exception). A link that is alone in its
// block (a menu entry, a footer entry, a "wrapper" paragraph with only the link) is NOT an exception.
// The exceptions are listed in EXPECTED_INLINE, so a new one has to be added on purpose.
import { expect, test } from '@playwright/test';
import { Locale, PAGES, openPage } from './helpers';

const MIN = 44;
const WIDTHS = [390, 1280] as const;
const LOCALES: Locale[] = ['ru', 'he'];

// The demo ribbon above the header: "... <link>" inside one sentence, on every page.
const EXPECTED_INLINE = ['demo-sync.html'];

const CONTROLS =
  'a[href], button, input:not([type=hidden]), select, textarea, summary, [role=button], [role=tab], [role=menuitem], [role=switch], [tabindex]:not([tabindex="-1"])';

type Found = { small: string[]; inline: string[]; checked: number };

async function scan(page: import('@playwright/test').Page, selector: string, min: number): Promise<Found> {
  return page.evaluate(
    ({ selector, min }) => {
      const out: Found = { small: [], inline: [], checked: 0 };
      const blockOf = (el: Element): Element => {
        let p = el.parentElement;
        while (p && getComputedStyle(p).display === 'inline') p = p.parentElement;
        return p ?? document.body;
      };
      const words = (s: string) => s.replace(/\s+/g, ' ').trim();
      for (const el of Array.from(document.querySelectorAll<HTMLElement>(selector))) {
        const r = el.getBoundingClientRect();
        const cs = getComputedStyle(el);
        if (cs.visibility === 'hidden' || cs.display === 'none' || !r.width || !r.height) continue;
        if (el.closest('.sr-only')) continue;
        out.checked++;
        if (r.width >= min - 0.5 && r.height >= min - 0.5) continue;
        const name = `${el.tagName.toLowerCase()}${el.className ? '.' + String(el.className).trim().split(/\s+/).join('.') : ''} ${Math.round(r.width)}x${Math.round(r.height)} "${words(el.textContent || el.getAttribute('aria-label') || '').slice(0, 30)}"`;
        const inSentence =
          el.tagName === 'A' &&
          cs.display === 'inline' &&
          words((blockOf(el).textContent || '').replace(el.textContent || '', '')).length > 0;
        if (inSentence) out.inline.push(el.getAttribute('href') || '');
        else out.small.push(name);
      }
      return out;
    },
    { selector, min },
  );
}

for (const locale of LOCALES) {
  for (const width of WIDTHS) {
    for (const path of PAGES) {
      test(`controls are at least ${MIN}px: ${path} @${width} [${locale}]`, async ({ browser }) => {
        const { context, page } = await openPage(browser, path, locale, width, 900);
        await page.evaluate(() => document.fonts.ready);
        const found = await scan(page, CONTROLS, MIN);
        await context.close();
        expect(found.checked, 'the page has controls to measure').toBeGreaterThan(5);
        expect(found.small, 'controls smaller than 44 x 44').toEqual([]);
        expect(found.inline.map((h) => h.split('/').pop()), 'links allowed inside a sentence').toEqual(EXPECTED_INLINE);
      });
    }
  }
}
