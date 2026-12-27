# Pictures to try colors on

For effects, palettes, dithers and conversions: open one, change it, compare.

- **PHOTOS**: 34 free photographs and screenshots - nature, landscapes, weather, space, portraits,
  food, art, infographics, games and programs. `CREDITS.md` says what each is good for, who made it and its license.
  They are not in the repository: `python3 DEV/samples/fetch-photos.py` gets them from Wikimedia Commons.
- **CHARTS**: made by DRAW's own script (`DEV/samples/color-charts.py`), so every value in them is known.

| Chart | What it shows |
|---|---|
| GRAY-256 | every gray once, with its number |
| GAMMA | a gray ramp, 16 grays, and grays between black and white lines: the gray that looks like the lines is your screen's middle |
| COLOR-BARS | the pure colors at 255, 191, 128 and 64, then a ramp of each |
| RGB-729 | 9 steps each of red, green and blue |
| HUE-LIGHTNESS, HUE-SATURATION | every hue, black to white and white to full |
| SWATCHES-216 | 24 hues in 9 steps, with their hex values |
| SKIN-TONES | eight skins, each from shade to highlight |
| SOFT-BLEND | slow blends: bands show at once |
| TRANSPARENCY | eight colors, solid to clear |
| DETAIL | lines and checkers of 1, 2, 4 and 8 pixels, rings and rays: for blur, sharpen and scaling |

An effect that seems to do nothing: try it on COLOR-BARS. GAMMA, for one, never changes a channel that is 0 or 255
(the top row), only what is between. Teletext pages and other pictures in pure colors have nothing in between.
