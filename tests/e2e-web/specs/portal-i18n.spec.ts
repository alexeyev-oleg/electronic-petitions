// Stage 6.4 — the staff portal in Hebrew, Arabic, English and Russian.
// lang/dir per role, no foreign script and no jargon in any view, the switcher (no reload, remembered),
// the "Default language" setting (only without a personal choice), axe on Hebrew and Arabic,
// no sideways scroll. Words: docs/content/glossary.md; allowed zones: tests/content/glossary.json.
import AxeBuilder from '@axe-core/playwright';
import { Browser, expect, test, type BrowserContext, type Page } from '@playwright/test';
import { findForeignScript, findJargon, portalExclude, report, visibleText } from './content-helpers';
import { openPortalSection, STAFF_LOCALE_KEY, type Locale } from './helpers';

const STAFF = '/staff';

// Views are walked in one browser each: allow time when the machine is busy.
test.setTimeout(120_000);
const PORTAL_LOCALES = ['he', 'ar', 'en', 'ru'] as const; // switcher order
const DIRS: Record<Locale, 'rtl' | 'ltr'> = { he: 'rtl', ar: 'rtl', en: 'ltr', ru: 'ltr' };
const ROLES = [
  { role: 'moderator', email: 'moderator@gesher.mock' },
  { role: 'supervisor', email: 'supervisor@gesher.mock' },
  { role: 'admin', email: 'admin@gesher.mock' },
] as const;
const TAGS = ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'];

type Session = { context: BrowserContext; page: Page };

/** A fresh browser with the personal language preset (or none), signed in as `email` (null: login page). */
async function open(browser: Browser, locale: Locale | null, email: string | null, width = 1440): Promise<Session> {
  const context = await browser.newContext({ viewport: { width, height: 900 } });
  if (locale) {
    await context.addInitScript(([key, value]) => localStorage.setItem(key, value), [STAFF_LOCALE_KEY, locale] as const);
  }
  const page = await context.newPage();
  await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
  if (email) {
    await page.fill('#email', email);
    await page.fill('#password', 'staff123');
    await Promise.all([page.waitForURL(/dashboard/), page.click('#login-form button[type=submit]')]);
    await page.waitForLoadState('networkidle');
  }
  return { context, page };
}

type View = { name: string; open: (p: Page) => Promise<void> };
const go = (path: string) => async (p: Page) => void (await p.goto(`${STAFF}/${path}`, { waitUntil: 'networkidle' }));
const click = (selector: string) => async (p: Page) => {
  await p.click(selector);
  await p.waitForTimeout(150);
};
const section = (id: string) => async (p: Page) => openPortalSection(p, id);

/** Every page of the portal for the administrator (it sees all modules). */
const ADMIN_VIEWS: View[] = [
  { name: 'overview', open: async () => {} },
  { name: 'initiatives', open: section('petitions') },
  { name: 'complaints', open: section('complaints') },
  { name: 'violations', open: section('enforcement') },
  {
    name: 'administration: staff',
    open: async (p) => {
      await openPortalSection(p, 'admin');
      await p.click('[data-admin-section="staff"]');
    },
  },
  {
    name: 'administration: settings',
    open: async (p) => {
      await openPortalSection(p, 'admin');
      await p.click('[data-admin-section="settings"]');
    },
  },
  {
    name: 'administration: action log',
    open: async (p) => {
      await openPortalSection(p, 'admin');
      await p.click('[data-admin-section="audit"]');
    },
  },
  { name: 'initiative card', open: go('petition.html?id=p2') },
  { name: 'complaint card', open: go('complaint.html?id=c1') },
  { name: 'violation card', open: go('enforcement.html?id=e2') },
  {
    name: 'confirm sheet',
    open: async (p) => {
      await p.goto(`${STAFF}/petition.html?id=p2`, { waitUntil: 'networkidle' });
      await p.click('[data-action="approve"]');
      await p.waitForSelector('#otp-form');
    },
  },
];

async function eachView(session: Session, views: View[], check: (name: string) => Promise<void>) {
  for (const view of views) {
    await view.open(session.page);
    await session.page.waitForLoadState('networkidle');
    await session.page.waitForTimeout(150);
    await check(view.name);
  }
}

