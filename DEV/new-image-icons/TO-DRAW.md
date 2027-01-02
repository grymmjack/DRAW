# Everything still to draw

The one list: buttons, icons, cursor marks and pictures. New ones are added here; a finished one
moves to **Done** at the end. Transparent background for all of them. Nothing waits for a
picture: until it exists DRAW shows a word, a name or what it shows today.

| Group | How many | Size |
|---|---|---|
| Retouch tools, DARK theme | 8 | 11 x 11 |
| Reselect (optional) | 1 | 16 x 16 |
| Panel buttons, placeholders to draw over | 13 | 16 x 16 and 11 x 11 |
| IGS (Atari ST) layers | 2 | as RIP's |

## Retouch tools, DARK theme (2026-12-27)

A first pass is in (2026-12-27): made from the DEFAULT ones with the colors of the other DARK icons, no
bevel. Draw over any of them. Their places: 11 x 11 in
`ASSETS/THEMES/DARK/IMAGES/TOOLBOX/`: `clone.png`, `heal.png`, `dodge.png`, `burn.png`,
`sharpen.png`, `blur.png`, `pixelate.png`, `scramble.png`.

## IGS layers (2027-01-01)

Until they exist DRAW draws a note on the layer's row and letters on the button. The layer kind: `ASSETS/THEMES/DEFAULT/IMAGES/LAYERS/layer-type-igs.png`, the
size of `layer-type-rip.png` beside it. The button IGS PANEL: `view-igs-panel-show-hide.png`, in the four places below.

## Panel buttons (2026-12-30)

Placeholders are in, made from the layer types, the FX mark, the slice tool, the `?` and the INSPECTOR button.
Draw over any of them. Each is four files: 16 x 16 for the bars in `COMMANDS/`, 11 x 11 for the
toolbox in `COMMANDS/TOOLBOX/`, in `ASSETS/THEMES/DEFAULT/IMAGES/` and `ASSETS/THEMES/DARK/IMAGES/`.
DRAW reads them when it starts.

| Button | File |
|---|---|
| TEXTMODE PANEL | `view-textmode-panel-show-hide.png` |
| TEXTMODE HELP: KEYS | `textmodehelp.png` |
| LAYER PROPERTIES | `view-layer-properties-show-hide.png` |
| 3D PANEL | `view-3d-panel-show-hide.png` |
| FILL AND STROKE PANEL | `view-fill-and-stroke-panel-show-hide.png` |
| RIP PANEL | `view-rip-panel-show-hide.png` |
| TELETEXT PANEL | `view-teletext-panel-show-hide.png` |
| SHADER PANEL | `view-shader-panel-show-hide.png` |
| CODE PANEL | `view-code-panel-show-hide.png` |
| INSPECTOR | `inspector.png` |
| LIVE EFFECTS PANEL | `view-live-effects-panel-show-hide.png` |
| SLICES PANEL | `view-slices-panel-show-hide.png` |
| DRAW STRING PANEL | `view-draw-string-panel-show-hide.png` |

## All other commands (2026-12-30)

381 placeholders for commands that showed letters. Two ways to change one:

- draw over its PNG (the same four places as above; the name is the command's name in lower case with `-`), or
- change its grid of `#` in `DEV/tools/command-icons/newer-2026-12.txt` and run
  `DEV/tools/make-command-icons.py --write`: it writes both sizes and both themes, and leaves every
  PNG you drew over alone.

`DEV/tools/command-icons.py --todo` lists the commands that have no picture yet.

## Reselect (2026-12-24, optional)

`ASSETS/THEMES/DEFAULT/IMAGES/COMMANDS/reselect.png`, 16 x 16: Select > RESELECT as a button on the
bars (a placeholder is in since 2026-12-30). Idea: `deselect.png` with an arrow that comes back.

## RIP workspace: RIP SELECT

Done 2026-12-24 (`IMAGES/TOOLBOX/rip-select.png`, DEFAULT and DARK).

## 3D buttons

Done 2026-12-24 (`IMAGES/TOOLBOX`, DEFAULT and DARK).

## Done

- Retouch tools, DEFAULT: `clone` `heal` `dodge` `burn` `sharpen` `blur` `pixelate` `scramble` (2026-12-27)
- `Apple IIGS.png` (2026-12-23)
- The nine snapping buttons (2026-12-25)
- Layer kinds: all of `IMAGES/LAYERS/layer-type-*.png` (2026-12-24)
- Layer marks: `layer-icon-fx.png`, `layer-icon-same.png`, `layer-icon-reference.png`, `layer-blend-passthrough.png` (2026-12-25)
- Cursor marks: `cursor-on-stroke.png`, `cursor-on-fill.png` (2026-12-25)
- INSPECTOR button: `STATUS/inspector.png`, `STATUS/inspector-small.png` (2026-12-25)
- The 23 SYSTEMS pictures (2026-12-25): drawn by Claude in ANSI32 at Rick's request, all kept by Rick.
  To change one: `systems-proposals/SYSTEMS-proposals.psd` (a layer a picture), then the PNG in
  `ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/`
