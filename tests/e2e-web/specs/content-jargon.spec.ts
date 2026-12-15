// Stage 2 / T2.1 — no developer jargon in user-visible text.
// Public site: every page × every locale. Staff portal: login page, every module for
// every staff role, one detail page per entity. Terms and allowed zones: tests/content/glossary.json.
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { Browser, expect, test } from '@playwright/test';
import { findJargon, portalExclude, report, visibleText, webExclude } from './content-helpers';
import { LOCALES, PAGES, openPage, staffLocaleState } from './helpers';


for (const locale of LOCALES) {
  test.describe(`jargon public ${locale}`, () => {
    for (const path of PAGES) {
      test(`${path}`, async ({ browser }) => {
        const { context, page } = await openPage(browser, path, locale, 1440);
        const text = await visibleText(page, webExclude());
        await context.close();
        const hits = findJargon(text, locale);
        expect(hits, `${hits.length} jargon hit(s) on ${path} [${locale}]:\n${report(hits)}`).toEqual([]);
      });
    }
  });
}

type StaffUser = { email: string; role: string };

// The staff portal part below is the Russian check (the portal starts in Hebrew): open it in Russian.
test.use({ storageState: staffLocaleState('ru') });

// Roles are read at collection time so each role is its own test (same tree the site is built from).
const SEED_STAFF: StaffUser[] = JSON.parse(
  readFileSync(resolve(process.env.SITE_SRC || resolve(__dirname, '..', '..', '..'), 'apps/admin_web/mock/seed.json'), 'utf8'),
).staffUsers.map((u: StaffUser) => ({ email: u.email, role: u.role }));

async function staffUsers(browser: Browser): Promise<StaffUser[]> {
  const context = await browser.newContext();
  const page = await context.newPage();
  const res = await page.request.get('/staff/mock/seed.json');
  const seed = await res.json();
  await context.close();
  return (seed.staffUsers || []).map((u: StaffUser) => ({ email: u.email, role: u.role }));
}

async function portalSession(browser: Browser, email: string) {
  const context = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  const page = await context.newPage();
  await page.goto('/staff/index.html', { waitUntil: 'networkidle' });
  await page.fill('#email', email);
  await page.fill('#password', 'staff123');
  await page.click('#login-form button[type=submit]');
  // Some builds ask for an OTP after the password.
  const otp = page.locator('#otp-input');
  await Promise.race([page.waitForURL(/dashboard/, { timeout: 10_000 }), otp.waitFor({ timeout: 10_000 })]).catch(() => {});
  if (await otp.isVisible().catch(() => false)) {
    await otp.fill('123456');
    await page.locator('#otp-form button[type=submit]').click();
  }
  await page.waitForURL(/dashboard/);
  await page.waitForLoadState('networkidle');
  return { context, page };
}


test.describe('jargon portal', () => {
  test('login page', async ({ browser }) => {
    const context = await browser.newContext({ viewport: { width: 1440, height: 900 } });
    const page = await context.newPage();
    await page.goto('/staff/index.html', { waitUntil: 'networkidle' });
    const hits = findJargon(await visibleText(page, portalExclude()), 'ru');
    await context.close();
    expect(hits, `portal login:\n${report(hits)}`).toEqual([]);
  });

  for (const user of SEED_STAFF) {
    test(`every module, role ${user.role}`, async ({ browser }) => {
      test.setTimeout(90_000);
      const problems: string[] = [];
      const { context, page } = await portalSession(browser, user.email);
      const modules = await page.$$eval('[data-module]', (els) => els.map((e) => (e as HTMLElement).dataset.module!));
      expect(modules.length, 'role sees at least one module').toBeGreaterThan(0);
      for (const id of modules) {
        await page.click(`[data-module="${id}"]`);
        await page.locator(`[data-module="${id}"][aria-current="page"]`).waitFor();
        const hits = findJargon(await visibleText(page, portalExclude()), 'ru');
        if (hits.length) problems.push(`${user.role} › ${id}:\n${report(hits)}`);
      }
      await context.close();
      expect(problems, problems.join('\n')).toEqual([]);
    });
  }

  for (const detail of ['petition.html?id=p2', 'complaint.html?id=c1', 'enforcement.html?id=e4']) {
    test(`detail ${detail} (admin)`, async ({ browser }) => {
      const users = await staffUsers(browser);
      const admin = users.find((u) => u.role === 'admin') || users[0];
      const { context, page } = await portalSession(browser, admin.email);
      await page.goto(`/staff/${detail}`, { waitUntil: 'networkidle' });
      expect(page.url(), 'detail page opened (not redirected)').toContain(detail.split('?')[0]);
      const hits = findJargon(await visibleText(page, portalExclude()), 'ru');
      await context.close();
      expect(hits, `${detail}:\n${report(hits)}`).toEqual([]);
    });
  }
});
