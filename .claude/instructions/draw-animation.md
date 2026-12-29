# DRAW — Animation (phase 1: frames on the sheet)

Plan, decisions and the phases still to come: `PLANS/ANIMATION.md` (round 1 Q-01..Q-31,
round 2 R-01..R-12). Checklist: `.claude/TASKS-ANIMATION.md`. Branch: `animation`.

---

## The model: the canvas is the sprite sheet

- A **frame** is a `frameW x frameH` cell of the canvas. Frame N is the Nth cell in reading
  order (left to right, then down). `margin` px from the canvas edges, `gutter` px between
  cells (both default 0, R-02). Columns fit the canvas width (`ANIM_fit%`).
- **Layers span the sheet.** Each layer's cell is its drawing for that frame. Every tool,
  zoom, selection and effect works unchanged, so there is no frame store and no layer-buffer
  swapping. The ~300 `LAYERS(CURRENT_LAYER%)` call sites are untouched.
- `ANIM.count` frames (<= cells; the rest are **spare** cells, drawn dotted).
  `ANIM.wanted` is the count asked for (load, frame ops). A layout with fewer cells shows
  fewer frames, and they come back when a later layout fits them, so stepping the frame
  size through a smaller layout loses nothing.
- `ANIM.current` (1-based) is outlined on the frame grid. Holds are `ANIM_HOLDS(n)`, ticks at
  `ANIM.fps` (0 = 1). `ANIM.loopMode` is `ANIM_LOOP_FWD/REV/PING/ONCE`.
- A plain picture has `ANIM.active = FALSE`. Everything is additive: nothing changes for a
  document without frames.

**The ANIM menu** (`MENUBAR_init`, Personas P3, 2026-11-12) fits one screen (254 px at QA
scale): top level = Animation Panel, First / Previous / Next / Last Frame, Play, AnimPaint,
Soundtrack..., Remove Soundtrack, Full-Screen Preview; flyouts (`MENUBAR_register_submenu_parent%`
/ `_child`) FRAMES, SET UP, VIEW, ANIMBRUSH, MOVE BRUSH, CLIP LAYER, CLIP LANES, CLIP SOUNDS,
EXPORT. Checkbox children get `hasCheckbox` through `MENUBAR_last_checkbox act`. CLIP LANES /
CLIP SOUNDS (`MENU_IDX_CLIPLANES` / `MENU_IDX_CLIPSOUNDS`) grey with CLIP when there are < 2
frames. Flyout geometry in QA: the open flyout dumps `POPUP flyout-gen x y w h`; rows like a
dropdown (row k centre = y + 9 + 12(k-1), dividers 5 px) - `anim-menu.sh` `am_fly`.

**Starting one:** a plain picture has no frames, so the ANIM menu greys out the frame commands until `Num +` / ANIM > Frames > Add Frame. Lightbox / Panes / X-Sheet / Onion Skin are views of the frames: greyed **and shown unchecked** on a plain picture (`MENUBAR_update_checkboxes`; their DRAW.cfg settings are kept and apply once there are frames - field kit T-3, the X-Sheet could not be unchecked there). A refused frame command says `ANIM_NO_FRAMES$` (how to start). Rick's T-3 decision (2026-11-09): every item that needs frames is greyed on a plain picture too (copy / cut / paste frames, replace FG, Frame Grid, Preview Shows Frame, onion tint, both clips, reference / same layer, link / unlink, tags, notes, soundtrack, full-screen preview, every export and Export Scale) - the toggles shown unchecked; only Animation Panel, Add Frame, Add Blank Frame, Detect Frames, Create Frames from Grid and Import PNG Sequence stay. File > New Animation... (`ANIM_ACT_NEW` 2562, `ANIM_NEW_action` in TOOLS/ANIM-IMPORT) asks "WxH N [@FPS]" (`DRAW_input_box_ex$`, remembered) and makes a new document (`DRW_create_canvas_at_size`, fresh history) of ceil(sqrt(N)) columns, sheet <= 4096. QA dump `ANIMMENU id:checked:enabled` (the four views) + `ANIMMENUX` (every 2500-2599 item), `anim-menu-plain.sh`, `anim-new-animation.sh`. `ASSETS/TEMPLATES/ANIMATION/*.png` (16 / 32 / 64 / 128 square x 8 frames, 320x200 x 4, 15 fps) are blank sheets with a `drAn` chunk, made by DRAW itself (`DRAW.run sheet.png --export out.draw` from a transparent PNG carrying a v1 drAn), so File > New from Template opens them with frames.

## Files

| File | Role |
|---|---|
| `TOOLS/ANIM.BI/BM` | State + pure math: layout (`ANIM_set_layout%`, `ANIM_cols/rows/cells%`, `ANIM_cell_rect%`, `ANIM_rect_at`, `ANIM_span&`, `ANIM_frame_at%`), holds, stepping, `ANIM_serialize$ / ANIM_deserialize%`, frame-op planner (`ANIM_plan%`, `ANIM_op_refusal$`, `ANIM_sheet_h&`, `ANIM_apply_plan`), playback (`ANIM_play_start% / _next% / _advance% / _stop`). Touches only `ANIM*` and `SCRN.canvasW/H`, so **`QA/unit/anim-unit.bas` tests it headless** (110 checks) |
| `TOOLS/ANIM-VIEW.BI/BM` | Frame grid overlay (`ANIM_VIEW_render_grid`, View > Frame Grid 2500), frame keys (numpad + Alt), `ANIM_VIEW_goto`, play toggle + tick, the Preview window's frame view, the `ANIM` QA dump line |
| `TOOLS/ANIM-OPS.BI/BM` | Frame operations, layout changes (re-slice / resize), timing changes, whole-sheet snapshots, the undo record, `ANIMC` dump line |
| `GUI/ANIM-PANEL.BI/BM` | The Animation panel (2505): FPANEL window like `GUI/PEN-PANEL` (dock slot `DP_ANIM`, `REGION_ANIM_PANEL`, `WZ_*`, auto-hide, F11, workspace element `ANIM_PANEL`, `ANIM_PANEL_VISIBLE/X/Y`) |
| `TOOLS/ANIM-CANVAS.BI/BM` | In the lightbox the current frame is the canvas: `ANIM_CV_rect%` (the cell, else the whole canvas), `ANIM_CV_bounds%` (opaque bounds of a layer inside a rect, apron-aware), `ANIM_CV_shift` (shift one cell, cut off at its edge), `ANIM_CV_align` (1901-1908), `ANIM_CV_scale` (317 318 331 333), pane Move guides (`ANIM_CV_move_begin` / `_move_guides`), `ANIM_CV_TF_F` (the transform's frame), the `ANIMCV` dump line |
| `TOOLS/ANIM-LB.BI/BM` | The lightbox view (2.1): layout (`ANIM_LB_layout`, bands strip / transport bar / editor, `ANIM_LB_area` + `ANIM_LB_clear_floats`), `ANIM_LB_render` (cut from the composite), transport bar controls `LB_CTL_*`, `ANIM_LB_mouse`, the `ANIMLB` / `ANIMLBC` / `ANIMLBP` dump lines; drawing in the panes (2.2): the pane view (`ANIM_LB_view_push / _pick / _pop`, `ANIM_LB_pane_view%`), overlays (`ANIM_LB_overlay_begin% / _end`), strokes clipped to a frame (`ANIM_LB_clip_*`) |
| `TOOLS/ANIM-IMPORT.BI/BM` | Bringing frames in (phase 5): `ANIM_GIF_import%` (5.1, from `DRW_load` after `GIF_load_cycling%`), `ANIM_ASE_apply` (5.2, from `FILE_ASE_load`), shared `ANIM_IMP_grid%` / `ANIM_IMP_fps%` |
| `INPUT/NUMPAD.BI/BM` | Numpad keys from bu1ld0r: `NUMPAD_poll` (`_KEYDOWN` edges), `NUMPAD_dev` ([Linux] device ids = X11 key code + 1, catches taps quicker than a frame), `NUMPAD_of%` (which numpad key a plain code could be), `NUMPAD_sent%` |

## Action ids (2500-2599)

| Id | Action |
|---|---|
| 2500 | Frame Grid (View + ANIM menu, `CFG.FRAME_GRID`) |
| 2501-2504 | First / previous / next / last frame (`ANIM_VIEW_goto`; previous / next wrap) |
| 2505 | Animation panel (View + ANIM menu) |
| 2506 | Play / stop (`ANIM_VIEW_play_toggle`) |
| 2507 | Preview Shows Frame (`CFG.PREVIEW_SHOWS_FRAME`) |
| 2519 | Lightbox on / off (`CFG.LIGHTBOX`, Num 0) |
| 2520 | Lightbox panes 1 → 3 → 5 → 7 (`CFG.LIGHTBOX_PANES`, Num *; 1 = the big frame) |
| 2593 | Big Frame + X-Sheet (`ANIM_LB_big_toggle`: lightbox on, 1 pane, X-sheet on; again = 3 panes; checked = `ANIM_LB_big_on%`). Rick 2026-11-12: "see the XSHEET without the lightbox ... a single cell that spans the entire bottom area ... like DP". One pane needs nothing else: every pane loop is `current + k - panes \ 2`, and panes already zoom / pan (lightbox zoom). Test `anim-big-frame.sh` |
| 2521 | Clip strokes to the frame in the lightbox (`CFG.CLIP_FRAME_LIGHTBOX`, on by default) |
| 2522 | Clip strokes to the frame in sheet view (`CFG.CLIP_FRAME_SHEET`, off by default) |
| 2523-2526 | Copy / Cut / Paste Frames as New / Paste Frames Over (`ANIM_OPS_clip_action`, 2.5) |
| 2527 | Onion skin on / off (`CFG.ONION_SKIN`, Num /; lightbox only) |
| 2528 | Onion skin red / blue tint (`CFG.ONION_TINT`) |
| 2529 | Replace FG color with BG in the selected frames (`ANIM_OPS_swap_fg_bg`; sheet view too) |
| 2530 | Reference Layer - the current layer (`ANIM_LF_toggle ANIM_LF_REF`) |
| 2531 | Layer Same on Every Frame - the current layer (`ANIM_LF_toggle ANIM_LF_SAME`) |
| 2532 | Export Animated GIF... (`ANIM_EXPORT_action`, `TOOLS/ANIM-EXPORT`) |
| 2533 | Export Scale 1x / 2x / 4x (cycles `CFG.ANIM_EXPORT_SCALE`; the menu label shows the scale - `MENUBAR` per-item block, F4) |
| 2534 | Export PNG Sequence... (`ANIM_PNGSEQ_export%`) |
| 2535 | Export Sprite Sheet + Frame Data... (`ANIM_SHEET_export%`: .png + .json + .bi) |
| 2536 | Export Animated PNG (APNG)... (`ANIM_APNG_export%`) |
| 2537 | Export BAS Player (DATA)... (`ANIM_BAS_export%`) |
| 2538 | Export BAS Player + Sheet PNG... (`ANIM_BAS_sheet_export%`) |
| 2539 | Full-Screen Preview (`ANIM_FS_show`, `TOOLS/ANIM-FS`, Num .) |
| 2541 / 2542 | Link Cells / Unlink Cells (`ANIM_LK_action`, `TOOLS/ANIM-OPS`, the current layer, the selected frames) |
| 2610 / 2611 | Hold for N Frames... / Release Hold (`ANIM_LH_action`, `TOOLS/ANIM-OPS`: per-layer holds as linked cells in a row) |
| 2543 / 2544 | Tag Frames... / Delete Tag (`ANIM_TG_action`, `TOOLS/ANIM-OPS`, 4.4) |
| 2545 / 2546 | Frame Note... / Clear Frame Note (`ANIM_NT_action`, `TOOLS/ANIM-OPS`, 4.5) |
| 2547 | Detect Frames (`ANIM_DT_action`, `TOOLS/ANIM-IMPORT`, 5.3: the sheet's grid from its gaps) |
| 2548 | Import PNG Sequence... (`ANIM_SEQ_action`, `TOOLS/ANIM-IMPORT`, 5.4; CLI `--sequence FILE`) |
| 2549 / 2550 | Soundtrack... / Remove Soundtrack (`ANIM_SND_action`, `TOOLS/ANIM-SOUND`, L.1) |
| 2552-2559 | the SOUND rows (F6): Add Sound Here... / on a New Track... / Copy / Cut / Paste / Delete / Split / Remove Clip (`ANIM_SND_action`) |
| 2560 / 2561 | Add Empty Track / Remove Track (the SOUND rows; `ANIM_SC_XTRA`, `ANIM_SC_drop_trk%`) |
| 2551 | Create Frames from Grid (`ANIM_GRID_frames_action`, `TOOLS/ANIM-IMPORT`, F8: frame = `GRID.gridWidth` x `gridHeight`, no gutter / margin, frames up to the last drawn cell; one undo step; `anim-frames-from-grid.sh`) |
| 2540 | X-Sheet in the lightbox's top band (`ANIM_XS_toggle`, `TOOLS/ANIM-XS`, `CFG.XSHEET`, Num 8, chip `LB_CTL_XS`) |
| 2510-2518 | Frame ops: op = id - `ANIM_ACT_OP0` (2509) = `ANIM_OP_APPEND` .. `ANIM_OP_REVERSE` (`ANIM_OPS_action`; Shift on Add = blank) |
| 2599 | Export ANSIMATION (TEXTMODE)... (`ANSMX_action`, `TOOLS/ANSIMATE-IO`; dialog `GUI/ANSIMATION`): the frames as a diffed, baud-padded `.ans`, an asciinema `.cast` or a QB64 player `.bas`. See draw-textmode.md "ANSIMATION export" |
| 2910 | Import ANSIMATION... (`ANSMI_action`, `TOOLS/ANSIMATE-IO`; dialog `ANSID_dialog%` in `GUI/ANSIMATION`): an animated .ans as a new document of TEXTMODE frames + holds (outside 2500-2599, which is full) |
| 2911 | Record Take on / off (`TAKE_command`, `TOOLS/TAKE`): RECORD TAKE on the TEXTMODE layer in front; ANIM > TAKE (TEXTMODE) and the status bar's TAKE badge. See draw-textmode.md "RECORD TAKE" |
| 2912 | Delete Take (asks first) |
| 2913 | Export Take... (`TAKEX_action`, dialog `TAKED_dialog%`): the take as an ansimation (.ans / .cast / .bas), timing REAL / CAPPED / EVEN, SPEED, FPS, TRIM; CLI `--export-take` |
| 2914 | Take to Frames... (`TAKEF_action`, dialog `TAKEF_dialog%`): the take's key screens (at its pauses / every n changes) as a new document of frames, built by `ANSMI_sheet%` (shared with Import ANSIMATION) |
| 2620-2628 | Clip layers (`CLIP_action`, `TOOLS/CLIP`): Place AnimBrush as Clip / Bake Clip to Pixels / Mode Loop, Ping, Once, Hold, Rev (2622-2626) / Flip X / Flip Y - see "Clip layers" below |

Grep before adding one (CLAUDE.md gotcha 17).

## Keys

- **Numpad:** 1 / 4 / 5 / 9 first / prev / next / last, `+` add (Shift: blank), Enter play, 0 lightbox, `*` lightbox panes, `/` onion skin, `.` full-screen Preview.
  Frame keys whatever the Num Lock state, only while the sheet has frames (Num + on a plain
  picture too: `ANIM_key_ok%`). Not while typing, dragging, in a menu / palette / dialog,
  with Ctrl / Alt (`ANIM_keys_free%`).
- **Why not `_KEYHIT`:** DRAW drains `_KEYHIT` after render (`KEYBOARD_input_handler_loop`
  and the Ctrl / Alt branch), so the main loop's `k&` rarely sees a key (memory
  `keyhit-drained-after-render.md`). Presses come from `_KEYDOWN(100256+n)` (Num Lock on) /
  `_KEYDOWN(200000+n)` (off) edges and the device queue. `ANIM_numpad_tick` (DRAW.BAS, after
  `NUMPAD_poll`) fires them, and the plain-code **twins** (`_KEYHIT` 1, INKEY$ 2) are then
  dropped by `ANIM_numpad_code%` / `ANIM_numpad_inkey%`, so a numpad 4 does not also set
  opacity 40%.
- **Num Lock off** sends arrows / Home / End / PgUp. `ANIM_keydown%(kc)` masks those
  `_KEYDOWN` reads while that numpad key is held on a sheet, so they don't also nudge / page.
  Every arrow / page read in `INPUT/KEYBOARD.BM` goes through it, never a raw `_KEYDOWN(18432)`
  (numpad 8 on the Mac moved the picked object a pixel, 2026-12-24).
- **Laptop keys** go through the dispatcher (`INPUTS_register_all`): `Alt+,` / `Alt+.` /
  `Alt+Home` / `Alt+End` / `Alt+/`. They appear in SHORTCUTS.md's generated index.
- QA: send Alt chords with the harness `key` (it holds the modifier for `_KEYDOWN`); raw
  `xdotool key` is too quick.

## Frame operations (`TOOLS/ANIM-OPS`)

The sheet is always in play order (R-04), so an op moves pixels:

1. `ANIM_op_refusal$` (no frames, only frame, first / last, sheet too big) and
   `ANIM_OPS_busy$` (live transform / floating move / import / text edit / stroke). A
   refusal flashes in the status bar.
2. `ANIM_plan%(op, newCount, newCur)` fills `ANIM_SRC(1..newCount)`: new frame n shows old
   frame `ANIM_SRC(n)`, 0 = blank. This is pure and unit-tested. **The outputs are BYREF
   INTEGERs**: passing LONGs gives QB64 a temp copy and the results never come back.
3. Growth: `ANIM_sheet_h&(newCount)` > canvas height -> `ANIM_OPS_resize_keep_view` (by
   whole rows, R-03). It keeps zoom / scroll and records no Resize Canvas step.
4. `ANIM_OPS_move_cells`: per layer, a copy, then each cell 1..max(old, new) is cleared and
   given its source cell (`_DONTBLEND`, apron offsets - gotcha 14). Margins, gutters and the
   space past the cells are left alone. (Vector layers: `VANM_frame_op` moves their objects,
   see `draw-vector-layers.md`.) **Text and symbol-child layers stay put** (text is
   redrawn from its words, a linked copy from its parent); groups have no pixels.
5. `ANIM_apply_plan`: the holds follow their frames (blank = 1), count = wanted = newCount.
6. One undo record (below), `INVALIDATE_canvas`, status "Add Frame: frame n of m".

**Plain picture + add (R-08):** `ANIM_OPS_first_frame` sets frame size = canvas and doubles
the canvas width, so frame 2 goes beside frame 1. After that, R-03's rows rule applies. One
undo step back to the plain picture.

## Changing the layout of a drawn sheet (R-07)

Panel W / H / gutter / margin go to `ANIM_OPS_relayout`:

- **Re-slice** (`ANIM_SIZE_RESLICE`): `ANIM_set_layout%`. The grid moves, the pixels stay,
  and frames are clamped to the canvas.
- **Resize** (`ANIM_SIZE_RESIZE`): `ANIM_OPS_resize_frames%`. The canvas refits the same
  columns x rows at the new size (`ANIM_span&`), and each old cell's drawing goes to its new
  cell, cropped or padded at its top left (`LAYERS_demote_all` first). Content outside the
  cells is dropped. This is undoable.
- **The ask:** on an active sheet with `ANIM_SIZE_MODE = ANIM_SIZE_ASK` and anything drawn
  (`ANIM_OPS_sheet_drawn%`, a row-vs-zero scan), the step waits in `ANIMP.pendRow / pendD`.
  The panel then shows "RE-SLICE OR RESIZE?" with both chips lit. Picking a chip sets the
  mode and runs the waiting step. Any other control, or closing the panel, drops it. The
  answer is per document: `ANIM_reset` clears it, and `ANIM_deserialize%` (undo / redo)
  keeps it. An empty sheet just re-slices. This is a non-blocking question (no modal: QA
  and held steppers).

## Undo (`HISTORY_KIND_ANIM_FRAMES` = 21)

`ANIM_OPS_snapshot$(withPixels)` is deflated: canvas W/H, `ANIM.wanted`, `ANIM_serialize$`,
then (withPixels) every non-group layer `slot, w, h, raw RGBA`. Re-slice and timing changes
take no pixels (cheap). `HISTORY_record_anim_frames` stores `MKL(len before) + before +
after`, with `payloadLength` set, so it is saved with the document. Undo / redo call
`ANIM_OPS_restore`: resize back if needed, reallocate a layer whose buffer size differs (as
`HISTORY_apply_layer_snapshot`), `_MEMPUT`, then frames via `ANIM_deserialize%` + wanted.
It stops playback first.

**Held stepper = one step:** `ANIM_OPS_record(..., pressKey)`. While the top record is this
press's (`ANIM_OPS_LAST_KEY / _REC`, no redo tail), the new "after" replaces the old one.
`ANIMP.pressKey` increments on every fresh panel press.

**Export rows (F4, field kit T-17):** under the onion rows, `ANIMP.yScale` = SCALE + chips
1X 2X 4X (`ANIMP_CTL_SCALE0` 36-38, the current one lit; sets `CFG.ANIM_EXPORT_SCALE` +
`CONFIG_save`) and `ANIMP.yExport` = EXPORT + GIF APNG BAS (`ANIMP_CTL_EXP0` 39-41 ->
`ANIM_ACT_EXPORT_GIF / _APNG / _BAS`; greyed without frames). Both rows are 4-chip rows with the
label in slot 0. `ANIMPL` ends `... yScale yExport exportScale`. QA: `anim-panel-export`.

**Number boxes (F1, field kit T-6):** every stepper row's number - the 6 layout / timing rows
and the 3 onion rows (box ids `ANIMP_ROWS + 1..3`) - also takes the wheel, a middle click, a
drag and a click (`ANIMP_value_at%(nx, ny, whole)`: `whole` = anywhere on the row, for the
wheel and middle click; else only the value between - and +). `ANIMP_box_step / _set /
_reset% / _type` route to `ANIMP_step` or the onion CFG. Wheel (`ANIMP_wheel%`, hooked in
`MOUSE_handle_gui_panels` after `ANIMP_mouse_input`; it eats the wheel anywhere over the
panel): up = more, Shift = 10; ticks on one row within 0.8 s share a `pressKey` (one undo
step). Middle click: gutter / margin 0, FPS `ANIM_FPS_DEFAULT`, hold 1, onion 1 / 1 / 40; W / H
have no default (status hint). A press on the number sets `ANIMP.vRow`: moving
`ANIMP_DRAG_PX` (3) viewport px a step, up = more, Shift x10, one undo step; a release without
moving opens `DRAW_input_box_ex$` (autoselect) to type it. A layout row on a drawn sheet still
waits for RE-SLICE / RESIZE (`pendRow`; a drag stops there).

## Playback

- `ANIM_PLAY` (`playing`, `dir`, `fromF..toF`, `nextT`). `ANIM_play_start%` (count >= 2;
  play once from the last frame starts over), `ANIM_play_next%` (per loop mode, 0 = once
  ended), `ANIM_play_advance%(t)`: at most 4 steps a call, resyncs after a stall (no
  burst), handles TIMER's midnight wrap.
- `DRAW.BAS`, beside the palette-cycling tick: `IF ANIM_play_tick% THEN FRAME_IDLE% = FALSE:
  SCENE_CHANGED% = TRUE: GUI_NEEDS_REDRAW% = TRUE`, and `IF ANIM_PLAY.playing THEN
  FRAME_IDLE% = FALSE`. The loop stays live only while playing, and the scene rebuilds only
  when the frame changes.
- **Drawing blocked** (Q-22): `MOUSE_should_skip_tool_actions%` turns a press during playback
  into a chrome click (`MOUSE.UI_CHROME_CLICKED%`, consumed until release, gotcha 5). Pan
  still works. Frame ops, layout changes and undo stop playback.
- The range is all frames for now. `fromF / toF` are ready for the strip selection (2.3) and
  tags (4.4).
- **Preview window:** with frames on and `CFG.PREVIEW_SHOWS_FRAME`, `PREVIEW_render`
  (non-float mode) calls `ANIM_VIEW_preview_blit`: the current cell fitted, at a
  whole-number zoom when it fits, centred, with no follow crosshair. So it plays along.

## Lightbox (`TOOLS/ANIM-LB`, 2.1)

The **Animate** built-in workspace (L.2, `ASSETS/WORKSPACES/animate.workspace`) is `[CHROME] ANIM_PANEL=SHOW` (+ layers, charmap / 3D / browser hidden) and `[OPTIONS] LIGHTBOX=1 ONION_SKIN=1 FRAME_GRID=1` - an overlay, so Default / leaving puts the user's view back and DRAW.cfg never sees it. QA: `workspace-animate.sh` (13, incl. a toggle inside the workspace sticking - the guard fix in draw-workspaces.md).

- **A view, not a mode:** `ANIM_LB_showing%` = `CFG.LIGHTBOX` and the sheet has frames. In
  `SCREEN_render` it replaces the whole canvas branch (normal and tile mode): `RENDER_layers`
  composites with its blit thrown off screen (`useComposite` is forced while showing, so
  `CANVAS_CONTENT_SRC&` is a canvas-size composite, the one the Preview reads), then
  `ANIM_LB_render` cuts every frame from it. The frame grid, symmetry, the border, the
  ref image, CRT, the text hover outline and the scrollbars are sheet-view things and are
  skipped; tool previews, smart guides and the pointer are drawn through the pointer's pane
  (below). **Grids** (VIEW > GRID, pixel grid, char grid - field kit R-32) go over every pane,
  on top of the picture: `ANIM_LB_grids` after `ANIM_LB_render`, `RENDER_grids` through
  `ANIM_LB_overlay_begin%` per pane, so they line up with the sheet (as snapping does).
  **Marching ants** go through every pane too (`SCREEN_render` after `SkipToPointer:`, only
  while a selection shows) - each clips to its own picture, so they stay with their frame when
  the pointer moves to another pane (R-27). Test `anim-lightbox-overlays.sh`. It is drawn before the scene cache, so it only
  re-renders when the scene does (a frame step, a playback tick, a canvas change).
- **Bands:** strip = a quarter of the area (cells are the band's height, the frame's shape,
  integer zoom, scrolled so the current frame stays in view), the transport bar (one
  `FPANEL.rowH` row; low-priority controls drop out when it is narrow so the seek bar keeps
  24 px), the editor (panes, current in the middle; a pane past either end is drawn empty).
  Checks: cut from `TRANSPARENCY.blueprint&` (`TRANSPARENCY_ensure_blueprint`, split out of
  `TRANSPARENCY_render`) for the same cell, so they scale with the art as in sheet view.
- **Area:** `ANIM_LB_area` = the canvas work area (between the docks, under the menu / text
  bar, over the status bar, beside the Browser band); `ANIM_LB_clear_floats` then moves an edge
  in past a floating window that touches it over the strip / bar (the user's Color Mixer sits
  top-left), never below half the width. `hx1 / hx2` keep the whole width for hit tests.
- **Input:** `ANIM_LB_mouse` at the top of `MOUSE_should_skip_tool_actions%`: any press in the
  work area while showing is a chrome click (gotcha 5 lifecycle); a left press on a transport
  control runs it. `POINTER_build` shows the arrow there - except over a pane's picture
  (`ANIM_LB_pane_at%`), where the press goes to the tool (`strokePane` = that pane until every
  button is up).
- **Drawing in a pane (2.2) - the pane view:** DRAW.BAS wraps `MOUSE_input_handler` in
  `ANIM_LB_view_push` / `ANIM_LB_view_pop`; `ANIM_LB_view_pick` (in `MOUSE_drain_update_state`,
  just before the canvas mapping) sets `SCRN.zoom / offsetX / offsetY` to the view that puts
  the pane's frame cell on its picture (`ANIM_LB_pane_view%`: the inverse of the mapping
  `dx = (SCRN.w - zw) \ 2 + offsetX + panelShiftX`) and tile mode off. So every tool maps,
  paints, previews and commits in that cell with no tool code changed. The pane is the stroke's
  pane, else the one under the pointer, else the middle one (`vPane`). Pop puts the real view
  back; a zoom or pan the handler made in the pane view is kept as the lightbox's own first
  (below).
