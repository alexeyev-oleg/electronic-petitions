#!/usr/bin/env python3
"""Generate CSS and Dart design tokens from shared/design/tokens.json.

Standard library only.

  python3 scripts/generate-design-tokens.py          write generated files
  python3 scripts/generate-design-tokens.py --check  exit 1 if a generated file
                                                     is stale or a colour pair is
                                                     below its contrast threshold

Generated files (do not edit by hand):
  apps/public_web/css/design-tokens.css
  apps/admin_web/css/design-tokens.css
  apps/resident_app/lib/app/theme/design_tokens.dart
  apps/inspector_app/lib/app/theme/design_tokens.dart
  apps/public_web/js/status-map.js
  apps/admin_web/js/status-map.js
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOKENS = ROOT / "shared" / "design" / "tokens.json"
SOURCE_REL = "shared/design/tokens.json"
SCRIPT_REL = "scripts/generate-design-tokens.py"

CSS_OUTPUTS = [
    ROOT / "apps" / "public_web" / "css" / "design-tokens.css",
    ROOT / "apps" / "admin_web" / "css" / "design-tokens.css",
]
JS_OUTPUTS = [
    ROOT / "apps" / "public_web" / "js" / "status-map.js",
    ROOT / "apps" / "admin_web" / "js" / "status-map.js",
]
DART_OUTPUTS = [
    ROOT / "apps" / "resident_app" / "lib" / "app" / "theme" / "design_tokens.dart",
    ROOT / "apps" / "inspector_app" / "lib" / "app" / "theme" / "design_tokens.dart",
]

HEX_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")
MEANINGS_ORDER = ["neutral", "review", "active", "success", "danger"]

HEADER_LINES = [
    "GENERATED FILE - DO NOT EDIT BY HAND.",
    f"Source: {SOURCE_REL}. Generator: {SCRIPT_REL}.",
    "Change a value in the source, then run the generator.",
]


# --------------------------------------------------------------------------
# helpers


def kebab(name: str) -> str:
    """textSecondary -> text-secondary; 2xl stays 2xl."""
    return re.sub(r"(?<=[a-z0-9])([A-Z])", lambda m: "-" + m.group(1).lower(), name).lower()


def dart_name(name: str) -> str:
    """Valid Dart identifier: 2xl -> xl2 (an identifier cannot start with a digit)."""
    m = re.match(r"^(\d+)([a-zA-Z]+)$", name)
    if m:
        return f"{m.group(2)}{m.group(1)}"
    return name


def num(value: float | int) -> str:
    """Number without a trailing .0 (28 -> '28', 0.06 -> '0.06')."""
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    return str(value)


def css_hex(value: str) -> str:
    return value.lower()


def dart_color(value: str, alpha: float = 1.0) -> str:
    a = round(alpha * 255)
    return f"Color(0x{a:02X}{value[1:].upper()})"


def rgb(value: str) -> tuple[int, int, int]:
    return int(value[1:3], 16), int(value[3:5], 16), int(value[5:7], 16)


def luminance(value: str) -> float:
    def channel(c: int) -> float:
        s = c / 255
        return s / 12.92 if s <= 0.03928 else ((s + 0.055) / 1.055) ** 2.4

    r, g, b = rgb(value)
    return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)


def contrast(fg: str, bg: str) -> float:
    a, b = luminance(fg), luminance(bg)
    hi, lo = max(a, b), min(a, b)
    return (hi + 0.05) / (lo + 0.05)


def load_tokens() -> dict:
    with TOKENS.open(encoding="utf-8") as fh:
        return json.load(fh)


# --------------------------------------------------------------------------
# validation of the source file itself


def validate_tokens(t: dict) -> list[str]:
    errors: list[str] = []

    def check_hex(where: str, value: object) -> None:
        if not isinstance(value, str) or not HEX_RE.match(value):
            errors.append(f"{where}: '{value}' is not a #RRGGBB colour")

    for name, value in t["colors"].items():
        check_hex(f"colors.{name}", value)
    for name, spec in t["colorsAlpha"].items():
        check_hex(f"colorsAlpha.{name}.color", spec["color"])
        if not 0 < spec["alpha"] < 1:
            errors.append(f"colorsAlpha.{name}.alpha must be between 0 and 1")
    for meaning, parts in t["status"].items():
        for part, value in parts.items():
            check_hex(f"status.{meaning}.{part}", value)
    for name, sh in t["shadow"].items():
        check_hex(f"shadow.{name}.color", sh["color"])

    if list(t["status"]) != MEANINGS_ORDER:
        errors.append(f"status meanings must be exactly {MEANINGS_ORDER}")
    if set(t["statusMap"]) != set(t["status"]):
        errors.append("statusMap must list the same meanings as status")
    seen: dict[str, str] = {}
    for meaning, keys in t["statusMap"].items():
        for key in keys:
            if key in seen:
                errors.append(f"statusMap: key '{key}' is in both '{seen[key]}' and '{meaning}'")
            seen[key] = meaning

    for name, style in t["type"].items():
        size = style.get("size")
        if size is not None and size < t["font"]["minSize"]:
            errors.append(f"type.{name}: size {size} is below minimum {t['font']['minSize']}")
    return errors


def resolve(t: dict, path: str) -> str:
    parts = path.split(".")
    if len(parts) == 1:
        return t["colors"][parts[0]]
    if parts[0] == "status" and len(parts) == 3:
        return t["status"][parts[1]][parts[2]]
    raise KeyError(path)


def check_contrast(t: dict) -> tuple[list[str], list[str]]:
    """Return (report lines, failures)."""
    lines: list[str] = []
    failures: list[str] = []
    for pair in t["contrast"]["pairs"]:
        try:
            fg, bg = resolve(t, pair["fg"]), resolve(t, pair["bg"])
        except KeyError as exc:
            failures.append(f"contrast: unknown colour {exc}")
            continue
        ratio = contrast(fg, bg)
        ok = ratio >= pair["min"]
        lines.append(f"  {'ok  ' if ok else 'FAIL'} {pair['fg']} on {pair['bg']}: {ratio:.2f} (min {num(pair['min'])})")
        if not ok:
            failures.append(
                f"contrast: {pair['fg']} ({fg}) on {pair['bg']} ({bg}) is {ratio:.2f}, "
                f"needs {num(pair['min'])}"
            )
    return lines, failures


# --------------------------------------------------------------------------
# CSS


def gen_css(t: dict) -> str:
    font = t["font"]
    out: list[str] = ["/*"]
    out += [f" * {line}" for line in HEADER_LINES]
    out += [" * Every token carries the --g- prefix; no other custom property holds a colour, font or size.", " */", ""]

    prefix = font["webUrlPrefix"]
    for weight, style_name in font["weights"].items():
        out += [
            "@font-face {",
            f'  font-family: "{font["family"]}";',
            "  font-style: normal;",
            f"  font-weight: {weight};",
            "  font-display: swap;",
            f'  src: url("{prefix}{font["family"]}-{style_name}.woff2") format("woff2");',
            "}",
            "",
        ]

    out.append(":root {")

    def block(title: str) -> None:
        out.append(f"  /* {title} */")

    block("Colours")
    for name, value in t["colors"].items():
        out.append(f"  --g-color-{kebab(name)}: {css_hex(value)};")

    for name, spec in t["colorsAlpha"].items():
        r, g, b = rgb(spec["color"])
        out.append(f"  --g-color-{kebab(name)}: rgba({r}, {g}, {b}, {spec['alpha']:g});")

    out.append("")
    block("Statuses: fg / bg / dot")
    for meaning, parts in t["status"].items():
        for part in ("fg", "bg", "dot"):
            out.append(f"  --g-status-{meaning}-{part}: {css_hex(parts[part])};")

    out.append("")
    block("Typography")
    stack = ", ".join([f'"{font["family"]}"'] + font["webFallback"])
    out.append(f"  --g-font-sans: {stack};")
    out.append(f"  --g-line-arabic: {num(font['arabicLineHeight'])};")
    out.append(f"  --g-font-size-min: {num(font['minSize'])}px;")
    for name, st in t["type"].items():
        k = kebab(name)
        if "sizeCss" in st:
            out.append(f"  --g-type-{k}-size: {st['sizeCss']};")
            out.append(f"  --g-type-{k}-line: {num(st['lineRatio'])};")
        else:
            out.append(f"  --g-type-{k}-size: {num(st['size'])}px;")
            out.append(f"  --g-type-{k}-line: {num(st['line'])}px;")
        out.append(f"  --g-type-{k}-weight: {st['weight']};")
        if "uppercaseTrackingEm" in st:
            out.append(f"  --g-type-{k}-tracking-upper: {num(st['uppercaseTrackingEm'])}em;")

    out.append("")
    block("Spacing")
    for name, value in t["spacing"].items():
        out.append(f"  --g-space-{kebab(name)}: {num(value)}px;")

    out.append("")
    block("Radius")
    for name, value in t["radius"].items():
        out.append(f"  --g-radius-{kebab(name)}: {num(value)}px;")

    out.append("")
    block("Shadow")
    for name, sh in t["shadow"].items():
        r, g, b = rgb(sh["color"])
        alpha = f"{sh['alpha']:g}".lstrip("0")
        out.append(
            f"  --g-shadow-{kebab(name)}: {num(sh['x'])}px {num(sh['y'])}px {num(sh['blur'])}px "
            f"rgba({r}, {g}, {b}, {alpha});"
        )

    out.append("")
    block("Sizes")
    for name, value in t["size"].items():
        out.append(f"  --g-size-{kebab(name)}: {num(value)}px;")

    out += ["}", ""]
    return "\n".join(out)


# --------------------------------------------------------------------------
# Dart


def gen_dart(t: dict) -> str:
    font = t["font"]
    o: list[str] = []
    o += [f"// {line}" for line in HEADER_LINES]
    o += [
        "// ignore_for_file: public_member_api_docs",
        "",
        "import 'package:flutter/painting.dart';",
        "",
        "/// Base and terracotta colours (docs/design/style.md).",
        "abstract final class DsColors {",
    ]
    for name, value in t["colors"].items():
        o.append(f"  static const {dart_name(name)} = {dart_color(value)};")
    for name, spec in t["colorsAlpha"].items():
        o.append(f"  static const {dart_name(name)} = {dart_color(spec['color'], spec['alpha'])};")
    o += ["}", ""]

    o += [
        "/// The five status meanings, the same in every client.",
        "enum DsStatusMeaning { " + ", ".join(t["status"]) + " }",
        "",
        "/// Chip colours of one status meaning: dark text on a light tint plus a dot.",
        "class DsStatusColors {",
        "  const DsStatusColors({required this.fg, required this.bg, required this.dot});",
        "",
        "  final Color fg;",
        "  final Color bg;",
        "  final Color dot;",
        "}",
        "",
        "abstract final class DsStatus {",
    ]
    for meaning, parts in t["status"].items():
        o += [
            f"  static const {meaning} = DsStatusColors(",
            f"    fg: {dart_color(parts['fg'])},",
            f"    bg: {dart_color(parts['bg'])},",
            f"    dot: {dart_color(parts['dot'])},",
            "  );",
        ]
    o += ["", "  static const Map<DsStatusMeaning, DsStatusColors> byMeaning = {"]
    for meaning in t["status"]:
        o.append(f"    DsStatusMeaning.{meaning}: {meaning},")
    o += ["  };", "", "  /// Status key -> meaning. A key missing here falls back to neutral."]
    o.append("  static const Map<String, DsStatusMeaning> keyMeaning = {")
    for meaning, keys in t["statusMap"].items():
        for key in keys:
            o.append(f"    '{key}': DsStatusMeaning.{meaning},")
    o += [
        "  };",
        "",
        "  static DsStatusMeaning meaningOf(String statusKey) =>",
        "      keyMeaning[statusKey.trim().toLowerCase()] ?? DsStatusMeaning.neutral;",
        "",
        "  static DsStatusColors colorsOf(String statusKey) =>",
        "      byMeaning[meaningOf(statusKey)]!;",
        "}",
        "",
    ]

    o += ["abstract final class DsFont {", f"  static const family = '{font['family']}';"]
    o += [f"  static const arabicLineHeight = {num(font['arabicLineHeight'])};"]
    o += [f"  static const minSize = {num(font['minSize'])}.0;", "}", ""]

    o += [
        "/// Text scale. Flutter sizes are logical pixels; `height` is line / size.",
        "abstract final class DsText {",
    ]
    for name, st in t["type"].items():
        if "size" not in st:
            o.append(f"  // {name}: public site hero only, not used in the apps.")
            continue
        o += [
            f"  static const {name} = TextStyle(",
            "    fontFamily: DsFont.family,",
            f"    fontSize: {num(st['size'])},",
            f"    height: {num(st['line'])} / {num(st['size'])},",
            f"    fontWeight: FontWeight.w{st['weight']},",
            "  );",
        ]
    caption = t["type"]["caption"]
    tracking = round(caption["size"] * caption["uppercaseTrackingEm"], 4)
    o += [
        "",
        "  /// Extra letter spacing for an uppercase caption (0.06em).",
        f"  static const captionUppercaseLetterSpacing = {num(tracking)};",
        "",
        "  /// Flutter TextTheme slot -> style.",
        "  static const Map<String, TextStyle> byTextThemeSlot = {",
    ]
    for name, st in t["type"].items():
        if st.get("flutter"):
            o.append(f"    '{st['flutter']}': {name},")
    o += ["  };", "}", ""]

    o += ["abstract final class DsSpacing {"]
    for name, value in t["spacing"].items():
        o.append(f"  static const double {dart_name(name)} = {num(value)};")
    o += ["}", "", "abstract final class DsRadius {"]
    for name, value in t["radius"].items():
        o.append(f"  static const double {dart_name(name)} = {num(value)};")
    o += ["}", "", "abstract final class DsShadow {"]
    for name, sh in t["shadow"].items():
        color = dart_color(sh["color"], sh["alpha"])
        offset = f"Offset({num(sh['x'])}, {num(sh['y'])})"
        blur = num(sh["blur"])
        one_line = f"    BoxShadow(color: {color}, offset: {offset}, blurRadius: {blur}),"
        o.append(f"  static const {dart_name(name)} = <BoxShadow>[")
        if len(one_line) <= 80:  # same wrapping as `dart format`
            o.append(one_line)
        else:
            o += [
                "    BoxShadow(",
                f"      color: {color},",
                f"      offset: {offset},",
                f"      blurRadius: {blur},",
                "    ),",
            ]
        o.append("  ];")
    o += ["}", "", "/// Minimum touch size: 48 dp in the apps (touchWeb is for reference).", "abstract final class DsSize {"]
    for name, value in t["size"].items():
        o.append(f"  static const double {dart_name(name)} = {num(value)};")
    o += ["}", ""]
    return "\n".join(o)


# --------------------------------------------------------------------------
# JS (plain script for the web clients: status key -> meaning)


def gen_js(t: dict) -> str:
    out: list[str] = ["/*"]
    out += [f" * {line}" for line in HEADER_LINES]
    out += [
        " * Classic script: defines two globals, GESHER_STATUS_MEANING and gesherStatusMeaning().",
        " */",
        "",
        "const GESHER_STATUS_MEANING = Object.freeze({",
    ]
    for meaning, keys in t["statusMap"].items():
        for key in keys:
            out.append(f"  {key}: '{meaning}',")
    out += [
        "});",
        "",
        "/** Meaning of a status key: neutral | review | active | success | danger. Unknown keys are neutral. */",
        "function gesherStatusMeaning(statusKey) {",
        "  const key = String(statusKey || '').trim().toLowerCase();",
        "  if (Object.prototype.hasOwnProperty.call(GESHER_STATUS_MEANING, key)) {",
        "    return GESHER_STATUS_MEANING[key];",
        "  }",
        "  if (typeof console !== 'undefined') console.warn('Unknown status key: ' + statusKey);",
        "  return 'neutral';",
        "}",
        "",
    ]
    return "\n".join(out)


# --------------------------------------------------------------------------


def expected_files(t: dict) -> dict[Path, str]:
    css, dart, js = gen_css(t), gen_dart(t), gen_js(t)
    files = {p: css for p in CSS_OUTPUTS}
    files.update({p: js for p in JS_OUTPUTS})
    files.update({p: dart for p in DART_OUTPUTS})
    return files


def rel(p: Path) -> str:
    return str(p.relative_to(ROOT))


def main(argv: list[str]) -> int:
    if any(a not in ("--check", "-h", "--help") for a in argv):
        print(__doc__)
        return 2
    if "-h" in argv or "--help" in argv:
        print(__doc__)
        return 0
    check = "--check" in argv

    t = load_tokens()
    errors = validate_tokens(t)
    if errors:
        print("tokens.json is invalid:")
        print("\n".join(f"  {e}" for e in errors))
        return 1

    files = expected_files(t)

    if not check:
        for path, text in files.items():
            old = path.read_text(encoding="utf-8") if path.exists() else None
            if old == text:
                print(f"  unchanged  {rel(path)}")
                continue
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
            print(f"  written    {rel(path)}")
        return 0

    problems: list[str] = []
    for path, text in files.items():
        if not path.exists():
            problems.append(f"missing: {rel(path)}")
        elif path.read_text(encoding="utf-8") != text:
            problems.append(f"stale: {rel(path)} (run {SCRIPT_REL})")
    report, failures = check_contrast(t)
    problems += failures

    print("Contrast pairs:")
    print("\n".join(report))
    if problems:
        print("\ndesign tokens check FAILED:")
        print("\n".join(f"  {p}" for p in problems))
        return 1
    print(f"\ndesign tokens check OK ({len(files)} generated files, {len(report)} contrast pairs)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
