# The INSPECTOR, and CODE MODE (its HISTORY tab)

Specs: `PLANS/INSPECTOR.md`, `PLANS/CODE-MODE.md`. User docs: manual Ch. 17 ("The INSPECTOR").

## INSPECTOR (2026-12-24)

- The panel is still `GUI/CODE-VIEW` (`CODEV_`, dock id `DP_CODEVIEW`, cfg `CODE_VIEW_*`). `GUI/INSPECTOR`
  (`INSP_`) decides what it lists: `INSP_kind_of%` (the current layer's kind), `INSP_tab_list$` (its
  tabs; LIVE EFFECTS when it has any, HISTORY always last), the pick a kind (`INSP_PICK`).
  `INSP_history%` = the undo listing; it is always TRUE while SAVE .BAS builds (`CODEV_NOFOLD`).
- `GUI/INSPECT-VIEWS`: one `INSP_view_*` a kind: `INSP_start lang, nums`, then `INSP_row text, place,
  flags` per row and `INSP_fact name, value` for the left side. `INSP_place%` = what a row stands for
  (a box outlined on the canvas, what a click does, tooltip words, a file). `INSP_light a, b` lights part
  of the last row. `INSP_COPY` = what COPY takes when the rows are not it.
- **A new layer kind:** `INSP_K_*` + `INSP_NAMES`, `INSP_kind_of%`, `INSP_tab_list$`, `INSP_sig$` (what
  a change is seen by - keep it cheap, it runs each frame), a view, its buttons in `INSP_btn$`.
- `INSP_watch` lists again when the signature changed; a listing that took over 30 ms waits until
  0.4 s without a change. Rows are cut at `INSP_ROWS_MAX`.
- A press on the canvas is remembered (`INSP_press`) for RIP, TELETEXT and TEXTMODE. RIP: `rip_tell&` runs
  the recording once and notes for each pixel the last command that drew it (`rip_who&`).
- `native/rip_words.h` splits a RIP layer's commands. Dump `INSP` (panel), `INSPT` (tabs), `INSPF` (facts), `INSPB`
  (buttons), helpers `QA/inspector-lib.sh`, QA `inspector*.sh`.
- An AI layer's command + date: `AI_LAYER_CMD` / `_MADE`, the `drAI` chunk; paths through `INSP_home$`.

## CODE MODE

## Pieces

- `GUI/CODE-VIEW.BI/BM` (`CODEV_`): a dock panel (`DP_CODEVIEW` 21, name `codeview`,
  `DP_H_FLEX`, docked in the bottom row by `DOCK_codeview_place` from `DOCK_build_default`),
  `REGION_CODEVIEW` 46, actions 2962-2969 (`CODEV_ACT_*`: panel, copy, clear, all, exact, save,
  settings, inspect; not recorded by Actions), cfg `CODE_VIEW_PANEL` / `CODE_VIEW_PANEL_SCALE` (workspace keys).
- **The rows come from the undo history** (`HISTORY_RECORDS`, `HISTORY_PAYLOADS`), never from
  hooks in the tools: `CODEV_watch` (from `SCREEN_render`) rebuilds when a signature of count /
  current / sequences changes; `CODEV_lines$` writes one record's statements, cached per record
  by a key (`CODEV_CK` / `CODEV_CL`). A record kind with no writer becomes `' <label>`.
- Row flags `CODEVF_REDO` (after the undo point, dimmed), `_NEW` (the newest step, lit),
  `_OTHER` (another layer, dimmed), `_LAYER` (the `' LAYER: name` row before a layer change).
- CLEAR stores the largest `sequence` in `CODEV.fromSeq` (`UNDO_SEQ` never resets, so a new
  document needs no reset).
- Writers: LINE / RECT / ELLIPSE (`CIRCLE` + aspect) / FILL (`CODEV_fill$`: the seed is the left
  end of the clicked row - where DRAW's fill starts -, the border scanned out from it in the
  before image; `x1 = y1 = -32768` = a whole-layer fill -> `CLS , c`) / POLYLINE / BEZIER
  (`CODEV_poly$`) / BRUSH (`CODEV_brush$`: a `_MEM` diff of `img` vs `img2`, one-colour runs as
  `LINE`, single pixels `PSET`, past `CODEV_PIX_MAX` statements a comment). Apron: `CODEV_img_off%`.
