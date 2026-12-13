// Stage 5.1 — public initiative list and card follow the app:
//  - the five-step scale (Submission · Moderation · Signature collection · Review · Answer) with the
//    current step and step dates as in the resident app (petition_timeline.dart);
//  - the signature block / bar only where a collection really happened (hadSignatureCollection);
//  - one "download the app" plate on the card, its wording depends on the state;
//  - "N days left" while the collection runs; 16:9 covers; an honest list subtitle.
import AxeBuilder from '@axe-core/playwright';
import { expect, test } from '@playwright/test';
import { textContrastProblems } from './contrast-scan';
import { LOCALES, measureOverflow, openPage, type Locale } from './helpers';

const DATE_LOCALE: Record<string, string> = { ru: 'ru-RU', en: 'en-GB', he: 'he-IL', ar: 'ar-u-nu-latn' };
const fmt = (loc: Locale, iso: string) =>
  new Intl.DateTimeFormat(DATE_LOCALE[loc], { day: '2-digit', month: '2-digit', year: 'numeric' })
    .format(new Date(iso))
    .replace(/[\u200e\u200f\u061c\u2066-\u2069\u202a-\u202e]/g, '');

const STEPS: Record<Locale, string[]> = {
  ru: ['Подача', 'Модерация', 'Сбор подписей', 'Рассмотрение', 'Ответ'],
  en: ['Submission', 'Moderation', 'Signature collection', 'Review', 'Answer'],
  he: ['הגשה', 'בדיקה', 'איסוף חתימות', 'בחינה', 'תשובה'],
  ar: ['التقديم', 'المراجعة', 'جمع التوقيعات', 'نظر البلدية', 'الرد'],
};

const SIGN: Record<Locale, string> = {
  ru: 'Подписать можно в приложении после подтверждения телефона и проверки личности',
  en: 'You can sign in the app after verifying your phone and identity',
  he: 'אפשר לחתום באפליקציה לאחר אימות הטלפון ובדיקת הזהות',
  ar: 'يمكن التوقيع في التطبيق بعد تأكيد الهاتف والتحقق من الهوية',
};
const FOLLOW: Record<Locale, string> = {
  ru: 'Следить за инициативами и подавать свои можно в приложении',
  en: 'You can follow initiatives and submit your own in the app',
  he: 'אפשר לעקוב אחר יוזמות ולהגיש יוזמות משלך באפליקציה',
  ar: 'يمكن متابعة المبادرات وتقديم مبادراتك في التطبيق',
};

// Expected scale per demo petition, taken from the seed status history and the app rules.
// state per step: d done, c current, u upcoming, i implemented, r rejected; date: seed ISO or ''.
const EXPECTED: Record<string, { states: string; dates: string[]; signatures: boolean; plate: 'sign' | 'follow' }> = {
  p1: { states: 'ddcuu', dates: ['2026-11-03T09:00:00Z', '2026-11-03T09:00:00Z', '2026-11-05T10:30:00Z', '', ''], signatures: true, plate: 'sign' },
  p5: { states: 'ddddi', dates: ['2026-06-02T08:30:00Z', '2026-06-02T08:30:00Z', '2026-06-04T09:00:00Z', '2026-08-03T10:00:00Z', '2026-10-20T12:00:00Z'], signatures: true, plate: 'follow' },
  p6: { states: 'druuu', dates: ['2026-09-14T10:15:00Z', '2026-09-20T11:00:00Z', '', '', ''], signatures: false, plate: 'follow' },
  p7: { states: 'dddcu', dates: ['2026-08-10T09:20:00Z', '2026-08-10T09:20:00Z', '2026-08-12T10:00:00Z', '2026-11-20T09:00:00Z', ''], signatures: true, plate: 'follow' },
};
const REASON_TITLE: Record<Locale, string> = { ru: 'Причина отказа', en: 'Reason for rejection', he: 'סיבת הדחייה', ar: 'سبب الرفض' };
const RESPONSE_TITLE: Record<Locale, string> = { ru: 'Официальный ответ мэрии', en: 'Official municipality response', he: 'תגובה רשמית מהעירייה', ar: 'الرد الرسمي للبلدية' };
const STATE_CLASS: Record<string, string> = { d: 'done', c: 'current', u: 'upcoming', i: 'implemented', r: 'rejected' };

