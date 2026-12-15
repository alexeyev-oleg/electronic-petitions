# Admin Web Roadmap (G.E.S.H.E.R. Staff Portal)

## Purpose

HTML/CSS/JS staff portal for municipal roles:
- moderator, operator, supervisor, municipality_staff, admin

Brand: **G.E.S.H.E.R.** — terracotta `#C6643C`, graphite `#2B2B2B`.

## Stage Plan

### `W3.0` Shared mock schema (completed)
- `shared/mock/seed.json` canonical demo data
- `shared/mock/mock-store.js` browser adapter
- staff users, petitions, complaints, enforcement, stats

### `W1.0` Admin foundation (completed)
- `apps/admin_web/` static scaffold
- G.E.S.H.E.R. design tokens and logo treatment
- staff login with role-based dashboard modules
- GitHub Pages workflow and deploy docs

Exit criteria:
- staff can sign in and see role-appropriate queues from shared seed
- site deploys to GitHub Pages

### `W1.1` Petitions module (completed)
- petition list filters: all, draft, moderation, published, rejected
- petition detail page with signature progress
- moderator actions: publish, reject, request changes (OTP `123456`)
- municipality staff: official response on published petitions
- audit log entries in shared mock store
- seed extended with `p4` draft and `officialResponse` fields

### `W1.2` Complaints module (completed)
- complaint list filters: all, triage, in progress, resolved
- complaint detail page with location and operator notes
- operator actions: assign department, resolve (OTP `123456`)
- supervisor: return complaint to triage
- seed extended with `c3` resolved and operator fields

### `W1.3` Enforcement oversight (completed)
- enforcement list filters: all, triage, geo review, dispatch, closed
- detail page with trust score, geo mismatch banner
- supervisor actions: dispatch, invalid, merge, geo resolve, validated outcomes (OTP `123456`)
- admin: reopen closed reports to triage
- seed extended with `e4` dispatch_task and oversight fields

### `W1.4` Admin settings + audit (completed)
- staff users directory (read-only mock view)
- portal settings toggles persisted in localStorage
- audit log UI with entity filters
- admin actions: save settings, reset mock data, clear audit log (OTP `123456`)
- seed v1.4.0 with `settings` and sample audit entries

### `W1.5` Admin polish for live demo (completed)
- dashboard KPI cards computed from live mock queues (role-aware)
- mock sync hint with link to public `demo-sync.html`
- print-friendly petition and complaint detail pages
- keyboard navigation `j` / `k` / `Enter` on petition list (moderator roles)

### Stage 6.4 Four languages (completed)
- language switch (עברית, العربية, English, Русский) in the top bar and on the sign-in page; `gesher_staff_locale`; no reload
- `lang` / `dir` / title follow the language, the layout is mirrored for he and ar
- one dictionary `apps/admin_web/js/i18n.js`; demo data, dates and numbers in the chosen language
- "Язык по умолчанию" setting: only for staff without a personal choice; no longer changes status names
- seed 1.8.2: staff names and audit entries in four languages
- seed 1.8.3 (stage 6.5): audit dates are after the filing dates of their objects (not later than 14.12.2026); the municipal response moved to `p7`
- layout, phone view and tabs stay as before (done in stage 6.5, below)

### Stage 6.5 Portal as in the mockup (completed)
- new first page **Обзор**: welcome banner with «Скрыть», queue tiles that are links to a list with a filter, recent actions (administrator)
- lists in tabs (Инициативы / Жалобы / Нарушения) at `dashboard.html#<section>[/<filter>]`; chips show the row count; no numbers in the menu; one counting function for tile, chip and table
- cards: «Печать» on the violation card too, «Фото (N)», «Открыть на карте», «К списку …» link; the text «photos are in the inspector app» is removed (divergence 10)
- phone (≤ 960 px): dark top bar, ☰ menu panel with focus trap, lists as cards, full-width card buttons
- the demo counter «Требуют внимания» is gone (it has no list behind it); «Ждут выезда или проверки» is split into two tiles with their own filters

Exit criteria:
- staff dashboard is usable for live laptop demo without extra explanation
- export → mobile import path is visible from dashboard

## Related

- `docs/web/deploy-github-pages.md`
- `shared/mock/README.md`
- `apps/admin_web/README.md`
