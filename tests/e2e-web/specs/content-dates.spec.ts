// Stage 2 / T2.4 — absolute, locale-formatted dates instead of "N days ago".
// Expected format (lead): Intl.DateTimeFormat(locale, {day:'2-digit', month:'2-digit', year:'numeric'})
// with ru → ru-RU, en → en-GB, he → he-IL, ar → ar-u-nu-latn (Latin digits).
// Direction marks (LRM/RLM/ALM, isolates) are ignored when comparing.
import { expect, test } from '@playwright/test';
import { visibleText, webExclude } from './content-helpers';
import { LOCALES, PAGES, openPage } from './helpers';

const DATE_LOCALE: Record<string, string> = { ru: 'ru-RU', en: 'en-GB', he: 'he-IL', ar: 'ar-u-nu-latn' };
// Relative-date phrases only (a marker next to a number or a time unit): plain words such as
// Hebrew "לפני" ("before") or Russian "назад" ("back") are fine on their own.
const RELATIVE = new RegExp(
  [
    '\\d+\\s*\\p{L}*\\s+назад', '(?:день|неделю|месяц|год|час|минуту|вчера)\\s+назад',
    '\\d+\\s+\\p{L}+\\s+ago\\b', '\\b(?:a|an|one)\\s+\\p{L}+\\s+ago\\b',
    'לפני\\s+(?:\\d|יום|יומיים|שבוע|שבועיים|חודש|חודשיים|שעה|שעתיים|שנה|דקה|כמה)',
    'منذ\\s+(?:\\d|يوم|يومين|أسبوع|أسبوعين|شهر|ساعة|سنة|دقيقة)',
  ].join('|'),
  'iu',
);

const DATE_PAGES = [
  { path: 'initiatives.html', selector: '.initiative-card', dateSel: '.initiative-card__date' },
  { path: 'initiative.html?id=p3', selector: 'main', dateSel: '.initiative-detail__date' },
];

for (const locale of LOCALES) {
  for (const { path, selector, dateSel } of DATE_PAGES) {
    test(`dates on ${path} [${locale}]`, async ({ browser }) => {
      const { context, page } = await openPage(browser, path, locale, 1440);
      const seed = await (await page.request.get('/mock/seed.json')).json();
      const byId: Record<string, string> = Object.fromEntries(seed.petitions.map((p: { id: string; submittedAt: string }) => [p.id, p.submittedAt]));
      const rows = await page.$$eval(
        selector,
        (els, args) => {
          const strip = (s: string) => s.replace(/[‎‏؜⁦-⁩‪-‮]/g, '').trim();
          return els
            .map((el) => {
              const dateEl = el.querySelector(args.dateSel);
              if (!dateEl) return null;
              const link = el.querySelector<HTMLAnchorElement>('a[href*="initiative.html?id="]');
              const id = link ? new URL(link.href).searchParams.get('id') : new URL(location.href).searchParams.get('id');
              const iso = id ? args.byId[id] : undefined;
              const want = iso
                ? strip(new Intl.DateTimeFormat(args.loc, { day: '2-digit', month: '2-digit', year: 'numeric' }).format(new Date(iso)))
                : '(no seed date)';
              return { id, shown: strip(dateEl.textContent || ''), want };
            })
            .filter(Boolean);
        },
        { dateSel, byId, loc: DATE_LOCALE[locale] },
      );
      await context.close();
      expect(rows.length, `dated items on ${path}`).toBeGreaterThan(0);
      for (const r of rows) expect(r!.shown, `petition ${r!.id}`).toBe(r!.want);
    });
  }

  test(`no relative dates on any page [${locale}]`, async ({ browser }) => {
    const found: string[] = [];
    for (const path of PAGES) {
      const { context, page } = await openPage(browser, path, locale, 1440);
      const text = await visibleText(page, webExclude());
      await context.close();
      for (const line of text.split('\n')) if (RELATIVE.test(line)) found.push(`${path}: ${line.slice(0, 80)}`);
    }
    expect(found, `relative dates:\n  ${found.join('\n  ')}`).toEqual([]);
  });
}
