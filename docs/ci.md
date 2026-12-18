# CI Quality Gates (Q1)

Automated checks for the mock-beta monorepo without backend or APK builds.

## Workflow

GitHub Actions: `.github/workflows/quality.yml`

| Job | What it runs |
|-----|----------------|
| **Static checks** (`static-checks`, until 15.12.2026 called "JS syntax") | `node --check` on public web, admin web, and `shared/mock/mock-store.js`, then the style checks below |
| **Pages smoke** | `scripts/prepare-github-pages.sh` + required artifact checks |
| **Style checks** (in Static checks) | `generate-design-tokens.py --check`, `sync-brand-fonts.sh --check`, `check-web-style.sh`, `check-app-style.sh` (apps: colour literals, `Colors.*`, numeric radii, `FontWeight.wNNN`, arrows in strings) |
| **Flutter format, analyze and test** (`flutter` matrix + `flutter-tests`) | `dart format --output=none --set-exit-if-changed lib test` (since stage 7.3b.1; after `flutter pub get`, see "Formatting" below), `flutter analyze --fatal-infos --fatal-warnings` and `flutter test` for `resident_app` and `inspector_app`; the tests include `test/a11y_guidelines_test.dart` (text contrast, 48 dp tap targets, tap labels on the main screens in ru/en/he/ar). The resident app's 620 tests run in 2 shards (315 + 305 on 15.12.2026; `package:test` gives each shard a contiguous slice of every file, so the split is even by test count; measured locally: 501 s whole, 225 s and 271 s per shard) (`flutter test --total-shards 2 --shard-index N`, 2 runners), the inspector app's in one; analyze runs once per app. `flutter-tests` is the single check that is red unless every shard succeeded |
| **Web e2e and axe** (`e2e-shards` + `e2e-web`) | The full Playwright suite (all specs, 1333 tests on 15.12.2026: axe-core WCAG on all public pages and the staff portal, text contrast, content, layout, behaviour) in 4 shards (`--shard=N/4`, 4 runners, 3 workers each). Each shard uploads a blob report; `e2e-web` merges them into one HTML report (artifact `playwright-report`) and is red unless every shard succeeded. The Chromium download is cached by the Playwright version. Local run: `cd tests/e2e-web && npx playwright test` |
| **Deploy to GitHub Pages** (`deploy`) | Runs last, only after all four checks above are green (`needs`), only on a push to `main` or a manual run from `main`; never on a pull request. Builds `dist/gh-pages` from the same commit that was checked and publishes it. Details: `docs/web/deploy-github-pages.md` |

The staff portal (`/staff/`) works in four languages (Hebrew first, ru/en/ar) since stage 6.4.

Jobs: `static-checks`, `pages-smoke`, `flutter` (matrix) → `flutter-tests`, `e2e-shards` (matrix) → `e2e-web`; `deploy` needs `static-checks`, `pages-smoke`, `flutter-tests` and `e2e-web`.

Deploy retry (7.2c, 15.12.2026): if the first `deploy-pages` attempt fails (on run 49623870646 GitHub answered "artifact not found" 3 seconds after the upload), the job waits 45 seconds and tries once more; it is red only if both attempts fail. The failing branch has not been checked on a live run yet (the first push to `main` after this change shows only the normal branch: first attempt succeeds, the wait and the second attempt are skipped).

Action versions (15.12.2026): all actions the workflow uses run on Node 24 except `subosito/flutter-action@v2`, whose Node version could not be confirmed from its release notes.

Time limits (`timeout-minutes`, set 15.12.2026; GitHub's default is 360 minutes, so a hung shard would have held the deploy for six hours): static checks 10, Pages smoke 10, Flutter shard 25, Flutter aggregator 5, e2e shard 20, e2e aggregator 10, deploy 15. They are about three times the expected time of a job, estimated from local runs; to be checked against the first real run on GitHub.

Triggers: pull requests, pushes to `main` / `master`, and a manual run (`workflow_dispatch`: Actions → Quality gates → Run workflow). A manual run goes through all checks and deploys only if it was started from `main`.

Deploy (corrected 15.12.2026, stage 7.1): until 15.12.2026 a separate workflow `deploy-github-pages.yml` published the site in parallel with these checks, so the site could go out although a check failed (18.11.2026, commit caab696: analyze failed, the site was published). That file is deleted; the `deploy` job of `quality.yml` replaces it. A push to `main` now deploys on every push (the old filter by changed paths is gone); if two more pushes arrive while a run is going, only the newest waits and the one in the middle is dropped with its checks and deploy, but the last commit is always checked and deployed. If any check fails, `deploy` is skipped and the previous version of the site stays online. A newer push to `main` does not cancel a run that is already going, and a deployment in progress is never interrupted (separate concurrency group `pages-gesher-web`); on pull requests and other branches a newer push still cancels the older run.

## Formatting (stage 7.3b.1)

Both Flutter apps are checked with `dart format --output=none --set-exit-if-changed lib test` (the `Check formatting` step of the `flutter` job, once per app, in shard 1). The step sits in the existing Flutter job, so no second SDK installation is needed; it adds a few seconds (the formatter takes about one second per app).

**It must run after `flutter pub get`, never before.** `dart format` takes the language version of the package from `.dart_tool/package_config.json`, which `pub get` writes. Without that file it formats in an older style: on 18.12.2026, on the same tree, it called 65 files unformatted in the resident app and 41 in the inspector app instead of the real 57 and 33, and a tree formatted that way is not clean for the real check. The same rule holds on a developer machine: run `flutter pub get` once in the app folder, then `dart format lib test`.

Format all of the folder, not single files: the check covers every `.dart` file in `lib` and `test`. Until stage 7.3b.0 about 90 files were not formatted; they were formatted in one mechanical commit (listed in `.git-blame-ignore-revs`, so `git blame` skips it; GitHub reads this file itself; locally run `git config blame.ignoreRevsFile .git-blame-ignore-revs` once per clone).

## Local commands

```bash
./scripts/ci-check-js.sh
./scripts/ci-smoke-pages.sh

cd apps/resident_app && flutter pub get && dart format --output=none --set-exit-if-changed lib test && flutter analyze
cd apps/inspector_app && flutter pub get && dart format --output=none --set-exit-if-changed lib test && flutter analyze
```

## Mock release tags

After a major mock milestone, tag the repository:

```bash
git tag -a mock-v0.2.0 -m "Mock beta: R7 resident polish, U9 docs, Q1 CI"
git push origin mock-v0.2.0
```

See `CHANGELOG.md` for version notes.
