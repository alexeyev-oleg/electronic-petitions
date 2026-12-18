// Stage 7.3b.3c — the numbers of the staff portal are counted again from the demo data, by the rules
// written in the docs, and not by the portal's own code.
//
// The portal counts a queue tile, a filter chip and the rows of a list with one function, so the test
// "tile = chip = rows" (portal-shell.spec.ts) cannot see a wrong rule: if "Closed" took too much or
// too little, all three would agree. Here the expected numbers come from shared/mock/seed.json and
// from the status lists below. The rules (filter -> statuses) are written in
// docs/web/user-guides/portal-overview-phone.md, section "What each filter shows"; the names of the
// statuses are in docs/content/glossary.md (rows 76-93). The lists are spelled out status by status:
// a rule found by "contains" or "starts with" would copy the code. The code has no say here.
//
// The numbers are stated outright too (EXPECTED), so that the test cannot pass on 0 = 0 or on an
// empty seed. If the demo data changes on purpose, change the numbers with it.
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { expect, test } from '@playwright/test';
import { LOCALES, openPortalSection, STAFF_LOCALE_KEY, type Locale } from './helpers';

const STAFF = '/staff';
const ROLES = [
  { role: 'admin', email: 'admin@gesher.mock' },
  { role: 'supervisor', email: 'supervisor@gesher.mock' },
] as const;
test.setTimeout(180_000);

const seed = JSON.parse(readFileSync(resolve(__dirname, '..', '..', '..', 'shared', 'mock', 'seed.json'), 'utf8'));

type Section = 'petitions' | 'complaints' | 'enforcement';
const SEED_KEY: Record<Section, string> = { petitions: 'petitions', complaints: 'complaints', enforcement: 'enforcement' };

// Filter -> statuses. null = every record of the list, in any status ("All").
const RULES: Record<Section, Record<string, string[] | null>> = {
  petitions: {
    all: null,
    draft: ['draft'],
    moderation_review: ['moderation_review'],
    published: ['published'],
    municipal_review: ['municipal_review'],
    implemented: ['implemented'],
    rejected: ['rejected'],
  },
  complaints: {
    all: null,
    triage: ['triage'],
    in_progress: ['in_progress'],
    resolved: ['resolved'],
  },
  enforcement: {
    all: null,
    triage: ['triage'],
    review_required: ['review_required'],
    // Only dispatch_task: with field_in_progress the inspector is already on site (decision of the product owner).
    dispatch_task: ['dispatch_task'],
    // The final statuses, glossary rows 88-93.
    closed: [
      'validated',
      'validated_warning',
      'validated_fine',
      'validated_no_action',
      'invalid',
      'merged',
      'merged_with_existing_case',
    ],
  },
};

// Statuses that no filter but "All" shows (portal-overview-phone.md, "What each filter shows").
const ALL_ONLY: Partial<Record<Section, string[]>> = { enforcement: ['field_in_progress'] };

// The queue tiles of the overview (portal-overview-phone.md, table of tiles): section + filter.
const TILES: { section: Section; filter: string }[] = [
  { section: 'petitions', filter: 'moderation_review' },
  { section: 'petitions', filter: 'draft' },
  { section: 'complaints', filter: 'triage' },
  { section: 'complaints', filter: 'in_progress' },
  { section: 'enforcement', filter: 'triage' },
  { section: 'enforcement', filter: 'dispatch_task' },
  { section: 'enforcement', filter: 'review_required' },
];

// The numbers on the demo data of seed 1.8.3, written out.
const EXPECTED: Record<Section, Record<string, number>> = {
  petitions: { all: 7, draft: 1, moderation_review: 1, published: 2, municipal_review: 1, implemented: 1, rejected: 1 },
  complaints: { all: 3, triage: 1, in_progress: 1, resolved: 1 },
  enforcement: { all: 4, triage: 2, review_required: 1, dispatch_task: 1, closed: 0 },
};

function fromSeed(section: Section, filter: string): number {
  const statuses = RULES[section][filter];
  const rows: { status: string }[] = seed[SEED_KEY[section]];
  return statuses === null ? rows.length : rows.filter((r) => statuses.includes(r.status)).length;
}

test('the rules and the explicit numbers agree on the demo data', () => {
  for (const section of Object.keys(RULES) as Section[]) {
    for (const filter of Object.keys(RULES[section])) {
      expect(fromSeed(section, filter), `${section}/${filter} counted from the seed`).toBe(EXPECTED[section][filter]);
    }
    // Every record is in exactly one filter besides "all", or in a status that only "all" shows:
    // the filters do not overlap and miss none.
    const rows: { status: string }[] = seed[SEED_KEY[section]];
    const parts = Object.keys(RULES[section])
      .filter((f) => f !== 'all')
      .reduce((sum, f) => sum + fromSeed(section, f), 0);
    const allOnly = rows.filter((r) => (ALL_ONLY[section] || []).includes(r.status)).length;
    expect(parts + allOnly, `${section}: the filters together hold every record once`).toBe(fromSeed(section, 'all'));
  }
});

const number = (text: string | null) => Number((text || '').replace(/[^\d]/g, ''));

for (const { role, email } of ROLES) {
  for (const locale of LOCALES) {
    test(`portal numbers = seed counted by the docs (${role}, ${locale})`, async ({ browser }) => {
      const context = await browser.newContext({ viewport: { width: 1440, height: 900 } });
      await context.addInitScript(([key, value]) => localStorage.setItem(key, value), [STAFF_LOCALE_KEY, locale as Locale] as const);
      const page = await context.newPage();
      await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
      await page.fill('#email', email);
      await page.fill('#password', 'staff123');
      await Promise.all([page.waitForURL(/dashboard/), page.click('#login-form button[type=submit]')]);
      await page.waitForLoadState('networkidle');

      // Tiles of the overview.
      const tiles = page.locator('#kpi-panel a.kpi-card');
      await expect(tiles, `${role}: all seven tiles`).toHaveCount(TILES.length);
      for (const tile of TILES) {
        const card = page.locator(`#kpi-panel a.kpi-card[data-tile-module="${tile.section}"][data-tile-filter="${tile.filter}"]`);
        const shown = number(await card.locator('strong').innerText());
        expect(shown, `${role} ${locale}: tile ${tile.section}/${tile.filter}`).toBe(fromSeed(tile.section, tile.filter));
        expect(shown, `${role} ${locale}: tile ${tile.section}/${tile.filter} (explicit number)`).toBe(
          EXPECTED[tile.section][tile.filter],
        );
      }

      // Chips of every list.
      for (const section of Object.keys(RULES) as Section[]) {
        await openPortalSection(page, section);
        const chips = page.locator('#module-filters [data-filter]');
        await expect(chips, `${section}: one chip per filter`).toHaveCount(Object.keys(RULES[section]).length);
        for (const filter of Object.keys(RULES[section])) {
          const shown = number(await page.locator(`#module-filters [data-filter="${filter}"] .filter-chip__count`).innerText());
          expect(shown, `${role} ${locale}: chip ${section}/${filter}`).toBe(fromSeed(section, filter));
          expect(shown, `${role} ${locale}: chip ${section}/${filter} (explicit number)`).toBe(EXPECTED[section][filter]);
        }
      }
      await context.close();
    });
  }
}
