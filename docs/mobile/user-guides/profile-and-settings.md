# Profile, Settings and My requests

## Profile
`Profile` in the bottom menu is a short screen:
- **Header.** A round brand mark, your email (the phone number when there is no email) and one badge: `Verified resident` when the email, the phone and the identity check are all passed, otherwise `Verification incomplete`. If the phone is confirmed, it is shown under the email.
- **Three counters.** `Supported` (initiatives you signed), `Created` (your initiatives, drafts included) and `Requests` (complaints plus violation reports). Each number equals the rows of the list it opens. A tap on a counter opens that list: `Supported` opens `Initiatives` with the filter `Supported by me`, `Created` opens `My requests` with `Initiatives`, `Requests` opens `My requests` with both `Complaints` and `Violations` selected (complaints and violation reports together). If you have not supported anything yet, `Supported by me` says so and offers `Browse initiatives`, which returns the list to `All`.
- **Verification.** Shown only while something is not passed: the next step and one button, `Verify phone` or `Start identity check`. It is the same rule as on an initiative card. When everything is passed, the block disappears. A waiting email confirmation is shown as a note without a button.
- **Notifications.** The three latest notifications in the same row as on the notifications screen (kind icon, title, date, a dot while unread, a chevron when there is a link; no text); `See all` opens the notifications screen, a tap on one acts as it does there (marks it as read and opens its card). With no notifications you see one line, `No notifications yet`.

The gear in the top corner opens `Settings`.

## Settings
- `Language`: English, Hebrew, Russian, Arabic. The app switches at once, right-to-left included.
- `Notification preferences`: email and push switches (UI-level in the beta).
- `Demo mode` (demo build only): sample login code, the simulated list load error, import and export of the demo data.
- `Help and support`, `FAQ`, `About the app`, `Accessibility statement` (what was done and checked for accessibility, the known limits, how to report a problem and the accessibility coordinator; contacts not known yet are marked `to be confirmed`; a link at the bottom opens the statement of the website in the browser), `Contact & feedback` (the site address at the bottom, shown on one line without `https://` and without the closing slash, is a link to the full address that opens in the browser, like `Open the site` in onboarding).
- `Log out` at the bottom.

## My requests
The `My requests` tab is one list of everything you created: initiatives, complaints and violation reports. The newest change is on top.
- Filters: `All`, `Initiatives`, `Complaints`, `Violations`.
- A card shows the icon of its kind, the title, the status chip and the date of the last change (records without a date go last).
- A tap opens the card of that kind. A draft opens the creation wizard on the step where you saved it.
- An empty filter shows one sentence and a button to create that kind (for `All`, the same choice as the `+` button).

## Beta Notes
- Some preferences may currently act as UI-level settings only.
- Real backend-linked profile synchronization may be added later.
