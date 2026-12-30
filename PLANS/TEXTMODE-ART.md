# TEXTMODE ART — free-cursor cell editing in the Text tool

Status: **built**, branch `textmode-art` is in main. Rick's spec was `TEXTMODE ART.md` in the repo root (git history).

PabloDraw / Moebius-style editing: a grid of character cells, a cursor that goes anywhere, typing
that overwrites, rows / columns inserted and deleted under the cursor, rectangular blocks that
move / stamp / rotate / flip, colour keys, F-key character sets, and ANSI / ASCII / BIN / PETSCII
files in and out with SAUCE.

## Decisions (Rick, 2026-12-06)

| Question | Decision |
|---|---|
| Alt+X: the spec gives it two jobs, and it is DRAW's EXIT | **Only while editing a TEXTMODE layer:** flips the block when one is selected, else swaps FG / BG. Everywhere else - the regular Text tool included - Alt+X stays EXIT. |
| Char map click in TEXTMODE | Inserts the glyph at the cursor (as today) **and** makes its row the F1-F12 set |
| CANVAS 80X25 / 80X50 / 40X25 | Resizes the canvas to cols x cell size (asks first when pixels would be cut) |
| PETSCII formats this round | `.seq` import + export, and a QB64 `.bas` loader export |
| Colour numbers | VGA order: 0 black, 1 blue, 2 green, 3 cyan, 4 red, 5 magenta, 6 brown, 7 grey; +8 = bright ("CTRL+3 = cyan") |

## Why a cell grid (not Character Mode)

Character Mode (`CHARMAP.useChars`) already fakes a free cursor over a normal text layer, but a
text layer is a **stream** of characters with line breaks (`TL_CHAR` + `TL_LINE_BREAK`, 4096
chars / 256 lines, RGB colours per char, proportional layout). Row / column insert, rectangular
blocks, rotate / flip, stamping, iCE / bright attributes and cell-exact ANSI export all need a real
2-D grid. So a TEXTMODE layer is a **text layer with a cell grid**:

- `LAYERS(i).layerType = LAYER_TYPE_TEXT`, `textDataIdx` -> its `TEXT_LAYER_DATA` slot as today
  (so moving, duplicating, deleting, history layer payloads, the layer panel all keep working).
- `TM(slot)` (`TOOLS/TEXTMODE.BI`, prefix `TM_`) marks the slot as TEXTMODE and holds the grid:
  `on`, `cols`, `rows`, `cellW`, `cellH`, `nineCol` (9 px), `kind` (ASCII / ANSI / PETSCII),
  `ice`, the font (FONT_LIST name + index), its own palette (16 entries, or 2 for PET), SAUCE fields.
- `TM_CELLS(slot)` = one STRING, 4 bytes per cell, row-major: **char** (CP437 / screen code),
  **fg** index, **bg** index, **flags** (bit 0 clear BG, bit 1 clear FG / empty cell, bit 2 blink).
  80 x 25 = 8 KB; 160 x 1000 = 640 KB. `MID$` edits in place; snapshots for undo are cheap.
- The cells' colours are **indices into the layer's palette**, so iCE / bright / blink and 16-colour
  export are lossless. Entering TEXTMODE loads the matching document palette (EGA for ASCII / ANSI,
  C=64 / PET for PETSCII) so the palette strip, FG / BG clicks and the cells agree; a FG / BG
  picked elsewhere maps to the nearest layer colour.
- `TEXT_LAYER_render` hands a TEXTMODE slot to `TM_render` (fixed cells, the 9th column repeated
  for C0-DF like VGA, BG then glyph, clear cells transparent). `TEXT_LAYER_serialize$` /
  `deserialize` append a `TM01` block after the stream data (older readers stop before it), so
  history snapshots and duplicate / copy carry the grid. `.draw` v31 writes the TEXTMODE section.

## Modes and keys (while editing a TEXTMODE layer)

States: **EDIT** (cursor on a cell) -> **BLOCK** (a rectangle being marked or marked) -> **FLOAT**
(the block lifted: move / stamp). Diagram: `PLANS/diagrams/TOOLS/TEXTMODE-STATES.DOT`.

| Keys | EDIT | BLOCK (marked) | FLOAT (stamp) |
|---|---|---|---|
| Arrows | move the cursor, no clamping to text, auto-repeat | move the block's far corner (Shift+arrows extend from EDIT) | move the float |
| Mouse | click = cursor on that cell; drag = block | drag inside = move | drag = move |
| Typing | overwrite the cell (FG / BG / char), cursor right | - | - |
| Alt+Up / Down | insert / delete row at the cursor (cursor stays) | | |
| Alt+Right / Left | insert / delete column at the cursor (cursor stays) | | |
| Alt+B | start a block at the cursor | end the block | |
| Ctrl+A / Esc | all / - | - / deselect | - / done |
| Ctrl+C / Ctrl+V | - / paste at the cursor (as a float) | copy / paste | |
| Ctrl+Alt+V | paste straight into FLOAT (stamp) | | |
| Delete | clear the cell | clear the block | |
| Alt+F | | fill the block (char / FG / BG) | |
| Alt+S | | float the block (stamp mode) | |
| Space / Enter | type a space / next line | | stamp here / done |
| Alt+R | | rotate 90 | rotate 90 |
| Alt+X | swap FG / BG | flip X | flip X |
| Alt+Y | | flip Y | flip Y |
| T / O / U | (typed) | | transparent / over / under |
| Ctrl+Up / Down | previous / next FG | | |
| Ctrl+Left / Right | previous / next BG | | |
| Alt+U | pick FG / BG under the cursor | | |
| Alt+0..7 / Ctrl+0..7 | BG / FG colour n, again = n + 8 (cycling) | | |
| F1..F12 | the F-key set's character, overwriting | | |

