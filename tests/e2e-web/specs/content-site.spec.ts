// Stage 2 — public site behaviour introduced with honest demo content:
//  - #demo-notice: above the header on every page, links to demo-sync.html; one thin line on desktop,
//    on a phone the text may wrap onto two lines (3.5c) but is never cut off and the link stays
//    on one line with the last word;
//  - rejected petition (p6): no sharing, one app plate without the "sign" wording, the response block shows
//    the rejection reason, the last tracking step is not green;
//  - implemented petition (p5): sharing available, one app plate without the "sign" wording;
//  - store buttons are disabled stubs: aria-disabled, no href, not reachable with Tab.
// Horizontal overflow with the notice is covered by overflow.spec.ts (all widths).
import { expect, test } from '@playwright/test';
import { LOCALES, PAGES, openPage } from './helpers';

const PLATE_FOLLOW: Record<string, string> = {
  ru: 'Следить за инициативами и подавать свои можно в приложении',
  en: 'You can follow initiatives and submit your own in the app',
  he: 'אפשר לעקוב אחר יוזמות ולהגיש יוזמות משלך באפליקציה',
  ar: 'يمكن متابعة المبادرات وتقديم مبادراتك في التطبيق',
};

const NOTICE_HEIGHT = 33;
const NOTICE_MAX_HEIGHT = 52; // two lines of body-small text plus padding

for (const locale of LOCALES) {
  test(`demo notice on every page [${locale}]`, async ({ browser }) => {
    test.setTimeout(120_000); // 10 pages × 2 widths in one test
    const problems: string[] = [];
    for (const path of PAGES) {
      for (const width of [390, 1440]) {
        const { context, page } = await openPage(browser, path, locale, width);
        const n = await page.evaluate(() => {
          const el = document.getElementById('demo-notice');
          if (!el) return null;
          const r = el.getBoundingClientRect();
          const text = el.querySelector('.demo-notice__text');
          const link = el.querySelector<HTMLAnchorElement>('a');
          const rects = [text, link].filter(Boolean).map((x) => x!.getBoundingClientRect());
          const header = document.getElementById('site-header');
          return {
            height: Math.round(r.height),
            visible: r.width > 0 && r.height > 0,
            oneLine: rects.length === 2 && Math.max(...rects.map((x) => x.top)) < Math.min(...rects.map((x) => x.bottom)) && rects.every((x) => x.height < 30),
            // no truncation: no ellipsis, and the last word + link stay together on one line, inside the viewport
            noEllipsis: !!text && getComputedStyle(text).textOverflow !== 'ellipsis',
            tailOneLine: (el.querySelector('.demo-notice__tail')?.getBoundingClientRect().height ?? 99) < 30,
            linkInside: !!link && link.getBoundingClientRect().left >= 0 && link.getBoundingClientRect().right <= document.documentElement.clientWidth,
            href: link?.getAttribute('href') || '',
            beforeHeader: !!header && !header.contains(el) && !!(el.compareDocumentPosition(header) & Node.DOCUMENT_POSITION_FOLLOWING),
            top: Math.round(r.top),
          };
        });
        await context.close();
        const where = `${path} @${width}`;
        if (!n) { problems.push(`${where}: no #demo-notice`); continue; }
        if (!n.visible) problems.push(`${where}: notice not visible`);
        if (width >= 1440) {
          if (Math.abs(n.height - NOTICE_HEIGHT) > 1) problems.push(`${where}: height ${n.height}px, expected ${NOTICE_HEIGHT}`);
          if (!n.oneLine) problems.push(`${where}: text and link not on one line`);
        } else if (n.height < NOTICE_HEIGHT - 1 || n.height > NOTICE_MAX_HEIGHT) {
          problems.push(`${where}: height ${n.height}px, expected ${NOTICE_HEIGHT}..${NOTICE_MAX_HEIGHT} (one or two lines)`);
        }
        if (!n.noEllipsis) problems.push(`${where}: text is truncated with an ellipsis`);
        if (!n.tailOneLine) problems.push(`${where}: last word and link split across lines`);
        if (!n.linkInside) problems.push(`${where}: link outside the viewport`);
        if (!n.href.includes('demo-sync.html')) problems.push(`${where}: link → "${n.href}"`);
        if (!n.beforeHeader) problems.push(`${where}: notice is not above/outside the header`);
        if (n.top !== 0) problems.push(`${where}: notice top ${n.top}px, expected at the very top`);
      }
    }
    expect(problems, problems.join('\n')).toEqual([]);
  });

  test(`rejected petition p6 [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'initiative.html?id=p6', locale, 1440);
    const seed = await (await page.request.get('/mock/seed.json')).json();
    const p6 = seed.petitions.find((p: { id: string }) => p.id === 'p6');
    const reason = p6?.rejectionReason?.[locale] ?? '';
    const s = await page.evaluate(() => {
      const dot = Array.from(document.querySelectorAll('.stepper__item')).pop()?.querySelector('.stepper__dot');
      return {
        share: !!document.querySelector('.share-actions, #copy-initiative-link'),
        plate: document.querySelector('[data-testid="app-cta"] p')?.textContent?.trim() || '',
        response: document.querySelector('.detail-panel--highlight')?.textContent?.replace(/\s+/g, ' ').trim() || '',
        lastDot: dot ? getComputedStyle(dot).backgroundColor : '',
        lastClass: Array.from(document.querySelectorAll('.stepper__item')).pop()?.className || '',
      };
    });
    await context.close();
    expect(p6?.status, 'p6 is rejected in seed').toBe('rejected');
    expect(s.share, 'no sharing on a rejected petition').toBe(false);
    expect(s.plate, 'one app plate with the "follow" wording').toBe(PLATE_FOLLOW[locale]);
    expect(reason, 'seed has a rejection reason in this language').not.toBe('');
    expect(s.response, 'response block shows the rejection reason').toContain(reason.replace(/\s+/g, ' ').trim());
    const [r, g, b] = (s.lastDot.match(/\d+/g) || ['0', '0', '0']).map(Number);
    expect(g > r + 40 && g > b + 20, `last step not green (${s.lastDot}, ${s.lastClass})`).toBe(false);
  });

  test(`implemented petition p5 [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'initiative.html?id=p5', locale, 1440);
    const s = await page.evaluate(() => ({
      share: !!document.querySelector('.share-actions'),
      plate: document.querySelector('[data-testid="app-cta"] p')?.textContent?.trim() || '',
    }));
    await context.close();
    expect(s.share, 'sharing available').toBe(true);
    expect(s.plate, 'the "follow" wording on an implemented petition').toBe(PLATE_FOLLOW[locale]);
  });
}

