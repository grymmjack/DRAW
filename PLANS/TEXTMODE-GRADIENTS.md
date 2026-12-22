# TEXTMODE gradients + patterns

Rick's design doc: "DRAW text mode gradients and patterns" (Claude Doc,
https://claude.ai/artifact/6g9DB44gCoKkScWJDyZY8k, 2026-12-15). Worked as a task loop on
2026-12-22. This file records the doc's design in short, the decisions taken while building
it, and where each part stands.

## The design in short

- A text mode gradient maps t (0..1) per cell to one step of a character ramp (space, ░, ▒, ▓,
  █), with no dither by default. The texture comes only from the ramp's glyphs.
- **Step table:** the whole gradient flattens into an ordered list of (char, FG, BG) cells.
  Between colour stop A and stop B the segment runs BG = A, FG = B through the ramp. A
  segment's solid end and the next one's empty start look alike, so the next segment skips
  its first glyph: (stops − 1) × (ramp − 1) + 1 steps.
- **Ramp coverage:** each glyph has a coverage. It is evenly spaced by default, or measured
  from the font (lit pixels / all), so the steps sit where the glyphs' ink says.
- **Legality:** without iCE a bright BG is illegal. Such a step swaps to the inverse glyph
  with FG and BG exchanged: ░ FG B on A becomes ▓ FG A on B, and space on B becomes █ in B.
  This runs once over the step table, not per cell.
- **Per cell:** sample t at the cell's middle in pixels (so 8×16 cells give round radials),
  then apply repeat, reverse and the curve, then index the step table.
- **Ordering rules** act on step indices, never on colours: NONE (round), STAGGER, BAYER
  2×2 / 4×4, a USER matrix, and EDGE ONLY (a rule only within w cells of a band edge).
- **Patterns:** tile a block from the bins. Options: an anchor, an offset, a brick or
  half-drop stagger, mirrored odd tiles, and transparent cells. In recolor mode the pattern
  gives the glyphs and the gradient gives FG / BG.
- **Shade mode:** move each existing cell's glyph along a ramp by the gradient's value.
- **Pixel layers** later: the same gradient object, sampled as colours.

## Code

| Part | Where |
|---|---|
| Glue (`TGRX_`): settings (`CFG.TEXTMODE_GRADIENT`, `_RAMPS`), the core set up from a layer (ramp per kind, measured coverage from the font atlas, stops FG > BG / Drawer, legality mask per kind / iCE / PETSCII BG mode), the drag gesture + live preview + overlay, modes RECOLOR / SHADE, the Fill tool's GRADIENT / PATTERN, actions 3420-3489, QA dump `TGRX` | `TOOLS/TM-GRAD-RUN.BI/BM`; panel section `GUI/TEXTMODE-PANEL` (`TXP_gradient_section`); QA `textmode-gradient.sh`, `textmode-gradient-modes.sh`, `textmode-fill-gradient.sh` |
| Bins (`TGRB_`): ramps per kind, gradients, matrices; right-click menu; files `<data>/TEXTMODE-GRADIENTS/<KIND>.ramps`, `GRADIENTS.txt`, `MATRICES.txt` | `TOOLS/TM-GRAD-BINS.BI/BM`; QA `textmode-gradient-bins.sh` |
| Patterns (`TGRP_`): one block a kind (`<KIND>.pattern`), `CFG.TEXTMODE_PATTERN`, actions 3454-3468 | `TOOLS/TM-GRAD-PAT.BI/BM`; QA `textmode-pattern.sh` |
| Picture layers (`BNDF_`): the Fill tool's STYLE BANDS, `CFG.FILL_BANDS` / `FILL_BANDS_N`, dump `BNDF` / `BNDFR` | `TOOLS/BAND-FILL.BI/BM`; Tool Options ids 198-215 in `GUI/SEL-BAR`; QA `fill-bands.sh` |
| Pure core (`TGR_`): ramp + coverage, stops, step table, explicit steps, legality, shapes, repeat, reverse, curves (incl. user points), rules (incl. user matrix, edge only), shade, tile math | `TOOLS/TM-GRAD.BI/BM`, unit `QA/unit/tm-grad-unit.bas` |

## Decisions
- **The gesture lives in the Text tool**, the way TEXTMODE's blocks and stamps do: GRADIENT is a mode of the
  editing (a chip, `Alt+G`, `G` on a block), not a new tool. The region is the marked block, else the
  whole grid; the Fill tool's flood region is G6.
