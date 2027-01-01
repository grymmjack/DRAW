# DRAW input system

One table of bindings. `INPUTS_register_all` (INPUT/INPUT.BM) lists every key, click, wheel and hover binding. Each frame `INPUT_update_context` + `INPUT_detect_events` + `INPUT_dispatch_frame` turn what happened into `CMD_execute_action` calls.

Where it stands: **the keyboard goes through the table** (nearly every key binding is `dispatched=TRUE`; what still polls itself is in `INPUT/KEYBOARD.BM`, which runs before the dispatcher). **The mouse does not**: its rows are `dispatched=FALSE`, there for the audit and for CUSTOMIZE CONTROLS; `INPUT/MOUSE.BM` owns every click (`draw-mouse.md`). The original design: `PLANS/_/REARCHITECTURE.md`.

## Files

| File | Purpose |
|------|---------|
| [INPUT/INPUT.BI](../../INPUT/INPUT.BI) | TYPEs (`INPUT_BIND`, `REGION_BOUNDS`, `INPUT_EVENT_OBJ`, `DETECTED_EVENT`) + CONSTs (`EVT_*`, `REGION_*`, `MOD_*`, `CTX_*`, `ZORDER_*`, `DEVICE_*`) + shared state |
| [INPUT/INPUT.BM](../../INPUT/INPUT.BM) | `INPUTS_init`, `INPUTS_log`, `INPUT_register*`, `INPUT_update_context`, `INPUT_detect_events`, `INPUT_dispatch_frame`, `INPUT_audit`, `REGION_set_bounds/inactive/clear_all/hit_test`, `INPUTS_register_all` |
| [INPUT/GAMEPAD.BM](../../INPUT/GAMEPAD.BM) | Gamepad as a mouse: a stub, it does nothing yet |
| [CORE/HELPERS.BI/BM](../../CORE/HELPERS.BI) | Cross-cutting utilities: `SAFE_FREEIMAGE`, `DEST/SOURCE/FONT_SAVE/RESTORE`, `PIXEL_DOUBLE_AXIS`, `SCENE_invalidate`, `MODS_NOW%`, `MODS_only%` |

## Common tasks

### Adding a new keyboard hotkey

A symbol key's code depends on the modifiers (CLAUDE.md gotcha 27): with Shift it is the character typed (`Shift+'` = 34, `Shift+\` = 124).

```qb64
' In INPUTS_register_all (INPUT.BM):
r% = INPUT_register_key%(<keycode>, <requireMods>, <forbidMods>, <requireCtx>, <forbidCtx>, <actionId>, <dispatched>, "label")
```

Field meanings:
- **keycode**: ASCII (lowercase for letters — case-insensitive match handled), or QB64-PE physical code (Home=18176, End=20224, etc.)
- **requireMods**: bitmask of `MOD_CTRL | MOD_SHIFT | MOD_ALT` that MUST all be held
- **forbidMods**: bitmask of mods that MUST NOT be held (use to exclude `MOD_SHIFT OR MOD_ALT` from a "Ctrl-only" binding)
- **requireCtx**: bitmask of `CTX_*` flags that MUST all be set (use `CTX_G_HELD` for "G chord")
- **forbidCtx**: bitmask of `CTX_*` flags that MUST NOT be set (always include `CTX_TEXT_ACTIVE` to disable while text-tool-typing)
- **actionId**: integer matching a `CASE` in `CMD_execute_action` (existing CMD_register IDs from `GUI/COMMAND.BM`)
- **dispatched**: `TRUE` = new dispatcher fires the action; `FALSE` = metadata only (legacy still owns)
- **label**: shows up in the audit, inputs.log and CUSTOMIZE CONTROLS

Convention: every binding includes `CTX_TEXT_ACTIVE` in `forbidCtx` unless it specifically should fire during text entry.

### Adding a new mouse handler

```qb64
' In INPUTS_register_all:
r% = INPUT_register_mouse%(<eventType>, <region>, <button>, <requireMods>, <forbidMods>, <requireCtx>, <forbidCtx>, <actionId>, <dispatched>, "label")
```

`eventType` is one of `EVT_MOUSE_DOWN/UP/CLICK/DBLCLICK/DRAG_START/DRAG_MOVE/DRAG_END/HOVER_ENTER/HOVER_LEAVE/MOVE`.

Inside the action handler, read sub-element from `INPUT_EVENT.mouseX/Y`:

```qb64
CASE ACT_TOOLBAR_CLICK
    DIM btnId AS INTEGER
    btnId% = TOOLBAR_button_at%(INPUT_EVENT.mouseX, INPUT_EVENT.mouseY)
    IF btnId% > 0 THEN TOOLBAR_dispatch_button btnId%
