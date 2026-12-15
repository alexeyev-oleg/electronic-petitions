# Deploy G.E.S.H.E.R. Web to GitHub Pages

## Overview

Combined static site deployed from `dist/gh-pages/`:

| Path | App |
|------|-----|
| `/` | Public citizen site (`apps/public_web/`) |
| `/staff/` | Staff portal (`apps/admin_web/`) |

Workflow: `.github/workflows/quality.yml`, job `deploy` (corrected 15.12.2026, stage 7.1: the separate file `deploy-github-pages.yml` was deleted).

The site is published only after the checks of the same run are green: `deploy` has `needs` on all other jobs, runs on a push to `main` or a manual run from `main`, and is skipped when any check fails (the previous version stays online). It builds from the commit that was checked. See `docs/ci.md`.

## One-time GitHub setup

1. Push the repository to GitHub (`alexeyev-oleg/electronic-petitions`).
2. Open **Settings → Pages**.
3. Set **Source** to **GitHub Actions**.
4. Verify `basePath` in config files for project site:

```javascript
// apps/public_web/js/config.js
basePath: '/electronic-petitions',

// apps/admin_web/js/config.js
basePath: '/electronic-petitions/staff',
```

5. Push to `main`. The **Quality gates** workflow runs the checks and then the `deploy` job. To publish again without a new commit: Actions → Quality gates → Run workflow (branch `main`); it also passes every check first.

## Live URLs (after deploy)

```text
https://alexeyev-oleg.github.io/electronic-petitions/
https://alexeyev-oleg.github.io/electronic-petitions/staff/
```

Staff login: `moderator@gesher.mock` / `staff123`

## Manual build (same as CI)

```bash
chmod +x scripts/prepare-github-pages.sh
./scripts/prepare-github-pages.sh
```

Output: `dist/gh-pages/`

## Local preview (combined)

```bash
chmod +x scripts/serve-github-pages-local.sh
./scripts/serve-github-pages-local.sh
```

- Public: http://127.0.0.1:4173/electronic-petitions/index.html
- Staff: http://127.0.0.1:4173/electronic-petitions/staff/index.html

## Per-app local preview

```bash
# Public only
cd apps/public_web && ./scripts/serve-local.sh

# Staff only
cd apps/admin_web && ./scripts/serve-local.sh
```

## Notes

- Mock `seed.json` is copied into both apps at build time from `shared/mock/`.
- Mobile APKs are separate artifacts; not hosted on GitHub Pages.
- Old workflow `deploy-admin-web.yml` replaced by combined deploy.
- Old workflow `deploy-github-pages.yml` (a separate deploy in parallel with the checks) replaced by the `deploy` job of `quality.yml` on 15.12.2026.
