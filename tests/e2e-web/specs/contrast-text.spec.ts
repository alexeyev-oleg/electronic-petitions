// 3.3b — every visible text on the public site meets WCAG AA from computed styles:
// 4.5:1 for normal text, 3:1 for large text (>= 24px, or >= 18.66px and bold).
import { expect, test } from '@playwright/test';
import { LOCALES, PAGES, openPage } from './helpers';
import { textContrastProblems } from './contrast-scan';

for (const locale of LOCALES) {
  test.describe(`text contrast ${locale}`, () => {
    for (const path of PAGES) {
      test(path, async ({ browser }) => {
        const { context, page } = await openPage(browser, path, locale, 1440);
        await page.evaluate(() => document.fonts.ready);
        const bad = await textContrastProblems(page);
        await context.close();
        expect(bad, 'texts below AA contrast').toEqual([]);
      });
    }
  });
}
