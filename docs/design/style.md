# G.E.S.H.E.R. — Unified Style

One visual style for all four clients: public site (`apps/public_web`), staff portal
(`apps/admin_web`), resident app and inspector app. Approved by the product owner on
23.11.2026 (stage 3, step 3.1); the inverse-surface tokens, `scrim` and the banner were added
the same day from the step 3.3 plan. The two web clients follow this file (step 3.3, the old
compatibility layer `tokens.css` was removed in step 3.3d, 24.11.2026). The mobile apps got the base in step 3.4a
(theme, Rubik, status colours) and their screens moved in 3.4b (resident) and 3.4c (inspector,
04.12.2026). **Step 3.4 is closed (3.4d, 06.12.2026):** the temporary adapter `AppColors` is
deleted, and `scripts/check-app-style.sh` guards the apps. `docs/mobile/design-system.md` and
`docs/mobile/branding.md` describe the current state.

Source of the brand: `shared/brand/source/` (brand guide — graphite `#2B2B2B`, terracotta
`#C6643C`, warm grey palette strip). Light theme only; a dark theme is postponed (decision of
23.11.2026).

Rules that hold everywhere:

- Normal text contrast is at least 4.5:1, large text (≥ 24 px, or ≥ 19 px bold) at least 3:1,
  input borders and meaningful graphics at least 3:1 (WCAG 2.x AA, the base of IS 5568).
- Components take colours, sizes and spacing from tokens only. A new value needs the owner's OK
  and an entry in this file first.
- Hero text of the public site (stage 5.2) lies on a `surface` card with a `border`; the Haifa drawing fades into it
  on the text side. The dark "Impact together" card uses `inverse` with `onInverse`, `onInverseMuted` and
  `brandOnInverse` for the icons (pairs are in the token contrast check).
- Status colour never stands alone: every status chip carries its text label.
- Menu paths in texts (Settings › Demo data) use a chevron with spaces, never an arrow: Rubik has
  no arrows. ru/en write « › »; he/ar write « ‹ » (U+2039), because bidi does not mirror the
  chevron inside running text and « › » would point backwards when read right to left.

## Colours

### Base

| Token | Hex | Use | Contrast |
|---|---|---|---|
| `text` | `#2B2B2B` | Main text, titles, icons on light surfaces | 12.67 on `bg`, 14.16 on `surface` |
| `textSecondary` | `#5E5954` | Secondary text, hints, metadata | 6.20 on `bg`, 6.92 on `surface` |
| `bg` | `#F4F2EF` | Page and screen background | — |
| `surface` | `#FFFFFF` | Cards, inputs, header, sheets | — |
| `border` | `#E4E0DA` | Dividers, card outlines, progress track (decorative) | — |
| `borderStrong` | `#8A847D` | Input and secondary-button borders | 3.70 on `surface` (≥ 3) |
| `focus` | `#2B2B2B` | Focus ring: 2 px outline, 2 px offset | — |
| `error` | `#B3261E` | Error text and the 2 px border of an invalid field | 6.54 on `surface` |
| `inverse` | `#2B2B2B` | Dark bands: site footer, splash | — |
| `onInverse` | `#FFFFFF` | Text on `inverse` | 14.16 |
| `brandOnInverse` | `#E7A27F` | Terracotta accents on `inverse` | 6.66 |
| `onInverseMuted` | `#C9C5C0` | Secondary text on `inverse` (footer links, staff sidebar); replaces all translucent whites | 8.25 |
| `onInverseLine` | `rgba(255,255,255,.12)` | Dividers, borders and hover fill on `inverse` (decorative) | — |
| `errorOnInverse` | `#FFB4A8` | Error text on `inverse` (staff sign-in) | 8.32 |
| `scrim` | `rgba(43,43,43,.45)` | Backdrop under modals and sheets | — |

### Terracotta

The brand terracotta `#C6643C` fails 4.5:1 under white text (3.97), so it is split by role.

