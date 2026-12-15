// Stage 5.2 — the public home page follows the mockup:
//  - first screen: "Your voice. Your city." with brand-coloured full stops, two buttons, the Haifa drawing
//    (decorative, never mirrored, its text-side edge fades into the card), no dark card with initiatives;
//  - "Current initiatives" feed: public order, signature bar only where a collection happened,
//    scroll-snap, arrows on a computer, link to all initiatives, no filters;
//  - "How an initiative goes": the five steps of the status scale without dates, a line each;
//  - "Impact together": four figures with icons (numbers are covered by content-stats.spec.ts);
//  - no big empty gaps; no "Ready to start?" band on the home page.
import AxeBuilder from '@axe-core/playwright';
import { expect, test } from '@playwright/test';
import { textContrastProblems } from './contrast-scan';
import { LOCALES, RTL_LOCALES, measureOverflow, openPage, scrollSettled, type Locale } from './helpers';

const TITLE: Record<Locale, string> = {
  ru: 'Ваш голос. Ваш город.',
  en: 'Your voice. Your city.',
  he: 'הקול שלך. העיר שלך.',
  ar: 'صوتك. مدينتك.',
};
const BUTTONS: Record<Locale, [string, string]> = {
  ru: ['Скачать приложение', 'Смотреть инициативы'],
  en: ['Get the app', 'Browse initiatives'],
  he: ['הורדת האפליקציה', 'צפייה ביוזמות'],
  ar: ['تنزيل التطبيق', 'تصفح المبادرات'],
};
const STEPS: Record<Locale, string[]> = {
  ru: ['Подача', 'Модерация', 'Сбор подписей', 'Рассмотрение', 'Ответ'],
  en: ['Submission', 'Moderation', 'Signature collection', 'Review', 'Answer'],
  he: ['הגשה', 'בדיקה', 'איסוף חתימות', 'בחינה', 'תשובה'],
  ar: ['التقديم', 'المراجعة', 'جمع التوقيعات', 'نظر البلدية', 'الرد'],
};
const IMPACT: Record<Locale, string[]> = {
  ru: ['Инициатив подано', 'На проверке', 'Реализовано', 'Подписей жителей'],
  en: ['Initiatives submitted', 'Under review', 'Implemented', 'Resident signatures'],
  he: ['יוזמות שהוגשו', 'בבדיקה', 'יושמו', 'חתימות תושבים'],
  ar: ['مبادرات مقدمة', 'قيد المراجعة', 'تم تنفيذها', 'توقيعات السكان'],
};

// Public order of the seed: collecting, municipal review, implemented, rejected; newest first in a group.
const ORDER = ['published', 'municipal_review', 'implemented', 'rejected'];

