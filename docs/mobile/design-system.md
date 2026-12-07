# Mobile Apps Design System

> **06.12.2026 (stage 3.4d):** this file was rewritten. It used to describe the retired
> `AppColors` palette (teal secondary, `#F4F7FB`, system fonts); that was wrong from step 3.4a.
> The values live in [`docs/design/style.md`](../design/style.md); this file says how the
> apps apply them. It covers both apps: resident and inspector.

## Purpose
One visual style for the resident and the inspector app, shared with the public site and the
staff portal. Light theme only.

## Design Principles
- civic and trustworthy, not playful
- high readability in 4 languages (ru, en, he, ar), RTL-safe layouts
- status is never colour alone: a chip always carries its text
- touch targets at least 48 dp
- components take colours, sizes and spacing from tokens only

## Tokens
`lib/app/theme/design_tokens.dart` is generated from `shared/design/tokens.json` by
`scripts/generate-design-tokens.py` and is identical in both apps. Do not edit it by hand.

| Class | Holds |
|-------|-------|
| `DsColors` | base, brand, action, link, inverse, scrim colours |
| `DsStatus` / `DsStatusColors` | five status meanings (neutral, review, active, success, danger) and the status-key to meaning map |
| `DsFont`, `DsText` | Rubik, the text scale, Arabic line height 1.7, mapping to `TextTheme` slots |
| `DsSpacing` | 4 · 8 · 12 · 16 · 24 · 32 · 48 (`xl2`) |
| `DsRadius` | `sm` 8 · `md` 12 · `lg` 16 · `pill` 999 |
| `DsShadow`, `DsSize` | shadows, touch size 48, control heights, border and focus widths, form max width 420 |

Hand-written files next to it in `lib/app/theme/`:
- `app_theme.dart`: `AppTheme.build({bool arabicText = false})` builds the `ThemeData` from the tokens
  (colour scheme, text theme, inputs, buttons, chips, dialogs); the same file in both apps

`AppColors` and the old palette were removed in 3.4d; `AppSpacing` (a second copy of the `DsSpacing` steps
plus `formMaxWidth`) was removed in 4.1a: spacing comes from `DsSpacing` only, and the form width 420 is
`DsSize.formMaxWidth`.

## Core Components
Resident app, `apps/resident_app/lib/core/widgets/`:
- `AppBrandHeader`, `GesherBrandMark` (graphite G with terracotta stone, also inverted)
- `AppSectionCard`, `AppListItemCard`, `AppFeatureTile` (home tile: glyph badge, title, status chip)
- `AppStatusChip` (colours from `DsStatus`), `AppInfoBanner`
- media and attachments: `AppMediaGallery`, `AppMediaAttachmentEditor`,
  `AppPetitionAttachmentGallery` / `Editor`, `AppLocationMapPreview`
- sheets: `AppSensitiveActionSheet`, `PetitionQrSheet`, `PetitionShareSheet`
- `DemoRibbon`, `AppVersionLine`, `AppListStateView`

Inspector app, `apps/inspector_app/lib/core/widgets/`: the same family plus `AppGlyphBadge`
(terracotta glyph on `brandTint`, 48 dp), `AppInspectorActionSheet` and `LanguageMenuButton`.

## Rules (also in style.md)
- no colour literals, `Colors.*`, numeric radii, `FontWeight.wNNN` or arrows in UI strings
  outside `lib/app/theme/`; `scripts/check-app-style.sh` checks this in CI
- menu paths use a chevron with spaces: ru/en « › », he/ar « ‹ » (Rubik has no arrows)
- the status chip sits at the start edge (`AlignmentDirectional.centerStart`)

## Style check
`scripts/check-app-style.sh` (CI step "App style rules", next to "Web style rules") scans
`apps/{resident,inspector}_app/lib`, except `lib/app/theme/**`, and fails with `file:line` on:
1. colour literals: `Color(0x...)`, `Color.fromARGB(`, `Color.fromRGBO(`, `Color.from(`
2. any `Colors.*`
3. `BorderRadius.circular(<number>)` and `Radius.circular(<number>)`
4. `FontWeight.wNNN`
5. `→` or `←` inside a string literal, including multi-line `'''` / `"""` strings (arrows in comments are allowed)
6. `AppColors` / `app_colors`
7. `AppSpacing` / `app_spacing`

The scanner reads each file whole (calls split over lines are seen, `//` and `/* */` comments are ignored).
A new value needs a token first: change `shared/design/tokens.json`, run the generator.

## RTL / LTR Rules
- use `AlignmentDirectional` / `EdgeInsetsDirectional` instead of left/right
- icons that point (chevrons, back) flip in RTL: use `Icons.chevron_right` as is (its IconData mirrors itself);
  swapping it for `chevron_left` by hand in RTL flipped it twice and pointed it the wrong way in he/ar
  (found on the 4.1b screenshots, fixed in 4.1b v3, 07.12.2026; the stage 3 code had this defect)
- Material localization delegates stay enabled for he/ar
- manual QA for Hebrew and Arabic on auth, home tiles and create/report forms

## Out of Scope
- official municipality logo asset
- dark mode (postponed, decision of 23.11.2026)
- map UI styling, motion system
