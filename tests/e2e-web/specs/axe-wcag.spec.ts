// 3.5a — axe-core (WCAG 2.x A/AA, 2.2 AA) on what is really rendered: every public page and the
// staff portal views, in all languages the client has, at a phone and a desktop width.
// Rules are not disabled here. A violation is reported with page, language, width, element and
// axe's own message (for color-contrast: both colours and the ratio); see docs/design/style.md.
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';
import { LOCALES, PAGES, openPage, openPortalSection, staffLocaleState } from './helpers';

const TAGS = ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'];
const WIDTHS = [390, 1280] as const;
const STAFF = '/staff';

// The Russian portal views below open in Russian (the portal starts in Hebrew); he/ar: portal-i18n.spec.ts.
test.use({ storageState: staffLocaleState('ru') });

async function violations(page: Page): Promise<string[]> {
  await page.evaluate(() => document.fonts.ready);
  const result = await new AxeBuilder({ page }).withTags(TAGS).analyze();
  return result.violations.flatMap((v) =>
    v.nodes.map((n) => {
      const detail = (n.any[0]?.message || n.all[0]?.message || n.failureSummary || '').split('\n')[0];
      return `${v.id} [${v.impact}] ${n.target.join(' ')} — ${detail}`;
    }),
  );
}

for (const width of WIDTHS) {
  for (const locale of LOCALES) {
    test.describe(`axe public ${locale} ${width}px`, () => {
      for (const path of PAGES) {
        test(path, async ({ browser }) => {
          const { context, page } = await openPage(browser, path, locale, width);
          const found = await violations(page);
          await context.close();
          expect(found, `axe violations on ${path} (${locale}, ${width}px)`).toEqual([]);
        });
      }
    });
  }
}

// Staff portal in Russian; Hebrew and Arabic views are checked in portal-i18n.spec.ts.
async function signIn(page: Page) {
  await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
  await page.fill('#email', 'admin@gesher.mock');
  await page.fill('#password', 'staff123');
  await Promise.all([page.waitForURL(/dashboard/), page.click('button[type=submit]')]);
  await page.waitForLoadState('networkidle');
}

const PORTAL: { name: string; open: (p: Page) => Promise<void> }[] = [
  { name: 'login', open: async () => {} },
  { name: 'overview', open: async () => {} },
  { name: 'queue: initiatives', open: async (p) => openPortalSection(p, 'petitions') },
  { name: 'queue: complaints', open: async (p) => openPortalSection(p, 'complaints') },
  { name: 'queue: enforcement', open: async (p) => openPortalSection(p, 'enforcement') },
  { name: 'admin tables', open: async (p) => openPortalSection(p, 'admin') },
  { name: 'petition card', open: async (p) => void (await p.goto(`${STAFF}/petition.html?id=p2`, { waitUntil: 'networkidle' })) },
  { name: 'complaint card', open: async (p) => void (await p.goto(`${STAFF}/complaint.html?id=c1`, { waitUntil: 'networkidle' })) },
  { name: 'enforcement card', open: async (p) => void (await p.goto(`${STAFF}/enforcement.html?id=e1`, { waitUntil: 'networkidle' })) },
];

for (const width of WIDTHS) {
  test.describe(`axe portal ru ${width}px`, () => {
    for (const view of PORTAL) {
      test(view.name, async ({ browser }) => {
        const context = await browser.newContext({ viewport: { width, height: 900 } });
        const page = await context.newPage();
        if (view.name === 'login') await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
        else {
          await signIn(page);
          await view.open(page);
        }
        await page.waitForLoadState('networkidle');
        await page.waitForTimeout(200);
        const found = await violations(page);
        await context.close();
        expect(found, `axe violations on portal "${view.name}" (ru, ${width}px)`).toEqual([]);
      });
    }
  });
}
