# Reporting a Violation

## What This Flow Is For
The violation reporting flow is intended for cases where a resident wants to report a possible municipal violation, for example:
- blocked sidewalk
- illegal parking
- dumping or nuisance issues
- other reportable municipal violations

## What You Can Do in This Stage
In the current mobile stage, the flow lets the resident:
- create a violation report
- add a title and description
- capture device geolocation
- attach photo and video evidence from camera or gallery
- confirm location on a map preview before evidence review
- flag that automatic location may be inaccurate
- provide a manual address
- review the evidence summary before sending

## Why the App May Ask for a Manual Address
Sometimes device geodata may be inaccurate or mismatched, for example when coordinates are redirected outside the expected service area.

In this case, the app asks the user to confirm the location manually.
This helps preserve the quality of the report and prepare it for later review.

## Reporting Flow
1. Tap `+` in the bottom menu and choose `Violation report`.
2. Enter the report title.
3. Enter the report description.
4. Tap `Use current location`. The screen says `Location detected` and the accuracy when known (`±25 m`); coordinates are not shown to the resident, the inspector still sees them.
5. Attach photos or videos if available: four tiles of equal width, two in a row, and a counter `0 / 5`, up to **5 files total**; at the limit the buttons turn grey and a line says `Maximum added: 5`.
6. If location may be inaccurate, enable the mismatch option or follow the automatic mismatch warning.
7. Enter the manual address when required. If you tap review without it, the red error `Please enter the address manually.` replaces the hint under the field.
8. Tap review and confirm the location on the map preview. It says `Location detected (±25 m)` when the accuracy is known.
9. Open the evidence review step.
10. Review the summary and submit the report.

After sending, the card of the new report opens in the `Requests` tab and `Back` leads to the `Requests` list; the form, the location screen and the summary do not stay in the history (since 4.7b-fix; before, the app opened the `Violations` filter). The report is in `My requests` → `Violations`. To start a report quickly, use `Report a Violation` under `Quick actions` on `Home`.

## Titles and Attachments
- The title of the form wraps onto two lines without an ellipsis only in Russian (`Создать сообщение о нарушении`); in English, Hebrew and Arabic it fits on one line (checked at 360 dp). The complaint form title fits on one line in every language.
- Screen titles in the app bar never end with an ellipsis (since 4.7a): a long title wraps onto a second line. At 360 dp this happens only in Russian, on four screens: `Подтверждение телефона`, `Сообщение о нарушении` (the violation report card), `Создать сообщение о нарушении` and `Контакты и обратная связь`. The text is never shortened.
- With `The location may be inaccurate` on, the hint under `Address` is shown in full, wrapped onto several lines, without an ellipsis (all four languages, 360 dp).
- `This location seems to be outside the city` appears only when the captured point lies outside the city boundary. The `The location may be inaccurate` switch only makes the address required; it never triggers this message.
- The delete button on an attached photo or video sits on the end edge of the tile: right in English and Russian, left in Hebrew and Arabic.
- Title, description and address are laid out in the direction of their own content.

## The Report Card After Sending
The card shows the title, `Submission date: 12/11/2026` with the status chip (no date line when the record has none; there is no public number yet), one sentence on what the current status means, the description, the place, the photos and videos in a gallery (when there are any) and the reliability line. The hint `Please enter the address manually` is **not** shown on a sent report: it is needed only before sending. The line `Location is approximate` stays.

## Evidence Review
Before final submission, the review screen shows:
- report title
- description
- map preview with the address, or `Location detected` (no coordinates shown)
- report reliability in words: `Standard` or `Location is approximate` (never the internal code)
- attached photo and video previews
- whether geo confidence is standard or low

## Beta Notes
- Reports still use mock repositories in beta builds.
- Media files remain on the device until backend upload is connected.
- iOS requires microphone permission when recording video evidence.
- Demo report IDs `e1`, `e2`, and `e3` also appear in the Inspector App triage queue for end-to-end mock review. See `docs/mobile/mock-demo-data.md`.
