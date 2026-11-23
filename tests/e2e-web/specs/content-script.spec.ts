// Stage 2 / T2.2 — main content is written in the page's language:
// he/ar/en pages contain no Cyrillic; ru pages contain no Hebrew/Arabic script.
// Allowed: glossary.scriptCheck.allowProperNouns (language names in their own script).
import { expect, test } from '@playwright/test';
import { findForeignScript, visibleText, webExclude } from './content-helpers';
import { LOCALES, PAGES, openPage } from './helpers';

for (const locale of LOCALES) {
  test.describe(`script ${locale}`, () => {
    for (const path of PAGES) {
      test(`${path}`, async ({ browser }) => {
        const { context, page } = await openPage(browser, path, locale, 1440);
        const text = await visibleText(page, webExclude());
        await context.close();
        const foreign = findForeignScript(text, locale);
        expect(foreign, `${foreign.length} foreign-script fragment(s) on ${path} [${locale}]:\n  ${foreign.slice(0, 15).join('\n  ')}`).toEqual([]);
      });
    }
  });
}
