# Petitions in the Resident App

## What You Can Do in This Stage
In the current resident app stage, the petitions section lets you:
- browse petitions
- search petitions by title or summary
- filter by status (all, published, in review, draft)
- open petition details
- create a petition draft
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
3. Tap a filter chip: `All`, `Published`, `Under review`, or `Draft`.
4. Tap a petition to open its details.

## View Petition Details
The card shows, from top to bottom:
- a header with `Back` and `Share`; the QR code is inside the share sheet
- the cover (16:9, full width) with the category on a solid label; no cover means no picture
- the title, the line `No. 2026-0001 · Submitted 03.11.2026` with the status chip, and the district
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
1. Tap `+` in the bottom menu and choose `Initiative`.
2. Enter a petition title.
3. Enter a short summary.
4. Optionally attach up to **5 files total**:
   - photos from camera or gallery
   - documents: PDF, Word (`.doc`/`.docx`), Excel (`.xls`/`.xlsx`)
5. Video attachments are **not** supported in petitions.
6. Save the draft.

The attachment counter shows `current / 5`. When the limit is reached, add buttons are disabled.

## My Petitions
Tap `My requests` in the bottom menu, then `My initiatives`, to review petitions created by the current user in the beta flow.

## What Will Change Later
In later stages, the petitions flow will be expanded with:
- backend-connected moderation and publication
- server-side file upload and virus scanning
- legally binding signature rules
- richer status history and official municipality responses
