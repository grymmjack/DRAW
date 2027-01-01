# DRAW — Mouse Input System

**Files**: `INPUT/MOUSE.BI` (MOUSE_OBJ type), `INPUT/MOUSE.BM`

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
| DEFERRED_ACTION%         | INTEGER | Post-frame file dialog (0=none, 1=save, 2=import image, 3=open DRW, 4=export selection, 5=drawer slot import, 6=flatten & save) |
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
│   ├── popup press, crash notice, theme edit
│   ├── WZ_mouse_frame                        ← raises the pressed floating window, holds the press
│   ├── held control drags, middle click, wheel over the bars, lightbox / X-sheet holds
│   ├── DOCK_handle_mouse%                    ← dock handles, dividers, moving a panel
│   ├── picker loupe / Alt eyedropper over chrome
│   ├── MOUSE_handle_gui_early%()             ← menubar, command palette, palette menu;
│   │                                            sets UI_CHROME_CLICKED% on menu clicks
│   ├── MOUSE_handle_symmetry_ctrl_click()
│   ├── MOUSE_update_draw_color(), scrollbars
│   ├── MOUSE_handle_gui_panels()             ← every panel; sets UI_CHROME_CLICKED%
│   ├── MOUSE_handle_alt_picker()
│   ├── MOUSE_handle_space_pan()
│   ├── MOUSE_handle_b3_dblclick_reset_zoom()
│   ├── MOUSE_handle_ui_autohide_restore()
│   ├── MOUSE_handle_panning()
│   ├── subtool flyout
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
Floating windows and floating dock panels stack like OS windows: `GUI/WINZ`. A hit gate asks `WZ_blocked%(id, x, y)`; the Browser's own questions are `BROWSER_owns_mouse%(x, y)` (visible AND dragging / resizing / a file being dragged / hit) and `BROWSER_active_hit%(x, y)` (purely where the pointer is). Never an inline copy: four drifted ones once let two windows grab one click. The model: `draw-zorder.md`.

### "Any native window" checks (GUI/FLOAT-PANEL)
The questions the pipeline asks of every native window go through one set, in `FPANEL_float_region%` order (the list): `FPANEL_window_at%(x, y)` (the window under the point, by each window's own active hit test), `FPANEL_window_hit%(region, x, y)`, `FPANEL_window_autohide%(region, hide)`. The wheel chain, the middle-double-click zoom reset, both pan guards and the hide-while-drawing hook use them instead of a line per window — those hand-kept lists drifted (the wheel and the zoom reset missed the Advanced Color Picker: the wheel over it zoomed the canvas). A new native window: add it to `FPANEL_float_region%` / `FPANEL_FLOAT_COUNT` and the two SELECT CASEs. Still per window: the restore-after-stroke block (Preview / Mixer / Browser honour a manually-hidden flag), `MOUSE_handle_gui_panels` routing, POINTER cursor blocks, F11 hide / show. Test: `QA/tests/windows-input-guards.sh`. The native windows are drawn by `SCREEN_render_windows` (one list for all three present paths).

### Drain-then-process pattern
`MOUSE_drain_update_state` consumes ALL queued `_MOUSEINPUT` events in a tight loop, then one processing pass runs against the final state snapshot. **Critical for performance** — processing every event individually would cause multiple draw operations per frame.

### [macOS] Trackpad gestures (INPUT/TRACKPAD, 2027-01-01)
`native/mac_trackpad.h` keeps a finger gesture (precise deltas + a phase) for DRAW, `TRK_frame` (right after the drain) moves / zooms the canvas or adds whole notches to the frame's wheel: over a panel, with a key held, in a dialog (`TRK_dialog%` in DIALOG_begin_frame's input). GLFW's view gets the event again by itself 0.5 s after the last `gj_tp_want`, so a loop of its own needs nothing. Any system: `--option QA_TRACKPAD=<file>` with lines `PAN,dx,dy` / `GLIDE,dx,dy` (the fingers are up) / `PINCH,magnification,0` / `END,0,0` / `TWICE,0,0`. **Fingers act on what is under the pointer** (`TRK_spot%`), a glide stays with what they were on (`TRK.spot`), wherever the pointer goes; a panel with nothing to scroll never passes them on to the canvas (`TRK.panel`, last branch before the canvas's in `MOUSE_handle_wheel`). Lifting fingers can count as a tap = a click: `TRK_taps` drops a press that begins in a pinch or 0.3 s after it. A pinch takes finer steps than the wheel (`TRK_step!`), two thirds of the way to each, and settles on a whole zoom (`TRK_settle`). A double-tap with two fingers (`TRK_twice`): fit, then back. **Haptic tick**: code that snaps a drag calls `TRK_snapped kind, where` in every frame it stands on something (grid, guide, smart guide, object: a new snap needs the call too), `TRK_feel` (LOOP_end) ticks when that changed; dump `TICKS n`. `NSHapticFeedbackManager` is AppKit: main thread, by `dispatch_async_f`. Settings `TRACKPAD_PAN`, `TRACKPAD_GLIDE`, `TRACKPAD_HAPTIC`. `--developer` writes every gesture to `inputs.log` (`[TRACKPAD]`: `spot` = who got it, `over` = what is under the pointer). Tests `trackpad-gestures.sh`, `trackpad-layers.sh`, `trackpad-twice.sh`.