for (const locale of LOCALES) {
  for (const [id, want] of Object.entries(EXPECTED)) {
    test(`card ${id}: scale, signatures, one plate [${locale}]`, async ({ browser }) => {
      const { context, page } = await openPage(browser, `initiative.html?id=${id}`, locale, 1440);
      const r = await page.evaluate(() => ({
        steps: Array.from(document.querySelectorAll('.stepper__item')).map((li) => ({
          cls: li.className,
          label: (li.querySelector('.stepper__label')?.firstChild?.textContent || '').trim(),
          date: (li.querySelector('.stepper__date')?.textContent || '').replace(/[‎‏؜⁦-⁩‪-‮]/g, '').trim(),
        })),
        plates: Array.from(document.querySelectorAll('[data-testid="app-cta"]')).map((el) => ({
          text: el.querySelector('p')?.textContent?.trim() || '',
          stubs: el.querySelectorAll('.store-btn.is-disabled').length,
        })),
        oldBanner: document.querySelectorAll('.app-only-banner').length,
        signaturePanel: Array.from(document.querySelectorAll('.detail-panel h2')).some((h) => h.nextElementSibling?.querySelector?.('.progress-fill') || h.parentElement?.querySelector('.progress-track')),
      }));
      await context.close();

      expect(r.steps.map((s) => s.label), 'step names as in the app').toEqual(STEPS[locale]);
      r.steps.forEach((s, i) => {
        expect(s.cls, `${id} step ${i + 1} state`).toContain(`stepper__item--${STATE_CLASS[want.states[i]]}`);
        expect(s.date, `${id} step ${i + 1} date`).toBe(want.dates[i] ? fmt(locale, want.dates[i]) : '');
      });
      expect(r.plates.length, 'one download plate').toBe(1);
      expect(r.oldBanner, 'old app-only banner is gone').toBe(0);
      expect(r.plates[0].text).toBe(want.plate === 'sign' ? SIGN[locale] : FOLLOW[locale]);
      expect(r.plates[0].stubs, 'store buttons stay in the plate').toBe(2);
      expect(r.signaturePanel, `${id} signature block`).toBe(want.signatures);
    });
  }

  test(`list: signature bar only where collection happened [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'initiatives.html', locale, 1440);
    const rows = await page.$$eval('.initiative-card', (cards) =>
      cards.map((c) => ({
        id: new URL((c.querySelector('a[href*="initiative.html?id="]') as HTMLAnchorElement).href).searchParams.get('id'),
        bar: !!c.querySelector('.initiative-card__progress'),
      })),
    );
    await context.close();
    const byId = Object.fromEntries(rows.map((x) => [x.id, x.bar]));
    expect(byId.p6, 'rejected on moderation: no bar').toBe(false);
    for (const id of ['p1', 'p3', 'p5', 'p7']) expect(byId[id], `${id} has a bar`).toBe(true);
    expect(rows.map((x) => x.id), 'moderation items are not public').not.toContain('p2');
  });

  test(`covers are 16:9 on the list and the card [${locale}]`, async ({ browser }) => {
    test.setTimeout(180_000); // several page loads
    for (const width of [390, 1440]) {
      for (const path of ['initiatives.html', 'initiative.html?id=p1']) {
        const { context, page } = await openPage(browser, path, locale, width);
        await page.waitForSelector('.initiative-card__cover');
        const ratios = await page.$$eval('.initiative-card__cover', (els) => els.map((e) => e.getBoundingClientRect().width / e.getBoundingClientRect().height));
        const fit = await page.$eval('.initiative-card__cover', (e) => getComputedStyle(e).objectFit);
        await context.close();
        expect(ratios.length).toBeGreaterThan(0);
        for (const ratio of ratios) expect(ratio, `${path} @${width}`).toBeCloseTo(16 / 9, 1);
        expect(fit).toBe('cover');
      }
    }
  });

  test(`list subtitle names every shown state [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'initiatives.html', locale, 1440);
    const text = ((await page.textContent('#initiatives-subtitle')) || '').trim();
    await context.close();
    const needles: Record<Locale, string[]> = {
      ru: ['сбор подписей', 'мэрии', 'реализованные', 'отклонённые'],
      en: ['collecting signatures', 'municipal review', 'implemented', 'rejected'],
      he: ['באיסוף חתימות', 'בבחינת העירייה', 'שיושמו', 'שנדחו'],
      ar: ['جمع التوقيعات', 'نظر البلدية', 'المنفذة', 'المرفوضة'],
    };
    for (const n of needles[locale]) expect(text).toContain(n);
  });

  test(`card facts: number · date · district, days left [${locale}]`, async ({ browser }) => {
    const { context, page } = await openPage(browser, 'initiative.html?id=p1', locale, 1440, 900, '2026-12-13T10:00:00');
    const facts = ((await page.textContent('.initiative-detail__facts')) || '').replace(/[‎‏؜⁦-⁩‪-‮]/g, '');
    const left = ((await page.textContent('.initiative-detail__time-left')) || '').replace(/[‎‏؜⁦-⁩‪-‮]/g, '').trim();
    await context.close();
    expect(facts).toContain('2026-0001');
    expect(facts).toContain(fmt(locale, '2026-11-03T09:00:00Z'));
    expect(facts.split('·').length, 'three parts').toBe(3);
    expect(left, '52 days from 13 Dec 2026 to 3 Feb 2027').toContain('52');
  });

  test(`card p1: last day and collection over [${locale}]`, async ({ browser }) => {
    test.setTimeout(90_000);
    const last = await openPage(browser, 'initiative.html?id=p1', locale, 1440, 900, '2027-02-03T12:00:00');
    const lastText = ((await last.page.textContent('.initiative-detail__time-left')) || '').trim();
    await last.context.close();
    const over = await openPage(browser, 'initiative.html?id=p1', locale, 1440, 900, '2027-02-04T12:00:00');
    const overText = ((await over.page.textContent('.initiative-detail__time-left')) || '').trim();
    await over.context.close();
    const lastWant: Record<Locale, string> = { ru: 'Последний день сбора подписей', en: 'Last day to sign', he: 'היום האחרון לחתימה', ar: 'اليوم الأخير لجمع التوقيعات' };
    const overWant: Record<Locale, string> = { ru: 'Сбор подписей завершён', en: 'Signature collection has ended', he: 'איסוף החתימות הסתיים', ar: 'انتهى جمع التوقيعات' };
    expect(lastText).toBe(lastWant[locale]);
    expect(overText).toBe(overWant[locale]);
  });

  test(`no sideways scroll on the list and cards at 390 and 1440 [${locale}]`, async ({ browser }) => {
    test.setTimeout(180_000); // several page loads
    for (const width of [390, 1440]) {
      for (const path of ['initiatives.html', 'initiative.html?id=p1', 'initiative.html?id=p5', 'initiative.html?id=p6', 'initiative.html?id=p7']) {
        const { context, page } = await openPage(browser, path, locale, width);
        const o = await measureOverflow(page);
        await context.close();
        expect(o.overflow, `${path} @${width}: ${o.worst}`).toBe(0);
      }
    }
  });

  test(`axe and text contrast on the cards p1, p5, p6, p7 [${locale}]`, async ({ browser }) => {
    test.setTimeout(240_000);
    for (const width of [390, 1440]) {
      for (const id of ['p1', 'p5', 'p6', 'p7']) {
        const { context, page } = await openPage(browser, `initiative.html?id=${id}`, locale, width);
        await page.evaluate(() => document.fonts.ready);
        const axe = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa']).analyze();
        const bad = width === 1440 ? await textContrastProblems(page) : [];
        await context.close();
        expect(axe.violations.map((v) => `${v.id}: ${v.nodes.map((n) => n.target.join(' ')).join(', ')}`), `axe ${id} @${width}`).toEqual([]);
        expect(bad, `contrast ${id} @${width}`).toEqual([]);
      }
    }
  });

  for (const [id, title] of [['p5', 'response'], ['p6', 'reason']] as const) {
    test(`${id}: block title is ${title === 'reason' ? 'the reason for rejection' : 'the official response'}, card and list [${locale}]`, async ({ browser }) => {
      const want = title === 'reason' ? REASON_TITLE[locale] : RESPONSE_TITLE[locale];
      const other = title === 'reason' ? RESPONSE_TITLE[locale] : REASON_TITLE[locale];
      const card = await openPage(browser, `initiative.html?id=${id}`, locale, 1440);
      const cardTitle = ((await card.page.textContent('.detail-panel--highlight h2')) || '').trim();
      await card.context.close();
      const list = await openPage(browser, 'initiatives.html', locale, 1440);
      const listTitles = await list.page.$$eval('.initiative-card', (cards, pid) => {
        const c = cards.find((x) => (x.querySelector('a[href*="initiative.html?id="]') as HTMLAnchorElement).href.endsWith(`id=${pid}`));
        return c ? Array.from(c.querySelectorAll('.initiative-card__response strong')).map((e) => (e.textContent || '').trim()) : [];
      }, id);
      await list.context.close();
      expect(cardTitle).toBe(want);
      expect(listTitles, `${id} in the list`).toEqual([want]);
      expect(cardTitle).not.toBe(other);
    });
  }
}
