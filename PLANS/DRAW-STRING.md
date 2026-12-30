# DRAW STRING LAYERS

Spec: the Claude Doc "DRAW string layer spec" (Rick, 2026-12-15). A layer that holds one
QB64 `DRAW` command string and draws it - the string is the layer. Started 2026-12-21. Status: **all seven phases built** (tests `draw-string-*.sh`); the open boxes below are old.

## Build order (the spec's phases)

- [x] 1. Layer type: inline string, inputs, native render, rasterize, LAYER menu entry (2026-12-21)
- [x] 2. String panel: tokenizer, highlighting, inline errors, help on hover (2026-12-21)
- [x] 3. Step-through: playhead, ghosted rest, turtle cursor (2026-12-21; stroke <-> token not yet)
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

## Phase 2: the string panel (2026-12-21)

- **A dock panel of its own**, `DP_DRAWSTR` (20, "drawstring"; the native windows moved up one:
  PREVIEW 21 ... SWATCH 28), in a row under the canvas (`DOCK_drawstr_place`), shown while a
  DRAW string layer is current and View > DRAW STRING is on (`CFG.DRAW_STRING_PANEL`, TRUE;
  the QA harness pins it off - `draw-string-panel.sh` turns it on). LAYER PROPERTIES keeps its
  DRAW box: both edit the same `SRC`, each follows the other's changes.
- **Shared pieces for a PLAY (MML) editor later**: `TOOLS/STR-LANG` (`SLX_`: a char -> group /
  token table, tokens with a group and a key, the error's underline range, the byte count -
  no DRAW in it) and `GUI/STR-EDIT` (`SED_`: a word-wrapping code editor - caret, selection,
  clipboard, word moves, double-click selects a token, wheel, scrollbar, colours from
  `SED_colour~&` by group). The language side is `DSTR_lex` (DRAW-STR: the same reading as the
  checker, `draw_num`'s blanks included; an expression's quotes, `+`, `VARPTR$( )` and `'`
  comments are SYNTAX / VAR / COMMENT) with `DSTR_explain$` (the help line) and `DSTR_ref$`
  (the 12-row reference card).
- **Colours are theme keys** `STRED_MOVE` ... `STRED_BAD`, `STRED_ERROR` (the underline),
  groups as the spec's: Move U D L R E F G H M, Prefix B N, State C S A TA, Paint P, Call X.
- **Errors**: the checker's (`DSTRX_compile%` -> `DSTR_ERR` / `DSTR_ERR_AT`) - the token at
  that place is underlined (zigzag), the help line says it ("X ..."). The bad token alone is
  marked (`Q` in `Q5`), not the number after it.
- **Help**: no help panel exists in DRAW, so the help is in the panel - a line under the
  editor (the token under the pointer, else at the caret; the error when there is one) and a
  reference card on the right once the panel is 400 units wide, the token's row lit.
- **Live, one undo step per burst**: every edit writes `SRC` and renders at once
  (`DSTRX_render`); the burst ends after 1.5 s without typing, Esc, a click away, Ctrl+Z / Y or
  another layer, and is one `CLAY_record` step - none when the string ended where it began
  (the state differs anyway: its render time).
- **Keys**: while the editor has the keyboard DRAW's hotkeys wait (`DSP_key%` in the main loop
  and in the post-render key loop, `DSP_typing%` -> `CTX_TEXT_ACTIVE`).
- QA: `QA/tests/draw-string-panel.sh` (shows / bottom row / typing / live render / hover help +
  card row / error underline / bytes / one undo step / Esc / View toggle); dump lines `DSP`,
  `DSPE`, `DSPG`, `DSPS`, `DSPT`, `DSPR`, `DSPH`, `DSPL`, `DSPC`.

## Phase 3: step-through (2026-12-21)

Rick: "can we have dynamic varptrs? also ... step next, out, previous, etc. so that we can
watch it draw segment by statement by statement at a speed?"

- **VARPTR$ in a plain string** (the "dynamic varptrs"): `X VARPTR$(T$)`, `R=VARPTR$(N%)`
  typed straight into the string, no quotes, `+` optional. `DSTR_parse%` reads an
  expression's term that is neither a quote nor `VARPTR$` as a bare run of DRAW text
  (`DSTR_bare_end&` / `DSTR_bare_last&`: to the next `"`, `'` or `VARPTR$`; blanks and one `+`
  trimmed off its end), and two terms with no `+` between them are joined. `DSTR_lex`
  colours it the same way. Its variables get their inputs as before (`DSTRX_form_key$`).