// ---------------------------------------------------------------------------------------------
test.describe('language and direction', () => {
  for (const locale of PORTAL_LOCALES) {
    for (const { role, email } of ROLES) {
      test(`${role} · ${locale}: lang, dir, title, switcher shows the language`, async ({ browser }) => {
        const { context, page } = await open(browser, locale, email);
        const state = await page.evaluate(() => ({
          lang: document.documentElement.lang,
          dir: document.documentElement.dir,
          title: document.title,
          selected: (document.querySelector('#locale-select') as HTMLSelectElement | null)?.value,
        }));
        expect(state.lang).toBe(locale);
        expect(state.dir).toBe(DIRS[locale]);
        expect(state.selected).toBe(locale);
        expect(state.title.startsWith('G.E.S.H.E.R. — ')).toBe(true);
        // the sidebar sits on the reading-start side: right in rtl, left in ltr
        const side = await page.evaluate(() => {
          const r = document.querySelector('.sidebar')!.getBoundingClientRect();
          return r.left < window.innerWidth / 2 ? 'left' : 'right';
        });
        expect(side).toBe(DIRS[locale] === 'rtl' ? 'right' : 'left');
        await context.close();
      });
    }
  }

  test('switcher: Hebrew, Arabic, English, Russian in this order, each in its own script, own language named', async ({ browser }) => {
    const { context, page } = await open(browser, 'ru', null);
    const options = await page.$$eval('#locale-select option', (list) =>
      list.map((o) => ({ value: (o as HTMLOptionElement).value, text: o.textContent, lang: o.getAttribute('lang') })),
    );
    expect(options.map((o) => o.value)).toEqual(['he', 'ar', 'en', 'ru']);
    expect(options.map((o) => o.text)).toEqual(['עברית', 'العربية', 'English', 'Русский']);
    expect(options.map((o) => o.lang)).toEqual(['he', 'ar', 'en', 'ru']);
    for (const [locale, name] of [['ru', 'Язык'], ['he', 'שפה'], ['ar', 'اللغة'], ['en', 'Language']] as const) {
      await page.selectOption('#locale-select', locale);
      expect(await page.locator('label[for="locale-select"]').textContent()).toBe(name);
      expect(await page.$eval('#locale-select', (s) => (s as HTMLSelectElement).selectedOptions[0].value)).toBe(locale);
    }
    await context.close();
  });
});

// ---------------------------------------------------------------------------------------------
test.describe('switching', () => {
  test('changes the language at once without reloading and keeps the choice', async ({ browser }) => {
    const { context, page } = await open(browser, null, 'supervisor@gesher.mock');
    await page.evaluate(() => ((window as unknown as { __kept: number }).__kept = 42));
    expect(await page.evaluate(() => document.documentElement.lang)).toBe('he'); // demo default
    await page.click('[data-module="enforcement"]');
    await page.click('.filter-chip:has-text("הכל") >> nth=0');
    await page.selectOption('#locale-select', 'en');
    expect(await page.evaluate(() => (window as unknown as { __kept: number }).__kept)).toBe(42); // no reload
    expect(await page.evaluate(() => [document.documentElement.lang, document.documentElement.dir])).toEqual(['en', 'ltr']);
    expect(await page.locator('#page-title').textContent()).toBe('Violations'); // same module stays open
    expect(await page.locator('.filter-chip.is-active').textContent()).toContain('All');
    expect(await page.evaluate((k) => localStorage.getItem(k), STAFF_LOCALE_KEY)).toBe('en');
    // remembered on the next page and after a reload, and not mixed up with the public site key
    await page.goto(`${STAFF}/enforcement.html?id=e1`, { waitUntil: 'networkidle' });
    expect(await page.evaluate(() => document.documentElement.lang)).toBe('en');
    expect(await page.title()).toBe('G.E.S.H.E.R. — Violation');
    expect(await page.evaluate(() => localStorage.getItem('gesher_public_locale'))).toBeNull();
    await page.reload({ waitUntil: 'networkidle' });
    expect(await page.evaluate(() => document.documentElement.lang)).toBe('en');
    await context.close();
  });

  test('a card keeps what was typed when the language changes', async ({ browser }) => {
    const { context, page } = await open(browser, 'ru', 'moderator@gesher.mock');
    await page.goto(`${STAFF}/petition.html?id=p2`, { waitUntil: 'networkidle' });
    await page.fill('#moderation-note', 'Проверить адрес');
    await page.selectOption('#locale-select', 'ar');
    expect(await page.inputValue('#moderation-note')).toBe('Проверить адрес');
    expect(await page.locator('[data-action="approve"]').textContent()).toBe('نشر');
    await context.close();
  });

  test('the login page has the switcher too', async ({ browser }) => {
    const { context, page } = await open(browser, null, null);
    expect(await page.evaluate(() => document.documentElement.lang)).toBe('he');
    await page.selectOption('#locale-select', 'ar');
    expect(await page.locator('button[type=submit]').textContent()).toBe('تسجيل الدخول');
    await page.fill('#password', 'wrong');
    await page.click('button[type=submit]');
    await expect(page.locator('#login-error')).toHaveText('البريد الإلكتروني أو كلمة المرور غير صحيحة.');
    await page.selectOption('#locale-select', 'ru');
    await expect(page.locator('#login-error')).toHaveText(''); // an error in the old language is not left behind
    await context.close();
  });
});

