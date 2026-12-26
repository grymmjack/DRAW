# DRAW — Mouse Input System

**Files**: `INPUT/MOUSE.BI` (MOUSE_OBJ type), `INPUT/MOUSE.BM` (~2590 lines)

---

## MOUSE_OBJ Type

| Field                    | Type    | Purpose |
| ------------------------ | ------- | ------- |
| X, Y                     | INTEGER | Canvas coords (zoom/pan-adjusted, grid-snapped) |
| OLD_X, OLD_Y             | INTEGER | Previous frame canvas coords |
| RAW_X, RAW_Y             | INTEGER | Raw screen pixels (for GUI hit-testing) |
| UNSNAPPED_X, UNSNAPPED_Y | INTEGER | Canvas coords before grid snap (fill, picker) |
| B1, B2, B3               | INTEGER | Current button states |
| OLD_B1, OLD_B2, OLD_B3   | INTEGER | Previous frame states (transition detection) |
| UI_CHROME_CLICKED%         | INTEGER | GUI click flag — prevents canvas tool actions |
| DEFERRED_ACTION%         | INTEGER | Post-frame file dialog (0=none, 1=save, 2=import image, 3=open DRW, 4=export selection, 5=drawer slot import) |
| SUPPRESS_FRAMES%         | INTEGER | Frames to suppress input after dialog cleanup |

---

## Single-Frame Processing Flow

```
MOUSE_input_handler()
├── Special modes: REFIMG reposition / IMAGE_IMPORT direct polling
├── MOUSE_process_frame%()
│   ├── MOUSE_drain_update_state()            ← drain ALL _MOUSEINPUT, accumulate wheel,
│   │                                            convert screen→canvas, grid snap, clamp
│   ├── MOUSE_handle_suppress_frames%()       ← force buttons FALSE for N frames post-dialog
│   ├── MOUSE_handle_gui_early%()
│   │   ├── MOUSE_autocommit_move_if_click_on_gui()
│   │   ├── MOUSE_handle_command_palette_click%()
│   │   ├── MOUSE_handle_menubar_mouse_move()
│   │   ├── MOUSE_handle_menubar_click%()     ← sets UI_CHROME_CLICKED% on menu clicks
│   │   └── MOUSE_handle_palette_menu_close%()
│   ├── MOUSE_handle_symmetry_ctrl_click()
│   ├── MOUSE_update_draw_color()
│   ├── MOUSE_handle_gui_panels()
│   │   ├── MOUSE_handle_layer_panel()        ← includes context menu hover/click intercept for layer groups
│   │   ├── MOUSE_handle_toolbar_status_palette()  ← sets UI_CHROME_CLICKED% on GUI clicks
│   │   └── Ctrl+Shift+Click on panels → toggle dock side (left ↔ right)
│   ├── MOUSE_handle_alt_picker()
│   ├── MOUSE_handle_space_pan()
│   ├── MOUSE_handle_b3_dblclick_reset_zoom()
│   ├── MOUSE_handle_ui_autohide_restore()
│   ├── MOUSE_handle_panning()
│   ├── MOUSE_should_skip_tool_actions%()     ← checks UI_CHROME_CLICKED%, consumes OLD_B*,
│   │                                            resets flag when buttons released
│   └── MOUSE_handle_tool_phase()
│       ├── MOUSE_dispatch_tool_hold()
│       ├── MOUSE_dispatch_tool_release()     ← commits shapes, creates undo states
│       └── MOUSE_handle_right_click()
├── MOUSE_post_process()                      ← wheel events, marquee updates
│
MOUSE_input_handler_loop()                    ← post-render, end of main loop
├── Update OLD_X/Y, OLD_B1/B2/B3
└── Process DEFERRED_ACTION% (file dialogs)
```

---

## Key Mechanisms

### Floating-window precedence (z-order)
The Preview, Color Mixer, and Image Browser float above the docked panels, and the
Browser is the top-most of the three. "Does the Browser own the mouse this frame"
and "is the cursor over the visible Browser" are answered by **two canonical
predicates in `GUI/BROWSER.BM`**, not inline copies:

- `BROWSER_owns_mouse%(rawX, rawY)` — the front-most gate: visible AND (`dragging`
  OR `resizing` OR `fileDragStarted` OR `fileDragActive` OR `BROWSER_hit_window%`).
  Lower floating windows (Preview, Mixer) check `NOT BROWSER_owns_mouse%` before
  claiming the event, so they defer to the Browser under one consistent rule.
- `BROWSER_active_hit%(rawX, rawY)` — purely spatial "cursor over the visible
  Browser", for the canvas-pan-block / GUI-route sites.

These replaced four *drifted* inline "browser owns" copies (some omitted
drag/resize/file-drag) that let overlapping windows both grab one click. The
canvas is the z-stack **floor**: `REGION_CANVAS` is registered at `ZORDER_CANVAS`
every frame in `SCREEN_render`, so `REGION_hit_test%(x,y) > REGION_CANVAS` means
"over chrome" and `CTX_OVER_CANVAS` is set over the drawing area. Full model +
rationale: `.claude/instructions/draw-zorder.md`.

