# Before the real launch (public site, staff portal, apps)

The public site, the staff portal and both apps are a demo. Before they are opened to real residents and staff, close the points below (accessibility, privacy; the sections "Staff portal" and "Inspector app" cover those two). The accessibility statement (`accessibility.html`) already tells the reader which of the accessibility points are still open.

## Accessibility statement and legal basis

Basis: Israeli Standard IS 5568 = WCAG 2.0 level AA with national changes (success criterion 2.4.10 is mandatory, 3.1.2 does not apply); the regulations require a visible accessibility statement and an accessibility coordinator. The site is checked against WCAG 2.0 AA, not 2.1 or 2.2.

Open points ("to be confirmed" in the statement; text lives in `apps/public_web/js/accessibility-content.js`, four languages, search for `fields:`):

1. **Accessibility coordinator**: name, phone and e-mail (3 fields in the "Accessibility coordinator" section).
2. **Ways to report a problem**: contact e-mail and phone for accessibility requests (2 fields in "How to report a problem or ask for help").
3. **Date of the statement**: update `date` in the same file after every change of the site's accessibility, and after the checks below.
4. **Audit by a certified accessibility specialist** (מורשה נגישות): the site has been checked by the team with axe, a contrast scan and keyboard/zoom tests only. A certified check is needed before launch; record its date and result in the statement.
5. **Screen-reader check**: not done yet and the statement says so under "Known limitations". Check with NVDA or JAWS (Windows) and VoiceOver (iOS/macOS) in Hebrew and Russian, then update "How it was checked" and remove the limitation.
6. **Apps**: the resident app and the inspector app have their own statements (stage 6.1: resident app, Settings > Accessibility statement; inspector app, Help > Accessibility statement), in four languages, with the same open points as the site: coordinator (3 fields) and ways to report a problem (2 fields) are "to be confirmed"; texts are in the `a11yStmt*` strings of `app_localizations.dart` of each app; the date is the `a11yStmtDate` string. The apps are Android only, there is no iOS version yet, and the statements say that no screen-reader check has been done (check with TalkBack on a real phone, then update "How it was checked" and the limitation). When the contacts are known, fill the same details in the site statement and in both apps; the staff web portal has no statement yet.

When a point is closed, replace the `fields` row by real text and delete the corresponding limitation; the page then shows no "to be confirmed" chips and the warning banner should be removed (`pending-notice` in `accessibility.js`) — the test `specs/accessibility.spec.ts` must be changed with it.

## Staff portal

1. **Hebrew and Arabic**: the portal wording (apps/admin_web/js/i18n.js) and the four-language demo data are machine-produced. Native speakers must read them before the pilot; change the glossary (`docs/content/glossary.md`) first, then the dictionary.
2. **Accessibility statement**: the staff portal has none yet; it must be written in four languages, together with the certified audit and the screen-reader check (points 4 and 5 of "Accessibility statement and legal basis").
3. **Link «Открыть на карте» (Google Maps)**: on the complaint and violation cards the link opens `https://www.google.com/maps/search/?api=1&query=<lat>,<lon>` in a new tab. The coordinates of the report are passed to Google when the staff member presses it (nothing is loaded before). Say so in the staff privacy notice, or replace the link by the city's own map.

## Inspector app

1. **"Route" button**: it passes the coordinates of the chosen report to the navigation app the inspector picks, only when the inspector presses it. The fallback is Google Maps in the browser (`https://www.google.com/maps/search/?api=1&query=<lat>,<lon>`), so Google receives the coordinates in that case. Say so in the privacy notice for staff, or drop the fallback.

## Privacy

1. **QR code on the initiative page**: "Show QR code" loads the picture from an external service (`api.qrserver.com`, built in `apps/public_web/js/app-cta.js`), so the address of the initiative page is sent to a third party when the button is used. `privacy.html` does not mention it. Before launch either draw the QR code on the site itself (no external request), or name the service and what it receives in the privacy policy.

## Related

- `docs/web/public-web-roadmap.md` (stage 5.4)
- `tests/e2e-web/specs/accessibility.spec.ts`
