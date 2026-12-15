# Inspector Triage in the Inspector App

## What You Can Do in This Stage
In the current inspector app mock build, staff can:
- sign in with mock staff credentials
- open the enforcement triage queue
- filter reports by status and trust level
- review report evidence and geo-trust warnings
- record inspector actions with OTP confirmation
- persist action results locally until backend integration

## Beta Notes
- This is a **mock staff app** — no backend, no legally binding outcomes.
- Staff OTP for protected actions: **`123456`**
- Demo report IDs (`e1`, `e2`, `e3`) align with resident violation reporting seed data.
- The photo of `e1` is a demo picture from the app; real uploads are not connected.

## Sign In
1. Open the Inspector App (`main_mock.dart` flavor).
2. Enter staff email: `inspector@haifa.mock`
3. Enter password: `inspector123`
4. Tap **Sign in**.

Session persists on device until **Sign out** (the **⋮** menu in the top bar of the home screen). Help and FAQ: the **?** icon next to the language button. At the bottom of the help screen is `Accessibility statement` (what was done and checked, known limits, how to report a problem, the accessibility coordinator; a link opens the statement of the website in the browser).

## Open the Triage Queue
1. From the inspector home screen, tap the row **New reports** ("N waiting for review") or a tile: **New reports** opens the whole queue, **Location not confirmed** opens it with the filter "Location not confirmed".
2. Review the queue counter and report cards. The queue holds only open reports (status triage or review required). A report that was sent to a field visit, closed as "not confirmed" or merged leaves the queue; the counter above the list is the number of its rows.
3. Tap a report to open its detail screen.

## Filter the Queue
### Status filters
- **All**
- **Triage**
- **Review required**

### Trust filters
- **All trust**
- **Standard trust**
- **Location not confirmed**

Combine filters to narrow the queue. Empty results mean no report matches both selected filters. The filter chips wrap onto the next line on a narrow screen, none is cut off.

### Numbers on the home screen
Four tiles of one width. Each one opens its own list with the filter it counts, and its number is the number of rows of that list: **New reports** = the queue with the filters "All"; **Location not confirmed** = the queue with the filter "Location not confirmed"; **Visit scheduled** = the field visits "Assigned"; **Visits completed** = the field visits "Completed". Under the tiles two rows: **New reports** ("N waiting for review", the number of all rows of the queue) and **My field visits** ("N assigned, M on site", the rows of the filters "Assigned" and "On site").

## Review a Report
The detail screen shows:
- title, status, and description
- the photo, when the report has one (tap it to see it full screen; the cross closes it)
- the address in its own card; the **Route** button is there only when the report has coordinates (see "Route" below)
- trust level and submission time
- geo mismatch banner when manual address review is required
- inspector action buttons while the report is still open

## Route
**Route** (the address card, the field visit card and the link in the field visits list) hands the coordinates of the report to the navigation app. Android offers the installed apps (for example Waze or Google Maps); if there is none, the map opens in the browser; if that fails too, the app says it could not open the route. A report without coordinates has no Route button. Nothing is sent before you press it.

## Record Inspector Actions
Protected actions require staff OTP **`123456`**. A wrong code is shown under the code field inside the confirmation sheet; the sheet stays open.

### From triage or review status
- **Mark as not confirmed** — closes the report as not confirmed
- **Merge with another report** — enter the number of the report (the field is empty, the hint shows an example, an empty field is refused in the window); the action note is saved
- **Dispatch field task** — moves report to dispatch status

### After dispatch
- **Record warning**
- **Record fine**
- **Close with no action**

When a report reaches a closed status (`invalid`, `merged`, or any `validated_*` outcome), action buttons are hidden.

## Demo Report IDs (shared with Resident App)
| ID | Title | Typical use in demo |
|----|-------|---------------------|
| `e1` | Illegal parking across sidewalk | standard trust + photo + Route |
| `e2` | Possible illegal dumping | low geo confidence, no coordinates (no Route) |
| `e3` | Blocked fire lane | additional triage item |

## What Will Change Later
- backend-connected inspector authentication and device binding
- real media download from secure storage
- supervisor escalation and audit export
- shared live queue with resident submissions in real time
- separate dispatch task tracking screen

See also: `docs/mobile/build-inspector-apk.md`, `docs/mobile/mock-demo-data.md`
