# CODE MODE — the QB64 SOURCE CODE panel

Status: **built and in main**; since 2026-12-24 it is the HISTORY tab of the INSPECTOR (`PLANS/INSPECTOR.md`).

Rick 2026-12-22: "one thing i'd love is a CODE MODE inspector - where it just keeps showing
QB64PE source as the user draws statement by statement" (mockup: a `QB64 SOURCE CODE` panel
under the canvas, COPY / CLEAR, `CIRCLE` / `PAINT` / `LINE` rows, the newest lit) - "line,
circle, etc. pset, paint, all of that :)".

## Decisions (Rick, 2026-12-22)

| Question | Answer |
|---|---|
| Where the statements come from | **The undo history.** One entry per history record, so the code always matches the picture: undo hides the newest statements (redo shows them dimmed), redo brings them back. CLEAR sets a "from here" mark, it deletes nothing. |
| Statement style | **Native QB64 by default** (`PSET`, `LINE`, `LINE ... B / BF`, `CIRCLE`, `PAINT`, `DRAW`, `_PRINTSTRING`), **a toggle for EXACT** = File > Export QB64's pixel-exact statements (`DrawEllipse`, `FloodFill`, `FillPolygonScanline`, pixel runs). |
| Freehand strokes | **`LINE` segments**: the brush / dot stroke's points are recorded in its history record; a single dab is a `PSET`. A custom / thick / mix / MyPaint brush shows as a comment naming what was drawn. |
| Scope | **The whole document**, in drawing order, a `' LAYER: name` comment where the layer changes. The current layer's statements bright, the others dimmed. |

## What it shows

```
' LAYER: Background
LINE (0, 0)-(319, 199), _RGB32(0, 0, 170), BF
' LAYER: Logo
CIRCLE (160, 100), 40, _RGB32(128, 128, 128)
PAINT (160, 100), _RGB32(20, 128, 18), _RGB32(128, 128, 128)
LINE (5, 18)-(13, 5), _RGB32(64, 38, 20)
PSET (40, 41), _RGB32(255, 255, 255)
```

One history record = one row group (its statements). The newest record's rows are lit and
scrolled into view as you draw. Rows after the undo position are dimmed (redo). A row group
whose record cannot be written as code (a filter, a transform, a paste) is a comment:
`' FLIP H (pixels)`.

### Native statements per record kind

| Record | Native | EXACT (as Export QB64) |
|---|---|---|
| `LINE` (1px) | `LINE (x1, y1)-(x2, y2), c` | same |
| `LINE` thick brush | `' LINE, n px brush` + the line | pixel runs |
| `RECT` | `LINE (..)-(..), c, B` / `BF` | same |
| `ELLIPSE` | `CIRCLE (cx, cy), r, c, , , aspect`; filled: + `PAINT (cx, cy), c, c` | `DrawEllipse` / `FillEllipseScanline` |
| `FILL` | `PAINT (x, y), c, border` - border = the colour around the filled area when it is one colour; otherwise `' FILL (x, y)` + a note why | `FloodFill x, y, c` / `CLS , c` / pixel runs |
| `POLYLINE` / `BEZIER` | `LINE` segments; filled: + `PAINT` inside, border = the line colour | + `FillPolygonScanline` |
| `BRUSH` (dot, brush, 1px) | one point `PSET (x, y), c`; a stroke `LINE` segments joining its points | pixel runs |
| `BRUSH` smart shape (polygon, pie / donut, rounded rect, tab, pill, Pac-Man, bevel rect, arrow) | `' <SHAPE>`, outlines as `LINE` / `LINE -(x, y)` (runs within half a pixel merged), a whole ellipse as `CIRCLE`, then a `PAINT (x, y), c, c` for each closed area of its fill | pixel runs |
| `BRUSH` (spray, custom, mix, MyPaint, eraser, smudge, 3D cube / text...) | `' SPRAY, 37 px` (its label) | pixel runs |
| Text (text tool) | `_PRINTSTRING (x, y), "text"` + `' font name size` | as Export QB64 |
| DRAW STRING layer (code layer of kind DRAW) | `DRAW "..."` with its start (`PSET` / `BM`), colour, scale, angle | same |
| `TRANSFORM` MOVE | `' MOVE dx, dy` - later statements on that layer already carry the offset | same |
| Layer add / delete / rename / reorder, merges | `' LAYER ...` comments | same |
| Everything else | `' <label>` | same |

