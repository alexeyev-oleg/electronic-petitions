// Shared scan: every visible text node against its computed backdrop (WCAG AA).
// 4.5:1 for normal text, 3:1 for large text (>= 24px, or >= 18.66px and bold).
import type { Page } from '@playwright/test';

export async function textContrastProblems(page: Page): Promise<string[]> {
  await page.evaluate(() => document.fonts.ready);
  return page.evaluate(() => {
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
}

/** Visible text elements whose font-weight is not one of the allowed ones (wordmark excluded). */
export async function oddFontWeights(page: Page, allowed = [400, 500, 600]): Promise<string[]> {
  await page.evaluate(() => document.fonts.ready);
  return page.evaluate((ok) => {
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
      if (!ok.includes(weight)) odd.push(`${el.tagName.toLowerCase()}.${String(el.className).split(' ')[0]} = ${weight}`);
    }
    return odd;
  }, allowed);
}