- **Stops FG > BG:** p0 is the FG, p1 the BG (as DRAW's pixel gradients run). A transparent BG counts as
  colour 0. The Drawer's gradient: its stops mapped to the layer's nearest colours, a stop that maps to
  the same colour as the one before dropped.
- **A click without a drag** lays it across the region: LINEAR left edge to right edge, RADIAL middle to
  the bottom right corner, CONICAL / DIAMOND middle to the right edge.
- **The Fill tool's GRADIENT** (STYLE on its Tool Options, `FILL_TEXTMODE_STYLE`) floods the way a solid
  fill would (`TGRX_flood$` = `TM_fill%`'s flood as a mask: STOP AT, contiguous, the selection), then lays
  the gradient from the press to the pointer over those cells only; a click = across the flood's box, a
  right click starts from the BG. It is one main-history step ("Gradient Fill"), as fills are.
- **Prefix `TGR_`** for the core (it reads no DRAW global). Glue for TEXTMODE layers and the
  UI is separate.
- **Positions, not `f = t × (steps − 1)`.** Every step stores its t position, and indexing
  binary-searches it (`TGR_find%`). That is the doc's formula when coverage is even, and it
  also covers measured coverage and uneven stop positions.
- **Legality fallback.** When neither the step nor its inverse is legal (both stops
  bright, no iCE), the step snaps to the solid colour its glyph is nearer. The ramp's
  first half takes the BG colour; the middle and later take the FG. That solid is a space
  on the colour when the layer allows it as a BG, else a full block over an allowed BG. A
  full block whose BG is illegal keeps its look with an allowed BG under it.
- **PETSCII:** the inverse glyph is the reversed character (screen code XOR 128). BG ONE
  allows only the screen colour as a BG, so a segment that touches the screen colour
  becomes reversed glyphs.
- **Conical** measures the angle around p0 from p1's direction; one turn is 0..1.
  **Diamond** is the city-block distance in the drag's own frame, so it turns with the drag.
- **Mirror repeat** is a triangle wave: 0→1→0.
- **Rule thresholds:** STAGGER .33 / .66 checkered on (col + row); BAYER (v + .5) / n²; a
  USER matrix is given as hex digits 0..F, and those also mean (v + .5) / 16. EDGE ONLY
  compares the clean step of the cells up to w away (left, right, up, down).
- **One ramp list per kind**, not several saved sets; matrices and gradients one list each.
- **A kept gradient stores its colours as RGB** (COLORS SAVED, `STOPS=`), so it works on any kind and
  on picture layers.
- **RECOLOR** gives a cell the two stops its step lies between. A two-colour gradient therefore
  recolours every cell alike; the status bar says so.
- **SHADE** is a drag like the others: AMOUNT (-8 to 8) steps at the gradient's end, 0 at its start.
- **A user matrix is painted with the shade characters**: a cell's ink is its threshold.
- **BANDS (picture layers)** is a style of the Fill tool, not a new tool. N colours go into the core as N
  steps with 1 x 1 cells, so the rules act on neighbouring bands. It shares the TEXTMODE gradient's
  settings. A transparent end fades the other colour out. Pixels are composited by hand: QB64's `_BLEND`
  onto an empty pixel darkens a see-through colour. The history record carries `HISTORY_FLAG_PAINT_MODE`,
  so the exporters and CODE MODE write its pixels, not a `PAINT`. Not with symmetry, GRID CELL, ALL
  LAYERS / REPLACE ALL (those stay solid).
- **A long drag over more than 300,000 pixels** previews in blocks; the release lays every pixel.

- **Snapping** (Rick, 2026-12-22): every gradient drag takes the Line tool's modifiers
  (`TGRX_snap_end`): Ctrl+Shift = ANGLE SNAP, Shift = level / upright. The angle is measured in pixels, not cells.
  Ctrl+Shift at the press is not Shift's MERGED sampling.

## Status

- [x] Core + unit test (doc build order 1-4, plus the pure parts of 5 and 7)
- [x] The text adapter + the gesture (G5): GRADIENT armed by the panel chip, `Alt+G` (TEXTMODE key slot 69) or `G` on a marked block; a press on the grid starts the drag, every move lays it again over the cells as they were at the press (`TGRX_BEFORE`), release keeps it, a click without a drag lays it across the region; Esc cancels a drag, else disarms; the editing's end / a document load disarm. One `TEXT_UNDO_push` a gradient.
- [x] The Fill tool's STYLE SOLID / GRADIENT (G6), QA `textmode-fill-gradient.sh`
- [x] Bins: ramps, gradients, matrices (G7, G11)
- [x] Patterns: TILE and the Fill tool's PATTERN (G8)
- [x] MODE RECOLOR and SHADE (G9, G10), CURVE USER / RULE USER (G11)
- [x] Picture layers: the Fill tool's BANDS (G12)