| Token | Hex | Use | Contrast |
|---|---|---|---|
| `brand` | `#C6643C` | Graphics only: logo dots, icons, progress fill, selected borders, active nav indicator. Never text, never a fill under text | 3.97 on `surface`, 3.55 on `bg` (graphics ≥ 3) |
| `action` | `#AE5834` | Filled buttons with white text (primary action, central "+" in the app) | white on it 4.95 |
| `actionPressed` | `#9A4B2B` | Hover / pressed state of `action` | white on it 6.15 |
| `onAction` | `#FFFFFF` | Text and icons on `action` | — |
| `link` | `#9A4B2B` | Terracotta-coloured text: links, text buttons | 5.50 on `bg`, 6.15 on `surface` |
| `brandTint` | `#F8E6DC` | Selected filter chip background (with 1 px `brand` border and `text` label) | `text` on it 11.69 |

Removed: cold slate greys of the apps (`#F4F7FB`, `#D7E0EA`, `#64748B`), the teal secondary
`#00897B`, web `#F5F5F5` / `#E8E8E8` / `#6B6B6B`, the old terracotta-dark `#A85330`.

### Statuses

Five meanings, the same in every client: dark text on a light tint, plus a dot.

| Meaning | `fg` | `bg` | `dot` | Contrast | Status keys |
|---|---|---|---|---|---|
| `neutral` | `#4A4641` | `#ECE9E4` | `#8A847D` | 7.73 | `draft`, `merged`, `merged_with_existing_case`, `validated_no_action`, identity `not_started` |
| `review` | `#7A4B00` | `#FBEED3` | `#D9900F` | 6.45 | `moderation_review`, `municipal_review`, `triage`, `review_required`, `submitted`, `submitted_with_media`, identity `pending`, `manual_review` |
| `active` | `#8F4022` | `#F8E6DC` | `#C6643C` | 5.93 | `published`, `in_progress`, `dispatch_task`, `field_in_progress` |
| `success` | `#1E6A41` | `#E2F1E7` | `#2F8F5B` | 5.63 | `implemented`, `resolved`, `validated`, `validated_warning`, `validated_fine`, identity `approved` |
| `danger` | `#A3261D` | `#FBE5E2` | `#C8382C` | 6.10 | `rejected` (initiative and identity), `invalid` |

The `dot` is decorative: the label always carries the meaning, so the dot has no contrast
threshold (`review` dot on its tint is 2.30). Status labels come from `docs/content/glossary.md`. A status key missing from this table
falls back to `neutral` and must be added here.

## Typography

**Font: Rubik** (SIL Open Font License 1.1). One family covers Latin, Cyrillic, Hebrew and
Arabic, so line heights and stroke weights match across all four languages.

- Weights: 400, 500, 600, 700. Nothing lighter.
- Files are stored in the repository next to their `OFL.txt` — never loaded from Google Fonts
  or another CDN (privacy, offline demo). Web: `woff2`; Flutter: static `ttf` per weight as
  font assets.
- Fallback stack (web): `"Rubik", system-ui, -apple-system, "Segoe UI", Roboto, sans-serif`.
- Arabic running text gets line-height 1.7 (the scale below is tuned for Latin, Cyrillic and
  Hebrew).
- No text below 12 px anywhere. 12 px is for captions only (dates, language tags), never for
  body copy.

| Token | Size / line | Weight | Use | Flutter `TextTheme` |
|---|---|---|---|---|
| `display` | clamp(32 px, 5vw, 48 px) / 1.15 | 600 | Public site hero only | — |
| `title` | 28 / 36 | 600 | Screen and page title | `headlineSmall` |
| `section` | 22 / 30 | 600 | Section heading | `titleLarge` |
| `cardTitle` | 18 / 26 | 600 | Card and list-item title | `titleMedium` |
| `body` | 16 / 24 | 400 | Main text | `bodyLarge` |
| `bodySmall` | 14 / 20 | 400 | Secondary text, metadata | `bodyMedium` |
| `label` | 14 / 20 | 500 | Chips, field labels, small buttons | `labelLarge` |
| `button` | 16 / 20 | 500 | Regular buttons | (button theme) |
| `caption` | 12 / 16 | 500, letter-spacing 0.06em when uppercase | Dates, language tags | `labelSmall` |

## Spacing, radius, size

Spacing (4 px step): `xxs` 4 · `xs` 8 · `sm` 12 · `md` 16 · `lg` 24 · `xl` 32 · `2xl` 48.

Radius: `sm` 8 (inputs) · `md` 12 (buttons) · `lg` 16 (cards, sheets) · `pill` 999 (chips,
filters).

Shadow: `sm` `0 2px 8px rgba(43,43,43,.06)` (cards) · `md` `0 8px 24px rgba(43,43,43,.08)`
(menus, sheets).

