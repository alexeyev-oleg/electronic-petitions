// Stage 5.4 — accessibility of the public site and its statement (IS 5568 = WCAG 2.0 AA with Israeli changes):
//  - "Skip to main content" is the first focusable element on every page, shows on focus at the start edge
//    (logical offset) and moves focus into <main id="main-content">;
//  - the footer of every page links to the statement; the statement page: headings, sections, a prominent
//    "to be confirmed" notice, meta, sitemap; no skipped heading levels anywhere;
//  - accessible names: feed and list links are named by the initiative title, impact tiles read as one phrase;
//  - page zoom to 200% (a 640 px viewport) and enlarged text lose nothing and never scroll sideways;
//  - axe, contrast and overflow of the statement page at 1440, 1024, 390, 320.
import AxeBuilder from '@axe-core/playwright';
import { expect, test } from '@playwright/test';
import { textContrastProblems } from './contrast-scan';
import { LOCALES, PAGES, RTL_LOCALES, measureOverflow, openPage, settled, type Locale } from './helpers';

const SKIP: Record<Locale, string> = {
  ru: 'Перейти к содержимому',
  en: 'Skip to main content',
  he: 'דלג לתוכן הראשי',
  ar: 'انتقل إلى المحتوى الرئيسي',
};
const TITLE: Record<Locale, string> = {
  ru: 'Заявление о доступности',
  en: 'Accessibility statement',
  he: 'הצהרת נגישות',
  ar: 'بيان إمكانية الوصول',
};
const SECTIONS: Record<Locale, string[]> = {
  ru: ['Что сделано на сайте', 'Как проверяли', 'Известные ограничения', 'Как сообщить о проблеме или попросить помощь', 'Координатор доступности', 'Дата обновления заявления'],
  en: ['What is done on the site', 'How it was checked', 'Known limitations', 'How to report a problem or ask for help', 'Accessibility coordinator', 'Date of this statement'],
  he: ['מה נעשה באתר', 'איך בדקנו', 'מגבלות ידועות', 'דיווח על בעיית נגישות וקבלת עזרה', 'רכז נגישות', 'תאריך עדכון ההצהרה'],
  ar: ['ما أُنجز في الموقع', 'كيف جرى الفحص', 'قيود معروفة', 'الإبلاغ عن مشكلة وطلب المساعدة', 'منسّق إمكانية الوصول', 'تاريخ تحديث البيان'],
};

