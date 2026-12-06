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

2026-12-06: Rick's own hand-drawn pictures (up to 32 x 32) replace 15 of them. The SYSTEMS
tiles became picture tiles (Rick: "we do not need to see the text name, we could make that a
tooltip"): four a row, 56 x 48, the picture centred in a 32 x 32 slot with the size under it,
the name a tooltip (Settings' `SW_TIP`), the NOTE on the hint line.

## Round 5: a preset sets up the whole drawing state (2026-12-05)

Rick: "fully setup a new image and drawing mode" - so ANSI can open on the Text tool with
the Character Map up and snapping to the character grid, already set up. He also asked to
be able to export and share his presets.

### Layout: one wide screen

The dialog grows to about **900 x 440** logical px. DRAW's screen is 958 x 515 at Rick's
scale and in QA. There are no tabs (Rick: "try to fit in one screen"). If the window is
smaller than the dialog, the option columns scroll (wheel + bar), and the PRESET row and
OK stay pinned at the bottom.

```
+- NEW IMAGE --------------------------------------------------------------------- [X] -+
| [COMMON|SYSTEMS|QB|USER] | CANVAS              | GRID                | TEXT            |
|  size / system / QB /    |  WIDTH  [320] (link) |  TYPE [#][iso][45][hex]  FONT [..v][?]|
|  user tiles, as before   |  HEIGHT [200] (flip) |  WIDTH [8] HEIGHT [8]  SIZE [8]      |
|                          |  FILL   [swatch]     |  [x] SNAP  [edge][ctr]  STYLE B I U S|
|                          |  FG [sw]  BG [sw]    |  OFFSET X [0] Y [0]    ALIGN L C R   |
|                          |  PALETTE [....v][?]  |  [x] SHOW  COLOR [sw]  OUTLINE / SHADOW|
|                          |  PIXEL [1x1][2x1]    |      OPACITY [=====]   [ ] CHAR MODE  |
|                          |  # FRAMES [1]        | PIXEL GRID [x] [====]  [ ] TEXT AA    |
|                          |  # LAYERS [1]        | CHECKER [x] [sw][sw]  VIEW             |
|                          | TOOLS                |      OPACITY [=====]   [ ] CHARACTER MAP|
|                          |  START TOOL [Brush v]| CHAR GRID [x] SHOW [ ] SNAP  WORKSPACE [v]|
|                          |  BRUSH SIZE [3] [o][#]| [ALL ON] [ALL OFF]  REFERENCE [...] [x]|
|                          |  PAINT [BRUSH|PAT|GRAD]| SNAP              OPACITY [====]     |
|                          |  BRUSH/PATTERN/GRADIENT | ANGLE [OFF|45|PIXEL]  [ ] CRT [SETTINGS..]|
|                          |  MYPAINT [....v]     | [x] SMART GUIDES      [ ] ANTIALIAS    |
|                          |  [ ] PATTERN TILE    |                                        |
|                          |  [ ] FILL ADJUST [ ] FILL CELL                                |
+--------------------------+---------------------------------------------------------------+
| PRESET [DEFAULT v] SAVE DELETE IMPORT.. EXPORT..         (hint / sheet size)       [OK] |
+----------------------------------------------------------------------------------------+
```

- The rows stay 15 px and use the dialog's own widgets: the Settings-style checkbox, the
  combo drop-down and the swatch. Opacities use Settings' slider. Settings' own 22 px rows
  would not fit on one screen.
- (link) is a chain icon that ties WIDTH and HEIGHT together at the ratio they had when it
  was turned on: typing, the wheel or a tile in one field sets the other. (flip) swaps
  WIDTH and HEIGHT.
- **FILL** is the Background layer's colour (the old BG COLOR). **FG / BG** are the paint
  colours, which the Text tool also writes with.

### Which settings an image changes

- With no DEFAULT preset, the dialog opens on the **live** settings for every option added
  in this round. OK with nothing touched therefore changes nothing new: the grid colour,
  CRT and workspace stay as they are.
- A shipped preset (SYSTEMS / QB) lists only the keys it means, and loading one changes
  only those controls. ANSI does not switch off your CRT.
- A USER preset SAVEs **every** key: it is the whole setup. Loading one later sets
  everything, and that is what makes a DEFAULT preset "my drawing mode".
- RANDOM (palette, font) is stored as `*RANDOM*` and a new pick is made each time an image
  is made.

### .nip keys added

| Key | Value | Applied with |
|---|---|---|
| `LINK` | 0/1 (the chain; dialog only) | - |
| `FG` / `PAINT_BG` | RRGGBBAA | `PAINT_COLOR` / `PAINT_BG_COLOR` + palette index, transparent flags (as `WS_apply_start`) |
| `PALETTE` | + `*RANDOM*` | a random `PALETTE_LOADER` index other than the current one |
| `GRID_COLOR` / `GRID_OPACITY` | RRGGBBAA or blank = theme / 0-255, 0 = theme | `CFG.GRID_COLOR_FG` / `GRID_OPACITY`, then `GRID_draw` |
| `PIXEL_GRID` / `PIXEL_GRID_OPACITY` | 0/1 / 0-255 | `PIXEL_GRID.SHOW`, `CFG.PIXELGRID_OPACITY` |
| `CHECKER` / `CHECKER_COLOR1` / `CHECKER_COLOR2` / `CHECKER_OPACITY` | 0/1, RRGGBBAA, 0-255 | **new** `CFG.TRANSPARENCY_SHOW` / `TRANSPARENCY_OPACITY` (they multiply into `TRANSPARENCY_opacity_now%`; off = 0), the existing colours, `TRANSPARENCY_invalidate` |
| `CHAR_GRID` / `CHAR_SNAP` / `CHARMAP` | 0/1 | `CHARMAP.charGridShow` / `charGridSnap`, `CHARMAP_toggle` when it differs |
| `ANGLE_SNAP` | `15` / `30` / `45` / `90` / `PX` (as built: a choice - angle snap only acts on Ctrl+Shift lines, so there is no OFF) | `CFG.ANGLE_SNAP_DEGREES` / `ANGLE_SNAP_PIXEL_ART` |
| `SMART_GUIDES` / `SMART_GUIDES_SNAP` | 0/1 | `SMART_GUIDES.ENABLED` / `.SNAP` + CFG (action 910's clear when off) |
| `TOOL` | a `WS_tool_action%` name (BRUSH, TEXT, MYPAINT ...) | `CMD_execute_action` |
| `BRUSH_SIZE` / `BRUSH_SHAPE` | px (odd, 1-101) / ROUND, SQUARE, `/`, `\` | `BRUSH_SIZE_set` (nearest index) / `BRUSH_SIZE_set_shape` |
| `PAINT_MODE` | BRUSH / PATTERN / GRADIENT | `DRAWER_set_mode` |
| `BRUSH_SLOT` / `PATTERN_SLOT` / `GRADIENT_SLOT` | 1-96 (the bin's entry) | `DRAWER_set_mode` + `DRAWER_select_slot`, then back to `PAINT_MODE` |
| `MYPAINT_BRUSH` | `SET/NAME` for a shipped brush (path and `.myb` dropped), else the path | `MYPAINT_init` + `MYPAINT_load%` |
| `PATTERN_TILE` | 0/1 | `SCRN.patternTileMode` when `SCREEN_pattern_tile_allowed%` |
| `ANTIALIAS` / `PIXEL_PERFECT` | 0/1 (they exclude each other; AA wins) | as action 958 / `BRUSH_SIZE.PIXEL_PERFECT` |
| `FILL_ADJUST` / `FILL_CELL` | 0/1 | `FILL_ADJ.ENABLED` / `GRID.CELL_FILL` + `CFG.GRID_CELL_FILL` |
| `FONT` / `FONT_SIZE` | a `FONT_LIST` name or `*RANDOM*` / px | `FONT_LIST_find_by_name%` + `TEXT_BAR_select_font`, `TEXT_BAR.selectedSize` |
| `TEXT_BOLD` `TEXT_ITALIC` `TEXT_UNDERLINE` `TEXT_STRIKE` `TEXT_ALIGN` `TEXT_OUTLINE(_COLOR/_SIZE)` `TEXT_SHADOW(_COLOR/_X/_Y)` `TEXT_AA` `TEXT_MONO` `CHAR_MODE` | | the `TEXT_BAR` fields; `CHAR_MODE` through `TEXT_BAR_toggle_char_mode` (turns the char grid / snap / map on with it) |
| `WORKSPACE` | a workspace id, blank = keep | `WS_apply%` |
| `REF_IMAGE` / `REF_SHOW` / `REF_OPACITY` | a path, blank = none (clears it) / 0/1 / 5-100 | `REFIMG_load_file` (fits the new canvas) or `REFIMG_clear`, `REFIMG.VISIBLE`, `REFIMG.OPACITY` |
| `CRT` / `CRT_SETTINGS` | 0/1 / 13 values, comma separated: INTENSITY, SCANLINES, PHOSPHOR, VIGNETTE, TINT, TINT_AMOUNT, TINT_CUSTOM_COLOR, SCANLINE_COLOR, VIGNETTE_AMOUNT, VIGNETTE_COLOR, SCANLINE_THICKNESS, SCANLINE_GAP, SCANLINE_VERTICAL (colours RRGGBB, 000000 = theme) | `CFG.CRT_ENABLED` / `NIO_crt_set`, scene dirty. SETTINGS... runs `DIALOG_CRT_open` on the preset's values and puts DRAW's own back after (as built: one key instead of 13 `CRT_*` keys) |
| `FONT_FILE` | a font file beside an exported `.nip` | IMPORT installs it into the user fonts (not an option) |

As built, a `.nip` never holds a relative path. IMPORT makes the reference image's path whole once the file has been copied.

### Applying them (`DRW_new_document`, after `DRW_create_canvas_at_size`)

`DRW_create_canvas_at_size` resets the custom brush, the Drawer, Fill Adjust, the Char Map
and every tool. Everything from this round is therefore set after it, in this order:

1. Workspace: `WS_apply%`, then its `[START]` runs at once, so the preset's own TOOL / FG
   override it rather than being overridden after the next render.
2. Palette, then FG / BG.
3. Grid, pixel grid, checker, char grid, smart guides, angle snap.
4. Tool, paint mode + slots, brush size / shape, MyPaint brush, AA, fill modes, pattern tile.
5. Text tool parameters.
6. CRT, reference image, Character Map.
7. Zoom to fit (after `SCREEN_compute_layout`, since the workspace may have moved the docks).
8. One `CONFIG_save` at the end. Several of these settings never save on their own (angle
   snap, smart guides, cell fill, grid colour).

### Sharing presets

As built (simpler than the plan above; the plan's MyPaint brush copy and `<name>.files/` folder were dropped):

- **EXPORT...** opens a save dialog for `<name>.nip` and writes the whole setup there (as SAVE does). Beside it, it copies the files the preset uses that DRAW doesn't ship: the reference image, a user palette (`.GPL`), and a font when no bundled or built-in font has its name (`FONT_FILE=`). These are named in the `.nip` without a folder. A shared folder is simply the `.nip` and those files.
- **IMPORT...** opens a `.nip`. It installs the files from beside it: the reference image goes into `<data>/NEW-IMAGE-PRESETS/` with its path made whole, a palette DRAW lacks into the user palettes (the list is reloaded), and the font into the user fonts (rescanned). It then writes the preset (only the keys the file has) as `<data>/NEW-IMAGE-PRESETS/<file name>.nip` and loads it. If the name is taken, it asks to replace (yes / no). There is no "keep both": rename the file to import a second copy.
- A MyPaint brush is named by `SET/NAME`, which only finds shipped brushes; a user brush's path is kept as it is.

## Code

- `GUI/NEW-IMAGE.BI/BM` (`NEWIMG_`): the dialog, presets and QA dump.
- `DRW_new_document` in `TOOLS/DRW.BM`: builds on `DRW_create_canvas_at_size`, then applies
  the BG colour, layers, frames and grid. `DRW_new_canvas` = unsaved prompt + dialog +
  `DRW_new_document`.
- Gotcha #15: the old `DRW_new_canvas` reset list is diffed against
  `DRW_create_canvas_at_size` so the switch drops no reset.

### Reset to defaults (2026-12-05, after round 5)

Rick: "need a reset to defaults button - it can get overwhelming". Decided: RESET means
DRAW's **factory defaults** (what a fresh install starts with, as Settings' RESET ALL TO
DEFAULT), and rows OK will change get a **mark**.

- RESET at the right end of each column's first header (CANVAS, GRID, TOOLS) - that
  column; RESET ALL on the PRESET row - every column. Right-click a row's name - that row.
- Shift+click / Shift+right-click: the same parts left as DRAW has them (options unset).
- The factory values: DRAW.cfg.default's for cfg keys, DRAW's start-up state for the rest.
  The palette stays CURRENT.
- The mark: a small square left of a row's name when one of its options is set to other
  than DRAW has now (or a palette is picked). Theme key `DIALOG_SET_MARK`.