Touch targets: at least 44 × 44 px on the web and 48 × 48 dp in the apps, including chips,
filters and icon buttons. Regular buttons and inputs are 48 high; small buttons 44.

The 44 px on the web is our own rule (token `--g-size-touch-web`), stricter than WCAG 2.5.8 (AA, 24 px) and
equal to WCAG 2.5.5 (AAA). It applies to every control, footer and menu links and the question line of an
FAQ item included. The only exception is a link inside a sentence. Tests: `docs/ci.md`, "Tap target size".

## Components

- **Primary button:** `action` fill, `onAction` text, radius `md`; pressed `actionPressed`.
  One primary button per screen area.
- **Round "+" of the app menu:** `action` fill (not the lighter `brand`), white `+`: it is a button, and buttons use `action`.
- **Secondary button:** `surface` fill, 1 px `borderStrong`, `text` label.
- **Text button / link:** `link` colour, underlined on the web.
- **Filter chip:** unselected — `surface`, 1 px `borderStrong`, `text`; selected — `brandTint`,
  1 px `brand`, `text` label and a check icon (SVG on the web, `Icons.check` in the apps —
  Rubik has no ✓ glyph, a text character would fall back to a system font).
- **Status chip:** `fg` / `bg` / `dot` of its meaning, no border, label always present.
- **Input:** `surface`, 1 px `borderStrong`, radius `sm`, label above the field (never
  placeholder-only); error — 2 px `error` border and the message under the field in `error`.
- **Progress bar:** track `border`, fill `brand`, 8 high, radius `pill`; fills from the start
  side (right in Hebrew and Arabic).
- **Banner:** informational — `brandTint` fill, 1 px `brand` border; warning — status
  `review.bg` fill, 1 px `review.dot` border; neutral — status `neutral.bg` fill, 1 px `border`.
  Text is `text` in all three (11.69, 12.32 and 11.69). Radius `md`.
- **KPI (queue counters):** desktop — grid of cards, 4 columns (4 + 3 for seven). Up to 600 px — a
  list of rows on one `surface` (1 px `border`, radius `md`, no per-row frame), rows at least 56 high
  split by a 1 px `border`; the number first (`section` size, tabular-nums, fixed-width column),
  the caption after it in `body` size and `text` colour, wrapping by whole words. Logical
  properties only, so Hebrew and Arabic mirror. Not clickable.
- **Header:** solid `surface`, no translucency.
- **Focus:** every interactive element shows the `focus` ring on keyboard focus.

## Web: single source and its check

In `apps/public_web` and `apps/admin_web` the only source of colours, sizes, spacing and the font
is `css/design-tokens.css` (generated from `shared/design/tokens.json`); there is no other token
file. `scripts/check-web-style.sh` (a CI step) fails on a raw colour in other CSS, on `style=` in
HTML/JS, on a `font-family` that is not a `--g-font-*` token or `inherit`, and on any `tokens.css`.
The only exception is the progress-bar fill, `style="width:N%"`, because the width is data.
`kbd`, `code` and similar elements take `font-family: inherit` (Rubik), never a monospace stack.

## Apps: single source and its check

In `apps/resident_app` and `apps/inspector_app` the only source of colours, status colours, text
styles, spacing, radii and sizes is `lib/app/theme/design_tokens.dart` (generated from
`shared/design/tokens.json`; the same file in both apps). `scripts/check-app-style.sh` (a CI step)
scans `lib/` except `lib/app/theme/**` and fails with `file:line` on colour literals (`Color(0x...)`, `Color.fromARGB(`, `Color.fromRGBO(`, `Color.from(`), any
`Colors.*`, `BorderRadius.circular(<number>)` / `Radius.circular(<number>)`, `FontWeight.wNNN`,
an arrow `→` / `←` inside a string literal (also multi-line), `AppColors` and `AppSpacing`. Calls split over lines are seen; arrows and code in `//` and `/* */` comments are allowed
(they are not interface text). Expressions such as `BorderRadius.circular(size * 0.22)` in the
brand mark are not number literals and pass: they scale with the logo size.

## Visual reference

The interactive sample page (font comparison, palette with live contrast, components in four
languages) is a private artifact of the owner; ask the lead for the link. It is a reference,
not a source: this file wins on any difference.
