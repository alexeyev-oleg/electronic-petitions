// 3.3a — design tokens are wired into both web clients without changing how they look:
// Rubik woff2 files resolve (no 404), design-tokens.css variables exist, status-map.js works.
import { expect, test } from '@playwright/test';

const WEIGHTS = [400, 500, 600, 700];
const CLIENTS = [
  { name: 'public site', path: '/index.html' },
  { name: 'staff portal', path: '/staff/index.html' },
];

for (const client of CLIENTS) {
  test.describe(client.name, () => {
    test('Rubik 400/500/600/700 load, no failed font requests', async ({ page }) => {
      const bad: string[] = [];
      page.on('response', (r) => {
        if (/\/fonts\//.test(r.url()) && r.status() >= 400) bad.push(`${r.status()} ${r.url()}`);
      });
      page.on('requestfailed', (r) => {
        if (/\/fonts\//.test(r.url())) bad.push(`failed ${r.url()}`);
      });
      await page.goto(client.path, { waitUntil: 'networkidle' });

      const loaded = await page.evaluate(async (weights) => {
        const out: Record<string, number> = {};
        for (const w of weights) out[w] = (await document.fonts.load(`${w} 16px Rubik`)).length;
        return out;
      }, WEIGHTS);
      for (const w of WEIGHTS) expect(loaded[w], `Rubik ${w} face loaded`).toBe(1);

      const ok = await page.evaluate(() => document.fonts.check('600 16px Rubik'));
      expect(ok, 'document.fonts.check(Rubik 600)').toBe(true);
      expect(bad, 'font requests that failed').toEqual([]);
    });

    test('design-tokens.css variables are present', async ({ page }) => {
      await page.goto(client.path, { waitUntil: 'networkidle' });
      const v = await page.evaluate(() => {
        const cs = getComputedStyle(document.documentElement);
        return {
          font: cs.getPropertyValue('--g-font-sans'),
          text: cs.getPropertyValue('--g-color-text').trim(),
          action: cs.getPropertyValue('--g-color-action').trim(),
          danger: cs.getPropertyValue('--g-status-danger-fg').trim(),
          legacy: cs.getPropertyValue('--color-terracotta').trim(),
        };
      });
      expect(v.font).toContain('Rubik');
      expect(v.text).toBe('#2b2b2b');
      expect(v.action).toBe('#ae5834');
      expect(v.danger).toBe('#a3261d');
      expect(v.legacy, 'legacy tokens.css is gone: --color-terracotta is undefined').toBe('');
    });

    test('status-map.js: exact key, trim, case, unknown -> neutral', async ({ page }) => {
      await page.goto(client.path, { waitUntil: 'networkidle' });
      const m = await page.evaluate(() => {
        const warn = console.warn;
        console.warn = () => {};
        const r = {
          published: gesherStatusMeaning('published'),
          padded: gesherStatusMeaning(' PUBLISHED '),
          noAction: gesherStatusMeaning('validated_no_action'),
          rejected: gesherStatusMeaning('rejected'),
          unknown: gesherStatusMeaning('no_such_status'),
          empty: gesherStatusMeaning(''),
        };
        console.warn = warn;
        return r;
      });
      expect(m).toEqual({
        published: 'active',
        padded: 'active',
        noAction: 'neutral',
        rejected: 'danger',
        unknown: 'neutral',
        empty: 'neutral',
      });
    });
  });
}