```

`INPUT_EVENT` is shared state populated by the dispatcher before invoking the action. Valid only during the action call.

### Adding a new GUI panel

1. Add a `REGION_<NAME>` constant in [INPUT/INPUT.BI](../../INPUT/INPUT.BI) (48-63 are free).
2. At the top of the panel's render SUB, after the panel knows its bounds:
   ```qb64
   REGION_set_bounds REGION_<NAME>, x, y, w, h, ZORDER_PANEL   (a floating one: ZORDER_FLOATING)
   ```
3. If the panel can hide, the convention `SCREEN_render → REGION_clear_all → panel-render-skipped-when-hidden` handles inactivation automatically — nothing else to do.
4. Add a `CTX_OVER_<NAME>` flag in [INPUT/INPUT.BI](../../INPUT/INPUT.BI) (bits 32-63; a small panel may share one, as most new ones share `CTX_OVER_TOOLBAR`).
5. Wire it into `INPUT_update_context` (the `SELECT CASE hoverRegion%` block at the end).

### Adding a new context flag

Reserve a bit in [INPUT/INPUT.BI](../../INPUT/INPUT.BI), set it in `INPUT_update_context` based on world state, then bindings can `requireCtx` or `forbidCtx` it.

Bit layout:
- **0-19**: subsystem/mode flags (text active, dialog open, etc.), all taken
- **20-31**: held-key chord initiators; 29-31 are free
- **32-63**: cursor-region flags (set from `REGION_hit_test%`)

A bit past 14 needs the `&&` suffix on its constant. Declared but never set, so a binding must not rely on them: `CTX_FILE_DIALOG_OPEN`, `CTX_IMAGE_IMPORT_ACTIVE`, `CTX_SETTINGS_OPEN`, `CTX_POPUP_MENU_OPEN`, `CTX_TRANSFORM_ACTIVE` (a modal window reads its own keys before the dispatcher runs).

## Invariants — do NOT violate

1. **Every visible panel MUST call `REGION_set_bounds` in its render SUB.** Hidden panels stay inactive via `REGION_clear_all` at top of `SCREEN_render`.
2. **REGION_BOUNDS uses logical (pre-display-scale) pixels** to match `MOUSE.RAW_X/Y` coord space.
3. **Action handlers may read `INPUT_EVENT` shared state** during dispatch only.
4. **First match wins, in registration order.** Where regions overlap, the highest z-order wins (`draw-zorder.md`).
5. **Event-type CONST ranges are reserved** (1-9 KB, 10-29 mouse, 30-39 gamepad, 40-49 MIDI, 50-59 tablet, 60-69 touch) — don't renumber.
6. **Don't add `_KEYDOWN(<code>)` polling outside `INPUT_detect_events`** unless implementing a legacy state machine (paint stroke, eraser hold-vs-tap). All new chords should go through the table.
7. **A main-loop `_KEYHIT` read calls `INPUT_keyhit_note`**, and a full drain ends with `INPUT_keyhit_sync` (next section). A new main-loop drain must do the same; a modal dialog's own loop must not.
8. **The legacy handler runs before the dispatcher.** A key in both places fires twice, unless the legacy side skips it: `INPUT_LETTER_DISPATCHED()` / `INPUT_DISPATCH_DEPTH` do that for plain letters only.

## What the keyboard does behind your back

- **A tap inside one frame.** `_KEYDOWN` is polled once a frame, so a key pressed and let go between two polls (a slow frame, xdotool's taps) is never seen down, while `_KEYHIT` keeps the whole sequence in order. `INPUT_keyhit_note` notes each press with the modifiers held at that point (`KEY_TAP_SEQ_MODS`); `INPUT_detect_taps` turns a noted key that is up into an `EVT_KEY_PRESS` with `deviceIdx = KEY_TAP_IDX`, run under `MODIFIERS_force`, so a fast Ctrl+Z is Undo and not the Z key. A press of a key that was down at the last poll (`KEY_POLLED_DOWN`) is auto-repeat, not a tap. The legacy `_KEYDOWN` handlers get no taps (arrows: `INPUT_arrow%` below). QA `key-tap-one-frame.sh`.
- **After a native dialog** stale `_KEYDOWN` states come in: `MOUSE_cleanup_after_dialog` sets `KEYBOARD_SUPPRESS_FRAMES%` to 3, so a file name's letters are no hotkeys. `MODIFIERS_force_release` latches a modifier that is still held as up until it is really released (a "stuck Alt" after Ctrl+Alt+Shift+S).
- **[macOS]** `_KEYDOWN` is unreliable for Option: Alt is tracked from `_KEYHIT` edges into `MAC_ALT_HELD%`.
- **While Ctrl or Alt is held** the `INKEY$` / `_KEYHIT` buffers are drained and `keypress$` / `KEYHIT_CHAR$` cleared, so a control character can't pass for Esc, Z or Y.
- **A chord key must not forbid its own held bit** (M, Z, E, F, W use `chordHeldNo*`): `INPUT_update_context` sets the bit in the same frame the key goes down.

## Developer mode

Enable any of:
- CLI: `./DRAW.run --developer` (or `--dev`)
- CFG: set `DEVELOPER_MODE=TRUE` in your `DRAW.cfg`

When active: `./inputs.log` is cleared on startup and receives:
- `[INIT]` — startup details
- `[AUDIT]` — conflict scan summary + per-conflict lines
- `[FIRE]` — each dispatched event (verbose; useful for tracing user flows)
- `[CONFLICT]` — pair of bindings that could match simultaneously
- `[CONSISTENCY]` — region with degenerate or off-screen bounds (panel bug)
- `[OVERFLOW]` — event queue overflow (>64 events in one frame — should never happen)

## Moving a key into the table

When converting `dispatched=FALSE` → `dispatched=TRUE`:
1. Move the action body from its inline handler to a `CASE <actionId>` in `CMD_execute_action`
2. Delete the inline `_KEYDOWN`/`STATIC pressed%` block in the legacy SUB
3. Flip the `INPUT_register_*` call's last-but-one arg from `FALSE` to `TRUE`
4. Run with `--developer` and verify no `[CONFLICT]` lines for the migrated binding

### The third way: a QUERIED bind (a mode that polls its own keys)

When a mode must keep polling its keys itself (TEXTMODE: Ctrl / Alt combos by `_KEYDOWN`, its own
repeat / edges, only while editing), register them `dispatched=FALSE` and set
`INPUT_BINDS(i).queried = TRUE`, then read the live key from the registry instead of a hard-coded
code (TOOLS/TEXTMODE-EDIT `TM_hot%` / `TM_keys_index`, re-indexed on `BINDINGS_GEN`). Queried binds
rebind exactly like dispatched ones (Customize Controls, DRAW.bindings, keymaps), are never fired by
the dispatcher, and with a mode context bit in `requireCtx` (`CTX_TEXTMODE_EDIT`) they conflict
only with each other (`BINDINGS_find_conflict%`). See draw-textmode.md "Rebindable keys".

### Migration hazard: a migrated key stealing a mode-local key

Flipping a bare letter to `dispatched=TRUE` hands it to the central dispatcher, which
runs **before** the legacy per-tool handlers. If some mode still uses that letter for
something else, the dispatcher wins and the mode-local behaviour silently dies.

Real case: `S` (1706 smart shapes) and `E` (118 eraser) became dispatched, so both
switched tools mid-line-drag instead of cycling the line's start/end caps in
`KEYBOARD_handle_shape_modifiers`.

**Fix by context, not by un-migrating.** `INPUT_update_context` raises
`CTX_DRAWING_IN_PROGRESS` while `TOOL_LINE` is dragging, and both bindings list it in
their **forbidCtx** mask — so the dispatcher declines the key exactly in that mode and
the legacy handler still sees it:

```qb64
' In INPUT_update_context:
IF CURRENT_TOOL% = TOOL_LINE AND LINE_TOOL.DRAGGING THEN ctx = ctx OR CTX_DRAWING_IN_PROGRESS