- **The drawing pane (F2, field kit T-7):** every pane takes strokes, so the pane a stroke goes
  into - `strokePane` mid-stroke, else `ANIM_LB_pane_at%` under the pointer on `REGION_CANVAS`
  (none while playing) - is `ANIM_LB.drawPane`, tracked by `ANIM_LB_draw_pane_track` (end of
  `ANIM_LB_view_pop`, every frame; it dirties the scene only when the pane changes).
  `ANIM_LB_draw_pane_ring` draws 2 px of theme `ANIM_FRAME_DRAWING` (magenta, 255,70,200) plus a
  dashed (`&HF0F0` over black) outer px outside the outline already there (the current frame's
  2 px blue); its label turns that colour. A theme without the key falls back to magenta. Dump:
  `ANIMLB ... pad drawPane`. QA: `anim-lightbox-drawpane`.
- **Shift crosshair (field kit T-23):** `RENDER_crosshair_and_command_palette` draws it only
  when the pointer is over pane `ANIM_LB.vPane` (REGION_CANVAS), between
  `ANIM_LB_overlay_begin%` / `_end` - the pane's view, clipped to the pane; never over the strip
  or bar. Test: `anim-lightbox-crosshair.sh`.
- **Zoom (field kit T-9):** every pane shows its frame at `ANIM_LB.vz` (0 = fitted,
  `ANIM_LB_pane_fit!`), its corner at `vrx / vry` from the pane's; a picture bigger than its pane
  is built in a pane-sized scratch (`ANIM_LB_draw_zoomed`, `ANIM_box_begin& / _end`,
  `ANIM_put_view` - only the source pixels that land are put) so it stops at the pane's edge, and
  `ANIM_LB_vis` gives the part that shows (hit test, overlays, outline, label). Input is not
  special-cased: `ANIM_LB_view_pick` records the view it set (`pickZ / OX / OY / K`) and
  `ANIM_LB_view_absorb` (next pick, and pop) turns any change into `vz / vrx / vry`
  (`ANIM_clamp_pan`: inside the pane while it fits, no gap once bigger; at or below the fit =
  fitted). So Ctrl+wheel (`ANIM_LB_pane_wheel%`, next to the strip wheel), the Zoom tool,
  middle / Space drag and Shift+wheel all work. View > Zoom In / Out / Reset (406 / 407 / 405,
  Ctrl+= / - / 0) go to `ANIM_LB_zoom_cmd%` while it shows (about the middle pane; 405 = fit).
  The **plain wheel** over the panes steps frames (down = later, stops at the ends; Rick
  2026-11-08). A frame size change resets to fitted. Dump `ANIMLBZ zoom% rx ry`; `ANIMLBP` gives
  the whole picture rect (may exceed the pane). **The wheel anchor** (`WHEEL_zoom_at_cursor`,
  `ZOOM_adjust_offset`) now counts `SCRN.panelShiftX / Y` as the mouse mapping does - before, the
  pixel under the pointer drifted by the shift on every step, in sheet view too.
  The Preview's frame view has its own zoom (`ANIM_VIEW.pvZ / pvRX / pvRY`,
  `ANIM_VIEW_preview_fit! / _zoom%` from `PREVIEW_mouse_scroll`; dump `ANIMPV`). QA:
  `anim-lightbox-zoom.sh`.
- **Overlays:** `ANIM_LB_overlay_begin%` sets the same view for `vPane`, swaps `SCRN.CANVAS&`
  for a scratch image (pane picture cleared), and `_end` copies only the picture rect back, so
  an overlay never spills out of its pane. Wrapped: the import / crop / transform / fill-adj /
  `RENDER_tool_previews` block (with `dx / dy / zw / zh` recomputed for the view), the selection
  overlay + smart guides after `SkipToPointer:`, and `POINTER_draw` in `POINTER_render`.
  `ANIM_LB_skip_overlay%` is the guard inside those routines. The dirty-rect and status-only
  fast paths are off while showing (their rects are in sheet coords): a cursor frame copies the
  whole scene cache and redraws the overlays.
- **Clip to the frame (R-06):** a press in a pane (with `CLIP_FRAME_LIGHTBOX`) or on the canvas
  in sheet view (`ANIM_LB_sheet_press`, with `CLIP_FRAME_SHEET`) starts `ANIM_LB_clip_begin f`:
  a copy of the current layer. After every mouse frame (`view_pop`) everything outside the cell
  is put back from it (only inside this frame's `COMP_DIRTY_*` rect when set; apron offset,
  gotcha 14), and in full from `HISTORY_store_after_image` (`ANIM_LB_clip_finish`) so the undo
  step stores the clipped result. Skipped for marquee / picker / zoom / pan / text / move, an active
  transform, and text / group layers; it ends when the buttons are up. Known limit: tools that commit after
  the release (polyline, bezier) are not clipped.
- **Clip off: strokes follow the panes (B9):** with `CLIP_FRAME_LIGHTBOX` off, a freehand
  stroke (`ANIM_LB_freehand%`: brush, dot, spray, eraser) is still clipped to its pane's frame
  (`ANIM_LB.follow`), and `ANIM_LB_follow_step` (from `view_pop`) moves it on when the pointer
  is over another pane: `strokePane` / `vPane` switch, the last point (`MOUSE.X/OLD_X/UNSNAPPED/CON`,
  `DOT.LAST_*`, `BMIX.last*`) is shifted by `(oxK - oxN) / z` - the same screen spot seen
  through the new pane's view - so the next segment starts at the pane's edge, and the clip
  restarts on the new frame (its copy holds the stroke so far). One undo step. Before, the
  stroke ran past the cell into its sheet neighbour (the next cell in the row, or off the
  sheet). Shapes keep the start pane's view, unclipped. Test: `anim-lightbox-follow.sh`.
- **The strip (2.3):** `ANIM_LB_strip_at%` (cell + half the gap either side). A left press runs
  `ANIM_LB_strip_press` (R-12 via `ANIM_SEL_click`; a plain press on a frame already in a
  multi-selection only makes it current and collapses on release - it may be a drag), then
  `ANIM_LB_strip_hold` every frame until the release (chrome click throughout): 4 px of
  motion without Ctrl / Shift = a drag, `sDrop` = `ANIM_LB_strip_slot%` (before the frame whose
  left half the pointer is over), a marker between cells, past the strip's ends it scrolls a
  frame per 0.25 s; the release sets `ANIM_MOVE_TO` and runs `ANIM_OPS_run ANIM_OP_MOVE_SEL`
  (one undo step; refused = no step when dropped in place). The wheel over the strip
  (`ANIM_LB_strip_wheel%`, after the layer panel in the mouse chain) scrolls a quarter of it;
  `lastCur` makes the layout bring the current frame back only when it changes. Selected
  frames (2+) are tinted with `ANIM_FRAME_current` at alpha &H50 and outlined.
- **Transport bar sizes (F3, field kit T-11):** the number boxes (TIME, FPS, COUNT) print in the
  theme UI font at 2x (`ANIM_LB_big_ensure`: `GLOBAL_FONT_FILE` at `2 * GLOBAL_FONT_SIZE` =
  Tiny5 16; `ANIM_LB_big_w% / _big_text`, falls back to the panel font). Every control is
  `ANIM_LB.rowH` (= max(`FPANEL.rowH`, bigH + 6)) tall inside `LB_BAR_PAD` (4) px, so
  `barH = ANIM_LB_bar_h%` (30 at Tiny5 8; `ANIM_LB_clear_floats` uses it too). Chips are
  padded by 2 x fontW. `ANIM_LB_seek_draw`: a track rowH - 6 tall, an `LB_SEEK_THUMB` (8) px
  handle 2 px proud with its border outside. `ANIM_LB_ctl_at%` hit-tests the same band. QA:
  `anim-lightbox-transport`.
- **The transport bar (2.4):** LOOP opens a `POPUP_MENU` of the four modes
  (`ANIM_LB_menu_open / _mouse% / _render`; drawn after `SkipToPointer:` every frame so it sits
  over everything; a press outside closes it). FPS is a spinner: a click on its left / right
  third steps -1 / +1 (Shift 10), the wheel over it steps (`ANIM_LB_bar_wheel%`), each through
  `ANIM_OPS_timing` (one undo step). A press on the seek bar scrubs (`seekHeld` until the
  release). The count box takes typing (`ANIM_LB_EDIT` - a plain shared string: a fixed
  `STRING * n` in the TYPE is NUL-filled and turned the QA dump binary): `ANIM_LB_keys%` in
  `KEYBOARD_input_handler` right after `COLORMIXER_keys%` eats every key (INKEY$, as the hex
  box), `ANIM_LB_editing%` sets `CTX_TEXT_ACTIVE` and blocks the numpad frame keys (numpad
  digits type). "5" = go to 5, "5/9" = 9 frames and go to 5, "/9" = only the total
  (`ANIM_OP_SET_COUNT` + `ANIM_COUNT_TO`: blanks added at the end, or the last dropped). A
  smaller total that drops drawn frames (`ANIM_OPS_drawn_in%`) asks first in the status bar
  (Enter drops, Esc keeps; R-16); always undoable. COPY / PASTE / CUT run 2523 / 2525 / 2524
  (Shift+PASTE = 2526, over).
- **Copy / cut / paste frames (2.5, `TOOLS/ANIM-OPS`):** the selected frames (else the
  current) go to the OS clipboard as ONE picture: a column per frame, a row per pixel layer
  (`ANIM_OPS_moves%` slot order), with the line `DRAWFRAMES1|w|h|frames|layers|id|hold,...` in a
  header strip on top (`ANIM_OPS_clip_pack&` / `ANIM_OPS_clip_meta$`: opaque pixels, 3 bytes
  each, pixel 0 = "DF1", pixel 1 = length hi / lo / header rows). **[Linux] the X clipboard holds
  a picture OR text** - setting `_CLIPBOARD$` after `_CLIPBOARDIMAGE` drops the picture (probed
  2026-11-07; Copy Layer 715 has the same limit), so the line can't ride the text clipboard. The
  copy is also kept un-stripped in `ANIM_CLIP_IMG` / `ANIM_CLIP_META`: a paste whose header
  matches it uses the exact pixels; an empty OS clipboard falls back to it. Paste as new =
  `ANIM_OP_INSERT_N` (`ANIM_COUNT_TO` blank frames after the selection's last frame) then the
  pixels; over = from the first selected frame, growing the count (`ANIM_OP_SET_COUNT`) when they
  run past the end. Row r goes to the r-th pixel layer, extra rows onto the last one; another
  frame size pastes top-left, cropped. Holds ride along. One undo step (`ANIM_OPS_record`); the
  pasted frames end up selected. Cut = copy + `ANIM_OP_DELETE_SEL` named "Cut Frames"
  (`ANIM_OPS_STEP_NAME` overrides the op's label). **[Linux] QB64-PE's `_CLIPBOARDIMAGE` misreads
  a palette PNG with tRNS** (color type 3): pixels arrive shifted, as if RGBA were read as RGB;
  RGBA / RGB PNGs read fine - QA builds its "other window" picture as `PNG32:`.

## Onion skin (`TOOLS/ANIM-LB`, 2.6)

R-09: the lightbox only, on the **current pane** only (drawing in another pane doesn't make it
current). `ANIM_LB_onion` runs in the pane loop of `ANIM_LB_render` right after the picture:
for `CFG.ONION_BEFORE` / `ONION_AFTER` (0-5, `ANIM_ONION_MAX`) frames, farthest first so the
nearest lands on top, it builds the cell into `ANIM_LB.onionImg` from the composite with `_MEM`
and `_PUTIMAGE`s it scaled over the picture. Alpha = pixel alpha x `ONION_OPACITY`% x
(n - d + 1) / n. A pixel shows only where it **differs from the current frame** and **is not
that frame's background** (`ANIM_LB_cell_bg%`: the colour covering at least 40% of the cell's edge - corners alone missed
sky over a ground strip, field kit R-3, so `SAMPLES/ANIMATION/bounce-ball.png` showed no ghosts;
test `anim-onion-solid-bg.sh`) - so a solid
background layer doesn't tint the whole pane, and a static scene stays clear. **Ghosts go behind
the current drawing, decided per layer** (2026-11-11, Rick's report: stamping an AnimBrush frame
by frame over a painted scene showed no ghosts - the scene had no 40% edge colour and no
transparency, so the old composite rule hid everything). For each pixel, walk the visible,
frame-moving layers (`ANIM_OPS_moves%`, `LAYERS_groups_shown%`) from the top of `RENDER_ORDER`
down: a layer identical in both frames is skipped; the **first one that differs** decides - its
neighbour pixel is the ghost if this frame's pixel on that layer is transparent (or the composite
is the cell's flat background). So a painted background never hides a ghost drawn on a layer
above it; drawing on the background layer itself still hides it (that layer is opaque there).
Drawn over the current frame, ghosts made it look faded (field kit T-13). Test
`anim-onion-painted-bg.sh` (castle-night.draw 90 / 93 ghost px; its base PNG with Same on Every
Frame 0 / 0). Tint: 3/4 red
(255,48,48) before, 3/4 blue (48,112,255) after. No wrap at the ends; nothing while playing.
Settings are DRAW.cfg (`ONION_*`), not undo steps: ANIM menu (2527 / 2528), Num / (numpad slot
15), and the Animation panel's ONION / TINT chips + BEFORE / AFTER / OPACITY steppers
(`ANIMP_CTL_ON0`.. ids 28-35, `ANIMP_onY`; a held stepper saves the cfg on its release). Cost is
per real render (not cursor-only frames): fine for pixel-art cells; a 512x512 frame with 5 + 5
neighbours would be the case to cache. QA dump `ANIMLBO on before after opacity tint prevPx
nextPx`; `ANIMPL` gained `yOnion onY1..3` at the end (read it with a trailing `_`).

## The current frame is the canvas (2026-11-09, `TOOLS/ANIM-CANVAS`)

Rick: "anything that uses the canvas needs to consider lightbox mode, not just the drawing tools".
The one question is `ANIM_CV_rect%(x, y, w, h)`: in the lightbox (`ANIM_LB_showing%`) the current
frame's cell (TRUE), else `0, 0, canvasW, canvasH`. Done so far:

- **Align / Distribute** (1901-1908): `CMD_execute_action` sends them to `ANIM_CV_align` while the
  lightbox shows. Per selected frame (`ANIM_SEL_is%`), on the layers the canvas version takes
  (multi-select or current, group expanded; `ANIM_OPS_moves%` only): bounds inside the cell
  (`ANIM_CV_bounds%`), one layer -> the cell, several -> the same anchor / union rules as the
  canvas version, shifted with `ANIM_CV_shift` (what leaves the cell is cut off). One
  `ANIM_OPS_record` (sheet snapshot with pixels). Distribute needs 3+ layers.
- **Smart guides:** `SMART_GUIDES_update` uses the cell's edges / centre, and
  `SMART_GUIDES_compute_bbox` the layer's bounds inside the cell; the cache is keyed by frame
  (`SG_FRAME_KEY`, 0 = sheet). The pane Move tool (`ANIM_LB_move_*`, no `MOVE.*`) gets guides too:
  `ANIM_CV_move_begin` (press: the current layer's bounds in the current cell),
  `ANIM_CV_move_guides ox, oy` (feeds `SMART_GUIDES_update` with `moveBBox*` set; snap adjusts the
  offset); the render condition in `SCREEN.BM` takes `ANIM_LB.mvOn` beside `MOVE.TRANSFORMING`.
- **Transform tool:** `TRANSFORM_activate` sets `ANIM_CV_TF_F` (the current frame) and, with no
  selection, takes the layer's bounds inside the cell (nothing there = a status message, no
  transform); `TRANSFORM_commit` puts only the part of the result inside that cell (no apron
  promotion), so it never spills into a neighbour. Cleared on commit / cancel.
- **Select All / Invert** (`MARQUEE.BM`): Select All selects the cell; Invert ends with
  `ANIM_CV_clip_selection` (a mask selection cleared outside the cell and its bounds rescanned -
  empty = cleared; a box selection intersected with the cell).
- **Copy / Cut / Copy Merged / Paste** (`SELECTION.BM`): with no selection the source is the cell
  (Cut clears only the cell, apron-aware); Paste centres and clamps to the cell.
- **Symmetry** (`SYMMETRY_get_mirrored_points`): `ANIM_CV_sym_center x, y, cx, cy` - the frame
  under the point (`ANIM_frame_at%`), the centre = that cell's centre, or a user-set centre kept at
  the same offset inside its own cell. The guides draw per pane (`ANIM_CV_sym_guides`, inside the
  lightbox overlay in `SCREEN.BM`).
- **Image drop / Import Image** (`DROP.BM`, `IMAGE-IMPORT.BM`): "larger than" compares against the
  cell, `ANIM_CV_place` centres / places in it, and `ANIM_CV_keep_cell` clears what the stamp put
  outside it.
- **Scale -50% / 2x / 2x H / 2x V** (317 318 331 333): `ANIM_CV_scale_wants%` (lightbox, no
  selection / floating move / custom brush / symbol child) sends them to `ANIM_CV_scale`: each
  selected frame's cell scaled about its centre (`ANIM_CV_scale_cell`, nearest neighbour, cut off
  at the cell), on `ANIM_CV_layers%` (multi-select or current, drawing layers only - shared with
  align). One `ANIM_OPS_record`. Unlike the canvas version there is no kept original, so -50%
  then 2x loses the detail. Test `anim-lightbox-scale.sh`.
