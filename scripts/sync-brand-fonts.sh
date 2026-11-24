#!/usr/bin/env bash
# Copies the Rubik fonts and their licence from shared/brand/fonts/rubik/ into each client,
# because every client is built and deployed on its own: woff2 for the two web clients,
# ttf (Flutter font assets) for the two apps.
#   scripts/sync-brand-fonts.sh          copy
#   scripts/sync-brand-fonts.sh --check  exit 1 if a copy is missing or differs
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT_DIR/shared/brand/fonts/rubik"
WEB_TARGETS=("$ROOT_DIR/apps/public_web/fonts/rubik" "$ROOT_DIR/apps/admin_web/fonts/rubik")
WEB_FILES=(Rubik-Regular.woff2 Rubik-Medium.woff2 Rubik-SemiBold.woff2 Rubik-Bold.woff2 OFL.txt)
APP_TARGETS=("$ROOT_DIR/apps/resident_app/assets/fonts/rubik" "$ROOT_DIR/apps/inspector_app/assets/fonts/rubik")
APP_FILES=(Rubik-Regular.ttf Rubik-Medium.ttf Rubik-SemiBold.ttf Rubik-Bold.ttf OFL.txt)

mode="${1:-copy}"
if [[ "$mode" != "copy" && "$mode" != "--check" ]]; then
  echo "usage: $0 [--check]" >&2
  exit 2
fi

bad=0
total=0

# $1 = space-separated targets, $2 = space-separated files
sync_group() {
  local target file rel
  for target in $1; do
    rel="${target#$ROOT_DIR/}"
    for file in $2; do
      if [[ "$mode" == "--check" ]]; then
        if ! cmp -s "$SRC/$file" "$target/$file"; then
          echo "  stale or missing: $rel/$file"
          bad=$((bad + 1))
        fi
      else
        mkdir -p "$target"
        cp "$SRC/$file" "$target/$file"
      fi
    done
    total=$((total + 1))
  done
}

sync_group "${WEB_TARGETS[*]}" "${WEB_FILES[*]}"
sync_group "${APP_TARGETS[*]}" "${APP_FILES[*]}"

if [[ "$mode" == "--check" ]]; then
  if [[ "$bad" -gt 0 ]]; then
    echo "Brand fonts are out of sync ($bad file(s)). Run scripts/sync-brand-fonts.sh"
    exit 1
  fi
  echo "Brand fonts in sync ($total clients: 2 web x ${#WEB_FILES[@]} files, 2 apps x ${#APP_FILES[@]} files)."
else
  echo "==> Sync brand fonts"
  for target in "${WEB_TARGETS[@]}" "${APP_TARGETS[@]}"; do echo "  ${target#$ROOT_DIR/}"; done
  echo "Done."
fi
