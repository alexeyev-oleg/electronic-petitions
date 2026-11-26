#!/usr/bin/env python3
"""Apply the G.E.S.H.E.R. launcher icons to a Flutter Android app.

Built from the SVG sources in shared/brand/ (see scripts/build-gesher-icon-svg.py):
  - adaptive icon: ic_launcher_foreground (mark inside the 66 dp safe circle) and the
    ic_launcher_background colour of the app;
  - legacy ic_launcher.png in every density (the app has no round variant).
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

sys.dont_write_bytecode = True  # keep scripts/ free of __pycache__
sys.path.insert(0, str(Path(__file__).resolve().parent))
import gesher_icon_svg as svg  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
BRAND = ROOT / 'shared/brand'

LEGACY_SIZES = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
}

# Adaptive layer is 108 dp.
FOREGROUND_SIZES = {
    'mipmap-mdpi': 108,
    'mipmap-hdpi': 162,
    'mipmap-xhdpi': 216,
    'mipmap-xxhdpi': 324,
    'mipmap-xxxhdpi': 432,
}

ADAPTIVE_ICON_XML = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@color/ic_launcher_background"/>
  <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""


def write_png(image, target: Path) -> None:
    target.parent.mkdir(parents=True, exist_ok=True)
    image.save(target, format='PNG', optimize=True)


def set_launcher_background(colors_xml: Path, color: str) -> None:
    content = colors_xml.read_text(encoding='utf-8')
    entry = f'<color name="ic_launcher_background">{color}</color>'
    if 'ic_launcher_background' in content:
        content = re.sub(r'<color name="ic_launcher_background">[^<]*</color>', entry, content)
    elif '</resources>' in content:
        content = content.replace('</resources>', f'    {entry}\n</resources>')
    else:
        raise ValueError(f'Unexpected colors.xml format: {colors_xml}')
    colors_xml.write_text(content, encoding='utf-8')


def apply_icons(app_dir: Path) -> None:
    name = app_dir.name.removesuffix('_app')
    full = BRAND / f'app-icon-{name}.svg'
    foreground = BRAND / f'app-icon-{name}-foreground.svg'
    for path in (full, foreground):
        if not path.is_file():
            raise FileNotFoundError(f'Missing {path}: run scripts/build-gesher-icon-svg.py')

    res_dir = app_dir / 'android/app/src/main/res'
    set_launcher_background(res_dir / 'values/colors.xml', svg.background_hex(full))

    for folder, size in LEGACY_SIZES.items():
        write_png(
            svg.render(full, size, transparent=False).convert('RGB'),
            res_dir / folder / 'ic_launcher.png',
        )
    for folder, size in FOREGROUND_SIZES.items():
        write_png(
            svg.render(foreground, size, transparent=True),
            res_dir / folder / 'ic_launcher_foreground.png',
        )

    adaptive_dir = res_dir / 'mipmap-anydpi-v26'
    adaptive_dir.mkdir(parents=True, exist_ok=True)
    (adaptive_dir / 'ic_launcher.xml').write_text(ADAPTIVE_ICON_XML, encoding='utf-8')
    print(f'Applied launcher icons for {app_dir.name}')


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        'app_dir',
        nargs='*',
        type=Path,
        help='Flutter app directories (default: resident_app and inspector_app)',
    )
    args = parser.parse_args()
    app_dirs = args.app_dir or [ROOT / 'apps/resident_app', ROOT / 'apps/inspector_app']
    for app_dir in app_dirs:
        apply_icons(app_dir.resolve())
    return 0


if __name__ == '__main__':
    sys.exit(main())