// ---------------------------------------------------------------------------------------------
test.describe('default language setting', () => {
  async function saveDefault(page: Page, locale: string) {
    await page.click('[data-module="admin"]');
    await page.click('[data-admin-section="settings"]');
    await page.selectOption('#setting-locale', locale);
    await page.click('#settings-form button[type=submit]');
    await page.fill('#otp-input', '123456');
    await page.click('#otp-form button[type=submit]');
    await page.waitForSelector('#settings-message:not(:empty)');
  }

  test('lists the languages in switcher order, says what it is for, starts at Hebrew', async ({ browser }) => {
    const { context, page } = await open(browser, 'en', 'admin@gesher.mock');
    await page.click('[data-module="admin"]');
    await page.click('[data-admin-section="settings"]');
    expect(await page.$$eval('#setting-locale option', (list) => list.map((o) => (o as HTMLOptionElement).value))).toEqual(['he', 'ar', 'en', 'ru']);
    expect(await page.inputValue('#setting-locale')).toBe('he');
    expect(await page.locator('#setting-locale-hint').textContent()).toBe('Language for staff members who have not chosen their own yet.');
    await context.close();
  });

  test('applies without a personal choice, at once and after a reload', async ({ browser }) => {
    const { context, page } = await open(browser, null, 'admin@gesher.mock');
    await saveDefault(page, 'en');
    expect(await page.evaluate(() => document.documentElement.lang)).toBe('en');
    await page.reload({ waitUntil: 'networkidle' });
    expect(await page.evaluate(() => document.documentElement.lang)).toBe('en');
    // and for the login page of a colleague in the same browser
    await page.evaluate(() => localStorage.removeItem('gesher_staff_session'));
    await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
    expect(await page.evaluate(() => document.documentElement.lang)).toBe('en');
    await context.close();
  });

  test('does not touch a personal choice', async ({ browser }) => {
    const { context, page } = await open(browser, 'ru', 'admin@gesher.mock');
    await saveDefault(page, 'ar');
    expect(await page.evaluate(() => document.documentElement.lang)).toBe('ru');
    await page.reload({ waitUntil: 'networkidle' });
    expect(await page.evaluate(() => document.documentElement.lang)).toBe('ru');
    expect(await page.evaluate((k) => localStorage.getItem(k), STAFF_LOCALE_KEY)).toBe('ru');
    await context.close();
  });

  test('statuses follow the interface language, not the setting', async ({ browser }) => {
    const { context, page } = await open(browser, 'ru', 'admin@gesher.mock');
    await saveDefault(page, 'he');
    await page.click('[data-module="admin"]');
    await page.click('[data-module="petitions"]');
    await expect(page.locator('#module-table .chip').first()).toBeVisible();
    const chips = await page.$$eval('#module-table .chip', (list) => list.map((c) => c.textContent?.trim()));
    expect(chips).toContain('Опубликовано');
    expect(chips).not.toContain('פורסם');
    await context.close();
  });
});

// ---------------------------------------------------------------------------------------------
test.describe('jargon scanner: Hebrew root מוק', () => {
  test('mock-up jargon is still caught, the service-centre staff word is not', () => {
    expect(findJargon('מוקאפ של המסך', 'he').map((h) => h.term)).toContain('מוק');
    expect(findJargon('גרסת מוק', 'he').map((h) => h.term)).toContain('מוק');
    expect(findJargon('מוקדן/ית', 'he')).toEqual([]);
    expect(findJargon('הערת המוקדן/ית', 'he')).toEqual([]);
    expect(findJargon('מוקד 106, מוקדנית', 'he')).toEqual([]);
  });
});

