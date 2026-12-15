#!/usr/bin/env bash
set -euo pipefail

REPO="alexeyev-oleg/electronic-petitions"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$ROOT_DIR"

echo "==> GitHub publish: $REPO"

if ! gh auth status -h github.com >/dev/null 2>&1; then
  echo "GitHub CLI auth required. Complete device login:"
  gh auth refresh -h github.com -s repo,workflow,read:org
fi

if ! gh repo view "$REPO" >/dev/null 2>&1; then
  echo "==> Creating repository"
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    gh repo create "$REPO" --public --description "G.E.S.H.E.R. electronic petitions monorepo"
    git remote get-url origin >/dev/null 2>&1 || \
      git remote add origin "https://github.com/${REPO}.git"
  else
    echo "ERROR: not inside a git work tree. Run from project root with git initialized."
    exit 1
  fi
else
  echo "==> Repository exists"
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/${REPO}.git"
fi

echo "==> Pushing main"
git push -u origin main

echo "==> Enabling GitHub Pages (GitHub Actions)"
gh api -X PUT "repos/${REPO}/pages" -f build_type=workflow >/dev/null 2>&1 || true

# The push above starts "Quality gates"; its last job deploys the site once every check is green.
# Nothing to trigger here. If the first run reached "deploy" before Pages was enabled and failed,
# re-run it: gh workflow run quality.yml --ref main

echo ""
echo "Repo:  https://github.com/${REPO}"
echo "Pages: https://alexeyev-oleg.github.io/electronic-petitions/"
echo "Staff: https://alexeyev-oleg.github.io/electronic-petitions/staff/"
gh run list --workflow=quality.yml --limit 3 2>/dev/null || true
