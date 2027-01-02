# Ch. 10  💾 File I/O & Export

<!-- films: playlist 10 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLAn40ETx9rKA" title="DRAW in detail 10: Files and old computers"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 10: Files and old computers](https://www.youtube.com/playlist?list=PLAn40ETx9rKA)
<!-- /films -->

> **What you'll learn:** Every way to get artwork in and out of DRAW — the native `.draw` format, nine raster export formats, the famous QB64 source-code export, color-cycling formats (QB64 program, GrafX2 GIF, animated GIF, DeluxePaint LBM), and the Extract Images sprite-decomposition tools.

---

## Opening & Saving — Formats Explained

<!-- films: 11 -->
<a href="https://youtu.be/9YTdKqeIGAQ" title="Save, open, never lose it"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Save, open, never lose it](https://youtu.be/9YTdKqeIGAQ)
<!-- /films -->

> 🎯 **Goal:** Understand all file format options.

### New image (File → New…, `Ctrl+N`)

<!-- films: 10 -->
<a href="https://youtu.be/Embl1FmhSqs" title="Start a new picture"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Start a new picture](https://youtu.be/Embl1FmhSqs)
<!-- /films -->

File → New first asks about unsaved changes, then opens the **NEW IMAGE** dialog. The tabs of tiles are on the left; on the right are two columns of sections: CANVAS, and how you will draw (see *Setting up the drawing* below). A preset can hold all of it. If the dialog doesn't fit your window, the columns scroll. The tile list scrolls too: its last row peeks in at the edge to show there is more.

**Finding your way:** type in **FIND** (`grid`, `font`, `snap`, or two words such as `grid opacity`) and only the rows with those words stay. **ONLY SET** leaves the rows that are set, to see what a preset really changes; the PRESET bar counts them (`320 X 200, 0 SET`). Click a section's name to fold it; DRAW remembers which ones you folded.

The dialog opens by itself when DRAW starts (with no file to open). Untick **SHOW ON STARTUP**, at the top, to start on a blank canvas instead; it is also in Settings → General (*Show New Image on Startup*, `NEW_IMAGE_ON_STARTUP` in DRAW.cfg).

| Part | What it does |
| --- | --- |
| Tabs (left) | **COMMON**: the size tiles. **SYSTEMS**: set-ups for old computers and consoles. **QB**: the QBasic / QB64 `SCREEN` modes. **USER**: your saved presets. The dialog opens on the tab you used last. |
| Size tiles (COMMON) | 16×16 up to 3840×2160. Click one to set WIDTH and HEIGHT; double-click to make the image straight away. The tile matching the size you have typed lights up. |
| SYSTEMS | One tile per machine: a short name across the top (ANSI TEXT, APPLE ][ LO, C=64 PETSCII, EGA 1 …), a picture of it, and its size under it as `640x400` (hover for the full name; a machine with no picture yet shows its name instead): ANSI 80×25 / 80×50, Apple ][ lores / hires, Mac Classic, Atari 2600 / 400 / 800, Atari ST low / medium / high, Amiga lores (PAL, NTSC) and Workbench, BBC Micro, C=64 hires / multicolor, C=64 PETSCII, PET PETSCII, VIC-20, Teletext, ZX Spectrum, Amstrad CPC, CGA, EGA modes 1–4 (QBasic `SCREEN 7`–`10`), VGA, SVGA, Game Boy, NES, SNES, Genesis, MSX, PICO-8, TIC-80 and Commander X16 (320×240, its 256-colour VERA palette); also Atari TT and Falcon, Acorn Archimedes, C=128 (80 columns), TRS-80, Minitel, Timex 2048, SAM Coupé, ZX81, Amstrad Plus, Oric, Thomson MO5, PC-98, X68000, Master System, ColecoVision, the adventure game engines AGI, SCI and SCUMM, and SIXEL, UNICODE and UTF-8 ANSI for terminals. Clicking one sets the size, palette, pixel shape and grid it needs (the C=64 multicolor tile: 320×200, 2X1 wide pixels, the C=64 palette); the hint line says what it is. BG COLOR, # FRAMES and # LAYERS stay as you set them. Double-click to make the image straight away. Machines with no fixed palette (Amiga lores, SNES, Genesis) keep your current one. The text-mode ones (ANSI 80×25 / 80×50, UNICODE, UTF-8 ANSI, C=64 PETSCII, PET PETSCII) also pick the Text tool with **TEXTMODE** on (ANSI 80×25 / 80×50 or PETSCII 40×25, so the first click on the canvas makes a cell-grid layer; see *TEXTMODE ART* in chapter 7), in Character Mode with their font (QB64's 8×16 / 8×8, PETSCII, the PET's PETSCII), the character map and grid, and their colours: gray on EGA, light blue on C=64 blue, PET green on black. |
| QB | One tile per `SCREEN` mode QB64 has: `SCREEN 0` text (80×25, 40×25, 80×50), 1, 2, 7, 8, 9, 10, 11, 12 and 13. Each sets the mode's size and palette (`SCREEN 13`: 320×200, VGA's 256 colors), with the grid set to its character cell (8×8, 8×14 or 8×16; shown for the text modes) so text and `LOCATE` positions line up. Click to load, double-click to make. |
| USER | Your saved presets as tiles: click to load one, double-click to make it. |
| WIDTH / HEIGHT | 1 – 4096 pixels. The **chain** icon beside WIDTH links them: change one and the other follows the shape they had when you linked them. The **flip** icon beside HEIGHT swaps them (portrait ↔ landscape). |
| FILL | The fill of the Background layer. Click for the color picker; right-click for transparent (the checkerboard, marked CLEAR). |
| FG / BG | The paint colors the new image starts with (right-click: none). |
| PALETTE | The palette to switch to with the new image: click for the list (each with its first colors), or turn the wheel over it to step through them; a middle-click puts it back. **CURRENT** keeps the palette you have; **RANDOM** picks a different one every time you make an image. A C64 or DOS EGA setup is a preset with the palette, size and grid together. |
| PIXEL | **1X1**: square pixels. **2X1**: wide pixels, the old double-width look: the image starts with a 2×1 custom brush painting in the FG color (the Brush tool), on a 2×1 grid snapped to the cell centers, so every stroke lands on whole wide pixels. Picking 2X1 fills in the GRID settings for it and turns SHOW off (a grid every 2 pixels is mostly noise; tick SHOW to have it anyway); picking 1X1 again puts the grid and SHOW back. Any tool that uses the custom brush paints wide pixels; clear the custom brush to draw single pixels again. |
| PX SHAPE | How wide and how tall one pixel is on the machine's own screen: 5 and 6 for VGA 320 x 200, 15 and 32 for the C=128's 80 columns, 1 and 1 for square ones. The SYSTEMS and QB tiles set it. The canvas looks the same; the document remembers it (also in the `.draw`), and EXPORT uses it to keep the picture's look from one machine to another ([Ch. 27](27-export-machine-formats.md)). An old machine's file you open has it too. **SHOW** turns on TRUE PIXEL SHAPE ([Ch. 11](11-canvas-view.md)) for the new picture; the SYSTEMS tiles tick it, the QB ones leave it to you. |
| # FRAMES | More than 1 makes a sprite sheet of frames that size: as many to a row as fit in 4096 pixels, then more rows. The sheet's size shows beside the number. |
| # LAYERS | Layer 1 is the Background; the others start clear. The top one is selected. |
| GRID | SHOW (a checkbox): whether the grid is on for the new image. TYPE (square, isometric, 45°, hex), cell WIDTH / HEIGHT (1 – 512), and SNAP: a checkbox for snap on/off, then snap to the cell edges or the cell centers. |
| GRID OFFSET | Where the grid starts, X / Y in pixels. |
| OK / Enter | Makes the image, zoomed to fit the window (as Open does). X / Esc cancels. |

**Lists** (palette, tool, font, MyPaint brush, workspace): Home / End / PgUp / PgDn move through them, typing jumps to the first entry starting with what you typed, Enter picks, Esc closes; in long lists (1000+ fonts) the wheel moves 4 rows a notch.

**Number fields:** type in them, Tab / Shift+Tab to move between them, the wheel nudges by 1 (Shift: 10), and a middle-click puts a field back to the value it opened with. Sums work too (`16*20`). Values out of range are pulled into range when you leave the field.

