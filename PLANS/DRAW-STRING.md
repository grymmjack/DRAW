# DRAW STRING LAYERS

Spec: the Claude Doc "DRAW string layer spec" (Rick, 2026-12-15). A layer that holds one
QB64 `DRAW` command string and draws it - the string is the layer. Started 2026-12-21.

## Build order (the spec's phases)

- [x] 1. Layer type: inline string, inputs, native render, rasterize, LAYER menu entry (2026-12-21)
- [ ] 2. String panel: tokenizer, highlighting, inline errors, help on hover
- [ ] 3. Step-through: playhead, ghosted rest, turtle cursor, stroke <-> token
- [ ] 4. Two-way editing: drag end points, record mode with run-length merging
- [ ] 5. Out and in: Copy as QB64, export .bas, import .bas
- [ ] 6. Conversions: pixel outline -> chain code, SVG path -> M moves
- [ ] 7. Stroke reveal: the playhead driven by the X-sheet

## Decisions (2026-12-21)

- **A code layer of a second kind.** `LAYER_TYPE_CODE` with `CLAY(k).kind = CLAY_KIND_DRAW`:
  it keeps everything a code layer has - read-only to the paint tools and pixel commands,
  RASTERIZE, undo (`CLAY_state$`), the `drCd` chunk, duplicate, LAYER PROPERTIES with
  presets and keyframes - and none of the program part: no file, no compile, no job, no
  trust question (a DRAW string only draws).
- **Native.** It renders in DRAW's own process with QB64-PE's `DRAW` on a canvas-sized
  32-bit image, so it is what a program would draw. Variables go through real `VARPTR$`
  of DRAW's own shared variables (`=` and `X` behave exactly as in a program; text
  substitution would not: `M=` + a negative x turns relative, a substring's number ends
  where it ends).
- **The values are the form's** (LAYER PROPERTIES, form id `DRAWSTRING`): `SRC` the string,
  `X` / `Y` the pen's start, `COLOR`, `COLORS` (`PALETTE` / `RGB`), `SCALE` (`S`, 4 = a pixel),
  `ANGLE` (`TA`), then one input per `VARPTR$` variable (`V_<NAME>`). Undo, presets and
  keyframes come with the form.
- **The source** is a plain DRAW string (`C14 R20 D20`) or a QB64 string expression of
  literals and `VARPTR$(name)` joined by `+` (`"R=" + VARPTR$(size%) + "D10"`), so it
  stays copy-paste valid QB64. A leading `DRAW` is allowed.
- **The start**: the pen is moved there (`BM`), not `PSET` - no stray pixel. The export
  (phase 5) writes the same, so a program draws the same pixels.
- **Colours**: `PALETTE` (the default) reads `C n` and `P fill,border` as indexes into the
  document's palette strip, translated to their colours before `DRAW`; `RGB` passes the
  numbers as QB64 takes them on a 32-bit screen (`&HFFRRGGBB` as a decimal). On a 32-bit
  image QB64's `C4` is &H00000004 - clear -, which is why the translation is needed.
- **1:1 pixels.** QB64-PE draws 32-bit images square; SCREEN 1-13's aspect correction
  (SCREEN 13: `R10` = 12 pixels) is not applied. An ASPECT input can come later.
- **Errors never reach QB64.** `TOOLS/DRAW-STR` checks the string the way `sub_draw`
  (libqb.cpp) reads it - every `error(5)` it can raise, with the place - and the layer
  keeps its pixels and shows the error instead of calling `DRAW`.
- **No new-layer pop-up** exists in DRAW: the entry is LAYER > NEW DRAW STRING LAYER and
  the command palette.

## Pieces

- `TOOLS/DRAW-STR` (`DSTR_`, pure): the source's parts, the checker (a copy of `sub_draw`
  / `draw_num`'s reading), the colour translation, the string `DRAW` gets with slot marks
  for the variables. Unit test `QA/unit/draw-str-unit.bas`: pixels against QB64-PE's own
  `DRAW` on the same string.
- `TOOLS/DRAW-STR-RUN` (`DSTRX_`): DRAW's side - new layer (action 2951), the render
  (`DSTRX_render`: `DRAW` on a clear canvas-size image, frame by frame with keyframes,
  placed by `CLAY_put_image`), the form written to `<cache>/CODE/FORMS/DRAW<id>/DRAWSTRING.html`
  (`DSTRX_form_file$`, remade when the variables change and the typing ends), the CLI
  `--draw-string` / `--draw-string-set`. The slot variables' `VARPTR$` are ONE statement
  (`DSTRX_vp$`): QB64-PE translates the program again per statement that first needs one.
- `TOOLS/CODE-LAYER-RUN` (`CLAY_`): `CLAY(k).kind` (`CLAY_KIND_DRAW`) in the undo state and
  `drCd` v4; `CLAY_tick` draws DRAW-kind layers at once (no job), `CLAY_schedule` on resize /
  frames / palette (PALETTE colours); no trust, no file, no EDIT / EMBED / LOG; a loaded
  one always draws again (in the palette the document has then).
- QA: `QA/tests/draw-string-layer.sh` (CLI pixels, the .draw round trip, the upright star,
  the GUI command + undo, the Move tool's drag / nudge, the LAYER PROPERTIES table +
  middle-click).
- Move tool: a drag / the arrows change X / Y (Rick, 2026-12-21). The form: a table, DRAW a
  textarea (lines are spaces).
- RANDOM stays on the canvas (Rick, 2026-12-21): the UX library's `random-min` / `random-max`
  bound a number input's RANDOM range inside its min / max (X / Y the canvas, COLOR the
  palette or an opaque RGB, SCALE 1-16, a variable 0-64); COLORS has `random="off"`.
- Factory presets (Rick, 2026-12-21): `ASSETS/PRESETS/CODE-LAYERS/DRAWSTRING/*.uxp`, twenty -
  SHAPE (in the user's COLOR), FILL (`P`), FUN (`S`, `M`), VAR (`VARPTR$` strings with their
  own `V_` values). No X / Y in a preset (it draws where the layer is); no DEFAULT (that
  would replace the star). A preset's new `V_` keys survive the apply (`DSTRX_keep_vars$`),
  and one variable read many times takes one slot (`DSTR_mark$` reuses by value).

## Open (from the spec)

- Step-through counts tokens or pixels? - `X` subroutines: a second string per layer or a
  table of named substrings? (phase 1: a string input per `X` variable) - Record mode:
  emit `S` / `TA`, or moves and colour only?