// ---------------------------------------------------------------------------------------------
test.describe('script and jargon in every view', () => {
  for (const locale of PORTAL_LOCALES) {
    test(`${locale}: no foreign script, no developer words (login + 10 admin views + moderator and supervisor start pages)`, async ({ browser }) => {
      const problems: string[] = [];
      const scan = async (page: Page, name: string) => {
        const text = await visibleText(page, portalExclude());
        const foreign = findForeignScript(text, locale);
        if (foreign.length) problems.push(`${name}: foreign script\n  ${foreign.slice(0, 8).join('\n  ')}`);
        const hits = findJargon(text, locale);
        if (hits.length) problems.push(`${name}: jargon\n${report(hits, 8)}`);
      };

      const login = await open(browser, locale, null);
      await scan(login.page, 'login');
      await login.context.close();

      const admin = await open(browser, locale, 'admin@gesher.mock');
      await eachView(admin, ADMIN_VIEWS, (name) => scan(admin.page, name));
      await admin.context.close();

      for (const { role, email } of ROLES.filter((r) => r.role !== 'admin')) {
        const s = await open(browser, locale, email);
        await scan(s.page, `${role} start page`);
        await s.context.close();
      }
      expect(problems, problems.join('\n')).toEqual([]);
    });
  }

  test('the dictionary has the four languages for every string', async ({ page }) => {
    await page.goto(`${STAFF}/index.html`, { waitUntil: 'networkidle' });
    const src = await (await page.request.get(`${STAFF}/js/i18n.js`)).text();
    for (const locale of ['ru', 'en', 'he', 'ar']) {
      // every entry line has all four keys: count of "ru:" equals count of the others
      const n = (src.match(new RegExp(`\\b${locale}: `, 'g')) || []).length;
      expect(n, `${locale} entries`).toBe((src.match(/\bru: /g) || []).length);
    }
  });
});

// ---------------------------------------------------------------------------------------------
test.describe('axe on Hebrew and Arabic', () => {
  for (const locale of ['he', 'ar'] as const) {
    for (const width of [390, 1280]) {
      test(`${locale} ${width}px: all pages`, async ({ browser }) => {
        const problems: string[] = [];
        const check = async (page: Page, name: string) => {
          await page.evaluate(() => document.fonts.ready);
          const result = await new AxeBuilder({ page }).withTags(TAGS).analyze();
          for (const v of result.violations) {
            for (const n of v.nodes) problems.push(`${name}: ${v.id} [${v.impact}] ${n.target.join(' ')} — ${(n.any[0]?.message || n.failureSummary || '').split('\n')[0]}`);
          }
        };
        const login = await open(browser, locale, null, width);
        await check(login.page, 'login');
        await login.context.close();
        const admin = await open(browser, locale, 'admin@gesher.mock', width);
        await eachView(admin, ADMIN_VIEWS, (name) => check(admin.page, name));
        await admin.context.close();
        expect(problems, problems.join('\n')).toEqual([]);
      });
    }
  }
});

// ---------------------------------------------------------------------------------------------
test.describe('no sideways scroll', () => {
  async function overflowOf(page: Page) {
    return page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
  }
  async function overflows(browser: Browser, locale: Locale, width: number) {
    const out: Record<string, number> = {};
    const login = await open(browser, locale, null, width);
    out.login = await overflowOf(login.page);
    await login.context.close();
    const admin = await open(browser, locale, 'admin@gesher.mock', width);
    await eachView(admin, ADMIN_VIEWS, async (name) => void (out[name] = await overflowOf(admin.page)));
    await admin.context.close();
    return out;
  }

  for (const locale of PORTAL_LOCALES) {
    test(`1440px · ${locale}: none`, async ({ browser }) => {
      const found = await overflows(browser, locale, 1440);
      expect(Object.entries(found).filter(([, v]) => v > 0)).toEqual([]);
    });
  }

  test('390px: Hebrew, Arabic and English are not worse than Russian', async ({ browser }) => {
    const ru = await overflows(browser, 'ru', 390);
    const worse: string[] = [];
    for (const locale of ['he', 'ar', 'en'] as const) {
      const found = await overflows(browser, locale, 390);
      for (const [name, value] of Object.entries(found)) if (value > (ru[name] ?? 0)) worse.push(`${locale} · ${name}: ${value}px (ru: ${ru[name] ?? 0}px)`);
    }
    expect(worse).toEqual([]);
  });
});

