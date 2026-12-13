# Petitions in the Resident App

## What You Can Do in This Stage
In the current resident app stage, the petitions section lets you:
- browse petitions
- search petitions by title or summary
- filter by status (all, published, under review, draft)
- open petition details
- create a petition in four steps, or save it as a draft and finish later
- attach photos and supporting documents to a petition
- review your own petitions
- sign a petition after mock KYC approval

## Beta Notes
- Petition signing uses mock identity verification and OTP `123456`.
- Some petition data comes from mock sources during testing.
- Signature count updates locally until the backend is connected.
- Attachment files are stored locally in mock mode until backend upload is connected.

## Browse and Filter Petitions
1. Tap `Initiatives` in the bottom menu.
2. Use the search field to find petitions by title or summary. The `Find an initiative` field on `Home` opens this tab with the cursor in the search field.
3. Tap a filter chip: `All`, `Published`, `Under review`, `Draft` or `Supported by me`.
4. Tap a petition to open its details.
5. A draft opens in the creation wizard on the step where it was saved. Its title and description are shown in the interface language, as in the list (since 4.7a; before, a demo draft always opened in English). A draft the resident typed is shown exactly as typed, in every language.

The header of `Initiatives` has no buttons: `+` in the bottom menu creates an initiative, and your own initiatives are in `My requests`.

### A row of the list
Each row is a compact card in the style of `Recommended for you` on `Home`:
- a small cover at the start, only when the initiative has one
- the category on a label, the title (up to two lines)
- `128 of 500 signatures` with a bar, only where signatures were collected (published, municipal review, implemented, or rejected after publication). A draft, an initiative on moderation and one rejected on moderation show no signature numbers
- the status chip

## View Petition Details
The card shows, from top to bottom:
- a header with `Back` and `Share`; the QR code is inside the share sheet
- the cover (16:9, full width) with the category on a solid label; no cover means no picture
- the title, the line `No. 2026-0001 · Submitted 03/11/2026` with the status chip (English shows dates as day/month/year with slashes; Russian and Hebrew use dots), and the district. A draft has no submission date: its line reads `No. 2026-0004 · Draft from 15/11/2026`
- the description
- the signatures: `128 of 500 signatures`, the percent and a bar. For a published initiative it also says how many days are left (`23 days left`), `Last day to sign` on the last day, or `Signature collection has ended`. The block is shown only if signatures were collected (published, municipal review, implemented, or rejected after publication); for a draft, an initiative on moderation or one rejected on moderation there is only the link on its own line. The link `More about the status` opens the status screen
- one main block, depending on the state (see below)
- the secondary `Share` button
- attached photos and documents (when present); a photo that is the same file as the cover is not repeated, and with no other attachments the block is absent

### The main block
| State | What you see |
|-------|--------------|
| Published, checks passed | `Support the initiative` (asks for the code `123456` in mock mode) |
| Published, a check is missing | One block: `To support the initiative, verify your phone` or `... complete the identity check`, and the button of the next check. If the e-mail is not confirmed, only the text |
| You supported it | `You supported this initiative` with a check mark, no button |
| Under moderation | `The initiative is being reviewed. Signatures open after publication.` |
| Your draft | `A draft is visible only to you.` |
| Municipal review | `Signatures collected. The municipality is preparing its answer.` |
| Implemented | `Municipality answer` (green) with the official text |
| Rejected | `Reason for rejection` (red) |

Implemented and rejected initiatives never offer signing or ask for checks. If a published initiative already has a municipality answer, it is shown under the main block. The moderator's comment on your own initiative appears as `Moderator comment`.

## Initiative Status
`More about the status` opens the screen `Initiative status`:
- the title and `No. · Submitted ...`
- a vertical scale of five steps: `Submission`, `Moderation`, `Signature collection`, `Review`, `Answer`. A passed step has a filled number, its date and a check mark; the current step is in bold; the steps ahead are grey outlines. The lines between steps mirror in Hebrew and Arabic
- the last step shows the result: `Implemented` (green) or `Rejected` (red). An initiative rejected on moderation stops at step 2, and the later steps stay grey
- under the scale, a block in the colour of the status explains in plain words what is happening and what comes next. A draft says `The draft has not been submitted yet`

The screen has no bottom menu; use `Back` to return to the card.

## Create a Petition
Tap `+` in the bottom menu and choose `Initiative`. The screen has no bottom menu. Under the header `Create an initiative` a row of four circles shows the steps: the current one is filled, passed ones have a check, the next ones are outlined (the row runs right to left in Hebrew and Arabic). Tap a passed circle or the button `Back` at the bottom (or the system back button) to return to the previous step; the arrow in the header leaves the wizard from any step. `Next` looks active only when the step is filled; tapping it earlier shows what is missing under the fields.

1. **Basic information**: the title (up to 120 characters), the category (picked from a list) and the description (up to 1000 characters, with a counter `0/1000`). All three are required.
2. **Location**: the neighbourhood (picked from a list, required), an address or landmark (optional) and the button `Use my location`. If the device is outside the city, the address becomes required: the label loses `(optional)` and a red line asks for the address until one is typed. When you send the initiative with a device location, the same location confirmation as in complaints opens first.
3. **Photos and files**: up to **5 files total**, photos from camera or gallery and documents (PDF, Word `.doc`/`.docx`, Excel `.xls`/`.xlsx`). The first photo becomes the cover. You can go on without a photo. Video is **not** supported in petitions. The add buttons are the same tiles as in a complaint and a violation report: equal, two in a row, the third one (a file) across the whole row. The counter shows `current / 5`; at the limit the add buttons turn grey (disabled) and a line says `Maximum added: 5`.
4. **Review**: a mini-card with the cover, category, title, neighbourhood, description and files. Each block has `Edit` that leads to its step; after the change the button `Next` reads `To review` and returns straight to the review. Below it: what happens next (moderation, publication, signature collection). The button `Send for moderation` creates the initiative with the status `Under review` and opens its card.

### Draft
The arrow in the header, from **any** step, with anything filled in opens a dialog: `Save draft`, `Delete` (in red, it loses the data) or `Keep editing`. The system back button does the same on step 1 and goes one step back on steps 2-4. A saved draft appears in `My requests` → `Initiatives` with the status `Draft`. Tapping it opens the wizard on the step where you saved it, with the fields filled in. Sending a draft keeps its number.

## My Petitions
Tap `My requests` in the bottom menu, then the `Initiatives` filter, to review petitions created by the current user in the beta flow.

## What Will Change Later
In later stages, the petitions flow will be expanded with:
- backend-connected moderation and publication
- server-side file upload and virus scanning
- legally binding signature rules
- richer status history and official municipality responses
