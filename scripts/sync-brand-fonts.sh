#!/usr/bin/env bash
# Copies the Rubik web fonts (woff2) and their licence from shared/brand/fonts/rubik/
# into each web client, because every client is deployed as a separate folder.
#   scripts/sync-brand-fonts.sh          copy
#   scripts/sync-brand-fonts.sh --check  exit 1 if a copy is missing or differs
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT_DIR/shared/brand/fonts/rubik"
TARGETS=("$ROOT_DIR/apps/public_web/fonts/rubik" "$ROOT_DIR/apps/admin_web/fonts/rubik")
FILES=(Rubik-Regular.woff2 Rubik-Medium.woff2 Rubik-SemiBold.woff2 Rubik-Bold.woff2 OFL.txt)

mode="${1:-copy}"
if [[ "$mode" != "copy" && "$mode" != "--check" ]]; then
  echo "usage: $0 [--check]" >&2
  exit 2
fi

bad=0
for target in "${TARGETS[@]}"; do
  rel="${target#$ROOT_DIR/}"
  for file in "${FILES[@]}"; do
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
done

if [[ "$mode" == "--check" ]]; then
  if [[ "$bad" -gt 0 ]]; then
    echo "Brand fonts are out of sync ($bad file(s)). Run scripts/sync-brand-fonts.sh"
    exit 1
  fi
  echo "Brand fonts in sync (${#TARGETS[@]} clients x ${#FILES[@]} files)."
else
  echo "==> Sync brand fonts"
  for target in "${TARGETS[@]}"; do echo "  ${target#$ROOT_DIR/}"; done
  echo "Done."
fi