Colours: `_RGB32(r, g, b)`, `_RGBA32(r, g, b, a)` when not opaque. Coordinates are canvas
pixels (a promoted layer's apron offset taken out).

## The panel

- **View > QB64 SOURCE CODE** (a dock panel, `DP_CODEVIEW`, docked in the bottom row beside
  DRAW STRING by default, hidden by default). Title `QB64 SOURCE CODE`, the window icon,
  buttons **COPY** (the selected rows, or everything after the CLEAR mark), **CLEAR** (mark:
  only what comes after shows; CLEAR again on an empty view removes the mark), **EXACT**
  (toggle), **SAVE .BAS** (a runnable program: `SCREEN _NEWIMAGE(w, h, 32)`, the statements,
  `SLEEP`), **[x]**.
- Rows coloured by token (keywords, numbers, strings, comments, `_RGB32`) - new theme keys
  `CODEV_*`; the newest record `CODEV_NEW_BG`, the selected row `CODEV_SEL_BG`, redo rows
  `CODEV_REDO_FG`.
- Hover a row: its record's shape outlined on the canvas (the DRAW STRING strokes idea).
  Click: select (Shift / Ctrl extend). Double-click: undo / redo to that point (later).
- Follows the history: rebuilt when `HISTORY.count` / `current` / a record's sequence
  changes, cached per record (only new records are written). A new document empties it.
- Wheel / scroll bar; the view sticks to the end while you draw unless you scrolled up.

## Status

- **Phase 1 - done (2026-12-22, uncommitted):** `GUI/CODE-VIEW` (`CODEV_`), `DP_CODEVIEW` 21
  (the natives after it moved up one; `HSC_` slots after `DP_COUNT`), `REGION_CODEVIEW` 46,
  actions 2962-2965 (panel / COPY / CLEAR / ALL), cfg `CODE_VIEW_PANEL` (+ `_SCALE`), theme
  keys `CODEV_*`, Theme Edit parts `CODEVL` / `CODEVB:n`, dump lines `CODEV` / `CODEVB` /
  `CODEVR`, QA `code-view.sh` (its statements compiled with `qb64pe -z`). Brush strokes came
  early (a pixel diff of the before / after images: one-colour runs as `LINE`, single pixels
  `PSET`, more than 24 statements a comment) - phase 2 replaces that with the stroke's points.
  FILL: the seed is the left end of the clicked row (where DRAW's fill starts), the border
  the colour found around it in the before image. EXACT / SAVE .BAS are phase 3.
- **Phase 2 - done (2026-12-22, uncommitted):** strokes: `PAINT_on` hands each painted segment
  (after smoothing) to `CODEV_stroke_seg` for the brush / dot tools; `HISTORY_record_brush`
  stores the points as the record's payload (`CODEV_stroke_take`, before the commit), a release
  clears them. A 1 px opaque stroke = `LINE` / `LINE -(x, y)` (straight runs merged, max
  `CODEV_SEG_MAX`); thick / custom / symmetry / clipped / translucent keep the pixel diff.
  Text: a live text layer's text is listed under its LAYER_ADD row (`CODEV_live_text$`, from
  `TEXT_LAYER_serialize$`; `CODEV_text_sig$` in the watch key) - typing makes no undo step;
  Rasterize / an effect on text (RASTERIZE records) read the serialized text in their payload;
  the Text tool's stamp (`TEXT_apply`, rarely reached: Esc cancels) now keeps its lines, place,
  line height and colour in its record (`TEXT_buffer_from_layer` - which File > Export QB64's
  text writer also reads; it had none before). MOVE: when the after image is the before one
  shifted (`CODEV_is_shift%`), `_COPYIMAGE` / `CLS , 0` / `_PUTIMAGE` / `_FREEIMAGE` - on a
  one-screen program that moves everything drawn so far (open question: per-layer images in
  SAVE .BAS). DRAW STRING layers: CODE records -> the baked `DRAW` (`CODEV_code$`, the stepper
  reloaded after the compile); an earlier step of the same layer is a comment
  (`CODEV_redrawn%`). QA `code-view-more.sh`.
- **Phase 3 - done (2026-12-22, uncommitted):** buttons EXACT (`CODEVB_EXACT`, action 2966,
  cfg `CODE_VIEW_EXACT`) and SAVE .BAS (`CODEVB_SAVE`, 2967, `CODEV_save_action` ->
  `CYCX_save_dialog$`, `CODEV_program$`: the whole history ignoring CLEAR, `SCREEN
  _NEWIMAGE(canvas, 32)`, the statements, `SLEEP`, `SYSTEM`). EXACT = every pixel-changing step
  (`CODEV_is_pixels%`) as `CODEV_brush_diff$(i, CODEV_EXACT_MAX)` - not Export QB64's
  DrawEllipse / FloodFill helpers: the diff is exact by construction and needs no helper SUBs;
  a `_DONTBLEND` row first. Round trip `code-view-roundtrip.sh`: SAVE .BAS + Save As PNG, the
  program compiled and run headless (`$CONSOLE:ONLY`, `_SAVEIMAGE`) = DRAW's PNG, 0 pixels
  apart - native (line, box, fill, dot, straight brush stroke) and EXACT (plus an ellipse).
- **Phase 4 - done (2026-12-22, uncommitted):** pointing at a row outlines its step on the
  canvas (theme key `CODEV_OUTLINE`, Theme Edit part `CODEV:OUTLINE`); a single click on a row
  goes to that step (as a History palette row does - not a double-click); a right-click menu:
  Go to This Step / Copy This Line / Copy All / Clear / Show All / Exact (checked) / Save .BAS.
  Not done: a canvas click picking the newest record under the pointer - a click on the canvas
  draws; it would need a modifier or a pick mode (open question below). QA
  `code-view-canvas.sh`.
- **Smart shapes - done (2026-12-22, uncommitted; Rick: "when i use the smart shapes, it's
  showing a comment?"):** they were BRUSH records with no geometry, so a diff, a comment past 24
  statements. Now each commit (`CODEV_ss_begin` in SS-POLYGON / PIE-DONUT / ROUNDED-RECT / TAB /
  PILL / PACMAN / BEVEL-RECT / ARROW; not 3D CUBE / 3D TEXT) keeps what the SS-COMMON primitives
  drew (`SS_stroke_polyline` / `SS_fill_polygon` / `SS_stroke_arc` / `SS_stroke_line` ->
  `CODEV_ss_*`, `CODEV_SSD` keeps an outline's own lines out) as an `SHP1` payload
  (`CODEV_ss_take` in `HISTORY_record_brush`; header brush size, symmetry, clipped, paint mode).
  `CODEV_shape$` writes them; the PAINT seeds come from drawing the same statements on a scratch
  picture (walls: those outlines, pixels already that colour before the step, the canvas edge),
  one per 4-way area of the fill polygons, none for an area open to the outside or mostly
  outside them. Symmetry / a selection / a paint mode / a see-through colour / > 400 rows / > 64
  PAINTs: the pixels, as before. A thicker brush: a note in the comment (the LINEs are 1 px).
  QA `code-view-shapes.sh`: rows per shape + the saved program within 2% of DRAW's pixels (34 of
  12391 apart: curve edges).

- **Folding + pixel listings - done (2026-12-22, uncommitted; Rick: "spray uses pset and line
  already...? ... a collapsable comment - > 'SPRAY x, y, color ... like a code folding? ... [x]
  Auto-collapse multiple statements > 20"):** a step listed as its pixels (spray, eraser, wide /
  custom brush) is PSET / LINE up to 2000 statements (was 24) under `' SPRAY (x1, y1)-(x2, y2),
  colour`; any step of 2+ rows folds by the arrow left of its first row, more than
  `CODE_VIEW_FOLD_ROWS` (20) starts folded when `CODE_VIEW_FOLD` (Settings > CODE). A hand's fold
  wins over the setting. COPY / SAVE .BAS take every statement. QA `code-view-fold.sh`.

## Phases

1. **Panel + native shapes.** `GUI/CODE-VIEW` (`CODEV_`): the dock panel, the row model built
   from the history, native statements for LINE / RECT / ELLIPSE / FILL / POLYLINE / BEZIER,
   layer comments, everything else a comment; newest lit, redo dimmed, autoscroll, COPY,
   CLEAR mark, token colours + theme keys, QA dump lines, `code-view.sh`; a unit test that
   compiles the native code for a drawn set with QB64-PE and runs it.
2. **Strokes and text.** Brush / dot stroke points into the BRUSH record's payload (one
   stroke = one record, points thinned where three are in line); `PSET` / `LINE` rows; text
   tool rows; DRAW STRING layers as `DRAW`; MOVE offsets; `PAINT`'s border worked out from
   the before / after pixels.
3. **EXACT + SAVE.** The per-record writer shared with File > Export QB64 (it writes rows,
   the exporter prints them), the EXACT toggle, SAVE .BAS; a round-trip test: the saved
   program's screen = the canvas, pixel for pixel, in EXACT.
4. **Canvas <-> code.** Hover / click a row outlines its shape; a canvas click with the panel
   open picks the newest record under the pointer; double-click a row = undo / redo to it;
   Theme Edit parts.

## Open questions

- Canvas -> code: pick the step under the pointer (a modifier on a canvas click, or a pick
  button on the panel)? A plain canvas click draws, so it needs one of those - Rick's call.

## Decided (2026-12-22, C5 - Rick may overrule)

- **Other layers' rows stay, dimmed, at any width.** Hiding them would make the listing stop
  being the program: SAVE .BAS / COPY need every layer's steps, and a hidden row in the middle
  of the history would make the newest-step highlight jump. Dimming already says "not this
  layer"; the `' LAYER:` rows say which.
- **Colours stay `_RGB32` / `_RGBA32`, never `COLOR n`.** A DRAW document is 32-bit whatever
  palette is loaded (the palette is a set of chips to pick from, not the picture's format), and
  SAVE .BAS writes a 32-bit screen. An index would need a `SCREEN 13` program with the palette
  set up first - that is File > QUICKBASIC's job (`TOOLS/QB-GFX-IO`), not this panel's.
- **Long rows are cut ("..") and the row's tooltip starts with the whole statement.** No
  sideways scroll: the rows are short statements; the long ones are `_PRINTSTRING`s of long
  text and the odd polygon. COPY / SAVE .BAS always have the whole row. QA `code-view-tips.sh`.
- **SAVE .BAS with steps on more than one layer** draws each layer on its own image
  (`LAYERn& = _NEWIMAGE(...)` at its first `' LAYER:` row, `_DEST` to it at each), then puts
  the layers still in the document on the screen bottom to top (`CODEV_layered$`), so a later
  step on a lower layer stays under an upper one, and MOVE's `_COPYIMAGE(_DEST)` / `CLS` move
  that layer only. In EXACT each image gets `_DONTBLEND` when made; the bottom one goes onto the
  empty screen as a raw copy (QB64 greys a soft pixel blended onto a clear one), every other
  gets `_BLEND` before it is put (`_PUTIMAGE` copies without blending when either image is
  `_DONTBLEND`: left on, an upper layer's clear pixels wiped the one under it). Not written: layer opacity, blend modes, groups. One
  layer: the plain one-screen program as before. QA `code-view-roundtrip.sh` section 5.
