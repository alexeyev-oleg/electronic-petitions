// Stage 2 / T2.5 — brand inside he/ar sentences keeps its punctuation in place.
// For every visible occurrence of "G.E.S.H.E.R." in the checked elements:
//   1) the brand itself reads left-to-right: G … R, and its own final dot is right of R;
//   2) punctuation that ends the sentence after the brand (? ؟ . ! : ،) belongs to the
//      RTL sentence, so on screen it is LEFT of the brand's "G" (the visual end of an RTL line).
// Checked by character coordinates (Range rects).
import { expect, test } from '@playwright/test';
import { DESKTOP_WIDTH, RTL_LOCALES, openPage } from './helpers';

const TARGETS = [
  { path: 'about.html', selector: 'main h1' },
  { path: 'faq.html', selector: 'main summary, main h2, main h3, main dt, main .faq-question, main button' },
  // index.html: since 5.2 the h1 is "Your voice. Your city." and holds no brand name.
];

for (const locale of RTL_LOCALES) {
  for (const width of [390, DESKTOP_WIDTH]) {
    for (const { path, selector } of TARGETS) {
      test(`brand punctuation ${path} [${locale} ${width}px]`, async ({ browser }) => {
        const { context, page } = await openPage(browser, path, locale, width);
        const found = await page.evaluate((sel) => {
          const CONTROL = /[‎‏؜⁦-⁩‪-‮]/;
          const out: { text: string; brandLtr: boolean; ownDotOk: boolean; punct: string | null; punctLeftOfG: boolean | null }[] = [];
          const els = Array.from(document.querySelectorAll<HTMLElement>(sel)).filter((el) => {
            const r = el.getBoundingClientRect();
            return r.width > 0 && r.height > 0 && /G\.?E\.?S\.?H\.?E\.?R/.test(el.textContent || '');
          });
          for (const el of els) {
            const chars: { c: string; x: number; right: number }[] = [];
            const range = document.createRange();
            const tw = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
            for (let t = tw.nextNode() as Text | null; t; t = tw.nextNode() as Text | null) {
              for (let i = 0; i < t.length; i++) {
                const c = t.data[i];
                if (CONTROL.test(c) || !c.trim()) continue;
                range.setStart(t, i);
                range.setEnd(t, i + 1);
                const b = range.getBoundingClientRect();
                if (b.width) chars.push({ c, x: b.left, right: b.right });
              }
            }
            const logical = chars.map((c) => c.c).join('');
            const at = logical.indexOf('G.E.S.H.E.R');
            if (at < 0) continue;
            const brand = chars.slice(at, at + 11); // G . E . S . H . E . R
            const brandLtr = brand.every((c, i) => i === 0 || c.x >= brand[i - 1].x - 0.5);
            const dot = chars[at + 11];
            const ownDotOk = !!dot && dot.c === '.' && dot.x >= brand[10].x;
            const next = chars[at + 12];
            const isPunct = !!next && /[?؟.!:،,]/.test(next.c);
            out.push({
              text: (el.textContent || '').replace(/\s+/g, ' ').trim().slice(0, 80),
              brandLtr,
              ownDotOk,
              punct: isPunct ? next.c : null,
              punctLeftOfG: isPunct ? next.right <= brand[0].x + 0.5 : null,
            });
          }
          return out;
        }, selector);
        await context.close();

        expect(found.length, `brand found in ${selector} on ${path}`).toBeGreaterThan(0);
        for (const f of found) {
          expect(f.brandLtr, `"${f.text}": brand letters left-to-right`).toBe(true);
          expect(f.ownDotOk, `"${f.text}": brand's own final dot right after R`).toBe(true);
          if (f.punct) expect(f.punctLeftOfG, `"${f.text}": "${f.punct}" after the brand sits at the RTL line end (left of G)`).toBe(true);
        }
      });
    }
  }
}
