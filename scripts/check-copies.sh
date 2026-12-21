#!/usr/bin/env bash
# Checks that the copies of shared files are still equal to their source (stage 7.3b.2).
#
# The repository keeps copies on purpose (each app is built and published alone): the scripts
# sync-mobile-seed.sh, sync-shared-content.sh, sync-brand-fonts.sh and prepare-*.sh make them, and
# nothing used to check that they were not edited by hand or forgotten. A red check names the pair of
# files that differ: the first is the source, the second the copy. Fix by copying the source over the
# copy (or the other way, if the copy is the file that was edited on purpose, then the source too).
#
# Not here: the brand fonts (scripts/sync-brand-fonts.sh --check) and design-tokens.css and the other
# generated token files (scripts/generate-design-tokens.py --check).
# Root can be overridden for a mutation test: COPIES_ROOT=<dir containing apps/ and shared/>.
set -uo pipefail

ROOT="${COPIES_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$ROOT" || exit 2

failed=0
checked=0

# same SOURCE COPY...: every COPY is byte for byte equal to SOURCE.
same() {
  local src="$1"
  shift
  local copy
  for copy in "$@"; do
    checked=$((checked + 1))
    if [[ ! -f "$src" ]]; then
      echo "MISSING SOURCE: $src (copy: $copy)"
      failed=1
    elif [[ ! -f "$copy" ]]; then
      echo "MISSING COPY:   $copy (source: $src)"
      failed=1
    elif ! cmp -s "$src" "$copy"; then
      echo "DIFFER:         $src  !=  $copy"
      failed=1
    fi
  done
}

# same_dir SOURCE_DIR COPY_DIR [EXTRA...]: COPY_DIR holds the same files as SOURCE_DIR, each equal.
# The only files COPY_DIR may have besides are the EXTRA ones, given by their name relative to it.
same_dir() {
  local src="$1" copy="$2"
  shift 2
  local extras=("$@") file rel extra allowed
  while IFS= read -r file; do
    rel="${file#"$src"/}"
    same "$file" "$copy/$rel"
  done < <(find "$src" -type f | sort)
  while IFS= read -r file; do
    rel="${file#"$copy"/}"
    [[ -f "$src/$rel" ]] && continue
    allowed=0
    for extra in ${extras[@]+"${extras[@]}"}; do
      [[ "$rel" == "$extra" ]] && allowed=1
    done
    if [[ $allowed -eq 0 ]]; then
      echo "EXTRA:          $copy/$rel is not in $src"
      failed=1
    fi
  done < <(find "$copy" -type f | sort)
}

# Demo data: shared/mock is the source (sync-mobile-seed.sh, prepare-github-pages.sh).
same shared/mock/seed.json \
  apps/admin_web/mock/seed.json apps/public_web/mock/seed.json \
  apps/resident_app/assets/mock/seed.json apps/inspector_app/assets/mock/seed.json
same_dir shared/mock/media apps/admin_web/media
same_dir shared/mock/media apps/public_web/media hero-haifa.webp # a picture of the public site only
same_dir shared/mock/media apps/resident_app/assets/mock/media
same_dir shared/mock/media apps/inspector_app/assets/mock/media
same shared/mock/mock-store.js apps/admin_web/js/mock-store.js

# FAQ: shared/content is the source (sync-shared-content.sh).
same shared/content/faq.json apps/public_web/content/faq.json apps/resident_app/assets/content/faq.json

# Web: one file in both sites, there is no third source.
same apps/public_web/js/status-map.js apps/admin_web/js/status-map.js

# Flutter: files that the two apps share (the resident app is the source). A file may be taken off
# this list only when the two apps are meant to differ in it from now on.
for f in \
  app/theme/design_tokens.dart \
  core/mock/seed_version_provider.dart \
  core/models/localized_text.dart \
  core/utils/bidi.dart \
  core/utils/date_format.dart \
  core/widgets/app_brand_header.dart \
  core/widgets/app_info_banner.dart \
  core/widgets/app_status_chip.dart \
  core/widgets/app_version_line.dart \
  core/widgets/demo_ribbon.dart \
  core/widgets/screen_title.dart; do
  same "apps/resident_app/lib/$f" "apps/inspector_app/lib/$f"
done

# Test helpers copied between the apps.
for f in count_rows.dart glyph_pixels.dart tap_sizes.dart; do
  same "apps/resident_app/test/support/$f" "apps/inspector_app/test/support/$f"
done

if [[ $failed -ne 0 ]]; then
  echo "Copies check FAILED (see the lines above; first file = source, second = copy)"
  exit 1
fi
echo "Copies check OK ($checked copies equal their source)"
