# DRAW: the long version of the gotchas, and where things are

CLAUDE.md has the architecture, the naming rules, the main loop, "Adding a new tool" and every critical gotcha in short. This file has what does not fit there: details, examples and reasons, then a table of files whose role is not plain from their name. The section numbers are this file's own; the gaps are gotchas that CLAUDE.md says in full.

---

## Gotchas in detail

### 1. NEVER Use `_DEST _CONSOLE`

**Never** use `_DEST _CONSOLE` + `PRINT` for debug output — corrupts the active drawing destination mid-frame, causing rendering glitches, undo corruption, and silent data loss. **Always use `_LOGINFO`, `_LOGWARN`, `_LOGERROR`** instead.

**The `ON ERROR` handler is where this bites hardest.** QB64-PE sets its internal
`error_handling` flag the moment it jumps to the handler label and clears it **only**
on `RESUME` (libqb `error_handle.cpp`). For the entire body of the handler,
trapping is OFF — so any statement in there that raises produces the modal
"Unhandled Error" dialog, which is exactly what the trap exists to prevent, and a
permanent hang under xvfb / the QA harness / CI.

`FatalError` in `DRAW.BAS` therefore does **no I/O at all** — it stashes the error
via `CRASH_stash_error`, checks two abort conditions, and `RESUME NEXT`s. Everything
fallible (console note, report file, `mkdir`, `SHELL`, message box) runs from
`CRASH_flush_pending`, called from the main loop with trapping re-armed, so a failure
there is just another trapped error. The handler also must not touch `_DEST` — an
earlier version set `_DEST _CONSOLE` and never restored it, so every frame after the
first trapped error drew into the console (CLAUDE.md gotcha 3).

**Rule: an error handler may only do work that cannot itself raise.** Defer the rest.

### 6. Zoom levels

