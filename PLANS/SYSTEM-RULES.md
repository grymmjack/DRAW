# SYSTEM RULES - make the SYSTEMS presets behave like the machines

Branch `system-rules`. Research 2026-12-13 (Rick: "clone multipaint and see if we can
make some of our systems have rules and attributes and things that make them more
authentic"; "also we could check grafx2 ... which has attribute constraints as well").

Status: **steps 1-5 of section 8b are built and in main** (`CORE/SYSRULES*`, `GUI/SYSLEGAL`), the exports of
step 8 came with the EXPORT dialog (`PLANS/EXPORT-DIALOG.md`). Not built: rules for NES / Genesis (6), Apple ][ hires (7).

## 1. What DRAW has today

A SYSTEMS preset (`ASSETS/PRESETS/NEW-IMAGE/SYSTEMS/*.nip`, the NEW IMAGE dialog's
SYSTEMS tab) sets up a canvas: size, palette, 1x1 or 2x1 pixels, a grid, and the
start tool / font / TEXTMODE settings. Nothing stops the art from breaking the
machine's rules: a ZX SPECTRUM canvas takes 16 colours in one 8x8 cell, a C=64
MULTICOLOR canvas takes any colour on any wide pixel, an AMIGA canvas takes any of
16.7 million colours with anti-aliasing. The picture looks retro and could never have
been shown on the machine.

The one place DRAW already enforces a machine is the TEXTMODE layer (a cell =
character + FG + BG, PETSCII background modes FREE / ONE / ECM, iCE colours). Its
half-block mode is also the model for this work: every drawing tool paints pixels as
usual, and at commit the stroke is turned into cells (section 5).

## 2. Sources

| | Multipaint | GrafX2 |
|---|---|---|
| Where | `~/git/multipaint/multipaint/*.pde` - the source zip `mpsource_08_06_2026.zip` from multipaint.kameli.net (Multipaint 2026.1, v. 8.6.2026; there is no public repo) | `~/git/grafx2` - gitlab.com/GrafX2/grafX2, `90d4d14` (2026-10-13) |
| Language | Processing (Java), 21k lines | C |
| Licence | **none stated** | **GPL-2** |
| Use for DRAW (MIT) | Read for the rules, copy no code | Read for the rules, copy no code |

Hardware rules are facts; both tools are references for them and for what users
expect. DRAW's code is written from the rules.

## 3. How the two editors do it

### 3.1 The model

- **Multipaint stores video memory, not pixels.** `g_map` is an emulated screen:
  bitmap bits per pixel (or bit pairs for multicolour), ink / paper (or slot colours)
  per cell, and the screen-wide colours (border, background, background 2 / aux) in
  fixed slots. Attributes are stored per 8x1 row, so one model covers 8x8 cells
  (write all 8 rows) and MSX 8x1 cells. The picture can never be illegal, so there is
  nothing to check. A mode family (`g_multic`) picks the storage: 1-bit + attributes,
  multicolour slots, chunky, bitplanes.
- **GrafX2 stores ordinary indexed pixels** and enforces the rule in the per-mode plot
  function every pixel goes through (`Display_pixel`, after the effects pick the
  colour). It reads the cell's colours back from the pixels around it. Only five modes
  keep attributes in layers (C64 FLI, CPC Mode 5, CPC Rasters, Apple II HGR / DHGR).

### 3.2 A colour that does not fit (the cell already has its maximum)

Both editors agree:

> **The colour under the pointer is replaced across the cell.** Painting colour C over
> a pixel showing colour A, in a cell already holding its maximum, turns every A pixel
> in that cell into C.

Neither refuses the stroke (exceptions: Multipaint refuses to paint over the
background slot in multicolour, GrafX2 CPC Mode 5 draws nothing when no ink matches)
and neither picks the least-used colour. Details:

- **Spectrum BRIGHT** (ink and paper share one bright bit): adding a colour of the other
  brightness turns the whole cell to that brightness. Black is the same colour bright
  or not (both tools).
- **C64 / Plus/4 / VIC-20 multicolour:** the screen-wide colours (background, Plus/4
  background 2, VIC-20 border + aux) are always free to use; per-cell slots fill first
  free; when full, the slot under the pointer is recoloured. Multipaint then merges
  duplicate slots.
- **Game Boy Color / Mega Drive** (sub-palettes per tile, GrafX2): the tile is moved into
  the sub-palette of the new colour, each pixel keeping its index within it.
- **Multipaint's Ctrl ("force")**: hires - fill the cell with the pen; multicolour - put
  the pen in a free slot and move the background pixels onto it.
- **Fill / brushes / shapes:** both run every pixel through the same rule (raster order,
  so results depend on order). Multipaint paints filled multicolour shapes in
  background first, then the pen, to free slots.

### 3.3 Checking and converting

- **Multipaint converts.** Loading a PNG / JPG and every mode switch run the same
  importer: quantise to the hardware's colour steps, pick the palette from a histogram,
  then per cell keep the most common N colours (2 hires, 4 multicolour), fill the cell
  with the most common and replot the rest through the rules. C64 multicolour tries all
  16 backgrounds and keeps the one with least error.
- **GrafX2 checks.** Turning a mode on paints each offending pixel in a marker colour on
  a second layer. It does not fix the picture (except MSX: clashing pixels move to a
  sprite layer). Apple II HGR / DHGR are converted (bit patterns).
- **Neither shows clashes live** - the picture is either always legal (Multipaint) or
  fixed silently as you draw (GrafX2).

### 3.4 Other authenticity

- **Palette precision:** Multipaint's RGB sliders snap to the hardware's levels per gun:
  CPC 3 (27 colours), Atari ST 8 (512), Amiga / CPC+ 16 (4096), ULAplus 8/8/4, ZX
  Next 8, VGA 64. "Palette bag" machines (EGA 64, Sam Coupe 128) pick from a fixed list.
  GrafX2 only has a generic RGB scale.
- **Pens that only some slots can use:** VIC-20 colours 8-15 are background-only
  (Multipaint refuses them as a pen, "Cannot use this color as pen"); Spectrum border
  0-7 only.
- **Aspect:** Multipaint's preview window draws the border and scales to the real
  machine's aspect (P / N / 1 keys = PAL / NTSC / square; C64 0.937, MSX 1.138, VIC-20
  0.809, ST 0.833). GrafX2 sets no aspect for constrained modes.