- **Floods** (`FILL_generate_mask&`, `FILL_flood`, `FILL_flood_merged`, `FILL_flood_global`;
  `MAGIC_WAND_select_with_mode`, `_select_merged`, `_select_all_color_merged`, `_erase_flood`,
  `_fill_flood`): each scans inside `bL bT bR bB`, the canvas unless `ANIM_CV_fill_box` narrows
  it to the cell of the frame clicked in (`ANIM_frame_at%` of the seed). The erase / fill floods
  work in buffer pixels, so their box carries the apron offset. Without it the region could run
  out through a neighbouring frame and back in (clip-to-frame only put the paint back). Test
  `anim-lightbox-fill.sh`.
- **Selection from layer** (728 / 1401 / 1414): `LAYER_select_non_transparent` and 1414 end
  with `ANIM_CV_clip_selection`.
- **Marquee:** `MARQUEE_update_drag` ends with `ANIM_CV_marquee_drag` (both corners inside the
  cell of the frame the drag began in, `MARQUEE_UNSNAPPED_START_*`; the grid-snap end is
  exclusive), and `MARQUEE_finish_drag` clamps the final box (`ANIM_CV_clamp_box`).
- **Move / paste commit** (`MOVE_apply_transform`): `ANIM_CV_keep_begin&` copies the target
  buffer when the lightbox clips to the frame (`CFG.CLIP_FRAME_LIGHTBOX`), `ANIM_CV_keep_end`
  puts back everything outside the current cell after the stamp. The multi-layer sibling path
  is not clipped yet. Test `anim-lightbox-select.sh`.
