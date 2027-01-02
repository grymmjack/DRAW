# NEW IMAGE presets (`.nip`)

<!-- films: 10 10.08 -->
<a href="https://youtu.be/Embl1FmhSqs" title="Start a new picture"><img src="../../../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Start a new picture](https://youtu.be/Embl1FmhSqs) · <a href="https://youtu.be/x55BO_AxzYg" title="Paint by the rules of a machine"><img src="../../../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Paint by the rules of a machine](https://youtu.be/x55BO_AxzYg)
<!-- /films -->

The tiles on the **SYSTEMS** and **QB** tabs of FILE > NEW... are the `.nip` files in this folder:

| Folder | Tab |
|--------|-----|
| `SYSTEMS/` | SYSTEMS: old computers and consoles |
| `QB/` | QB: one per QBasic / QB64 `SCREEN` mode |

From the command line, `./DRAW.run --new vga --new-set WIDTH=160` makes a document from a preset without the dialog.

Presets you SAVE in the dialog go to the **USER** tab instead. They are kept in your data folder (`~/.local/share/DRAW/NEW-IMAGE-PRESETS/` on Linux; `./DRAW.run --dir-data` prints the data folder) and use the same keys. A USER preset named `DEFAULT` opens first.

DRAW reads this folder again every time you switch to the tab, so an edit shows up without restarting DRAW.

**Changing a tile from the dialog:** click the tile, change what you want, and press **SAVE** without changing the name. DRAW asks first:
- **SAVE OVER** rewrites the tile's `.nip` file here. Its name, icon, notes, comments and line order stay. Only the values change, plus any setup option you set that the file didn't have.
- **MINE INSTEAD** keeps the changes as a USER preset instead.
- **CANCEL** leaves everything alone.

Type a different name before SAVE and it is saved as a USER preset, with no question.

- **Order:** tiles appear in file-name order, so the number prefix (`03-APPLE-II-LORES.nip`) sets the position.
- **Adding and removing:** a new file adds a tile; deleting a file removes its tile.
- **Updates:** an installed release replaces `ASSETS/` on update, so SAVE OVER is lost then. For changes of your own, use MINE INSTEAD.

> **Maintainers:** keep this file in step with the code. The canvas keys are read in `NEWIMG_nip_key%` (`GUI/NEW-IMAGE.BM`). The setup keys are the `NIO_add` lines in `NIO_init` (`GUI/NEW-IMAGE-OPTS.BM`): when you add one there, add it here too. A new SYSTEMS preset needs its `PIXEL_SHAPE=` unless the machine's pixels are square: measure it in an emulator.

---

## The file format

```
' a comment: any line starting with an apostrophe
NAME=APPLE ][ LORES
WIDTH=80
HEIGHT=48
PIXEL_GRID=0
```

- One `KEY=VALUE` per line. Keys are not case-sensitive, and spaces around the key and the value are trimmed.
- **On / off** values are `1` (on) or `0` (off).
- **Colours** are `RRGGBBAA` hex: `FF0000FF` is opaque red and `00000000` is clear. `#RRGGBB` and `RRGGBB` (opaque) work too.
- A key DRAW doesn't know is ignored, so a preset from a newer DRAW still loads.
- The easiest way to write one: set things up in the dialog, then use **EXPORT...**, and copy the lines you want from the file it writes.

### What happens to keys a preset leaves out

This difference matters when you edit a preset by hand:

- **Canvas keys** (the first table below): a missing key keeps whatever the dialog shows at the moment.
- **Setup keys** (every table after that): a missing key means *leave DRAW as it is*. Only the keys the file names are changed.
- A USER preset saved from the dialog writes every setup key, so loading it sets all of them. A preset written by hand, like the SYSTEMS and QB files, sets only the keys it names.

### A preset's setup is for that picture only

The setup keys last while the picture made with them is open:
- DRAW.cfg keeps your own values the whole time, so quitting DRAW never saves a preset's setup.
- The next picture you make or open puts each setting back the way it was.
- A setting you changed yourself while the picture was open stays as you set it.
- Revert, or opening the same file again, keeps the picture's setup.

---

## Tile keys (the SYSTEMS / QB tabs only)

| Key | What it does | Example |
|-----|--------------|---------|
| `NAME` | The tile's name, shown on hover and in the list. Without it, the file name is used. | `NAME=C=64 HIRES` |
| `SHORT` | A shorter label drawn on the tile itself (defaults to `NAME`) | `SHORT=APPLE ][ LO` |
| `NOTE` | The hint line shown when you hover the tile | `NOTE=40 X 48 BLOCKS, 16 COLORS` |
| `ICON` | The tile's picture: `ASSETS/THEMES/<theme>/IMAGES/NEW-IMAGE/SYSTEMS/<ICON>.png`. DRAW looks in the current theme first, then `DEFAULT`. | `ICON=Apple ][e` |
| `TILE` | The size text on the tile, in place of `W X H` pixels. Use it for text-mode systems, which count cells. | `TILE=80 X 25` |

