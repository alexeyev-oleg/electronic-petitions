#!/usr/bin/env bash
# Static style rules for both Flutter apps (docs/design/style.md, "Apps: single source").
# Checks apps/{resident,inspector}_app/lib, except lib/app/theme/** (the tokens live there).
# Root can be overridden for a mutation test: APP_STYLE_ROOT=<dir containing apps/>.
#
# The files are read whole by a small Dart-aware scanner (python3), so a rule also sees a call
# split over several lines, ignores // and /* */ comments (nested too), and looks for arrows
# inside real string literals, single or multi-line ('''...''', """...""").
set -uo pipefail

ROOT_DIR="${APP_STYLE_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
exec python3 - "$ROOT_DIR" <<'PY'
import re
import sys
from pathlib import Path

root = Path(sys.argv[1])
APPS = ['apps/resident_app', 'apps/inspector_app']
for app in APPS:
    if not (root / app / 'lib').is_dir():
        print(f'missing {app}/lib')
        sys.exit(2)

IDENT = r'(?<![A-Za-z0-9_])'
# (title, regex run on the code with comments blanked; strings kept)
CODE_RULES = [
    ('no colour literals (Color(0x..), Color.fromARGB/fromRGBO/from) outside app/theme',
     IDENT + r'Color\s*(?:\(\s*0[xX]|\.\s*from(?:ARGB|RGBO)?\s*\()'),
    # No exception, not even Colors.transparent: nothing uses it today; if it is ever needed,
    # add a token to shared/design/tokens.json first.
    ('no Colors.* outside app/theme', IDENT + r'Colors\s*\.'),
    # Expressions such as BorderRadius.circular(size * 0.22) are not literals.
    ('no BorderRadius.circular(<number>) / Radius.circular(<number>)',
     IDENT + r'(?:Border)?Radius\s*\.\s*circular\s*\(\s*[0-9.]'),
    ('no FontWeight.wNNN outside app/theme', IDENT + r'FontWeight\s*\.\s*w[0-9]'),
    ('no AppColors / app_colors', r'AppColors|app_colors'),
    ('no AppSpacing / app_spacing (use DsSpacing / DsSize)', r'AppSpacing|app_spacing'),
]
ARROW_RULE = 'no → or ← inside string literals (comments are fine)'


def scan(text):
    """Return (code, strings): code = text with comments blanked (newlines kept);
    strings = list of (offset, literal) for every string literal."""
    out = list(text)
    strings = []
    i, n = 0, len(text)

    def blank(a, b):
        for k in range(a, b):
            if out[k] != '\n':
                out[k] = ' '

    while i < n:
        c = text[i]
        if text.startswith('//', i):
            j = text.find('\n', i)
            j = n if j < 0 else j
            blank(i, j)
            i = j
        elif text.startswith('/*', i):
            depth, j = 1, i + 2
            while j < n and depth:
                if text.startswith('/*', j):
                    depth, j = depth + 1, j + 2
                elif text.startswith('*/', j):
                    depth, j = depth - 1, j + 2
                else:
                    j += 1
            blank(i, j)
            i = j
        elif c in '\'"':
            raw = i > 0 and text[i - 1] == 'r' and (i < 2 or not text[i - 2].isalnum())
            q = c * 3 if text.startswith(c * 3, i) else c
            j = i + len(q)
            while j < n:
                if text[j] == '\\' and not raw:
                    j += 2
                elif text.startswith(q, j):
                    j += len(q)
                    break
                elif len(q) == 1 and text[j] == '\n':
                    break  # unterminated: stop at line end
                else:
                    j += 1
            strings.append((i, text[i:j]))
            i = j
        else:
            i += 1
    return ''.join(out), strings


files = sorted(
    p for app in APPS for p in (root / app / 'lib').rglob('*.dart')
    if '/lib/app/theme/' not in p.as_posix()
)
hits = {title: [] for title, _ in CODE_RULES}
hits[ARROW_RULE] = []


def where(path, text, offset):
    line = text.count('\n', 0, offset) + 1
    return f'{path.relative_to(root).as_posix()}:{line}: {text.splitlines()[line - 1].strip()}'


for path in files:
    text = path.read_text(encoding='utf-8')
    code, strings = scan(text)
    for title, pattern in CODE_RULES:
        for m in re.finditer(pattern, code):
            hits[title].append(where(path, text, m.start()))
    for offset, literal in strings:
        for m in re.finditer('[→←]', literal):
            hits[ARROW_RULE].append(where(path, text, offset + m.start()))
            break

failed = False
for title in [t for t, _ in CODE_RULES] + [ARROW_RULE]:
    found = sorted(set(hits[title]))
    if found:
        failed = True
        print(f'FAIL: {title}')
        for line in found:
            print(f'  {line}')
    else:
        print(f'ok:   {title}')
if failed:
    print('App style check FAILED')
    sys.exit(1)
print('App style check OK')
PY
