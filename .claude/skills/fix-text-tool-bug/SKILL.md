---
name: fix-text-tool-bug
description: "Fix a bug in DRAW's text tool using the state machine diagram, source code, and QB64-PE MCP. Follows a structured workflow: diagnose → fix → verify → update diagram."
---

# Fix Text Tool Bug

When the user reports a text tool bug (e.g. "text cursor is wrong", "text bar doesn't update", "crash when typing"), execute these steps **in order**. Do not skip steps.

---

## Step 1 — Read the state machine

Read the text tool state machine diagram at `PLANS/diagrams/TOOLS/TEXT-TOOL-STATES.DOT` and the transition table at the end of this file. They define:

- **6 main states**: Inactive → Idle → Editing → Re-editing → Committed → Rasterized
- **6 sub-state machines**: TEXT_BAR dropdowns, Cursor blink/navigation, Selection, Rich Clipboard, Layer Pool lifecycle, History integration
- **All transitions**: with triggers, handlers, guards, and side effects

Identify **which state and transition** the bug likely occurs in based on the user's description.

---

## Step 2 — Gather source context

Read the relevant source files based on the suspected state/transition:

| State/Area | Files to read |
|------------|---------------|
| **All text states** | `TOOLS/TEXT.BI`, `TOOLS/TEXT.BM` |
| **Text layer data** | `GUI/TEXT-LAYER.BI`, `GUI/TEXT-LAYER.BM` |
| **TEXT_BAR UI** | `GUI/TEXT-BAR.BI`, `GUI/TEXT-BAR.BM` |
| **Keyboard input** | `INPUT/KEYBOARD.BM` (search for `KEYBOARD_handle_text_tool`) |
| **Mouse input** | `INPUT/MOUSE.BM` (search for `MOUSE_tool_text`, `TEXT_BAR`) |
| **Commands** | `GUI/COMMAND.BM` (114-116 the tool, 712-714 text layers) |
| **Rendering** | `OUTPUT/SCREEN.BM` (search for `TEXT_render_preview`, `TEXT_BAR_render`) |
| **Layer management** | `GUI/LAYERS.BM` (search for `LAYER_TYPE_TEXT`, `textDataIdx`) |
| **History** | `TOOLS/HISTORY.BI`, `TOOLS/HISTORY.BM` |
| **Font system** | `GUI/FONT-LIST.BI`, `GUI/FONT-LIST.BM` |

A TEXTMODE layer is a text layer with a grid of cells: its editing is in `TOOLS/TEXTMODE-EDIT`, see
`.claude/instructions/draw-textmode.md`.

---

## Step 3 — Check QB64-PE gotchas

Before diagnosing, check the code against "Critical gotchas" in `CLAUDE.md` and `.claude/instructions/draw-project.md`.
The ones behind most bugs of this kind:

1. **`AND` / `OR` do not short-circuit.** `IF idx% > 0 AND arr(idx%) = val` still reads `arr(0)`: use `_ANDALSO` / `_ORELSE`. `NOT` is bitwise too: `NOT 1` is true, use `_NEGATE`.
2. **Image handles valid only when `< -1`**. Always `IF handle& < -1 THEN _FREEIMAGE handle&`.
3. **Save/restore `_DEST`/`_SOURCE`** around all drawing operations.
4. **STATIC pressed% guards** required for all `_KEYDOWN()` Ctrl/Alt hotkeys.
5. **Layer indices are 1 to `MAX_LAYERS` (256)**, NOT 1 to `LAYER_COUNT%`: a layer can be in any slot.
6. **`_UNSIGNED LONG` for colors** — using `INTEGER (%)` truncates `_RGB32` values.
7. **NEVER `_DEST _CONSOLE`** — use `_LOGINFO`, `_LOGWARN`, `_LOGERROR` for debug output.
8. **`HISTORY_saved_this_frame%`** must be checked before recording history to prevent double-saves.
9. **Render path awareness** — `SCREEN_render` has several fast paths. Any text tool overlay drawn after `SkipToPointer:` must be reached by ALL of them, or gate their partial-present `EXIT SUB`. See `.claude/instructions/draw-rendering.md`.
10. **`MOUSE.X/Y%` vs `MOUSE.UNSNAPPED_X/Y%`** — Grid-snapped coords (`MOUSE.X/Y%`) cause shimmer in hit-tests when grid snap is active. Use `MOUSE.UNSNAPPED_X/Y%` for text layer boundary hit-testing.

---

