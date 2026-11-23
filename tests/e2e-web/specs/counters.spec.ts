// 1.1b + stage 2 — signature counters read correctly in every language.
// Two accepted forms:
//   compact  "128 / 500"                 — an LTR-isolated unit: on screen 128 is left of 500;
//   worded   "128 из 500 подписей", "128 of 500 signatures", "128 מתוך 500 חתימות", "128 من 500 توقيع"
//            — read in the page's direction: in RTL the count is to the RIGHT of the goal.
// In both cases the first number in reading order is the count (as in the logical text),
// "16%" stays "16%". Checked by on-screen character coordinates (Range rects), not by markup.
import { expect, test } from '@playwright/test';
import { DESKTOP_WIDTH, openPage } from './helpers';

const PAGES = ['index.html', 'initiatives.html', 'initiative.html?id=p3'];
const LOCALES = ['he', 'ar', 'ru', 'en'] as const;
const WIDTHS = [390, DESKTOP_WIDTH];

type Counter = { context: string; form: 'compact' | 'worded'; logical: string[]; visualLtr: string[]; dir: string; percentOk: boolean };

for (const locale of LOCALES) {
  for (const width of WIDTHS) {
    test.describe(`counters ${locale} ${width}px`, () => {
      for (const path of PAGES) {
        test(`${path}`, async ({ browser }) => {
          const { context, page } = await openPage(browser, path, locale, width);
          const counters: Counter[] = await page.evaluate(() => {
            const NUM = '\\d[\\d,.\\u00a0\\u202f]*';
            const PAIR = new RegExp(`(${NUM})\\s*(\\/|из|of|מתוך|من)\\s*(${NUM})`, 'u');
            const dir = getComputedStyle(document.documentElement).direction;
            // Innermost elements whose text holds a whole counter.
            const holders = Array.from(document.querySelectorAll<HTMLElement>('body *')).filter((el) => {
              const r = el.getBoundingClientRect();
              return r.width > 0 && r.height > 0 && PAIR.test(el.textContent || '');
            });
            const inner = holders.filter((h) => !holders.some((o) => o !== h && h.contains(o)));
            return inner.map((h) => {
              const logicalText = (h.textContent || '').replace(/\s+/g, ' ');
              const m = logicalText.match(PAIR)!;
              const clean = (s: string) => s.replace(/[^\d]/g, '');
              // On-screen x of each digit run inside the holder.
              const runs: { n: string; x: number }[] = [];
              const range = document.createRange();
              const tw = document.createTreeWalker(h, NodeFilter.SHOW_TEXT);
              for (let t = tw.nextNode() as Text | null; t; t = tw.nextNode() as Text | null) {
                for (const d of t.data.matchAll(/\d[\d,.]*/g)) {
                  range.setStart(t, d.index!);
                  range.setEnd(t, d.index! + d[0].length);
                  const b = range.getBoundingClientRect();
                  if (b.width) runs.push({ n: clean(d[0]), x: b.left });
                }
              }
              runs.sort((a, b) => a.x - b.x);
              const visualLtr = runs.map((r) => r.n).filter((n) => n === clean(m[1]) || n === clean(m[3]));
              const pct = logicalText.match(/(\d+)\s?%/);
              let percentOk = true;
              if (pct) {
                // "%" must sit right after its number in the text flow, never detached.
                percentOk = /\d\s?%/.test(h.innerText);
              }
              return { context: logicalText.trim().slice(0, 70), form: m[2] === '/' ? 'compact' : 'worded', logical: [clean(m[1]), clean(m[3])], visualLtr, dir, percentOk };
            });
          });
          await context.close();

          expect(counters.length, 'at least one signature counter on the page').toBeGreaterThan(0);
          for (const c of counters) {
            const rtlWorded = c.form === 'worded' && c.dir === 'rtl';
            const readingOrder = rtlWorded ? [...c.visualLtr].reverse() : c.visualLtr;
            expect(readingOrder, `${c.form} counter "${c.context}" (${c.dir}): count first in reading order`).toEqual(c.logical);
            expect(c.percentOk, `percent intact in "${c.context}"`).toBe(true);
          }
        });
      }
    });
  }
}