- **Text:** New Text Layer (712) starts at the cell's centre; `TEXT_add_char`'s auto-wrap and
  `TEXT_char_mode_set_cursor`'s column limit use the right edge of the cell the text starts in
  (`ANIM_CV_fill_box` on `startX / startY`). Lines still run on below the cell's bottom. Dump
  `ANIMTX startX startY x y w h` (the current text layer; its pixels' bounds). Test
  `anim-lightbox-text.sh`.
- **Centred effects** (`IMAGE_ADJ_twirl& pinch& kaleidoscope& lensflare& backlight& ripples&
  grid& lightning& blur_typed&`): a prologue - when `ANIM_CV_fx_split%` sees a layer buffer in
  the lightbox, the effect calls itself on each selected frame's cell (`ANIM_CV_fx_begin& /
  _fx_cell& / _fx_put / _fx_end`; `ANIM_CV_FX_L` is the re-entry guard) and stitches the
  results, so centre and radius are the frame's (and a blur does not bleed across frames). A
  picked centre keeps its offset inside each frame (`ANIM_CV_fx_cen&`). The loupe preview
  centres on the current frame (`IMAGE_ADJ_update_loupe`). Texture-like effects (weave, stone,
  rust, noise ...) are not split. Test `anim-lightbox-effect-centre.sh` (frames 1 and 3 hold the
  same picture; Twirl / Pinch on each must match).
- **Gradient / image paint:** the flood fill's `GRAD_CTX_set` (`MOUSE.BM`) and
  `DRAWER_resolve_paint_color~&`'s stretched / tiled image span the cell of the frame painted in
  (`ANIM_CV_fill_box`). The grid stays on the sheet (its snap matches the drawn grid; the panes
  draw it in sheet coordinates).
- **Paste in Place** (312, `Ctrl+Alt+V` since field kit R-23 - `Ctrl+Shift+V` is Paste from OS
  Clipboard, which centres; the edit bar's tooltip had named it wrongly, and so did the R2 kit.
  `CLIPBOARD_paste_from_os` keeps the copy's origin when the OS image is DRAW's own copy, same
  size, so a later Paste in Place still works; test `anim-paste-in-place-key.sh`):
  `ANIM_CV_same_spot` moves the copied
  spot from its frame to the current frame; `CLIPBOARD_IN_PLACE` makes `CLIPBOARD_paste` keep the
  point instead of centring (it had centred every paste since BUG-A, so Paste in Place never
  pasted in place, lightbox or not). Copy / Paste Layer between instances stay whole-sheet (a layer
  is every frame). Test `anim-lightbox-paint.sh` (`DEFAULT_DRAW_MODE=2`; DRAWERL now ends with the
  first bin x y, bin w h, gaps, paint mode, gradient picked).
- **The rest:** Crop Canvas is refused in the lightbox (`CROP_begin`; `CROP_apply` now exits
  unless crop mode is on, so crop-to-selection can't bypass it; the marquee clamp keeps out of
  crop mode). The Pixel Analyzer clears its flattened copy outside the cell (`ANIM_CV_keep_cell`).
  AI New Layer defaults to the cell's size and corner, `AI_DLG_preset_pos` places inside the cell,
  the dialog's canvas-size button gives the frame's size. A loaded reference image fits the
  cell. Test `anim-lightbox-crop.sh`.
- Dump `ANIMCV guidesOn snapOn moveX moveY moveW moveH` + the last pane-move guide step (offset
  in, guides v / h, snap dx / dy, offset out). Test `anim-lightbox-canvas.sh` (fixture frames 2-5
  are frame 1 aligned right / centred / bottom / snapped right + top).
  Test `anim-lightbox-canvas-edit.sh` (Select All + Delete, Cut with no selection, Paste back,
  a symmetric dot in frame 3 = fixture frame 4).
- **Import Image** (208, `IMPORT_image` in `TOOLS/LOAD`) uses `IMAGE_IMPORT_load_file%` like a
  drop (it had its own copy that measured the whole sheet - R-25); `MOUSE_handle_image_import%`
  calls `ANIM_LB_view_pick`, which pins the current frame's pane while an import is placed, so
  its box, handles, drag and nudge are in the pane's view.
- Left on purpose / not yet: Copy / Paste Layer stay whole-sheet;
  the multi-layer Move commit's sibling layers are not clipped; text lines run on below the cell;
  texture-like effects are not split per frame; Canvas Resize still resizes the sheet.

## Apply to the selected frames (2.7)

In the lightbox, commands act on the strip's selected frames (`ANIM_SEL_is%`: the current frame
when none is), each one undo step. A user marquee selection keeps the commands' own behaviour.

- **Effects** (`ANIM_FM_wants%`: 2001-2011, 2101-2289, 2350-2352, Remap to Palette 1516, and
  Delete / Edit > Clear 306 / 308 + Fill with FG / BG 313 / 314 - Backspace): the top
  of `CMD_execute_action` runs the command nested between `ANIM_FM_begin` (a copy of every pixel
  layer in `ANIM_FM_IMG()`) and `ANIM_FM_end`; `ANIM_FM_mask` puts back everything outside the
  selected cells. It also runs from `HISTORY_store_after_image` (`ANIM_FM_finish`, next to 2.2's
  `ANIM_LB_clip_finish`), so the effect's own undo record stores the masked after-image - redo is
  masked too. The effect still samples across cell edges (a blur pulls in the neighbour frame).
- **Flip / rotate** (`ANIM_OPS_frames_geom%`: 315 / 316 / 319 / 320 on the current or selected
  layers, Image > Flip Canvas 1803 / 1804 on every layer) are done per cell
  (`ANIM_OPS_cell_geom`), since a whole-layer flip would move frames into each other's cells.
  Rotate needs square frames. Undo = `ANIM_OPS_record` sheet snapshots. Symbol children keep
  their own flip.
- **Move tool** in a pane (`ANIM_LB_move_begin%` / `_hold` / `_apply`): the press is swallowed
  like a chrome click; the drag shifts each selected cell of the current layer from a press copy
  (what leaves a cell is cut off); released = one `ANIM_OPS_record`. Pressing V lifts the whole
  layer at once (`MOVE_capture_selection`) - an untouched lift is dropped with `MOVE_reset`
  first, which records nothing.
- **Arrow keys** (B4, `ANIM_LB_nudge_wants%` / `ANIM_LB_nudge`, hooked at the top of
  `KEYBOARD_handle_move_keys`): Ctrl+arrow with any tool, or a bare arrow with the Move tool,
  shifts the selected cells the same way (`ANIM_LB_move_apply`), Shift = `CFG.NUDGE_N%`, one
  `ANIM_OPS_record` per press. Not with Alt (clone), a marquee, a transform, or a floating
  selection that has moved; an untouched whole-layer lift is dropped first. Test:
  `anim-lightbox-nudge.sh`.
- **Palette swap**: ANIM > Frames > Replace FG Color with BG in Frames (2529) - exact RGBA matches on the
  current / selected layers, sheet view or lightbox.

QA: `anim-lightbox-apply.sh` - its fixture's frames 2 / 3 / 4 are frame 1 moved / turned /
mirrored, so a correct per-cell op on frame 1 produces another frame's exact CRC.

## Layer flags: reference layers, same on every frame (2.8)

Flags live beside the layers, not in `DRAW_LAYER`: `ANIM_LF_ID() / ANIM_LF_FL()` keyed by
**historyId** (stable through reorder, delete + undo, save / load), bits `ANIM_LF_REF` /
`ANIM_LF_SAME`; `ANIM_LF_get% / _set` (pure, unit-tested), `ANIM_LF_of% / is_ref% / is_same%`
(by slot, `TOOLS/ANIM-OPS`). Saved in `drAn` v2 after the holds (`n` + `id, flags` each) - also
for a picture without frames, which then writes a frame-less drAn (count 0); the loader reads
the flags before checking the layout, and `DRW_load_from_png` runs `ANIM_LF_prune` (a dropped
layer's id could be given to a later layer). They ride in every `ANIM_OPS_snapshot$`, and each
toggle is an `ANIM_OPS_record` step, so an undo never lands on flags from another time.

- **Reference** (Q-19): `LAYERS_flatten&` skips it, and with it every export (PNG / GIF / ANS /
  .draw composite / Flatten & Save / AI dimg / extract / analyzer) and the BAS code export
  (`FILE-QB64`). On screen and in the lightbox it is drawn as usual. Layer panel: `[R] ` name prefix.
- **Same on every frame** (R-05 phase 1; pixel layers only, needs frames): `ANIM_SB_*` holds the
  picture every cell shows (by historyId; `ANIM_deserialize%` keeps it - undo / redo is the same
  document). `ANIM_SAME_tick%` runs in the main loop before the render when `ANIM_SAME_CHECK`
  is set (`HISTORY_commit_record`, `HISTORY_undo`, `HISTORY_redo`) and no button is held / no
  float or transform is up: every pixel of any cell that differs from the picture goes into it,
  then into every cell (spare ones too). So a stroke in one frame lands on all, and so do its
  undo and redo (the restored cell differs, and spreads) - nothing else hooks the tools.
  Frame ops (`ANIM_OPS_run`, paste, resize frames, re-slice) call `ANIM_SAME_stamp_all` before
  their after-snapshot: a blank frame would otherwise erase it everywhere. Content ops (flip,
  swap, Move, masked effects) need nothing - the tick spreads them. A missing / wrong-sized
  picture is rebuilt from the current frame's cell. Layer panel: `[=] `.

QA: `anim-layer-flags.sh` (`ANIMLF curRef curSame nFlags flatCrc`, flatCrc = CRC32 of
`LAYERS_flatten&`, only for a document with frames or flags, `-` past 512x512).

## Exports (`TOOLS/ANIM-EXPORT`, phase 3)

**Animated GIF** (3.1, `ANIM_GIF_export% path`; ANIM > Export > Animated GIF..., batch
`--export-anim out.gif` on a document with frames - without frames it is still the colour
cycle GIF): pixels from `LAYERS_flatten&` (hidden / reference layers out), the frames in
`ANIM_play_order%` (pure, unit-tested: ping-pong written out 1..n..2; play once = no NETSCAPE
block). Delays: cumulative rounding of `hold * 100 / fps` cs, at least 2 (flagged "faster than
50 fps"). Colours exact (`ANIM_GH_*` hash of the cells' RGB) when they fit 256 with the
transparent entry, else `IDX_index_image$` against the palette. Transparency: index after the
colours, disposal 2. `CFG.ANIM_EXPORT_SCALE` 1 / 2 / 4 (nearest; `ANIM_GIF_cell$`). LZW is
encoded once per frame. **Colour cycling** with active ranges: a 2-cs tick timeline
(`GIF_cycle_ticks&`, factored out of `GIF_anim_stream$`, + `GIF_display_map`); a GIF frame
whenever the frame or the colours change, each with a local colour table (entry -> its
palette chip in a range -> `PAL(dispOf(chip))`); length = LCM(frames loop, cycle loop), cut
at 120 s / 2000 GIF frames. `ANIM_EXPORT_INFO` sums it up (status bar, log).
QA: `file-anim-gif.sh` (batch CLI, ImageMagick: counts, delays, sizes, disposal, pixels per
cell); `DEV/tools/test-cycle-exports.sh` covers the cycle GIF.

**PNG sequence** (3.2, `ANIM_PNGSEQ_export% path`; batch `--export-anim out.png`): for
out.png, `out_0001.png ...` (4+ digits) - one PNG per tick at the FPS in `ANIM_play_order%`
(a frame held 3 = 3 files, ping-pong written out; the video stand-in of Q-24: `ffmpeg
-framerate FPS -i out_%04d.png`). out.png itself is not written. Numbered files straight
after the new last one (a longer earlier export) are removed. No colour cycling (the cells as
drawn). Capped at `ANIM_PNGSEQ_MAX` files.
**Sprite sheet** (3.2, `ANIM_SHEET_export% path`; batch `--export-anim out.json`): for any
out.ext, `out.png` = the flattened sheet (gutter / margin kept), `out.json` = Aseprite's
"array" layout (`frames[]`: filename, frame {x,y,w,h}, spriteSourceSize, sourceSize,
duration ms = hold * 1000 / fps; `meta`: app, version, image, RGBA8888, size, scale, fps,
loop, `frameTags[0]` "all" with direction forward / reverse / pingpong, `repeat "1"` for play
once), `out.bi` = QB64 `CONST <NAME>_FRAMES / _FRAME_W / _FRAME_H / _FPS / _LOOP` + label
`<NAME>_FRAME_DATA:` + `DATA x, y, w, h, ms` per frame (`ANIM_bas_name$`: upper case,
A-Z 0-9 _). Refuses when out.png is the open document (`ANIM_is_document%`, `_FULLPATH$`).
Both scale by `CFG.ANIM_EXPORT_SCALE` (`ANIM_block_image&`, an exact `_MEM` pixel copy).
In the batch CLI the .png / .json cases run before `BATCH_export%`'s `KILL path`.
QA: `file-anim-sheet.sh` (batch CLI: files per tick, exact pixels per cell, stale files,
2x, JSON via python, the .bi compiled and run with qb64pe, gutter / margin rects, the
document guard).
**APNG** (3.3, `ANIM_APNG_export% path`; ANIM > Export > Animated PNG (APNG)..., batch
`--export-anim out.apng`): written by hand - IHDR (RGBA 8-bit), acTL (frames, num_plays 0 or
1 for play once), then per frame in `ANIM_play_order%` a full-frame fcTL (delay_num = hold,
delay_den = fps: exact; dispose none, blend source) + IDAT for frame 1 (the default image a
plain PNG reader shows) / fdAT after; one sequence number across fcTL + fdAT. Pixel rows:
`ANIM_png_zdata$` (BGRA memory -> RGBA, filter 0, `_DEFLATE$` = a zlib stream), once per
frame; chunks via `PNG_make_chunk$` (DRW.BM). No colour cycling (flagged in
`ANIM_EXPORT_INFO`; the GIF runs it). Refuses the open document's own path (the dialog
suggests name.png). QA: `file-anim-apng.sh` (a python stdlib reader: CRCs, zlib + adler,
sequence, delays, RGBA per cell; ffprobe frame count; ImageMagick default image).
**BAS player** (3.4, `ANIM_BAS_export% path`; ANIM > Export > BAS Player (DATA)..., batch
`--export-anim out.bas` on a document with frames - without, `.bas` is still the colour
cycling program): one self-contained .bas. `ANIM_BAS_blob$(pixels, nCyc)` = "DANM" v1:
MKI frameW, frameH, count, fps, loopMode, nOrder, the play order, the holds, the palette,
the cycle ranges (as DCYC: lo, hi, overlay base, rate, mode, active, heldStep), then per
frame its cell (BGRA, `pixels = FALSE` leaves them out for 3.5) + with ranges its overlay
(index into the packed range colours, 0 = not cycling). Deflate + base64 in `DATA` after the
label `anim_data:` (the player `RESTORE`s it - 3.5 puts its rect DATA first).
`ANIM_BAS_player nm, b64, sheetPng` writes the program through `CYCX_L` (backtick = quote):
`$SCREENHIDE` until the window opens; per frame a 32-bit image + 256-colour overlay with
`_CLEARCOLOR 0`; `compose f` copies the cell `_DONTBLEND` and puts the overlay with its
palette rotated (`shifts_at%(t)`, the cycle player's formulas); the loop advances by
`acc += dt * speed * fps` against the hold, play once stays on the last frame. Keys SPACE /
LEFT / RIGHT / + - / R / ESC. `--frames DIR` writes one loop - `frame_0001.png ...` with
the cycle at each step's start time, and `frames.txt` "step frame ms" (CRLF) - then exits.
QA: `file-anim-bas.sh` (compiles the players with qb64pe; `--frames` exact per cell for
ping-pong / reverse, the cycle one step on at 0.1 s; live under `QA_IN_XVFB` only: the
player window's xwd changes, Esc exits 0).
**BAS player + sheet PNG** (3.5, `ANIM_BAS_sheet_export% path`; batch `--export-anim
out.sheet.bas`, like `.pbm.lbm`): the same player, `ANIM_BAS_blob$(FALSE, ..)` (no cells),
plus `name.png` = `LAYERS_flatten&` at 1x (`name-sheet.png` when name.png is the open
document). The program `_LOADIMAGE`s it from the current folder, else beside the program
(the folder of `COMMAND$(0)`), and cuts each frame `_DONTBLEND` at its rect from
`frame_rects:` DATA (x, y; before `anim_data:`). QA: in `file-anim-bas.sh` (exact PNG, the
blob = the DATA player's minus the cells, `--frames` started from `/`, gutter / margin
rects, the document clash).
**Batch CLI** (3.7, `OUTPUT/BATCH`): `--export` / `--export-anim` collect CHR$(0) lists and
run in order (repeatable). `BATCH_export%`: `.apng` / `.json` / `.sheet.bas` go to the frame
exporters from either flag (before the `KILL path` - out.png is never written there, and may be
the document); `--export-anim` `.png` = PNG sequence, `.gif` / `.bas` = the frames when there
are any; `--export` `.png` = `LAYERS_flatten&` saved, `.gif` / `.bas` = the colour cycle.
`BATCH_say` prints one console line per export (`CLI_begin`, `_DEST` saved and put back):
`wrote PATH  (ANIM_EXPORT_INFO)` / `FAILED PATH: why` (colours only on a terminal). Exit 1 if
any failed. Needs a display (it runs on the first frame of DRAW's window). QA:
`file-anim-batch.sh`.
**Known (pre-existing):** `LAYERS_flatten&` composites with `_BLEND` onto a transparent
image, which darkens the colour of a partly transparent pixel (rgb x alpha); every export
inherits it. The APNG keeps the alpha level itself.

## Full-screen Preview (`TOOLS/ANIM-FS`, 3.6)

Also a picture without frames (`still`, 4013 `ANIM_FS_ACT_PICTURE`, and Num . through `MODEM_preview` when there is
nothing to send). `H` = `ANIM_FS.bare`: no bar, no pointer, whole window px a dot; a walkthrough notes that as cursor
`WALKO_ALONE` and shows no pointer or boxes over it. QA `anim-fullscreen.sh`.

`ANIM_FS_show` (action 2539, Num ., ANIM menu, command palette) is a modal loop of its own,
like the Pixel Analyzer: `_COPYIMAGE(0)` saved and put back, `POINTER_hide_for_dialog` /
`MOUSE_cleanup_after_dialog`. It plays `LAYERS_flatten&` (what exports) in
`ANIM_play_order%` with the holds at the FPS, from the current frame, playing; colour cycling
through `PCYC_present&` each frame. Drawn in physical px (`_WIDTH(0)`), laid out in logical
(`SCRN.displayScale%`): the frame at a fit zoom (whole numbers when it fits) over a checker
(`ANIM_FS_checker&`, one pixel a square, scaled x8), a 30 px status bar image (seek bar + one
line, `_FONT 8`) scaled up. Wheel zooms about the pointer; middle press twice < .4 s = 100%;
middle drag pans; a left press on the bar scrubs (pauses). Keys from `_KEYHIT` (the main loop
is not running, so it is not drained): ESC, SPACE / Enter, LEFT / RIGHT / HOME / END and the
Num Lock-on digits 4 5 1 9; Num . closes by `NUMPAD_held%(11)` on a fresh press (its
`_KEYHIT` code is 46 or 21248 by Num Lock). **On close** the closing key must not reach DRAW:
`_KEYHIT` and `INKEY$` drained, `NUMPAD_resync` (NP_HELD = now, NP_T cleared, device queue
dropped) - else a Num . still down is a new press to `NUMPAD_poll` and reopens it - and for a
Num . close its late twins marked dropped (`ANIM_SW_*`), then `KEYBOARD_SUPPRESS_FRAMES% = 3`.
It goes to the frame shown (`ANIM_go%`). QA dump: `ANIM_FS_dump_write` appends `ANIMFS open
step frame playing zoom% x y w h barX barY barW barH steps` (logical px) to `DOCK_DUMP_LAST`
while open; on close `DOCK_DUMP_LAST = ""` makes the main loop rewrite it without.
QA: `anim-fullscreen.sh` (open / play / pause / steps / seek click + drag / wheel / double
middle 100% / middle-drag pan / ESC on the frame shown, each checked by the colour on
screen at the frame's middle; ESC does not deselect; Num . open + close).

## X-sheet (`TOOLS/ANIM-XS`, 4.1)

**Layer controls (F5, field kit T-22):** the name column starts with an eye (`XS_EYE_X`) and
a lock (`XS_LOCK_X`, the alpha lock `opacityLock`; none on a group), the name at
`XS_ICONS_W`, and ends with an opacity box (`ANIM_XS_op_x%`, 0 when the column is too narrow;
`nameW` makes room). The layers panel's icons (`LAYER_PANEL.iconVis* / iconLock*`) and
routines (`LAYERS_toggle_visibility` / `_toggle_group_visibility` / `_toggle_opacity_lock` /
`_set_opacity` - not undo steps there either). `ANIM_XS_ctl_press%` runs first in
`ANIM_XS_press%`; the opacity box: wheel +/- 5 % (Shift 1 %, in `ANIM_XS_wheel%`), a press
sets `oSlot` and `ANIM_XS_op_hold` (from `ANIM_LB_mouse`) drags 1 % a px (up = more) or, on a
release without moving, asks the number (`DRAW_input_box_ex$`). A right press on a layer row
sets `rSlot`; on the release over the same row `LAYER_PANEL_ctx_menu_show` opens the layers
panel's menu - on the release, because `MOUSE_handle_layer_panel` checks presses for an open
menu later in the same frame. Dump `ANIMXSL eyeX lockX opX opW` + per row `slot visible lock
opacity%`. QA: `anim-xsheet-layer-controls`.

A mode of the lightbox's top band (`CFG.XSHEET`, DRAW.cfg `XSHEET`): `ANIM_LB_layout` gives the
band `ANIM_XS_band_h%` (header + every layer row + holds row, `FPANEL.rowH + 6` each, at most half
of what the bar leaves) and calls `ANIM_XS_layout`; `ANIM_LB_render` draws `ANIM_XS_render`
in place of the strip (`GOTO LbBar`); `ANIM_LB_strip_at%` returns 0 and the strip wheel goes to
`ANIM_XS_wheel%`; a left press goes to `ANIM_XS_press%` before the strip. Toggle 2540 from sheet
view turns the lightbox on first (`ANIM_LB_toggle`, its busy refusals). Columns are ticks:
`ANIM_XS_frame_x%(f)` = gx + the holds from `firstF`; a frame spans hold x `tickW` (`tickW` =
the thumbnail of the frame's shape at `rowH - 2`, + 3). Rows = the layers panel's order
(zIndex high first, `LAYER_PANEL_row_hidden%` skipped, groups as label rows, depth indent),
`ANIM_XS_rows_build`. A cell is drawn when the layer has a pixel with alpha > 0 in it
(`ANIM_XS_scan%`, `_MEM`, apron offset); cached per slot in `ANIM_XS_FILL()` and dropped when
`HISTORY.current / count`, `UNDO_SEQ`, `ANIM_serialize$`, the canvas size or `LAYER_COUNT`
change (`ANIM_XS_cache_check`, once a render / dump); the current layer's current cell is
rescanned every render (live strokes). Thumbnail = the transparency blueprint + the layer's
cell `_PUTIMAGE`d at the span's start, a hold line to the end. Click: cell = `ANIM_SEL_click`
+ `LAYERS_select` (`LAYERS_select_group` for a group); name = the layer; header / holds = the
frame. Wheel: frames by a quarter of those shown; Shift / over the names: rows. Current frame
/ layer scroll into view when they change.
**Editing (4.2):** a plain press sets `ANIM_XS.dMode` (`XS_DRAG_HOLD` holds row / `XS_DRAG_CELL`
a drawn pixel-layer cell / `XS_DRAG_FRAMES` header); `ANIM_LB_mouse` then routes every frame to
`ANIM_XS_hold` until the release (4 px = a drag; else the click it already was). Hold: live
`ANIM_set_hold` = hold at press + ticks dragged, `ANIM_XS_BEFORE` snapshot (no pixels) at drag
start, one `ANIM_OPS_record` "Frame Hold" at release. Cell: target frame + row slot, outlined
(`+` with Ctrl); release = `ANIM_XS_drop`: refuses text / symbol copies / groups, same-on-every-
frame layers and `ANIM_OPS_busy$`; whole-sheet snapshot before/after, cell copied through a
`_DONTBLEND` scratch, source cleared unless Ctrl at the drop, target cleared then put,
`ANIM_XS_touched` (contentDirty, apron cache, symbol parent), "Move / Copy Drawing", target
current. Frames: `ANIM_XS_drop_slot%` (left half of a span) -> `ANIM_MOVE_TO` +
`ANIM_OP_MOVE_SEL` (holds travel with their frames); a plain press on a multi-selection
collapses on a click release. Past the grid's ends a cell / frame drag scrolls a frame / 0.25 s.
Dump `ANIMXSD mode on frame slot to toSlot`. QA: `anim-xsheet-edit.sh`.
**Sizing / thumbnails / names (2026-11-09, Rick's thumbnails round):** the band's bottom edge
(`ANIM_LB.barY` -3..+1) and the X-sheet's name column edge (`gx - 1` +-2) drag:
`ANIM_LB_sizer_at%` (1 / 2; also the pointer's resize cursor in `GUI/POINTER.BM`),
`ANIM_LB_size_press%` from `ANIM_LB_mouse` before the panes / X-sheet, `ANIM_LB_size_hold` -
called from `MOUSE_process_frame%` too (beside `DOCK_handle_mouse%`) so the drag follows the
pointer off the canvas region; the release `CONFIG_save`s. `CFG.LB_STRIP_PCT!` /
`CFG.XSHEET_BAND_PCT!` (`LIGHTBOX_STRIP_SIZE` / `XSHEET_SIZE`, % of the height the bar leaves,
0 = auto; the panes keep 40 px) and `CFG.XSHEET_NAME_W%` (`XSHEET_NAME_WIDTH`, px, at least
`ANIM_XS_name_w_min%`). Double-click (0.4 s, same edge): the strip's edge
`ANIM_LB_strip_fit_all` (every frame across, at most half), the X-sheet's edges back to 0.
**The strip as a tray (2026-11-09, "think like an ice cube tray"):** `ANIM_LB_strip_cells`
picks the cell from `CFG.LB_STRIP_FLOW%` (`LIGHTBOX_STRIP_FLOW` TRAY 0 / ROW 1),
`CFG.LB_STRIP_MIN_CELL%` (32) and `CFG.LB_STRIP_CELL%` (0 = fitted; Ctrl+wheel /
`ANIM_LB_strip_zoom`). TRAY: the biggest height from the band's down to the min whose
`cols x rows` holds every frame (`ANIM_LB_strip_fit`: frame aspect, widest a third of the band).
`stripCols / stripRows / stripCap`; `ANIM_LB_strip_unit%` (a tray row, or 1) - `stripFirst`
sits on a row's start, the wheel / scroll-into-view / drag-scroll (above / below the tray) move
by it. `ANIM_LB_strip_rect` is 2-D; `ANIM_LB_strip_slot%(mx, my, atEnd)` picks the row, then the
column (`sDropEnd`: the mark after a row's last cell). R-click the band: `menuKind` 3
(values 100-104, `ANIM_LB_strip_menu_pick`). The double-click fit in a tray clears the cell
setting and grows the band (never shrinks it) until every frame fits at the min cell. The
ANIMLB dump ends `stripCols stripRows flow cellSetting`. Older strip tests assume one row: they
pin `LIGHTBOX_STRIP_FLOW=ROW` in QA-OPTIONS; `anim-strip-tray.sh` covers the tray.
**X-sheet zoom / row sizes / tag jumps (2026-11-10, Rick's Girl.ase: 60 frames x hold 24
filled the band with two frames):** the tick is fractional - `ANIM_XS.tick!` (px per tick),
`tickAuto` (the default: a thumbnail a tick, from the layer row's height), `tickMin` (every frame
across, >= 0.02); `CFG.XSHEET_ZOOM!` (`XSHEET_ZOOM`, 0 = the default) is clamped to
[tickMin, tickAuto]. Positions: `ANIM_XS_tick_off&` (ticks from firstF) -> `ANIM_XS_tick_px%`
(INT of ticks x tick), `ANIM_XS_frame_x%`, and `ANIM_XS_span_w%(f)` - use it, never
`hold * tickW` (`tickW` is only the rounded tick for the dump). The header's LAYER cell holds the
slider (`ANIM_XS_render_zoom`, log scale `ANIM_XS_zoom_x%`, `zx1 / zx2`; `ANIM_XS_zoom_press%` /
`_hold` - `zDrag`, held from `MOUSE_process_frame%` too; a double-click = default);
`ANIM_XS_zoom_set t, f, mx` keeps frame f under mx; Ctrl+wheel `ANIM_XS_zoom_wheel`. Zoomed so
a span is under 7 px a cell is a bar, not a thumbnail; frame lines under 3 px are left out.
Layer rows: `CFG.XSHEET_ROWS%` (`XSHEET_ROWS` TEXT / TINY / SMALL / MEDIUM -> `ANIM_XS.layH`
via `ANIM_XS_lay_h%`, 20 / 36 / 52 px); the header / HOLD / TAGS / NOTES rows stay `rowH`,
the SOUND rows (last) are `ANIM_XS_snd_h%` = layH (taller waveform; `ANIM_XS_fixed_h%` = all
the non-layer rows' height), so `ANIM_XS_row_y%` / `ANIM_XS_band_row%` are piecewise and `ANIM_XS_min_h%` is the
band's least height (ANIM_LB_layout uses it). Ctrl+Shift+wheel / `ANIM_XS_rows_set`. R-click
the header: `menuKind` 4 (`ANIM_XS_view_menu_build`, values 200-213, 220-222 lane thumbnails; dumped as ANIMXLM).
Lane thumbnails (`CFG.XSHEET_LANE_THUMBS%` 0 off / 1 keyframes / 2 every frame, `XSHEET_LANE_THUMBS`
OFF / KEYFRAMES / EVERY, default KEYFRAMES): a layer the lanes move (`ANIM_XS_lt_chain%` = its own
entry + the enclosing groups') draws its cells from `LL_src&` (the display copy, whole cell - no
content crop) and, inside a held run, `ANIM_XS_lt_layer_cell` over the hold line at each frame
`ANIM_XS_lt_at%` picks (a key at rel f-1 on any lane of the chain / a value changed from f-1). A
group: `ANIM_XS_lt_group_row` composites its descendants' `LL_src&` cells (bottom to top, visible,
no opacity / blend) per picked frame. Dump `ANIMXSLT slot y f,f,...` (rows `ANIM_XS_lt_on%`).
Test: `anim-lane-thumbs.sh`.
Layer names (Rick 2026-11-16, multi-select): `Ctrl` / `Shift`+click in `ANIM_XS_press%` -> `MULTI_SELECT_toggle`
/ `MULTI_SELECT_add_group` (GUI/LAYERS.BM, shared with the panel's Ctrl+click on a group); the rest of
the selection is shaded `THEME.LAYER_PANEL_row_multi_sel_bg`. A plain press on a name arms
`XS_DRAG_LNAME` (3 px vertical starts it): `ANIM_XS_lname_target%` = the panel's gap rule (the gap above a
layer row = that row's zIndex; under the last = the next layer's, else 1; -1 = no move; rows scroll at the
band's ends), `dToSlot` = the gap's y (bar drawn). The drop feeds `LAYER_PANEL_handle_drop` (isDragging /
dragLayerIdx / dropTargetZIndex) so into / out of groups, group blocks and the undo record are the panel's.
Test: `anim-xsheet-multisel.sh`. TAGS row: `<` / `>`
(`ANIM_XS_tag_btn_x%`, `ANIM_XS_tag_step`, `ANIM_XS_tag_go` = `ANIM_TG_select` + flash); its
menu lists the tags first in frame order (values 30000 + tag, at most 24). ANIMXS dump appends
`layH tick*100 tickAuto*100 tickMin*100 zx1 zx2 tagBtnX`. Test: `anim-xsheet-zoom.sh`. X-sheet
tests pin `XSHEET_NAME_WIDTH=0 XSHEET_SIZE=0` (and LIGHTBOX / XSHEET = 0): a user profile keeps
the sizes it was dragged to.
Labels fit their room (`ANIM_XS_label_room` / `ANIM_XS_label_fit$`, cut with `~`, the `/ R =`
tail kept) and a cut one shows whole in a tooltip (`ANIM_XS_tip%` 4000 + slot). Cells crop
like the Layers panel thumbnails: `ANIM_XS_scan%` now finds the drawing's box with
`LAYER_content_box` (GUI/LAYERS) and `ANIM_XS_filled%` caches it in `ANIM_XS_BOXES()` (16
bytes a frame) beside `ANIM_XS_FILL`; `ANIM_XS_cell` grows it to `CFG.LAYER_THUMB_MIN_CROP`
(`LAYER_PANEL_thumb_span`) or shows the whole cell with `LAYER_THUMB_FIT` = CANVAS, centred
in the tick. QA: `anim-xsheet-sizing.sh`.
QA dump: `ANIMXS on shown x1 y1 x2 y2 nameW rowH tickW gx firstF lastF nRows firstRow
rowsShown currentLayer`, `ANIMXSF f x w ...` (spans), `ANIMXSR r slot y fill` (fill = 1 / 0 per
frame, `-` a group; y -1 scrolled out). The chip is `ANIMLBC` pair 15. QA: `anim-xsheet.sh`.

## Linked cells (4.3, Q-03 / R-05)

Table in `TOOLS/ANIM.BI`: `ANIM_LK_ID / F / G (1..ANIM_LK_N)` = layer historyId's cell in frame F
is in group G (a number per layer); the lowest frame of a group is its source, the rest are
links (`ANIM_LK_is_link%`). Helpers in `ANIM.BM`: `_group% _source% _remove _put _new_group%`,
`ANIM_LK_tidy` (drops groups left with < 2 cells / frames past count), `ANIM_LK_remap` (called
from `ANIM_apply_plan`: each entry moves to the first new frame whose `ANIM_SRC` is its old
frame - a duplicate copy is not linked; deleted frames drop out). Serialized in
`ANIM_serialize$` as drAn **v3** only when links exist (so every frame-op snapshot carries
them: undo / redo restore links with the pixels); `ANIM_reset` clears them, `ANIM_LK_prune`
on load (DRW.BM, beside `ANIM_LF_prune`).
**Sync** (`ANIM-OPS.BM`): `ANIM_LK_tick%` runs inside `ANIM_SAME_tick%` (once a frame, waits
for buttons / a float / transform) when `ANIM_SAME_CHECK` (an undo step added / undone /
redone): each group's cells are merged against its picture (`ANIM_px_merge%`: differing pixels
win) and written to every cell - a stroke on any linked cell lands on all of them, its undo /
redo too. Pictures (`ANIM_LKP_*`) are rebuilt from the source cells when `ANIM_LK_SIG`
(layout + table) changes, without writing cells. SAME layers are skipped.
**Making links:** `ANIM_LK_action` 2541: selected frames (>= 2) join the first selected one's
group, else the current frame joins the frame before (`ANIM_LK_join`: pixels = the source
cell's); 2542 removes the selected / current cells (pixels kept, snapshot without pixels).
`ANIM_LK_refusal$`: frames, a pixel layer, not SAME, not busy. X-sheet: Shift at a cell drop
(same row) = `ANIM_XS_drop_link`; a plain / Ctrl drop first unlinks the cell landed on (and a
moved cell), so only it changes. **Hatching:** `ANIM_LK_hatch` (45-degree lines, fixed phase)
over the current layer's links in `ANIM_VIEW_render_grid` (sheet view, with the frame grid)
and over a link's first tick in the X-sheet. QA dump `ANIMLK entries map` (current layer: "."
/ a letter per group, upper case = source). QA: `anim-links.sh`.

### Per-layer holds (branch `xsheet-holds-lanes`, 2026-11-16)

A layer's drawing held for N frames = N **linked cells in a row** (one group): no new table,
so save / undo / frame ops / sync all come from the links. `ANIM_LH_run i, f, s, e` (ANIM-OPS)
= the run frame f is in (f's group's cells adjacent to it; no link: s = e = f).
`ANIM_LH_set%(i, f, toF)` ends f's run at toF: longer = `ANIM_LK_join` each cell after it
(their pixels replaced), shorter = `ANIM_LK_remove` + the cell blanked (Rick's call: let-go
cells go blank, not keep the drawing); then `ANIM_LK_tidy` + `ANIM_LK_touched`. No undo of
its own - callers wrap `ANIM_OPS_snapshot$(TRUE)` / `ANIM_OPS_record` ("Layer Hold").
**X-sheet:** `ANIM_XS_grip%(slot, f, mx)` = the last `XS_HOLD_GRIP` (5) px of a run's (or a
lone cell's) right end, on a pixel layer the links work on (not clip / group / SAME) - a plain
press there starts `XS_DRAG_LHOLD` (dFrame = run start, dHold0 = its end, dTo = the new end;
before the `XS_DRAG_CELL` test, so a cell's right edge stretches instead of moving it).
Release = `ANIM_LK_refusal$` then `ANIM_LH_set%`. The preview boxes the new run and dims the
cells it lets go. **Render:** the layer row loop draws a run once, from its first frame (or
`firstF` when it starts off screen): a faint fill over the run, `ANIM_XS_cell .., runEnd`
(thumbnail + `ANIM_XS_hold_line`: line, a tick per frame held over, an end bar), and the link
hatch only on a run's first cell when it links to a drawing elsewhere. **Cell menu**
(`ANIM_LB.menuKind` 5, `ANIM_XS_cell_menu_build`): a right press on a pixel layer's cell sets
`ANIM_XS.rCell`; the release opens it (else the layer menu, as before) - Hold for N Frames...
(2610) / Release Hold (2611) via `ANIM_LH_FRAME` (the frame clicked), Link / Unlink, Layer
Menu... (29000 = `LAYER_PANEL_ctx_menu_show`). `ANIM_LH_action` (2610 asks N with
`DRAW_input_box_ex$`, capped at the last frame; 2611 = N 1). QA dump `ANIMLH s-e ... _` (the
current layer's runs of 2+). QA: `anim-layer-holds.sh`.

## Tags (4.4, Q-20)

Named frame ranges in `TOOLS/ANIM.BI`: `ANIM_TG_NAME / A / B (1..ANIM_TG_N)`, at most
`ANIM_TG_MAX` 64, names trimmed to 32 and unique ignoring case; ranges may overlap. Pure helpers
in `ANIM.BM` (unit-tested): `ANIM_TG_find%`, `ANIM_TG_put%` (a name that exists moves that tag;
`ANIM_TG_set` = the SUB form - QB64 rejects a SUB and FUNCTION of one name), `_remove`,
`ANIM_TG_at%` (the shortest tag holding a frame), `ANIM_TG_selected%` (the tag whose range IS the
selection, nothing selected = the current frame), `ANIM_TG_select` (its frames, the first
current), `ANIM_TG_remap` (from `ANIM_apply_plan`: a tag spans the new frames showing its old
ones - frames put inside join it; none left = it goes). Saved as drAn **v4** only when tags exist
(so frame-op snapshots / undo carry them); `ANIM_reset` clears them.
**Actions** (`ANIM-OPS.BM` `ANIM_TG_action`): Tag Frames 2543 asks a name in
`DRAW_input_box_ex$` (Enter in its field submits) for the selected span (or the current frame);
the box starts with the selected tag's name (a new name renames it - another tag of that name
goes) or the first free `tagN`. Delete Tag 2544: the selected tag, else `ANIM_TG_at%(current)`.
One undo step each (`ANIM_OPS_snapshot$(FALSE)`).
**X-sheet:** a TAGS row under HOLD, always (field kit R-13; `ANIM_XS_tag_rows%` = 1; band row
`rowsShown + 2`; empty, it says "double-click or right-click to tag frames"): a bar per tag
(`ANIM_XS_tag_span%`), the selected one bright; a press on it selects the tag (`ANIM_TG_select`),
so Play (which plays a selected span) plays the tag. A double-click (as the NOTES row's) opens
Tag Frames... for the tag under it (rename) or the frame; OK with the name cleared deletes the
selected tag (`MB_STATE.result = MB_RESULT_1`; Cancel changes nothing). A right-click on the
TAGS / NOTES row (`ANIM_XS_tag_rpress%`, `ANIM_XS.rTag`) opens `ANIM_LB.menuKind` 2
(`ANIM_XS_tag_menu_build`: Tag Frames... / Rename Tag..., Delete Tag, Frame Note..., Clear Frame
Note). Test `anim-tag-edit.sh`. The HOLD label reads "HOLD (DRAG)" (dim); a held frame's hold
shows in its lightbox label ("HOLD n") and top right of its strip thumbnail ("xn").
**Exports:** `ANIM_play_order%` covers `ANIM_EXP_A..ANIM_EXP_B` when set (0 = all). The GUI
wrapper `ANIM_EXPORT_action` sets it from `ANIM_TG_selected%` when that tag has 2+ frames (not
the sprite sheet), calls `ANIM_EXPORT_run`, then clears it; the report adds `- tag NAME`
(`ANIM_EXPORT_note$`). GIF / APNG / PNG sequence write only those frames; the BAS players keep
every frame's pixels and play the tag's order. The sprite sheet always has all frames: its JSON
`frameTags` lists the tags (from 0, Aseprite style; none = one "all") and its .bi
`CONST <SHEET>_TAG_<NAME>_FROM / _TO` (from 1). Full-screen Preview plays the selected span (2+
frames) like Play. Batch `--tag NAME` (OUTPUT/BATCH, a 2-token flag skipped in `DRAW.BAS`'s
file-argument scan) sets the range for every export of the run; an unknown name prints
`FAILED --tag NAME: no such tag (the document has: ...)` and exits 1 before writing anything.
QA dump `ANIMTG n selected [name from to]... _` (spaces in names as `_`), and `ANIMXST rowY
[k xa xb]...` from the X-sheet. QA: `anim-tags.sh` (24), unit checks in `anim-unit.bas`.
Palette matching is a plain subsequence test in registration order (no ranking): keep command
descriptions from swallowing other names' letters ("name the selected frames" matched "frame
note" and won).

## Frame notes (4.5, Q-31)

`ANIM_NOTE(1..ANIM_MAX_FRAMES)` in `ANIM.BI`, a line of text per frame (`ANIM_NT_set`: control
characters dropped, trimmed, at most `ANIM_NOTE_MAX` 80; "" clears). `ANIM_NT_count%`,
`ANIM_NT_remap` (from `ANIM_apply_plan`: a note goes to the first new frame showing its old one -
a duplicate has none, deleted frames' go). drAn **v5** only when a frame has one (every earlier
block written, counts may be 0); `ANIM_reset` clears them. **Actions** (`ANIM_NT_action act,
frame`): Frame Note... 2545 = `DRAW_input_box_ex$` with the frame's note (an empty answer or
Cancel changes nothing); Clear Frame Note 2546 = the selected frames' notes (`ANIM_SEL_is%`).
One undo step each. **X-sheet:** a NOTES row (after TAGS) while any frame has a note
(`ANIM_XS_note_rows%`, `ANIM_XS_extra%` = the rows under HOLD, `ANIM_XS_tags_k%` /
`ANIM_XS_notes_k%`): each note from its frame's start until the next noted frame, a mark where it
starts. A click = the frame (Ctrl / Shift as the strip) + the note on the status bar; a
double-click = Frame Note... for that frame - two presses on one frame within 0.45 s, or two
main-loop passes apart (`ANIM_LOOP_TICK`, counted in `DRAW.BAS`) when frames are slow. QA dump
`ANIMNT n [frame note]... _`, `ANIMXSN y`. QA: `anim-notes.sh` (18; on the 3x user profile the box
takes over a second to come up after a double-click - the test waits 2 s before typing).
**Tooltips (F7):** hovering a tag bar or a note shows its whole text (the rows cut them to fit):
`ANIM_XS_tip%` (id 1000 + tag, 2000 + frame) feeds `TOOLTIP_update` as `TOOLTIP_SRC_ANIM_XS`
(13), checked first while the pointer is on the band; the text rides `TOOLTIP.DYNAMIC_TEXT$` (two
lines). QA: `anim-xsheet-tips.sh` (dump `TIP active source idx`).

## Imports (`TOOLS/ANIM-IMPORT`, phase 5)

**Animated GIF (5.1):** `DRW_load` tries `GIF_load_cycling%` first (only GIFs with CRNG /
DRAWCYCL ranges: indexed, first image), then `ANIM_GIF_import%`: `ANIM_GIF_count%` walks the
blocks; 2+ images = a sheet. Grid: `cols = INT(SQR(n - 1)) + 1` (inside `ANIM_SHEET_MAX`), refused
(plain first-frame load) past `ANIM_IMP_MAX_PIXELS`. Canvas + palette via `CYCX_adopt_begin` (the
GCT, else the first LCT; neither = `DRW_create_canvas_at_size`), so all three document paths'
resets apply. Decode: an RGBA "logical screen" string, each image drawn over it (its GCE's
transparent index leaves pixels), the screen copied into cell k (`_MEMPUT` per row), then the
disposal: 2 = its rect back to transparent (browsers, not the background colour), 3 = the screen
from before it. Interlace via `ANIM_GIF_deinterlace$`; LZW = `GIF_lzw_decode$` (FILE-GIF).
Timing: `ANIM_GIF_fps%` - delays < 2 cs count as 10, FPS = 100 / their gcd (max 50, lower while a
hold would pass `ANIM_HOLD_MAX`), hold = delay at that FPS. NETSCAPE / ANIMEXTS block = FWD, none
= ONCE. **Saving back:** `SAVE_flat_write%` (Ctrl+S with `SAVE_DRAW_SIDECAR` off, Flatten & Save)
writes a .gif of a document with frames as an animated GIF at 1x (`ANIM_GIF_export%`, export scale
forced to 1 for the call). QA: `file-anim-gif-import.sh` (13): plain / optimised (sub-rects) /
disposal previous + background over transparency, each frame vs `magick -coalesce` (fully
transparent pixels normalised with `-alpha background` - ImageMagick keeps their RGB), no loop
block = once, a single image = a picture, Ctrl+S round trip. Note ImageMagick's `-layers
Optimize` of a transparent GIF drops the transparency and its coalesce then starts from the
background colour, which browsers don't - use opaque frames for optimised fixtures.

**Aseprite (5.2):** `FILE_ASE_load` (INPUT/FILE-ASE) asks `ANIM_IMP_grid%` (the GIF grid, shared)
for a sheet when the header has 2+ frames; the canvas is then cols x rows sprite-size cells and each
image layer gets `load_layer_frame_image&(base, layer, f)` (QB64_GJ_LIB, frame f only, linked cels
load the frame they link to) `_PUTIMAGE`d into cell f with `_DONTBLEND` (pixels as they are).
`aseLayerOf$` = MKI$ per Aseprite layer: the DRAW layer it became (groups / tilemaps 0). After
`ANIM_reset`: `ANIM_set_layout%(spriteW, spriteH, 0, 0)`, count = frames, then `ANIM_ASE_apply`
reads the file itself (the library uses the header speed for every frame): frame durations (ms) ->
`ANIM_IMP_fps%(d(), n, 1000)` (the GIF timing rule with perSec 1000; 0 ms = 100) + holds; the Tags
chunk 0x2018 -> `ANIM_TG_put%` (0-based from/to + 1), a tag over every frame sets the loop
(direction 1 = REV, 2/3 = PING; else FWD); cel type 1 (linked) -> `ANIM_LK_put` on that layer's
historyId, grouped with the frame it links to. Cel opacity / z-index are not applied. QA:
`file-anim-ase-import.sh` (11; fixtures written by the test): frames / FPS / tags / links in the
dump, the PNG sequence vs the expected frames (offset sub-rect cel, linked cels, holds), a
ping-pong tag over all = loop 2, one frame = a picture. `file-aseprite-frames.sh` now reads frame
1 from the top-left cell of the 32x16 sheet.

**Sprite sheets (5.3).** *Frame data on open:* `DRW_load_from_png` (flat image, no drAn) calls
`ANIM_SHEET_import%`: `name.json` beside it (Aseprite Export Sprite Sheet array or hash,
TexturePacker hash, DRAW's own `ANIM_SHEET_export%`), read with the small `ANIM_JS_*` walker
(`_ws& / _end& / _next% / _get$ / _str$ / _num&` - no full parser; just values by key). Refused
when meta.image names another file or a frame lies outside the image. All frames untrimmed, one
size, unrotated, and exactly where `ANIM_set_layout%(w, h, gutter, margin)` puts them (margin =
frame 1's x = y, gutter from the next frame on its row, else the next row) = sliced in place;
otherwise laid out again (`ANIM_IMP_grid%` of the largest sourceSize, `ANIM_OPS_resize_keep_view`,
each rect `_PUTIMAGE`d at its spriteSourceSize offset; rotated = TexturePacker's quarter turn
clockwise, undone per pixel: sprite (x, y) = atlas (fx + h - 1 - y, fy + x)). durations ->
`ANIM_IMP_fps%(.., 1000)` + holds (else meta.fps); frameTags -> tags (a full-range tag sets the
loop; `repeat "1"` = ONCE); DRAW's own "all" tag (written when there are none) is dropped and its
meta.loop applies. *Detect Frames (2547):* `ANIM_DT_action` flattens, marks drawn pixels (alpha >
0, or <> the top-left colour on an opaque sheet), fills each 8-connected blob's extent into the
column / row masks (blobs only up to 4 M pixels, else raw columns), then the pure
`ANIM_DT_solve%` (ANIM.BM, unit-tested): first `ANIM_DT_tight%` - runs of equal size with equal
gaps and equal ends, gaps and ends <= a quarter of the cell, both axes sharing them = that grid;
else search margin / gutter 0..16 and cells per axis (<= runs, cells filling the span exactly,
`ANIM_DT_axis%`: every run inside one cell, `ANIM_fit%` gives that many) for the most cells,
then the smallest margin + gutter. An axis of one cell takes the other's gutter. Frames = up to
the last cell drawn in. One undo step (`ANIM_OPS_record`, no pixels). Emptiness alone can't tell
a gutter from a sprite's padding, so a padded sheet with gutters comes out as bigger cells
holding the same sprites in the same order. QA: `file-anim-sheet-import.sh` (17) + the unit test.

**PNG sequence (5.4).** `ANIM_SEQ_files%`: the number is the last digit run before the extension;
siblings (one `_FILES$` sweep of the folder) with the same prefix and suffix (case-insensitive)
and 1-12 digits there, sorted by value (so walk10 follows walk9). `ANIM_SEQ_import%` loads every
file twice - pass 1 for the largest size and repeats (a file whose pixels equal the previous
one's adds a tick to that frame, up to `ANIM_HOLD_MAX`), pass 2 `_PUTIMAGE`s each kept file
`_DONTBLEND` into its cell (top left) - on a `DRW_create_canvas_at_size` document (untitled: Ctrl+S
asks a name, never overwrites frame 1). FPS stays the default (files carry no timing). Entry
points: ANIM > Set Up > Import PNG Sequence... 2548 (`DRAW_open_file$`, pick any file) and `--sequence`
(`ANIM_SEQ_CLI`, scanned at include time in ANIM-IMPORT.BI; the deferred command-line load tries
it first and falls back to a plain open). QA: `file-anim-seq-import.sh` (9): padded with a
repeat + non-frames beside it, unpadded 1-10 with a smaller file, round trip through
`--export-anim` PNGs, no number / alone = a picture.

**Soundtrack (L.1, R-12 B).** `TOOLS/ANIM-SOUND`. One sound per document: `ANIM_SND_PATH` (as
picked) + `ANIM_SND_OFS` (ms into the sound where frame 1 starts; no UI yet, always 0), both in
drAn v6 and in the undo snapshot (`ANIM_OPS_snapshot$` -> `ANIM_serialize$`), cleared by
`ANIM_reset`. Frame f starts at `ANIM_SND_time#(f)` = the earlier frames' holds / FPS + offset
(sheet order). *Opening:* `ANIM_SND_sync` (from the tick) opens lazily whenever the path differs
from what is loaded (`ANIM_SND_resolve$`: the path, else the same file name beside the document)
with `_SNDOPEN(f, "noasync")` - QB64-PE decodes in the background by default, and `_MEMSOUND`
then reads a half-filled buffer (a flat waveform, on some runs only). MIDI gets
`_MIDISOUNDBANK CFG.MIDI_SF2_FILE$` first when one is set. `ANIM_SND_peaks`: the loudest sample
per 1/100 s from `_MEMSOUND(h, 0)` (INTEGER / LONG / SINGLE / unsigned byte; every `stride`-th
sample on a long sound), scaled so the loudest is 255. *24-bit (Linux, QB64-PE v4.6+, 2026-11-10):*
`_MEMSOUND` gives NO samples (SIZE 0) for 24-bit audio though it plays - 16-bit of the same
file, any length, works; the flags don't matter. `ANIM_SS_open_all` asks `ANIM_SND_readable%`
and, for a WAV, swaps the handle for `ANIM_SND_wav_load&` (DRAW's own RIFF reader: PCM 8 / 16 /
24 / 32, float 32 / 64, EXTENSIBLE; skips LIST / bext; linear resample to `_SNDRATE` into a
`_SNDNEW` stereo float sound, up to `ANIM_SND_MIX_MAX_S`), so the waveform, the mix and playback
all use it. Before this a 24-bit file had no waveform and was LEFT OUT of a mix (ANIMSC skipped).
24-bit FLAC / AIFF still get no waveform. Test: `anim-sound-24bit.sh`. *Closing / reading sound memory:* every
sound `_MEMSOUND` has read (the files, a mix) is closed through `ANIM_SND_close` and then
`ANIM_SND_let_go` (`_DELAY 0.1`): QB64-PE frees its mem lock later on its display thread, and its
lock pool has no mutex, so a free there racing DRAW's `_MEMIMAGE` / `_FREEIMAGE` handed one lock
out twice - "Memory has been freed" at ANIM-SOUND.BM:174, a critical error ON ERROR can't trap
(Rick 2026-11-09). Every read (`ANIM_SND_smp!`, the mix, `ANIM_SND_write_wav%`) asks
`_MEMEXISTS` first; `ANIM_SND_MEM_LOST` stops the loop. Test: `anim-sound-mem-race.sh`. *Playing:* `ANIM_SND_tick` (DRAW.BAS,
after `ANIM_play_tick%`) applies `CFG.ANIM_SOUND_VOLUME` (0-100, cfg only; QA pins 0) and calls
`ANIM_SND_follow cur, playing`, which the full-screen preview's modal loop calls too: playing,
the next frame runs on (re-seeked only when `_SNDGETPOS` drifts more than 0.1 s + a frame), any
other frame - a loop back to 1, a jump, ping-pong's way back - `ANIM_SND_play_at` its time;
stopped, a frame change plays just that frame's slice (hold / FPS, at least 0.06 s; `STOP_AT`),
and playback stopping stops it. *X-sheet:* a SOUND row under the notes (`ANIM_XS_sound_rows%`,
`ANIM_XS_sound_k%`), one waveform line per pixel over each frame's span (the bins it covers; the
current frame brighter); no peaks = the file name, "(not found)" when it did not open. Clicking
the row picks that frame (= a scrub). *BAS player:* `ANIM_BAS_sound$` copies the file beside the
.bas as `NAME-sound.EXT` (never a user file of the sound's own name; not found = left out, said in
the export line); the player opens it there or beside the program, `snd_follow` mirrors
`ANIM_SND_follow` (and is quiet at any speed but 1x), `--frames` adds `sound.txt` (file, found,
length ms, then per step: step, frame, its time ms). Dump: `ANIMSND open on starts lastStartMs
lenMs peaks name` (name "-" = none), `ANIMXSS rowY`, and `ANIMFS ... sndStarts sndLastMs sndOn`.
QA: `anim-soundtrack.sh` (28; a -60 dB WAV, volume 0), the unit test (v6 round trip).