## Canvas keys

| Key | Values | What it does |
|-----|--------|--------------|
| `WIDTH` | 1 - 4096 | Canvas width in pixels (one frame's width when `FRAMES` > 1) |
| `HEIGHT` | 1 - 4096 | Canvas height in pixels |
| `BG` | colour | The background layer's colour. `00000000` = transparent. |
| `FRAMES` | 1 - 4096 | Animation frames. More than 1 makes a sprite sheet of `WIDTH` x `HEIGHT` cells. |
| `LAYERS` | 1 - the layer limit | How many layers to start with |
| `PIXEL` | `1X1` / `2X1` | The pixels you draw with. `2X1` gives wide pixels (Apple ][, C=64 multicolor): a 2x1 brush on a 2x1 snapped grid. |
| `PIXEL_SHAPE` | `W:H` | How wide : tall a pixel is on the machine's own screen (no key = square, `1:1`). FILE > EXPORT... and VIEW > TRUE PIXEL SHAPE use it. |
| `PALETTE` | palette name | The palette, as the PALETTE drop-down lists it (the `.gpl` file name without `.gpl`, e.g. `EGA (16)`). Empty = keep the current palette. `*RANDOM*` = a different one each time. |
| `GRID_SHOW` | `1` / `0` | Show the grid (the `GRID_W` x `GRID_H` one, **not** the pixel grid) |
| `GRID_MODE` | `0` / `1` / `2` / `3` | Grid type: 0 square, 1 diagonal, 2 isometric, 3 hex |
| `GRID_W` | 1 - 512 | Grid cell width in pixels |
| `GRID_H` | 1 - 512 | Grid cell height in pixels |
| `GRID_SNAP` | `1` / `0` | Snap drawing to the grid |
| `GRID_ALIGN` | `EDGE` / `CENTER` | Snap to cell edges or cell centres |
| `GRID_OFFSET_X` | -4096 - 4096 | Shift the grid right (pixels) |
| `GRID_OFFSET_Y` | -4096 - 4096 | Shift the grid down (pixels) |

## Setup keys

### Colours

In the dialog, the picture's colours (FILL = `BG`, `FG`, `PAINT_BG`, `TEXT_OUTLINE_COLOR` and `TEXT_SHADOW_COLOR`) are picked from the chips of the chosen PALETTE, or of the palette in use when none is chosen. MORE... under the chips opens the full colour picker. The grid and check colours always use the full picker.

| Key | Values | What it does |
|-----|--------|--------------|
| `FG` | colour | The paint (foreground) colour |
| `PAINT_BG` | colour | The paint background colour (right-click painting). This is not the layer colour: that's `BG`. |

### Grid, pixel grid and transparency checks

| Key | Values | What it does |
|-----|--------|--------------|
| `PIXEL_GRID` | `1` / `0` | **The pixel grid**: the 1-pixel lines that appear from 400% zoom. `0` = off. |
| `PIXEL_GRID_OPACITY` | 0 - 255 | Pixel grid opacity (0 = the theme's) |
| `GRID_COLOR` | colour | Grid line colour (empty = the theme's) |
| `GRID_OPACITY` | 0 - 255 | Grid line opacity (0 = the theme's) |
| `CHECKER` | `1` / `0` | **The transparency checks**. `0` = one flat tone instead of the checkerboard. |
| `CHECKER_OPACITY` | 0 - 255 | Check strength: 255 = the colours as set, 0 = one flat tone |
| `CHECKER_COLOR1` | colour | Light checks (DRAW's default: `707070FF`) |
| `CHECKER_COLOR2` | colour | Dark checks (DRAW's default: `4C4C4CFF`) |

### Snapping

| Key | Values | What it does |
|-----|--------|--------------|
| `ANGLE_SNAP` | `15` / `30` / `45` / `90` / `PX` | The angle Ctrl+Shift lines snap to. `PX` = pixel-art slopes (1:1, 1:2, 2:1 ...). |
| `SMART_GUIDES` | `1` / `0` | Smart guides: line up with edges and centres while moving |
| `SMART_GUIDES_SNAP` | `1` / `0` | Snap to the smart guides |

### Characters

| Key | Values | What it does |
|-----|--------|--------------|
| `CHAR_MODE` | `1` / `0` | Character mode: paint with CP437 characters (ANSI / text art) |
| `CHAR_GRID` | `1` / `0` | The character grid: cells the size of the text font |
| `CHAR_SNAP` | `1` / `0` | Snap to the character grid |
| `CHARMAP` | `1` / `0` | The Character Map panel |

### Tools

| Key | Values | What it does |
|-----|--------|--------------|
| `TOOL` | see below | The tool the new image starts with |
| `BRUSH_SIZE` | 1 - 101 | Brush size in pixels (round brushes use odd sizes) |
| `BRUSH_SHAPE` | `ROUND` / `SQUARE` / `/` / `\` | Brush shape (the last two are slanted nibs) |
| `ANTIALIAS` | `1` / `0` | Anti-aliased edges (turns pixel perfect off) |
| `PIXEL_PERFECT` | `1` / `0` | Pixel-perfect lines: no doubled corner pixels (turns anti-aliasing off) |
| `FILL_ADJUST` | `1` / `0` | Fill adjust (F8): a filled shape stays adjustable until Enter |
| `FILL_CELL` | `1` / `0` | The Fill tool fills the grid cell you click |

`TOOL` values: `BRUSH`, `DOT`, `FILL`, `PICKER`, `LINE`, `POLYGON`, `POLYGON FILLED`, `RECT`, `RECT FILLED`, `ELLIPSE`, `ELLIPSE FILLED`, `MARQUEE`, `MARQUEE POLY`, `MARQUEE ELLIPSE`, `LASSO`, `WAND`, `MOVE`, `TEXT`, `ERASER`, `BEZIER`, `SPRAY`, `SMART SHAPES`, `ZOOM`, `MYPAINT`.

### Paint (the Drawer's bins)

| Key | Values | What it does |
|-----|--------|--------------|
| `PAINT_MODE` | `BRUSH` / `PATTERN` / `GRADIENT` | What the tools paint with |
| `BRUSH_SLOT` | 0 - 96 | The Drawer brush bin to use (0 = the plain brush) |
| `PATTERN_SLOT` | 1 - 96 | The Drawer pattern bin |
| `GRADIENT_SLOT` | 1 - 96 | The Drawer gradient bin |
| `PATTERN_TILE` | `1` / `0` | Pattern tile view: the canvas shown 3 x 3, for drawing seamless tiles (up to 512 x 512) |
| `MYPAINT_BRUSH` | `set/brush` | The MyPaint brush, as a path under `ASSETS/BRUSHES/MYPAINT/` without `.myb` (e.g. `classic/pencil`) |

Slot numbers are counted in the bins as they are loaded, so they depend on what is in your Drawer.

### Text tool

| Key | Values | What it does |
|-----|--------|--------------|
| `FONT` | font name | The text font, by its name in the Text bar's list (e.g. `QB64 8x16`). `*RANDOM*` = a new one each time. |
| `FONT_SIZE` | 4 - 128 | Text size in pixels (bitmap fonts keep their own size) |
| `TEXT_AA` | `1` / `0` | Anti-aliased text |
| `TEXT_BOLD` | `1` / `0` | Bold |
| `TEXT_ITALIC` | `1` / `0` | Italic |
| `TEXT_UNDERLINE` | `1` / `0` | Underline |
| `TEXT_STRIKE` | `1` / `0` | Strikethrough |
| `TEXT_ALIGN` | `LEFT` / `CENTER` / `RIGHT` | Alignment |
| `TEXT_MONO` | `1` / `0` | Monospaced: every character the same width |
| `TEXT_OUTLINE` | `1` / `0` | Outlined text |
| `TEXT_OUTLINE_COLOR` | colour | Outline colour |
| `TEXT_OUTLINE_SIZE` | 1 - 10 | Outline size in pixels |
| `TEXT_SHADOW` | `1` / `0` | Drop shadow |
| `TEXT_SHADOW_COLOR` | colour | Shadow colour |
| `TEXT_SHADOW_X` | -10 - 10 | Shadow offset X in pixels |
| `TEXT_SHADOW_Y` | -10 - 10 | Shadow offset Y in pixels |

### TEXTMODE (cell-grid text layers: ANSI / ASCII / PETSCII art)

| Key | Values | What it does |
|-----|--------|--------------|
| `TEXTMODE` | `1` / `0` | The Text tool makes TEXTMODE layers |
| `TEXTMODE_KIND` | `ASCII` / `ANSI` / `PETSCII` / `UNICODE` / `VT-52` / `ATASCII` / `TELETEXT` | The layer the picture starts with. `ATASCII` is 40 x 24 cells. `TELETEXT` makes the picture 480 x 500 |
| `TEXTMODE_CANVAS` | `80X25` / `80X50` / `40X25` | Columns x rows |
| `TEXTMODE_SCREEN` | `LOW` / `MEDIUM` / `HIGH` | VT-52's screen: 40 x 25 in 16 colours, 80 x 25 in 4, 80 x 25 in black and white |
| `TEXTMODE_9PX` | `1` / `0` | 9-pixel-wide cells (VGA text: 80 columns = 720 px) |
| `TEXTMODE_BG` | `FREE` / `ONE` / `ECM` | PETSCII background: FREE = any per cell, ONE = one screen colour, ECM = 4 screen colours with 64 characters |

### View

| Key | Values | What it does |
|-----|--------|--------------|
| `WORKSPACE` | workspace id | The workspace to switch to (panels, toolbox, menus, keys), e.g. `default`, `annotate` (`./DRAW.run --workspaces` lists them) |
| `REF_IMAGE` | file path | A reference image to trace, fitted to the new canvas. An empty value clears the current one. |
| `REF_SHOW` | `1` / `0` | Show the reference image |
| `REF_OPACITY` | 5 - 100 | Reference image opacity, % |
| `TRUE_PIXEL_SHAPE` | `1` / `0` | VIEW > TRUE PIXEL SHAPE: the canvas stretched to `PIXEL_SHAPE` (view only) |
| `CRT` | `1` / `0` | The CRT effect (view only, never in the picture) |
| `CRT_SETTINGS` | 13 values, comma-separated | The CRT dialog's settings, normally written by the dialog's SETTINGS... button. In order: intensity, scanlines 1/0, phosphor 1/0, vignette 1/0, tint (0 none, 1 amber, 2 green, 3 cool, 4 custom), tint amount, custom tint `RRGGBB`, scanline `RRGGBB`, vignette amount, vignette `RRGGBB`, scanline thickness, scanline gap, vertical scanlines 1/0 |

### The machine's rules

Which colors may stand together (`CORE/SYSRULES.BI` explains them). Copy them from a preset of a machine that works the same way.

| Key | What it is |
|-----|------------|
| `SYSTEM` | The machine's name, as the edit bar shows it. Without it there are no rules. |
| `SYSTEM_SHORT` | The short name, for a narrow bar |
| `RULES` | `1` / `0`: the rules start on or off |
| `CELL` | The color cell in canvas pixels, e.g. `8X8` |
| `CELL_COLORS` | How many colors of its own a cell may hold |
| `CELL_PENS` | Which palette entries those may be, e.g. `0-7` or `0,2,4-6` (none = all) |
| `BRIGHT` | `8`: entries n and n + 8 are one color at two brightnesses, and a cell has one brightness (ZX Spectrum) |
| `SHARED` | Colors of the whole screen that every cell may use too: `BG`, `BORDER`, `AUX` |
| `BG_PEN`, `BORDER_PEN`, `AUX_PEN` | The palette entries of those |
| `COLORS` | A machine without cells: how many colors on screen at once |
| `LEVELS` | How many steps red, green and blue have (Atari ST 8, Amiga 16). None = a fixed palette. |

### Preview window

| Key | Values | What it does |
|-----|--------|--------------|
| `PREVIEW` | `1` / `0` | Show the Preview window (the whole picture beside the canvas) |
| `PREVIEW_DOCK` | `DOCKED` / `FLOATING` | Docked in the panels or floating |
| `PREVIEW_ZOOM` | `FIT` / `25%` / `50%` / `100%` / `200%` / `400%` / `800%` | The Preview's zoom |
| `PREVIEW_FILL` | `CHECKS` / `BLACK` / `WHITE` | What shows through transparency in the Preview |
| `PREVIEW_AA` | `1` / `0` | Smooth: when zoomed out, average the pixels |
| `PREVIEW_FP` | `1` / `0` | Follow pointer: magnify where the pointer is (TEXTMODE presets turn it off unless they set it) |

### The dialog itself

| Key | Values | What it does |
|-----|--------|--------------|
| `LINK` | `1` / `0` | The dialog's link between width and height. It is kept in the preset and changes nothing in DRAW. |

---

## Example: an Apple ][ tile without the pixel grid or the checks

```
NAME=APPLE ][ LORES
...
PALETTE=APPLE2-LORES (16)
' the setup it starts with
PIXEL_GRID=0
CHECKER=0
```

Or in the dialog: click the APPLE ][ LORES tile, untick PIXEL GRID and CHECKS, then SAVE > SAVE OVER. The checks and the pixel grid are off for that picture and back on for the next one.
