// Stage 2 / T2.3, 7.3b.3c — honest numbers: the statistics on the home page are computed from the
// demo data the site itself serves (mock/seed.json). The definitions are written in
// docs/web/user-guides/public-initiatives.md, section "Numbers on the home page":
//   Initiatives submitted = every initiative except `draft`
//   Under review          = `moderation_review`
//   Implemented           = `implemented`
//   Resident signatures   = sum of signatureCount over `published` + `implemented`
//                           (`municipal_review` is not counted: the current behaviour, see the docs)
// The numbers on the current demo data are stated outright as well (DEMO_NUMBERS), so that the
// test cannot pass on an empty seed.
import { expect, test } from '@playwright/test';
import { LOCALES, openPage } from './helpers';

type Petition = { id: string; status: string; signatureCount?: number };

function expected(petitions: Petition[]) {
  const count = (s: string) => petitions.filter((p) => p.status === s).length;
  return [
    petitions.filter((p) => p.status !== 'draft').length,
    count('moderation_review'),
    count('implemented'),
    petitions
      .filter((p) => p.status === 'published' || p.status === 'implemented')
      .reduce((sum, p) => sum + (Number(p.signatureCount) || 0), 0),
  ];
}

const DEMO_NUMBERS = [6, 1, 1, 704]; // seed 1.8.3: 6 not drafts; p2; p5; 128 + 64 + 512

test('the definitions give the stated numbers on the demo data', async ({ request }) => {
  const seed = await (await request.get('/mock/seed.json')).json();
  expect(expected(seed.petitions as Petition[])).toEqual(DEMO_NUMBERS);
});

for (const locale of LOCALES) {
  test(`home statistics = seed (${locale})`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 1440);
    const seed = await (await page.request.get('/mock/seed.json')).json();
    const want = expected(seed.petitions as Petition[]);
    const cards = await page.$$eval('#stats-panel .stat-card', (els) =>
      els.map((el) => ({
        value: (el.querySelector('strong')?.textContent || '').replace(/[^\d]/g, ''),
        label: (el.querySelector('span')?.textContent || '').trim(),
      })),
    );
    await context.close();
    expect(cards.length, 'four statistic cards').toBe(4);
    for (const c of cards) expect(c.label, 'every number has a label').not.toBe('');
    expect(cards.map((c) => Number(c.value)), `cards ${JSON.stringify(cards)} vs seed ${JSON.stringify(want)}`).toEqual(want);
  });
}

test('seed has no hard-coded stats block', async ({ request }) => {
  const seed = await (await request.get('/mock/seed.json')).json();
  expect(seed.stats, 'seed.stats removed (numbers are computed, not stored)').toBeUndefined();
});
