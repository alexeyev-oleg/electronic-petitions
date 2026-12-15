// Shared helpers for stage 2 content checks: glossary loading, jargon matching,
// script (alphabet) checks and collection of user-visible text.
// Matching rules come from tests/content/glossary.json ("matching" section):
//   Latin terms      — case-insensitive whole word; "MOD-" and "W1/W2/W3" as token prefix;
//   Cyrillic terms   — case-insensitive prefix at word start;
//   Hebrew/Arabic    — substring;
//   ru/he/ar         — any other Latin-letter token is a finding unless allowed (case-sensitive)
//                      or part of a token with digits (isolated number/ID such as INS-1042);
//   e-mail addresses — skipped entirely (demo credentials).
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { Page } from '@playwright/test';

export type Glossary = {
  terms: Record<'all' | 'ru' | 'he' | 'ar' | 'en', string[]>;
  substringExceptions?: Record<string, { stem: string; reason: string }[]>;
  latinInNonEnglish: { locales: string[]; allow: string[] };
  scriptCheck: { allowProperNouns: string[] };
  allow: {
    webSelectors: (string | { selector: string; reason: string })[];
    pages: string[] | Record<string, string[]>;
    portalSelectors: (string | { selector: string; reason: string })[];
    flutterKeys: Record<string, string[]>;
  };
};

export const glossary: Glossary = JSON.parse(
  readFileSync(resolve(__dirname, '..', '..', 'content', 'glossary.json'), 'utf8'),
);


const sel = (x: string | { selector: string }) => (typeof x === 'string' ? x : x.selector);
/** Allowed zones on public pages (glossary.allow.webSelectors, each with a reason). */
export const webExclude = () => glossary.allow.webSelectors.map(sel);
/** Allowed zones in the staff portal. */
export const portalExclude = () => [...webExclude(), ...glossary.allow.portalSelectors.map(sel)];

const esc = (s: string) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const LATIN = /\p{Script=Latin}/u;
const CYR = /\p{Script=Cyrillic}/u;

function termRegex(term: string): RegExp {
  if (/^(MOD-|W\d)$/i.test(term)) return new RegExp(`(?<![\\p{L}\\p{N}])${esc(term)}`, 'giu');
  if (LATIN.test(term)) return new RegExp(`(?<![\\p{L}\\p{N}])${esc(term)}(?![\\p{L}\\p{N}])`, 'giu');
  if (CYR.test(term)) return new RegExp(`(?<![\\p{L}\\p{N}])${esc(term)}`, 'giu');
  return new RegExp(esc(term), 'gu'); // Hebrew / Arabic: substring
}

export type Hit = { term: string; snippet: string };

const snippetAt = (text: string, i: number, len: number) =>
  text.slice(Math.max(0, i - 35), i + len + 35).replace(/\s+/g, ' ').trim();

/** All glossary findings for one locale's text. */
/** Demo credentials (e-mail addresses) are not interface words (lead, 2026-11-18). */
const EMAIL = /[\p{L}\p{N}._%+\-]+@[\p{L}\p{N}.\-]+/gu;

export function findJargon(rawText: string, locale: string): Hit[] {
  const text = rawText.replace(EMAIL, ' ');
  const hits: Hit[] = [];
  const terms = [...glossary.terms.all, ...(glossary.terms[locale as keyof Glossary['terms']] || [])];
  for (const term of terms) {
    const stems = (glossary.substringExceptions?.[locale] ?? []).map((e) => e.stem);
    for (const m of text.matchAll(termRegex(term))) {
      const at = m.index ?? 0;
      // Hebrew/Arabic substring terms: a word that starts with an allowed stem is not jargon.
      if (!LATIN.test(term) && !CYR.test(term) && stems.some((st) => text.startsWith(st, at))) continue;
      hits.push({ term, snippet: snippetAt(text, at, m[0].length) });
    }
  }
  if (glossary.latinInNonEnglish.locales.includes(locale)) {
    // Remove allowed tokens (longest first, case-sensitive, whole token).
    let rest = text;
    for (const a of [...glossary.latinInNonEnglish.allow].sort((x, y) => y.length - x.length)) {
      rest = rest.replace(new RegExp(`(?<![\\p{L}\\p{N}.])${esc(a)}(?![\\p{L}\\p{N}])`, 'gu'), ' ');
    }
    const termRes = terms.filter((t) => LATIN.test(t)).map(termRegex);
    for (const m of rest.matchAll(/[\p{L}\p{N}_@+.\-]+/gu)) {
      const token = m[0].replace(/^[.\-]+|[.\-]+$/g, '');
      if (!LATIN.test(token) || /\p{N}/u.test(token)) continue; // numbers / IDs are fine
      if (termRes.some((re) => { re.lastIndex = 0; return re.test(token); })) continue; // already reported as a term
      hits.push({ term: `latin:${token}`, snippet: snippetAt(rest, m.index ?? 0, m[0].length) });
    }
  }
  return hits;
}

const CYRILLIC = /\p{Script=Cyrillic}+/gu;
const HEBREW_ARABIC = /[\p{Script=Hebrew}\p{Script=Arabic}]+/gu;

/** Fragments in a script that does not belong to `locale` (glossary.scriptCheck). */
export function findForeignScript(text: string, locale: string): string[] {
  let cleaned = text;
  for (const s of glossary.scriptCheck.allowProperNouns) cleaned = cleaned.split(s).join(' ');
  const res = locale === 'ru' ? [HEBREW_ARABIC] : locale === 'en' ? [CYRILLIC, HEBREW_ARABIC] : [CYRILLIC];
  const found: string[] = [];
  for (const re of res) for (const m of cleaned.matchAll(re)) found.push(snippetAt(cleaned, m.index ?? 0, m[0].length));
  return found;
}

/**
 * User-visible text: rendered text nodes plus accessible-name attributes (aria-label,
 * alt, title, placeholder) of visible elements, and the document title.
 */
export async function visibleText(page: Page, excludeSelectors: string[] = []): Promise<string> {
  return page.evaluate((exclude) => {
    const excluded = (el: Element | null) => !!el && exclude.some((s) => el.closest(s));
    const isVisible = (el: Element) => {
      const r = el.getBoundingClientRect();
      if (!r.width || !r.height) return false;
      const cs = getComputedStyle(el);
      return cs.visibility !== 'hidden' && cs.display !== 'none' && Number(cs.opacity) > 0;
    };
    const parts: string[] = [];
    const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    for (let n = walker.nextNode(); n; n = walker.nextNode()) {
      const el = n.parentElement;
      if (!el || !n.textContent?.trim()) continue;
      if (el.closest('script,style,noscript,template') || excluded(el) || !isVisible(el)) continue;
      parts.push(n.textContent.trim());
    }
    for (const el of Array.from(document.body.querySelectorAll('[aria-label],[alt],[title],[placeholder]'))) {
      if (excluded(el) || !isVisible(el)) continue;
      for (const a of ['aria-label', 'alt', 'title', 'placeholder']) {
        const v = el.getAttribute(a);
        if (v && v.trim()) parts.push(v.trim());
      }
    }
    parts.push(document.title);
    return parts.join('\n');
  }, excludeSelectors);
}

export const report = (hits: Hit[], max = 25) =>
  hits.slice(0, max).map((h) => `  [${h.term}] …${h.snippet}…`).join('\n') + (hits.length > max ? `\n  … +${hits.length - max} more` : '');
