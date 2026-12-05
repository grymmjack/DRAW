# NEW IMAGE dialog (File > New)

Replaces the old "Enter canvas size (WxH)" input box with one dialog that sets up the
whole new document: its size, background, frames, layers and grid. The mock-up came from
Rick on 2026-12-04.

## Layout (logical px, scaled by DISPLAY_SCALE like every DIALOG_CTX dialog)

```
+- NEW IMAGE ------------------------------------------------ [X] -+
| +- size tiles ------------------------+ +- CANVAS --------------+ |
| | [16] [32] [ 64 ] [  128  ]          | | WIDTH     [ 320 ]     | |
| |                                     | | HEIGHT    [ 200 ]     | |
| | [320x200] [320x240] [640x480]       | | BG COLOR  [swatch]    | |
| | [800x600] [1024x768] [1280x720]     | | # FRAMES  [ 1 ]       | |
| | [1920x1080] [2560x1440] [3840x2160] | | # LAYERS  [ 1 ]       | |
| |                                     | | GRID                  | |
| |                                     | |  TYPE  [#][iso][45][hex]|
| |                                     | |  WIDTH [ 8 ] HEIGHT[8]| |
| |                                     | |  SNAP  [v][edge][ctr] | |
| |                                     | | GRID OFFSET  X[0] Y[0]| |
| |                                     | | (sheet hint)     [OK] | |
| |                                     | +-----------------------+ |
| |                                     | +- PRESET --------------+ |
| |                                     | | [DEFAULT    v] SAVE X | |
| +-------------------------------------+ +-----------------------+ |
+-------------------------------------------------------------------+
```

- The first four tiles are squares drawn at sizes that grow with the canvas they stand for.
  The other nine are equal 16:9-ish tiles in a 3 x 3 grid.
- The tile matching the current WIDTH x HEIGHT is highlighted. Typing a size that matches
  no tile highlights none.

## Behaviour

| Control | Does |
|---|---|
| Size tile | Click: sets WIDTH and HEIGHT. Double-click: sets them and creates the image (OK). |
| WIDTH / HEIGHT | 1 - 4096. |
| BG COLOR | The Background layer's fill. Click: the colour picker. Right-click: transparent. A transparent swatch shows the checkerboard. Starts at `DEFAULT_LAYER_BG_COLOR` (transparent by default). |
| # FRAMES | 1 - 4096. More than 1 makes a sprite sheet of WIDTH x HEIGHT cells (`ANIM_set_layout`), as many per row as fit in 4096 px, wrapping to new rows. The count is cut to what fits in 4096 x 4096. A hint line shows the sheet's size. |
| # LAYERS | 1 - 256. Layer 1 is "Background" (filled with BG COLOR); the rest are clear, named "Layer 2" and up. The top layer is selected. |
| GRID TYPE | Square / isometric / 45° / hex (`GRID_MODE_*`), shown with the Drawer's grid icons. |
| GRID WIDTH / HEIGHT | 1 - 512. Cell size. |
| SNAP | Snap on/off, plus align to edge or centre (`GRID_ALIGN_*`), with the Drawer's snap icons. |
| GRID OFFSET X / Y | -4096 - 4096, the grid origin. |
| OK / Enter | Creates the document. |
| X / Esc | Cancels; nothing changes. |

- The grid settings apply to the live grid and are saved like any other grid change
  (`CFG.GRID_*`). Whether the grid is *shown* stays a View setting: New does not change it.
- Number fields take typing. Tab / Shift+Tab move between them, and the wheel nudges by 1
  (Shift: 10). Out-of-range values are clamped when the field loses focus and on OK.
- The unsaved-changes prompt comes before the dialog (as before).

## Presets

- Each preset is one file, `<data>/NEW-IMAGE-PRESETS/<NAME>.nip`, holding `KEY=VALUE` lines:
  `WIDTH HEIGHT BG FRAMES LAYERS GRID_MODE GRID_W GRID_H GRID_SNAP GRID_ALIGN GRID_OFFSET_X GRID_OFFSET_Y
  GRID_SHOW PIXEL PALETTE`. `BG` is `RRGGBBAA` hex; `PIXEL` is `1X1` / `2X1`; `PALETTE` is the
  palette's file without `.GPL` (`EGA (16)`), blank = keep the current one.
- The PRESET field is the preset's name. Its ▼ lists the saved presets, and picking one
  fills the dialog.
- SAVE writes the current settings under the typed name, overwriting any preset with that name.
- X deletes the preset with that name, after asking.
- The dialog opens with the **DEFAULT** preset when one is saved. Otherwise it opens with
  the factory values: `DEFAULT_CANVAS_SIZE_W/H`, `DEFAULT_LAYER_BG_COLOR`, 1 frame,
  1 layer and the current grid.