**Sound files dropped, empty tracks (2026-11-09).** The X-sheet always has a SOUND row:
`ANIM_XS_sound_rows%` = `ANIM_SC_rows%` = max(1, `ANIM_SC_track_n%`, `ANIM_SC_XTRA`) capped at 4.
`ANIM_SC_XTRA` (ANIM.BI, never saved; reset in `ANIM_reset` only when not `ANIM_SB_KEEP`, so undo
keeps it; Remove Soundtrack zeroes it) is the empty rows asked for by Add Empty Track (2560). An
empty track draws the hint "drop a sound file here, or right-click" (`CP_text_dim`). Remove
Track (2561, `ANIM_SC_drop_trk%`) takes a track's clips away and moves higher tracks up; undo is
recorded when the snapshot changed (an empty track between clips moves them). New tracks
(Soundtrack... with sound, Add Sound on a New Track, a drop off a SOUND row) use
`ANIM_SC_free_trk%` = the first track with no clips. *Drops:* `DROP_handle_dropped_file` sends a
sound file (`ANIM_SND_is_sound%`, the Soundtrack... extensions) to `ANIM_SND_drop_file` before
any other route (never an image import or a new window): on a SOUND row that track from the
start of the frame under the pointer; elsewhere on the X-sheet a new track from that frame; off
it a new track from the current frame; a plain picture says to make frames first. Both the
dialog and the drop go through `ANIM_SND_add_list%` (one undo step). *QA:* with `DOCK_DUMP` set,
`DROP_qa_poll` (main loop, every 0.2 s) reads a path from `<DOCK_DUMP>.drop`, deletes it and
queues it like an OS drop - `anim-sound-drop.sh`. The sound palette entries are registered after
the frame ones and say "span", not "frames", so "delete frame" / "copy frame" find the frame
commands (F6 shipped "Delete Sound (... the selected frames' sound ...)" first, which caught
"delete frame").