- **Border:** Multipaint keeps a border colour per picture and shows it in the preview.
- **Per-line limits:** Multipaint warns (red marks beside the scanline) when a line uses
  too many colours (CPC no-limit 4, Atari 8-bit). GrafX2 has real per-line rasters (CPC
  Mode 5: inks per line and per 48 px; CPC Raster: spans of 32+ px on 8 px boundaries;
  C64 FLI: background per line, screen RAM per 4x1).
- **Native files:** Multipaint writes them through small BASIC-like scripts
  (`data/*.txt`): C64 Art Studio / Koala / OCP / PRG viewer, ZX SCR / TAP, MSX SC2 / COM,
  Plus/4 Botticelli / PRG, CPC BIN / DSK, ST Degas PI1, Amiga IFF, VIC-20 PRG, ZX Next NEX
  / NXI / SL2. PRG / TAP / COM exports carry a viewer stub, so the file runs on the
  machine. GrafX2 reads / writes C64, CPC, Thomson, Apple II, MSX formats, and keeps the
  mode in GIF / TIFF.

## 4. The rules for DRAW's systems

What each SYSTEMS preset would enforce. "M" / "G" = Multipaint / GrafX2 has this mode.

| Preset | Rule | Cell / colours | Screen-wide colours | Palette | Prior art |
|---|---|---|---|---|---|
| ZX SPECTRUM | CELL | 8x8, 2 (ink + paper), one BRIGHT for both; black = black | border (0-7) | 16 fixed (15 unique) | M, G |
| C=64 HIRES | CELL | 8x8, 2, any of 16 | border | 16 fixed | M, G |
| C=64 MULTICOLOR | CELL + slots | 4x8 wide px, 3 per cell | background, border | 16 fixed | M, G |
| VIC-20 | CELL + slots | hires 8x16, 1 pen 0-7 / multi 4x16, 1 pen 0-7 | background (0-15), border (0-7), aux | 16 fixed, 8-15 background-only | M |
| MSX | CELL | **8x1**, 2 | (border) | 16 fixed, 0 = transparent | M, G |
| AMSTRAD CPC | PALETTE | mode 0: 16 pens / mode 1: 4 / mode 2: 2 | border | N of 27 (3 levels per gun) | M |
| ATARI ST LOW / MED / HIGH | PALETTE | 16 / 4 / 2 | - | N of 512 (8 levels; STE 16) | M |
| AMIGA LORES / WORKBENCH | PALETTE | 2-32 (1-5 bitplanes) | - | N of 4096 (16 levels) | M |
| CGA / EGA / VGA / SVGA | PALETTE | CGA 4 fixed sets; EGA 16 of 64; VGA 256 of 262144 (64 levels) | (border) | | M |
| GAME BOY | PALETTE | 4 shades | - | 4 fixed | - |
| NES | SUBPAL | 16x16 attribute area uses 1 of 4 background sub-palettes (3 colours + shared backdrop) | backdrop | 4 x 3 of the 54-colour master | (M declared, not done) |
| GENESIS (Mega Drive) | SUBPAL | 8x8 tile uses 1 of 4 sub-palettes of 15 + transparent | - | 61 of 512 (8 levels) | G |
| SNES | SUBPAL | 8x8 tile, 1 of 8 sub-palettes of 15 (4bpp BG) | backdrop | of 32768 (32 levels) | - |
| APPLE ][ LORES | PALETTE | 40x48 blocks, 16 | - | 16 fixed | - |
| APPLE ][ HIRES | SPECIAL | 7-pixel byte shares a palette bit; colour from bit patterns (fringing) | - | 6 | M (preview), G |
| ATARI 2600 | LINE | playfield 40 px a line, colours change per line | background per line | 128 | - |
| ATARI 400 / 800 | LINE / PALETTE | 4 (mode 15) per line | | of 128 / 256 | M (experimental) |
| BBC MICRO | PALETTE | mode 1: 4 / mode 2: 8 (+ flash) | - | 8 (+8 flashing) | M (not in menu) |
| TELETEXT | TEXTMODE-like | cell mosaics, colour set by control characters on the row | - | 8 | - |
| MAC CLASSIC | PALETTE | 1 bit | - | black / white | - |
| PICO-8 / TIC-80 | PALETTE | 16 | - | 16 fixed (TIC-80 editable 24-bit) | M |
| C=64 / PET PETSCII, ANSI | TEXTMODE | already enforced by the TEXTMODE layer | | | |

Rule kinds, so a preset can say what it needs without new code per machine:

- **CELL** - `CELL=8X8`, `CELL_COLORS=2`, `CELL_PENS=0-7` (which palette entries a
  cell may hold), `BRIGHT=8` (Spectrum: entries n and n+8 are one colour at two
  brightnesses; a cell's colours share one), `SHARED=BG,BORDER,AUX` (screen-wide
  colours a cell may use freely, on top of its own), `SHARED_PENS=...`.
- **SUBPAL** - `TILE=16X16`, `SUBPALS=4`, `SUBPAL_SIZE=4`, `SUBPAL_SHARED=0` (entry 0
  of every sub-palette is the backdrop).
- **PALETTE** - `COLORS=16`, `MASTER=CPC27` or `LEVELS=8` (per gun), so the palette
  editor and the colour picker snap to what the machine can show.
- **LINE** - `LINE_COLORS=4` (warn / enforce per scanline).
- **SPECIAL** - a named rule with its own code (Apple II HGR, later FLI / rasters).

## 5. How DRAW would enforce it

### 5.1 Where: the stroke's commit, as TEXTMODE half-blocks do

The tools keep drawing pixels. The pixel record subs (`HISTORY_record_shape_common`,
`_line`, `_polyline`, `_fill`, `_brush` - brush, dot, spray, eraser, smart shapes,
MyPaint) already call `TM_hb_commit%(layerSlot, beforeImg, label)` first; a second
call, `SYSR_commit%`, would do the system's rule the same way:

1. Diff the layer against `beforeImg`, find the cells the stroke touched.
2. Per touched cell: the colours the stroke brought in, the colours it painted over,
   and the cell's other colours. If the cell is over its limit, apply the rule
   (5.2), changing the cell's other pixels.
3. One undo step for stroke + fix-up (the history record that follows takes the
   fixed-up image).

The live look follows `TM_hb_live_tick`: while the button is held the touched cells
are fixed up each frame, so what you see while drawing is what you get.

Unlike both editors, DRAW would resolve per **stroke**, not per pixel in raster order,
so a fill or a brush stamp gives the same result whatever order it drew in.

Colours in a ruled document: every written colour snaps to the system's palette
(nearest), so anti-aliasing, opacity and blend modes cannot add colours the machine
does not have. Effects and transforms that make new colours either snap or are
refused, as TEXTMODE refuses effects (`TM_keeps_cells%`).

### 5.2 The rule when a cell is full

Default, matching Multipaint and GrafX2: **the colour the stroke painted over is
replaced by the stroke's colour across the cell.** If the stroke covered several
colours, the one it covered most. Spectrum: then the cell's brightness follows the
stroke (black exempt). Multicolour: shared colours never count against the cell's
slots, and a slot that ends up unused is freed.

### 5.3 Seeing the rules

- **Cell grid** in the cell size (the presets already show an 8x8 grid; MSX should be
  8x1, C=64 multi 4x8 in wide pixels).
- **SHOW CLASHES** overlay: the cells that break the rules, outlined - live, on any
  document of the system (rules on or off), rendered as an overlay after the scene
  cache like the other per-frame overlays. Neither editor has this; it is what makes
  "rules off, check later" workable.
- **Palette strip** shows the system's colours only; pens a cell cannot use (VIC-20
  8-15) are marked.
