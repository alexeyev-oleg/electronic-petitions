#!/usr/bin/env python3
"""Build the app icon PNGs from the SVG sources in shared/brand/.

For each app (resident, inspector):
  - apps/<app>/assets/brand/app_icon.png             1024 px, full icon (no alpha)
  - apps/<app>/assets/brand/app_icon_foreground.png  1024 px, adaptive foreground layer
  - apps/<app>/ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png  every size from
    Contents.json, RGB without an alpha channel

Android launcher resources are made by scripts/apply-android-launcher-icons.py.
The SVG sources come from scripts/build-gesher-icon-svg.py (design decision 25.11.2026).
Only Pillow is needed.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True  # keep scripts/ free of __pycache__
sys.path.insert(0, str(Path(__file__).resolve().parent))
import gesher_icon_svg as svg  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
BRAND = ROOT / 'shared/brand'
APPS = ['resident', 'inspector']
MASTER_SIZE = 1024


def source(app: str, foreground: bool) -> Path:
    suffix = '-foreground' if foreground else ''
    return BRAND / f'app-icon-{app}{suffix}.svg'


def save(image, target: Path, alpha: bool) -> None:
    target.parent.mkdir(parents=True, exist_ok=True)
    image = image if alpha else image.convert('RGB')
    image.save(target, format='PNG', optimize=True)
    print(f'Wrote {target.relative_to(ROOT)} {image.size[0]}x{image.size[1]} {image.mode}')


def build_app(app: str) -> None:
    app_dir = ROOT / f'apps/{app}_app'
    brand_dir = app_dir / 'assets/brand'
    full = source(app, foreground=False)
    save(svg.render(full, MASTER_SIZE, transparent=False), brand_dir / 'app_icon.png', False)
    save(
        svg.render(source(app, foreground=True), MASTER_SIZE, transparent=True),
        brand_dir / 'app_icon_foreground.png',
        True,
    )

    icon_set = app_dir / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    contents = json.loads((icon_set / 'Contents.json').read_text(encoding='utf-8'))
    for entry in contents['images']:
        points = float(entry['size'].split('x')[0])
        pixels = round(points * int(entry['scale'].rstrip('x')))
        save(svg.render(full, pixels, transparent=False), icon_set / entry['filename'], False)


def main() -> int:
    for app in APPS:
        for foreground in (False, True):
            if not source(app, foreground).is_file():
                raise SystemExit(
                    f'Missing {source(app, foreground)}: run scripts/build-gesher-icon-svg.py',
                )
        build_app(app)
    return 0


if __name__ == '__main__':
    sys.exit(main())