for (const locale of LOCALES) {
  const rtl = (RTL_LOCALES as readonly string[]).includes(locale);

  test(`skip link: first on Tab, shown at the start edge, focus moves into main, all pages [${locale}]`, async ({ browser }) => {
    test.setTimeout(300_000);
    const problems: string[] = [];
    for (const path of PAGES) {
      const { context, page } = await openPage(browser, path, locale, 1280);
      await page.waitForSelector('#skip-link');
      await page.keyboard.press('Tab');
      await expect(page.locator('#skip-link')).toBeFocused();
      await settled(page); // the link slides in
      const f = await page.evaluate(() => {
        const a = document.activeElement as HTMLElement;
        const r = a.getBoundingClientRect();
        const hit = document.elementFromPoint((r.left + r.right) / 2, (r.top + r.bottom) / 2);
        return { covered: !(hit === a || a.contains(hit)), id: a.id, text: (a.textContent || '').trim(), top: r.top, left: r.left, right: r.right, vw: document.documentElement.clientWidth, dir: document.documentElement.dir };
      });
      if (f.id !== 'skip-link') problems.push(`${path}: first Tab went to "${f.id}"`);
      if (f.covered) problems.push(`${path}: the focused link is covered by another element`);
      if (f.text !== SKIP[locale]) problems.push(`${path}: text "${f.text}"`);
      if (!(f.top >= 0 && f.left >= 0 && f.right <= f.vw)) problems.push(`${path}: not visible on focus (${f.top}, ${f.left}, ${f.right})`);
      if (rtl ? f.vw - f.right > 40 : f.left > 40) problems.push(`${path}: not at the start edge`);
      await page.keyboard.press('Enter');
      const after = await page.evaluate(() => ({ id: document.activeElement?.id, tag: document.activeElement?.tagName, hash: location.hash }));
      if (after.id !== 'main-content' || after.tag !== 'MAIN') problems.push(`${path}: after Enter focus is on ${after.tag}#${after.id}`);
      await context.close();
    }
    expect(problems, problems.join('\n')).toEqual([]);
  });

  test(`skip link is hidden until focused [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 1280);
    const top = await page.evaluate(() => document.getElementById('skip-link')!.getBoundingClientRect().bottom);
    await context.close();
    expect(top, 'off-screen when not focused').toBeLessThanOrEqual(0);
  });

  test(`footer links to the statement on every page [${locale}]`, async ({ browser }) => {
    test.setTimeout(240_000);
    const problems: string[] = [];
    for (const path of PAGES) {
      const { context, page } = await openPage(browser, path, locale, 1440);
      const link = await page.evaluate(() => {
        const a = Array.from(document.querySelectorAll<HTMLAnchorElement>('#site-footer a')).find((x) => /accessibility\.html$/.test(x.getAttribute('href') || ''));
        return a ? { text: (a.textContent || '').trim(), inLegal: a.closest('div')!.querySelector('h3')!.textContent!.trim() } : null;
      });
      await context.close();
      if (!link) problems.push(`${path}: no link`);
      else if (link.text !== TITLE[locale]) problems.push(`${path}: link text "${link.text}"`);
    }
    expect(problems, problems.join('\n')).toEqual([]);
  });

  test(`statement page: headings, sections, notice, meta [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'accessibility.html', locale, 1440);
    await page.waitForSelector('main h1');
    const r = await page.evaluate(() => {
      const probe = document.createElement('i');
      probe.style.color = 'var(--g-status-review-bg)';
      document.body.append(probe);
      const reviewBg = getComputedStyle(probe).color;
      probe.remove();
      const notice = document.querySelector<HTMLElement>('[data-testid="pending-notice"]')!;
      const levels = Array.from(document.querySelectorAll('main h1, main h2, main h3, main h4')).map((h) => h.tagName);
      return {
        h1: Array.from(document.querySelectorAll('main h1')).map((h) => h.textContent!.trim()),
        h2: Array.from(document.querySelectorAll('main h2')).map((h) => h.textContent!.trim()),
        levels,
        noticeBg: getComputedStyle(notice).backgroundColor,
        reviewBg,
        noticeVisible: notice.getBoundingClientRect().height > 20,
        chips: Array.from(document.querySelectorAll('.statement-fields .chip--review')).map((c) => c.textContent!.trim()),
        chipFont: parseFloat(getComputedStyle(document.querySelector('.statement-fields .chip')!).fontSize),
        screenReaderLimit: Array.from(document.querySelectorAll('main li')).some((li) => /screen reader|экранн|קורא מסך|قارئ/i.test(li.textContent || '')),
        title: document.title,
        desc: document.querySelector('meta[name="description"]')?.getAttribute('content') || '',
        canonical: document.querySelector('link[rel="canonical"]')?.getAttribute('href') || '',
        date: (document.querySelector('.initiative-detail__date, main .num-ltr')?.textContent || '').trim(),
        forms: document.querySelectorAll('main form, main input').length,
      };
    });
    await context.close();
    expect(r.h1).toEqual([TITLE[locale]]);
    expect(r.h2).toEqual(SECTIONS[locale]);
    expect(r.levels.filter((l) => l === 'H3' || l === 'H4'), 'no skipped levels').toEqual([]);
    expect(r.noticeBg, 'warning colour from the tokens').toBe(r.reviewBg);
    expect(r.noticeVisible).toBe(true);
    expect(r.chips.length, 'five open fields: 2 + 3').toBe(5);
    expect(r.chipFont, 'not small grey text').toBeGreaterThanOrEqual(13);
    expect(r.screenReaderLimit, 'the missing screen-reader check is stated').toBe(true);
    expect(r.title).toContain(TITLE[locale]);
    expect(r.desc.length).toBeGreaterThan(20);
    expect(r.canonical).toContain('accessibility.html');
    expect(r.date).toMatch(/14[./]12[./]2026/);
    expect(r.forms, 'the page promises no working form').toBe(0);
  });

  test(`headings: one h1, no skipped levels on every page [${locale}]`, async ({ browser }) => {
    test.setTimeout(240_000);
    const problems: string[] = [];
    for (const path of PAGES) {
      const { context, page } = await openPage(browser, path, locale, 1440);
      const levels = await page.evaluate(() => Array.from(document.querySelectorAll('h1, h2, h3, h4, h5, h6')).map((h) => Number(h.tagName[1])));
      await context.close();
      if (levels.filter((l) => l === 1).length !== 1) problems.push(`${path}: ${levels.filter((l) => l === 1).length} h1`);
      let prev = 0;
      for (const l of levels) {
        if (l > prev + 1) problems.push(`${path}: h${prev} then h${l}`);
        prev = l;
      }
    }
    expect(problems, problems.join('\n')).toEqual([]);
  });

  test(`zoom 200% and enlarged text lose nothing, no sideways scroll [${locale}]`, async ({ browser }) => {
    test.setTimeout(300_000);
    const problems: string[] = [];
    for (const path of PAGES) {
      const { context, page } = await openPage(browser, path, locale, 640, 450); // 1280 px window at 200%
      const zoom = await measureOverflow(page);
      if (zoom.overflow) problems.push(`${path} @640: ${zoom.worst}`);
      await page.evaluate(() => {
        document.documentElement.style.fontSize = '200%';
      });
      const text = await measureOverflow(page);
      if (text.overflow) problems.push(`${path} text 200%: ${text.worst}`);
      await context.close();
    }
    expect(problems, problems.join('\n')).toEqual([]);
  });

  test(`statement page: axe, contrast, overflow at 1440, 1024, 390, 320 [${locale}]`, async ({ browser }) => {
    test.setTimeout(300_000);
    for (const width of [1440, 1024, 390, 320]) {
      const { context, page } = await openPage(browser, 'accessibility.html', locale, width);
      await page.evaluate(() => document.fonts.ready);
      const axe = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa']).analyze();
      const bad = await textContrastProblems(page);
      const o = await measureOverflow(page);
      await context.close();
      expect(axe.violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`), `axe @${width}`).toEqual([]);
      expect(bad, `contrast @${width}`).toEqual([]);
      expect(o.overflow, `overflow @${width}: ${o.worst}`).toBe(0);
    }
  });
}

test('sitemap lists the accessibility statement', async ({ request }) => {
  const xml = await (await request.get('/sitemap.xml')).text();
  expect(xml).toContain('/accessibility.html');
});

// Accessible names (ru, he): the link name starts with the initiative title and carries the rest of the visible text (label in name).
for (const locale of ['ru', 'he'] as const) {
  test(`names: feed links, list links, impact tiles, footer [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 1440);
    const seed = await (await page.request.get('/mock/seed.json')).json();
    const titles: Record<string, string> = Object.fromEntries(seed.petitions.map((p: { id: string; title: Record<string, string> }) => [p.id, p.title[locale]]));
    const feed = await page.evaluate(() =>
      Array.from(document.querySelectorAll<HTMLAnchorElement>('.feed-card')).map((a) => ({
        id: new URL(a.href).searchParams.get('id')!,
        ids: (a.getAttribute('aria-labelledby') || '').split(' ').filter(Boolean),
        labelled: document.getElementById((a.getAttribute('aria-labelledby') || '').split(' ')[0])?.textContent?.trim() || '',
        allExist: (a.getAttribute('aria-labelledby') || '').split(' ').filter(Boolean).every((i) => !!document.getElementById(i)),
      })),
    );
    expect(feed.length).toBeGreaterThan(0);
    for (const c of feed) {
      expect(c.labelled, `feed ${c.id}: the title is the first part of the name`).toBe(titles[c.id]);
      expect(c.allExist, `feed ${c.id}: all name parts exist`).toBe(true);
      expect(c.ids.length, 'title plus the rest of the visible text').toBeGreaterThanOrEqual(2);
    }
    // Real accessible names through the accessibility tree.
    for (const id of ['p1', 'p3', 'p5', 'p6']) {
      const snap = await page.locator(`.feed-card[href*="id=${id}"]`).ariaSnapshot();
      expect(snap.split('\n')[0], `feed ${id} snapshot`).toContain(`link "${titles[id]}`);
    }
    // Impact tiles: number and caption are one phrase, the icon is hidden.
    const tiles = await page.evaluate(() =>
      Array.from(document.querySelectorAll('#stats-panel .stat-card')).map((t) => ({
        iconHidden: t.querySelector('svg')?.getAttribute('aria-hidden'),
        body: t.querySelector('.stat-card__body')?.tagName,
        text: t.querySelector('.stat-card__body')?.textContent?.replace(/\s+/g, ' ').trim() || '',
      })),
    );
    expect(tiles.length).toBe(4);
    for (const t of tiles) {
      expect(t.iconHidden).toBe('true');
      expect(t.body, 'one paragraph, one stop for a screen reader').toBe('P');
      expect(t.text).toMatch(/^\d[\d,.\s]*\S+/);
    }
    const tileSnap = await page.locator('#stats-panel .stat-card').first().ariaSnapshot();
    expect(tileSnap.match(/paragraph|text/g)?.length, `tile snapshot: ${tileSnap}`).toBeLessThanOrEqual(2);
    // Footer: a hidden h2 above the column headings.
    const foot = await page.evaluate(() => ({
      h2: document.querySelector('#site-footer h2')?.textContent?.trim(),
      cls: document.querySelector('#site-footer h2')?.className,
    }));
    await context.close();
    expect(foot.h2).toBe({ ru: 'Навигация по сайту', he: 'ניווט באתר' }[locale]);
    expect(foot.cls).toContain('sr-only');

    const list = await openPage(browser, 'initiatives.html', locale, 1440);
    const links = await list.page.evaluate(() =>
      Array.from(document.querySelectorAll<HTMLAnchorElement>('.initiative-card a.btn')).map((a) => ({
        id: new URL(a.href).searchParams.get('id')!,
        name: (a.getAttribute('aria-labelledby') || '').split(' ').map((i) => document.getElementById(i)?.textContent?.trim() || '').join(' '),
      })),
    );
    await list.context.close();
    for (const l of links) expect(l.name, `list ${l.id}: link name carries the title`).toContain(titles[l.id]);
    expect(new Set(links.map((l) => l.name)).size, 'every list link has its own name').toBe(links.length);
  });
}