for (const path of ['download.html', 'initiative.html?id=p3']) {
  test(`store buttons are disabled stubs on ${path}`, async ({ browser }) => {
    const { context, page } = await openPage(browser, path, 'ru', 1440);
    const stubs = await page.$$eval('.store-btn.is-disabled, [aria-disabled="true"]', (els) =>
      els.map((el) => ({
        text: (el.textContent || '').trim(),
        ariaDisabled: el.getAttribute('aria-disabled'),
        href: el.getAttribute('href'),
        tabIndex: (el as HTMLElement).tabIndex,
      })),
    );
    // Walk the whole Tab order and make sure no stub ever receives focus.
    const focused: string[] = [];
    for (let i = 0; i < 80; i++) {
      await page.keyboard.press('Tab');
      const f = await page.evaluate(() => {
        const a = document.activeElement as HTMLElement | null;
        return a && a !== document.body ? (a.getAttribute('aria-disabled') === 'true' ? `STUB:${a.textContent?.trim()}` : '') : 'END';
      });
      if (f === 'END') break;
      if (f) focused.push(f);
    }
    await context.close();
    expect(stubs.length, 'store stubs present').toBeGreaterThan(0);
    for (const s of stubs) {
      expect(s.ariaDisabled, `"${s.text}" aria-disabled`).toBe('true');
      expect(s.href, `"${s.text}" has no href`).toBeNull();
      expect(s.tabIndex, `"${s.text}" not focusable`).toBeLessThan(0);
    }
    expect(focused, 'stubs never reached with Tab').toEqual([]);
  });
}
