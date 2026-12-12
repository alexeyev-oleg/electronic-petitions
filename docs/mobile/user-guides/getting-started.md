# Getting Started

## What This App Is
The Resident App is the mobile entry point for:
- petitions
- complaints
- municipal violation reports

This version is an early beta focused on testing the user experience and the main flows.

## Beta Notes
- This beta uses simplified registration.
- Sign-in currently works with `email + password`.
- Secure identity verification will be added later.
- Some actions may be test-only until the secure backend flow is enabled.

## Supported Languages
- English
- Hebrew
- Russian
- Arabic

## Language
The first time you open the app, it uses the language of your phone: Hebrew, Arabic, Russian or English. If your phone is set to another language (for example French or Amharic), the app starts in English.

- The language you choose in `Profile` → the gear (`Settings`) → `Language` is saved and always wins over the phone language.
- Until you choose one, the app follows the phone at every launch: change the phone language and the app changes with it.
- Hebrew and Arabic are shown right to left; the layout mirrors with them.

## First Launch
1. Open the app and wait for the splash screen.
2. Swipe through onboarding. The first page shows the mark, the tagline and `Welcome` (the name is not repeated); on every page the card content sits in the vertical middle. On sign-in, registration, `Forgot password` and onboarding the status bar is transparent with dark icons, the same as on the other screens (no grey strip). The language is already the one of your phone; you can change it later in `Settings`.
3. Tap `Get started`.
4. Create an account or sign in.
5. Explore the app with the bottom menu: `Home`, `Initiatives`, `+` (`Create`), `My requests`, `Profile`.
   - `Initiatives`: browse petitions
   - `+`: create an initiative, a complaint, or a violation report
   - `My requests`: your initiatives, complaints, and violation reports
   - `Profile`: your email and verification badge, three counters, the next verification step and the latest notifications; the gear opens `Settings` (language, notification preferences, help, log out)
   - `Home`: the bell (top corner: on the right, on the left in Hebrew and Arabic; a number on it means unread notifications), the search field, the verification reminder, `Recommended for you` (published initiatives with the largest share of collected signatures, `All` opens `Initiatives`) and `Quick actions` (create an initiative, `My requests`, report a violation, complaint)
   - `Notifications`: the bell on `Home`

On later launches, onboarding is skipped and the app goes directly to sign-in.

## Help and Support
Tap `Profile` in the bottom menu, the gear, then `Help and support` to access:
- FAQ
- About the app

## Main Sections
### Initiatives (petitions)
Tap `Initiatives` in the bottom menu to browse civic petitions. To create one, tap `+` and choose `Initiative`: four steps (basic information, location, photos and files, review) and the button `Send for moderation`. The arrow in the header leaves from any step and offers to save a draft; the draft opens on the same step.

### Complaints
Tap `+` and choose `Complaint` to report a city problem. Follow its status in `My requests` → `Complaints`.

### Report a Violation
Tap `+` and choose `Violation report` to submit a possible municipal enforcement report with media and location information. Follow it in `My requests` → `Violations`.

### Profile
Tap `Profile` in the bottom menu to see your verification status, counters and latest notifications; the gear opens `Settings` for language, notification preferences and help content.

## What to Expect in Beta
- Some screens may use mock data saved locally on your device between app restarts.
- Some actions may be placeholders while backend integration is being completed.
- In `Settings`, you can enable `Simulate list load error` to test retry states on list screens.
- Design and user flow may still change based on testing feedback.
