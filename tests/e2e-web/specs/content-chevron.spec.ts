// 3.5c — menu paths use a chevron that points the way of reading (docs/design/style.md):
// ru/en write " › " (U+203A), he/ar write " ‹ " (U+2039), because bidi does not mirror the
// chevron inside running text and " › " would point backwards in a right-to-left line.
// Every public page in every locale, with all FAQ answers opened.
import { expect, test } from '@playwright/test';
import { visibleText, webExclude } from './content-helpers';
import { LOCALES, PAGES, openPage } from './helpers';

const WRONG: Record<string, string> = { ru: '‹', en: '‹', he: '›', ar: '›' };

for (const locale of LOCALES) {
  test.describe(`path chevron ${locale}`, () => {
    for (const path of PAGES) {
      test(path, async ({ browser }) => {
        test.setTimeout(90_000); // scanning every text node is slow when the machine is busy
        const { context, page } = await openPage(browser, path, locale, 1440);
        // closed <details> have no layout box: open them so the answers are scanned too
        await page.evaluate(() => document.querySelectorAll('details').forEach((d) => (d.open = true)));
        const text = await visibleText(page, webExclude());
        await context.close();
        const wrong = WRONG[locale];
        const hits = text.split('\n').filter((line) => line.includes(wrong));
        expect(hits, `"${wrong}" in a ${locale} text on ${path}`).toEqual([]);
      });
    }
  });
}
