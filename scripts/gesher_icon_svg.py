"""Minimal SVG renderer for the G.E.S.H.E.R. app icon sources.

The icon sources in shared/brand/ use a tiny SVG subset, so no extra
dependency is needed: Pillow rasterizes the shapes with supersampling.

Supported: <rect>, <path> (absolute M L H V C Q Z), fill colours, and the
`transform` attribute (translate, scale, matrix, in a list) on <path> and <g>.
"""

from __future__ import annotations

import math
import re
import xml.etree.ElementTree as ET
from pathlib import Path

try:
    from PIL import Image, ImageChops, ImageDraw
except ImportError as exc:  # pragma: no cover
    raise SystemExit('Pillow is required: pip install pillow') from exc

SVG_NS = '{http://www.w3.org/2000/svg}'
CURVE_STEPS = 32
Matrix = tuple[float, float, float, float, float, float]
IDENTITY: Matrix = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0)


def _multiply(m: Matrix, n: Matrix) -> Matrix:
    """Return m * n (apply n first, then m)."""
    a1, b1, c1, d1, e1, f1 = m
    a2, b2, c2, d2, e2, f2 = n
    return (
        a1 * a2 + c1 * b2,
        b1 * a2 + d1 * b2,
        a1 * c2 + c1 * d2,
        b1 * c2 + d1 * d2,
        a1 * e2 + c1 * f2 + e1,
        b1 * e2 + d1 * f2 + f1,
    )


def parse_transform(text: str | None) -> Matrix:
    matrix = IDENTITY
    for name, args in re.findall(r'(\w+)\s*\(([^)]*)\)', text or ''):
        values = [float(v) for v in re.split(r'[\s,]+', args.strip()) if v]
        if name == 'translate':
            step: Matrix = (1, 0, 0, 1, values[0], values[1] if len(values) > 1 else 0)
        elif name == 'scale':
            sy = values[1] if len(values) > 1 else values[0]
            step = (values[0], 0, 0, sy, 0, 0)
        elif name == 'matrix':
            step = tuple(values)  # type: ignore[assignment]
        else:
            raise ValueError(f'Unsupported transform: {name}')
        matrix = _multiply(matrix, step)
    return matrix


def _apply(m: Matrix, x: float, y: float) -> tuple[float, float]:
    a, b, c, d, e, f = m
    return a * x + c * y + e, b * x + d * y + f