### "Any native window" checks (GUI/FLOAT-PANEL)
The questions the pipeline asks of every native window (Preview, Color Mixer, Advanced Color Picker, 3D Color Space, Pen, Browser, Customize Toolbars) go through one set, in `FPANEL_float_region%` order: `FPANEL_window_at%(x, y)` (the window under the point, by each window's own active hit test), `FPANEL_window_hit%(region, x, y)`, `FPANEL_window_autohide%(region, hide)`. The wheel chain, the middle-double-click zoom reset, both pan guards and the hide-while-drawing hook use them instead of a line per window — those hand-kept lists drifted (the wheel and the zoom reset missed the Advanced Color Picker: the wheel over it zoomed the canvas). A new native window: add it to `FPANEL_float_region%` / `FPANEL_FLOAT_COUNT` and the two SELECT CASEs. Still per window: the restore-after-stroke block (Preview / Mixer / Browser honour a manually-hidden flag), `MOUSE_handle_gui_panels` routing, POINTER cursor blocks, F11 hide / show. Test: `QA/tests/windows-input-guards.sh`. The native windows are drawn by `SCREEN_render_windows` (one list for all three present paths).

### Drain-then-process pattern
`MOUSE_drain_update_state` consumes ALL queued `_MOUSEINPUT` events in a tight loop, then one processing pass runs against the final state snapshot. **Critical for performance** — processing every event individually would cause multiple draw operations per frame.

### [macOS] Activation-gap drag recovery
For ~1–2 s after launch, until macOS finishes *activating* the app, Cocoa withholds `mouseDragged` from the window, so `_MOUSEINPUT` delivers no motion while a button is held and `_MOUSEX`/`_MOUSEY` freeze — every drag tool collapses (the classic "first stroke draws a line until you switch tools and back"). This is a QB64-PE/GLFW platform bug, not DRAW's (upstream QB64pe#774). Fix lives in `MOUSE_drain_update_state` behind `$IF MAC`: whenever a real `_MOUSEINPUT` event arrives, `_MOUSEX` is fresh, so it calibrates the viewport origin in global-cursor space; when the motion stream stalls mid-drag (button held, zero events), it sources the position from the OS global cursor (`CGEventGetLocation` via the `DRAW_global_cursor` helper in `INPUT/cursorpos.h`) instead of the frozen `_MOUSEX`. Global points→viewport pixels scale is `SCRN.displayScale% / backingScale` (`MOUSE_MAC_SCALE!`). The `$ELSE` path (Linux/Windows) is the original `_MOUSEX \ displayScale%` — unchanged.

### SUPPRESS_FRAMES%
Set to 2 by `MOUSE_force_buttons_up` / `MOUSE_cleanup_after_dialog`. SDL2 produces spurious button events 1-2 frames after a GTK/native dialog closes when the window regains focus. This suppression catches them.

### DEFERRED_ACTION%
File dialogs (`_OPENFILEDIALOG$`, `_SAVEFILEDIALOG$`) block the main loop. Toolbar clicks set `MOUSE.DEFERRED_ACTION%`; the actual dialog opens in `MOUSE_input_handler_loop` after all mouse processing is complete, avoiding mid-processing state corruption.

Values: `1`=save, `2`=import image, `3`=open DRW project, `4`=export selection, `5`=drawer slot import

Drawer slot imports use the same deferred-dialog path: `Shift+Right Click` on a drawer slot queues action `5`, then `MOUSE_input_handler_loop` runs `DRAWER_run_deferred_action` after normal mouse processing finishes.

### Menubar Width Calculation
`MENUBAR_update_bar_geometry` subtracts toolbar width from screen width. Toolbar width:

```qb64
toolbarW% = (TB_BTN_W * scale% * TB_COLS) + (TB_BTN_PADDING * scale% * (TB_COLS - 1)) + 2
```

Always use `TB_COLS` — never hardcode the column count.

## Two presses in one frame (`MOUSE_AGAIN`)

The drains read every waiting pointer event but the pipeline sees one button state a frame. On a slow frame a release and the next press both arrive at once, so button 1 looked held all along and the second click of a double-click was lost (2026-12-26). Both drains now stop at the second press and owe the rest: `MOUSE_AGAIN` = 3 down, 2 up, 1 down, 0 nothing owed, one step a frame, and `MOUSE_late_drain` leaves the queue alone while it is set. A press more than 4 viewport px from where the button was let go (`MOUSE_again_same%`) is no double-click: the last one counts, as before. Every place that drops the button state (`MOUSE_reset_buttons`, a dialog's cleanup, the suppress paths) sets it to 0 - a new one must too. Test: `mouse-double-click-slow-frame.sh`.