### [macOS] Activation-gap drag recovery
For ~1–2 s after launch, until macOS finishes *activating* the app, Cocoa withholds `mouseDragged` from the window, so `_MOUSEINPUT` delivers no motion while a button is held and `_MOUSEX`/`_MOUSEY` freeze — every drag tool collapses (the classic "first stroke draws a line until you switch tools and back"). This is a QB64-PE/GLFW platform bug, not DRAW's (upstream QB64pe#774). Fix lives in `MOUSE_drain_update_state` behind `$IF MAC`: whenever a real `_MOUSEINPUT` event arrives, `_MOUSEX` is fresh, so it calibrates the viewport origin in global-cursor space; when the motion stream stalls mid-drag (button held, zero events), it sources the position from the OS global cursor (`CGEventGetLocation` via the `DRAW_global_cursor` helper in `INPUT/cursorpos.h`) instead of the frozen `_MOUSEX`. Global points→viewport pixels scale is `SCRN.displayScale% / backingScale` (`MOUSE_MAC_SCALE!`). The `$ELSE` path (Linux/Windows) is the original `_MOUSEX \ displayScale%` — unchanged.

### SUPPRESS_FRAMES%
Set to 2 by `MOUSE_force_buttons_up` / `MOUSE_cleanup_after_dialog`. Spurious button events can come 1-2 frames after a native dialog closes and the window gets the focus back. This catches them.

### DEFERRED_ACTION%
File dialogs (`_OPENFILEDIALOG$`, `_SAVEFILEDIALOG$`) block the main loop. Toolbar clicks set `MOUSE.DEFERRED_ACTION%`; the actual dialog opens in `MOUSE_input_handler_loop` after all mouse processing is complete, avoiding mid-processing state corruption.

Values: `1`=save, `2`=import image, `3`=open DRW project, `4`=export selection, `5`=drawer slot import, `6`=flatten & save

Drawer slot imports use the same deferred-dialog path: `Shift+Right Click` on a drawer slot queues action `5`, then `MOUSE_input_handler_loop` runs `DRAWER_run_deferred_action` after normal mouse processing finishes.

### Menubar Width Calculation
`MENUBAR_update_bar_geometry` subtracts toolbar width from screen width. Toolbar width:

```qb64
toolbarW% = (TB_BTN_W * scale% * TB_COLS) + (TB_BTN_PADDING * scale% * (TB_COLS - 1)) + 2
```

Always use `TB_COLS` — never hardcode the column count.

## Two presses in one frame (`MOUSE_AGAIN`)

The drains read every waiting pointer event but the pipeline sees one button state a frame. On a slow frame a release and the next press both arrive at once, so button 1 looked held all along and the second click of a double-click was lost. Both drains stop at the second press and owe the rest: `MOUSE_AGAIN` = 3 down, 2 up, 1 down, 0 nothing owed, one step a frame, and `MOUSE_late_drain` leaves the queue alone while it is set. A press more than 4 viewport px from where the button was let go (`MOUSE_again_same%`) is no double-click: the last one counts, as before. Every place that drops the button state (`MOUSE_reset_buttons`, a dialog's cleanup, the suppress paths) sets it to 0 - a new one must too. Test: `mouse-double-click-slow-frame.sh`.