- So saving under DEFAULT changes what File > New starts with, and deleting DEFAULT goes
  back to the factory values.

## Added 2026-12-04 (Rick's review)

- **PALETTE**: the palette the new image switches to (a C64 / DOS EGA setup is a preset).
  A list with each palette's first colours, the wheel steps, middle-click = CURRENT.
- **PIXEL 1X1 / 2X1**: 2X1 is Rick's wide-pixel template - a 2x1 custom brush in the FG
  colour on a 2x1 grid, snapped (to centres, so stamps start on even x). Picking 2X1 fills
  the grid fields; 1X1 puts the grid back.
- **GRID SHOW**: the grid on / off for the new image (before: it stayed as it was).
- The dialog's icons are its own (`IMAGES/NEW-IMAGE/`, black and white, from the Drawer's) so
  they can be redrawn; every part is visible to Theme Edit.

Then (same day, Rick: "make the places that are red rect actual checkboxes", "the red x
button is not right", "these controls look weird - check the settings for similar
controls - it should be consistent", "the size of the color picker isn't scaleable"):

- SHOW and SNAP are checkboxes, as Settings' (their icons are gone).
- The title bar close is a drawn cross (red box under the pointer), as the floating
  windows', not a red boxed X; new theme keys `DIALOG_CLOSE_FG / _HOVER_BG / _HOVER_FG`.
- PRESET row: the arrow sits in the end of the name field (one drop-down), SAVE and
  DELETE are plain buttons, all one height.
- BG COLOR opens DRAW's own picker (themed, at the Color Mixer's Scale - it was the bare
  library one at 1x). Right-click the picker: Scale (Auto / 1x-8x, too big = greyed); it
  opens again at that size. The CRT dialog's three pickers had the same bare call.

Then (same day, Rick's review of round 3: "zoom to fit after New, like Open does";
"picking 2X1 turns SHOW off, you can turn it back on"; "create presets for ANSI 80x25 ...
Pico-8, etc. In a tab at the top on the left, what we have now tab name: COMMON - new tab
name with these in it: SYSTEMS - then a third tab with USER"; "oh yes AMIGA AND ST TOO"):

- New zooms to fit (`ZOOM_fit_canvas`, centred between the docks).
- 2X1 turns SHOW off; 1X1 puts it back as it opened.
- The left pane has three tabs. **COMMON**: the size tiles. **SYSTEMS**: 38 shipped presets
  (`ASSETS/PRESETS/NEW-IMAGE/`, `NAME=` / `NOTE=` + size, pixel shape, grid, palette; BG,
  frames and layers are left as set). **USER**: the saved presets as tiles. Click loads,
  double-click makes the image.
- Systems with wide pixels use 2X1 (Apple ][ lores, Atari 2600 / 400 / 5200 / 7800, BBC
  Micro mode 2, C=64 multicolor, Amstrad CPC mode 0); tile-based ones show an 8 x 8 grid
  (unsnapped). New palettes: VIC-20, Atari ST (low / medium), Amiga Workbench 1.3, TIC-80
  (Sweetie 16). Amiga lores, SNES and Genesis have no fixed palette and keep the current one.
- EGA MODE 1-4 follow QBasic's SCREEN 7, 8, 9 (16 colours) and 10 (mono).

Then (Rick: "i love the idea of adding qbasic SCREEN n presets", "do that in a new tab",
"call the tab QB"; "there is no hover state for the tiles"):

- A **QB** tab between SYSTEMS and USER: SCREEN 0 (80x25, 40x25, 80x50 text), 1, 2, 7, 8,
  9, 10, 11, 12, 13 - the modes QB64 has (no 3 / 4). Size + palette, grid = the character
  cell (shown for the text modes). Files in `ASSETS/PRESETS/NEW-IMAGE/QB/`; the systems
  moved to `.../SYSTEMS/`.
- Hover on tiles and icon buttons: the accent border and bright text (the hover fill
  alone could not be seen).

Then (Rick: "pixel art them", with his EmuMovies icon download): every SYSTEMS tile has a
24 x 24 picture of its machine (`ICON=` in the preset, `IMAGES/NEW-IMAGE/SYSTEMS/` in the
theme), the name and size beside it; these tiles are taller, 20 in view, the wheel scrolls
the rest. QB and USER keep the short tiles. `DEV/new-image-icons/README.md`.

## Code

- `GUI/NEW-IMAGE.BI/BM` (`NEWIMG_`): the dialog, presets and QA dump.
- `DRW_new_document` in `TOOLS/DRW.BM`: builds on `DRW_create_canvas_at_size`, then applies
  the BG colour, layers, frames and grid. `DRW_new_canvas` = unsaved prompt + dialog +
  `DRW_new_document`.
- Gotcha #15: the old `DRW_new_canvas` reset list is diffed against
  `DRW_create_canvas_at_size` so the switch drops no reset.