**Presets:** type a name in the PRESET field and click **SAVE** to keep every setting under that name: the canvas and the whole setup (every option in the columns, as set or as DRAW has it now). The **▼** at the end of the name field lists your presets, and so does the **USER** tab: pick one to fill the dialog. Picking a SYSTEMS tile puts its name in the field, so SAVE keeps your own copy of it (with your BG, frames and layers). **DELETE** deletes the named preset (it asks first). A preset named **DEFAULT** is what the dialog opens with, so save your usual setup under DEFAULT to make it the starting point; delete it to go back to DRAW's own defaults (`DEFAULT_CANVAS_SIZE_W/H`, `DEFAULT_LAYER_BG_COLOR`). Presets are small text files in the `NEW-IMAGE-PRESETS` folder of DRAW's data folder (`DRAW --dir-data`). The SYSTEMS and QB tiles are the same kind of file, shipped in `ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/` and `.../QB/` (with a `NAME=` and a `NOTE=` line for the tile and its hint, and for SYSTEMS a `SHORT=` line for the tile's caption and an `ICON=` line naming its picture in the theme's `IMAGES/NEW-IMAGE/SYSTEMS/` folder).

The grid settings apply to the grid itself (as if you had set them from the Drawer or Settings) and are remembered; SHOW turns the grid on or off for the new image (View → Grid, `'`, still toggles it afterwards). A preset keeps all of it: palette (by its file name, e.g. `PALETTE=EGA (16)`), `PIXEL=1X1` / `2X1` and `GRID_SHOW=1` / `0` are lines of the preset file like the rest.

#### Setting up the drawing

The sections on the right set up how you will draw, not just the canvas. Every slider has its number beside it, to type in. An option you leave alone shows what DRAW has now and stays that way. An option you change, or one a preset sets, is applied when you click OK. A middle-click puts an option back to the value the dialog opened with; a right-click sets a color to none / the theme's.

A small mark beside a row's name means OK will change something there (a value you or a preset set that differs from what DRAW has now). Point at a row's name to see the hint.

