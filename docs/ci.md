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
| **Deploy to GitHub Pages** (`deploy`) | Runs last, only after all four jobs above are green (`needs`), only on a push to `main` or a manual run from `main`; never on a pull request. Builds `dist/gh-pages` from the same commit that was checked and publishes it. Details: `docs/web/deploy-github-pages.md` |
| **Web e2e and axe** (`e2e-web`) | Playwright, only `axe-wcag.spec.ts` (axe-core WCAG 2.x A/AA on all public pages in ru/en/he/ar at 390 and 1280 px, and 8 staff portal views) and `contrast-text.spec.ts` (136 tests). About 2.5 minutes of tests with 2 workers, 4 to 6 minutes for the whole job with the Chromium download. The full suite (983 tests, about 9 minutes with 4 workers) is run locally by the tester: `cd tests/e2e-web && npx playwright test` |

The staff portal (`/staff/`) is checked in Russian only: it has no other language (`<html lang="ru">`, no language switch).

Triggers: pull requests, pushes to `main` / `master`, and a manual run (`workflow_dispatch`: Actions → Quality gates → Run workflow). A manual run goes through all checks and deploys only if it was started from `main`.

Deploy (corrected 15.12.2026, stage 7.1): until 15.12.2026 a separate workflow `deploy-github-pages.yml` published the site in parallel with these checks, so the site could go out although a check failed (18.11.2026, commit caab696: analyze failed, the site was published). That file is deleted; the `deploy` job of `quality.yml` replaces it. A push to `main` now deploys on every push (the old filter by changed paths is gone). If any check fails, `deploy` is skipped and the previous version of the site stays online. A newer push to `main` does not cancel a run that is already going, and a deployment in progress is never interrupted (separate concurrency group `pages-gesher-web`); on pull requests and other branches a newer push still cancels the older run.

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