def flatten_path(d: str, matrix: Matrix = IDENTITY) -> list[list[tuple[float, float]]]:
    """Flatten an absolute SVG path into polylines (already transformed)."""
    tokens = re.findall(r'[MLHVCQZ]|-?\d*\.?\d+(?:e-?\d+)?', d)
    subpaths: list[list[tuple[float, float]]] = []
    current: list[tuple[float, float]] = []
    pos = (0.0, 0.0)
    start = pos
    index = 0
    command = ''

    def number() -> float:
        nonlocal index
        value = float(tokens[index])
        index += 1
        return value

    while index < len(tokens):
        if tokens[index] in 'MLHVCQZ':
            command = tokens[index]
            index += 1
            if command == 'Z':
                if current:
                    subpaths.append(current)
                current = []
                pos = start
                continue
        if command == 'M':
            if current:
                subpaths.append(current)
            pos = (number(), number())
            start = pos
            current = [_apply(matrix, *pos)]
            command = 'L'  # extra pairs after M are implicit lineto
        elif command == 'L':
            pos = (number(), number())
            current.append(_apply(matrix, *pos))
        elif command == 'H':
            pos = (number(), pos[1])
            current.append(_apply(matrix, *pos))
        elif command == 'V':
            pos = (pos[0], number())
            current.append(_apply(matrix, *pos))
        elif command == 'C':
            p1 = (number(), number())
            p2 = (number(), number())
            p3 = (number(), number())
            for i in range(1, CURVE_STEPS + 1):
                t = i / CURVE_STEPS
                u = 1 - t
                x = u**3 * pos[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t**3 * p3[0]
                y = u**3 * pos[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t**3 * p3[1]
                current.append(_apply(matrix, x, y))
            pos = p3
        elif command == 'Q':
            p1 = (number(), number())
            p2 = (number(), number())
            for i in range(1, CURVE_STEPS + 1):
                t = i / CURVE_STEPS
                u = 1 - t
                x = u * u * pos[0] + 2 * u * t * p1[0] + t * t * p2[0]
                y = u * u * pos[1] + 2 * u * t * p1[1] + t * t * p2[1]
                current.append(_apply(matrix, x, y))
            pos = p2
        else:
            raise ValueError(f'Unsupported path command: {command}')
    if current:
        subpaths.append(current)
    return subpaths


def _color(value: str) -> tuple[int, int, int]:
    value = value.lstrip('#')
    return int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16)


class Shape:
    def __init__(self, fill: tuple[int, int, int], subpaths, is_rect: bool = False):
        self.fill = fill
        self.subpaths = subpaths
        self.is_rect = is_rect


def load_shapes(svg_path: Path) -> tuple[float, list[Shape]]:
    root = ET.parse(svg_path).getroot()
    view = [float(v) for v in root.get('viewBox', '0 0 108 108').split()]
    if view[:2] != [0.0, 0.0] or view[2] != view[3]:
        raise ValueError(f'{svg_path}: expected a square viewBox starting at 0 0')
    shapes: list[Shape] = []

    def walk(node: ET.Element, matrix: Matrix) -> None:
        for child in node:
            tag = child.tag.replace(SVG_NS, '')
            local = _multiply(matrix, parse_transform(child.get('transform')))
            if tag == 'g':
                walk(child, local)
            elif tag == 'rect':
                x, y = float(child.get('x', 0)), float(child.get('y', 0))
                w, h = float(child.get('width')), float(child.get('height'))
                d = f'M{x} {y}H{x + w}V{y + h}H{x}Z'
                shapes.append(Shape(_color(child.get('fill')), flatten_path(d, local), True))
            elif tag == 'path':
                shapes.append(
                    Shape(_color(child.get('fill')), flatten_path(child.get('d'), local)),
                )

    walk(root, IDENTITY)
    return view[2], shapes


def render(svg_path: Path, size: int, transparent: bool) -> Image.Image:
    """Rasterize an icon source to a size x size RGBA image."""
    box, shapes = load_shapes(svg_path)
    supersample = max(4, min(16, 4096 // size))
    big = size * supersample
    scale = big / box
    canvas = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    for shape in shapes:
        mask = Image.new('1', (big, big), 0)
        for sub in shape.subpaths:
            layer = Image.new('1', (big, big), 0)
            ImageDraw.Draw(layer).polygon([(x * scale, y * scale) for x, y in sub], fill=1)
            mask = ImageChops.logical_xor(mask, layer)  # even-odd, counters stay open
        canvas.paste(shape.fill + (255,), mask=mask)
    image = canvas.resize((size, size), Image.Resampling.BOX)
    if not transparent:
        flat = Image.new('RGB', (size, size), (0, 0, 0))
        flat.paste(image, mask=image.getchannel('A'))
        return flat.convert('RGBA')
    return image


def mark_radius(svg_path: Path, center: float) -> float:
    """Largest distance from the viewBox centre to any outline point of the mark."""
    _, shapes = load_shapes(svg_path)
    radius = 0.0
    for shape in shapes:
        if shape.is_rect:
            continue
        for sub in shape.subpaths:
            for x, y in sub:
                radius = max(radius, math.hypot(x - center, y - center))
    return radius


def background_hex(svg_path: Path) -> str:
    """Fill of the full-size background <rect> in a full icon source, e.g. '#FBF9F6'."""
    for node in ET.parse(svg_path).getroot().iter(f'{SVG_NS}rect'):
        return node.get('fill').upper()
    raise ValueError(f'{svg_path}: no background <rect>')