- **BG / BORDER / AUX chips** for the screen-wide colours, in the system's bar.
- **Border + aspect** in the Preview panel: the border colour around the picture and
  PAL / NTSC / square aspect.

### 5.3a The system on screen, and the switch (Rick 2026-12-13)

"we would also want to show constraints in the title and in the menu bar next to the
last menu bar item ... [ZX SPECTRUM] [AMSTRAD CPC] [C64-MODE(whatever)] [BBC
MICRO(whatever)] ... clicking that would toggle it on/off - so that the system could
be used, but then deviated from also - the new image dialog should also explain the
rules and constraints, as well as allow them to be ignored or followed."

- **Menu bar chip** beside the last menu bar item (AUDIO; the seasonal emoji chip sits
  just left of it - the two share that end of the bar, `MENUBAR` geometry already makes
  room for one chip there, `SEAS_CHIP_W`). Text = the system and its mode:
  `[ZX SPECTRUM]`, `[AMSTRAD CPC MODE 0]`, `[C=64 MULTICOLOR]`, `[BBC MICRO MODE 2]`.
  Lit = the rules are on; dim = the document uses the system but the rules are off.
  **Click toggles** the rules on / off for the document, so you can follow the machine,
  step outside it, and come back (turning them back on with clashes present goes
  through D6: convert / mark / ask). Hidden for a document with no system. Its tooltip
  says the rules in words. A narrow window shortens it (`[ZX]`, `[CPC 0]`) before the
  menu bar collapses items.