**Back to the defaults:** **RESET** on each section's header puts that section back to DRAW's factory defaults: what a fresh DRAW starts with (the Brush tool at size 1, white on clear, Tiny5 at 8, text styles off, Character Mode off, DRAW.cfg.default's grid, checks and CRT, the Default 2 workspace, no reference image). **RESET ALL** (at the top) does every section. Double-click or right-click a row's name to reset just that row. OK then applies them, like Settings' RESET ALL TO DEFAULT. Hold **Shift** to clear instead: Shift+click RESET / RESET ALL, or Shift+right-click a row's name, and that part goes back to showing what DRAW has now, which OK leaves alone. The palette stays CURRENT either way.

| Section | Options |
| --- | --- |
| VIEW | **WORKSPACE**: the workspace to switch to (applied first, so a preset's own tool and colors win over the workspace's start-up ones). **REFERENCE**: an image to trace, fitted to the new canvas (click: pick a file; right-click: none, which clears the one you have), with SHOW and its opacity (5 – 100 %). **CRT**: the CRT effect on / off, and **SETTINGS…**, the regular CRT dialog. Its settings go into the preset; DRAW's own CRT settings only change when you click OK. |
| GRID | As above, plus the grid line **COLOR** (right-click: the theme's) and **OPACITY** (0 = the theme's). |
| OVERLAYS | **PIXEL GRID** and the transparency **CHECKS**, each on / off with its strength, and the two check **COLORS**. **ALL** turns the grid, the pixel grid and the checks on or off together. (Settings → Appearance also has *Show Checks* and *Check Strength* now.) |
| SNAPPING | **ANGLE**: the steps Ctrl+Shift lines snap to: 15°, 30°, 45°, 90°, or **PX**, the clean pixel-art slopes (1:1, 2:1, 1:2 …). **GUIDES**: smart guides SHOW / SNAP. |
| CHARACTERS | The character grid SHOW / SNAP and the Character Map SHOW, sized to the Text tool's font. |
| TOOLS | **START WITH**: the tool the image starts with (any of 24, the marquee variants and smart shapes too). **BRUSH SIZE** (odd sizes, 1 – 101), **SHAPE** (round, square, /, \), **EDGES**: anti-aliased or pixel perfect (one or the other). |
| PAINT | **MODE**: brush, pattern or gradient, with the Drawer's **BRUSH BIN**, **PATTERN** and **GRADIENT** to start on (a small picture of each beside its number; PATTERN has **TILE**, for images up to 512 × 512). **MYPAINT**: the MyPaint brush. **FILL**: Adjust and grid-cell fill. |
| TEXT | The Text tool, ready for typing: **FONT** (or **RANDOM**, a different font each time, always one with letters and digits), **SIZE** (TrueType fonts; bitmap fonts keep their own) and **AA**, **STYLE** B / I / U / S, **ALIGN**, **SPACING** (MONO, and **CHARACTERS**: Character Mode, which turns the character grid, snap and the map on with it), **OUTLINE** and **SHADOW** with their colors, size and offset. **TEXTMODE** with its kind (ASCII / ANSI / PETSCII / UNICODE / TELETEXT; TELETEXT sets the picture to its 480 x 500) and **TM CANVAS** (80X25 / 80X50 / 40X25): the Text bar's TEXTMODE controls, so a click on the canvas makes a cell-grid layer. New text uses the FG / BG colors. |

The shipped setups use this. **ANSI 80×25 / 80×50** start on the Text tool in Character Mode, using the CP437 font *QB64 8x16* / *8x8*, with the Character Map open and the character grid shown and snapped, light grey on black. **UNICODE** starts with a Unicode layer, **TELETEXT** with a teletext layer and **RIPSCRIP** with a RIP layer, ready to draw on. Each **QB** `SCREEN` mode sets its own font: *QB64 8x8*, *8x14* or *8x16*. A preset sets up only the options it names. Picking another preset starts again from DRAW's current state, so the ANSI setup never carries over into the next tile you click. The other SYSTEMS presets, and the QB graphics modes (`SCREEN 1`–`13`), turn Character Mode, the character grid, its snap and TEXTMODE off, so text-mode work doesn't leave a pixel-art canvas snapping to character cells. On COMMON, the four sprite squares (16, 32, 64, 128) start with only the pixel grid: no grid, no grid snap, no transparency checks, no character grid and no TEXTMODE.

**Sharing presets:** **EXPORT…** (on the PRESET row) writes the dialog as a `.nip` file wherever you choose. It also copies the files the preset uses that DRAW doesn't ship (the reference image, your own palette, a font you installed yourself), so the folder works on another machine. **IMPORT…** adds such a `.nip` to your USER presets and loads it. It puts the files from beside it where DRAW looks for them (the reference image with your presets, the palette in your palettes, the font in your fonts). If you already have a preset of that name, it asks before replacing it.

**The color picker** (FILL) is DRAW's own, at the Color Mixer's size. Right-click it for **Scale**: Auto or 1×–8× (sizes too big for the window are greyed); it opens again at that size with the color you had, and the Color Mixer takes the same Scale.

The dialog's icons are their own black-and-white images in the theme's `IMAGES/NEW-IMAGE/` folder (DEFAULT's when a theme has none), so a theme can redraw them. In Theme Edit mode (``Ctrl+Alt+` ``) the dialog can be inspected like the rest of DRAW: open it from the inspector's **DIALOGS ▸ NEW IMAGE** and point at a tile, field, list or icon to see its theme colors and image file.

### System rules and MAKE LEGAL

<!-- films: 10.08 -->
<a href="https://youtu.be/x55BO_AxzYg" title="Paint by the rules of a machine"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Paint by the rules of a machine](https://youtu.be/x55BO_AxzYg)
<!-- /films -->

Some SYSTEMS presets (the ZX Spectrum, for one) also bring the machine's **rules**: how many colours an 8×8 cell may hold, which ones share a brightness, the screen-wide background and border. Such a picture shows the system as a **[SYSTEM]** chip at the right of the menu bar (click it: the rules on / off; the title says *RULES OFF*), and the apron around the canvas shows the border colour.

- **With the rules on**, every stroke keeps them as it lands: the colours you draw win, the colour you painted over is replaced across the cell, and anything the palette lacks (soft edges, opacity) snaps to it. Each layer is kept legal on its own; a clear pixel shows what is behind it, and that colour counts.
- **View → SYSTEM CLASHES** outlines only the cells that break the rules, in what you see, whether the rules are on or off.
- **Image → MAKE LEGAL FOR <SYSTEM>…** makes a picture keep the rules with the least change you can see. The dialog shows the picture **BEFORE** and **AFTER**, the cells that break the rules outlined in each, and how many pixels change. The palette the picture will use is under it. **LAYERS**: **CURRENT LAYER**, or **EACH LAYER** (every visible pixel layer, bottom to top, each counting what is behind it). **DITHER**: **NONE** (a colour the palette lacks becomes its nearest) or **ORDERED** (it is dithered 4×4 first, for photos and gradients). **OK** changes the layers in one undo step; **RESET** puts the choices back as they were when the window opened; **CANCEL** (`Esc`) leaves them. It opens by itself when you turn the rules on for a picture that breaks them, and after **File → Import Image** into such a picture.

**Palette systems.** The Amstrad CPC, Atari ST, Amiga and Game Boy presets have no cells: the whole screen counts. The CPC shows 16 of its 27 colours at once, the ST LOW 16 of 512 (8 levels each of red, green and blue), the ST MEDIUM 4, the Amiga LORES 32 of 4096 (16 levels), the Workbench 4, the Game Boy its 4 shades.

- **With the rules on**, a colour the picture does not show yet is taken while there is room; once the picture shows as many as the machine allows, a new colour becomes the nearest one it already shows.
- **SYSTEM CLASHES** outlines the 8×8 blocks holding a colour the palette lacks, a palette colour the hardware cannot show (off its levels), or one of the colours past the machine's count (the least used).
- **MAKE LEGAL** keeps the most important colours (by least error) and moves the rest to them. On the ST and the Amiga it also offers **PALETTE**: **KEEP** (the palette stays) or **NEW FROM THE PICTURE** (a new palette for the picture at the hardware's levels, shown as swatches; **OK** makes it the palette, in the same undo step). It starts on NEW when the palette does not fit the machine.
- **File → New** with the Amiga presets (which keep the palette you have) puts that palette on the Amiga's levels, at most 32 colours.

### Open / Import

| Format | Shortcut / menu |
| --- | --- |
| Image (PNG / BMP / JPG / GIF) | `Ctrl+O` (a sprite sheet PNG with its `.json` frame data beside it - Aseprite, TexturePacker, DRAW - opens with its frames; otherwise ANIM → Set Up → Detect Frames slices it at its gaps) |
| Netpbm (`.ppm` / `.pgm` / `.pbm` / `.pnm` / `.pam`) | `Ctrl+O` (see *Netpbm* below) |
| Project (`.draw`) | `Alt+O` |
| Aseprite (`.ase` / `.aseprite`) | `Alt+O` (two or more frames open as animation frames on a sheet, with their durations, tags and linked cels) |
| Photoshop (`.psd`) | `Alt+O` |
| DeluxePaint (`.lbm` / `.iff`, ILBM or PBM) with cycle ranges | `Ctrl+O`, or File → Color Cycling → Open DeluxePaint / GrafX2 File |
| GrafX2 GIF with cycle ranges | `Ctrl+O` (the ranges come along automatically) |
| QuickBASIC BSAVE files (`.bsv`, `.put`, or any name), and `.bas` files with GET / PUT arrays in `DATA` | `Ctrl+O` (see *QuickBASIC formats* below) |
| Vector art: `.svg`, and BBS RIPscrip `.rip` | `Ctrl+O` (an `.svg`'s shapes stay editable on a vector layer, a `.rip` is a RIP layer with its own commands; see [Ch. 25](25-vector-layers.md)). File → Export SVG / PDF / RIPscrip writes them (EPS: MORE EXPORTS) |
| Atari ST BBS art: IGS `.ig`, `.igs` | `Ctrl+O` (an IGS layer with its own commands, which can be played; see [Ch. 25](25-vector-layers.md#igs-layers)). File → EXPORT with IGS, or the panel's EXPORT, writes it |
| Files of old computers and consoles: screens, tapes, cartridges, programs (Apple, C=64, Spectrum, Atari, MSX, Amiga and more) | `Ctrl+O` (the picture keeps that machine's rules; the list is in [Ch. 27](27-export-machine-formats.md)) |
| Import Image (oversized, interactive placement) | File → Import Image (on a TEXTMODE layer: a stamp of cells — see *TEXTMODE art* in chapter 7) |
| Drag a file onto the window | See *Drag and drop* below |
| Command-line argument | `DRAW path/to/file.draw` |

**The Browser's preview** (View → Panels → Browser, and the File → Open dialog) shows the picture of the file you select — `.draw` projects too. An animated GIF or APNG, or a PNG / `.draw` with frames, plays there at its own speed (GIF and APNG delays; a sheet's FPS and holds), with a play / pause box and a seek track under it: click the box to pause or play, click the track to jump to a frame, drag along it to scrub.

### The file window

<!-- films: 10.01 -->
<a href="https://youtu.be/6YjEQpbVLVk" title="The file window and Browser"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[The file window and Browser](https://youtu.be/6YjEQpbVLVk)
<!-- /films -->

Open, Save As, every export and every "choose a folder" use the same window.

| Do this | To |
| --- | --- |
| Click a file | Pick it: the preview shows it, `Ctrl` and `Shift` click pick several |
| Double-click, or `Enter` | Open it. On a folder: go in |
| Click a part of the path | Go to that folder. Click the empty part, or `Ctrl+L`, to type a path |
| Just type | FIND: only names with that in them. `Esc` shows them all again |
| `Backspace`, `Alt+Left`, `Alt+Right` | Up one folder, back, forward (the mouse's side buttons too) |
| Right-click | Rename, cut, copy, paste, delete, ADD TO MY PLACES, SHOW IN THE FILE MANAGER |
| `F2`, `Del`, `F5`, `Ctrl+H` | Rename, delete, read the folder again, hidden files |

At the left are your own places, the usual folders and the last four folders you opened from or saved to. LIST, DETAILS and PICTURES change how files are shown; drag the lines between the parts to make one wider. **DELETE** asks first and puts the file in the trash.

**Saving:** the SAVE AS buttons are the types, and the line above SAVE says what the chosen one keeps (*KEEPS LAYERS ...*, *ONE FLAT PICTURE ...*). DRAW adds the ending. GOES TO shows the whole path. If that file is already there the button turns into **REPLACE IT**, and nothing is written until you press it. Click a file in the list to take its name.

`Esc` closes the window. While you type a path or have something in FIND, the first `Esc` leaves that.

### The Browser panel

**View → Panels → Browser** is the file window as a panel: it stays open while you draw, docked or floating. Places, path, FIND, sorting, the three views and the right-click menu work as described above. Drag the lines between its parts to make one wider: three dots show where, and a line lights up when the pointer is on it. PREVIEW turns the preview off.

`Ctrl+Wheel` over the list makes its icons bigger or smaller (the pictures too), and over the places at the left theirs. OPEN and SAVE share those sizes.

The panel opens in the middle of the free area the first time, and after that where you left it, with the size and the pane widths you gave it. A saved workspace keeps its own. It always stays below the menu and the bars at the top, also when you change its scale (right-click its title).

- One click selects and shows the preview. Double-click opens the file, and asks first if your picture has unsaved changes.
- Click in the panel to type in FIND or use its keys; click the canvas and the keys are DRAW's again.

### Drag and drop

<!-- films: 4.12 -->
<a href="https://youtu.be/0Ccc2HHj-3Q" title="Place a picture"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Place a picture](https://youtu.be/0Ccc2HHj-3Q)
<!-- /films -->

Drag a file from your desktop or file manager onto DRAW. Where you let go decides what happens, and you choose each result in **Settings → General → Drag + Drop**:

| Drop it on | Default | Other choices |
| --- | --- | --- |
| The canvas | **Floating selection on the current layer.** The Move tool holds the picture: drag it into place, then `Enter` commits it as one undo step; `Esc` cancels. | New layer from file, Open file in current window, Open file in new window |
| The layer panel | **New layer from file.** | Floating selection on the current layer |
| A Drawer brush bin | **Append to free bin:** the bin under the pointer if it is empty, otherwise the first free one (a fresh page when every bin is full). | Import to dropped bin: the picture replaces the brush in the bin under the pointer |
| The menu bar | **Open file in new window** (a separate DRAW). | Open file in current window |

- Hold `Shift` while dropping to centre the picture on the canvas; without it, it goes to the top-left corner.
- **Open file in current window** asks about unsaved changes first (SAVE, DON'T SAVE or stay), as Recent Files does.
- A picture bigger than the canvas floats at its full size (drag it around); with **New layer from file** it opens the interactive Image Import instead.
- Some files ignore the setting: a sound goes to the animation's X-sheet, a `.drawlayer` (a layer sent from another DRAW window) always becomes a new layer, and a project — `.draw`, Aseprite, DeluxePaint ILBM, ANSI — opens as the document rather than being placed. An animated GIF or APNG dropped on the canvas of a document with frames becomes a clip ([Ch. 28](28-animation.md#clip-layers---an-animbrush-that-keeps-playing)), and one dropped on a Drawer bin becomes an AnimBrush (Ch. 9).
- In `DRAW.cfg`: `DROP_CANVAS=FLOAT|NEW_LAYER|CURRENT_WINDOW|NEW_WINDOW`, `DROP_BINS=APPEND|DROPPED_BIN`, `DROP_LAYER=NEW_LAYER|FLOAT`, `DROP_MENUBAR=NEW_WINDOW|CURRENT_WINDOW` (or `--option DROP_CANVAS=NEW_LAYER` for one run).

### DRAW asks first

Before unsaved changes would be lost (quit, New, open, import and so on) DRAW asks, with three buttons: **SAVE** saves and goes on, **DON'T SAVE** goes on without, and the last one takes you back. If you cancel the save, nothing else happens. **REVERT** has two: REVERT or KEEP MY CHANGES.

These keys work in every box that asks something:

| Key | What it does |
| --- | --- |
| A button's underlined letter | Presses that button (`S` = SAVE, `D` = DON'T SAVE) |
| `Enter` or `Space` | Presses the button with the white border: the first one, until you move |
| Arrows, `Tab` | Move to another button |
| `Esc`, a click beside the box | The last button: nothing is changed |

`Enter` on a delete question deletes. On a plain message **COPY THE TEXT** puts its text on the clipboard, handy for reporting a problem.

### Save options

| Command | Shortcut | Notes |
| --- | --- | --- |
| Save | `Ctrl+S` | Silent resave to current path. See *Saving an image you opened* below. |
| Save As… | `Ctrl+Shift+S` | Prompt for new name and format. |
| Flatten & Save | `Ctrl+Alt+Shift+S` | Write the merged image back to the file you opened (or last saved), in the same format — no layers kept, no `.draw`. Asks for a name only for an untitled document, a `.draw` project, or a format DRAW cannot write (PSD, Aseprite, LBM, ANSI). |
| Export Selection | `Ctrl+Alt+S` | Save just the selected region. On a TEXTMODE layer the selected cells (the block, or the cells under the marquee) can go out as text art — `.ans` is the default. |
| Export Layer… | File → EXPORT PART | The current layer as a picture of its own, PNG or another type. |
| Export Layers… | File → EXPORT PART | Every layer as its own file, named after the layer — see *Export Layers* below. |
| Export Brush as PNG | `F12` | Current custom brush. |
| **EXPORT...** | `Alt+Shift+E` | Every format in one dialog, with a before / after preview and presets. Apple ][, IIGS, Mac and C=64 files too: [Ch. 27](27-export-machine-formats.md). |
| Export Again | `Ctrl+Shift+E` | Repeat the last export with the same format and file name — no dialog. Opening or creating another document forgets it. |

#### Saving an image you opened

Whatever way you open a file — File → Open, Recent Files, the command line (`DRAW art.png`), drag and drop or the image browser — `Ctrl+S` saves back to it:

| Opened | `Ctrl+S` writes |
| --- | --- |
| `art.draw` | `art.draw` |
| `art.png` | `art.png`, with your layers hidden inside (it is still a normal PNG everywhere else) |
| `art.gif` / `.bmp` / `.jpg` / `.tga` / `.qoi` / `.ico` / `.hdr` / `.ppm` | **Save .draw Beside Images** on (default): `art.draw` next to it, `art.gif` untouched.<br>Off: `art.gif` itself, flattened, in its own format (an animated GIF opened as frames is written back as an animated GIF). |
| `art.psd` / `.aseprite` / `.lbm` | **on:** `art.draw` next to it. **Off:** asks where to save (DRAW cannot write these formats). |
| `art.ans` / `.asc` / `.bin` / `.xb` / `.txt` / `.nfo` / `.diz` (a TEXTMODE layer) | Either way: the text art itself (see *Saving text art*). |

The setting is in **Settings → General → Saving**, or `SAVE_DRAW_SIDECAR=TRUE/FALSE` in `DRAW.cfg` (`--option SAVE_DRAW_SIDECAR=FALSE` for one run).

`Ctrl+Alt+Shift+S` (**File → Flatten & Save**) always writes the flattened image back to the image file, whatever the setting — use it when you want a plain `art.png` with no layers inside.

The **Recent Files** list holds up to 10 entries with quick-jump shortcuts `Alt+1` … `Alt+0`.

`File → New from Template…` reads from `ASSETS/TEMPLATES/` and gives you a starter canvas with appropriate dimensions, palette, and grid for common sizes (16x16 up to 1920x1080). For an old computer or console use the **SYSTEMS** tab of File → New.

`ASSETS/TEMPLATES/ANIMATION/` holds animation starters - 16x16, 32x32, 64x64 and 128x128 with 8 blank frames, 320x200 with 4 - that open with their frames already set up, so the ANIM menu, the lightbox (`Num 0`) and the frame keys work straight away. On any other picture, `ANIM → Frames → Add Frame` (`Num +`) makes frames 1 and 2; until then the frame commands are greyed out.

<div class="page-break"></div>

## The `.draw` Format — PNG with Superpowers

> 🎯 **Goal:** Understand the native DRAW project format.

A `.draw` file is a **valid PNG file** with a custom `drAw` chunk embedded inside. Every image viewer on the planet can render the flattened preview. Only DRAW can read the rich data inside the chunk and reconstruct the editable project.

What `.draw` preserves:

- All layers, blend modes, opacities, names, groups, symbol parents/children.
- Active palette state and the auto-generated `[DOCUMENT]` palette.
- Tool states, grid settings, snap, crosshair config.
- Reference image configuration and overlay opacity.
- Text layer data (re-editable!).
- Extract Images settings.
- Character Mode state.

The format is versioned for forward compatibility — newer DRAW builds still read older `.draw` files, and they extend the chunk safely when new features arrive.

<div class="page-break"></div>

## Export As — 9 Image Formats

<!-- films: 23 -->
<a href="https://youtu.be/B_hKhmEXyrU" title="EXPORT, one window for all"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[EXPORT, one window for all](https://youtu.be/B_hKhmEXyrU)
<!-- /films -->

> 🎯 **Goal:** Export artwork in various formats.

| Format | Use case |
| --- | --- |
| **PNG (native `.draw`)** | Embeds the full project in a PNG; viewable anywhere, re-editable in DRAW. |
| **PNG (plain)** | Standard PNG, no metadata. |
| **GIF** | Static, palette-aware. |
| **JPEG** | Lossy compression for previews. |
| **TGA** | Truevision; popular in game dev. |
| **BMP** | Windows Bitmap — for retro tooling. |
| **HDR** | High Dynamic Range. |
| **ICO** | Windows Icon (multi-resolution). |
| **QOI** | Modern lossless [Quite OK Image](https://qoiformat.org/) format. |

### Netpbm: pictures any program can read

`.ppm` (color), `.pgm` (gray), `.pbm` (black and white) and `.pam` (color with transparency) are the simplest picture files there are: a few numbers, then the pixels. That makes them handy when you write a program, in any language, that has to read or make a picture. DRAW opens them (`.pnm` too), saves them, and has them in **File > EXPORT... > COMMON**.

- **PLAIN TEXT** writes the numbers as text. A `.pbm` as text shows the picture itself in 0s and 1s. A text file you open and save again stays text.
- **UNDER CLEAR**: `.ppm`, `.pgm` and `.pbm` have no transparency. This is the color put under see-through pixels: WHITE, BLACK, MAGENTA or your BG color. `.pam` needs none.
- **BLACK + WHITE** (`.pbm`): by brightness, with **WHITE FROM %** as the limit, or dithered.

A `.ppm` as text is `P3`, the width and height, the highest value, then red, green and blue for each pixel. This is all it takes to show one in QB64:

```basic
OPEN "SHIP.ppm" FOR INPUT AS #1
LINE INPUT #1, magic$ ' P3
INPUT #1, w, h, top
SCREEN _NEWIMAGE(w, h, 32)
FOR y = 0 TO h - 1
    FOR x = 0 TO w - 1
        INPUT #1, r, g, b
        PSET (x, y), _RGB32(r, g, b)
    NEXT x
NEXT y
CLOSE #1
```

From the command line: `DRAW ship.png --export ship.ppm --export-set PLAIN=1 --export-set UNDER=MAGENTA`. For `.pbm`: `BW=LEVEL`, `FS` or `BAYER4`, and `BW_LEVEL=1` to `100`.

`SAMPLES/NETPBM` has a small ship in each kind.

<div class="page-break"></div>

### QB64 Source Code Export

<!-- films: 10.09 -->
<a href="https://youtu.be/r8t4V5Z94GU" title="Your art as a QB64 program"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Your art as a QB64 program](https://youtu.be/r8t4V5Z94GU)
<!-- /films -->

The signature feature: **File → EXPORT QB64 PROJECT…** (`Ctrl+Shift+Q`) writes your artwork as a `.bas` program and an `_ASSETS` folder beside it. Each layer becomes a `SUB`: lines, shapes and fills as QB64 statements, text with its font, and any other layer as a PNG the program loads. Open it, hit compile, and your picture paints itself onto the screen. For one file with nothing beside it, use **EXPORT…** (`Alt+Shift+E`) → **QB** → **QB64 PROGRAM**. This is wonderful for:

- BASIC tutorials.
- Embedding small graphics in QB64-PE programs (**QB64 PROGRAM** needs no image files).
- Showing how a piece of pixel art was constructed step by step.

<div align="center">
  <img src="images/ch04-symbol-layers.png" alt="Chapter 10 - QB64PE Project Export Source Code" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

<div class="page-break"></div>

## Export Layers — Every Layer as Its Own File

<!-- films: 10.02 -->
<a href="https://youtu.be/Im2pvKHRoKg" title="Every layer its own file"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Every layer its own file](https://youtu.be/Im2pvKHRoKg)
<!-- /films -->

> 🎯 **Goal:** Get each layer out as a separate image named after the layer — for a game's sprites, a web page, or another program — with the files that describe where each one goes.

**File → EXPORT PART → Export Layers…** opens a window with the options at the left and **WHAT IT WILL WRITE** at the right: every file by name, with its size, as you change things. Untick one to leave it out of this export; a click on a section's name folds it.

<div align="center">
  <img src="images/ch10-export-layers.png" alt="Chapter 10 - the Export Layers dialog: a packed sprite sheet with JSON, CSV, BAS data and source" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

| Section | Choices |
| --- | --- |
| **PRESET** | Pick one of your presets to load it; **SAVE…** asks for a name and keeps every choice below; **DELETE** removes the one picked (it asks first). |
| **LAYERS TO EXPORT** | **ALL**, **VISIBLE** (its eye on and every group above it shown) or **NAMED** (only layers you renamed — not the automatic `Layer 3`). Group rows have no pixels of their own: their layers are exported, and the group gives `@GROUP@` and folders. **TRIM TO CONTENT** (on) makes each file just the layer's pixels, and `@POS_X@` / `@POS_Y@` say where it sat; off, every file is the whole canvas. **SKIP EMPTY** (on) writes nothing for a layer with no pixels. **RENDER BLEND MODES** (on) exports each layer as you see it: its opacity, and its groups', in the file's transparency, and its blend mode worked out against the layers below it. Stacked in order with no blend mode — in a game engine, a web page, or the generated `.bas` — the files look exactly like your picture. Off, each file holds the layer's own pixels. |
| **FILE TYPE** | **PNG**, **GIF**, **DRAW** (a `.draw` holding that layer alone, the whole canvas, at 100 %) or **OTHER**: BMP, JPG, TGA, HDR, ICO, QOI, PPM, PGM, PBM, PAM. |
| **SOURCE** (under FILE TYPE) | **A QB64 PROGRAM (.BAS)** also writes `@DOC_NAME@.bas`, a QB64-PE program that puts the picture back together, each layer at its place, bottom up. **$EMBED** builds the images into the program, **DATA** holds the pixels in DATA lines (no image files needed — the only choice for the DRAW type), **SIDECAR** loads the exported files from beside it. |
| **FILE NAMING** | **LAYER NAME**, or **CUSTOM** with a template. Click a word under it to add it: `@DOC_NAME@ @GROUP@ @LAYER@ @WIDTH@ @HEIGHT@ @POS_X@ @POS_Y@ @MAG_PERC@ @INDEX@`. Characters a file name can't hold become `_`; a name used twice gets `-2`, `-3`. |
| **MAGNIFICATION** | Any number of 50 %, 100 %, 200 %, 300 % and a CUSTOM 25–1000 % (nearest neighbour, so pixels stay sharp). Each one is a full set of files; with more than one, and no `@MAG_PERC@` in the name, `-100`, `-200`… is added. |
| **SPRITE SHEET** | **OFF** (separate files), **HORIZONTAL**, **VERTICAL** or **PACKED** (rows, tallest first). A sheet `@DOC_NAME@-sheet` replaces the separate files, one per magnification. **POWER OF 2** rounds its width and height up to 16, 32, 64… |
| **DATA FILES** | **JSON** (`@DOC_NAME@.json`, the TexturePacker "hash" layout most engines read), **BAS DATA** (`@DOC_NAME@-data.bas`: the rectangles in DATA lines and a reader), **BAS UDT** (`@DOC_NAME@-sprites.bas`: a `TYPE`, the rectangles, a draw SUB and a demo), **CSV** (`@DOC_NAME@.csv`, one line per file from the template; the vars above plus `@FILE@ @SHEET_X@ @SHEET_Y@`). They describe what was written, with or without a sheet. |
| **DESTINATION** | The folder (made if it isn't there). **RECENT** lists the last 9 folders you exported to, and the window opens on the last one; **BROWSE…** picks one. **A FOLDER PER LAYER GROUP** puts a grouped layer in a folder named after its group (nested groups nest; names cut to `A-Z a-z 0-9 _ -`). **`@GROUP@` in the folder** stands for each layer's group: `ASSETS/THEMES/@GROUP@/IMAGES/TOOLBOX` sends the layers of a group `DARK` to `ASSETS/THEMES/DARK/IMAGES/TOOLBOX`. Layers in no group are left out (the bottom line counts them), and a sheet and the data files go in the folder above, here `ASSETS/THEMES`. |

The line at the bottom says how many layers and files the choices make, what is still missing (**EXPORT** waits for it), or what the control under the mouse does. **EXPORT** writes them — if any are already there it asks before replacing them — and the status bar says how many were written. `Esc` or **CANCEL** closes without writing; `Enter` exports. The window opens next time with the choices you last exported with, and with every file ticked again.

With RENDER BLEND MODES on, a layer's file is how it looks over the layers below it; layers above it don't cover it. A hidden layer (ALL LAYERS) is exported as it would look if shown. The DRAW type keeps opacity and blend mode as the layer's own settings in each `.draw`, so the checkbox is greyed for it unless the source code is on (the program draws the layers as seen).

From the command line, the same export runs without the dialog:

```bash
DRAW art.draw --export-layers out/                                   # the last export's choices (or the defaults)
DRAW art.draw --export-layers out/ --export-layers-preset "Game sheet"   # a saved preset (or a .elp file)
DRAW art.draw --export-layers out/ --export-layers-set SHEET=PACKED --export-layers-set JSON=1
```

`--export-layers-set KEY=VALUE` can be repeated; the keys are those of a preset file (`<data>/EXPORT-LAYERS-PRESETS/*.elp`: `WHICH`, `TYPE`, `SHEET`, `MAG_200`…).

<div class="page-break"></div>

## Color Cycling Formats — Share the Motion

<!-- films: 3.07 -->
<a href="https://youtu.be/mMNvDTLaIT0" title="Color cycling"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Color cycling](https://youtu.be/mMNvDTLaIT0)
<!-- /films -->

> 🎯 **Goal:** Get color-cycling art out of DRAW in a form other people and programs can play, and bring cycling art in from DeluxePaint and GrafX2.

Cycle ranges ([Chapter 3](03-color-palette.md#color-cycling--animate-the-palette)) are saved in every `.draw` file. To take them anywhere else, use **File → Color Cycling**:

| Command | Writes | Plays in |
| --- | --- | --- |
| **Export Cycling QB64 Program (.bas)…** | One self-contained `.bas` file | QB64-PE: `qb64pe -x art.bas` |
| **Export GIF + Cycle Ranges (GrafX2)…** | A still `.gif` with GrafX2 `CRNG` ranges | GrafX2, and DRAW (ranges load back); other viewers show the still image |
| **Export Animated GIF of the Cycle…** | An animated `.gif` of one full loop | Any browser, chat app or image viewer |
| **Export DeluxePaint ILBM (.lbm)…** | IFF ILBM (planar) with `CRNG` chunks | DeluxePaint (Amiga), GrafX2, PyDPainter, Pro Motion, and DRAW |
| **Export DeluxePaint PBM (.lbm, PC)…** | IFF PBM (chunky), as saved by DeluxePaint II Enhanced on the PC | DeluxePaint for DOS, GrafX2, and DRAW |
| **Open DeluxePaint / GrafX2 File…** | — | Opens `.lbm` / `.iff` / `.gif` with the file's palette and ranges |

### The cycling QB64 program

The exported `.bas` needs no image files. A single `DATA` block, deflated and base64-encoded, holds the palette, the ranges, your art as a 32-bit image, and an 8-bit overlay containing only the cycling pixels. The program draws the art, then rotates the overlay's palette with `_PALETTECOLOR`. Each range runs on its own clock, in the same speed units and directions DRAW uses. It opens at the largest whole-number zoom that fits your screen. **Space** pauses, **`+`** / **`-`** change the speed, **R** restarts and **Esc** quits. The comments at the top list every range and explain the technique, so it also works as a lesson in palette animation.

### Formats and what they keep

- **Speeds** use DeluxePaint's `CRNG` unit (16384 = 60 steps per second), so ranges move from DRAW to `.lbm` and GIF and back without drifting.
- **Ping-pong and paused ranges** are DRAW extras that `CRNG` can't express. DRAW writes ping-pong as forward and a paused range as inactive, then adds a small private block (`DRAWCYCL` in GIFs, `DRCY` in LBMs) that other programs skip and DRAW reads back exactly.
- **Transparency** becomes the GIF transparent color, or the LBM transparent color when the palette has a free slot.
- **Off-palette pixels** are mapped to the nearest palette color that is *not* in a cycle range, so they never start cycling by accident. The log reports how many there were.
- **Importing** a DeluxePaint or GrafX2 file creates a new document with the file's exact palette and pixel indices. A swatch must own its pixels, so when the file repeats a color that matters, DRAW nudges the later copy by one or two levels. Inactive ranges and ranges with speed 0 import as paused. Old 4-bit Amiga palettes are rescaled. Extra-Halfbrite images become 64 colors. HAM images aren't supported.
- **Saving** an opened `.lbm` or `.gif` with `Ctrl+S` writes a companion `.draw` next to it. The original file is never overwritten (see *Saving an image you opened* for the setting that changes this for `.gif`).

### The animated GIF

<!-- films: 7.11 -->
<a href="https://youtu.be/iF6iszP8GH4" title="Save it as a GIF"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Save it as a GIF](https://youtu.be/iF6iszP8GH4)
<!-- /films -->

Frame 1 is the whole picture. Each later frame holds only the box around the cycling pixels plus that step's colors, so the files stay small. The loop is the exact least common multiple of your ranges' periods. Speeds whose periods divide evenly loop in a few seconds; very mismatched speeds are cut at 60 seconds or 1000 frames, with a note in the log. Times are rounded to GIF's 1/50-second steps.

### Batch conversion from the command line

Every format above is also available without opening a window:

```bash
DRAW art.png --palette art.gpl --cycle 16-31:8 --cycle 40-47:12:ping --export art.draw
DRAW art.draw --export art.bas           # .bas  .gif  .lbm (ILBM)  .bbm or .pbm.lbm (PBM)
DRAW art.draw --export-anim art-anim.gif
DRAW old.lbm  --export old.draw          # DeluxePaint -> DRAW, ranges included
```

`--cycle LO-HI[:STEPS_PER_SECOND[:fwd|rev|ping]]` adds a range and can be repeated. DRAW exits after the work is done, with status 0 on success. `DEV/tools/make-cycle-examples.sh` builds the scenes in `SAMPLES/COLOR CYCLING/` this way.

A sheet with frames exports its animation the same way. `--export` and `--export-anim` can be repeated, so one run writes every format:

```bash
DRAW walk.draw --export-anim walk.gif --export-anim walk.apng --export-anim walk.json
DRAW walk.draw --export-anim walk.png          # PNG sequence walk_0001.png ... (one per tick at the FPS)
DRAW walk.draw --export-anim walk.bas          # QB64 player, the frames in DATA
DRAW walk.draw --export-anim walk.sheet.bas    # the player + walk.sheet.png it cuts the frames from
DRAW walk.draw --export walk.png --option ANIM_EXPORT_SCALE=2 --export-anim walk.gif
DRAW walk.draw --tag jump --export-anim jump.gif   # just the frames tagged "jump"
DRAW --sequence frames/run_0001.png --export-anim run.gif   # a numbered PNG sequence as frames
DRAW art.draw --export-recording art-timelapse.apng --recording-fps 8 --recording-scale 2   # the canvas recording (time-lapse)
DRAW art.draw --export-recording art-timelapse.gif             # ... as an animated GIF (up to 50 fps)
DRAW art.draw --export-recording art-timelapse.png             # ... as a PNG sequence, one file per frame
DRAW art.draw --export-recording art-timelapse.mp4 --recording-range 5-40   # ... as a video, only frames 5 to 40
DRAW lesson.walk --export-walkthrough lesson.mp4 --walkthrough-sound music.ogg   # a walkthrough as a video, with music
DRAW lesson.walk --option WALK_VIDEO_FADE=2 --export-walkthrough lesson.mp4   # out of black, into black, and at its cuts
DRAW photo.png --action "Default Actions/Gray Negative" --export out.png   # an Actions palette action first, then the export
DRAW --action "My Set/Thumbnail" --batch-in shots --batch-out thumbs        # the action on every image in shots/, saved to thumbs/
DRAW --action "Thumbnail" --batch-in shots --batch-format draw             # ... as .draw files, in shots/batch-out/
```

`.gif` and `.bas` mean the frames only with `--export-anim` (with `--export` they are the color cycling formats); `.apng`, `.json` and `.sheet.bas` work with either flag, and `--export walk.png` writes the picture flattened. Each export prints one line - `wrote PATH (summary)` or `FAILED PATH: why` - and the exit status is 1 when any of them failed. `--export-recording` writes the document's canvas recording (History chapter) - `.apng`, `.gif`, `.mp4`, `.webm` or a `.png` sequence; `--recording-fps` (default 10), `--recording-scale` (1, 2, 4 or 8) and `--recording-range A-B` go with it. `--export-walkthrough` makes the `.walk` you name into an `.mp4`, `.webm` or `.gif`, with its bubbles, cuts and zooms, as the player's SAVE VIDEO would; `--walkthrough-sound FILE` puts a sound under it, and `--option WALK_VIDEO_SIZE=1` (0 = 720P, 1 = 1080P, 2 = as recorded, 3 = sharp), `WALK_VIDEO_QUALITY=` and `WALK_VIDEO_STILL=` choose the rest. `--tag NAME` limits the animated exports to that tag's frames (the sprite sheet still has every frame and lists the tags); a name the document doesn't have fails the run before anything is written. `--sequence` opens the file named with all its numbered siblings (`run_0001.png`, `run_0002.png` ... or `run1.png` ... `run10.png`) as frames, in number order; a file the same as the one before it becomes a held frame (ANIM → Set Up → Import PNG Sequence... does the same from the menu). A document with a soundtrack (ANIM → Soundtrack...) exports its BAS players with the sound copied beside them as `walk-sound.ogg` (named after the `.bas`), and the program plays it in step with the frames; keep the two together. `--action SET/NAME` (or just the action's name) plays an action from the Actions palette (History chapter) on the document before the exports; an action DRAW doesn't have fails the run and lists the ones it does. With `--batch-in DIR` it plays the action on every image in `DIR` instead (PNG, JPG, BMP, GIF, TGA, QOI, HDR, PCX, `.draw`; other files are skipped), saving each under the same name in `--batch-out` (default `DIR/batch-out`) as `--batch-format` (`png` by default, or `draw`, `gif`, `lbm` ... as `--export` takes them). A stop in the action does not wait in a batch.

These runs open no window, so nothing pops up while you work, and they also run on a server without a display. The exceptions are shader layers and live effects: they need the graphics card, so DRAW shows its window for a moment, and without a display it says so and stops (on a Linux server run those under Xvfb). `DRAW_WINDOW=1` in the environment brings the window back for every run.

<div class="page-break"></div>

## QuickBASIC Formats — Art for DOS BASIC Programs

> 🎯 **Goal:** Move pictures, sprites, palettes and fill patterns between DRAW and QBasic / QuickBASIC / QB64 programs.

**File → QuickBASIC** writes them:

| Command | Writes | Use it for |
| --- | --- | --- |
| **Export Screen (BSAVE)…** | `.bsv`, a screen's memory as `BSAVE` writes it, and `NAME-load.bas` that shows it | Title screens and backgrounds |
| **Export GET / PUT Array (BSAVE)…** | `.put`, sprites as `GET` stores them, and a loader | Sprites a program `BLOAD`s |
| **Export GET / PUT Array as a Program (DATA)…** | One `.bas` with the sprites in `DATA` lines and the `PUT`s that draw them | Pasting into your own program |
| **Export Palette (.PAL / DATA)…** | 768 bytes of 6-bit red, green, blue, or a `.bas` | Setting the VGA palette with `OUT` |
| **Export PAINT Tile…** | A `.bas` that fills a box with the tile | Pattern fills |
| **Export Screen + Windows (TEXTMODE Program)…** | A `.ui.bas` that draws a text screen and opens and closes its windows | Text-mode menus and dialogs that run |

### Screen + windows

Draw a text screen on a TEXTMODE layer and each window on a TEXTMODE layer above it, on the same grid (the text UI kit has frames, shadows and buttons). **Export Screen + Windows** writes a QuickBASIC program: it puts the screen into text memory, and each key opens the next window - with its transition, saving what the window covers - until a key closes them all again and puts back what was there. Its `WinOpen`, `WinClose` and `WinShow` routines are yours to call from your own program.

- A window's transition is EXPLODE unless its layer's name says another: *Help (WIPE DOWN)*, *About [FADE]*. On the command line: `--export menu.ui.bas --export-set FX=DISSOLVE --export-set STEPS=12`.
- 80 or 40 columns, 25, 43 or 50 rows. A bright background colour adds `_BLINK OFF` for QB64; in QuickBASIC, delete that line (those backgrounds blink there).

### Which SCREEN mode

- **Screens** use the canvas size and the number of colors: 320×200 is `SCREEN 13` (or 1 / 7 with 4 / 16 colors), 640×200 is `SCREEN 2` or 8, 640×350 is 9, 640×480 is 11 or 12. Any other size is refused, and DRAW says which sizes work. File → New → QB sets a canvas up for a mode.
- A **TEXTMODE layer** of 80 or 40 columns becomes a text page (`SCREEN 0`).
- `SCREEN 7`, `8`, `9` and `12` are stored as four color planes, so you get four files: `.blu`, `.grn`, `.red`, `.int`. Open any one of them to get the whole picture back.
- `SCREEN 1` has fixed colors. DRAW picks the palette your picture is closest to: cyan / magenta / white, or green / red / yellow.
- **Sprites** use `SCREEN 13` unless the canvas is set up for another mode.

### Which pixels become the sprite

1. A selection, if there is one.
2. Otherwise every frame, if the picture is an animation: one array holds them all, and the comments in the program say where each one starts.
3. Otherwise the current layer. On a screen-sized canvas, only the part with art in it.

**Transparent pixels** make a second array, the mask (`NAMEm.put`, or a second block of `DATA`). Draw the mask with `AND`, then the sprite with `OR`, and the background shows through. One array holds up to 64 KB.

### Opening them

DRAW recognizes a BSAVE file by its contents, so any name works.

- A file with several sprites of one size opens as animation frames; sprites of different sizes (a font) are laid out in rows.
- Masks become transparency, whether they are in a `NAMEm` file or stored in turn with the sprites.
- The palette comes from a `.pal` (or PIXELplus 256 `.apf`) file with the same name beside the picture. Without one, you get the mode's standard colors.
- A sprite file does not say which `SCREEN` it is for. DRAW works it out from the sizes; narrow `SCREEN 1` sprites can be taken for `SCREEN 13` ones. `--export-set READ=1` on the command line settles it.
- The Swatches panel opens these `.pal` files too.

**Files of QuickBASIC libraries and programs** open the same way:

| File | From | Opens as |
|---|---|---|
| `.des` screen design | PIXELplus 256 | the 320 x 200 screen, drawn from `IMAGES\NAME.PUT` in `PALETTES\NAME.APF` |
| `GRADS\GRADIENT.nnn` | PIXELplus 256 | its 100 x 100 gradient style, in colours 0 - 7 |
| `PP256CHR.DAT`, `PP256IMG.DAT` | PIXELplus 256 | its own font and icons |
| `.fnt` font, `.cur` mouse cursor | DirectQB | 256 characters as frames; the 16 x 16 cursor (inverting pixels grey) |
| datafile (`DQBPaCk`) | DirectQB | its images, fonts and cursors in its palette; `--export-set PASSWORD=` for one made with a password |
| `.scr`, `.psl` text screens | QuickScreen | a TEXTMODE layer; a library gives a layer for each screen, named for it |
| `.gsl` screen library | Graphics QuickScreen | its PCX screens, side by side |
| `.fnt` font | Future.Library, or any font of 256 characters with no header (256 x 8 - 32 bytes) | 256 characters as frames |
| `.frm` form saved as text | Visual Basic for MS-DOS | a TEXTMODE layer: the form and its controls as VBDOS draws them (a binary .frm: save it as text in VBDOS first) |

What each format holds: `PLANS/QB-ARCHIVE.md` in the source.

### From the command line

```bash
DRAW title.png --export title.bsv --export-set LOADER=1    # the screen + title-load.bas
DRAW hero.draw --export hero.put                           # sprites (+ herom.put, hero.pal)
DRAW hero.draw --export hero.put.bas --export-set SCREEN=9 # a program with DATA lines
DRAW art.png --export art.pal --export art.pal.bas         # the palette
DRAW brick.png --export brick.tile.bas                     # a PAINT tile
DRAW OLDGAME.PUT --export oldgame.png                      # and back
```

`--export-set` also takes `MASK=0` or `1`, `TRIM=0` or `1`, `FLAT=1` (all layers, not just the current one) and `DEMO=0` (the `DATA` lines without the program).

> **Note:** The programs run in QB64-PE. The loaders for the plane files and for `SCREEN 1`, `2` and `11` need a real DOS QBasic or QuickBASIC: QB64 has no video memory for those modes. DOS also wants file names of eight letters or fewer.

---

## ANSI Art — Import & Export

<!-- films: 6.04 -->
<a href="https://youtu.be/xQVex1QMkbA" title="ANSI art, your first screen"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[ANSI art, your first screen](https://youtu.be/xQVex1QMkbA)
<!-- /films -->

> 🎯 **Goal:** Bring classic ANSI/BBS art into DRAW as pixels, and turn your pixel art into shareable ANSI.

DRAW reads and writes the ANSI-art family of formats, so you can drop lo-fi mockups into DRAW, refine them as pixels, and hand them back out as `.ans`.

### Importing ANSI (**File → Import ANSI…**)

Supported inputs:

| Kind | Extensions | Notes |
| --- | --- | --- |
| **Text ANSI** | `.ans` `.asc` `.nfo` `.diz` | SGR escape sequences — 16-color, **iCE**, **256-color** (`38;5;n`), and **24-bit truecolor** (`38;2;r;g;b`). UTF-8 block/box art is auto-detected and mapped to CP437. |
| **BIN** | `.bin` | Raw character+attribute pairs; width from SAUCE (`BinaryText`). |
| **XBIN** | `.xb` `.xbin` | Full XBIN: custom 16-color palette, embedded font, and RLE compression. |
| **TundraDraw** | `.tnd` | 24-bit truecolor binary stream. |

The window shows the art at the left (the wheel zooms, a drag moves it) and how it comes in at the right:

- **WIDTH**: `8PX`, or `9PX` as a VGA screen had it (box-drawing characters stay joined).
- **ASPECT**: `SQUARE`, or `DOS 1.2`, taller as on an old screen.
- **SCALE**: `1X` to `4X`. Tick the box beside them to type another, up to 8.
- **INTO**: a new document, a new layer, or the selection (when there is one).
- **USE**: `ITS OWN FONT` and `ITS OWN COLORS`, when the file has them (an XBIN can). The art is drawn with them, and they go into your fonts (`FONTS/ANSI Imports/`) and your palettes. Take a tick off for the standard font or the standard 16 colors.
- **PART**: tick `ONLY A REGION`, then drag a box on the picture.

The height of a cell follows the file's SAUCE record: `IBM VGA` is 8×16, `VGA50` / `EGA43` 8×8. **RESET** puts every option back.

### Opening text art (**File → Open**)

**File → Open** opens `.ans` `.xb` `.xbin` `.bin` `.tnd` `.asc` `.nfo` `.diz` and `.txt` as **text**: a new document holding one editable TEXTMODE layer, sized to the art, instead of pixels. C=64 **PETSCII** opens the same way: a `.seq` file (40 columns, as a C=64 prints it) and a **Petmate** `.petmate` file (its screens stacked one under the other, in its upper or lower case set) become a PETSCII layer in the C=64 font and colours. So do the Ataris' `.vt52` (ST) and `.ata` (400 / 800), see *VT-52* and *ATASCII* in Ch. 7. Choose the **TEXTMODE** filter in the dialog to list only these; **ALL SUPPORTED** lists them with the images. The same happens when you open one from the command line (`./DRAW.run artwork.xb`), drop one on DRAW, or open one from the Browser. A very long text file opens cut to the most rows a TEXTMODE layer holds, and DRAW says so.

The Browser and the file dialogs show these files as **thumbnails**, and the preview pane shows them too. Each is drawn from the file's top 100 rows at most, so a 100,000-line `.txt` previews as fast as a short one. The pictures are shrunk smoothly (antialiased), so the text stays readable.

### Saving text art (**File → Save**)

A document opened from text art saves back as text art: **Ctrl+S** writes the TEXTMODE layer to the same file, in its format. This works while you are typing in the layer too. The **.draw sidecar** setting does not apply here, because the text file holds everything the layer has.

- `.ans`: ANSI with a SAUCE record.
- `.asc`: plain text with a SAUCE record.
- `.bin`: Binary Text with a SAUCE record.
- `.xb`: XBIN, with the layer's palette and its font (when the font is 8 pixels wide) and a SAUCE record.
- `.seq`: C=64 PETSCII, the codes a C=64 prints the screen with.
- `.vt52`: an Atari ST's text with its color codes.
- `.ata`: ATASCII, the codes an Atari 400 / 800 prints; the colors stay in the `.draw`.
- `.petmate`: a Petmate project with one screen, its character set and screen colour; cells on another background are written in reverse.
- `.txt`, `.nfo`, `.diz`: plain text. They get a SAUCE record only when the layer has one, because the file came with it or you used EDIT SAUCE.
- `.tnd`: DRAW cannot write TundraDraw. Ctrl+S asks for a name, with `.ans` filled in.

**Save As** shows every file DRAW can save: `.draw` projects, pictures and, when the document has a TEXTMODE layer, text art. The button beside the name shows one kind only. A name typed without a type stays a `.draw` in a `.draw` document, becomes `.ans` with a TEXTMODE layer in hand, and `.png` otherwise. Type a name ending in one of the types above. If the document has other layers, they are not in the text file. The status line says so; save a `.draw` to keep them.

To get text art as **pixels** instead, use **File → Import ANSI…** (above).

### Exporting ANSI (**File → Export ANSI…**)

The picture becomes **half-block** ANSI: each character shows two pixels, one above the other. Your picture is left of the yellow line and the ANSI right of it; drag the line to compare.

| Row | Choices |
| --- | --- |
| **FROM** | `CANVAS` (all that shows), `LAYER` (the current one), `SELECTION` (it starts here when there is one) |
| **COLORS** | `16`, `ICE` (16 backgrounds too), `256`, `24-BIT`. It starts on what the picture needs |
| **COLUMNS** | `40` `80` `120` `132` `160`, or tick the box and type a number. It starts as wide as your picture |
| **CELLS** | `1 CELL = 8PX`, like a text screen, or `1PX = 1 CELL`: every pixel a column |
| **FONT** | `VGA 8X16`, or `VGA 8X8` for twice the rows |
| **ENCODE** | `DOS CP437` for ANSI viewers and BBSes, or `UTF-8` for a terminal of today (`cat picture.utf8ans`) |

A DOS file ends with a **SAUCE** record (its size and font). UTF-8 files have none, and every line ends with a color reset. A TEXTMODE layer goes out as UTF-8 the same way: Export As, a name ending in `.utf8ans`.

### Sixel pictures (**File → MORE EXPORTS → EXPORT SIXEL…**)

<!-- films: 10.10 -->
<a href="https://youtu.be/bTAREOYWdU8" title="Sixel, pixels in a terminal"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Sixel, pixels in a terminal](https://youtu.be/bTAREOYWdU8)
<!-- /films -->

Sixel is how terminals show real pixels: a DEC VT340 from 1987, and today xterm, foot, WezTerm, Windows Terminal, Konsole and others. `cat picture.six` shows the picture in the terminal.

The menu entry opens the **EXPORT** window (Ch. 27) with SIXEL picked; it is on the tab TEXT. The picture there shows what the terminal will get, and the line under it the size of the file.

| Control | What it does |
| --- | --- |
| **COLORS** | 2 – 256; a VT340 has 16. Fewer make a smaller file |
| **DITHER %** | 0 – 100: how much it mixes its colors where the picture has more |
| **SEE-THROUGH** | See-through pixels stay the terminal's background |
| **FIT TO** | The caller's screen in letters: 80X24, 80X25, 80X50, 132X24, or OWN with your own numbers. The picture is made as large as fits, its shape kept. OFF: **SCALE** says how large |
| **LETTER** | How many pixels a letter has on that screen. 8X16 is usual, 8X8 is an 80X50 screen, 10X20 a real VT340 |
| **A ROW FOR THE PROMPT** | The last row stays free, so the screen doesn't scroll and cut off the top of the picture |
| **EVEN PIXELS** | Made larger only 2, 3 … times, so every pixel is the same size. The picture can come out smaller than the screen |
| **SCALE** | With FIT TO off: each pixel 1 – 8 times as large |

With FIT TO on, the preview is the caller's whole screen with the picture and the prompt on it, and the line below says how many letters the picture covers. DRAW remembers the last choice.

Sixel files (`.six`, `.sixel`) open like any picture (**View → MODEM PREVIEW** then plays them as they came in), also when they sit in the middle of other terminal output. From the command line: `DRAW art.png --export art.six --export-set COLORS=16 --export-set DITHER=60 --export-set SCALE=2`, or for a terminal `--export-set FIT=80X24` (with `LETTER=8X16`, `PROMPT=0` for no free row, `EVEN=1`).

> 💡 **Round-trip tip:** `1PX = 1 CELL` keeps every pixel but renders ~8× larger in a terminal/viewer; `1 CELL = 8PX` maps 8×16-pixel blocks to one cell, so exported terminal art re-imports at its original size.

<div class="page-break"></div>

## Extract Images — Sprite Sheet Decomposition

<!-- films: 10.04 -->
<a href="https://youtu.be/sgI2s-_r1m4" title="Cut a sheet into sprites"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Cut a sheet into sprites](https://youtu.be/sgI2s-_r1m4)
<!-- /films -->

> 🎯 **Goal:** Extract sprites from sheets or compositions.

**File → Extract Images…** cuts a finished picture into separate PNG files. The picture is at the left with a box round every file it is going to make, so you see the result before anything is written.

| Setting | What it does |
|---|---|
| **FROM** | **PIECES HERE**: every piece of this layer that touches nothing else. **ALL PIECES**: the same for the whole picture, all layers together. **LAYERS**: one file a layer, cut to what is on it. **LAYERS AS SEEN**: a layer's place, cut from the whole picture. |
| **BEHIND** | **TRANSPARENT**, or the **FG** / **BG COLOR**: that color then does not count as a piece, and goes behind each one. |
| **AT LEAST** | Pieces smaller than this are left out. Their boxes turn grey. |
| **FOLDER** | Where the files go. It is made when it is not there. |
| **NAME**, **THEN** | What every file name begins with, then **A NUMBER** (from **FIRST** on) or **THE LAYER'S NAME**. Two pieces with the same name get `_2`, `_3`. |
| **ADD SIZE, PLACE AND BLEND MODE** | Puts them in the name (`_16x16@32x0_NRM`), to put the pieces together again somewhere else. |

Under **WHAT IT MAKES** is how many files, the first name, and how many of them are there already and will be written over. **EXTRACT** writes them; then the same button opens the folder. `Esc` stops a long one. Your settings are kept in the `.draw` file.

There is a related command, **Extract From Grid…**, which slices a regular grid (e.g., 16×16 cells) into named PNGs — perfect for tilesets — and **Extract To Layers From Grid…**, which adds every cell as a named *layer* to the picture you have open. Both use the grid as it is set now, so set its size first.

<div align="center">
  <img src="images/ch10-extract-images.png" alt="Chapter 10 - Extract Images" style="max-width: 5.0in; width: 80%; height: auto;" />
</div>

---

➡️ Next: [Chapter 11 — Canvas & View Controls](11-canvas-view.md)

---

## Draw kits: share your brushes, palettes and presets

<!-- films: 5.06 -->
<a href="https://youtu.be/FFvyqaM5nUE" title="Share your brushes in a kit"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Share your brushes in a kit](https://youtu.be/FFvyqaM5nUE)
<!-- /films -->

A kit is one `.zip` with things of yours in it: palettes, brushes, patterns, gradients, fonts, text styles, themes and more. Use **File → INSTALL KIT…** and **File → MORE EXPORTS → EXPORT KIT…**, or the Command Palette (`?`).

- **Export Kit** lists what you have, by kind. Tick a whole kind or open it and tick things; **FIND** narrows the list, and **ALL** / **NONE** then take only what is listed. Give the kit a name, and a picture if you like (**USE CANVAS** takes the one you have open).
- **Install Kit** opens a kit and lists what is in it before anything is written. Something you already have waits for your choice: **OVERWRITE**, **SKIP** or **KEEP BOTH** (the new one gets a `(2)`). Untick what you do not want.

A kit can only write into DRAW's own folders for these things. On the command line, `--kit-install` skips what you already have.