' In INPUTS_register_all — forbid that context on the tool-switch bindings:
r% = INPUT_register_key%(115, 0, allMods%, 0, CTX_TEXT_ACTIVE OR CTX_DRAWING_IN_PROGRESS OR chordHeld, 1706, TRUE, "Smart shapes tool")
```

Before migrating a bare letter, grep the legacy handlers for that key to find every
mode that already claims it.

## Arrow keys outside the table (`INPUT_arrow%`)

The nudges (Move tool, selection, IMPORT IMAGE) poll the arrows in `INPUT/KEYBOARD`, so a tap that began and ended within one slow frame would do nothing. They ask `INPUT_arrow%(kc)`, not `ANIM_keydown%`: it is also TRUE for one pass after `INPUT_detect_taps` found such a tap, if the modifiers it was made with are the ones held now (a Ctrl+arrow whose Ctrl is up again must not become a plain one). The caller keeps its own "down last frame" flag, which makes it one step. Use it for a new arrow nudge; not for keys that act while held. Test: `arrow-tap-slow-frame.sh`.

### A panel's region outlives the frames that don't draw it (2027-01-01)
`REGION_clear_all` at the start of `SCREEN_render` used to clear every region, and a panel sets its own only while it is drawn. In a frame without a GUI redraw (a tooltip or help card on its way, marching ants, a text cursor) the whole window was `REGION_CANVAS`: two fingers over the LAYERS moved the canvas. A region set while `SCRN.GUI&` is drawn (`REGION_GUI`) now stays until the GUI is drawn again. Whatever hides a panel must set `GUI_NEEDS_REDRAW%`. Most tests run with `TOOLTIPS_DISABLED=TRUE`, which hid this: leave tooltips on in a test about what is under the pointer. Test `trackpad-layers.sh`.
