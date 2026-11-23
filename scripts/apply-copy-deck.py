#!/usr/bin/env python3
"""Apply a copy deck (UI texts written by the content lead) to the clients.

Usage:
    scripts/apply-copy-deck.py DECK.json [DECK2.json ...]          # dry run (default)
    scripts/apply-copy-deck.py --apply DECK.json [DECK2.json ...]  # write files

A deck is a JSON object {"entries": [...]} (other top-level fields are
ignored) or a bare list of entries. Paths in "file" are relative to the repo
root. Every entry has one of these shapes:

1. Keyed string in a per-language dictionary
       {"file", "key", "lang", "value", ["new": true]}
   Supported files:
   - JS dictionaries with language blocks at two-space indent, e.g.
     apps/public_web/js/i18n.js:   `  ru: {` ... `    key: 'value',`
   - Dart dictionaries (apps/*/lib/app/localization/app_localizations.dart):
     `    'ru': {` ... `      'key': 'value',`
   "new": true adds the key at the end of the language block (if it already
   exists the value is updated and the report says "exists").

2. Keyed string inside a named JS object (staff portal status labels)
       {"file", "block": "STATUS_LABELS", "key", "lang", "value", ["new": true]}
   The block is `const STATUS_LABELS = { en: { key: '...' }, ru: {...} }`.

3. Path in a JSON file or in apps/public_web/js/info-content.js
       {"file", "path", "lang", "value"}
   - JSON (e.g. shared/content/faq.json): dot path with list selectors
     `items[id=what-is-gesher].text.ru.question`; numeric `list[0]` also works.
   - info-content.js: `HOW_IT_WORKS_CONTENT.<lang>.<title|intro>` (string) or
     `HOW_IT_WORKS_CONTENT.<lang>.flows[i].<title|steps>` (steps: whole list).

4. Exact text replacement (files without keys: staff portal JS/HTML, static HTML)
       {"file", "find", "replace", "lang"}
   `find` must occur exactly once in the file; otherwise the entry is reported
   and nothing is written for that file.

5. Delete a key from every language block (or one block if "lang" is given)
       {"file", "key", "delete": true, ["lang"]}

Values are escaped for the target language: JS single-quoted strings escape
backslash, quote and newline; Dart additionally escapes `$` (interpolation).

Dry run prints what would change and every conflict. With --apply a file is
written only if all of its entries applied cleanly. Exit code 1 on conflicts.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


# --------------------------------------------------------------------------
# string literals

def js_literal(value):
    escaped = value.replace('\\', '\\\\').replace("'", "\\'").replace('\n', '\\n')
    return "'" + escaped + "'"


def dart_literal(value):
    escaped = (
        value.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$').replace('\n', '\\n')
    )
    return "'" + escaped + "'"


# one or more adjacent single/double-quoted literals (Dart allows 'a' 'b')
STR = r"(?:'(?:[^'\\\n]|\\.)*'|\"(?:[^\"\\\n]|\\.)*\")"
STR_SEQ = STR + r"(?:\s*" + STR + r")*"


class Conflict(Exception):
    pass


# --------------------------------------------------------------------------
# language blocks

def find_block(text, header_re, start=0, end=None):
    """Return (body_start, body_end) of a `{ ... }` block whose opening line
    matches header_re (anchored at line start), searching text[start:end]."""
    end = len(text) if end is None else end
    m = re.compile(header_re, re.M).search(text, start, end)
    if not m:
        return None
    open_brace = text.index('{', m.start())
    depth = 0
    i = open_brace
    in_str = None
    while i < end:
        ch = text[i]
        if in_str:
            if ch == '\\':
                i += 2
                continue
            if ch == in_str:
                in_str = None
        elif ch in ("'", '"', '`'):
            in_str = ch
        elif ch == '{':
            depth += 1
        elif ch == '}':
            depth -= 1
            if depth == 0:
                return open_brace + 1, i
        i += 1
    raise Conflict(f'unbalanced block for {header_re!r}')


def lang_block(text, kind, lang, scope=None):
    start, end = scope if scope else (0, len(text))
    if kind == 'dart':
        header = r"^    '" + re.escape(lang) + r"'\s*:\s*\{"
    else:
        header = r"^\s{2}" + re.escape(lang) + r"\s*:\s*\{"
    block = find_block(text, header, start, end)
    if not block:
        raise Conflict(f'language block {lang!r} not found')
    return block


def key_regex(kind, key):
    if kind == 'dart':
        name = r"'" + re.escape(key) + r"'"
    else:
        name = r"(?:" + re.escape(key) + r"|'" + re.escape(key) + r"')"
    return re.compile(r"^(?P<indent>[ \t]+)" + name + r"\s*:\s*(?P<lit>" + STR_SEQ + r")\s*,[ \t]*\n", re.M)


def set_key(text, kind, lang, key, value, new, scope=None):
    body_start, body_end = lang_block(text, kind, lang, scope)
    rx = key_regex(kind, key)
    matches = list(rx.finditer(text, body_start, body_end))
    literal = dart_literal(value) if kind == 'dart' else js_literal(value)
    if len(matches) > 1:
        raise Conflict(f'key {key!r} defined {len(matches)} times in {lang!r} block')
    if matches:
        m = matches[0]
        indent = m.group('indent')
        one_line = f"{indent}{quote_key(kind, key)}: {literal},\n"
        if len(one_line.rstrip('\n')) > 80 and kind == 'dart':
            replacement = f"{indent}{quote_key(kind, key)}:\n{indent}    {literal},\n"
        else:
            replacement = one_line
        status = 'exists' if new else ('same' if m.group(0) == replacement else 'changed')
        if m.group(0) == replacement and new:
            status = 'exists(same)'
        return text[: m.start()] + replacement + text[m.end():], status
    if not new:
        raise Conflict(f'key {key!r} not found in {lang!r} block (mark "new": true to add)')
    # insert before the closing brace line of the block
    close_line_start = text.rfind('\n', 0, body_end) + 1
    indent = '      ' if kind == 'dart' else '    '
    one_line = f"{indent}{quote_key(kind, key)}: {literal},\n"
    if len(one_line.rstrip('\n')) > 80 and kind == 'dart':
        one_line = f"{indent}{quote_key(kind, key)}:\n{indent}    {literal},\n"
    return text[:close_line_start] + one_line + text[close_line_start:], 'added'


def delete_key(text, kind, lang, key, scope=None):
    body_start, body_end = lang_block(text, kind, lang, scope)
    rx = key_regex(kind, key)
    matches = list(rx.finditer(text, body_start, body_end))
    if not matches:
        return text, 'absent'
    for m in reversed(matches):
        text = text[: m.start()] + text[m.end():]
    return text, 'deleted'


def quote_key(kind, key):
    return f"'{key}'" if kind == 'dart' else key


def languages_in(text, kind, scope=None):
    start, end = scope if scope else (0, len(text))
    rx = r"^    '([a-z]{2})'\s*:\s*\{" if kind == 'dart' else r"^\s{2}([a-z]{2})\s*:\s*\{"
    return re.compile(rx, re.M).findall(text, start, end)


# --------------------------------------------------------------------------
# JSON paths

PATH_TOKEN = re.compile(r"([^.\[\]]+)|\[(\d+)\]|\[(\w+)=([^\]]+)\]")


def json_set(data, path, value):
    tokens = PATH_TOKEN.findall(path)
    node = data
    for i, (name, index, sel_key, sel_val) in enumerate(tokens):
        last = i == len(tokens) - 1
        if name:
            if last:
                old = node.get(name) if isinstance(node, dict) else None
                if not isinstance(node, dict) or name not in node:
                    raise Conflict(f'path {path!r}: no field {name!r}')
                node[name] = value
                return old
            node = node[name]
        elif index:
            node = node[int(index)]
        else:
            hits = [item for item in node if str(item.get(sel_key)) == sel_val]
            if len(hits) != 1:
                raise Conflict(f'path {path!r}: selector [{sel_key}={sel_val}] matched {len(hits)}')
            node = hits[0]
    raise Conflict(f'path {path!r}: empty')


def dump_json(value, indent=0):
    """json.dumps(indent=2) style, but lists of scalars stay on one line
    (the repo's JSON files are written that way)."""
    pad = '  ' * indent
    if isinstance(value, dict):
        if not value:
            return '{}'
        items = [f'{pad}  {json.dumps(k, ensure_ascii=False)}: {dump_json(v, indent + 1)}' for k, v in value.items()]
        return '{\n' + ',\n'.join(items) + '\n' + pad + '}'
    if isinstance(value, list):
        if all(not isinstance(v, (dict, list)) for v in value):
            return '[' + ', '.join(json.dumps(v, ensure_ascii=False) for v in value) + ']'
        items = [f'{pad}  {dump_json(v, indent + 1)}' for v in value]
        return '[\n' + ',\n'.join(items) + '\n' + pad + ']'
    return json.dumps(value, ensure_ascii=False)


# --------------------------------------------------------------------------
# info-content.js paths

def info_content_set(text, path, value):
    m = re.fullmatch(r'HOW_IT_WORKS_CONTENT\.([a-z]{2})\.(?:(title|intro)|flows\[(\d+)\]\.(title|steps))', path)
    if not m:
        raise Conflict(f'unsupported info-content path {path!r}')
    lang, top_field, flow_index, flow_field = m.groups()
    body_start, body_end = lang_block(text, 'js', lang)
    if top_field:
        return replace_field_literal(text, body_start, body_end, top_field, value, indent='    ')
    # locate the n-th flow object inside flows: [
    flows = re.compile(r'^\s+flows:\s*\[', re.M).search(text, body_start, body_end)
    if not flows:
        raise Conflict(f'{path}: flows not found')
    objs = []
    i = flows.end()
    while True:
        blk = find_block(text, r'^\s+\{', i, body_end)
        if not blk:
            break
        objs.append(blk)
        i = blk[1] + 1
    idx = int(flow_index)
    if idx >= len(objs):
        raise Conflict(f'{path}: only {len(objs)} flows')
    o_start, o_end = objs[idx]
    if flow_field == 'title':
        return replace_field_literal(text, o_start, o_end, 'title', value, indent='        ')
    if not isinstance(value, list):
        raise Conflict(f'{path}: steps value must be a list')
    sm = re.compile(r'steps:\s*\[').search(text, o_start, o_end)
    if not sm:
        raise Conflict(f'{path}: steps not found')
    close = matching_bracket(text, sm.end() - 1)
    old = text[sm.start(): close + 1]
    line_start = text.rfind('\n', 0, sm.start()) + 1
    inline = text[line_start: sm.start()].strip() != ''
    if inline:
        # one-line flow object: keep the steps on one line
        new = 'steps: [' + ', '.join(js_literal(step) for step in value) + ']'
    else:
        indent = text[line_start: sm.start()]
        items = ''.join(f"\n{indent}  {js_literal(step)}," for step in value)
        new = f"steps: [{items}\n{indent}]"
    status = 'same' if old == new else 'changed'
    return text[: sm.start()] + new + text[close + 1:], status


def matching_bracket(text, open_index):
    depth = 0
    in_str = None
    i = open_index
    while i < len(text):
        ch = text[i]
        if in_str:
            if ch == '\\':
                i += 2
                continue
            if ch == in_str:
                in_str = None
        elif ch in ("'", '"', '`'):
            in_str = ch
        elif ch == '[':
            depth += 1
        elif ch == ']':
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise Conflict('unbalanced [')


def replace_field_literal(text, start, end, field, value, indent):
    rx = re.compile(r'^' + indent + field + r':\s*(?:\n\s*)?' + STR + r',\n', re.M)
    m = rx.search(text, start, end)
    if not m:
        raise Conflict(f'field {field!r} not found')
    line = f"{indent}{field}: {js_literal(value)},\n"
    if len(line) > 100:
        line = f"{indent}{field}:\n{indent}  {js_literal(value)},\n"
    status = 'same' if m.group(0) == line else 'changed'
    return text[: m.start()] + line + text[m.end():], status


# --------------------------------------------------------------------------

def kind_of(path):
    return 'dart' if path.endswith('.dart') else 'js'


def apply_entries(entries, write):
    by_file = {}
    for e in entries:
        by_file.setdefault(e['file'], []).append(e)

    conflicts = 0
    for rel, items in by_file.items():
        path = ROOT / rel
        if not path.exists():
            print(f'!! {rel}: file not found ({len(items)} entries)')
            conflicts += len(items)
            continue
        original = path.read_text(encoding='utf-8')
        text = original
        json_data = None
        file_conflicts = []
        counts = {}
        for e in items:
            label = e.get('key') or e.get('path') or (e.get('find', '')[:40] + '…')
            try:
                if 'find' in e:
                    n = text.count(e['find'])
                    if n != 1:
                        raise Conflict(f'find occurs {n} times: {e["find"][:60]!r}')
                    status = 'same' if e['find'] == e['replace'] else 'changed'
                    text = text.replace(e['find'], e['replace'])
                elif e.get('delete'):
                    kind = kind_of(rel)
                    langs = [e['lang']] if e.get('lang') else languages_in(text, kind)
                    status = 'absent'
                    for lang in langs:
                        text, s = delete_key(text, kind, lang, e['key'])
                        if s == 'deleted':
                            status = 'deleted'
                elif 'path' in e:
                    if rel.endswith('.json'):
                        if json_data is None:
                            json_data = json.loads(text)
                        old = json_set(json_data, e['path'], e['value'])
                        status = 'same' if old == e['value'] else 'changed'
                    else:
                        text, status = info_content_set(text, e['path'], e['value'])
                elif 'block' in e:
                    scope = find_block(text, r'^const ' + re.escape(e['block']) + r'\s*=\s*\{')
                    if not scope:
                        raise Conflict(f'block {e["block"]!r} not found')
                    text, status = set_key(text, 'js', e['lang'], e['key'], e['value'], e.get('new'), scope)
                else:
                    text, status = set_key(text, kind_of(rel), e['lang'], e['key'], e['value'], e.get('new'))
                counts[status] = counts.get(status, 0) + 1
            except Conflict as err:
                file_conflicts.append(f'   [{e.get("lang", "-")}] {label}: {err}')
        if json_data is not None:
            text = dump_json(json_data) + '\n'
        summary = ', '.join(f'{k} {v}' for k, v in sorted(counts.items()))
        mark = '!!' if file_conflicts else 'ok'
        print(f'{mark} {rel}: {len(items)} entries — {summary or "nothing applied"}')
        for line in file_conflicts:
            print(line)
        conflicts += len(file_conflicts)
        if write and not file_conflicts and text != original:
            path.write_text(text, encoding='utf-8')
            print(f'   written')
    return conflicts


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('decks', nargs='+')
    parser.add_argument('--apply', action='store_true', help='write files (default: dry run)')
    parser.add_argument('--only', help='apply only entries whose file starts with this prefix')
    args = parser.parse_args()

    entries = []
    for deck in args.decks:
        data = json.loads(Path(deck).read_text(encoding='utf-8'))
        items = data['entries'] if isinstance(data, dict) else data
        entries.extend(items)
    if args.only:
        entries = [e for e in entries if e['file'].startswith(args.only)]
    print(('APPLY' if args.apply else 'DRY RUN') + f': {len(entries)} entries')
    conflicts = apply_entries(entries, write=args.apply)
    print(f'conflicts: {conflicts}')
    sys.exit(1 if conflicts else 0)


if __name__ == '__main__':
    main()
