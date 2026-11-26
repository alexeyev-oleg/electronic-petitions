#!/usr/bin/env python3
"""Write the app icon SVG sources into shared/brand/ (letter G turned into outlines).

Run only when the icon geometry or colours change; the result is committed, so the
sources do not depend on an installed font. Needs fontTools (a dev tool, not a
project dependency): pip install fonttools

Geometry in a 0..108 box (decision of 25.11.2026): the letter G is Rubik Bold (700)
from shared/brand/fonts/rubik, size 58, centred on x=43 by its advance width, baseline
y=74; the stone is a fixed path, translate(67 56) scale(0.18).

Each app gets two files: the full icon (background + mark, used for legacy launchers,
iOS and assets/brand/app_icon.png) and the foreground layer (mark only, scaled evenly
about the centre so it fits the 66 dp safe circle of an Android adaptive icon).
"""

from __future__ import annotations

import sys
from pathlib import Path

try:
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.ttLib import TTFont
except ImportError as exc:  # pragma: no cover
    raise SystemExit('fontTools is required: pip install fonttools') from exc

sys.dont_write_bytecode = True  # keep scripts/ free of __pycache__
sys.path.insert(0, str(Path(__file__).resolve().parent))
import gesher_icon_svg as svg  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
BRAND = ROOT / 'shared/brand'
FONT = BRAND / 'fonts/rubik/Rubik-Bold.ttf'

BOX = 108
CENTER = BOX / 2
FONT_SIZE = 58
GLYPH_CENTER_X = 43
BASELINE_Y = 74
SAFE_RADIUS = 33  # Android adaptive icon safe circle: 66 dp across
MARGIN = 0.5  # keep the mark this far inside the safe circle
STONE_D = 'M47 6 C71 3 94 19 95 46 C96 74 77 95 49 94 C22 93 5 74 6 47 C7 21 24 8 47 6 Z'
STONE_TRANSFORM = 'translate(67 56) scale(0.18)'

APPS = {
    # name: (background, letter, stone)
    'resident': ('#FBF9F6', '#2B2B2B', '#C6643C'),
    'inspector': ('#2B2B2B', '#FFFFFF', '#C6643C'),
}


def glyph_path() -> str:
    font = TTFont(FONT)
    glyphs = font.getGlyphSet()
    name = font.getBestCmap()[ord('G')]
    scale = FONT_SIZE / font['head'].unitsPerEm
    advance = font['hmtx'][name][0] * scale
    pen = SVGPathPen(glyphs, ntos=lambda v: f'{v:.3f}'.rstrip('0').rstrip('.'))
    # font units -> icon box: scale, flip y, move to the anchor point
    transform = (scale, 0, 0, -scale, GLYPH_CENTER_X - advance / 2, BASELINE_Y)
    glyphs[name].draw(TransformPen(pen, transform))
    return pen.getCommands()


def svg_text(title: str, background: str | None, letter: str, stone: str,
             glyph: str, factor: float | None) -> str:
    shapes = [f'<path d="{glyph}" fill="{letter}"/>',
              f'<path d="{STONE_D}" transform="{STONE_TRANSFORM}" fill="{stone}"/>']
    if factor is not None:
        shapes = [f'<g transform="translate({CENTER:g} {CENTER:g}) scale({factor:.5f}) '
                  f'translate(-{CENTER:g} -{CENTER:g})">', *shapes, '</g>']
    if background is not None:
        shapes.insert(0, f'<rect width="{BOX}" height="{BOX}" fill="{background}"/>')
    body = '\n  '.join(shapes)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {BOX} {BOX}" '
            f'width="{BOX}" height="{BOX}">\n  <title>{title}</title>\n  {body}\n</svg>\n')


def main() -> int:
    glyph = glyph_path()
    for app, (background, letter, stone) in APPS.items():
        full = BRAND / f'app-icon-{app}.svg'
        foreground = BRAND / f'app-icon-{app}-foreground.svg'
        full.write_text(svg_text(f'G.E.S.H.E.R. {app} app icon', background, letter,
                                 stone, glyph, None), encoding='utf-8')
        radius = svg.mark_radius(full, CENTER)
        factor = min(1.0, (SAFE_RADIUS - MARGIN) / radius)
        foreground.write_text(
            svg_text(f'G.E.S.H.E.R. {app} app icon, foreground layer', None, letter,
                     stone, glyph, factor), encoding='utf-8')
        print(f'{full.name}: mark radius {radius:.2f}; {foreground.name}: scale {factor:.5f}'
              f' -> radius {radius * factor:.2f} (safe {SAFE_RADIUS})')
    return 0


if __name__ == '__main__':
    sys.exit(main())
