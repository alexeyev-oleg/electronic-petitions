# G.E.S.H.E.R. brand assets

**Official design source (do not invent — sync from here):**

```
/Users/duck/Pictures/Projects/gesher/
```

| File | Content |
|------|---------|
| `file_0000000049c471f48165cddb29c6d7b6.png` | Brand guide — logo, colors `#2B2B2B` / `#C6643C`, mini icon **G.** |
| `ChatGPT Image … 11_41_56 (1).png` | Public website mockup |
| `ChatGPT Image … 11_41_57 (2).png` | Mobile app mockup (6 screens) |

## Colors (from brand guide)

| Token | Hex |
|-------|-----|
| Graphite | `#2B2B2B` |
| Terracotta | `#C6643C` |

## App launcher icon

Drawn from SVG sources (decision of Oleg, 25.11.2026), not cropped from the brand guide:
the letter **G** in Rubik Bold (700) plus the terracotta stone, on a 108 x 108 grid.
The letter is converted to outlines, so the sources do not depend on an installed font.

| App | Variant | Background | G | Stone |
|-----|---------|-----------|---|-------|
| Resident | A | `#FBF9F6` | `#2B2B2B` | `#C6643C` |
| Inspector | B | `#2B2B2B` | `#FFFFFF` | `#C6643C` |

| File | Use |
|------|-----|
| `app-icon-resident.svg`, `app-icon-inspector.svg` | full icon: legacy Android launcher, iOS, `assets/brand/app_icon.png` |
| `app-icon-resident-foreground.svg`, `app-icon-inspector-foreground.svg` | mark only, for the Android adaptive foreground and `assets/brand/app_icon_foreground.png`; scaled evenly about the centre (x0.994) so the mark sits inside the 66 dp safe circle |

Geometry: G size 58, centred on x=43 by its advance width, baseline y=74; stone
`translate(67 56) scale(0.18)`.

```bash
python3 scripts/generate-gesher-app-icon.py          # app_icon*.png + iOS AppIcon
python3 scripts/apply-android-launcher-icons.py      # Android adaptive + legacy icons
python3 scripts/build-gesher-icon-svg.py             # only when the geometry or colours change
```

PNGs are rasterized with Pillow only (`scripts/gesher_icon_svg.py`); the SVG rebuild
needs fontTools (`pip install fonttools`) and reads `fonts/rubik/Rubik-Bold.ttf`.
Web favicons are not part of this.

Copies of the design PNGs (brand guide, mockups) are kept in `source/` for reference.