- **Title bar:** `DRAW 3.x - picture.draw [ZX SPECTRUM]`, and `[ZX SPECTRUM - RULES OFF]`
  when off (the title is set in `TITLE_check`).
- **NEW IMAGE dialog, SYSTEMS tab:** the selected system's rules spelled out, written
  from the preset's rule keys (e.g. "8 X 8 CELLS, 2 COLOURS EACH. INK AND PAPER SHARE
  ONE BRIGHTNESS. BORDER: 8 COLOURS."), and a **FOLLOW THE RULES** checkbox (default
  on). Off = the same canvas, palette and grid, with the rules off: the chip shows the
  system, dim, and one click turns them on later. Kept in the preset as `RULES=1/0`.
- This settles D9 (where the switch lives) and makes the switch ON / OFF per document;
  D1 is then what ON means (fix up as you draw, or show clashes).

### 5.4 Making a picture legal

**Image > MAKE LEGAL FOR <SYSTEM>** (and on import, and when a system is switched on
for an existing picture): per cell, map to the palette, keep the N most common
colours (by pixel count, weighted by error), replot the rest to the nearest kept
colour. C=64 multicolour tries every background and keeps the least error; the CPC /
ST / Amiga palettes are chosen by histogram at the hardware's levels first. This is
the same shape of job as `GUI/TEXTCONV`'s picture -> PETSCII matcher and can share its
OKLab distance and its dialog (preview, dither options).

### 5.5 Layers

The machine shows one screen. Options (decision D2):
- **(a) Rules per layer** - each layer is kept legal on its own. Simple; correct when
  the art is on one layer; stacked layers can still combine into an illegal screen.
