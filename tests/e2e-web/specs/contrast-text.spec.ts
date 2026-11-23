// 3.3b — every visible text on the public site meets WCAG AA from computed styles:
// 4.5:1 for normal text, 3:1 for large text (>= 24px, or >= 18.66px and bold).
import { expect, test } from '@playwright/test';
import { LOCALES, PAGES, openPage } from './helpers';

for (const locale of LOCALES) {
  test.describe(`text contrast ${locale}`, () => {
    for (const path of PAGES) {
      test(path, async ({ browser }) => {
        const { context, page } = await openPage(browser, path, locale, 1440);
        await page.evaluate(() => document.fonts.ready);
        const bad = await page.evaluate(() => {
          type RGBA = [number, number, number, number];
          const parse = (s: string): RGBA => {
            const m = s.match(/rgba?\(([^)]+)\)/);
            if (!m) return [0, 0, 0, 0];
            const p = m[1].split(/[,\s/]+/).filter(Boolean).map(Number);
            return [p[0], p[1], p[2], p.length > 3 ? p[3] : 1];
          };
          const over = (top: RGBA, bottom: RGBA): RGBA => {
            const a = top[3] + bottom[3] * (1 - top[3]);
            if (a === 0) return [0, 0, 0, 0];
            const c = (i: number) => (top[i] * top[3] + bottom[i] * bottom[3] * (1 - top[3])) / a;
            return [c(0), c(1), c(2), a];
          };
          const lum = (c: RGBA) => {
            const f = (v: number) => {
              const s = v / 255;
              return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
            };
            return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2]);
          };
          const ratio = (a: RGBA, b: RGBA) => {
            const x = lum(a);
            const y = lum(b);
            return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
          };
          const backdrop = (el: Element): RGBA => {
            let acc: RGBA = [255, 255, 255, 1];
            const chain: RGBA[] = [];
            for (let n: Element | null = el; n; n = n.parentElement) chain.push(parse(getComputedStyle(n).backgroundColor));
            for (let i = chain.length - 1; i >= 0; i--) acc = over(chain[i], acc);
            return acc;
          };
          const out: string[] = [];
          const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
          const seen = new Set<Element>();
          for (let node = walker.nextNode(); node; node = walker.nextNode()) {
            const el = node.parentElement;
            if (!el || seen.has(el) || !(node.textContent || '').trim()) continue;
            seen.add(el);
            if (el.closest('script,style,noscript,[hidden],.sr-only')) continue;
            const r = el.getBoundingClientRect();
            const cs = getComputedStyle(el);
            if (r.width === 0 || r.height === 0 || cs.visibility === 'hidden' || cs.display === 'none') continue;
            const size = parseFloat(cs.fontSize);
            const bold = Number(cs.fontWeight) >= 700;
            const need = size >= 24 || (size >= 18.66 && bold) ? 3 : 4.5;
            const bg = backdrop(el);
            const fg = over(parse(cs.color), bg);
            const got = ratio(fg, bg);
            if (got < need) {
              out.push(`${el.tagName.toLowerCase()}.${(el.className || '').toString().split(' ')[0]} "${(node.textContent || '').trim().slice(0, 30)}" ${cs.color} on rgb(${bg.slice(0, 3).map(Math.round)}) = ${got.toFixed(2)} (< ${need})`);
            }
          }
          return out;
        });
        await context.close();
        expect(bad, 'texts below AA contrast').toEqual([]);
      });
    }
  });
}