// ---------------------------------------------------------------------------------------------
// Queue tiles of the overview: the caption agrees with the number in every language
// ("1 инициатива", "2 инициативы", "5 инициатив"), not only in Russian.
test.describe('plural forms of the overview tiles', () => {
  const KEYS = [
    'kpiPetitionsReview',
    'kpiDrafts',
    'kpiNewComplaints',
    'kpiComplaintsInProgress',
    'kpiNewViolations',
    'kpiAwaitingVisit',
    'kpiAddressCheck',
  ];

  for (const locale of PORTAL_LOCALES) {
    test(`${locale}: every form Intl.PluralRules gives for 0..110 has its own text`, async ({ browser }) => {
      const { context, page } = await open(browser, locale, 'admin@gesher.mock');
      const found = await page.evaluate(
        ([id, keys]) => {
          const intl = { ru: 'ru-RU', en: 'en-GB', he: 'he-IL', ar: 'ar-u-nu-latn' }[id as string]!;
          const rules = new Intl.PluralRules(intl);
          const categories = new Set<string>();
          for (let n = 0; n <= 110; n += 1) categories.add(rules.select(n));
          const forms = Object.fromEntries((keys as string[]).map((k) => [k, (window as any).GesherI18n.pluralForms(k, id)]));
          return { categories: [...categories].sort(), forms };
        },
        [locale, KEYS] as const,
      );
      expect(found.categories.length).toBeGreaterThan(1);
      const missing: string[] = [];
      for (const key of KEYS) {
        const forms = found.forms[key] as Record<string, string> | null;
        if (!forms) {
          missing.push(`${key}: no forms`);
          continue;
        }
        for (const category of found.categories) {
          if (!forms[category]?.trim()) missing.push(`${key}: no "${category}"`);
        }
      }
      expect(missing).toEqual([]);
      await context.close();
    });
  }

  test('ru: the caption follows the number (1, 2, 5, 11, 21, 22, 25, 101)', async ({ browser }) => {
    const { context, page } = await open(browser, 'ru', 'admin@gesher.mock');
    const texts = await page.evaluate(() => {
      const out: Record<number, string> = {};
      for (const n of [0, 1, 2, 4, 5, 11, 12, 21, 22, 25, 101]) out[n] = (window as any).tPlural('kpiPetitionsReview', n);
      return out;
    });
    expect(texts).toEqual({
      0: 'Инициатив на проверке',
      1: 'Инициатива на проверке',
      2: 'Инициативы на проверке',
      4: 'Инициативы на проверке',
      5: 'Инициатив на проверке',
      11: 'Инициатив на проверке',
      12: 'Инициатив на проверке',
      21: 'Инициатива на проверке',
      22: 'Инициативы на проверке',
      25: 'Инициатив на проверке',
      101: 'Инициатива на проверке',
    });
    await context.close();
  });

  for (const locale of PORTAL_LOCALES) {
    test(`${locale}: each drawn tile shows the caption of its own number, the link name is "number caption"`, async ({ browser }) => {
      for (const email of ['admin@gesher.mock', 'moderator@gesher.mock', 'supervisor@gesher.mock']) {
        const { context, page } = await open(browser, locale, email);
        const wrong = await page.evaluate(([id, keys]) => {
          const intl = { ru: 'ru-RU', en: 'en-GB', he: 'he-IL', ar: 'ar-u-nu-latn' }[id as string]!;
          const rules = new Intl.PluralRules(intl);
          const api = (window as any).GesherI18n;
          const bad: string[] = [];
          const tiles = [...document.querySelectorAll<HTMLAnchorElement>('#kpi-panel a.kpi-card')];
          for (const tile of tiles) {
            const raw = tile.querySelector('strong')!.textContent!.trim();
            const number = Number(raw.replace(/\D/g, ''));
            const caption = tile.querySelector('span')!.textContent!.replace(/ /g, ' ').trim();
            const expected = (keys as string[]).map((k) => api.pluralForms(k, id)[rules.select(number)]);
            if (!expected.includes(caption)) bad.push(`${raw} ${caption}`);
            // The name read aloud is the content of the link: the number first, then its caption.
            const name = tile.textContent!.replace(/ /g, ' ').replace(/\s+/g, ' ').trim();
            if (!name.startsWith(raw) || !name.includes(caption)) bad.push(`name "${name}"`);
          }
          return { bad, count: tiles.length };
        }, [locale, KEYS] as const);
        expect(wrong.count, email).toBeGreaterThan(0);
        expect(wrong.bad, `${locale} ${email}`).toEqual([]);
        await context.close();
      }
    });
  }
});
