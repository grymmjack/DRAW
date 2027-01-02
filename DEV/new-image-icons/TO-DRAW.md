# Everything still to draw

The one list: buttons, icons, cursor marks and pictures. New ones are added here; a finished one
moves to **Done** at the end. Transparent background for all of them. Nothing waits for a
picture: until it exists DRAW shows a word, a name or what it shows today.

| Group | How many | Size |
|---|---|---|
| Retouch tools, DARK theme | 8 | 11 x 11 |
| Reselect (optional) | 1 | 16 x 16 |
| Panel buttons, placeholders to draw over | 13 | 16 x 16 and 11 x 11 |
| The Atari release (3.6): machines, a layer kind, buttons | 2 + 1 + 15 | see below |

## Retouch tools, DARK theme (2026-12-27)

A first pass is in (2026-12-27): made from the DEFAULT ones with the colors of the other DARK icons, no
bevel. Draw over any of them. Their places: 11 x 11 in
`ASSETS/THEMES/DARK/IMAGES/TOOLBOX/`: `clone.png`, `heal.png`, `dodge.png`, `burn.png`,
`sharpen.png`, `blur.png`, `pixelate.png`, `scramble.png`.

## The Atari release, 3.6 (2027-01-01)

Nothing waits for these: until they exist the two machines show the Atari ST and the Atari 800, the
layer's row a note, the buttons letters.

**1. Machines for File > NEW > SYSTEMS** (`ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/`, any size up
to 32 x 28; `C=64 PETSCII.png` is 32 x 28, `Atari ST.png` 27 x 17):

| File | For | Shows now |
|---|---|---|
| `Atari ST VT-52.png` | ATARI ST VT-52, a text screen of the ST | `Atari ST.png` |
| `ATASCII.png` | ATARI ATASCII, the text screen of the 400 / 800 | `Atari 800.png` |

When one is in: its `ICON=` line in `ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/13A-ATARI-ST-VT52.nip` /
`08B-ATARI-ATASCII.nip` gets the new name.

**2. The layer kind IGS**: `ASSETS/THEMES/DEFAULT/IMAGES/LAYERS/layer-type-igs.png`, 9 x 9 (as
`layer-type-rip.png`). VT-52 and ATASCII layers are TEXTMODE layers and keep its mark.

**3. Buttons**, each in the four places of the next section (16 x 16 and 11 x 11, DEFAULT and DARK). The
first four are the ones most seen:

| Button | File |
|---|---|
| IGS PANEL | `view-igs-panel-show-hide.png` |
| Blink | `textmode-blink-what-you-type-and-paint-blinks.png` |
| Kind VT-52 | `textmode-kind-vt-52-atari-st.png` |
| Kind ATASCII | `textmode-kind-atascii-atari-8-bit.png` |
| Blinking Text (view) | `blinking-text-show-it-blinking.png` |
| Font ATASCII | `textmode-font-atascii.png` |
| VT-52 screen LOW | `textmode-vt-52-screen-low-40x25-16-colors.png` |
| VT-52 screen MEDIUM | `textmode-vt-52-screen-medium-80x25-4-colors.png` |
| VT-52 screen HIGH | `textmode-vt-52-screen-high-80x25-black-and-white.png` |
| New IGS Layer from File | `layer-new-igs-layer-from-file-ig-instant-graphics-and-sound-atari-st.png` |
| Export IGS | `export-igs.png` |
| IGS Play / Pause | `igs-play-pause.png` |
| IGS Step | `igs-step.png` |
| IGS Step Back | `igs-step-back.png` |
| IGS Show All | `igs-show-all-the-finished-picture.png` |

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

## IGS X-SHEET, its button on the PANELS bar (2027-01-02)

`igssheet.png` in `ASSETS/THEMES/DEFAULT/IMAGES/COMMANDS/` (16 x 16) and in `COMMANDS/TOOLBOX/` (11 x 11), as `textmodehelp.png` has them (an idea: a note over a few lines). Until then the button shows letters.

## X-sheet: the 20 IGS sounds (Rick, 2027-01-02: "maybe little icons for the sounds on the x-sheet")

9 x 9, one color on transparent, in `ASSETS/THEMES/DEFAULT/IMAGES/XSHEET/`. Until one is there DRAW shows the sound's number.

`igs-sound-00` alien invasion, `igs-sound-01` red alert, `igs-sound-02` gunshot, `igs-sound-03` laser 1, `igs-sound-04` jackhammer, `igs-sound-05` teleport, `igs-sound-06` explosion, `igs-sound-07` laser 2, `igs-sound-08` long bell, `igs-sound-09` surprise, `igs-sound-10` radio broadcast, `igs-sound-11` bounce ball, `igs-sound-12` eerie sound, `igs-sound-13` harley motorcycle, `igs-sound-14` helicopter, `igs-sound-15` steam locomotive, `igs-sound-16` wave, `igs-sound-17` robot walk, `igs-sound-18` passing plane, `igs-sound-19` landing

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
