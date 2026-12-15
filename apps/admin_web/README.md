# Admin Web (G.E.S.H.E.R. Staff Portal)

Static staff portal for municipal operations (mock, no backend).

## Brand

- **G.E.S.H.E.R.** — terracotta `#C6643C`, graphite `#2B2B2B`
- Tagline: «Ваш голос. Ваш город.»

## Local run

```bash
cd apps/admin_web
chmod +x scripts/*.sh
./scripts/serve-local.sh
```

Open: http://127.0.0.1:4173

## Mock staff login

| Role | Email | Password |
|------|-------|----------|
| moderator | `moderator@gesher.mock` | `staff123` |
| operator | `operator@gesher.mock` | `staff123` |
| supervisor | `supervisor@gesher.mock` | `staff123` |
| municipality_staff | `staff@gesher.mock` | `staff123` |
| admin | `admin@gesher.mock` | `staff123` |

Protected actions OTP: `123456` (petition moderation, W1.1+)

## W1.1 — Petition moderation

- Filters and clickable petition list (moderator role)
- Detail page: `petition.html?id=p2`
- Actions: publish, reject, request changes, official response
- Guide: `docs/web/user-guides/petition-moderation.md`

## W1.2 — Complaint operator queue

- Filters and clickable complaint list (operator role)
- Detail page: `complaint.html?id=c1`
- Actions: assign department, resolve, return to triage (supervisor)
- Guide: `docs/web/user-guides/complaint-operator-queue.md`

## W1.3 — Enforcement oversight

- Filters and clickable enforcement list (supervisor role)
- Detail page: `enforcement.html?id=e2`
- Actions: dispatch, geo resolve, invalid, merge, validated outcomes
- Guide: `docs/web/user-guides/enforcement-oversight.md`

## W1.4 — Admin settings + audit

- Staff directory, portal settings, audit log UI (admin role)
- Guide: `docs/web/user-guides/admin-settings-audit.md`

## Language (stage 6.4)

- Four languages: עברית, العربية, English, Русский (switcher order). Switch in the top bar and on the sign-in page; the choice applies without a reload and is stored in `localStorage` key `gesher_staff_locale` (separate from the public site).
- `<html lang>` and `dir` follow the language (he and ar: right to left); the page title is translated too.
- No personal choice: the administrator's setting "Язык по умолчанию" (`settings.defaultLocale` of the demo data, `he` in the demo) decides. It no longer changes status names; they follow the interface language.
- All strings live in one dictionary, `js/i18n.js` (`t(key)`, `text4(key)` for texts stored in every language, `loc()` for demo data, `formatDate` / `formatNumber` through `Intl`). Words follow `docs/content/glossary.md`. Static page texts use `data-i18n` attributes.
- Texts written by the portal itself (default notes, audit entries) are stored in all four languages and shown in the reader's language; text typed by staff is shown as typed.
- Hebrew and Arabic wording is machine-produced and must be read by native speakers before the pilot (backlog).
- Tests: `tests/e2e-web/specs/portal-i18n.spec.ts`; other portal specs open the portal in Russian (`staffLocaleState('ru')`).

## Layout (stage 6.5)

- **Обзор** is the first page for every role (`dashboard.html#overview`): welcome banner with «Скрыть» (remembered per staff member), queue tiles (links to a list with a filter; the number = rows of that list), recent actions (administrator only).
- Lists live at `dashboard.html#petitions|complaints|enforcement[/<filter>]`; filter chips show their row count. Counting is one function, `countListRows` (`js/ui.js`), shared by tiles, chips and tables. The menu shows no numbers.
- Cards: «Печать» on all three, «К списку …» link, «Фото (N)» (complaints and violations with a photo), «Открыть на карте» (Google Maps, only with coordinates).
- Phone (≤ 960 px): `js/shell.js` draws a dark top bar and the ☰ menu panel (modal: focus trap, Esc/✕, focus returns); lists become cards; card buttons are full width.
- Guide: `docs/web/user-guides/portal-overview-phone.md`. Tests: `tests/e2e-web/specs/portal-shell.spec.ts`.

## GitHub Pages

Combined deploy with public site. Staff portal path: `/staff/`.

Set in `js/config.js`:

```js
basePath: '/electronic-petitions/staff',
```

See `docs/web/deploy-github-pages.md`

## Shared mock

Source: `shared/mock/seed.json` (copied by `scripts/prepare-site.sh`)
