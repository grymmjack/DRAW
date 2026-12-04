# Drag-and-drop dispatch (`INPUT/DROP.BM`)

Target-aware OS file-drop handling. Full design + code anchors:
`PLANS/DRAG-DROP-PLAN.md`.

## Entry point
`_ACCEPTFILEDROP` armed at `DRAW.BAS:258`. The main loop reads `_DROPPEDFILE$(1)` +
`_FINISHDROP` and calls `DROP_handle_dropped_file(dropFile$)` (`DRAW.BAS:443` area). Only
file #1 is consumed — a multi-file OS drop discards the rest.

## The no-coordinates constraint
QB64-PE's file-drop exposes **only the file list — no drop x/y**. `DROP_handle_dropped_file`
reads `MOUSE.RAW_X%/RAW_Y%` at the drop frame (the cursor sits at the drop point) and
hit-tests with `REGION_hit_test%` (`INPUT/INPUT.BM:736`). `MOUSE.RAW_X/Y` and region bounds
are both in **logical (pre-display-scale) pixels**, so they compare directly. If a platform
ever reports a stale cursor position at drop time, target routing would be wrong — verify per
OS. Shift state comes from `MODIFIERS.shift%`.

## Settings: a RESULT per TARGET (2026-12-03)
Settings > General > **Drag + Drop** (`SETTINGS_drag_drop_rows`, dropdown ids 70-73) and
`[DRAG_DROP]` in DRAW.cfg: `CFG.DROP_CANVAS` / `DROP_LAYER` / `DROP_MENUBAR` hold a `DROP_RES_*`
(`CURRENT_WINDOW` 0, `NEW_WINDOW` 1, `NEW_LAYER` 2, `FLOAT` 3 - the canvas dropdown's order;
the layer dropdown shows 2-3 as index 0-1), `CFG.DROP_BINS` a `DROP_BIN_*` (`APPEND` 0,
`DROPPED_BIN` 1). Consts in CFG/CONFIG.BI; parse / write `CONFIG_drop_res%` / `CONFIG_drop_res_name$`
(a value outside the target's choices gives its default). Defaults: canvas FLOAT, layers
NEW_LAYER, bins APPEND, menu bar NEW_WINDOW. `DROP_result_for%(region)` maps a region to its
result (-1 = none: Drawer, other regions).

## Routing (`DROP_handle_dropped_file` → `DROP_handle_image`)
1. A sound file (`ANIM_SND_is_sound%`) → `ANIM_SND_drop_file` (X-sheet SOUND rows) - any target.
2. `.drawlayer` → `LAYERXFER_deserialize%` (a new layer) - any target, the menu bar included.
3. Result `CURRENT_WINDOW` → `DROP_open_current_window` (Recent Files' unsaved prompt on
   `CANVAS_DIRTY%`, then File > Open routing: ASE / PSD / ANSI / `DRW_load`; document file,
   recent, last dir, `CANVAS_DIRTY% = FALSE`). Result `NEW_WINDOW` → `DROP_open_new_window`
   (`INSTANCE_launch_new_with_file`, auto-isolated).
4. `REGION_DRAWER`: a file with frames → `AB_drop_on_bin%` (an AnimBrush; its bin from
   `DROP_bin_slot%`). FALSE → on.
5. `REGION_CANVAS` (result NEW_LAYER / FLOAT only - open results left at 3): an animated GIF /
   APNG while the document has 2+ frames → `CLIP_drop_file%` (a clip layer). Test `clip-drop.sh`.
6. A project (`DROP_is_project%`: `.draw`, Aseprite, ILBM / PBM, ANSI) → `DROP_open_current_window`:
   a project is a document, never a layer or a float. (PSD is not one: stb flattens it.)
7. A picture → `DROP_handle_image`:
   - `REGION_DRAWER` → `DROP_bin_slot%`: APPEND = the hovered bin if empty, else
     `DRAWER_first_free_slot%`; DROPPED_BIN = the hovered bin even when full (replaced; not
     over a bin → as APPEND). 0 (all full) → `DRAWER_new_page_with_brush` (auto-saves a dirty set to
     `USER/DRAWER-SETS/autosave-brush-NN.dset`, clears to a blank page, imports to slot 1).
   - result FLOAT → `DROP_float_on_current_layer` (any size): `CLIPBOARD_float_image` - the
     paste pipeline's float (marquee + Move tool, `MOVE.IS_PASTE`, clone mode) fed the dropped
     picture WITHOUT touching the clipboard. Enter commits (one undo step), Esc cancels.
   - result NEW_LAYER, fits → `DROP_place_on_new_layer` (suppress the empty auto layer-add,
     verbatim `_DONTBLEND` stamp, one `HISTORY_record_layer_add`); larger → the importer
     (`IMAGE_IMPORT_load_file%`, which commits onto a new layer too).
   - any other region → interactive `IMAGE_IMPORT_load_file%`.
   The old destructive canvas stamp (`DROP_place_on_current_layer`) is gone - FLOAT replaced it.

## Placement
Fits + no Shift → top-left `(0,0)`. Shift → centred (`ANIM_CV_place`: the canvas, in the
lightbox the current frame). Canvas coords are mapped to the (possibly apron-promoted) layer
buffer via `LAYERS_canvas_to_buf_x%/y%` (gotcha #14). "Larger than canvas" =
wider / taller than `ANIM_CV_rect%`.

## `CANVAS_DIRTY%` after a drop
`DROP_tick` forces a repaint with `SCENE_DIRTY%` / `GUI_NEEDS_REDRAW%` only. `CANVAS_DIRTY%` is
also "unsaved changes" (every open prompt reads it), so each route that changes the document
sets it (new layer, `.drawlayer`, float, clip, sound) and an open / a brush bin leaves it. It used
to be set after every drop, so an open-here drop after any drop asked to save (2026-12-03).

## Gotchas that bit / to respect
- Undo: the float commits through the Move tool like a paste; new-layer place mirrors `LAYERXFER_add_layer%` (record the layer-add
  AFTER content so redo restores pixels). Guard with `IF NOT HISTORY_saved_this_frame%`.
- The non-dialog `.dset` writer is `DRAWER_save_set_to_file` (extracted from
  `DRAWER_export_set_dialog`). Never clear a brush page without saving a dirty set first.
- Sound cues: `SND_DRAG_DROP` on canvas/brush drops, `SND_NEW_LAYER` on a new-layer place.
- QA stand-in drop: with `DOCK_DUMP` set (tests only), `DROP_qa_poll` reads a path from
  `<DOCK_DUMP>.drop` and queues it through `DROP_queue_dropped_file` at the pointer, like an OS drop.
- QA: OS drops can't be synthesized headlessly — `QA/tests/drag-drop-settings.sh` drives every
  result of every target through the `.drop` stand-in (dump lines MOVE / MARQ / HIST / CANVAS /
  LAYER / DRAWERB / MBAR bar geometry; NEW_WINDOW checked with `pgrep` on the file path, then
  killed). `drag-drop-targets.sh` is a smoke + source-route guard. Real OS drops (cursor sync
  at drop time) stay a manual per-OS fleet check.
