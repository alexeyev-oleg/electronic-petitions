#!/usr/bin/env bash
# Static style rules for both Flutter apps (docs/design/style.md, "Single source").
# Checks apps/{resident,inspector}_app/lib, except lib/app/theme/** (the tokens live there).
# Root can be overridden for a mutation test: APP_STYLE_ROOT=<dir containing apps/>.
set -uo pipefail

ROOT_DIR="${APP_STYLE_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
APPS=(apps/resident_app apps/inspector_app)
fail=0

report() { # $1 = rule, $2 = offending lines (file:line:text)
  local rule="$1"
  if [[ -n "${2:-}" ]]; then
    echo "FAIL: $rule"
    printf '%s\n' "$2" | sed 's/^/  /'
    fail=1
  else
    echo "ok:   $rule"
  fi
}

cd "$ROOT_DIR" || exit 2
for a in "${APPS[@]}"; do [[ -d "$a/lib" ]] || { echo "missing $a/lib"; exit 2; }; done

dart_files() { find "${APPS[@]/%//lib}" -name '*.dart' ! -path '*/lib/app/theme/*' | sort; }
FILES=$(dart_files)
# grep over all checked files; prints file:line:text. Comment-only lines are skipped.
scan() { # $1 = ERE
  [[ -n "$FILES" ]] || return 0
  printf '%s\n' "$FILES" | xargs grep -nE "$1" 2>/dev/null \
    | grep -vE '^[^:]+:[0-9]+:[[:space:]]*//' || true
}

# 1. No colour literals: take a DsColors / DsStatus token.
report "no Color(0x...) literals outside app/theme" "$(scan '(^|[^A-Za-z0-9_])Color\(\s*0[xX]')"

# 2. No Flutter Colors.* (no exception, not even Colors.transparent: nothing uses it today;
#    if it is ever needed, add a token to shared/design/tokens.json first).
report "no Colors.* outside app/theme" "$(scan '(^|[^A-Za-z0-9_])Colors\.')"

# 3. Radius from DsRadius, not a number. Expressions (size * 0.22) are not literals.
report "no BorderRadius.circular(<number>) / Radius.circular(<number>)" \
  "$(scan '(^|[^A-Za-z0-9_])(Border)?Radius\.circular\(\s*[0-9.]')"

# 4. Font weight comes from the text styles (DsText), not from a literal.
report "no FontWeight.wNNN outside app/theme" "$(scan '(^|[^A-Za-z0-9_])FontWeight\.w[0-9]')"

# 5. No arrows in UI strings: Rubik has none, menu paths use a chevron (style.md).
#    An arrow in a comment is allowed; a quoted arrow on a code line is not.
report "no → or ← inside string literals (comments are fine)" \
  "$(scan "['\"][^'\"]*(→|←)")"

# 6. The retired adapter must not come back.
report "no AppColors / app_colors" "$(scan 'AppColors|app_colors')"

if [[ $fail -ne 0 ]]; then
  echo "App style check FAILED"
  exit 1
fi
echo "App style check OK"