**Sound clips and tracks (F6, field kit T-28).** Since F6 `ANIM_SND_PATH` / `_OFS` are gone: the
soundtrack is `ANIM_SC_*` in `TOOLS/ANIM.BI` (so the unit test sees it) - up to `ANIM_SC_MAX` (32)
clips, each PATH, TRK (1..`ANIM_SC_TRACKS` = 4), AT (timeline ms; 0 = frame 1's start), IN (ms
into the file), LEN (ms; 0 = to the file's end), plus FMS (the file's length as ANIM-SOUND found
it; not saved; 0 = unknown, then a to-the-end clip ends at `ANIM_SC_FOREVER`). Pure ops in
ANIM.BM: `ANIM_SC_add% / _remove / _clear / _end& / _split% / _cut% (trk, a, b) / _copy% /
_copy_clip / _paste% / _track_n% / _text$`; the sound clipboard is `ANIM_SCB_*` (pieces at ms
from the span's start + SPAN). A cut never ripples later sound; a paste first cuts its span.
*Saving:* the v6 block is clip 1 (ofs = IN - AT, so an older DRAW plays it); a v7 block (n, then
trk at in len pathLen path per clip) follows only when the clips are not "one clip on track 1 from
0 to the end" - so the simple case stays v6 (`anim-soundtrack.sh` checks `0600`). v7 replaces
v6's clip on load. *Playing (ANIM-SOUND):* `ANIM_SS_*` caches each file once (opened noasync, ms,
peaks at `ANIM_SND_PK(PK0..)`), reopened when `ANIM_SS_want$` (document folder + the sorted
paths) changes. `ANIM_SND_build` (when the clip signature changes, not while `ANIM_SC_DRAG`):
one clip with LEN 0 plays its file's own handle with `ANIM_SND_BASE = (IN - AT) / 1000` (MIDI /
trackers keep working); anything else is `ANIM_SND_mix` - a `_SNDNEW(frames, 2, 32)` at
`_SNDRATE` from frame 1's start, each readable clip's `_MEMSOUND` samples added in (mono spread
to both), clamped to +-1 when more than one; unreadable clips are skipped
(`ANIM_SND_SKIPPED`). A mix is ours to close (`ANIM_SND_MIXED`); `ANIM_SND_drop` never closes a
file's handle. `ANIM_SND_time#(f) = ANIM_SND_frame_ms#(f) / 1000 + BASE`. Up to 10 minutes are
mixed (`ANIM_SND_MIX_MAX_S`). *X-sheet:* a SOUND row per track (`ANIM_XS_sound_rows%` =
`ANIM_SC_track_n%`, `ANIM_XS_sound_trk%(k)`); timeline ms <-> x is linear (`ANIM_XS_ms_x%` /
`ANIM_XS_x_ms#`, ticks before `firstF` = `ANIM_XS_t0%`); a clip is a tinted block to the grid's
end with its file name and waveform (`ANIM_SC_peak%`): a row taller than text by 10+ px has
the name on its first text line and the waveform under it; a text-high row draws the waveform
softer (alpha &H90) with the name over it. The picked one is outlined in
`ANIM_FRAME_drawing`. A left / right press on a row (`ANIM_XS_sound_press%`) picks the clip,
sets `ANIM_SC_TRACK`, `ANIM_SC_FOCUS` and `ANIM_SC_MENU_T` (the pressed frame's start); a plain
left press on a clip starts `XS_DRAG_SOUND` (`ANIM_XS_sound_drag`: + ms dragged, `ANIM_SC_snap&`
to a frame start unless Shift, the row under the pointer = the track; one "Move Sound" undo on
release). A right release opens the lightbox popup as `menuKind = 1` (`ANIM_SC_menu_build`, item
values = action ids; `ANIM_SC_FROM_MENU` makes Paste / Split act at MENU_T). *Keys:*
`INPUT_dispatch_frame` asks `ANIM_SC_key%` first while focused (Ctrl+C / X / V, Delete,
Backspace -> 2554-2557, so the canvas never sees them); `ANIM_SND_tick` drops the focus on Esc
(`_KEYDOWN` edge - Esc is not a dispatcher event) or on a press anywhere but the rows (unless the
rows' menu took it: `ANIM_SC_KEEP`). The keys act on `ANIM_SC_span%` (more than one frame
selected: their span of the focused track) else the picked clip. Adding (`ANIM_SND_add_files%`)
uses the multi-select dialog: files laid one after another. *BAS:* a single to-the-end clip is
copied as before (`ANIM_BAS_SND_OFS`); otherwise `ANIM_SND_write_wav%` writes the mix as
`NAME-sound.wav` (16-bit stereo) with SND_OFS 0. Dump: `ANIMSC n sel track focus mixed skipped
clipN clipSpan dragging` + per clip `trk at in len end`; `ANIMXSS` = every SOUND row's y;
`ANIMXSC clip xa xb`; `ANIMSCM x y w` + `action y` per pickable item while the menu is open;
tooltip id 3000 + clip. QA: `anim-sound-edit.sh`, the unit test (clip ops, v6 / v7 rules).

## A selection stays put in its cell (2.9, Q-18)

`ANIM_SELBOX_watch` (main loop, before `ANIM_SAME_tick%`): when `ANIM.current` changed since
the last frame - keys, strip, playback, a frame op or its undo - and the selection's bbox
(`MARQUEE.BOX`, or `WAND_MIN/MAX` for a mask) lies inside the cell of the frame it was on, it
moves by the cell offset (`ANIM_SELBOX_shift`: box + mask + wand bounds, `WAND_EDGE_DIRTY`, as
`MOVE_apply_transform` shifts a moved float's mask). It stays when it spans cells (Select All),
or is being drawn / moved / resized, or floats (Move, Transform). Not an undo step: the
selection's own undo steps swap with whatever is live. QA: `anim-selection-follow.sh`
(`ANIMSEL active boxX boxY boxW boxH wand minX minY maxX maxY`, written with `ANIMLF`).

## The frame selection (`TOOLS/ANIM`, 2.3)

`ANIM_SEL()` + `ANIM_SEL_ANCHOR`: pure state, unit-tested. `ANIM_SEL_is%` (nothing selected =
the current frame is), `ANIM_SEL_count%`, `ANIM_SEL_click f, ctrl, shift` (plain: current +
only one; Ctrl: toggle, current when it goes in, the nearest selected when the current leaves;
Shift: anchor..f, Ctrl+Shift adds; Ctrl and plain set the anchor), `ANIM_SEL_span a, b` (first..
last when 2+ selected - Play plays that span, R-20), `ANIM_SEL_clear`. `ANIM_apply_plan` carries
the selection with the frames through every op (a new frame is unselected); `ANIM_reset` and an
undo / redo of a frame op (`ANIM_OPS_restore`) clear it. Not saved, not an undo step.
`ANIM_OP_MOVE_SEL` (10, no action id): unselected frames before `ANIM_MOVE_TO`, the selected in
order, the rest. `ANIM_OP_SET_COUNT` (11, no action id): `ANIM_COUNT_TO` frames. 2.5 / 2.7 act on this selection.

## Saved

The `drAn` PNG chunk (`draw-fileformat.md`; v2 adds the layer flags), read from .draw and plain PNG. The ask answer
and playback are not saved. Config: `FRAME_GRID`, `PREVIEW_SHOWS_FRAME`, `LIGHTBOX`, `LIGHTBOX_PANES`, `XSHEET`,
`CLIP_FRAME_LIGHTBOX`, `CLIP_FRAME_SHEET`,
`ANIM_PANEL_VISIBLE / _X / _Y`. Theme: `THEME.ANIM_FRAME_border / spare / current /
label_fg / label_bg`.

**Document paths:** `ANIM_reset` in all seven (`DRW_load_binary`, `DRW_new_canvas`,
`DRW_create_canvas_at_size`, `FILE_ASE_load`, both PSD paths, `DRW_load_from_png`;
gotcha 15). It also stops playback and clears the ask answer.

## QA

- Dump lines (`DOCK_DUMP`, written by `DOCK_dump_state$`):
  - `ANIM active count current frameW frameH gutter margin cols rows fps loop gridDrawn dx dy canvasW canvasH playing previewFrame`. `dx dy` is the canvas origin on screen when the grid is drawn.
  - `ANIMC` + per frame (<= 64): `0` for an empty cell, else the CRC32 of its pixels on every moving layer. Use it to check where drawings went.
  - `ANIMP visible docked x y w h scale% hold sizeMode pendRow`
  - `ANIMLB shown x1 y1 x2 y2 stripY stripH barY barH edY edH stripFirst stripN cellW cellH panes paneW paneH pad drawPane`, `ANIMLBC` + `x w` per transport control (1 `|<` .. 5 `>|`, 6 loop, 7 time, 8 FPS, 9 seek, 10 count, 11-13 copy / paste / cut, 14 `+`; w = 0 dropped), `ANIMLBP clipLightbox clipSheet` + `frame dx dy dw dh` per pane (its picture), `ANIMLBS dragging dropSlot anchor nSelected` + the selected frames (<= 64), `ANIMLBE editing confirmTo menuOpen menuHover seekHeld menuX menuY menuW text` (`-` = empty).
  - `ANIMPL nav r1..r6 loop rowH minusX plusX chipW pad panelW ops mode onion on1..on3 onionBefore onionAfter onionOpacity` (native px but the last three; viewport = disp + native * scale% / 100). The nav row has 5 chips (`|< < PLAY > >|`), the others 4, and the mode row 2.
- Tests: `anim-frame-grid`, `file-anim-chunk`, `anim-numpad-keys`, `anim-menu`,
  `anim-panel`, `anim-panel-spinners` (number boxes: wheel / Shift, middle click, drag, click to type, undo), `anim-frame-ops`, `anim-frame-start`, `anim-playback`, `anim-lightbox` (pane / strip contents checked by each frame's mark colour in the snapshot; the floating Preview painted out), `anim-lightbox-draw` (pane clicks / strokes / rectangles land in their frame's cell - checked with `ANIMC`; the same canvas pixel as a sheet-view click; clip on / off in both views; undo), `anim-lightbox-strip` (click / Ctrl / Shift selection, tint, Play plays the span, drag reorder of a selection / a single frame with `ANIMC` order, the drop marker, undo, wheel scroll), `anim-lightbox-bar` (loop menu, FPS spinner + wheel + undo, seek scrub, count box typing / numpad / Esc / shrink question). Unit:
  `QA/unit/anim-unit.bas`. Fixtures are built in the test with `magick` +
  `QA/fixtures/png-chunk.py put`. Run on the user profile too (`QA_USER_PROFILE=1
  QA_USER_SCREEN=1152x712@3 QA_XVFB_RES=3840x2400`); that layout has no Preview window.
- `assert_regions_differ` takes the snapshot **file paths** (`$SNAP_RESULT`), not labels.
  `snap_region` takes ~1.3 s, so don't time playback with it.

## AnimBrush (TOOLS/ANIM-BRUSH, branch `animation`, A1)

- Cels live in `AB_CEL()` (`AB.n`, `AB.cur`, `AB.w/h`, `AB_FROM()` = source frame);
  `CUSTOM_BRUSH.IMAGE` is a **copy** of the current cel (`AB_show k`), so every custom
  brush routine works unchanged and may replace IMAGE freely. Never alias a cel handle
  into IMAGE (double free).
- `CUSTOM_BRUSH_reset` calls `AB_clear` - Ctrl+B, Drawer brushes and the char map brush
  are one picture. The stash keeps cels: `CUSTOM_BRUSH_stash` -> `AB_stash` (moves the
  handles to `AB_SV_*` before the reset), `_unstash` -> `AB_unstash`, `_clear_stash` ->
  `AB_clear_stash`.
- `AB_pick_up merged`: source frame = `ANIM_frame_at%` of the box's middle (else
  `ANIM.current`); each cel reads `box + (cell(f) - cell(srcF))` (+ apron on the layer
  path; `LAYERS_flatten&` for merged). The selection shape is read once into a string
  before `MARQUEE_reset`. Pixels copied with `_DONTBLEND`; BG-colored = clear (as Ctrl+B).
  Frames: `ANIM_SEL_count% > 1` (a strip click selects one; a tag click selects its span) -> those
  (anchor = srcF), else **every frame** 1..count (anchor 1; Rick 2026-11-12, was srcF..count).
  Picked from a span that IS a tag (`ANIM_TG_selected%`): `AB.nm` = the tag's name (status badge
  `ANIMBRUSH WALK 3/8`, stored in the bin's `DRAWER_BRUSH_SLOTS().NM` by `AB_slot_store%`, back via
  `AB_slot_load`; Load names it after the file; `AB_clear` empties it). Saved after the slot records
  as `ABN1` (`AB_names_blob$`, see draw-fileformat.md). Dumps `ABRN name`, `ABBN slot:name`.
- Hold the Brush key + select (`AB_hold_pickup`, called every frame from KEYBOARD_input_handler
  beside the eraser hold): with `AB_sel_tool%` (marquee 5, select 30-33, wand 40) the Brush
  binding (98) forbids `CTX_SELECT_TOOL_ACTIVE` (bit 13), so its press does not switch tools. Held
  through a press + release that leaves a new finished selection (`AB_sel_sig$` changed): 2+
  frames -> action 2563, else `CUSTOM_BRUSH_capture_from_marquee` + 101 (not 1101, which drops a
  brush). Released with no pick up = a tap -> 101. The key is the Brush tool's binding
  (`AB_brush_key&`, rebinds follow). Dump `ABRH` (1 held, 2 picked up, 3 tapped). Test
  `animbrush-hold-pickup` (18). step-modes / anim-move select frames 3-6 before their pick up.
- Actions 2563 / 2564 (ANIM > ANIMBRUSH flyout + command palette "AnimBrush: Pick Up ...").
- A2 step modes (`AB_STEP` global, kept across pick ups): FOLLOW = cel `AB_seq%(f - AB.anchor)`
  (anchor = pick up frame, 1 after a new / opened document - `AB_new_document` beside every
  `ANIM_reset ' frame layout belongs to the old document`), CLICK = `AB_seq%(AB.clickPos)`,
  moved on in `AB_tick` (main loop, inside the lightbox view push) at the release of a press
  that stamped, ALL = `AB_stamp_all`: each frame's cell copied to a temp, the brush rendered
  into it, put back with `_DONTBLEND` (clipped per cell; ends the lightbox one-frame clip
  first). A picture without frames is CLICK (`AB_mode%`). Hook: `CUSTOM_BRUSH_stamp` asks
  `AB_stamp%` first. Orders `AB_ORDER` via `AB_seq%`. The brush stroke's history is a whole
  layer before/after, so ALL is one undo step with no extra code.
- `AB_show` must keep `CUSTOM_BRUSH.WIDTH/HEIGHT` (the scaled size); only pick up sets them.
- Keys Alt+[ / Alt+] / Alt+\ = 2565-2567 in `INPUT_register_key%` (MOD_ALT, like Alt+,);
  FOLLOW/ALL shift `AB.anchor`, CLICK shifts `AB.clickPos`. Step / order 2568-2574 are
  checkbox rows in the flyout (`hasCheckbox` set after `MENUBAR_register_submenu_child`).
- Dump `ABRS step order anchor clickPos mode`, `ABRP f:cel ...` (which cel is on the current
  layer at the last stamp's spot moved to each frame's cell; `-` empty, `0` other). Test
  `animbrush-step-modes` (31: follow / click / all + undo / 4 orders / edge clip by ANIMC CRCs).
- A3 transforms: rotate cw / ccw, 2x h / v and outline change the picture itself, so each
  calls `AB_each%(AB_OP_*)` right after its ACTIVE / IMAGE checks: for every cel it hands the
  cel to `CUSTOM_BRUSH.IMAGE`, restores the brush fields (size, flips), runs the routine again
  (`AB.inEach` stops the recursion), keeps the result; then `AB.w/h` = ORIG size and the
  current cel is shown again. Flip / scale / recolor are drawn at stamp time, so they need
  nothing. The Eraser goes through `CUSTOM_BRUSH_render`'s eraser branch per cel (and inside
  `AB_stamp_all`'s temps). A lightbox pane stamp picks its cel by `AB_frame_of%` (the frame under
  the stamp). Test `animbrush-transforms` (19: exact cel CRCs for rotate / 2x, outline sizes,
  eraser + flip via every-frame stamps checked with ANIMC, a pane stamp via ABRP).
- A4 Drawer bins: `DRAW_BRUSH` has `CELS` (strip), `N`, `CW`, `CH`; `AB_slot_drop` at every
  site that replaces or frees a brush slot's `IMG` (free_samples, clear_slot, slot_clear, the
  import paths, clear_active_set); `DRAWER_swap_slots` swaps the whole TYPE so drags carry the
  cels. Shift+click: `DRAWER_store_to_slot` -> `AB_slot_store%` when the source is the custom
  brush and an AnimBrush is up. Picking: `DRAWER_load_brush_slot_to_custom` ends with
  `AB_slot_load` (anchor 1). Render: `AB_slot_put` (hovered = `AB_slot_cel_now%`, TIMER x
  `ANIM.fps`, 12 without frames) + `AB_slot_badge` (film strip, 3x5 digits). The main loop's
  `AB_bin_needs_redraw%` keeps a hovered bin playing (redraw only when the cel changes); the
  Preview's Quick Look re-copies when `AB_QL_CEL` changes. Files: see draw-fileformat.md (drAb /
  DSA1). Dump `ABBIN slot:n:cw:ch:stripCrc`, `ABQL hoverSlot hoverCel qlSlot qlCel qlCrc`. Test
  `animbrush-bin` (20: .dset load, pick, hover plays + Quick Look, store, Ctrl+B, drag, plain
  over it, Save Drawer Set via the dialog with an absolute path, reload, .draw drAb + Ctrl+S).
- A5 load (action 2575, `AB_load_dialog` / `AB_load_file%`; drops: `AB_drop_on_bin%` from
  INPUT/DROP.BM): `AB_frames_from_file%` fills `AB_LD()` (all one size) - GIF via
  `ANIM_GIF_frames%` (TOOLS/ANIM-IMPORT, the decode loop shared with the GIF import: toBrush =
  TRUE puts frame k in `AB_LD(k)`), APNG via `AB_apng_frames%` (each frame's fdAT/IDAT rebuilt as
  its own PNG, `_LOADIMAGE(..., 32, "memory")`, blend source / over, dispose none / background /
  previous), else `AB_sheet_frames%` (drAn layout via `ANIM_fit%` + `ANIM_rect_at`, or a row /
  column of squares). Caps: `AB_MAX_CELS`, `AB_LOAD_MAX_PIXELS` (16M px read). `AB_install_loaded%`
  crops to the union box of drawn pixels. Test `animbrush-load` (11: strip, GIF, partial-frame
  GIF, APNG, sheet, plain; drops on bins via the QA drop hook `<DOCK_DUMP>.drop`).
- A6 Move Brush (TOOLS/ANIM-MVBRUSH, actions 2576 start / 2577-2580 ease / 2581-2584 next cel
  every N / 2585 apply / 2586 cancel): `MVB.active` makes `MOUSE_handle_tool_phase` hand the
  mouse to `MVB_mouse` and exit (like the grid-offset pick), so no tool acts; the path is kept
  relative to the press frame's cell (`MVB.fromF`, `rx0..ry1` = the brush's middle). Range
  `MVB_frames%` (strip selection 2+, else fromF..last). Step i of n: t = i/(n-1) eased
  (in t², out t(2-t), in-out t²(3-2t)), top left = INT(r0 + (r1-r0)e + .5) - W\2, cel
  `AB_seq%(i \ MVB_EVERY)`. Enter (KEYBOARD.BM `CHR$(13)`, first branch) -> `MVB_apply`: per
  cell temp copy + `CUSTOM_BRUSH_render` + `_DONTBLEND` put back (as `AB_stamp_all`), one
  `HISTORY_record_brush` with a full-layer before copy; Esc (first branch) -> `MVB_cancel`.
  Preview: `MVB_previewing%` sets `need_shape_preview%` in `RENDER_tool_previews`;
  `MVB_preview` puts the cached ghost (every stamp, alpha halved, keyed by path + settings +
  brush) at the press cell + the path line and a dot per step. `AB_new_document` cancels it
  (all three document paths). Dump `MVB active dragging hasPath fromF ease every rx0 ry0 rx1 ry1
  n`, `MVBP f:x:y:cel`, `MVBB f:x:y:w:h` (drawn bounds per cell), `MVBK f:cel`. Test `anim-move`
  (24: no brush, path, ghost shows / goes, Esc, plain brush x 4 eases, undo / redo, AnimBrush
  cels every 1 / 2 frames, range from frame 3).
- Move Brush in 3D + typed values + AnimPaint (2026-11-11, Rick: "1, 2 and 3 ... scale, rotate,
  position, opacity, tint"; actions 2587-2589 path LINE / DRAWN / LIVE, 2590 AnimPaint (start
  with the live path; again stops), 2591 PLAY, 2592 RESET). Settings `MVB_V(MVB_BOX_Z..T1)`
  (Z, turn X/Y/Z degrees, size / opacity / tint start + end %), `MVB_COUNT` (0 = through the
  last), `MVB_PATH`; session-only, not undo steps. `MVB_pose i, n, cx, cy, e, k`: the middle
  (LINE lerp; DRAWN by arc length over `MVB_PX/PY`; LIVE the last point at or before the step's
  start time = sum of holds / fps, `MVB_step_time#`), e = eased t, cel. `MVB_stamp` keeps the old
  `CUSTOM_BRUSH_render` path exactly when `MVB_plain%`; otherwise `MVB_stamp_xf`: brush rendered
  to a W x H temp (eraser: its shape), corners at +-W/2 x size, turn Z, tilt X, turn Y, + Z, then
  perspective toward the cell's middle (`MVB_EYE` 300: f = 300 / (300 + z)); inverse of the
  square-to-quad homography (Heckbert) sampled per dest pixel centre, nearest pixel - no
  `_MAPTRIANGLE` (two affine triangles kink a tilt). Tint toward FG, opacity, src-over by hand (or
  erase alpha). The middle is rounded like the plain stamp (`INT(cx + .5) - W\2 + W/2`) so an
  identity transform lands on the same pixels. LIVE: the press stores t0, each moved point its
  time, `MVB.dur` the stroke length (`MVB_needs_redraw%` keeps it counting while still); the
  release calls `MVB_apply`, which for LIVE keeps the mode on. Frames: `MVB_live_n%` = frames
  whose start time <= dur. Panel: `ANIMP_render_move` replaces the frame rows from `yNav` down
  (`ANIMP_mvY(1..10)`, boxes right-aligned in 3 slots `ANIMP_mv_box_x%`, vr = `ANIMP_MV_BOX0` +
  `MVB_BOX_*` routed through `ANIMP_box_*` to `MVB_box_value& / _on% / _step / _set /
  _default&`); `MVB_start` opens the panel when shut (`MVB.openedPanel`) and `MVB_cancel` shuts it
  again. Typing a box with no LINE path puts a still path at the cell middle. Dumps: `MVBV path
  count z tx ty tz s0 s1 o0 o1 t0 t1 playing nPts durMs plain fgHex`, `MVBA f:a:r:g:b` (most
  opaque pixel per cell), `ANIMPM on y1..y10 slotX1 slotX2 slotX3 valW`. Test `anim-move-3d`
  (23: panel opens / shuts, typed TURN Z 90 in place (bounds 12:14:8:4 -> 14:12:4:8), RESET,
  SIZE 50, middle click, OPACITY fade (frame 3 alpha 153), TINT to FG, Z 300 + X 8 (18:15:4:2),
  DRAWN L path, PLAY / STOP, Esc, AnimPaint stroke + one undo + stays on). Palette: "AnimPaint"
  is registered before the path commands, or "animpaint" would match "Path Live (AnimPaint)".
- Dump: `ABR n cur w h merged srcFrame brushActive brushW brushH brushCrc`,
  `ABRC frame:crc ...` (BGRA CRC32, `0` = clear). Tests `animbrush-pickup` (expected CRCs
  worked out from the fixture in python), `animbrush-pickup-edges` (wand shape, stash, plain
  Ctrl+B, no frames).

## Clip layers (`TOOLS/CLIP`, PLANS/CLIP-LAYERS.md, phase 1 2026-11-12)

A clip layer (`LAYER_TYPE_CLIP` = 6) plays an AnimBrush across the frames. It is a
**generated layer**: `CLIP_rebuild slot` redraws its `imgHandle&` from the clip (cel
`CLIP_cel_for%` in each frame's cell, flipped, at px / py relative to the cell, `_DONTBLEND`,
apron-aware), the way a symbol child is rebuilt from its parent - so the render, onion skin,
playback and every exporter (`LAYERS_flatten&`) read it unchanged.

- **Data** (`CLIP.BI`): `CLIP_SRC()` = the cels copied into the document (Rick Q1: copy, not a
  Drawer link), one strip `n * cw` wide; `CLIP_INST()` = one per clip layer, found by the
  layer's **historyId** (kept when the layer goes, so undo of a delete brings the clip back;
  a save writes only instances whose layer is there). `CLIP_tick%` (main loop, after
  `ANIM_SND_tick`) rebuilds dirty instances and all of them when the frame layout signature
  (`CLIP_layout_sig$`) changes.
