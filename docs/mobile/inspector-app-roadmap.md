# Inspector App Roadmap

## Purpose

Flutter mobile app for the `inspector` role:
- review enforcement trust score and evidence
- triage citizen reports
- dispatch field tasks
- record validated outcomes

First delivery is **mock-only** (no backend), aligned with the resident app beta approach.

## Stage Plan

### `I1` Scaffold and mock staff login (completed)
- new Flutter app at `apps/inspector_app`
- mock entrypoint `lib/main_mock.dart`
- civic inspector theme and app shell
- mock staff login with persisted session
- home workspace with navigation to triage
- localization baseline (`en`, `he`, `ru`, `ar`)

Exit criteria:
- inspector can sign in with mock credentials and reach a home shell
- session survives app restart until sign out

### `I2` Triage queue (completed)
- mock enforcement triage queue with seed reports (`e1`, `e2`, `e3`)
- status filters: all, triage, review required
- trust filters: all, standard, low geo confidence
- report detail with location, trust, geo mismatch banner, and evidence preview

Exit criteria:
- inspector can browse filtered queue and open report evidence locally

### `I3` Inspector actions (completed)
- triage actions: invalid, merge, dispatch field task
- validated outcomes: warning, fine, no action (after dispatch)
- staff OTP confirmation sheet (`123456` in mock mode)
- action notes persisted in mock store with updated status

Exit criteria:
- inspector can close or advance a report locally with auditable confirmation UX

### `I4` Docs and APK polish (completed)
- inspector triage user guide
- inspector APK build guide
- shared mock demo data doc aligned with resident enforcement seed (`e1`–`e3`)
- resident enforcement seed updated with `e3` for cross-app demo parity

Exit criteria:
- inspector mock workflow is documented end-to-end
- APK build path and credentials are documented

### `I5` Field dispatch queue (completed)
- dispatch queue screen with filters: assigned / in field / completed
- field task detail with supervisor note (`oversightNote`)
- actions: start field visit, validated outcomes (OTP `123456`)
- home navigation + mock snapshot import reloads dispatch queue
- `docs/mobile/user-guides/inspector-dispatch.md`

Exit criteria:
- inspector can process `e4` from dispatch through validated outcome in mock mode

### `I6` Inspector polish for live demo (completed)
- home queue KPI chips from live mock reports (triage, trust, dispatch)
- G.E.S.H.E.R. brand header and Help / FAQ screen
- semantics on primary home actions and mock import
- demo sync guidance aligned with staff export workflow

Exit criteria:
- inspector home is demo-ready without extra narration
- FAQ covers OTP, triage, dispatch, and snapshot import
- Accessibility statement at the bottom of the help screen (stage 6.1, 14.12.2026), four languages; details to be confirmed are marked

### Stage 6.6: inspector app per mockup (15.12.2026)
- home: four tiles of one width (2 x 2), each opens its list with the filter it counts (number = rows of that list);
  two link rows: "New reports: N waiting for review" and "My field visits: N assigned, M on site" with the correct
  verb form in ru and he; the tiles have the name "number, caption" and are at least 96 dp tall
- report card: photo block only when the demo data has a cover image (only `e1`; tap = full screen with a close
  button, description in four languages); the address in its own card with the "Route" button, only when the
  report has coordinates (`e2` has none)
- "Route": one button. It hands `geo:<lat>,<lon>?q=<lat>,<lon>(<address>)` to the system, Android offers the
  installed navigation apps (Waze, Google Maps, Moovit ...); no separate Waze button. If no app opened the geo
  link, the web map `https://www.google.com/maps/search/?api=1&query=<lat>,<lon>` opens; if that failed too,
  a message in the snack bar. Android `<queries>` has the `geo` scheme. Nothing is sent before the press.
  (This replaces the Waze backlog idea below.)
- field visits list: "Field visits: N" instead of "Reports in queue: N", filter chips with numbers, a "Route"
  link in the card of a visit with coordinates
- merge window: no ready-made technical text; the hint shows an example ("For example, 104"); an empty
  field is refused inside the window
- `pubspec.yaml` packs only the picture the app shows (`e1`, 34 KB), not the whole `assets/mock/media/` (548 KB); a new `coverImage` of an enforcement report needs its line in `pubspec.yaml` (a test checks it)
- the photo gallery with video placeholders (`mock://` attachments) is removed: the demo data has no real
  attachments; `coverImage` is the only picture

## Backlog (not scheduled, recorded 06.12.2026)

Ideas the owner asked to keep; none has a stage or a date yet.

### Navigate to the incident in Waze (done in stage 6.6 as the "Route" button, see above)
- on the field task detail (and, if it fits, on the triage report detail) a real
  button "Navigate" (not a text link): one tap opens Waze and starts the route to the
  incident location, no extra confirmation step (owner's wish, 06.12.2026)
- design: the button's look and place need a mockup approved by the owner before
  implementation; not drawn yet
- location comes from the report coordinates (`latitude` / `longitude`); when the
  report has no coordinates or `geoMismatch` is set, the button is hidden or disabled
  with a reason, and the text `locationLabel` is not used as a route target
- under the button: deep link `https://waze.com/ul?ll=<lat>,<lng>&navigate=yes`; if Waze is not installed
  the link falls back to the Waze web page or the platform map app (decide at planning)
- needs: a URL-launcher dependency, Android package visibility for `waze.com` / `waze://`,
  iOS `LSApplicationQueriesSchemes`, strings in ru / en / he / ar, a test for the
  link builder, a line in `inspector-dispatch.md`
- open questions: which screens get the button; behaviour for mock data without coordinates

## Mock Credentials

| Field | Value |
|-------|-------|
| Email | `inspector@haifa.mock` |
| Password | `inspector123` |
| Action OTP | `123456` |

## Screen Inventory

- splash
- staff login
- inspector home
- triage queue
- triage report detail (actions + evidence)
- field dispatch queue
- field task detail (visit + validated outcomes)

## Related Docs

- `docs/mobile/user-guides/inspector-triage.md`
- `docs/mobile/user-guides/inspector-dispatch.md`
- `docs/mobile/build-inspector-apk.md`
- `docs/mobile/mock-demo-data.md`