## Step 4 — Diagnose and fix

Trace the bug through the state machine:

1. **Identify the source state** — what state is the text tool in when the bug occurs?
2. **Identify the trigger** — what user action (key, click, menu) causes the bug?
3. **Trace the transition** — follow the handler function that processes this trigger. Is the side effect correct? Are all guards in place?
4. **Check adjacent transitions** — could a different transition have left the system in a bad state before this one fires?
5. **Verify state cleanup** — when exiting a state, are ALL relevant variables reset? (`TEXT.ACTIVE`, `TEXT.editingTextLayer%`, `TEXT_BAR.editingLayerIdx%`, `TEXT.CURSOR_X/Y`, selection state, etc.)

Apply the fix using the code edit tools. Prioritize:
- **CRASH fixes** (bounds, null handles) first
- **CORRUPTION fixes** (orphan state, data loss) second
- **VISUAL fixes** (cursor position, rendering) third

---

## Step 5 — Compile and verify

Compile the project:

```bash
cd /home/grymmjack/git/DRAW && make 2>&1 | tail -20
```

Fix every error; an unused variable stops the build too. Add or extend a QA test that fails without the fix
(skill `qa-auto-test`).

Tell the user to test the fix and **wait for confirmation** before proceeding to Step 6.

---

## Step 6 — Mark bug as fixed in BUGS.md

After the user confirms the bug is fixed, update `PLANS/BUGS.md`:

1. Find the bug's line (`- [ ]`) under the heading of its area.
2. Change it to `- [x]` where it is, and leave the lines under it. A note on what was wrong goes under it.

A bug that is not in the file needs no entry: the commit and its QA test are the record.

---

## COMPLETED

### TEXT TOOL
- [x] completed bug ...
  - sub-detail preserved
