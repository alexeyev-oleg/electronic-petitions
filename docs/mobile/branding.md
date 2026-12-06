# G.E.S.H.E.R. Mobile Branding

Unified brand identity for resident and inspector Flutter apps, aligned with the public web platform.

> **06.12.2026 (stage 3.4d):** the apps use the unified style in
> [`docs/design/style.md`](../design/style.md). The earlier table in this file (teal `#00897B`,
> `#F4F7FB`, `#64748B`) described the retired `AppColors` palette; it was wrong after step 3.4a
> and is replaced below. `app_colors.dart` was deleted in 3.4d.

## Brand Name
**G.E.S.H.E.R.** — displayed on splash screens, auth headers, and home-screen labels.

Tagline (localized): **«Ваш голос. Ваш город.»** / *Your voice. Your city.*

## Colors
The brand colours are two: graphite `#2B2B2B` and terracotta `#C6643C`; the full palette (base,
action, status, inverse) and contrast values are in [`docs/design/style.md`](../design/style.md).
In code every colour is a token of `DsColors` / `DsStatus`
(`apps/{resident,inspector}_app/lib/app/theme/design_tokens.dart`, generated from
`shared/design/tokens.json` by `scripts/generate-design-tokens.py`; the file is the same in both
apps). Screens and widgets never write a colour literal; `scripts/check-app-style.sh` (a CI step)
fails on one.

| Token | Hex | Usage |
|-------|-----|--------|
| `DsColors.brand` | `#C6643C` | Terracotta: brand mark, accents, glyph badges, active status dot |
| `DsColors.action` | `#AE5834` | Filled buttons with white text (brand is too light for text) |
| `DsColors.text` / `inverse` | `#2B2B2B` | Titles, graphite splash and launcher background |
| `DsColors.textSecondary` | `#5E5954` | Secondary text |
| `DsColors.bg` / `surface` | `#F4F2EF` / `#FFFFFF` | Screen background, cards |

## Logo Mark
`GesherBrandMark` widget (`lib/core/widgets/gesher_brand_mark.dart`):
- Stylized **G** with terracotta dot
- Wordmark **G.E.S.H.E.R.**
- Optional tagline and inspector badge

Used on splash screens and `AppBrandHeader` (resident auth/about).

## Typography
Rubik (static `ttf` per weight, bundled), set by `AppTheme.build()` from the `DsText` scale
(`DsText.byTextThemeSlot` maps each style to a Material `TextTheme` slot). Arabic running text
gets line height 1.7 (`DsFont.arabicLineHeight`) through `AppTheme.build(arabicText: true)`.
Screens use theme text styles, not font weights or sizes of their own.

## Launch / Splash
- In-app splash: graphite background + `GesherBrandMark` (inverted)
- Android native launch: `@color/launch_background` (`#2B2B2B`)

## App Labels
Launcher label only (approved by Oleg, 26.11.2026): long names were cut to "G.E.S.H.E..." under the icon. The internal app name, `applicationId` / bundle id and in-app titles do not change.

| App | Label |
|-----|-------|
| Resident | `GESHER` on every language (Android `android:label`, iOS `CFBundleDisplayName`) |
| Inspector | follows the phone language: `Inspector` (default, en and any other), ru `Инспектор`, he `מפקח`, ar `مفتش` |

Inspector Android: `@string/app_name` in `res/values`, `values-ru`, `values-iw` and `values-he` (same text; `iw` is the old Hebrew code), `values-ar`. Inspector iOS: `CFBundleDisplayName` in `Runner/{en,ru,he,ar}.lproj/InfoPlist.strings` (registered in the Xcode project, `knownRegions` ru/he/ar added); `Info.plist` holds the default `Inspector`. The he and ar names are machine translations: a native speaker checks them before the pilot.

## Launcher Icons
1. Sources: `shared/brand/app-icon-{resident,inspector}[-foreground].svg` - letter G (Rubik Bold, outlines) + terracotta stone; resident variant A (light), inspector variant B (graphite). Decision of Oleg, 25.11.2026. Details: `shared/brand/README.md`
2. PNG and iOS: `python3 scripts/generate-gesher-app-icon.py`
3. Android: `python3 scripts/apply-android-launcher-icons.py` (adaptive foreground inside the 66 dp safe circle + legacy icons)
4. Build scripts run both before `flutter build apk`

## Beta Banner
Mock/dev flavors show a corner banner with flavor name (`MOCK`, etc.).

## Design System Reference
See `docs/mobile/design-system.md` for component inventory.