- **The steps**: `DSTR_compile%` also builds `DSTR_FLAT` - the string with every `X`
  substring put in its place (verified pixel-identical with QB64's own `X`) - and one record
  per command (`DSTR_step_rec`, up to `DSTR_STEP_MAX` 4096): where `DSTR_FLAT` ends after it
  (`DSTR_STEP_FLAT`), depth (0, or 1 inside a substring - an `X` only runs at the top level),
  its source places (`_A` / `_B`), its text, its substring's name, the pen's angle / scale /
  colour after it. B / N belong to the move after them. `DSTR_FLAT0` = the start (BM x,y, C,
  S, TA) before the first command.
- **Drawing step h**: `DSTRX_render` (one frame; a layer drawn frame by frame: the frame on show, EX4 below) draws the
  whole picture, then `DSTRX_step_paint`: the picture to alpha `DSTRX_GHOST` (56) by
  `_SETALPHA` (per channel: `_RGBA32(0,0,0,1) TO _RGBA32(255,255,255,255)` = every pixel with
  any alpha), and `LEFT$(DSTR_FLAT, DSTR_STEP_FLAT(h))` drawn solid on top; `POINT(2)` /
  `POINT(3)` there = the pen (`DSTRX_PEN_X/Y`, float). `DSTRX_STEP_ID` (historyId, 0 = off) /
  `DSTRX_STEP_H`; the stepped pixels live in the layer, so `DRW_save` ends stepping first.
- **Turtle**: `DSTRX_turtle` in `SCREEN_render` beside the FILL ADJ overlay (before the scene
  cache; a step sets `SCENE_DIRTY%`): a triangle at the pen along (cos ta, -sin ta), filled
  with the pen colour, outlined, a ring at the pen. Scale is in the help line, not drawn.
- **Transport** (`GUI/DRAW-STR-PANEL`, a row over the help line): `|< < > IN OUT >| PLAY STOP`,
  `- n/S +`, `STEP h/N`, the playhead track (click / drag). `DSP_step_target&`: NEXT = the next
  command at its level, a substring whole; BACK its mirror (to the `X`); IN = h + 1; OUT = the
  substring's last command, else the end. From not stepping `<` starts at the end, the rest at
  0; PLAY at the end starts over. F10 / Shift+F10 / F11 / Shift+F11 / F5 / Shift+F5 while the
  editor has the keyboard (the shifted `_KEYHIT` codes too). The step lit in the editor
  (`SED_OBJ.markA/B`, theme `STRED_STEP`; inside a substring its `X`), scrolled into view.
  Play: `DSP_play_tick` from `DSP_frame`, `CFG.DRAW_STRING_STEP_SPEED` (1-60, default 8; - / +
  step by 1 under 10, then 5); `DSP.playing` is in the `QASYNC_note` call. No undo step;
  editing while stepping keeps the playhead (clamped). Ends: another layer, the panel hidden,
  a save, `DSP_forget`.
- **QB64-PE bug found on the way** (DEV/UPSTREAM.md `varptr-shorter`): `qbs_set` gives a
  string in conventional memory a value as long or shorter without updating its VARPTR$
  descriptor's length, so `X` read a stale length - phase 1's substrings could draw the old
  value's tail. `DSTRX_str$` empties each slot first.
- Stroke <-> token: S3 below.
- QA: `QA/unit/draw-str-unit.bas` (mixed parsing, lexing, the step records, FLAT = X,
  the first n steps = their own string, the pen by POINT), `QA/tests/draw-string-step.sh`
  (CLI bare VARPTR$, the panel: |< > F10 Shift+F10 PLAY < >| STOP, the canvas ghosted then
  the same as before, no undo step); dump `DSPX` / `DSPB` / `DSPK`.

## Phases 3 (rest) - 7 and extras (2026-12-21 / 22, overnight task loop)

Every item: a QA test (`QA/tests/draw-string-*.sh`), pure code in `QA/unit/draw-str-unit.bas`.

- **S3 stroke <-> command**: `DSTR_pen_*` works the pen out as `sub_draw` does, so each step
  has its kind (`DSTR_SK_LINE / MOVE / FILL`) and `DSTR_STEP_X0 / Y0 / X1 / Y1`. A click on the
  canvas (a paint tool on the layer, `DSP_canvas_press%`) selects the nearest stroke's
  command; the command under the pointer / selected / at the caret is outlined
  (`DSP_outline_render`, theme `STRED_STROKE`). Test `draw-string-strokes.sh`.
- **S4a drag end points**: `DSP_end_at&` / `DSP_drag_hold` rewrite the command's number from
  the pointer (a length back through `TA` and `S`, `M x,y`, `M+` offsets solved); white
  handles on outlined ends; one undo step. `draw-string-drag.sh`.
- **S4b record**: REC (transport 11, action 2953). `DSTR_rec_encode$` (corners kept at 0.5 px,
  `U D L R E F G H` runs merged, else `M+x,y`, Shift snaps) + `DSTR_rec_lead$` (relative `BM`
  from the pen; `TA0 S4` first when the string left the pen turned / scaled). One undo step a
  stroke. `draw-string-record.sh`.
- **S5a Copy as QB64** (2954): `DSTR_qb64$` - the user's own form (VARPTR$ variables DIM'd with
  their values) when that draws the same on a 32-bit screen, else one baked `DRAW`.
  `draw-string-copy.sh`, `QA/unit/draw-str-qb64.sh` (compiles every case: same pixels).