`SCRN.zoomMin!` is **0.01**, `SCRN.zoomMax!` 32. Below
25% the steps are a fixed list — 20, 15, 10, 7.5, 5, 3, 2, 1% — from
`ZOOM_small_level!` / `ZOOM_small_out!` / `ZOOM_small_in!` / `ZOOM_small_fit!` in
`TOOLS/ZOOM.BM`. Every zoom path (Ctrl+/-, actions 406/407 → `ZOOM_in` / `ZOOM_out`,
the wheel's `WHEEL_zoom_at_cursor`, zoom-to-fit, zoom-to-region) uses them; never
hard-code `0.25` as the floor or step down with `zoom - 0.25` past it.
`ZOOM_small_out!` refuses a level that would draw the canvas's long side under 100
screen px, so small canvases keep the old 25% floor. `INT(zoom) - 1` above 100% must
clamp to 1.0 (a 1.5x zoom otherwise fell to the floor).

The view may be stretched in one direction (TRUE PIXEL SHAPE), so a canvas <-> screen sum also carries `PXV_X!` / `PXV_Y!`: `draw-rendering.md`.

### 10. Dialog Cleanup

After native dialogs, call `MOUSE_cleanup_after_dialog` (drains buffer, forces buttons up, sets `SUPPRESS_FRAMES% = 2`, clears keyboard buffer). File dialogs should use `MOUSE.DEFERRED_ACTION%` to defer execution to `MOUSE_input_handler_loop`.

### 14. `SCENE_CHANGED%` vs `FRAME_IDLE%` for Animations

- Set `FRAME_IDLE% = FALSE` — keeps render loop active
- Do NOT set `SCENE_CHANGED% = TRUE` — forces full compositing

### 15. AI state in the reset lists

Both document paths (CLAUDE.md gotcha 15) also cancel an AI job in flight (`IF AI_JOB_is_running% THEN AI_JOB_cancel`) and clear the whole `AI_LAYER_DATA` pool. Skipping either leaves a generation writing into a document that no longer exists, or leaks old prompts onto layer indices the new document reuses.

### 16. Grid Drawing Must Be Triggered

Changing grid settings requires calling `GRID_draw` to re-render into `GRID.imgHandle&`. Also set `SCENE_DIRTY% = TRUE` and `FRAME_IDLE% = FALSE`.

### 18. Panel Visibility — Default-Hidden Must Set ManuallyHidden

When adding a new hideable panel that **defaults to hidden**, you MUST set `ManuallyHidden% = TRUE` alongside `show% = FALSE`. The auto-hide restore logic in `MOUSE_handle_ui_autohide_restore` checks `NOT show% AND NOT ManuallyHidden%` and restores the panel to visible — so a panel initialized with `show%=FALSE` + `ManuallyHidden%=FALSE` becomes visible on the first frame.

Follow the `PREVIEW_init` pattern:

```qb64
SCRN.showMyPanel% = FALSE
SCRN.myPanelManuallyHidden% = TRUE
IF CFG.MY_PANEL_VISIBLE% THEN
    SCRN.showMyPanel% = TRUE
    SCRN.myPanelManuallyHidden% = FALSE
END IF
```

### 19. Organizer Icon Filenames Must Match Code

Icon PNGs are loaded by filename from the theme directory. Mismatches cause silent failures (e.g., `grid-snap-center-off.png` vs `grid-snap-off-center.png`).

### 20. `_KEYHIT` Is Unreliable for Ctrl+ Combos on Linux/SDL2

**NEVER use `_KEYHIT` character codes for hotkeys involving Ctrl or Alt.** Always use `_KEYDOWN(physicalKeyCode)` with a `STATIC pressed%` guard. Put Ctrl+Alt hotkeys in `KEYBOARD.BM`, never in `DRAW.BAS`.

```qb64
STATIC myActionPressed AS INTEGER
IF MODIFIERS.ctrl% AND MODIFIERS.alt% AND _KEYDOWN(physicalCode&) THEN
    IF NOT myActionPressed% THEN
        CMD_execute_action ACTION_ID
        FRAME_IDLE% = FALSE
        myActionPressed% = TRUE
    END IF
ELSEIF NOT _KEYDOWN(physicalCode&) THEN
    myActionPressed% = FALSE
END IF
```

Key physical codes: `KEY_PGUP& = 18688`, `KEY_PGDN& = 20736`, `.` = 46, `,` = 44, `/` = 47, `R/r` = 82/114

### 23. Apron Coordinate System

When a layer is **promoted** (`apronW% > 0`), its `imgHandle&` is larger than the canvas. The buffer is sized `(canvasW + 2*apronW) × (canvasH + 2*apronH)`. Canvas-coordinate `(cx, cy)` maps to buffer-coordinate `(cx + apronW, cy + apronH)`. Never write raw canvas coords directly into a promoted layer's buffer — always add the apron offset.

- DRW **save** culls apron pixels back to canvas-size automatically — promoted layers do not bloat the file.
- DRW **load** always demotes layers to compact (canvas-size) buffers.
- Crop, canvas resize, and TRANSFORM all auto-demote layers before operating.
- `CFG.APRON_ENABLED%` / `CFG.APRON_SIZE_RATIO!` control the feature; toggle in Settings → General.
- **Selections stay promoted.** A Move / paste / transform promotes the layer, and the selection tools (`MOUSE_tool_allowed_in_apron%`) never demote it — so every action that *uses* a selection meets a promoted buffer. Selection state (`MARQUEE.BOX`, `WAND_MIN/MAX`, the canvas-sized `SELECTION_MASK`) is in **canvas** coords: read the mask at canvas coords, add the apron only when touching the layer buffer. Helper: `SELECTION_layer_apron img&, aw%, ah%` (TOOLS/SELECTION.BM) — returns 0,0 unless `img&` IS the current layer's buffer, so the same code is safe for masks and scratch images. A shared rasteriser must offset only when its target is the layer (`POLY_FILL_scanline` once offset into the selection mask: selections came out shifted down-right). Merged composites crop each layer's canvas region out of its buffer — never `_PUTIMAGE , layer, canvasSized` (stretches). Tests: `QA/tests/apron-select-after-move.sh`, `apron-selection-ops.sh`, `apron-multilayer-ops.sh`. Still raw (narrow reach): the in-place flip/scale/rotate selection branches in `GUI/COMMAND.BM` 315-320, reached only by TEXT layers (others auto-float into MOVE).

### 24. `AND` / `OR` do not short-circuit

```qb64
IF idx >= 1 AND arr(idx).field THEN        ' WRONG: arr(idx) is subscripted even when idx = 0
IF idx >= 1 _ANDALSO arr(idx).field THEN   ' RIGHT
```

Accesses inside the `THEN` body are safe; only the condition matters. The audit command is in CLAUDE.md, gotcha 18.

### 27. A Group Layer's `imgHandle&` Is a 1x1 Placeholder

`LAYERS_new_group%` allocates `_NEWIMAGE(1, 1, 32)`. The handle exists only so
the slot reads as in-use — every "is this slot free?" test in the codebase is
`LAYERS(i).imgHandle& = 0`, so a group needs a non-zero handle to be seen at
all.

The consequence is that painting on a group **appears to work and silently goes
nowhere**: the draw lands in a 1x1 buffer that is never composited. There is no
error and no log line. This looked like a broken brush more than once before it
was tracked down.

Anything that writes pixels must therefore check the type first:

```qb64
IF LAYERS(CURRENT_LAYER%).layerType% = LAYER_TYPE_GROUP THEN ...
```

`MOUSE_dispatch_tool_hold` has the canonical guard (alongside the sibling
guards for text layers and symbol children), which either warns or — with
`CFG.GROUP_DRAW_AUTO_LAYER%` — calls `LAYERS_new_in_group%` and lets the same
stroke land on a real layer.

Related: several group *commands* also silently no-op on the wrong selection.
`CASE 722` (Ungroup), `723` (Merge Group) and `724` (Toggle Collapse) all
require `CURRENT_LAYER%` to BE the group and have no else branch. `725` (Select
All in Group) is the odd one out — it also accepts a child via
`parentGroupIdx%`.

### 28. Reference Layers by Stable `historyId&`, Never a Raw Slot, Across Time (BUG-20)

A LAYERS() **slot index is not a durable identity** — `LAYERS_new%` reuses freed
slots, so a slot number captured now can point at a *different* layer later. Any
cross-layer reference that **outlives the moment it was taken** — frozen into a
HISTORY undo record, or held in a long-lived global across an async job — must store
the target's stable **`historyId&`** and resolve it back to a slot on use with
`HISTORY_find_layer_slot_by_id%`. This is the idiom `symbolParentId` and every
record's `primaryLayerId&` already use.

This shipped as **BUG-20**: history stored group membership (`parentGroupIdx`) as a
raw slot, so an undo after unrelated slot churn reattached the layer to whatever now
occupied that slot. And in the AI async paths (`AI_JOB.layerIdx` / `AI_BATCH.groupIdx`),
a raw slot guarded only by a range check let a job finishing after the target was
deleted write onto the recycled slot's new tenant. Fixed by storing
`oldParentGroupId&`/`newParentGroupId&` / `AI_JOB.layerId&` / `AI_BATCH.groupId&`
and resolving on use (`HISTORY_parent_slot_to_id&` / `HISTORY_parent_id_to_slot%`).

The **live, in-session** `parentGroupIdx` stays a slot index (hot path, kept
consistent) — only **persisted / time-crossing** references convert to id. `DRW.BM`
was already safe (remaps via `slotToSeq%`). Full detail in `draw-undo.md`.

### 29. Define Multi-Dimensional Open-Array-Param Routines AFTER a Call Site (compile speed)

A `SUB`/`FUNCTION` whose parameter is an **open multi-dimensional array**
(`matrix() AS INTEGER` indexed `matrix(x, y)`, `labelArr()` indexed `labelArr(sx, sy)`)
has a dimension count the transpiler can only learn from a **call site** — the
definition alone doesn't say whether `arr()` is 1D, 2D or 3D. If the definition is
compiled *before* any call site, QB64-PE emits C++ for the wrong dimensionality, then
does a **full recompile pass** once a call reveals the real shape. Chains of such
calls cost one repass each. **Fix: place the definition after at least one call site**
in compile order (within the file, or later in the `_ALL.BM` chain).

This is what mkilgore's (offbyone's) DRAW patch did: it moved `GJ_IMGADJ_ApplyOrderedMatrix&`
below its `DitherOrdered2x2/4x4` callers in `GUI/IMGADJ.BM`, and `EXTRACT_save_component`
below its caller in `TOOLS/EXTRACT-IMAGES.BM`. Paired with QB64-PE PR #778
(the `compiler-speedup` branch, which recompiles **only** when a dimension can actually be
resolved — `resolvable > 0`), it roughly halves transpile time.