- Phase 2: strokes come from their points, not the pixels - `PAINT_on` (TOOLS/BRUSH) calls
  `CODEV_stroke_seg` for the brush / dot tools, `HISTORY_record_brush` puts them in the record's
  payload (`CODEV_stroke_take`, before `HISTORY_commit_record`), `MOUSE_release_brush` /
  `_dot` clear them (`CODEV_stroke_reset`). **A BRUSH record's payload can also be the Text
  tool's `TXT1` block** (then `payloadOffset` is the font mode, not a point count) - check
  `LEFT$(payload, 4)` first - **or a smart shape's `SHP1` block** (`CODEV_ss_take`: then
  `payloadOffset` is its op count). Smart shapes: `CODEV_ss_begin` in each supported SS-*
  commit arms the capture, the SS-COMMON primitives add ops (`P` outline, `F` filled polygon, `A`
  arc, `L` line; `CODEV_SSD` > 0 while an outline / arc runs its own `SS_stroke_line`s),
  `SS_history_finalize` disarms (`CODEV_ss_end`). `CODEV_shape$` writes LINE / CIRCLE rows and
  finds PAINT seeds by drawing the same rows on a scratch image (walls: outlines, pixels already
  that colour in `img`, off-canvas) and flooding 4-way inside the fill polygons; "" falls back to
  the diff. Live text layers are listed from their current data under their
  LAYER_ADD row (no undo step while typing; `CODEV_text_sig$` in the watch key). CODE records of
  a DRAW STRING layer: `CODEV_code$` compiles the vals (the DSTR_ globals are scratch - it
  reloads the stepper after) and writes the baked DRAW; an earlier record of the same layer is
  a comment (`CODEV_redrawn%`). MOVE: real statements only when `CODEV_is_shift%`.
- Phase 3: EXACT (`CFG.CODE_VIEW_EXACT`, action 2966) writes every pixel-changing step as its
  uncapped diff (`CODEV_brush_diff$(i, CODEV_EXACT_MAX)`) after a `_DONTBLEND` row (record 0 -
  rows with record 0 must stay guarded); SAVE .BAS (2967) = `CODEV_program$` (rebuilds without
  the CLEAR mark, then lists again as it was). The EXACT flag is in the per-record cache key
  and the watch key.
- Phase 4: canvas <-> code. `CODEV_track` takes the hovered row's record into `CODEV.olRec`,
  `CODEV_bbox` finds what it covers (a LINE / RECT / ELLIPSE record's corners, else the diff of
  its before / after images, apron taken off), `CODEV_outline_render` draws a 2 px box in
  `CODEV_OUTLINE` on the scene (SCREEN_render beside `DSP_outline_render`; it is part of the
  scene, so a hover change sets `SCENE_DIRTY%`; `CODEV_build` drops it). A row click =
  `CODEV_goto` (undo / redo until there, as `HISTP_goto`). Right-click: `CODEV_right%` -> the
  dock menu (`CODEV_MENU_NEXT` / `DOCK_UI.menuCodev`, `CODEV_menu_build` / `_do`, values
  9201-9207).
- C5 (2026-12-22): SAVE .BAS with steps on 2+ layers = `CODEV_layered$` (an image per layer,
  `CODEV_id_at%` over a MKL$ id string, composited by zIndex at the end; EXACT: `_DONTBLEND`
  on each new image, the bottom one put raw, `_BLEND` before each other `_PUTIMAGE` -
  `_PUTIMAGE` does not blend when either image is `_DONTBLEND`; memory
  qb64-blend-onto-transparent-greys); rows cut at `CODEV_cols%`, the tooltip leads with the whole row. Decisions (dimmed
  other layers, `_RGB32` only): PLANS/CODE-MODE.md "Decided".
