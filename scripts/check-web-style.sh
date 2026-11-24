#!/usr/bin/env bash
# Static style rules for both web clients (docs/design/style.md, "Single source").
# Root can be overridden for a mutation test: WEB_STYLE_ROOT=<dir containing apps/>.
set -uo pipefail

ROOT_DIR="${WEB_STYLE_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
CLIENTS=(apps/public_web apps/admin_web)
fail=0

report() { # $1 = rule, rest = offending lines
  local rule="$1"; shift
  if [[ -n "${1:-}" ]]; then
    echo "FAIL: $rule"
    printf '%s\n' "$1" | sed 's/^/  /'
    fail=1
  else
    echo "ok:   $rule"
  fi
}

cd "$ROOT_DIR" || exit 2
for c in "${CLIENTS[@]}"; do [[ -d "$c" ]] || { echo "missing $c"; exit 2; }; done

css_files() { find "${CLIENTS[@]/%//css}" -name '*.css' ! -name 'design-tokens.css' | sort; }
src_files() { find "${CLIENTS[@]}" \( -name '*.html' -o -name '*.js' \) ! -path '*/fonts/*' | sort; }

# 1. No raw colours in CSS outside design-tokens.css.
out=$(css_files | xargs grep -nE '#[0-9a-fA-F]{3,8}\b|\b(rgb|rgba|hsl|hsla)\(' 2>/dev/null || true)
report "no raw colours in css outside design-tokens.css" "$out"

# 2. No style= in html/js, except the progress-bar width (the only allowed exception).
out=$(src_files | xargs grep -nE 'style\s*=' 2>/dev/null \
  | grep -vE 'class="progress-fill" style="width:\$\{percent\}%"' || true)
report 'no style= in html/js (except the progress-fill width)' "$out"

# 3. font-family only from the token or inherit.
out=$(css_files | xargs grep -nE 'font-family' 2>/dev/null \
  | grep -vE 'font-family:\s*(inherit|var\(--g-font-[a-z-]+\))\s*;' || true)
report "font-family only var(--g-font-*) or inherit" "$out"

# 4. No import (or link) of a legacy tokens.css.
out=$(find "${CLIENTS[@]}" \( -name '*.css' -o -name '*.html' -o -name '*.js' \) -print0 \
  | xargs -0 grep -nE '(^|[^-])tokens\.css' 2>/dev/null || true)
legacy=$(find "${CLIENTS[@]}" -name 'tokens.css' | sort)
report "no tokens.css (import, link or file)" "${out}${legacy:+$'\n'$legacy}"

if [[ $fail -ne 0 ]]; then
  echo "Web style check FAILED"
  exit 1
fi
echo "Web style check OK"