Kerning (Alt+Left / Right) and the other Text tool keys stay outside TEXTMODE. Rotate / flip
mirror CP437 glyphs too (half blocks ▌▐ ▀▄, slashes, box drawing).

## The text bar in TEXTMODE

`[TEXTMODE] [ASCII|ANSI|PETSCII v]` - the toggle enables the rest:
`CANVAS [80X25|80X50|40X25 v]  FONT [_FONT 16|_FONT 8|PETSCII v]  [IMPORT] [EXPORT]
[ICE COLOR] (ANSI)  [9PX]  [EDIT SAUCE]`. UPPERCASE, tooltips, part of the bar's layout cache key.

## Files

- Import: `.ans .asc .nfo .diz .bin .xb .tnd` via `ANS_parse_raw%` -> `ANS_CELLS` -> a TEXTMODE
  layer (editable, not pixels); full SAUCE (title, author, group, date, comments, TFlags iCE /
  letter spacing / aspect, font name, TInfo width). PETSCII `.seq` (screen codes + colour / reverse
  control codes, 40 columns).
- Export: `.ans` (16 colours, iCE), `.asc` (plain), `.bin`; SAUCE written from the layer's fields
  (9 px, iCE, font). PETSCII `.seq`, and a QB64 `.bas` that redraws the screen.
- SAUCE editor: a Settings-styled dialog, filled from the layer (an imported file's record).

## PETSCII

40 x 25 cells of 8 x 8. Fonts: `PETSCII unshifted 8x8` (C=64), `PETSCII PET 8x8` (PET), in
screen-code order; palettes C=64 (16) and PET (2). Typed ASCII maps to screen codes (`@`=0,
`A-Z`=1-26, `0-9`/punctuation 32-63, reverse = +128).

As built (T19):

- **Palette per kind** (`TM_pal_kind` / `TM_pal_switch`, TOOLS/TEXTMODE.BM): PETSCII layers carry the
  C=64's 16 colours **in the C=64's own order** (0 black, 1 white, 2 red, 3 cyan, 4 purple, 5 green,
  6 blue, 7 yellow, 8-15 orange ... light grey), so Ctrl / Alt + n are C=64 colour numbers and the
  `.seq` colour codes map 1:1. A PET font (`PETSCII PET 8x8`, picked by the PET system preset - the
  FONT choice PETSCII takes the Text bar's PETSCII font, `TM_petscii_font$`) gives the PET's two.
  Switching kind remaps every cell to the nearest colour of the new palette (one undo step). BG 8-15
  is never blink on PETSCII.
- **Typing** (`TM_ascii_sc%`): letters 1-26 either case (the shifted set: capitals 65-90), `@` 0,
  `[ \ ] ^ _` 27-31, space to `?` as is, `` ` `` 64. Reverse glyphs (128-255) come from the char map /
  F-keys.
- **`.seq` out** (`TM_seq_stream$`): CLR, the case set (142 / 14), colour codes where the colour
  changes, RVS ON / OFF, a CR after a short row (a full 40-column row wraps), trailing blank rows
  left off, no SAUCE. A C=64 has one screen colour: the colour most cells have behind them; a cell
  on another BG goes out reversed in that colour (exact when its FG is the screen colour).
- **`.seq` in** (`TM_import_seq%`): printed as a C=64 prints it - colour codes, RVS, CR (ends RVS),
  cursor keys, HOME, CLR, DEL, the case switches; 40 columns, as many rows as printed (25 at
  least), light blue on blue to start.
- **`.bas` out** (`TM_bas_stream$`, any TEXTMODE layer): a standalone QB64-PE program - palette,
  the used glyphs as bit rows taken from the font atlas, one DATA line per row - that redraws the
  grid. Checked by compiling and running an export.

## TDF in TEXTMODE

Typing with a TheDraw face: `TDF_decode_glyph%` fills `TDF_GRID` with CP437 cells + VGA colours;
those cells are stamped into the grid at the cursor (clear cells skipped) and the cursor moves past
the letter (`TDF_glyph_advance%`).

## Undo

The text tool's own stack (`TEXT_UNDO_*`) snapshots the slot via `TEXT_LAYER_serialize$`, which
now carries the grid - so every TEXTMODE edit is undoable while editing. Committing records one
global HISTORY entry as the text tool does today.