```

---

## Step 7 — Update the state machine diagram

After the user confirms the bug is fixed, update `PLANS/diagrams/TOOLS/TEXT-TOOL-STATES.DOT` **if the fix changed any state transitions, guards, or added new behavior**:

- **New transitions**: Add edges with appropriate colors (green=activate, red=deactivate, blue=re-edit, yellow=commit, purple=rasterize)
- **New guards**: Update node labels to document new invariants or bounds checks
- **Modified transitions**: Update edge labels to reflect changed behavior
- **New sub-states**: Add nodes to existing clusters or create new clusters if needed

Re-render the diagram:

```bash
dot -Tsvg PLANS/diagrams/TOOLS/TEXT-TOOL-STATES.DOT -o PLANS/diagrams/TOOLS/TEXT-TOOL-STATES.svg
dot -Tpng -Gdpi=150 PLANS/diagrams/TOOLS/TEXT-TOOL-STATES.DOT -o PLANS/diagrams/TOOLS/TEXT-TOOL-STATES.png
```

Verify both render without errors.

---

## Where things are

- `TOOLS/TEXT.BM`: `TEXT_start`, `TEXT_re_edit`, `TEXT_commit` (leave, keep the text layer), `TEXT_cancel` (leave,
  delete it when empty), `TEXT_reset` (the tool's cleanup), `TEXT_sync_bar_to_cursor`. State: `TEXT.BI` (`TEXT`,
  the `TEXT_CLIP_*` clipboard with styles).
- `GUI/TEXT-LAYER.BM`: the pool `TEXT_LAYER_DATA(1 to TEXT_LAYER_POOL_SIZE)` with characters and styles,
  `TEXT_LAYER_render`, `TEXT_LAYER_rasterize`, hit tests `TEXT_LAYER_get_char_at_pos%` / `_get_cursor_at_pos%`.
- `GUI/TEXT-BAR.BM`: the bar, `TEXT_BAR_apply_style_to_selection`.
- A layer's `textDataIdx%` is its pool slot (0 = none); `TEXT.editingTextLayer%` and `TEXT_BAR.editingLayerIdx%`
  are the layer being edited (0 = none).

---

## State machine transition table

| # | From | To | Trigger | Handler | Guards / Side Effects |
|---|------|----|---------|---------|----------------------|
| 1 | S1 Inactive | S2 Idle | Toolbar click / T key | `TOOLBAR_activate_tool%` · `KEYBOARD_tools` | Sets `CURRENT_TOOL% = TOOL_TEXT`, `TEXT_BAR.visible = TRUE` |
| 2 | S2 Idle | S1 Inactive | Switch to another tool | `TEXT_reset()` | Clears all TEXT state, hides TEXT_BAR |
| 3 | S2 Idle | S3 Editing | Canvas click (B1) | `MOUSE_tool_text` → `TEXT_start(x,y)` | Creates new LAYER_TYPE_TEXT, allocs pool slot |
| 4 | S2 Idle | S4 Re-editing | Click/dbl-click text layer | `MOUSE_tool_text` → `TEXT_re_edit(li%)` | Cursor at click pos, `TEXT_sync_bar_to_cursor` |
| 5 | S3 Editing | S5 Committed | ESC (with text) / Tool switch | `TEXT_cancel` → `TEXT_commit()` | Layer stays LAYER_TYPE_TEXT, no history entry (a TEXTMODE layer: one for the session) |
| 6 | S3 Editing | S1 Inactive | ESC (empty layer) | `TEXT_cancel()` → `LAYERS_delete()` | Layer removed entirely |
| 7 | S3 Editing | S6 Rasterized | Menu action 713 | `TEXT_commit` → `TEXT_LAYER_rasterize()` | `HISTORY_record_rasterize`: undo brings the text back |
| 8 | S3 Editing | S3 Editing | Click on active text | `MOUSE_tool_text` → `TEXT_LAYER_get_cursor_at_pos%` | Moves cursor, no new layer |
| 9 | S4 Re-editing | S5 Committed | ESC / Tool switch | `TEXT_commit()` | Layer stays editable |
| 10 | S4 Re-editing | S6 Rasterized | Menu action 713/714 | `TEXT_LAYER_rasterize()` | As 7 |
| 11 | S5 Committed | S4 Re-editing | Click/dbl-click text layer | `TEXT_re_edit(layer%)` | Cursor at click pos, `TEXT_sync_bar_to_cursor` |
| 12 | S5 Committed | S6 Rasterized | Menu action 713/714 | `CMD_execute_action(713/714)` | As 7 |
| 13 | S3 Editing | S1 Inactive | `DRW_load_binary` | `TEXT_cancel` → `TEXT_reset()` | File load resets all state |
| 14 | S3 Editing | S1 Inactive | `LAYERS_delete(editingLayer)` | Forced cleanup | Resets TEXT.ACTIVE, editingTextLayer, TEXT_BAR.editingLayerIdx |
| 15 | S4 Re-editing | S1 Inactive | `LAYERS_delete(editingLayer)` | Forced cleanup | Same forced reset |

---

## DOT diagram color conventions

| Edge Color | Meaning |
|------------|---------|
| `#66cc66` (green) | Activate / Enter state |
| `#cc6666` (red dashed) | Deactivate / Exit state |
| `#ff6666` (bright red) | Forced cleanup (e.g. LAYERS_delete) |
| `#6699ff` (blue) | Re-edit existing layer |
| `#cccc66` (yellow) | Commit (keep editable) |
| `#cc66cc` (purple) | Rasterize |
| `#88aacc` (light blue) | Sub-state transitions |
| `#555555` (dark gray dotted) | Cross-links between clusters |

---

## Common bug patterns

| Pattern | Symptom | Likely Cause |
|---------|---------|--------------|
| **Orphan editing state** | TEXT_BAR stays visible after tool switch | `TEXT_reset()` not called, or `TEXT_BAR.visible` not cleared |
| **Ghost cursor** | Cursor blinks on wrong layer | `TEXT.editingTextLayer` points to deleted/wrong layer |
| **Double history save** | Two undo steps for one action | Missing `HISTORY_saved_this_frame%` guard |
| **Selection corruption** | Selection highlights wrong chars | `selStart/selEnd` not reset after edit operation shifts indices |
| **Pool leak** | New text layers stop working, "No free text layer pool slot" in the log | `TEXT_LAYER_free()` not called on layer delete/tool switch |
| **Clipboard paste crash** | Crash on Ctrl+V | External clipboard changed but `TEXT_CLIP_PLAIN$` still matches old content |
| **Render path bypass** | Overlays don't appear consistently | Fast path `EXIT SUB` before `SkipToPointer:` — needs partial-present gate |
| **Grid snap shimmer** | Hover outline flickers | Hit-test using `MOUSE.X/Y%` instead of `MOUSE.UNSNAPPED_X/Y%` |
| **Hotkey leaks during editing** | Global shortcuts fire while typing | Missing `TEXT.ACTIVE` guard in keyboard handler |
| **Font metrics drift** | Cursor position wrong after style change | `TEXT_sync_bar_to_cursor` or cursor X recompute not called after style toggle |