- **(b) Rules on what you see** - enforcement changes the layer you draw on so that the
  visible composite stays legal; SHOW CLASHES checks the composite.
- **(c) (a) for enforcement, (b) for SHOW CLASHES and export** - recommended: the
  overlay tells you when the stack breaks the rules, export makes it legal.

### 5.6 Storing it

The document keeps its system and rule settings (a `.draw` section, like TEXTMODE's)
plus the screen-wide colours (background, border, aux). The `.nip` presets get the
rule keys from section 4. A document can have its rules turned off and on.

## 6. What DRAW would add over both

- Live SHOW CLASHES overlay (neither has it).
- Per-stroke resolution (order-independent fills and stamps).
- Rules defined as data in the `.nip` presets, not code per machine.
- The existing TEXTMODE, palette, Preview and TEXTCONV machinery reused.

## 7. Phases

1. **Rule model + check.** `CORE/SYSRULES` pure (`SYSR_`, unit-tested): parse rule
   keys, per-cell colour count, clash test, the cell fix-up of 5.2, make-legal per cell.
   `.nip` keys for ZX SPECTRUM, C=64 HIRES / MULTI, MSX, VIC-20. SHOW CLASHES overlay.
2. **Enforcement** at commit + live, palette snapping, one undo step, the BG / BORDER
   chips. QA test per system.
3. **MAKE LEGAL** dialog (shares TEXTCONV's), on import and on switching a system on.
4. **PALETTE rules:** hardware levels in the palette editor / colour picker (CPC 27, ST
   512, Amiga 4096, EGA 64, VGA), colour count limits.
5. **SUBPAL** systems: NES, Genesis, SNES, Game Boy Color.
6. **Preview:** border + machine aspect.
7. **Native exports:** ZX `.scr`, C64 Koala / Art Studio, MSX `.sc2`, Degas `.pi1`
   (DRAW already writes ILBM / IFF), then the runnable PRG / TAP viewers.
8. **SPECIAL:** Apple II HGR, per-line rules (Atari 2600 / 8-bit, CPC rasters), C64 FLI.

## 8. Decisions for Rick (the field kit)

The field kit (an artifact with screenshots) asks these; the numbering matches it.

- **D1 Enforcement style** - fix up as you draw (5.2), only show clashes, or a
  per-document RULES switch: ENFORCE / SHOW / OFF.
- **D2 Making a cell legal** - most common colours (Multipaint) or least colour error
  (or dithering options). Prototype on Rick's emoji (section 9).
- **D3 Layers** - 5.5 (a), (b) or (c).
- **D4 Anti-aliasing, opacity, blends** in a ruled document - snap to the palette, turn
  them off, or anti-aliasing off and snap the rest.
- **D5 Which systems first** - phase 1 list (Apple II HGR is one of the choices).
- **D6 Switching rules on for existing art** - convert (Multipaint), mark clashes
  (GrafX2), or ask with a preview.
- **D7 Border + aspect preview** - in the Preview panel, on the canvas too, or not.
- **D8 Native file exports** - which formats, and the runnable PRG / TAP viewers.
- **D9 Where the switch lives** - **decided by Rick:** a `[SYSTEM]` chip in the menu bar
  (click = rules on / off), the system in the title, and FOLLOW THE RULES + the rules
  in words in the NEW IMAGE dialog (5.3a).

## 8a. Rick's answers (2026-12-13)

| | Answer |
|---|---|
| D1 | **Both:** the `[SYSTEM]` chip turns the rules on / off per document; on = fix up as you draw, and SHOW CLASHES outlines what breaks them |
| D2 | **Least colour error** for making a cell legal |
| D3 | **Enforce per layer, check the composite**; export makes it legal |
| D4 | **Anti-aliasing off, snap the rest** (opacity, blends, effects) to the palette |
| D5 | **All of them:** ZX, C=64 hires + multi, MSX, VIC-20, CPC, Amiga, NES, Atari ST, Game Boy, Genesis, Apple ][ hires |
| D6 | **Ask, with a preview** (the MAKE LEGAL dialog) |
| D7 | **On the canvas:** "just change the apron color for the border" - the system's border colour is the apron (`CFG.CANVAS_APRON_COLOR`'s area) while the document shows; aspect in the Preview |
| D8 | **All:** ZX .scr + .tap, C=64 Koala + Art Studio + .prg, MSX .sc2, Atari ST .pi1, CPC .scr |
| D9 | **Menu bar chip** (+ the title + NEW IMAGE, 5.3a) |

## 8b. Build order

1. `CORE/SYSRULES` pure (`SYSR_`): rule keys, cell check, stroke fix-up (5.2), make
   legal by least error; unit test `QA/unit/sysrules-unit.bas`. CELL systems first: ZX,
   C=64 hires / multi, MSX, VIC-20.
2. Document state: the system + rules on / off + BG / BORDER / AUX, kept in the `.draw`;
   the `.nip` rule keys; the `[SYSTEM]` chip, the title, the apron as border; NEW IMAGE's
   rules text + FOLLOW THE RULES.
   **Done (2026-12-13):** `CORE/SYSRULES-DOC` (`SYSD_`): the document's keys as a key blob
   (`SYSR_kv_*`), the `drSy` chunk (`SY01` + the keys), reset in the three creation paths;
   `.nip` keys `SYSTEM=` (the chip's name), `SYSTEM_SHORT=` (narrow bar), `RULES=1/0`,
   `BG_PEN=` / `BORDER_PEN=` / `AUX_PEN=` (palette entries) and the rule keys, in
   `NEWIMG_SPEC.sysKeys` (written / saved over like the canvas keys); ZX, C=64 hires /
   multicolor, VIC-20 and MSX presets carry them. The chip sits right beside the last root
   (the seasonal emoji left of it), lit = rules on, tooltip = the rules in words; the title
   tag; the apron = `BORDER_PEN`'s colour; actions 3040-3043 (rules on / off, border /
   background / aux = the FG colour's entry); NEW IMAGE: a section under CANVAS named for
   the system with FOLLOW THE RULES and the rules in words. QA `system-rules.sh`, dump
   lines `SYSD` and `NEWIMGS`. Not yet: chips for BG / BORDER / AUX in a bar (the commands
   do it), the short preset key `SUBPAL TILE=` will need another name (`TILE=` is the
   SYSTEMS tab's).
3. Enforcement at the stroke's commit + live; anti-aliasing off and colours snapped;
   SHOW CLASHES on the composite.
   **Done (2026-12-13):** `CORE/SYSRULES-EDIT` (`SYSE_`). `SYSE_commit` sits after the
   TEXTMODE half-block hook in the five pixel record subs (`TOOLS/HISTORY`): it diffs the
   layer against the tool's before-image, takes the cells the stroke touched and runs
   `SYSR_cell_fix%` on each; every pixel of a touched cell snaps to the palette (alpha
   under half = clear), so AA / opacity / soft edges add no colours (D4). One undo step
   (the record stores the fixed-up image). Live: `SYSE_live_tick` beside `TM_hb_live_tick`
   (brush / eraser / dot / spray / MyPaint) fixes the cells each frame, remembering the
   pixels the fix wrote (`SYSE_FIXF` / `SYSE_FIXV`) so they don't count as the stroke;
   canvases over 1M px fix at the commit only. Per layer: image / symbol parent / AI
   layers (TEXTMODE layers are text). SHOW CLASHES: View > SYSTEM CLASHES (action 3044,
   cfg `SYSTEM_SHOW_CLASHES`, default on, works with the rules off too) flattens the
   layers after the scene was redrawn (at most 4x a second while a button is held) and
   outlines the cells with a colour the palette lacks or that break the rule, in
   `PANEL_warning_fg`, after the scene cache, clipped to the work area. QA
   `system-rules-enforce.sh`, dump line `SYSC clashes stale show`.
   **Clear pixels (Rick 2026-12-13, "go with what you suggested"):** a cell counts the
   colours you see. A clear pixel of a layer shows what is behind it (the layers under it,
   kept for the stroke in `SYSE_behind&`, else the paper = `BG_PEN`, else no colour) and
   that colour counts, but it is never copied up: the fix-up recolours only the layer's own
   pixels and the colours behind go to the engine as stroke pixels (never the one
   replaced). A half-clear pixel (soft edge, gradient to clear) is blended over what is
   behind and snapped. SHOW CLASHES counts clear-all-the-way-down as the paper. NEW IMAGE:
   a system document's background fill is the `BG_PEN`, else the palette's nearest to the
   fill asked for (`SYSE_new_doc_bg` - a config BG the ZX lacks made every cell a clash).
   The apron colour by drag + drop: a palette strip chip dropped on the apron sets
   `BORDER_PEN` (system picture) or `CANVAS_APRON_COLOR` (any other; saved) -
   `SYSE_strip_drag_tick`, named in the chip's tooltip.
4. MAKE LEGAL dialog (on import, on turning rules on with clashes, Image menu). **Done
   2026-12-13** (`GUI/SYSLEGAL`, action 3045): BEFORE / AFTER panes with the clash cells
   outlined and counted (`SYSE_clashes&`, shared with SHOW CLASHES), CURRENT LAYER / EACH
   LAYER (visible pixel layers bottom to top, each over what is behind it), DITHER NONE /
   ORDERED (4x4 Bayer, only colours the palette lacks). The engine `SYSE_legal_img&`: clear
   pixels show what is behind (kept, counted - `SYSR_cell_legal_fx` holds them in the set
   when the rules allow), half-clear blended over it, every pixel snapped, a breaking cell
   to the least-error set (D2). The preview works on copies swapped into the layers while
   `LAYERS_flatten&` runs; OK copies them in, one undo (a group for 2+ layers). Opens by
   itself after the [SYSTEM] chip turns the rules on over clashes, and after IMPORT IMAGE
   into a rules-on picture that now clashes. QA `system-rules-legal.sh`.
5. PALETTE systems: CPC, Atari ST, Amiga, Game Boy (colour counts, hardware levels).
   **Done 2026-12-13:** rule keys `COLORS=` (on screen at once) and `LEVELS=` (a gun's
   levels; unset = a fixed palette) make `SYSR_KIND_PALETTE` (CELL wins when both);
   pure `SYSR_level%` / `SYSR_level_rgb~&` / `SYSR_on_levels%`, `SYSR_keep_colors$` (the
   k entries with the least total error: greedy, most used first) and
   `SYSR_median_cut%` (median cut + 4 Lloyd rounds, at the levels). Presets: CPC
   `COLORS=16` (its 27-colour strip is the master), ST LOW / MED `COLORS=16 / 4
   LEVELS=8`, ST HIGH `COLORS=2`, Amiga LORES `COLORS=32 LEVELS=16`, Workbench
   `COLORS=4 LEVELS=16`, Game Boy `COLORS=4`. Glue: `SYSE_pal_fix%` (the stroke: snap,
   a new colour taken while the picture shows fewer than COLORS - counted on the
   composite before the stroke, `SYSE_pal_used`, kept for the stroke - else the
   nearest shown), `SYSE_pal_keep$` (SHOW CLASHES / MAKE LEGAL: entries on the levels,
   at most COLORS, by least error; 8 x 8 blocks), `SYSE_pal_choose%` + `SYSE_PAL_OVR`
   (MAKE LEGAL's palette, read by `SYSE_palette%` while it works), `SYSE_new_doc_palette`
   (File > New: the strip at the levels, at most COLORS). MAKE LEGAL: PALETTE KEEP /
   NEW FROM THE PICTURE for systems with LEVELS (`SYSL_PALNEW`, starts on NEW when the
   strip misfits), swatches, OK writes the strip (`HISTORY_record_palette` in the
   group). QA `system-rules-palette.sh`, dump lines `SYSP` and `SLP`; unit
   `sysrules-unit.bas` 69.
6. SUBPAL systems: NES, Genesis.
7. Apple ][ hires (byte palette bit, fringing).
8. Exports: ZX .scr / .tap, C=64 Koala / Art Studio / .prg, MSX .sc2, ST .pi1, CPC .scr.

## 9. Prototype (2026-12-13)

A Python prototype of the CELL rule and make-legal (scratch, not DRAW code) ran on
Rick's 18 holiday emoji placed off the 8 px grid on a 256x192 screen:

- ZX Spectrum (8x8, 2 colours, one BRIGHT): **43** cells break the rules; MSX (8x1, 2
  colours): **114**. Make-legal leaves 0.
- **Most common colours** (Multipaint's import) and **least colour error** (the pair of
  colours that changes the cell least) differ visibly: least error keeps the flag's
  white stripes and the snowflake's white, most common keeps more red.
- Neither keeps the santa's red: the 7x8 hat straddles four cells and black covers
  most of each. Art drawn for a cell machine is drawn to its cells - which argues for
  SHOW CLASHES while drawing, not only a conversion afterwards.
