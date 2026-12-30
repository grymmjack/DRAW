# DRAW z-order: one stack for render AND input

> Whatever is visually on top must also win the click. Render order == input
> hit-test order == one z-stack. No exceptions, no hand-patches.

Tests: `zorder-hit-targets.sh`, `input-seam-regressions.sh`, `gui-float-zorder.sh`, `popup-registry.sh`.

## The tiers (`INPUT/INPUT.BI`)

| Tier | Value | Members |
|------|-------|---------|
| `ZORDER_CANVAS` | 0 | `REGION_CANVAS`, the floor: registered over the whole window right after `REGION_clear_all` |
| `ZORDER_PANEL` | 100 | Docked panels, bars, color strip, status bar |
| `ZORDER_DOCKED_WINDOW` | 199 | A native window (Preview, Browser ...) docked in a slot: above the panels, below every floating window |
| `ZORDER_FLOATING` | 200 | Floating windows; among themselves by `GUI/WINZ` |
| `ZORDER_FLYOUT` | 300 | Subtool flyout, dropdowns |
| `ZORDER_POPUP_MENU` | 500 | Popup and context menus |
| `ZORDER_MODAL_DIALOG` | 1000 | Modal windows |
| `ZORDER_COMMAND_PALETTE` | 1500 | Command palette |
| `ZORDER_TOOLTIP` | 9999 | Drawn only, never takes input |

- `REGION_hit_test%`: the highest z wins, a tie goes to the lowest region number. So over the drawing area it returns `REGION_CANVAS`, over chrome something larger.
- Most clicks are still routed by geometry tests in `INPUT/MOUSE.BM` (`*_is_over_area%`, `PREVIEW_hit_window%`). They must agree with the regions: the Browser is asked in one place, `BROWSER_owns_mouse%(x, y)` (visible, and dragging / resizing or hit) and `BROWSER_active_hit%(x, y)` (its area only). Don't write that test inline again; the copies drifted apart.
- **The pointer is the OS cursor** (`_MOUSECURSOR`, `GUI/POINTER`): it is always on top and no layer of ours. What DRAW draws around it (brush ring, spray ring, loupe) is on `SCRN.CANVAS&`.

QA: over docked chrome and the canvas the OS cursor is not in a screenshot. Tooltips are off in the QA config, so one popping up near the pointer does not change a region under test.

## Floating windows stack like OS windows (`GUI/WINZ`)

Inside the `ZORDER_FLOATING` band, every floating window has its own z:
`WZ_Z(1 TO WZ_COUNT)`: the `DP_*` ids plus `WZ_TBED` (Customize Toolbars). Higher = nearer the front.

- **Raise + capture:** `WZ_mouse_frame` (called early in `MOUSE_process_frame%`)
  a press on a floating window raises it (`WZ_raise`) and sets `WZ_CAP` until
  every button is up. Skipped while a menu / popup is open.
- **Input:** every panel hit gate (`*_is_over_area%`, `TOOLBAR_is_over_button%`,
  `LAYER_PANEL_in_bounds%`, `BROWSER_owns_mouse%`, the native-window gates in
  MOUSE.BM, `DOCK_float_*_at%`) asks `WZ_blocked%(id, x, y)`: TRUE when another
  window holds the press, or a floating window other than `id` is frontmost there.
  A new panel / window must add the same guard.
- **Render:** `DOCK_render_float_stack` draws the floating dock panels back to
  front into `SCRN.GUI&`, each whole (fill, `DOCK_render_panel_content`, frame);
  docked panels draw in their slots only (`DOCK_in_list%`). `SCREEN_render_windows`
  then draws the native windows on screen 0 in WZ order, and a dock float above an
  already-drawn native window is copied back from `SCRN.CANVAS&` (`WZ_reblit_panel`).
- **QA:** the dump has `WZ <cap> <name...>` front to back.
  Tests: `gui-float-zorder.sh`, and `dock-float-drawer-fit.sh` (a floating drawer
  is capped to `DRAWER_max_w%` / `DRAWER_content_h%` — no blank area).

## The popup registry (`GUI/POPUP-MENU`)

Every menu / popup that opens over the screen has ONE id, `POPUP_K_*` in
`GUI/POPUP-MENU.BI` (the id order is the z order), and ONE `CASE` in each of
`POPUP_k_open%`, `POPUP_k_stage%`, `POPUP_k_render`, `POPUP_k_name$`. Nothing
else may list popups by hand - ask the registry:

| Question | Function | Used by |
|---|---|---|
| a press is the menu's | `POPUP_any_open%` | `WZ_mouse_frame` raise, `DOCK_ui_busy%` (dock edges inert), `POINTER_build` (plain arrow), `PICKER_LOUPE_should_suppress%`, the reblit, the QA dump |
| take a full render path | `POPUP_blocks_partial%` | the 3 cursor-only paths of `SCREEN_render` (status-only `so_can_partial`, dirty-rect skip, `can_partial_present`) - they copy cached pixels around the pointer and leave black boxes on a popup |
| hold tooltips off | `POPUP_tips_blocked%` | `TOOLTIP_render` (all popups but the subtool flyout, which is held open with B1 and shows its buttons' tooltips) |
| draw them | `POPUP_render_top` / `POPUP_render_gui` | both full render paths; `RENDER_gui_elements` + the GUI-only path |

Stages: `POPUP_STAGE_GUI` (into `SCRN.GUI&` after the menu bar: palette menu,
subtool flyout; the menu bar draws its dropdowns itself), `POPUP_STAGE_TOP` (on
`SCRN.CANVAS&` after the GUI re-composite, scroll bars and status hints), and
`POPUP_STAGE_OWN` (drawn by its panel on its own window: Swatches). After the
windows are drawn, `POPUP_reblit_to_screen0` copies every open popup back over
them (context popups note their boxes as `POPUP_MENU_render` draws them).

**Adding a popup:** the CONST (bump `POPUP_K_COUNT`) + its four CASEs. Its Esc
close still goes in the popup block of `KEYBOARD_input_handler` (or its own
mouse handler, like `PSM_mouse%`).

Why: hand-kept lists drifted. The color strip's size menu was in 2 of 9 (covered by the strip,
black boxes, tooltips through it). QA: `popup-registry.sh` (dump `POPK <names> [partial] [tips]`).
