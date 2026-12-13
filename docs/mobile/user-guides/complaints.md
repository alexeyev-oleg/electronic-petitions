# Complaints in the Resident App

## What You Can Do in This Stage
In the current mobile stage, the complaints section lets residents:
- browse complaints
- open complaint details
- create a complaint
- capture device geolocation
- attach photos and videos from camera or gallery
- confirm location on a map preview before submit
- enter a manual address when geodata may be inaccurate

## Beta Notes
- Complaint data still uses mock repositories in beta builds.
- Photos and videos are stored locally on the device during beta testing.
- If coordinates appear outside the expected Haifa service area, manual address entry is required.
- Camera captures attach simulated EXIF coordinates from the device location when available.

## Browse Complaints
1. Tap `My requests` in the bottom menu, then the `Complaints` filter. To start a complaint quickly, use `Complaint` under `Quick actions` on `Home`.
2. Review the list of complaints.
3. Tap a complaint to open its detail screen.

## Titles and Attachments
- The complaint form title fits on one line in every language. Only the violation report form has a title long enough to wrap (see `violation-reporting.md`).
- The address hint under `Address` (`Please enter the address manually: the photo location may not match it.`) is shown in full on several lines, without an ellipsis.
- The delete button on an attached photo sits on the end edge of the tile: right in English and Russian, left in Hebrew and Arabic.
- Title, description and address are laid out in the direction of their own content.
- If the address is required and you tap submit without it, the red error `Please enter the address manually.` replaces the hint under the field; it is not shown twice and there is no pop-up.

## Create a Complaint
1. Tap `+` in the bottom menu and choose `Complaint`.
2. Enter the complaint title.
3. Enter the complaint description.
4. Tap `Use current location`. The screen says `Location detected` and the accuracy when the phone reports it (`±25 m`); the numbers are not shown. The coordinates stay in the data for the inspector.
5. If prompted, enter a manual address.
6. Attach media with four tiles of equal width, two in a row: `Take photo`, `Choose from gallery`, `Record video`, `Choose video from gallery`. The block is the same as in an initiative: a counter `0 / 5`, up to **5 files total**; at the limit the buttons turn grey (disabled) and a line says `Maximum added: 5`.
7. Tap submit and review the location confirmation screen. It says `Location detected (±25 m)` when the accuracy is known, the same as the form.
8. Confirm the location to finish creating the complaint. The card of the new complaint opens in the `Requests` tab; `Back` leads to the `Requests` list. The form and the location screen do not stay in the history (since 4.7b-fix; before, the app returned to the screen where the form was started).

## What the Detail Screen Shows
- complaint title
- `Submission date: 15/11/2026` with the status chip (no line when the record has no date; the complaint has no public number yet), and under them one sentence on what the current status means, for example `Received. Staff are working out who will handle it.`
- complaint description
- map preview with the address, or `Location detected` when only the device location was given (no coordinates are shown to the resident)
- attached photo and video gallery when media is present

## What Will Change Later
In later stages, the complaint flow will be expanded with:
- backend media upload
- reverse geocoding on a real map provider
- real EXIF geodata extraction from photos
- real status updates from the municipality
