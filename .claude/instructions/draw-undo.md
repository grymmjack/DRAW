# DRAW — History / Undo System

DRAW uses a **unified history system** (`TOOLS/HISTORY.BI` / `HISTORY.BM`) for all Ctrl+Z/Y undo/redo. There is no other undo system; do not add one.

---

## Unified History (`TOOLS/HISTORY.BI` / `HISTORY.BM`)

`HISTORY` records replayable operations with stable `historyId&` layer identities, typed record kinds, optional payloads, and export metadata. Up to `HISTORY_MAX_RECORDS = 1024` entries.

### Record Kinds

| Constant | Value | Use |
|---|---|---|
| `HISTORY_KIND_BRUSH` | 9 | Brush, dot, spray, eraser strokes |
| `HISTORY_KIND_LINE` | 5 | Line tool |
| `HISTORY_KIND_RECT` | 6 | Rectangle tool |
| `HISTORY_KIND_ELLIPSE` | 7 | Ellipse tool |
| `HISTORY_KIND_POLYLINE` | 12 | Polygon tool |
| `HISTORY_KIND_FILL` | 8 | Flood fill |
| `HISTORY_KIND_TRANSFORM` | 10 | Transform, move, image adjustments, flip/scale/rotate |
| `HISTORY_KIND_SELECTION_CHANGE` | 4 | Selection/marquee/wand mutations |
| `HISTORY_KIND_LAYER_ADD` | 1 | Layer created |
| `HISTORY_KIND_LAYER_DELETE` | 2 | Layer deleted |
| `HISTORY_KIND_LAYER_REORDER` | 3 | Layer z-order changed |
| `HISTORY_KIND_LAYER_RENAME` | 11 | Layer renamed |
| `HISTORY_KIND_LAYER_MERGE` | 13 | Merge down |
| `HISTORY_KIND_LAYER_MERGE_VISIBLE` | 14 | Merge all visible |
| `HISTORY_KIND_RASTERIZE` | 15 | Text layer rasterization |
| `HISTORY_KIND_GROUP_REPARENT` | 16 | Layer moved into/out of group |
| `HISTORY_KIND_MERGE_GROUP` | 17 | All group children merged into one layer |
| `HISTORY_KIND_CANVAS_RESIZE` | 18 | Canvas / image resize (every layer's pixels) |
| `HISTORY_KIND_BEZIER` | 19 | Bezier path (polyline record) |
| `HISTORY_KIND_PALETTE` | 20 | Palette snapshot, before + after |
| `HISTORY_KIND_ANIM_FRAMES` | 21 | Animation frame op / frame layout / timing: whole-sheet snapshots before + after (`TOOLS/ANIM-OPS`) |
| `HISTORY_KIND_CLIP` | 22 | Clip layer setting / move / bake: `MKL$(len before) + before + after`, each `CLIP_state$` = layer type(2) + instance blob(20) (`TOOLS/CLIP`). A held Animation-panel drag merges into one record (`CLIP_KEY`, like `ANIM_OPS_record`'s pressKey) |
| `HISTORY_KIND_LAYER_LANES` | 23 | A layer's / group's keyframe lanes (`TOOLS/LAYER-LANES`): `LL_state$` before + after |
| `HISTORY_KIND_TEXTMODE` | 24 | A TEXTMODE layer's editing session (`TOOLS/TEXTMODE-EDIT`): its text data before + after |
| `HISTORY_KIND_CODE` | 25 | A code layer of any kind (program, DRAW STRING, vector, RIP, teletext, 3D, shader): `CLAY_state$` before + after |
| `HISTORY_KIND_SLICES` | 26 | The slices + guides (`TOOLS/SLICE`): their list before + after |
| `HISTORY_KIND_FADE` | 27 | A picture layer's transparency gradient (`TOOLS/FADE`) |
| `HISTORY_KIND_LAYER_FX` | 28 | A layer's live effects (`TOOLS/LAYER-FX`): `LFX_state$` before + after |

**A new kind**: the CONST, its undo and redo in `HISTORY_undo` / `HISTORY_redo`, its save and load with the document, and its row in the HISTORY panel and CODE MODE (a kind with no writer shows as `' <label>`).

### Key Types

**`HISTORY_RECORD`**: `kind%`, `exportKind%`, `sequence&`, `primaryLayerId&`, `secondaryLayerId&`, `slotIndex%`, `oldZIndex%`, `newZIndex%`, `img&` (before-image), `img2&`, `toolId%`, `flags&`, coordinate fields, color fields, `payloadOffset&`, `payloadLength&`, `label$`

**`HISTORY_SYSTEM`**: `current%`, `count%`, `maxRecords%`, `nextSequence&`, `recording%`

### Key Functions

| Function | Behavior |
|---|---|
| `HISTORY_init` | Initializes the history system |
| `HISTORY_clear` | Resets all history records, frees images |
| `HISTORY_can_undo%` / `HISTORY_can_redo%` | Check availability |
| `HISTORY_undo` | Undo the current record |
| `HISTORY_redo` | Redo the next record |
| `HISTORY_record_brush` | Record brush/dot/spray/eraser stroke (before-image) |
| `HISTORY_record_line` | Record line with endpoints |
| `HISTORY_record_rect` | Record rectangle with bounds |
| `HISTORY_record_ellipse` | Record ellipse with bounds |
| `HISTORY_record_polyline` | Record polygon with point arrays |
| `HISTORY_record_fill` | Record flood fill with seed point |
| `HISTORY_record_transform` | Record transform/move/image adjustment; also used for AI generation (`AI/AI-JOB.BM`, label `"AI Generate"`, snapshotting the layer before the generated image is imported) |
| `HISTORY_record_canvas_resize` | Record canvas resize (crop, grow, or resize-with-content); stores old/new W×H and whether content was scaled |
| `HISTORY_record_layer_add/delete/reorder/rename` | Structural layer ops |
| `HISTORY_record_layer_merge` | Merge down |
| `HISTORY_record_layer_merge_visible` | Merge visible (backs up all source layers) |
| `HISTORY_record_group_reparent` | Record group parent change |
| `HISTORY_record_merge_group` | Record group merge |
| `HISTORY_find_layer_slot_by_id%` | Resolve a stable `historyId&` to its current LAYERS() slot (0 = not found) |
| `HISTORY_parent_slot_to_id&` / `HISTORY_parent_id_to_slot%` | Convert a `parentGroupIdx` slot ⟷ the parent group's stable `historyId&` at the history boundary (see Stable-ID References below) |
| `HISTORY_selection_stage` | Snapshot selection state before mutation |
| `HISTORY_selection_commit` | Save selection change if state differs from snapshot |
| `HISTORY_begin_group` / `HISTORY_end_group` | Group multiple records as one undo step |

### Stable-ID References (never raw slots) — BUG-20

A layer's LAYERS() **slot index** is *not* a durable identity: `LAYERS_new%` reuses
freed slots, so a slot number captured now can point at a *different* layer later.
Any reference to another layer that **outlives the moment it was taken** — frozen
into a history record, or held in a long-lived global across an async job — must
store the target's stable **`historyId&`** and resolve it back to a slot on use
(`HISTORY_find_layer_slot_by_id%`), exactly as `symbolParentId` and
`primaryLayerId&` already do.

- **Group membership in history** (`parentGroupIdx`): captured/restored via
  `HISTORY_parent_slot_to_id&` / `HISTORY_parent_id_to_slot%` in the record fields
  `oldParentGroupId&`/`newParentGroupId&` (and the MV backup's `parentGroupId&`).
  A missing parent resolves to 0 → the layer safely becomes top-level. Merge-group
  undo resolves parents in a **second pass**, after every source layer is back in a
  slot, because a child may be restored before its group header.
- The **live, in-session** `parentGroupIdx` stays a slot index (hot path, kept
  consistent). Only the **persisted** representation is by-id. `DRW.BM` is a
  separate persistence boundary and was already safe (remaps via `slotToSeq%`).
- **AI async targets** (`AI_JOB.layerId&` / `AI_BATCH.groupId&`): generation is
  asynchronous, so capture the target's `historyId&` at start and resolve on use —
  a range check alone can't tell a recycled slot from the original layer.

### Double-Save Guard

`HISTORY_saved_this_frame%` — reset to `FALSE` every frame in `LOOP_start`. Always check before saving:

```qb64
IF NOT HISTORY_saved_this_frame% THEN
    HISTORY_record_brush layerId&, slotIdx%, drawColor~&, flags&, beforeImg&, "Brush"
    HISTORY_saved_this_frame% = TRUE
END IF
```

---

## Ctrl+Z / Ctrl+Y Routing (`INPUT/KEYBOARD.BM`)

Routing is direct — no multi-system timestamp comparison:

```qb64
IF HISTORY_can_undo% THEN
    HISTORY_undo
END IF
' ...
IF HISTORY_can_redo% THEN
    HISTORY_redo
END IF
```

Special case: Active polygon in-progress is cancelled instead of undoing.

---

## Where History States Are Created

**Mouse release handlers** (`INPUT/MOUSE.BM`):
- Brush, dot, spray, eraser — on button up via `HISTORY_record_brush`
- Line, rect, ellipse — after shape commit via `HISTORY_record_line/rect/ellipse`
- Fill — after flood fill completes via `HISTORY_record_fill`
- Polygon — on close/commit via `HISTORY_record_polyline`

**Selection callers**:
- Use `HISTORY_selection_stage` before selection mutation and `HISTORY_selection_commit` after it.
- This pattern applies to wand select, marquee finish/resize/move, polygon close, Select All, Invert, Deselect, and click-outside-selection deselect paths.

**Tool implementations**:
- `TOOLS/BRUSH.BM`: `PAINT_clear_no_prompt` (Backspace key)
- `TOOLS/MOVE.BM`: Before move operations begin
- `TOOLS/TEXT.BM`: `TEXT_apply` — stamps text to canvas
- `TOOLS/MARQUEE.BM`: After marquee region actions
- `TOOLS/SELECTION.BM`: Before clear/invert selection
- `TOOLS/IMAGE-IMPORT.BM`: Before import operations

**Command dispatcher** (`GUI/COMMAND.BM`):
- Copy to new layer, fill FG/BG, flip H/V, scale, rotate
- Image adjustments, stroke selection

**Layer operations** (`GUI/LAYERS.BM`):
- `LAYERS_new%`, `LAYERS_duplicate`, `LAYERS_delete`, `LAYERS_rename`
- `LAYERS_move_up`, `LAYERS_move_down`
- `LAYERS_merge_down`, `LAYERS_merge_visible`
- `LAYERS_new_group%`, `LAYERS_group_from_selection%`, `LAYERS_ungroup`, `LAYERS_merge_group`
- `LAYERS_move_into_group`, `LAYERS_move_out_of_group` (reparent operations)

**Animation** (`TOOLS/ANIM-OPS.BM`, see `draw-animation.md`): every frame operation (add,
insert, duplicate, delete, move, reverse), frame layout change (re-slice or resize) and FPS /
hold change is ONE `HISTORY_KIND_ANIM_FRAMES` record holding two `ANIM_OPS_snapshot$` blobs
(deflated: canvas size, wanted count, `ANIM_serialize$`, then - for pixel-moving ops - every
non-group layer's raw buffer, apron buffers as they are). Undo / redo call `ANIM_OPS_restore`
(resizes the canvas back with `HISTORY_IN_PROGRESS%` set, so no Resize Canvas record). A held
panel stepper is one record: `ANIM_OPS_record` takes the new "after" while the same press
(`ANIMP.pressKey`) owns the top record. `payloadLength` is set, so these records are saved
with the document.

**Palette Ops** (`GUI/PALETTE-OPS.BM`): a palette edit that changes pixels is one history group: `HISTORY_record_palette` (`PALETTE_snapshot$` before/after) plus a `HISTORY_record_transform` for each changed layer.
- **Live chip edit:** `PALETTE_OPS_edit_begin` / `_apply` / `_commit`. It commits on mouse up, and `HISTORY_undo` / `HISTORY_redo` call `PALETTE_OPS_edit_commit` first, so an open edit is always closed before history moves.
- **Change color, delete:** `PALETTE_OPS_change_color`, `PALETTE_OPS_delete_flags` (marked or range).
- **Ramp and multi-color remap:** `PALETTE_OPS_ramp` and `PALETTE_OPS_remap_layers`, which is one pass that remaps several colors.
- **Palette-only records** (no pixels change): `PALETTE_OPS_apply_order` (reorders and marked-block moves) and `PALETTE_OPS_insert_color`.

---

## Selection Undo Pattern

Use this for any selection mutation that might be a no-op:

```qb64
HISTORY_selection_stage
' ... mutate MARQUEE / selection mask ...
HISTORY_selection_commit
```

Why:
- Preserves redo when the attempted selection action changes nothing
- Avoids dead Ctrl+Z steps after clicks inside the same selection
- Keeps deselect paths undoable without forcing every caller to pre-compute whether the mutation will change the mask

---

## Bug Patterns (Lessons Learned)

| Bug | Root Cause | Fix |
|---|---|---|
| Ctrl+Z does nothing for 2 presses after menu action | `UI_CHROME_CLICKED%` reset before `MOUSE_should_skip_tool_actions%`, allowing phantom history states on release | Move reset inside `MOUSE_should_skip_tool_actions%` |
| Undo broken after Palette Random | `_DEST _CONSOLE` debug prints corrupted `_DEST` | Remove all `_DEST _CONSOLE`; use `_LOGINFO` |
| Double history states per brush stroke | Missing `HISTORY_saved_this_frame%` check | Always check flag before recording |
| Dead undo step after no-op selection click | Selection history pushed before mutation, even when state did not change | Stage selection first, then commit only if the post-mutation state differs |
| Undo / redo made soft edges and translucent strokes darker and fainter each time | `HISTORY_apply_layer_snapshot` cleared the layer, then `_PUTIMAGE`'d the snapshot with blending on. With both images blending, QB64 composites onto the cleared black, so RGB is multiplied by alpha (126 at 50% came back as 63) | `_DONTBLEND` the layer around the `_PUTIMAGE` so the snapshot is copied exactly. **Rule: restoring pixels is a copy, never a composite.** |
| 50% Opacity strokes on empty pixels stored as dark gray | `STROKE_commit` lerped RGB toward the transparent backup pixel's black | Interpolate in premultiplied space, then un-premultiply (LONG math: products reach 65025) |

---

## `UI_CHROME_CLICKED%` Lifecycle (Critical for Undo Correctness)

1. **Set TRUE** when any GUI element is clicked (toolbar, organizer, palette, menubar)
2. **Checked** by `MOUSE_should_skip_tool_actions%` — when TRUE, consumes `OLD_B*` so `MOUSE_dispatch_tool_release` never fires
3. **Reset FALSE** inside `MOUSE_should_skip_tool_actions%` when all buttons are released

**CRITICAL**: Reset MUST happen inside `MOUSE_should_skip_tool_actions%`. If it resets earlier, the release-frame sees stale `OLD_B1%=TRUE` with the flag cleared — causing `MOUSE_dispatch_tool_release` to fire and create a phantom history record.
