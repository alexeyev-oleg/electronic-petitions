# G.E.S.H.E.R. Mobile Branding

Unified brand identity for resident and inspector Flutter apps, aligned with the public web platform.

> **23.11.2026:** the target colours and font (Rubik) are in
> [`docs/design/style.md`](../design/style.md). The colour table below is the current app code
> until stage 3.4; the teal `#00897B`, `#F4F7FB` and `#64748B` are retired there.

## Brand Name
**G.E.S.H.E.R.** — displayed on splash screens, auth headers, and home-screen labels.

Tagline (localized): **«Ваш голос. Ваш город.»** / *Your voice. Your city.*

## Colors
| Token | Hex | Usage |
|-------|-----|--------|
| Terracotta | `#C6643C` | Primary actions, accents, active status |
| Graphite | `#2B2B2B` | Titles, splash background, launcher adaptive bg |
| Secondary | `#00897B` | Complaints / secondary accents |
| Surface muted | `#F4F7FB` | Screen background |
| Text muted | `#64748B` | Secondary body text |

Defined in:
- `apps/resident_app/lib/app/theme/app_colors.dart`
- `apps/inspector_app/lib/app/theme/app_colors.dart`

## Logo Mark
`GesherBrandMark` widget (`lib/core/widgets/gesher_brand_mark.dart`):
- Stylized **G** with terracotta dot
- Wordmark **G.E.S.H.E.R.**
- Optional tagline and inspector badge

Used on splash screens and `AppBrandHeader` (resident auth/about).

## Typography
Material 3 text theme via `AppTheme.build()` — graphite headlines, terracotta primary buttons.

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
