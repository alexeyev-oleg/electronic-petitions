# Shared Mock Data (W3.0 + W3.1)

Single source of truth for demo data across web and mobile clients.

## Files

| File | Purpose |
|------|---------|
| `seed.json` | Canonical mock entities and staff users |
| `mock-store.js` | Browser `localStorage` adapter for web clients |
| `media/` | Demo cover pictures (PNG, 1200×675, no text) for initiatives (`p1`–`p7`), `c1` and `e1`; drawn by `scripts/generate-demo-covers.py` |

## Entity IDs

| Prefix | Domain |
|--------|--------|
| `p*` | Petitions / initiatives |
| `c*` | Complaints |
| `e*` | Enforcement reports |
| `n*` | Resident notifications (seed) |
| `staff-*` | Admin portal users |

## Staff mock login

| Role | Email | Password |
|------|-------|----------|
| moderator | `moderator@gesher.mock` | `staff123` |
| operator | `operator@gesher.mock` | `staff123` |
| supervisor | `supervisor@gesher.mock` | `staff123` |
| municipality_staff | `staff@gesher.mock` | `staff123` |
| admin | `admin@gesher.mock` | `staff123` |

Protected staff actions OTP (mock): **`123456`**

## Storage keys

### Web

- `gesher_mock_seed_version` — loaded seed version
- `gesher_mock_data` — mutable copy of seed collections (includes `settings`, `auditLog`)
- `gesher_staff_session` — current staff session JSON

### Mobile (W3.1)

- `gesher_mock_seed_version` — last applied asset seed version
- `mock_petitions_v2`, `mock_complaints_v1`, `mock_enforcement_v2` — resident entities
- `mock_notifications_v1` — resident notifications
- `mock_inspector_triage_v1` — inspector triage queue

## Petition fields (seed 1.8.0)

Besides title, summary, status and signatures a petition carries: `category`, `coverImage`
(`media/<id>-<slug>.png`), `officialResponse`, `rejectionReason`, `moderationNote`
(`{ru,en,he,ar}` or `null`), `number` (`2026-0001`), `district` (`{ru,en,he,ar}`),
`collectUntil` (date, `YYYY-MM-DD`) and `statusHistory` (`[{status, at}]`, oldest first: the
first entry is at `submittedAt`, the last one is the current `status`). Status
`municipal_review` ("Рассмотрение"): the signatures are collected, the municipality prepares
the answer (`p7`).

## Covers

`python3 scripts/generate-demo-covers.py` redraws the PNG files in `shared/mock/media`
(needs Pillow). After a change run `./scripts/sync-mobile-seed.sh` and copy the PNG files
to `apps/public_web/media` and `apps/admin_web/media`; the web copies of `seed.json`
(`apps/public_web/mock`, `apps/admin_web/mock`) are copied by hand as well.

## Versioning

Bump `version` in `seed.json` when schema or seed content changes.

Where the version must match (all moved to 1.8.0 in stage 4.0, to 1.8.1 in stage 6.3, to 1.8.2 in stage 6.4, to 1.8.3 in stage 6.5): `shared/mock/seed.json`
and its four copies (`apps/public_web/mock`, `apps/admin_web/mock`,
`apps/resident_app/assets/mock`, `apps/inspector_app/assets/mock`);
`shared/mock/mobile-release.json` (`seedVersion`); `kMockSeedVersion` in
`apps/{resident,inspector}_app/lib/core/constants/app_build_info.dart` (generated from the
release file by the build scripts); `EXPECTED_VERSION` in
`tests/e2e-web/specs/content-seed.spec.ts`.

Seed 1.8.1 (stage 6.3): `p2` (moderation) and `p6` (rejected) have `signatureCount` 0, because no
collection took place for them (the collection opens only after publication; the count of `p2` in
the resident fallback `mock_seed_data.dart` is 0 as well); Russian addresses of `e1`/`e4` read
"Дерех Алленби, 8" and "Дерех Яфо, 102" (the road name is transliterated, "дорога" was a literal
translation of the Hebrew "derech").

Seed 1.8.2 (stage 6.4): the staff portal speaks four languages, so `staffUsers[].displayName` and
`auditLog[].actorName` / `auditLog[].note` are `{ru,en,he,ar}` like the rest of the content (plain
strings still work: the portal shows them as they are); `settings.defaultLocale` is `he` — the
language for a staff member who has not chosen one (the choice itself lives in the browser,
`gesher_staff_locale`).

Seed 1.8.3 (stage 6.5): the dates of `auditLog` are after the filing date of their object and not later
than 14.12.2026, the demo "today" (the date of the accessibility statements). The staff portal shows the
log on the overview page, and the old July dates stood before the objects they describe. The official
response `audit-seed-1` moved from `p3` (published, collecting signatures: no municipal answer in our
statuses yet) to `p7` (in municipal review since 20.11.2026), and its text now speaks about the shade
over the playground. `audit-seed-2` (complaint `c2`) is 16.11.2026, `audit-seed-3` (violation `e4`)
17.11.2026. The resident and inspector apps do not show the log.

After bump:

```bash
./scripts/sync-mobile-seed.sh
```

Web clients reset local overrides when version mismatches. Mobile apps re-hydrate from `assets/mock/seed.json` on next read.

## Mobile asset sync

```bash
chmod +x scripts/sync-mobile-seed.sh
./scripts/sync-mobile-seed.sh
```

## Client adapters

See `docs/web/mock-platform.md` for export/import and cross-client demo flow.

Mobile import/export UI: `docs/web/mock-demo-sync.md`.

Demo rehearsal: `docs/demo/municipality-rehearsal.md` (v2). Pre-flight: `docs/demo/live-demo-checklist.md`.

Shared FAQ: `shared/content/faq.json` — run `./scripts/sync-shared-content.sh` after edits.