Scope note — **1D open arrays do NOT matter**: they're never "pinned" (1D is the
compiler's default), so they never trigger a recompile. Only genuinely 2D+ array params
are candidates. A new one is only a concern if you add a `SUB`/`FUNCTION` taking a 2D+ open array. The flattened debugger build (`.DRAW.debug.BAS`) preserves this
ordering — the extension's `flatten` is faithful depth-first `$INCLUDE` expansion, no
hoisting/sorting. See memory `draw-multidim-array-reorder-compile-speed` and
`draw-build-speed`.

### 30. Set the Open Document's File Names Only Through `SAVE_set_document_file`

`CURRENT_DRW_FILENAME$` (the Ctrl+S project target) and `CURRENT_FILENAME$` (the
image / Flatten & Save target) say which file the open document is. Every open path
— command line, File > Open, Recent Files, drag-drop, the image browser — must set
them with `SAVE_set_document_file path$` (`TOOLS/SAVE.BM`) after the load: `.draw` →
project only; `.png` → both (layers go in the PNG's drAw chunk); any other image →
image only, and Ctrl+S then follows `CFG.SAVE_DRAW_SIDECAR` (TRUE = write `art.draw`
beside it, FALSE = overwrite the image flattened). When they were set by hand, Ctrl+S wrote PNG+drAw data into a `.gif`, or overwrote the previous
document's file. Memory `document-filename-invariants` has the full table, Flatten &
Save (`SAVE_ACT_FLATTEN`) and Export Again (`EXPORT_ACT_REPEAT`).

### 31. Exported Code Must Fill Like DRAW — Never `PAINT`

QB64's `PAINT (x, y), col, border` is a **border fill**: it floods until it meets
*one* border color and paints over every other color on the way. DRAW's Fill tool
replaces the *connected area of the clicked color* on that layer's own pixels. So the QB64 Code export
(`OUTPUT/FILE-QB64.BM`) emits a `FloodFill x, y, col` helper (exact match, 4-way,
`_DONTBLEND`), draws a layer with fills into its own image (`layerImg`) before putting
it on the caller's `_DEST`, and replays each fill on its before image
(`FILE_QB64_fill_replays_exactly%`) — a fill it can't repeat (selection, opacity lock,
symmetry) is exported as its pixels. Also in generated helpers: **`POINT` reads
`_SOURCE`, not `_DEST`** — set both (the BAS exporter's `FloodFillLikeDRAW` read the
screen for this reason). Test: `QA/tests/file-export-qb64-fill.sh` compiles and runs
the export and compares its pixels with DRAW's BMP.