- **Pure math** `CLIP-MATH.BM`: `CLIP_cel_for%(f, n, every, start, in, out, mode)` (LOOP /
  PING / ONCE = nothing after the last cel (Q2) / HOLD / REV) and `CLIP_remap%` (In / Out
  through a frame op's `ANIM_SRC` plan; an open Out (0) stays open). Unit test
  `QA/unit/clip-unit.bas` (25 checks).
- **Place** (2620): `CLIP_place_start` (refusals; Move Brush cancelled; Brush tool so the brush
  shows the cel), `CLIP_PLACING` 1 waits for a click in `MOUSE_input_handler` (after the MVB
  intercept), `CLIP_place_at` puts cel 1 in the clicked frame (Q3), opens the Animation panel,
  and records the layer add (`HISTORY_refresh_layer_add_snapshot` - its payload carries
  layerType, so redo brings a CLIP layer back). Esc / right-click cancel.
- **Settings**: `CLIP_set which, v` (1 In, 2 Out, 3 start, 4 every, 5 mode, 6 flipX, 7 flipY,
  8 x, 9 y) - one `HISTORY_KIND_CLIP` (22) record each; `CLIP_set_keyed` from the panel merges
  a held drag into one record (`CLIP_KEY` / `CLIP_LAST_KEY`, same idea as `ANIM_OPS_record`).
  Bake (2621) sets the type to IMAGE in one record (undo brings the clip back).
- **Animation panel** (Q5): while `ANIMP_clip_on%` (current layer is a clip, Move Brush off)
  `ANIMP_render_clip` replaces the frame rows on the Move rows' places (`ANIMP_mvY`): 1 nav,
  2 mode chips (`ANIMP_CTL_CLMODE0` 52), 3 IN OUT, 4 CEL EVERY, 5 X Y (boxes
  `ANIMP_CL_BOX0` 40 + 1..6 -> `ANIMP_cl_field%`), 6 FLIP X / FLIP Y / BAKE
  (`ANIMP_CTL_CLBTN0` 57). Box checks test `vr > ANIMP_CL_BOX0` before `vr > ANIMP_MV_BOX0`.
- **Refusals** (Q4): the paint-tool guard in `MOUSE.BM` (same tool list as the symbol guard,
  `CLIP_refuse%`), `CLIP_cmd_filter%` at the top of `CMD_execute_action` (315 / 316 flip the
  clip instead; Cut / Paste / Clear / Scale / Rotate / Stroke Selection / Transform / Effects
  2001-2281 refused unless a pixel layer is selected too - `CLIP_others_selected%`, the
  topmost one or 0), Merge Down onto a clip (LAYERS). `IMAGE_ADJ_collect_targets` skips clip
  layers, so a multi-select Image command changes the pixel layers only.
- **Move**: in a lightbox pane `ANIM_LB_move_begin%` hands a clip layer to `CLIP_drag_begin /
  _to / _end` (live px / py, one record at the release, also from `ANIM_LB_move_end`); arrows
  with the Move tool -> `ANIM_LB_nudge` -> `CLIP_move_by`. Sheet view: `MOVE_capture_selection`
  treats a clip like a symbol child (snapshot shifted live), `MOVE_apply_transform`'s clip
  branch -> `CLIP_move_by` + rebuild (scaling refused; a press on a box handle just moves -
  `MOUSE_tool_move`). V already lifts the layer, so the box's corner is a handle. With pixel
  layers selected too, the capture lifts the topmost of them as the primary (`GROUP_ORIGIN` =
  the clip, so `MOVE_reset` makes it current again) and the clip moves in the linked loop.
  Dump `MOVE active transforming symbolChild captured origX origY curX curY` (GUI/DOCK).
  Every release calls `MOVE_sync_base` (ORIGINAL = CURRENT), so a commit's delta is per drag.
- **Frame ops**: `ANIM_OPS_moves%` / `ANIM_CV_scale_wants%` skip clip layers (they stay put);
  `CLIP_remap_all oldCount, newCount` after both `ANIM_apply_plan` calls; frame-op snapshots
  get a `CLP1` block (`CLIP_snapshot$` / `CLIP_snapshot_apply`) so undo puts In / Out back.
- **Documents**: `AB_new_document` calls `CLIP_new_document` (every document path calls it).
  Saved as IMAGE in drAw + the `drCl` chunk (draw-fileformat.md). Duplicate Layer copies the
  instance (`CLIP_duplicate`); the layer panel shows `[C] `.
- **Dump**: `CLIPP placing current`, `CLIP slot src in out start every MODE flipX flipY px py`,
  `CLIPC slot cels` (`.` none, 10+ letters), `CLIPX slot f:x:y:w:h:TL:TR` (pixel bounds in
  each cell, cells up to 64 px), `CLIPS src n cw ch name`, `ANIMPC clipRowsOn`. Test
  `QA/tests/clip-layers.sh` (42 checks: place, modes, panel boxes typed, flip, refused brush,
  pane drag + nudge, insert / delete frames, bake, Ctrl+S + reload, batch export) and
  `QA/tests/clip-guards.sh` (13: Desaturate refused / multi-select, sheet-view move, linked
  move). Shared fixture + helpers: `QA/clip-lib.sh` (`cl_setup`, `cl_cx/cl_cy` from the ANIM
  line's dx dy - VIEW's offset is not the canvas origin).
- **Update Clip from Bin / from AnimBrush** (2629 / 2630, `CLIP_update fromBin`): a NEW source
  (`CLIP_src_from_bin%` / `CLIP_src_from_ab%`, both via `CLIP_src_new%`) and every clip layer
  on the old source points at it, one history group; undo points them back (old sources stay in
  the table; a save writes only the used ones). `AB.binSlot` = the Drawer bin `AB_slot_load`
  loaded (0 after `AB_clear`); a source copies it. From Bin with no bin, or the bin no longer an
  AnimBrush: refused with a message. `CLIPS src n cw ch bin name`. Test
  `QA/tests/clip-update.sh` (15).
- **Make Clip from Selected Frames** (2631, `CLIP_make`): `AB_pick_up FALSE` on the marquee
  (selected frames, or all), then each cel's drawn pixels are CUT from the current pixel layer
  (`HISTORY_record_transform`, before image) and `CLIP_place_core%` places it at the marquee's
  top left in the first picked frame, Out = first + n - 1 (0 when that is the last frame), mode
  Loop - the frames look the same. One history group. Refused on a non-IMAGE layer. Test
  `QA/tests/clip-make.sh` (12). `CLIP_place_at` = `CLIP_place_core%(f, x, y, 0, -1)`.
- **Drop on the canvas** (`CLIP_drop_file%`, INPUT/DROP route 0c): an animated GIF / APNG
  with the document's frames on = Place as Clip at the frame under the pointer, centred. Only
  GIF / APNG: a `.draw` with frames still opens as a document and a PNG sheet still stamps
  (a row-of-squares PNG would be misread as frames). Test `QA/tests/clip-drop.sh` (9).
- **X-sheet clip row** (TOOLS/ANIM-XS `ANIM_XS_cl_*`): a clip layer's row is a bar from In to
  its last frame (Out, or the last) with each frame's cel number (`-` none) and grips at both
  ends, in place of the cell thumbnails. A plain press (`ANIM_XS_cl_press`, after the row's layer
  is selected): within 3 px of an end = `XS_DRAG_CLIP` that end, inside = the whole bar;
  `ANIM_XS_cl_drag` follows the frame under the pointer via `CLIP_set_keyed` with
  `CLIP_XS_KEY` (a new negative key a press - never an Animation panel press key), so a drag is
  one undo step. Out dragged to the last frame = 0 (to the end). Dump `ANIMXSCL slot y xa xb in
  out` (NOT `ANIMXSC`: that one is the SOUND clips'). Test `QA/tests/clip-xsheet.sh` (9).
- **Clip sources** (2632-2637, `CLIP_src_*` / `CLIP_sources_*`): the Animation panel's SOURCE
  row (`ANIMPM` place 7, `ANIMP_CTL_CLSRC0` 60-63, `ANIMP_cl_src_x`) has `<` / `>` (the current
  clip's previous / next listed source - `CLIP_set 10`, one undo step; Start Cel clamps), RENAME
  (input box; every clip on that source shows it; not an undo step) and LAYERS (multi-selects
  every clip layer on the source). ANIM > Clip Layer > Clip Sources... is a `DRAW_alert` overview
  (each source, its cels / size, the layers using it); Remove Unused Clip Sources sets
  `CLIP_SRC().gone` on unused sources. A gone source stays in memory for undo and comes back on
  the list as soon as a layer uses it again (`CLIP_src_listed%`); a save writes only used sources.
  The panel info line adds the layer count when a source is shared. Dump: `CLIPS` lists only
  listed sources; `CLIPSU src:users ...`. `CLIP_current%` is an instance index - tests read the
  current layer's clip via `LPANEL` field 3. Test `QA/tests/clip-sources.sh`.
- **Sound cues, data** (2638-2641, `CLIP_cue_*` / `CLIP_cues_*`, K7): a source's sounds in a
  document-wide table (`CLIP_CUE_SRC / KIND / CELN / PATH`, max 128): kind `CLIP_CUEK_CEL` (plays
  whenever cel k shows), `_ONCE` (the clip's In frame), `_LOOP` (In and each time the cels start
  over). Every clip on the source plays them. Undo: `CLIP_state$` = type + instance blob +
  `CLIP_cues_blob$(src)`, so every clip undo record snapshots its source's cues and linear undo
  stays right without a new history kind; `CLIP_history_apply` puts them back. Update Clip from
  Bin / AnimBrush copies the cues to the new source. Commands: ANIM > Clip Sounds > Sound on This
  Cel... (the cel the current frame shows; refused where it shows none), Sound When the Clip
  Starts..., Sound Each Time the Clip Starts Over..., Remove the Clip's Sounds. Saved in drCl
  v2. Dump `CLIPQ src kind cel name`. Test `QA/tests/clip-cues.sh` (`CL_EXTRA` in clip-lib
  passes `--option LAST_DIR_OPEN=` so the file dialog opens on the fixtures).
- **Sound cues, playing** (K8): `CLIP_cues_gen_sync` (first thing in `ANIM_SND_sync`, every
  tick, and in `ANIM_BAS_sound$`) rebuilds them as **generated soundtrack clips** at
  `ANIM_SC_MAX + 1 .. + ANIM_SC_GN` (max `ANIM_GC_MAX` 256, `ANIM_SC_GSLOT` = the clip layer)
  whenever `CLIP_cues_sig$` changes (each clip layer with cues: heard, instance blob, cel count,
  cues; frame count, fps, holds). The sound side (`ANIM_SS_want$`, `ANIM_SS_open_all`,
  `ANIM_SND_sync`, `ANIM_SND_build`, `ANIM_SND_mix`, the BAS export) walks
  `ANIM_SC_all%` clips through `ANIM_SC_ix%`; everything that edits, saves or draws the SOUND rows
  still walks `1..ANIM_SC_N`, so the generated ones never count against the 4 tracks or 32 clips.
  When a cue fires is pure math: `CLIP_cue_fires%` (TOOLS/CLIP-MATH, unit test
  `QA/unit/clip-unit.bas`): on cel = each time that cel comes up (a step boundary, every `every`
  frames from In; not while HOLD keeps its last cel); start = In; each loop = In + every period
  (LOOP / REV n steps, PING 2n-2, ONCE / HOLD none). A hidden clip layer, or one in a hidden
  group (`CLIP_layer_heard%`), is silent. Dump `ANIMSCG n (slot ms file)...`. Test
  `QA/tests/clip-cues-play.sh` (incl. the BAS export's mixed WAV onset).
- **Sound cue UI** (K9): Animation panel clip rows 8-9 (`ANIMPM` places): SOUND `CEL START LOOP`
  (`ANIMP_CTL_CLSND0` 64-66 → actions 2638-2640, `ANIMP_cl_snd_x`) and the sound list (the picked
  sound in words, `< > X` = `ANIMP_CTL_CLCUE0` 67-69 → 2642-2644, `ANIMP_cl_cue_x`;
  `CLIP_CUE_PICK` / `CLIP_cue_picked%`, a new cue becomes the picked one; X = `CLIP_cue_del`, one
  undo step). `ANIMPC` now ends with x w of the SOURCE (4), SOUND (3) and list (3) chips. X-sheet:
  a clip layer whose source has sounds gets a read-only **SOUND row** under it, stored in
  `ANIM_XS_ROW` as **-slot** (`ANIM_XS_ROW` / `ANIM_XS_DEPTH` are `2 * MAX_LAYERS` long);
  `ANIM_XS_row_slot%` returns ABS (so menus / selection act on its layer); a press on it only
  makes the layer current and picks the frame (no drag). `ANIM_XS_cl_snd_row` draws a mark + flag
  at each generated clip's start, names after it ("A+B", "A+1", "A" as room allows), MUTED when
  the layer is not heard. ANIMXSL / ANIMXSR skip sound rows; dump `ANIMXSQ slot y heard ms...`,
  `CLIPQP pick`. Test `QA/tests/clip-cues-ui.sh`.
- **Bake keeps the sounds** (K10): `CLIP_bake` lists the layer's sounds (`CLIP_cue_events%`, heard
  or not, the way `CLIP_cues_gen` makes them) and, when there are any, asks (`DRAW_confirm%`; Enter =
  Yes, Esc = No) whether to keep them as ordinary soundtrack clips on `CLIP_free_track%` (the first
  track with no clips, else track 4 - clips on a track mix). Yes = the bake's CLIP record + an
  `ANIM_OPS_record` of the soundtrack in one history group (one Ctrl+Z); no room past
  `ANIM_SC_MAX` = the rest left out, said in the status. Test `QA/tests/clip-bake-sound.sh`.
- **Edit Clip Cels (phase 2 K10a, actions 2645-2647).** `CLIP_edit_open` puts the current
  clip's source on a new ordinary IMAGE layer, "Cels of <name>": cel k in frame k's cell at
  the clip's (px, py), kept inside the cell (`CLIP_edit_pos`). It refuses when the source has
  more cels than there are frames or a cel is bigger than a frame (`CLIP_edit_fits$`). The
  clip layers on that source are hidden while editing (their eyes are not undo steps) and
  shown again on Apply / Discard. `CLIP_edit_close TRUE` (Apply) reads each cell back into a
  NEW source (same name, bin and sounds), moves every clip on the old source to it and
  deletes the cels layer - one history group, so one Ctrl+Z brings the layer back and the
  clips' old cels. The old source stays (unused; Remove Unused takes it). Discard just
  deletes the layer (its own undo step). The open edits are a small table keyed by the
  layer's historyId (`CLIP_ED_*`, 16, oldest dropped), never cleared on Apply, so after an
  undo of the Apply the layer can be applied again; `CLIP_edit_find%` = the current layer's
  entry, else the newest whose layer is there. Dumps: `CLIPE slot src px py` (0 = none),
  `CLIPEX` (its pixels per frame, as CLIPX), `CLIPV slot:shown`. Test:
  `QA/tests/clip-edit-cels.sh`.

### Keyframe lanes (phase 3, PLANS/KEYFRAME-LANES.md)

- **Data (L3).** Per instance (not per source): `CLIP_LN_KEYS(k, L)` (8-byte keys, `CLIP_lk$` =
  MKI$ frame-from-In + MKS$ value + MKI$ ease) and `CLIP_LN_MOD(k, L)` (20 bytes, "" = none,
  `CLIP_mod_pack$` / `CLIP_mod_unpack`), lanes `CLIP_LANE_X .. PAN` (11), plus
  `CLIP_INST(k).tint` (not keyed). Maths in `TOOLS/CLIP-MATH.BM` (`CLIP_lane_keyed!`,
  `CLIP_ease!`, `CLIP_mod!`, unit test). `CLIP_lane_value!(k, L, f)` = keyed + modulator.
  `CLIP_state$` ends with `CLIP_lanes_blob$`, so every clip undo record carries the lanes.
  drCl v3 appends a lanes block per written instance. New / duplicate / document paths clear or
  copy them.
- **Rendering (L4).** `CLIP_has_lanes%` (a key or modulator on lanes 1-9) sends a frame's cel
  through `CLIP_draw_cel_xf` -> `XF_draw` (split out of `MVB_stamp_xf`, shared). X / Y are
  rounded **half up** (`INT(v + .5)`, as the Move Brush rounds; CLIPLV too), not `CINT`.
  Without lanes the old `_PUTIMAGE` path is unchanged.
- **Panel (L5).** Clip rows 10-12: LANE (`<` `>` = `CLIP_LANE_PICK`, not an undo step; the value
  box auto-keys), KEYS (KEY / DEL / ease chip), MOD (chip cycles OFF SINE TRI SQUARE SAW NOISE;
  AMOUNT PERIOD PHASE-or-SEED). Fields 20-31 in `CLIP_get&` / `CLIP_lane_set$`. Actions
  2648-2658. Dump `ANIMPLN` (rows, chips, pick).
- **Move tool (L6).** `CLIP_move_by` on a clip with X or Y keys keys the current frame
  (`rel >= 0`) instead of moving `px / py` - drag, nudge and the linked multi-layer move alike.
- **X-sheet (L7).** `ANIM_XS_RKIND` tells a clip layer's sub-rows apart (`ANIM_XS_ROW` = -slot
  for both SOUND and LANES). LANES row: a diamond per frame with a key (`CLIP_key_mark%`: 2 =
  the picked lane, filled); a drag (`XS_DRAG_LKEY`) moves every lane's key on that frame,
  `CLIP_keys_shift`, one undo step. Dump `ANIMXSK slot y f:mark ...`.
- **Lane rows (branch `xsheet-holds-lanes`, `TOOLS/ANIM-XLANE`, PLANS/XSHEET-HOLDS-LANES.md
  phase 2).** A clip layer's name gets a disclosure arrow (`XS_LANE_ARROW_W` px, taken in
  `ANIM_XS_label_room` before the name; a press there = `ANIM_XL_toggle`, a view setting kept
  in `ANIM_XL_OPEN` as MKL$(historyId), no undo, not saved). Open: `ANIM_XS_rows_build` gives
  an `XS_ROW_LANE` row per lane in use (`ANIM_XL_used%`: keys or a modulator; lane in
  `ANIM_XS_RLANE`) and an `XS_ROW_LANEADD` row **instead of** the LANES summary row.
  `ANIM_XL_row` plots: a faint dotted guide at the default, the keyed value per pixel column
  (`ANIM_XL_keyed_at!` = `CLIP_lane_keyed!` at a fractional frame, each frame's value at its
  span's middle - so the eases curve and HOLD steps), the modulated value per frame faint,
  diamonds at the keys (filled = the picked lane's key on the current frame), and the value
  now right-aligned in the name column. Range `ANIM_XL_range`: OPACITY / TINT 0..100, PAN
  -100..100, else keys + default (+ the modulator's swing) with a minimum span and a 12%
  margin; frozen during a drag (`ANIM_XL.lo / hi`). **Mouse:** `ANIM_XS_press%`'s sub-row branch
  hands lane / + LANE rows to `ANIM_XL_press` (pick the lane = `CLIP_LANE_PICK`; a key = start
  `XS_DRAG_LANEKEY`; a double-click = `ANIM_XL_add_key` / `ANIM_XL_type_value`, with the
  `ANIM_LOOP_TICK` fallback). `ANIM_XL_drag`: frame along, value = v0 + dy x range / plot
  height, Shift one axis, never onto another key, `CLIP_rebuild` live; `ANIM_XL_drop` = one
  `HISTORY_record_clip` step from `ANIM_XL_BEFORE` (`ANIM_XL_commit`). Right press
  `ANIM_XL_rpress%` (checked before `ANIM_XS.rSlot` on the release) opens `ANIM_LB.menuKind`
  6 (lane: values 31000-31031) / 7 (+ LANE: 31100 + lane) - **POPUP_MENU_VALUES is INTEGER**,
  keep menu values under 32768. Dumps `ANIMXSLO slot open arrowX y`, `ANIMXSLN slot lane y lo
  hi mod rel:value:ease ...`, `ANIMXSLA slot y`, `ANIMXLM x y w (value y)...`. QA:
  `clip-lane-rows.sh`.
- **Layer lanes on pixel layers and groups (phase 3, `TOOLS/LAYER-LANES`, `LL_`).** A table
  by layer historyId (`LL_ID`, `LL_KEYS(e, L)` / `LL_MOD(e, L)` in the clip encoding, rel =
  **frame - 1**, `LL_TINT`; lanes 1..`LL_LANES` = 12: X..PIVOT Y, 10 / 11 unused - no VOLUME /
  PAN - and 12 `CLIP_LANE_BLEND`). Defaults
  `LL_default!` (SCALE / OPACITY 100, PIVOT = the frame's middle). **Display copy:**
  `LL_build slot, onlyF` writes `LL_IMG(slot)` (same size as the layer's buffer, apron
  included): the layer's pixels, then each frame cell (`ANIM_cell_rect%`) through
  `LL_chain%` - the layer's own entry, then each enclosing group's, inner to outer - via
  `LL_xf` (a plain integer move = `_PUTIMAGE` offset; else `XF_draw`, the clip maths),
  clipped to the cell; identity frames are copied. `LL_tick%` (DRAW.BAS, after `CLIP_tick%`)
  rebuilds a display whose `LL_sig$` changed (`LL_GEN` - bumped by `LL_changed` on every lane
  edit / undo / load -, the image handle + apron, `CLIP_layout_sig$`, `HISTORY.current /
  count / nextSequence`, the parent chain) and, while a button is down on the current layer,
  just `ANIM.current`'s cell (a stroke shows as it goes; `contentDirty%` is no use - only the
  apron / opacity paths clear it). A rebuild invalidates `apronCacheValid%` /
  `opacityCacheVal%` (-1) and marks COMP dirty. **Swap-in points:** `RENDER_layers`'
  `layerRenderSource& = LL_src&(slot)` (not during a Move preview) and the trivial path's
  `CANVAS_CONTENT_SRC&`; `LAYERS_flatten&` takes `LL_flat_src&` (rebuilt first when stale) -
  so every export, ANIM-FS, the .draw's PNG picture, Fill's merged sample and AnimBrush
  pickup from the composite all see the lanes. A group gets no display (it has no pixels);
  its lanes reach each child through the chain. Clip layers are excluded (`LL_can%`): their
  lanes are the clip's. **X-sheet:** `ANIM-XLANE` works per slot through accessors
  (`ANIM_XL_keys$ / set_keys / mod$ / set_mod / in% / out% / dflt! / value! / state$ /
  nlanes% / word$ / apply`) - a clip goes to `CLIP_LN_*` (from In, `HISTORY_record_clip`),
  anything else to `LL_*` (from frame 1, `LL_record` = `HISTORY_KIND_LAYER_LANES` 23,
  `LL_state$` before / after, "" = no lanes). The arrow shows on every lane-capable row (dim
  with no lanes). Extra lane menu items: Tint Color = FG Color (31032), Modulator Amount... /
  Period... (31040 / 31041). Hover tips (`ANIM_XS_tip%`): the arrow 4600 + slot, a hold grip
  5000 + f, a lane key 6000 + L x 1000 + f. **Saved** in `drLL` (draw-fileformat.md).
  **Reset** `LL_new_document` from `AB_new_document` (every document path; also clears
  `ANIM_XL_OPEN`); `LL_prune` on load. Painting a laned layer paints its own (unmoved) pixels.
  Dumps `LLN entry historyId slot lane=rel:value:ease,...[~]` and `LLD slot f:x0,y0,x1,y1 ...`
  (what each cell of the display shows). QA: `layer-lanes.sh`, `group-lanes-export.sh`,
  `holds-and-lanes.sh`. Field guide: `docs/XSHEET-HOLDS-AND-LANES.md`.
- **Effect lanes (`CLIP_LANE_BLUR` 13 / `PIXELATE` 14 / `INVERT` 15 / `NOISE` 16, layer lanes
  only; `CLIP_LANE_LAST` = 18 bounds every lane id incl. a sub-lane's parent).** Baked by
  `LL_build`: per cell, per chain entry, `LL_xf` (only when `LL_still%` is false) then `LL_fx`
  (in place: `gj_lfx_pixelate` - block average with the alpha averaged too, `IMAGE_ADJ_blur_premul_rgba&`
  - spreads alpha, `gj_lfx_noise` - mono hash grain, seed `LL_noise_seed&` = frame (or the key's
  frame when it has `CLIP_KF_FROZEN` 128) + historyId, `gj_lfx_invert` - a mix; kernels in
  `native/lanefx.h`, unit `QA/unit/lanefx-unit.bas`). `LL_identity%` = `LL_still%` and
  `LL_fx_none%` (values from `LL_fx_vals`, clamped). Pixel layers and groups (`ANIM_XL_lane_ok%`),
  not clips. + LANE lists them after a divider; `ANIMPL_shows%` hides them on the LANES page until
  used. NOISE key menu `XL_V_KFROZEN` 31053. Lane-thumbnail Every Frame counts a grain change.
  Tooltip ids now `6000 + idx*400 + f MOD 400` (idx 1-18, FREQ 19-36, AMP 37-54 - keep under
  32768). QA: `anim-effect-lanes.sh`.
- **BLUR TYPE / BLUR ANGLE (`CLIP_LANE_BLURTYPE` = 17, `CLIP_LANE_BLURANG` = 18; `CLIP_LANE_LAST` /
  `LL_LANES` = 18, Rick 2026-11-17 "allow motion blur - and controls for blur amount and blur
  direction").** BLUR's properties: `LL_blur_props` gives the type (`CLIP_BLUR_*`: BOX 0, GAUSS 1,
  MOTION 2, ZOOM 3, SPIN 4, FOLLOW 5 - motion along the entry's X/Y delta from f-1 to f+1, no blur
  when still), the angle and the ZOOM/SPIN centre (pivot + the rounded X/Y move); `LL_fx` calls
  `IMAGE_ADJ_blur_typed_at&` (GUI/IMAGE-ADJ: BOX/GAUSS the premul box passes, the rest
  `native/imgfx.h gj_blur_dir` - premul bilinear taps, amount px; the Blur dialog uses it too).
  BLUR is now 0-64. BLUR TYPE is a **stepped** lane like BLEND - `ANIM_XL_stepped%`,
  `ANIM_XL_step_n%/step_name$/step_v%` (menu `XL_V_BTYPE` 31240+), `ANIM_XL_blend_tidy` holds both,
  `ANIM_XL_blend_parse%(L, t)`. Display order `ANIM_XL_order%` (1-13, 17, 18, 14-16) drives the
  X-sheet rows, the panel's LANES rows and + LANE. Older DRAWs skip lanes 17-18 (`LL_from_blob`).
  QA: `anim-blur-lanes.sh`.
- **BLEND lane (`CLIP_LANE_BLEND` = 12, layer lanes only).** Pixel layers only
  (`ANIM_XL_lane_ok%`: not a clip, not a group); values are `BLEND_*` ids, keys always HOLD
  (`ANIM_XL_blend_tidy` at every `ANIM_XL_commit`: integer, clamped, HOLD, no modulator). Not
  baked by `LL_build` (it is not a transform): the compositor asks `LL_blend_lane%(slot)` and
  then `LL_blend_composite target, img, src, slot, x1, y1, x2, y2` - the whole rect with the
  layer's own mode, then each frame cell whose `LL_blend_at%` differs is restored from a copy of
  the target and blended again (`LL_blend_put`: Normal = `_PUTIMAGE` of the opacity image, else
  `LAYER_blend_composite_region`; img 0 = the kernel does Normal too, applying the opacity).
  Hooked in `SCREEN.BM`'s region and full composite paths and `LAYERS_flatten&`;
  `BLEND_needs_composite%` counts a BLEND lane as a non-Normal layer (cache dropped by
  `LL_changed`). UI: the + LANE menu (31112), the BLEND row's key menu = the modes (`XL_V_BLEND`
  31200 + mode, checked = this frame's), short names on the row (`ANIM_XL_vtext$`), a typed name
  (`ANIM_XL_blend_parse%`). The Animation panel's LANES page lists only the lanes a layer can
  have (`ANIMPL_shows%` / `ANIMPL_n%` / `ANIMPL_lane%(row)`). The `.bas` exporter writes the
  layer's own mode only. QA: `anim-blend-lane.sh`.
- **Modulator on the curve + per key + envelope (round 2).** The lane row's line is the
  effective value - `ANIM_XL_keyed_at!` + `CLIP_mod_lane!` at fractional frames (`CLIP_mod_at!`
  = `CLIP_mod!` with a SINGLE rel; whole frames identical) - over the bare key curve in
  `cFaint`; `ANIM_XL_mod_icon` (the wave itself, 8x4) right of each key the modulator starts
  from; `ANIM_XL_curve_dot` at envelope phase ends. **Per-key flags** ride in the key's ease
  field above the low 4 bits (`CLIP_lk_e%` masks; `CLIP_lk_fl%` / `CLIP_lk_raw%`; write eases
  with `CLIP_lks_ease$`, flags with `CLIP_lks_flags$`; `CLIP_lks_put$` on an existing key keeps
  the raw field; copy / move keep raw). `CLIP_KF_MODOFF` 16, `ONESHOT` 32, `RETRIG` 64 - for
  the span to the next key. **Envelope** = bytes 21-28 of the modulator pack
  (`CLIP_mod_env` / `CLIP_mod_with_env$`; wave edits go through `CLIP_mod_repack$` so they keep
  it). The maths is `CLIP_mod_span!` + `CLIP_env!` in CLIP-MATH (unit tested in
  `QA/unit/clip-unit.bas`): before the first key only a plain modulator runs (legacy); one-shot
  = one period from the key (wave from the key), release ends at the next key / the one-shot's
  end, the envelope restarts at each key it runs from. `LL_value!` / `CLIP_lane_value!` call
  `CLIP_mod_lane!`. Menu values 31042 (envelope dialog, `ANIM_XL_adsr_parse%`), 31050-31052
  (key flags). Dumps: `LLN` prints the raw ease field; `LLV slot lane a,d,s,r|- v,v,...` (a
  modulated layer lane's value per frame).
- **Modulator sub-lanes (round 2).** FREQUENCY (the period, frames per cycle, 1..999) and
  AMPLITUDE (the amount) keyed over time, stored INSIDE the modulator pack from byte 29
  (`CLIP_mod_sub$(m, which)` / `CLIP_mod_with_sub$`; `CLIP_mod_repack$` keeps the tail), so they
  ride every path a modulator does (save, undo, copy). Virtual lane ids `L + CLIP_SUB_FREQ` (100)
  / `L + CLIP_SUB_AMP` (200) through the `ANIM_XL_*` accessors (keys$ / set_keys / dflt! /
  value! / lane_ok% / colour); `ANIM_XL_sub_of%`, `ANIM_XL_pick` (a sub-lane picks its parent -
  `CLIP_LANE_PICK` is 1..`CLIP_LANES` only, so every pick reader clamps). Maths:
  `CLIP_mod_span2!` - the phase integrates the period (`CLIP_cycles#` sums whole frames with
  `CLIP_per_at!`, fast path with no keys) so a changing period never jumps; amount =
  `CLIP_lane_keyed_at!(akeys, rel, amount)`. `CLIP_mod_lane!` takes span2 when the pack is
  longer than 28. X-sheet rows at depth d+2 after their lane; menu 31043 / 31044 (a key at the
  right-clicked frame at the modulator's own period / amount); a sub-lane row's menu is only
  Remove Lane. Tooltip ids re-encoded (`12*(L\100)+(L MOD 100)`) to stay in an INTEGER.
  `CLIP_keys_shift` (dragging a clip's key column) moves the sub-lane keys on that frame too.
- **Sound (L8).** `CLIP_cues_gen` gives each generated clip `ANIM_SC_GVOL` / `ANIM_SC_GPAN` (the
  lanes at the frame it starts); `ANIM_SND_mix` applies them (balance pan); the VOLUME / PAN
  lanes are in `CLIP_cues_sig$` and the sync signature. The BAS export uses the mix. Dump
  `ANIMSCGV peakL peakR vol pan ...` (the last mix's peaks, %).
- **Move Brush > Apply as Clip (L9, action 2594).** `MVB_apply_clip`: the range must be a run
  of frames; a plain brush becomes a one-cel source (`CLIP_PLACE_SRC`); `CLIP_place_core%` calls
  `MVB_clip_lanes` (`CLIP_PLACE_MVB`) **before** the layer-add snapshot so redo keeps the lanes.
  Straight path = two X / Y keys with the move's ease (MVB ease 1-3 = CLIP ease 1-3); drawn = a
  key per frame; SIZE / OPACITY / TINT (toward FG = the clip's tint) / TURN Z = two keys. Z and
  TURN X / Y have no lane (left out, said in the status). AnimPaint (live) is refused.
- Tests: `clip-lanes.sh`, `clip-lanes-mod.sh`, `clip-lanes-canvas.sh`, `clip-lanes-xsheet.sh`,
  `clip-lanes-sound.sh`, `clip-lanes-mvb.sh`.

### Arm / record, transform widget, LANES page (branch `xsheet-holds-lanes`, 2026-11-16)

Field guide Parts 3-4 (`docs/XSHEET-HOLDS-AND-LANES.md`); checklist `.claude/TASKS-ARM-1116.md`.

- **Arm state** (`TOOLS/ANIM-XLANE`): `ANIM_XL_ARM_IDS` holds historyIds (session only, not
  saved; cleared in `LL_new_document`). `ANIM_XL_armed% / _keyed% / _arm_toggle /
  _disarm_all`, `ANIM_XL_dot_state%` (1 ring, 2 purple keyed, 3 red armed), `ANIM_XL_dot`
  (anti-aliased). Actions **2670** arm (checkbox), **2671** disarm all, **2672** Animation
  Settings... (`SETTINGS_open_at SETTINGS_TAB_ANIMATION`). Dots: X-sheet row after the lock
  (`XS_ICONS_W` 34, `XS_REC_X`), Layers panel left of the opacity bar (animations only).
- **Record API**: `ANIM_XL_rec_slot%(slot)` (armed + current frame in In..Out, else 0) ·
  `ANIM_XL_rec_begin slot` (snapshot `ANIM_XL_state$`; exits only if `REC_ON = slot` - an
  empty before-state is a real state, the first key needs its undo) · `ANIM_XL_rec_set slot,
  L, v` (key at the current frame with the ease of the key before; sets the live mask; no
  undo) · `ANIM_XL_rec_end label` (one `ANIM_XL_commit`) · `ANIM_XL_rec_value` (all three).
  `ANIM_XL_rec_tick` (DRAW.BAS, before `LL_tick%`) ends a mouse-held recording on release and
  clears expired live dots (`ANIM_LB_changed`, 1.5 s) and runs `ANIM_XW_tick`.
- **Tools that record**: Move drag / nudge (`ANIM_XL_move_*`), Transform commit (Scale /
  Rotate quad -> X / Y / SCALE / ROTATE, overlay cancelled), Flip H / V (actions 315 / 316
  branch before `CURRENT_LAYER% > 0`: a negated SCALE key, not with a selection / multi-select),
  opacity (`ANIM_XL_user_opacity slot, v`: armed -> OPACITY key v x 100 / 255, else
  `LAYERS_set_opacity`; controls read `ANIM_XL_shown_opacity%`). Pixels never change.
- **Live feedback**: `ANIM_XL_LIVE_SLOT / _MASK / _T`; `ANIM_XL_live%(slot, L)`; X-sheet lane
  rows draw a purple dot (`ANIM_XL_LIVE_DRAWN` counts them for the dump `XLREC ... d:N`).
- **Curves / glyphs / colours**: `ANIM_XL_yf!` + `ANIM_XL_aa_curve x0, ys(), n, c` (one band per
  column, `CFG.ANIM_LANE_THICKNESS` px (1-4, default 2), with coverage alpha); `ANIM_XL_key_glyph cx, cy, r, ease, mode, cEdge,
  cFill` (diamond / `[>` / `<]` / circle / square; mode 1 solid, 0 outline);
  `ANIM_XL_frame_ease%` for the clip LANES summary row. Lane colours `ANIM_XL_lane_colour~&(L)`
  from `CFG.ANIM_LANE_COLORS` (RRGGBB list, parsed once into `ANIM_XL_LCLR`, re-read when the
  string changes or `ANIM_XL_lane_colours_reset`; past the list's end = `ANIM_LANE_COLORS_DEFAULT`
  in CFG/CONFIG.BI, `0` = THEME.CP_text) - `ANIM_XL_colours_get~& / _put$` work on any list
  (Settings edits its shadow copy). Unpicked lanes ~65 % alpha.
- **Lanes are keyed by `historyId`** (`LL_ID`), so two layers sharing one share lanes. Ids come only
  from `LAYERS_alloc_history_id&`, which calls `LAYERS_history_ids_sync` (next id past every live
  layer's and every `LL_ID`); loaders end with `LAYERS_history_ids_repair` (dedupes - a group gives
  its id up to a drawing - then syncs). Shipped bug 2026-11-16: the Aseprite / PSD importers set
  the next id to LAYER_COUNT + 1 after handing ids out, a .draw built from one saved that, and a new
  group took the ball's id (SAMPLES/XSHEET/bounce.draw). QA: `group-lane-ids.sh`.
- **X-sheet contrast**: every X-sheet line / guide / faint mark goes through `ANIM_XS_ink~&(c, alpha)`
  (TOOLS/ANIM-XS): `CFG.XSHEET_CONTRAST` -80..100 (saved), up = alpha toward 255 and greys (RGB
  spread < 40) lerped toward THEME.CP_text_bright, down = alpha scaled down, 0 = the exact old
  colours. `Ctrl+Alt+Shift+wheel` in `ANIM_XS_wheel%` (before the Ctrl zoom branch; a fallback in
  MOUSE_handle_wheel), middle-click reset in ANIM_LB's mouse + MOUSE.BM's overlay-fade reset. Draw
  new X-sheet greys through `ANIM_XS_ink~&`, not `(c AND &H00FFFFFF~&) OR &HNN000000~&` - but not
  masks / veils (the CP_bg cell veil stays raw). QA: `xsheet-contrast.sh`.
- **Transform widget** (`TOOLS/ANIM-XWIDGET`, `ANIM_XW_`): drawn by `ANIM_LB` on the current
  pane (`ANIM_XW_render dx, dy, dw, pane rect`; `ANIM_XW.shown`), mouse first in `ANIM_LB_mouse`
  (`ANIM_XW_mouse%`). Box = clip cel / pixel layer's drawing bbox (cached by `bbKey`) / group
  cell, mapped like the lanes (q = round(X) + pv + R·S·(p − pv)). Handles `XW_H_*` 1-10, bar
  parts `XW_R_*` (OPACITY slider + value, TINT chip, TINT slider + value). Drag = one undo via
  the record API; tint follow = `linkSlot / linkFG / linkBefore`, one undo per release.
  `ANIM_XW.alpha` (-1 = resolve to `ANIM_XW_alpha_dflt%` = `CFG.ANIM_WIDGET_OPACITY` %);
  `ANIM_XW_over% / _fade` from MOUSE.BM's Ctrl+Alt+Shift wheel / middle-click. Dumps `XWG shown
  slot drag hover alpha + handles x y`, `XWB link + parts x y w h`, `XFQ` (transform quad).
- **LANES page** (`GUI/ANIM-PANEL-LANES`, `ANIMPL_`): `ANIMPL_PAGE` (session) toggled by the
  status-row chip (`ANIMPL_chip_on%`: an animation of 2+ frames and `ANIM_XL_can%`).
  `ANIMPL_on%` takes the panel body before the clip page; hooks in `ANIMP_render` (status,
  chip, body, info), `ANIMP_mouse_input` (`ANIMPL_mouse%` right after the title drag - it
  owns its held value box and swallows clicks over the page), `ANIMP_wheel%`. Rows
  `ANIMPL_row_y%(r)` (0 nav, 1..n lanes, n+1 EASE, n+2 MOD). Key toggle / ease / mod reuse the
  lane menu (`ANIM_XL.mSlot / mL / mRel` + `ANIM_XL_menu_pick XL_V_*`). Dump `ANIMPLP on
  chipX chipY chipW chipH navY keyX valX valW chipW easeY modY modChipX amtX perX L:y:value:ease`
  (ease -1 = no key here) - **not** `ANIMPLN`, which is the clip page's.
- **Settings > Animation** (`SETTINGS_TAB_ANIMATION` = 9, `SETTINGS_render_animation`):
  `XSHEET_FIT_ALL`, `ANIM_WIDGET_OPACITY` (10..100), `ANIM_LANE_COLORS`; Apply resets the widget
  alpha when the default changed and the colour cache. QA line `SETANIM fitAll opacity colours`
  in `<dump>.settings` while the tab is open.
- **QA**: `rec-dots`, `rec-tools`, `rec-live`, `lanes-smooth`, `key-glyphs`, `xform-widget`,
  `xform-widget-bar`, `anim-panel-lanes`, `anim-settings-tab`, `lanes-flip`,
  `anim-xsheet-zoom-fits`, `anim-lightbox-checks`.

## Gotchas met here

- Reserved words as names: `on`, `off`, `key` (gotcha 20).
- In a unit test, `STR$(f%(x)) + STR$(global)` may read the global before the call (C++
  argument order). Call into a variable first.
- `STR$` of a negative number has no leading space: `"X" + STR$(-1)` is `"X-1"`. Dump lines
  build fields with `" " + _TRIM$(STR$(v))` (or `DOCK_n$`).
- The lightbox strip shows only some frames: `cl_strip 6` clicked past it (onto the panel's
  ONCE chip). Reach far frames with `Num 1` / `Num 5` / `Num 9`.
- A harness script error (`set -u`) still reports PASS. Count the checks after a change to
  a test's dump parsing (e.g. a new field caught by the last `read` variable).

### Key selection + keys clipboard (TOOLS/ANIM-XLANE, 2026-11-16)

- `ANIM_XL_SEL_ON / _F1 / _F2 / _ROWS`: one rect - absolute frames F1..F2 on the lane rows in `_ROWS`
  (6-byte entries `MKL$(historyId) + MKI$(lane)`, display order), so opening / closing lanes keeps it.
  Drawn by `ANIM_XL_sel_row_shade` (under each row's curve) + `ANIM_XL_sel_outline`; keys inside filled.
  Reset in `LL_new_document` (every document path).
- Drags: `XS_DRAG_LSEL` (9; a press on EMPTY lane space - a key press is still the single-key drag) and
  `XS_DRAG_LSMOVE` (10; a press inside the rect: `ANIM_XL_keys_moved$` per row from the snapshot, clamped,
  Alt read live = copy). Under Xvfb a press made with Alt already held never reaches DRAW - tests press,
  then hold Alt during the drag. Alt+press inside the rect is exempt from the chrome screen eyedropper.
- Multi-layer edits: `ANIM_XL_edit_reset` / `ANIM_XL_edit_touch slot` (each layer's `ANIM_XL_state$`
  once) then `ANIM_XL_sel_commit label` = `HISTORY_begin_group` + `ANIM_XL_commit` per changed layer.
- Clipboard `ANIM_XL_CB_*` (rows: lane, source historyId, keys from the rect's first frame;
  `ANIM_XL_keys_span$` bakes a key at each end). Keys go through `ANIM_XL_key%` in
  `INPUT_dispatch_frame` before the bindings (only with a rect, or Ctrl+V while `ANIM_XL_CB_LAST` -
  CASE 303 / 304 pixel copy / cut clear it). Actions 2673-2676 (`ANIM_ACT_KEYS_*`).
- Pointer: `ANIM_XL_wants_cross%` 1 = `CURSOR_MARQUEE_RECT`, 2 = `CURSOR_MOVE` (it returns 1, not TRUE:
  POINTER_build matches `CASE 1`).
- QA dump: `XLSEL on f1 f2 keys slot:lane...`, `XLCB rows frames newest lane=f:v,...`. Tests
  `lane-key-select.sh`, `lane-key-clipboard.sh`.

### TEXTMODE layers and frames (TOOLS/ANIM-TM `ANTM_`, 2026-12-27)

- A TEXTMODE layer has frames when `ANTM_on%(slot)`: its start is 0, 0 and frame size, gutter and margin
  are whole cells of it. Its grid covers the whole sheet (`ANTM_cover`); a frame is a box of cells
  (`ANTM_box%`, `ANTM_rect%`). Without frames every call falls back to the whole grid.
- ANIM-OPS calls in beside its pixel work: `ANTM_move_cells`, `ANTM_keep` / `ANTM_put_back` (frame size),
  `ANTM_copy` / `ANTM_paste`, `ANTM_drawn%`, `ANTM_snapshot$` (trailer `TMX1`, before the vector layers'
  `VEX1`: both are read from the end). A new frame op must carry the cells too. A TEXTMODE edit is
  committed before the op and opened again after it, the cursor in the new frame.
- In TOOLS/TEXTMODE-EDIT use `ANTM_dims` for the page's size, `ANTM_cursor` for cursor keys and
  `ANTM_row_shift` for INSERT / Delete, never `TM().cols` / `.rows` as "the page". Nothing may size the
  canvas from a grid while `ANIM.active` (`TM_fit_canvas` did: frame 2 left the sheet).
- CANVAS / FONT / 9PX with frames = `ANTM_apply_grid`: every frame's size, one undo step.
- `ANTM_ask%`: a text file from a page with frames (`ANTM_ONLY` = the frame written, 0 = all side by side).
- QA `anim-textmode-frames.sh`, `anim-textmode-layer-order.sh`.