for (const locale of LOCALES) {
  const rtl = (RTL_LOCALES as readonly string[]).includes(locale);

  test(`first screen [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 1440);
    await page.waitForSelector('.hero-card__image img');
    const r = await page.evaluate(() => {
      const h1 = document.querySelector('h1')!;
      const probe = document.createElement('i');
      probe.style.color = 'var(--g-color-brand)';
      document.body.append(probe);
      const brand = getComputedStyle(probe).color;
      probe.remove();
      const img = document.querySelector<HTMLImageElement>('.hero-card__image img')!;
      const text = document.querySelector('.hero-card__text')!.getBoundingClientRect();
      const im = img.getBoundingClientRect();
      const transforms: string[] = [];
      for (let el: Element | null = img; el && el !== document.documentElement; el = el.parentElement) transforms.push(getComputedStyle(el).transform);
      return {
        title: (h1.textContent || '').trim(),
        dots: Array.from(h1.querySelectorAll('.accent-dot')).map((d) => getComputedStyle(d).color),
        brand,
        h1Count: document.querySelectorAll('h1').length,
        buttons: [document.getElementById('cta-download')!.textContent!.trim(), document.getElementById('cta-browser')!.textContent!.trim()],
        browserHref: document.getElementById('cta-browser')!.getAttribute('href') || '',
        alt: img.getAttribute('alt'),
        src: img.getAttribute('src') || '',
        mask: getComputedStyle(img).maskImage || getComputedStyle(img).webkitMaskImage,
        position: getComputedStyle(img).objectPosition,
        fit: getComputedStyle(img).objectFit,
        transforms,
        imgCenter: im.left + im.width / 2,
        textCenter: text.left + text.width / 2,
        oldCard: document.querySelectorAll('.hero__visual, #hero-mock-cards, .hero__mock-card').length,
        band: document.querySelectorAll('.cta-band, #cta-band').length,
        filters: document.querySelectorAll('.filter-chip').length,
        dir: document.documentElement.dir,
      };
    });
    await context.close();
    expect(r.title).toBe(TITLE[locale]);
    expect(r.h1Count).toBe(1);
    expect(r.dots.length, 'one accent per full stop').toBe(2);
    for (const c of r.dots) expect(c, 'full stops in the brand colour').toBe(r.brand);
    expect(r.buttons).toEqual(BUTTONS[locale]);
    expect(r.browserHref).toContain('initiatives.html');
    expect(r.alt, 'decorative picture').toBe('');
    expect(r.src).toContain('media/hero-haifa.webp');
    expect(r.fit).toBe('cover');
    expect(r.position).toBe('75% 50%');
    expect(r.mask, 'fades on the text side').toContain(rtl ? 'to left' : 'to right');
    expect(r.transforms.every((t) => t === 'none'), `the city is not mirrored ${r.transforms}`).toBe(true);
    if (rtl) expect(r.imgCenter, 'RTL: picture left of the text').toBeLessThan(r.textCenter);
    else expect(r.imgCenter, 'LTR: picture right of the text').toBeGreaterThan(r.textCenter);
    expect(r.oldCard, 'the dark card with two initiatives is gone').toBe(0);
    expect(r.band, 'no "Ready to start?" band on the home page').toBe(0);
    expect(r.filters, 'no filters on the home page').toBe(0);
  });

  test(`first screen on a phone: picture under the buttons, top edge fades [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 390);
    const r = await page.evaluate(() => {
      const img = document.querySelector<HTMLImageElement>('.hero-card__image img')!;
      const btn = document.getElementById('cta-browser')!.getBoundingClientRect();
      return { mask: getComputedStyle(img).maskImage || getComputedStyle(img).webkitMaskImage, imgTop: img.getBoundingClientRect().top, btnBottom: btn.bottom, h: img.getBoundingClientRect().height };
    });
    await context.close();
    expect(r.mask, 'vertical fade (default direction is to bottom)').toMatch(/^linear-gradient\((rgba|rgb)/);
    expect(r.imgTop, 'picture below the buttons').toBeGreaterThanOrEqual(r.btnBottom);
    expect(r.h).toBeLessThanOrEqual(230);
  });

  test(`feed: order, bars only after a collection, snap, arrows [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 1440, 900, '2026-12-13T10:00:00');
    const seed = await (await page.request.get('/mock/seed.json')).json();
    const pub = (seed.petitions as { id: string; status: string; submittedAt: string }[])
      .filter((p) => ORDER.includes(p.status))
      .sort((a, b) => ORDER.indexOf(a.status) - ORDER.indexOf(b.status) || b.submittedAt.localeCompare(a.submittedAt));
    const r = await page.evaluate(() => {
      const track = document.querySelector<HTMLElement>('.feed__track')!;
      const cards = Array.from(track.querySelectorAll<HTMLAnchorElement>('.feed-card')).map((c) => ({
        id: new URL(c.href).searchParams.get('id'),
        bar: !!c.querySelector('.progress-fill'),
        left: !!c.querySelector('.feed-card__time-left'),
        cover: !!c.querySelector('.initiative-card__cover'),
        chips: c.querySelectorAll('.chip').length,
        title: !!c.querySelector('.feed-card__title')?.textContent?.trim(),
      }));
      const all = document.querySelector<HTMLAnchorElement>('#feed-panel .home-link')!;
      const next = document.querySelector<HTMLElement>('[data-feed="next"]')!;
      const prev = document.querySelector<HTMLElement>('[data-feed="prev"]')!;
      return {
        cards,
        snap: getComputedStyle(track).scrollSnapType,
        scrolls: track.scrollWidth > track.clientWidth,
        allHref: all.getAttribute('href') || '',
        nextShown: getComputedStyle(next).display !== 'none',
        prevShown: getComputedStyle(prev).display !== 'none',
        dir: document.documentElement.dir,
      };
    });
    expect(r.cards.map((c) => c.id), 'public order').toEqual(pub.map((p) => p.id));
    expect(r.snap).toContain('x mandatory');
    expect(r.scrolls, 'more cards than fit').toBe(true);
    expect(r.allHref).toContain('initiatives.html');
    const byId = Object.fromEntries(r.cards.map((c) => [c.id, c]));
    expect(byId.p6.bar, 'rejected on moderation: no bar').toBe(false);
    for (const id of ['p1', 'p3', 'p5', 'p7']) expect(byId[id].bar, `${id} has a bar`).toBe(true);
    for (const c of r.cards) {
      expect(c.cover && c.title && c.chips >= 1, `${c.id} cover, title, category chip`).toBe(true);
      expect(c.left, `${c.id} days left only while collecting`).toBe(c.id === 'p1' || c.id === 'p3');
    }
    expect(r.nextShown, 'next arrow on a computer').toBe(true);
    expect(r.prevShown, 'no previous arrow at the start').toBe(false);
    const before = await page.evaluate(() => document.querySelector('.feed__track')!.scrollLeft);
    await page.click('[data-feed="next"]');
    await page.waitForFunction((b) => Math.abs(document.querySelector('.feed__track')!.scrollLeft - b) > 50, before);
    const after = await page.evaluate(() => document.querySelector('.feed__track')!.scrollLeft);
    await context.close();
    expect(rtl ? after < before : after > before, 'next moves towards the end of the line').toBe(true);
  });

  test(`feed: no arrows on a phone, still scrolls [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 390);
    const r = await page.evaluate(() => ({
      next: getComputedStyle(document.querySelector('[data-feed="next"]')!).display,
      scrolls: document.querySelector('.feed__track')!.scrollWidth > document.querySelector('.feed__track')!.clientWidth,
    }));
    await context.close();
    expect(r.next).toBe('none');
    expect(r.scrolls).toBe(true);
  });

  test(`how an initiative goes: five steps, no dates [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 1440);
    const r = await page.evaluate(() => ({
      labels: Array.from(document.querySelectorAll('.how-steps__label')).map((e) => e.textContent!.trim()),
      hints: Array.from(document.querySelectorAll('.how-steps__hint')).map((e) => e.textContent!.trim()),
      text: document.getElementById('how-panel')!.textContent!,
      more: document.querySelector<HTMLAnchorElement>('#how-panel .home-link')!.getAttribute('href') || '',
      how: document.getElementById('how-panel')!.getBoundingClientRect(),
      impact: document.getElementById('stats-panel')!.getBoundingClientRect(),
    }));
    await context.close();
    expect(r.labels).toEqual(STEPS[locale]);
    expect(r.hints.length).toBe(5);
    for (const h of r.hints) expect(h.length, 'a line under each step').toBeGreaterThan(10);
    expect(r.text, 'no dates').not.toMatch(/\d{2}[./]\d{2}[./]\d{4}/);
    expect(r.more).toContain('how-it-works.html');
    if (rtl) expect(r.how.left, 'RTL: the how block on the right').toBeGreaterThan(r.impact.left);
    else expect(r.how.left, 'LTR: the how block on the left').toBeLessThan(r.impact.left);
  });

  test(`impact together: four tiles with icons [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 1440);
    const r = await page.evaluate(() => ({
      tiles: Array.from(document.querySelectorAll('#stats-panel .stat-card')).map((c) => ({
        icon: !!c.querySelector('svg.stat-card__icon[aria-hidden="true"]'),
        label: c.querySelector('span')!.textContent!.trim(),
      })),
    }));
    await context.close();
    expect(r.tiles.map((t) => t.label)).toEqual(IMPACT[locale]);
    expect(r.tiles.every((t) => t.icon)).toBe(true);
  });

  test(`blocks stack on a phone and the gaps stay small [${locale}]`, async ({ browser }) => {
    const wide = await openPage(browser, 'index.html', locale, 1440);
    const gaps = await wide.page.evaluate(() => {
      const top = (sel: string) => document.querySelector(sel)!.getBoundingClientRect();
      const hero = top('.hero-card');
      const row = top('.home-row');
      const feed = top('#feed-panel');
      return { heroRow: row.top - hero.bottom, rowFeed: feed.top - row.bottom };
    });
    await wide.context.close();
    expect(gaps.heroRow).toBeLessThanOrEqual(32);
    expect(gaps.rowFeed).toBeLessThanOrEqual(32);
    const phone = await openPage(browser, 'index.html', locale, 390);
    const s = await phone.page.evaluate(() => ({
      how: document.getElementById('how-panel')!.getBoundingClientRect(),
      impact: document.getElementById('stats-panel')!.getBoundingClientRect(),
    }));
    await phone.context.close();
    expect(s.impact.top, 'impact under how on a phone').toBeGreaterThanOrEqual(s.how.bottom);
  });

  test(`no sideways scroll at 1440, 1024, 390, 320 [${locale}]`, async ({ browser }) => {
    test.setTimeout(120_000);
    for (const width of [1440, 1024, 390, 320]) {
      const { context, page } = await openPage(browser, 'index.html', locale, width);
      const o = await measureOverflow(page);
      await context.close();
      expect(o.overflow, `@${width}: ${o.worst}`).toBe(0);
    }
  });

  test(`axe and text contrast at 1440, 1024, 390, 320 [${locale}]`, async ({ browser }) => {
    test.setTimeout(240_000);
    for (const width of [1440, 1024, 390, 320]) {
      const { context, page } = await openPage(browser, 'index.html', locale, width);
      await page.evaluate(() => document.fonts.ready);
      const axe = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa']).analyze();
      const bad = await textContrastProblems(page);
      await context.close();
      expect(axe.violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`), `axe @${width}`).toEqual([]);
      expect(bad, `contrast @${width}`).toEqual([]);
    }
  });

  test(`feed: list roles and keyboard focus on the 4th card [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 1440);
    const roles = await page.evaluate(() => ({
      list: document.querySelector('.feed__track')!.getAttribute('role'),
      tag: document.querySelector('.feed__track')!.tagName,
      items: document.querySelectorAll('.feed__track > li').length,
      cards: document.querySelectorAll('.feed-card').length,
      wrongRole: document.querySelectorAll('.feed-card[role]').length,
    }));
    expect(roles.tag).toBe('UL');
    expect(roles.list).toBe('list');
    expect(roles.items).toBe(roles.cards);
    expect(roles.wrongRole, 'links keep their link role').toBe(0);
    expect(await page.getByRole('link').filter({ has: page.locator('.feed-card__title') }).count(), 'cards are links for a screen reader').toBe(roles.cards);
    const fourth = page.locator('.feed-card').nth(3);
    await page.locator('.feed-card').first().focus();
    for (let i = 0; i < 3; i++) await page.keyboard.press('Tab');
    await expect(fourth).toBeFocused();
    await scrollSettled(page, '.feed__track');
    const r = await page.evaluate(() => {
      const track = document.querySelector('.feed__track')!.getBoundingClientRect();
      const card = (document.activeElement as HTMLElement).getBoundingClientRect();
      const arrows = Array.from(document.querySelectorAll('.feed__arrow')).filter((a) => getComputedStyle(a).display !== 'none').map((a) => a.getBoundingClientRect());
      const hit = arrows.some((a) => !(a.right <= card.left || a.left >= card.right || a.bottom <= card.top || a.top >= card.bottom));
      return { inside: card.left >= track.left - 1 && card.right <= track.right + 1, hit };
    });
    await context.close();
    expect(r.inside, 'the focused card is fully inside the visible part of the feed').toBe(true);
    expect(r.hit, 'an arrow does not cover the focused card').toBe(false);
  });

  test(`buttons centre their text, also when it wraps [${locale}]`, async ({ browser }) => {
    for (const [path, width] of [['index.html', 320], ['download.html', 320], ['initiative.html?id=p1', 320]] as const) {
      const { context, page } = await openPage(browser, path, locale, width);
      const bad = await page.evaluate(() =>
        Array.from(document.querySelectorAll<HTMLElement>('.btn')).filter((b) => b.getBoundingClientRect().width > 0).map((b) => ({ t: (b.textContent || '').trim().slice(0, 30), a: getComputedStyle(b).textAlign, j: getComputedStyle(b).justifyContent })).filter((x) => x.a !== 'center' || x.j !== 'center'),
      );
      await context.close();
      expect(bad, `${path} @${width}`).toEqual([]);
    }
  });

  test(`how steps: top-aligned, joined by a thin line [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'index.html', locale, 1440);
    const r = await page.evaluate(() => {
      const card = document.getElementById('how-panel')!.getBoundingClientRect();
      const head = document.querySelector('#how-panel .home-card__head')!.getBoundingClientRect();
      const nums = Array.from(document.querySelectorAll('.how-steps__num')).map((n) => n.getBoundingClientRect());
      const items = Array.from(document.querySelectorAll<HTMLElement>('.how-steps__item'));
      const lines = items.slice(0, 4).map((i) => {
        const st = getComputedStyle(i, '::after');
        return { bg: st.backgroundColor, h: st.height, w: st.width, content: st.content };
      });
      const probe = document.createElement('i');
      probe.style.color = 'var(--g-color-border-strong)';
      document.body.append(probe);
      const border = getComputedStyle(probe).color;
      probe.remove();
      return { gap: nums[0].top - head.bottom, nums: nums.map((n) => Math.round(n.top)), lines, border, last: getComputedStyle(items[4], '::after').content, cardTop: card.top };
    });
    await context.close();
    expect(r.gap, 'steps right under the heading').toBeLessThanOrEqual(24);
    expect(new Set(r.nums).size, 'numbers in one row').toBe(1);
    expect(r.lines.length).toBe(4);
    for (const l of r.lines) {
      expect(l.bg, 'line in the strong border colour').toBe(r.border);
      expect(parseFloat(l.h)).toBe(1);
      expect(parseFloat(l.w), 'the line has length').toBeGreaterThan(10);
    }
    expect(r.last, 'no line after the last step').toBe('none');
  });
}