- Font (Rick 2026-12-22): cfg `CODE_VIEW_FONT` (8 / 14 / 16, 0 = FILE - saved as `FILE`),
  `CODE_VIEW_FONT_FILE`, `CODE_VIEW_FONT_SIZE`; `CODEV_font_ensure` (called by `CODEV_row_h%`,
  so the dock's sizes follow it) loads it when those change, `_LOADFONT(.., "MONOSPACE")`,
  frees the last file font; `CODEV_CW` / `CODEV_CH` are the cell (no longer a CONST). Settings
  > CODE section `CODEV_SETTINGS_SECTION` (markup h2 `j_codeview` + `SETUX_jumps$ "code"`; the
  BASIC tab marks it with `SETTINGS_jump_mark`); the panel's SETTINGS button / menu row 9208 /
  action 2968 = `SETTINGS_open_at SETTINGS_TAB_CODE, CODEV_SETTINGS_SECTION`. Dump `CODEVF font
  cellW cellH fromFile proportional row1W row1Len`. `CODE_VIEW_FONT_MONO` FALSE loads the file
  without MONOSPACE: the list measures text (`CODEV_shown$` cuts by `_PRINTWIDTH`,
  `CODEV_print_row` places each token where the text before it ends) - never `k * CODEV_CW`
  (for such a font only the width of "M"). QA `code-view-settings.sh` / `code-view-font-file.sh`
  / `code-view-font-prop.sh` - one applied
  OK per test (after one the QA viewport is resized, later clicks miss).
- Theme keys `CODEV_BG FG KEYWORD FUNC NUMBER COMMENT NEW_BG NEW_FG HOVER_BG REDO_FG DIM_FG
  OUTLINE` ([PANEL]); Theme Edit parts `CODEVL` (the list), `CODEVB:n` (buttons) and
  `CODEV:OUTLINE` (the outline on the canvas).

## Ids

A dock panel put in after `DP_DRAWSTR` moves every native panel's id up (`DP_PREVIEW` ... `DP_SWATCH`,
`DP_COUNT`); `WZ_TBED`, `PSURF_N` and the smoothing slots `HSC_*` follow from them. Write ids from the
constants, never as numbers.

## QA

`QA/tests/code-view.sh`: dump lines `CODEV` (panel), `CODEVB` (buttons), `CODEVR` (rows:
flags + text). It draws a line, a box, an ellipse, a fill and a dot, checks each row and the lit
newest row's pixel, undo / redo flags, the `' LAYER:` row, COPY (xclip), CLEAR / ALL, and
compiles the listed statements with `qb64pe -z`. `code-view-more.sh`: a brush stroke, a
whole-layer move, a DRAW STRING layer moved (DRAWN AGAIN BELOW), a live text layer, `-z`. `code-view-roundtrip.sh`: SAVE .BAS through the save dialog
(BackSpaces + a typed absolute path), Save As a PNG, the program compiled and run headless =
DRAW's pixels, native and EXACT. `code-view-canvas.sh`: hover outline (dump line
`CODEVO olRec x1 y1 x2 y2 historyCurrent`), row click, the right-click menu (DMENUR 9201-9207),
Copy This Line, Exact checked. `code-view-tips.sh`: a row's tooltip (the TIP dump joins its
lines with " / "), a long `_PRINTSTRING` row's tooltip = the whole statement. Tests listing panels that are hidden (e.g.
`workspace-all-floating.sh` HIDDEN) must name `codeview`. `code-view-shapes.sh`: smart shapes
(SELBARC KIND chips 66+, FILLED 77) - rows per shape, SAVE .BAS run headless within 2% of DRAW's
pixels.

Folding (2026-12-22, Rick: "like a code folding? ... [x] Auto-collapse multiple statements > 20"):
`CODEV_build` hands each step's rows to `CODEV_add_group`: 2+ rows -> the first gets
`CODEVF_FOLD` (16, a twirl in the gutter `CODEV_gut_w%` = max(8, rowH) left of the text);
folded (`CODEV_shut%`: the twirl's choice `CODEV_FST/FSQ` per record + sequence, else cfg
`CODE_VIEW_FOLD` and more than `CODE_VIEW_FOLD_ROWS`) adds `CODEVF_SHUT` (32) and keeps the rest
in `CODEV_BODY` / `CODEV_NHID` instead of rows. **Rows are display**: `CODEV_text$` (COPY)
appends a folded row's body; `CODEV_program$` builds with `CODEV_NOFOLD`. A twirl click
(`CODEV_click%`, x in the gutter) = `CODEV_fold_toggle` (rebuild without `CODEV_follow`). Pixel
listings (`CODEV_pixels$`, cap `CODEV_PIX_MAX` 2000) lead with `' LABEL (x1, y1)-(x2, y2), colour`
(the diff's box `CODEV_DX1..`). Dump `CODEVZ row hidden`. QA `code-view-fold.sh`.
