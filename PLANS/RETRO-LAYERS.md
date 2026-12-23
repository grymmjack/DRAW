# RETRO LAYERS - RIPscrip, teletext, new-school text

Branch `rip-teletext`. Specs: Rick's Claude Docs "RIP + teletext layers" and "RIPscrip versions /
teletext levels" (2026-12-23). Checklist: R1-R4, T1-T6, U1-U4 in `.claude/TASKS.md`.

## Decisions (Rick, 2026-12-23)

- RIP is strict: the layer exists only in a 640 x 350 document. Elsewhere its menu rows are grey
  and the tooltip says 640 x 350 is needed. RIPscrip 1.54 (+ Level 1 buttons / mouse regions).
- Teletext: Level 1.5, then 2.5. The page size is DRAW's choice: 480 x 500 (40 x 25 cells of
  12 x 20), drawing snapped to the 80 x 75 sixels.
- What a target cannot show is warned about at export, with a picture of the places.
- GNU Unifont may be shipped for missing glyphs (licence noted beside it).

## What there was

- `native/rip_script.h`: reads RIPscrip - as a terminal shows it, and as SVG shapes. Rewritten here
  with Kaleidotron's rules (Rick's, MIT): run-sliced lines, midpoint ellipses, stroke fonts, buttons.
- `TOOLS/VECTOR-RIP` (`VRP_`): .rip <-> vector layers, EXPORT RIPSCRIP (3603), preview (3604).
- `TOOLS/CODE-LAYER-RUN` (`CLAY_`): a layer made from a text, saved (`drCd`), undone and rendered.
  Every new kind is one of these: RIP 3, TELETEXT 4 (then 3D 5, SHADER 6 on their own branches).

## RIP layer - `TOOLS/RIP-LAYER` (`RIPL_`)

- **The recording is the file.** `CLAY_VALS(k)` = `RIP=` + the commands in order (`|c0F|L...`), without
  the `!` lines and the 78 column wrap - those are put in at export.
- **Tools are the vector tools' code**: a shape tool makes a scratch object, `VRP_object` writes it as
  commands, they are appended, the layer is drawn again. FG = stroke, BG = fill.
- **Tool settings are the pen.** The state in force is read from the interpreter (`rip_text 4`); a
  colour / fill / line style / write mode command is written only when it differs.
- **Colours**: 16 of the EGA's 64. A colour of the 64 the palette lacks takes an unused index (`|a`);
  any other is the nearest.
- **Forward only**: undo takes the last action back; a second one in a row is refused, with
  a status line saying why. ONE UNDO (on by default) can be turned off for DRAW's whole history.
- **Fill** = `|F` with the border colour that gives the same area; when no colour does, the status says so.
- **Spray** = one batch of `|X`, one undo step. Brush = a polyline, 1 or 3 wide. Eraser = colour 0.
- **Text** = `|@` with the 8 x 8 font or the ten BGI stroke fonts.
- **Size** in the layer row's tooltip, the status bar and the panel; with a tool, the next action's cost.
- **Level 1**: BUTTON (`|1B` style, `|1U`) and REGION (`|1M`) tools in the RIP workspace.
- **Compiler** (R4): several layers -> their composited picture -> areas, lines, floods -> replayed by
  DRAW's interpreter -> what differs patched with pixel runs until nothing does. Regions and buttons'
  hot places follow the picture. One layer: its recording as is, or COMPILED.

## Teletext layer - `native/teletext.h` (`ttx_`, pure) + `TOOLS/TELETEXT-LAYER` (`TTXL_`)

- The page: 40 x 25 cells, each a character or a 2 x 3 sixel, a foreground, a background, flash,
  conceal, double height. That picture is the truth; codes are made from it.
- **Solver**: a row at a time, left to right, by dynamic programming over the attribute state
  (alpha / mosaic, colour, background, held mosaic, contiguous / separated, flash, height). The cost
  is sixels that come out wrong. A clash is marked, with its fixes: move the change, accept
  the gap, recolour. Double-height pairs are one unit.
- SHOW CODES overlay, MANUAL mode (codes placed by hand).
- Files: edit.tf link, .tti, .t42, .bin (40 x 25); PNG / GIF (flash = 2 frames); layers = pages, of one number: a carousel.
- **2.5** on top of a legal 1.5 page: colour table, screen / row colour, side panels, non-spacing
  attributes (ETSI EN 300 706). DRCS left out.

## New-school text

- EXPORT .ans ENCODING: CP437 / UTF-8 (graphics for 01-1F and 7F, reset at each line's end, no SAUCE).
- Sixel in / out (DCS q, raster attributes, RGB / HLS registers, repeats).
- UNICODE kind of TEXTMODE layer: half, quadrant, sextant, octant, Braille cells; bins; coverage flags.

## Ids

Actions 3760-3799 RIP, 3800-3839 teletext, 3840-3859 sixel / UTF-8.
QA: `rip-*.sh`, `teletext-*.sh`, `sixel.sh`, `unicode-*.sh`; units in `DEV/vector/unit.cpp`, `QA/unit`.
