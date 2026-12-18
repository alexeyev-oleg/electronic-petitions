# Public Initiatives (Citizen Site)

## What is shown

Initiatives from `apps/public_web/mock/seed.json` with status **`published`** (collecting signatures), **`municipal_review`**, **`implemented`** or **`rejected`**, in that order, newest first inside a group. The list subtitle names all four states.

Drafts and initiatives on moderation are hidden from the public catalog.

## Numbers on the home page

Four numbers sit at the top of the home page. They are counted on every page load from the demo data the site serves (`mock/seed.json`); the seed holds no ready-made block of statistics. Fixed on 18.12.2026 (stage 7.3b.3c); `tests/e2e-web/specs/content-stats.spec.ts` counts them again from the seed by these definitions.

| Label (ru) | Definition |
|------------|------------|
| Инициатив подано | The number of initiatives in any status except `draft` (a draft has not been submitted). |
| На проверке | The number of initiatives in status `moderation_review`. |
| Реализовано | The number of initiatives in status `implemented`. |
| Подписей жителей | The sum of `signatureCount` of the initiatives in status `published` or `implemented`. Rejected initiatives and those not yet published are not counted, and neither are the signatures of initiatives in status `municipal_review` (under review by the municipality): this is the current behaviour; it is decided to count them; the change is a separate step. |

## Pages

| Page | URL |
|------|-----|
| List | `initiatives.html` |
| Detail | `initiative.html?id=p1` |

## Demo IDs

| ID | Notes |
|----|-------|
| p1 | published, collecting signatures |
| p3 | published, with official municipality response |
| p5 | implemented |
| p6 | rejected on moderation (no signature collection) |
| p7 | municipal review |

## The card

- Cover in 16:9 (list and card).
- Data line as in the app: **number · submission date · district**; while signatures are collected also "N days left" / "Last day to sign" / "Signature collection has ended" (from `collectUntil`).
- **Status scale** — the same five steps as in the app: Submission · Moderation · Signature collection · Review · Answer, with the date each step was entered (from `statusHistory`). Implemented closes the scale as success, rejected as danger (at step 2 if rejected on moderation, at step 5 otherwise). The rules live in one module, `apps/public_web/js/petition-timeline.js`, a port of `petition_timeline.dart`; change both together.
- The municipality's text sits under **Official municipality response** for implemented ones and under **Reason for rejection** (as in the app) for rejected ones, on the card and in the list.
- **Signature block and bar** (card and list) only where collection really took place (`hadSignatureCollection`: published, municipal review, implemented, rejected after publication). Rejected on moderation (p6) shows no numbers.

## Signing and registration

- Web is **read-only** for signatures and accounts.
- One **"Get the app"** plate on the card: while signatures are collected it says you can sign in the app after verifying phone and identity; in the other states, that you can follow initiatives and submit your own in the app.
- Download → Resident App mock beta.
- Google Play / App Store buttons are **stubs** until store listings exist (open `download.html#stores`).

## Sharing

On `initiative.html?id=…`:
- Email / WhatsApp / Telegram
- Copy link
- Show / hide QR (points at the same public URL)

Mobile Resident app has the same share + QR on petition detail.

## Admin gate

If `settings.publicPetitionsEnabled` is `false` in seed (or admin disables it in portal), the catalog shows a disabled message.
