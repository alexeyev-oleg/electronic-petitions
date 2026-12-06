# CI Quality Gates (Q1)

Automated checks for the mock-beta monorepo without backend or APK builds.

## Workflow

GitHub Actions: `.github/workflows/quality.yml`

| Job | What it runs |
|-----|----------------|
| **JS syntax** | `node --check` on public web, admin web, and `shared/mock/mock-store.js` |
| **Pages smoke** | `scripts/prepare-github-pages.sh` + required artifact checks |
| **Style checks** (in the JS job) | `generate-design-tokens.py --check`, `sync-brand-fonts.sh --check`, `check-web-style.sh`, `check-app-style.sh` (apps: colour literals, `Colors.*`, numeric radii, `FontWeight.wNNN`, arrows in strings) |
| **Flutter analyze and test** | `flutter analyze --fatal-infos --fatal-warnings` and `flutter test` for `resident_app` and `inspector_app`; the tests include `test/a11y_guidelines_test.dart` (text contrast, 48 dp tap targets, tap labels on the main screens in ru/en/he/ar) |
| **Web e2e and axe** (`e2e-web`) | Playwright, only `axe-wcag.spec.ts` (axe-core WCAG 2.x A/AA on all public pages in ru/en/he/ar at 390 and 1280 px, and 8 staff portal views) and `contrast-text.spec.ts` (136 tests). About 2.5 minutes of tests with 2 workers, 4 to 6 minutes for the whole job with the Chromium download. The full suite (983 tests, about 9 minutes with 4 workers) is run locally by the tester: `cd tests/e2e-web && npx playwright test` |

The staff portal (`/staff/`) is checked in Russian only: it has no other language (`<html lang="ru">`, no language switch).

Triggers: pull requests and pushes to `main` / `master`.

Deploy workflow (separate): `.github/workflows/deploy-github-pages.yml` — publishes `dist/gh-pages` to GitHub Pages on push when web/shared paths change.

## Local commands

```bash
./scripts/ci-check-js.sh
./scripts/ci-smoke-pages.sh

cd apps/resident_app && flutter pub get && flutter analyze
cd apps/inspector_app && flutter pub get && flutter analyze
```

## Mock release tags

After a major mock milestone, tag the repository:

```bash
git tag -a mock-v0.2.0 -m "Mock beta: R7 resident polish, U9 docs, Q1 CI"
git push origin mock-v0.2.0
```

See `CHANGELOG.md` for version notes.
