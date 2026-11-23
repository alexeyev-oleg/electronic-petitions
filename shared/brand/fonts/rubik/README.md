# Rubik (brand font)

Font of all four clients (`docs/design/style.md`). SIL Open Font License 1.1, see `OFL.txt`.
Copyright 2015 The Rubik Project Authors (https://github.com/googlefonts/rubik).
One family covers Latin, Cyrillic, Hebrew and Arabic. Never loaded from Google Fonts or
another CDN: files live in the repository.

## Files

| Weight | Name | Web | Flutter |
|---|---|---|---|
| 400 | Regular | `Rubik-Regular.woff2` | `Rubik-Regular.ttf` |
| 500 | Medium | `Rubik-Medium.woff2` | `Rubik-Medium.ttf` |
| 600 | SemiBold | `Rubik-SemiBold.woff2` | `Rubik-SemiBold.ttf` |
| 700 | Bold | `Rubik-Bold.woff2` | `Rubik-Bold.ttf` |

Full glyph sets (1174 glyphs each, no subsetting). Upright only, no italics.

## Origin

Source: `ofl/rubik/Rubik[wght].ttf` (variable, wght 300-900) from github.com/google/fonts at
commit `e09ebe46ba39be6077deb3fe9a866fce278bb9f8` (2026-11-18). The repository has no static
files, so the four weights were cut with fontTools:

```bash
python3 -m venv /tmp/rubik-venv && /tmp/rubik-venv/bin/pip install fonttools brotli
for pair in 400:Regular 500:Medium 600:SemiBold 700:Bold; do
  w=${pair%%:*}; n=${pair##*:}
  /tmp/rubik-venv/bin/fonttools varLib.instancer "Rubik[wght].ttf" wght=$w \
    --update-name-table -o "Rubik-$n.ttf"
  /tmp/rubik-venv/bin/fonttools ttLib.woff2 compress -o "Rubik-$n.woff2" "Rubik-$n.ttf"
done
```

(`brotli` is needed only for woff2.) The tools are not a project dependency.

## How it will be wired (steps 3.3 / 3.4, not done yet)

- **Web (3.3):** the generated `css/design-tokens.css` of each web app already holds the
  `@font-face` rules with the path `../fonts/rubik/Rubik-<Name>.woff2`. Step 3.3 copies the
  four `woff2` files (and `OFL.txt`) into `apps/public_web/fonts/rubik/` and
  `apps/admin_web/fonts/rubik/` and links `design-tokens.css`. The path prefix is
  `font.webUrlPrefix` in `shared/design/tokens.json`.
- **Apps (3.4):** copy the four `ttf` (and `OFL.txt`) into `apps/<app>/assets/fonts/rubik/` and
  declare them in `pubspec.yaml`:

  ```yaml
  flutter:
    fonts:
      - family: Rubik
        fonts:
          - asset: assets/fonts/rubik/Rubik-Regular.ttf
            weight: 400
          - asset: assets/fonts/rubik/Rubik-Medium.ttf
            weight: 500
          - asset: assets/fonts/rubik/Rubik-SemiBold.ttf
            weight: 600
          - asset: assets/fonts/rubik/Rubik-Bold.ttf
            weight: 700
  ```

  `ThemeData(fontFamily: DsFont.family)` and `DsText` styles then pick the weights.
- To keep one source of truth, the copies should be made by a script (like
  `scripts/sync-shared-content.sh`) and checked in CI, not edited by hand.