- **S5b Export .bas** (2955, `--export NAME.draw.bas`): one program, every shown DRAW STRING
  layer bottom to top on its own image; MADE WITH DRAW when the picture is nothing else.
  `draw-string-export.sh` (the compiled program = DRAW's PNG).
- **S5c Import .bas** (2956, `--draw-string-import[-one]`): `DSTR_scan_bas%` (continuations,
  `:`, REM, line numbers, CONST / assignments, `STR$` / `CHR$` / `*TRIM$`, VARPTR$ -> the
  layer's variable). All as one, each its own, or one picked; each starts where the one
  before left the pen. `draw-string-import.sh`.
- **S6a Pixel to DRAW** (2957, `--draw-string-trace`): `DSTR_trace$` traces every opaque
  pixel, lossless (not only outlines as the spec said: a chain code of every stroke, so a
  filled shape comes back too). `draw-string-trace.sh`.
- **S6b SVG to DRAW** (2958, `--draw-string-svg`): `DSTR_svg$` - paths (every command, arcs),
  shapes, transforms, viewBox; curves within 0.5 px. Not an "SVG layer" (DRAW has none): a
  file. `draw-string-svg.sh` (vs `rsvg-convert`).
- **S7 stroke reveal**: REVEAL (OFF / EVEN / PER FRAME) + REVEAL_N in the form; on a document
  with frames each frame draws more (`DSTRX_reveal_paint`). `draw-string-reveal.sh`.
- **EX1 labels** (2959, the panel's LABELS): each drawing command's text beside its stroke,
  an overlay only. `draw-string-labels.sh`.
- **EX2 text mode** (2960, `--draw-string-textmode`): the picture laid on the TEXTMODE layer
  under it, turned into half-blocks by `TM_hb_commit%` (the drawing tools' own translation,
  the grid keyed first so a colour already shown counts); one undo step; the DRAW STRING
  layer hidden after. `draw-string-textmode.sh`.
- **EX3 linked source** (2961, LAYER PROPERTIES > SOURCE: FILE = `LINK`, WHICH = `LINK_DRAW`):
  `DSTR_link_pick%` (a .txt: lines joined, `'` notes; a .bas: the n-th DRAW or one by name),
  `DSTRX_link_tick` (every 0.5 s: `gj_file_stamp`) -> `DSTRX_link_load%`. Reading the file is
  no undo step; the document keeps the last string. `draw-string-link.sh`.
- **EX4 stepping and the rest**: `DSTRX_step_pause` / `_resume` around every top-level
  command (`CMD_execute_action`): it sees the whole drawing, never the ghost. A layer drawn
  frame by frame steps on `ANIM.current` (`DSTRX_cur_vals$`; `DSTRX_STEP_OX / OY` = that
  cell, added wherever the panel maps steps to the canvas). `draw-string-step-export.sh`.
- **T1**: the unit fuzzes the checker against QB64 (grammar + bytes, 8000 strings: refusals,
  pixels, every step's pen), the lexer (3000), edge cases; `draw-string-roundtrip.sh` (.draw
  save + open = a straight export, pixel for pixel).

## Open questions - decided

- **Step-through counts commands, not pixels** (so does REVEAL: drawing commands - lines and
  fills; `C`, `B` moves, `TA` do not count). Commands map onto the string; pixels would be
  smoother for long lines but could not light the string. A pixel REVEAL could come later.
- **`X` subroutines: a string input per `X` variable** (its VARPTR$), as phase 1 made them -
  no second string or table of named substrings. A linked .bas can still name them.
- **Record emits moves only**: `U D L R E F G H` / `M+x,y` and a relative `BM`; `TA0 S4` only
  when the string left the pen turned or scaled (so the stroke lands as drawn). No `C`: the
  colour is the string's. Change it in the string.
- **CR / LF in a string are its lines** (a long string over several lines): left out, as
  the panel and LAYER PROPERTIES show it. QB64's DRAW refuses them, so the checker never
  passes them on.