---

## Where things are

Include order: `_ALL.BI` and `_ALL.BM` are the list. `EFFECTS/` holds `CRT` (drawn on the art, before the chrome). `AI/` shells out to a command line the user configures; DRAW never talks to a model itself. State diagrams: `PLANS/diagrams/` (`GLOBAL/`, `GUI/`, `TOOLS/`, ...).

| File | What is worth knowing |
|---|---|
| `_COMMON.BM` | stroke system, title bar, paint helpers |
| `GUI/GUI.BI` | the higher tool constants (`TOOL_SELECT_*`, `TOOL_ERASER` ...) |
| `GUI/COMMAND.BM` | the dispatcher; `CMD_init` = the list of actions |
| `GUI/LAYERS.BI` | `LAYER_TYPE_*`, the `DRAW_LAYER` type with group, symbol and apron fields |
| `GUI/SYMBOL.BM` | symbol layers: linked parent / child layers with auto-sync, scaling, rasterize, detach |
| `CORE/CRASH` | crash report on the desktop, system info, a 32-entry ring of the last commands; `CRASH_stash_error` (cannot fail, called from the handler) and `CRASH_flush_pending` (does the I/O, from the main loop) |
| `AI/AI.BI` | `AI_LAYER_OBJ` (what made a layer, pooled), job / tool / style / batch types |
| `AI/AI-JOB.BM` | `SHELL _DONTWAIT` + a file with the exit code, polled at 2 Hz; timeout, cancel (kills the generator), status bar spinner |
| `GUI/DITHER` | shared dithering. `DITHER_get_threshold!` is per-pixel only: the error diffusions (`GJ_IMGADJ_DITHER_` 4..15) return a neutral 0.5 there, so a caller that offers them must run a real pass. `GJ_IMGADJ_EDKernel` (`GUI/IMGADJ.BM`, kernel = mode - 4) gives each algorithm's taps for a 4-row error ring; used by `GJ_IMGADJ_ApplyErrorDiffusion&` (Posterize), `PALETTE_LOADER_remap_image%` and Fill Adjust's gradient / thinning passes. Unit `QA/unit/edither-unit.bas` |
| `GUI/GRAD-IMG.BM` | which way a gradient IMAGE slot runs (`GRAD_IMG_detect%` over the 8 families, cached per handle in `DRAWER_GRADIENT_RAMP_IMG/FAM`) and its colors along that way (`GRAD_IMG_ramp_xy`). Unit `QA/unit/gradimg-unit.bas` |
| `GUI/FILL-ADJ` | FILL ADJUST (F8): L-handle for X / Y scaling, rotation handle (Ctrl = 15°). The fill's own dither `FILL_DITHER` (D tap cycles the modes, D+wheel amount, D+drag offset, D+1-9 presets; cfg `FILL_DITHER` / `FILL_PRESETS`): a gradient takes it in place of its own dither (per-pixel through `FILL_DITHER.ovr` in `DRAWER_resolve_gradient_color`, error diffusion inline in `FILL_ADJ_render_paint_mode` via `DRAWER_grad_t!`), opacity stops as coverage (`GRAD_DEF_coverage!`: no see-through pixels); a pattern fill is thinned by it (`FILL_ADJ_dither_coverage`). `FILL_ADJ_keys%` ends it on Enter / Esc before anything else |
| `GUI/FONT-LIST` | the font registry (VGA, Tiny5, TTF / OTF, bitmap, CBF, TDF). Dot-named files / folders are skipped (`FONT_LIST_is_dotname%` / `FONT_LIST_has_hidden_part%`, looked at only *below* each scan base); `COLOR_BITMAP/<sub>` folders become dropdown groups; `FONT_LIST_build_display_list` sorts them, a DRAW section then a USER section (`FONT_DD_USER_START` / `FONT_DD_SYS_START`) |
| `GUI/CHARMAP` | the character map (16 x 16 glyphs), Character Mode (`useChars`), the character grid overlay |
| `GUI/PALETTE-OPS` | palette editing on the strip, where a chip *is* its pixels. While a chip is selected (`SEL_IDX`) any FG change is a live edit (`PALETTE_OPS_edit_begin/apply/commit`); the pixels are recorded once, so dragging the color through another chip's color never merges them; one undo step on mouse up. Ramp (`PALETTE_OPS_ramp`), one-pass remap (`PALETTE_OPS_remap_layers`), R-drag marks, M-drag range delete, reorders via `PALETTE_OPS_apply_order` |
| `GUI/GJ-DIALOG-SCALE.BM` | DRAW's wrappers for every box and file window (`DRAW_open_file$`, `DRAW_message_box%`, `DRAW_ask$` ...): `draw-windows.md` |
| `TOOLS/CROP` | the Crop tool, `CANVAS_resize` (canvas only), `CANVAS_resize_with_content` (scales all layers) |
| `TOOLS/TRANSFORM` | the on-canvas overlay (SCALE / ROTATE / SHEAR / DISTORT / PERSPECTIVE), from EDIT > TRANSFORM; not a toolbar tool |
| `TOOLS/EXTRACT-IMAGES`, `EXTRACT-GRID`, `EXTRACT-LAYERS-GRID` | sprites out of a sheet as PNGs; grid cells as PNGs; grid cells as layers |
| `TOOLS/SMART-SHAPES`, `SS-COMMON`, `SS-*` | the smart shapes: registration, shared helpers, one file a shape |
| `TOOLS/SS-3D-CUBE` | 3D dice D4-D20, wireframe + solid, lighting by W/A/S/D/Q/E, +/-, L+digit during the drag; D12 finds its pentagons by a 5-cycle search |
| `TOOLS/SS-3D-TEXT` | extruded text on the cube's lighting model, with the Z axis sign flipped (camera at -Z) |
| `GUI/SUBTOOL-FLYOUT` | a toolbar button's long-press / right-click menu of sub-tools |
| `PIXEL-COACH/` | the Pixel Art Analyzer's engine (window: `GUI/PIXEL-ANALYZER`) |
