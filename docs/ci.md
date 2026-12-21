# CI Quality Gates (Q1)

Automated checks for the mock-beta monorepo without backend or APK builds.

## Workflow

GitHub Actions: `.github/workflows/quality.yml`

| Job | What it runs |
|-----|----------------|
| **Static checks** (`static-checks`, until 15.12.2026 called "JS syntax") | `node --check` on public web, admin web, and `shared/mock/mock-store.js`, then the style checks below |
| **Pages smoke** | `scripts/prepare-github-pages.sh` + required artifact checks |
| **Style checks** (in Static checks) | `generate-design-tokens.py --check`, `sync-brand-fonts.sh --check`, `check-web-style.sh`, `check-app-style.sh` (apps: colour literals, `Colors.*`, numeric radii, `FontWeight.wNNN`, arrows in strings) |
| **Copies check** (in Static checks, since stage 7.3b.2) | `check-copies.sh`: the shared files that live in several places are equal to their source (list below) |
| **Flutter format, analyze and test** (`flutter` matrix + `flutter-tests`) | `dart format --output=none --set-exit-if-changed lib test` (since stage 7.3b.1; after `flutter pub get`, see "Formatting" below), `flutter analyze --fatal-infos --fatal-warnings` and `flutter test` for `resident_app` and `inspector_app`; the tests include `test/a11y_guidelines_test.dart` (text contrast, 48 dp tap targets, tap labels on the main screens in ru/en/he/ar). The resident app's 620 tests run in 2 shards (315 + 305 on 15.12.2026; `package:test` gives each shard a contiguous slice of every file, so the split is even by test count; measured locally: 501 s whole, 225 s and 271 s per shard) (`flutter test --total-shards 2 --shard-index N`, 2 runners), the inspector app's in one; analyze runs once per app. `flutter-tests` is the single check that is red unless every shard succeeded |
| **Web e2e and axe** (`e2e-shards` + `e2e-web`) | The full Playwright suite (all specs, 1387 tests on 18.12.2026: axe-core WCAG on all public pages and the staff portal, text contrast, content, layout, behaviour) in 4 shards (`--shard=N/4`, 4 runners, 3 workers each). Each shard uploads a blob report; `e2e-web` merges them into one HTML report (artifact `playwright-report`) and is red unless every shard succeeded. The Chromium download is cached by the Playwright version. Local run: `cd tests/e2e-web && npx playwright test` |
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

## Copies (stage 7.3b.2)

Each app is built and published on its own, so shared files are kept as copies; the scripts `sync-mobile-seed.sh`, `sync-shared-content.sh`, `sync-brand-fonts.sh` and `prepare-github-pages.sh` make them. Until stage 7.3b.2 nothing checked that a copy had not been edited by hand or forgotten after a change of the source. `scripts/check-copies.sh` (step "Copies equal their source" of Static checks) compares them byte for byte and prints the pair that differs, source first:

```
DIFFER:         shared/mock/seed.json  !=  apps/public_web/mock/seed.json
```

Other messages: `MISSING COPY` / `MISSING SOURCE` (a file is absent) and `EXTRA` (a copy folder has a file the source does not have). What is checked:

- `shared/mock/seed.json` against the copy in `apps/admin_web/mock`, `apps/public_web/mock`, `apps/resident_app/assets/mock`, `apps/inspector_app/assets/mock`;
- the folder `shared/mock/media` against `apps/admin_web/media`, `apps/public_web/media`, and the `assets/mock/media` of both apps; the only file a copy may have on top is `hero-haifa.webp` in `apps/public_web/media` (a picture of the public site; it is named in the script, there is no "public web may have more" rule);
- `shared/mock/mock-store.js` against `apps/admin_web/js/mock-store.js`;
- `shared/content/faq.json` against the copies in `apps/public_web/content` and `apps/resident_app/assets/content`;
- `apps/public_web/js/status-map.js` against `apps/admin_web/js/status-map.js`;
- 11 Dart files that the two Flutter apps share (`design_tokens`, `seed_version_provider`, `localized_text`, `bidi`, `date_format`, `app_brand_header`, `app_info_banner`, `app_status_chip`, `app_version_line`, `demo_ribbon`, `screen_title`; resident app is the source) and the three test helpers `count_rows.dart`, `glyph_pixels.dart` and `tap_sizes.dart` (since stage 7.3b.4).

The brand fonts (`sync-brand-fonts.sh --check`) and the token files (`generate-design-tokens.py --check`, which includes both `design-tokens.css`) have their own checks. The list of Dart files is explicit: a new shared file must be added to `check-copies.sh`, and a file that is meant to differ in the two apps from now on must be taken off it. Run it locally with `scripts/check-copies.sh`; `COPIES_ROOT=<dir>` points it at another tree (for mutation tests).

## Tap target size (stage 7.3b.4)

**Web.** `tests/e2e-web/specs/touch-targets.spec.ts` measures every control (links, buttons, inputs, `summary`, roles `button`/`tab`/`menuitem`/`switch`) of the 11 public pages at 390 and 1280 px in Russian and Hebrew: each is at least 44 x 44 px. 44 is the project rule (token `--g-size-touch-web`, `docs/design/style.md`); WCAG 2.5.8 (AA) asks only for 24 px, 44 px matches 2.5.5 (AAA). The only exception is found by structure, not by a class name: a link displayed inline whose block holds other words besides the link (a link inside a sentence; today only "More" in the demo ribbon). A link alone in its block (a menu or footer entry, even wrapped in a `<p>`) is not an exception. The allowed inline links are listed in the test, so a new one has to be added on purpose.

**Flutter.** Flutter's `androidTapTargetGuideline` (48 x 48 dp) does not measure a target that touches the edge of the screen or of a scrollable (`_isAtBoundary` in `flutter_test/lib/src/accessibility.dart`, Flutter 3.47.2). So `test/support/tap_sizes.dart` (the same file in both apps, checked by `check-copies.sh`) walks the semantics tree itself with no such exception, on a tall view (3000 dp) so that scrolling cuts nothing off, and drags every horizontal strip to its ends; a target is small only if it is small every time it is seen. It runs in `a11y_all_screens_test.dart` (resident app) and `a11y_guidelines_test.dart` (inspector app), next to the three guidelines. The same file has `expectNoErrorPage`: a test that finds the router's error page ("no routes for location") or a Flutter error box instead of the screen fails with a clear message; it also runs at the end of `settle()` of both test harnesses.

## Local commands

```bash
./scripts/ci-check-js.sh
./scripts/ci-smoke-pages.sh
./scripts/check-copies.sh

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
