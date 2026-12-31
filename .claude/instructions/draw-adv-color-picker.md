# Advanced Color Picker (`GUI/ADV-COLOR-PICKER.BM` + `ACP` widget)

A Krita-style color selector: a hue **ring** + saturation/value **triangle**, a
multi-row **shade selector**, a **color-history** strip, and a right-click history
**context menu**. It is a floating, non-modal panel that mirrors the Color Mixer panel
model (render a native buffer to screen 0 at integer toolbar scale; hit-test in
viewport/canvas space).

- **State machine:** `PLANS/diagrams/GUI/ADV-COLOR-PICKER-STATES.DOT` (`.svg`/`.png`).
- **Widget (library) source + README:** `includes/QB64_GJ_LIB/ADV_COLOR_PICKER/` (submodule).

## The two-layer split (enforced architecture rule)

All picker *behavior* lives in the **library widget `ACP`** (submodule); the **DRAW
wrapper `ADVCP`** only frames it. Do not add picker logic to the wrapper.

| Layer | Owns |
|-------|------|
| `ACP` (`includes/QB64_GJ_LIB/ADV_COLOR_PICKER/ACP-*`) | ring/triangle math, shade rows, history strip, hue-neighbor markers, quantize; the widget's **own height** (`ACP_STATE.w`/`.h`); one "current color changed" event (`ACP_STATE.changed%`). Color-agnostic — knows nothing of FG/BG. |
| `ADVCP` (`GUI/ADV-COLOR-PICKER.BI/BM`) | title bar, drag, close, screen-0 blit, panel sizing from the widget, region + hit-testing, the history **context menu**, and mapping the widget's change event to the paint color. |

## Entry points (all fire action **2023** → `ADVCP_toggle`)

- View > Panels > ADVANCED COLOR PICKER, and the command palette.
- **Ctrl+Shift+M**: a dispatched binding in `INPUT/INPUT.BM` (keycode 109), not a `KEYBOARD.BM` handler.
- **Middle-click the Color Mixer organizer button**: `ORGANIZER_handle_middle_click%`.

## Region / z-order

`REGION_ADV_COLOR_PICKER = 28`, set each render with `ZORDER_FLOATING`; dock id `DP_ADVCP`. A hidden
panel registers no region, so it can't eat input.

## States (see the diagram for the full graph)

1. **HIDDEN** — `ADVCP.visible% = FALSE`; nothing rendered.
2. **VISIBLE (idle)** — `ADVCP.dragging% = FALSE`, `ADVCP.cmOpen% = FALSE`,
   `ACP_STATE.dragging% = ACP_DRAG_NONE`. Panel drawn; `ADVCP_sync_from_paint` keeps the
   wheel showing `PAINT_COLOR~&`.
3. **MOVING PANEL** — `ADVCP.dragging% = TRUE` (B1 on title bar, not the ✕); persists
   `CFG.ADV_COLOR_PICKER_X%/_Y%`, or docks (`DOCK_native_drag`).
4. **CONTEXT MENU** — `ADVCP.cmOpen% = TRUE` (B2 over the history strip); **captures all
   input** until dismissed.

**Widget interaction sub-states** (`ACP_STATE.dragging%`), entered
while VISIBLE via `ACP_input_mouse`: `ACP_DRAG_RING` (hue),
`ACP_DRAG_TRIANGLE` (S/V), `ACP_DRAG_QUANT` (the Quantize slider), `ACP_DRAG_NEIGHBOR` (drag a hue-neighbor range marker — **no
color change**, repaints shade rows). Shade-row and history-chip **clicks** also set the
color but are not sustained drags.

## Mouse dispatch order (`ADVCP_mouse_input`)

Priority matters — each stage `EXIT SUB`s:

1. Bail if not visible / auto-hidden / uninitialized.
2. **Context menu open** → route to it; any press acts on the hovered row and closes it;
   sets `MOUSE.UI_CHROME_CLICKED% = TRUE`.
3. **Active title-bar drag** (`ADVCP.dragging%`) → update `dispX/Y`, clamp, persist.
4. **Title-bar press** → the ✕ (`FPANEL_over_close%`) toggles closed; else start drag (not while Lock Layout is on).
5. **B2 over history strip** (`ACP_over_history%`) → `ADVCP_open_context_menu`.
6. The VARIATIONS row (`ADVCP_over_disclose%`: shows / hides the shade rows + history,
   `CFG.ADV_COLOR_PICKER_VARIATIONS`), then the gear.
7. Otherwise **`ACP_input_mouse`** drives ring/triangle/shades/history. If
   `ACP_STATE.changed%`, push the widget's color into `PAINT_COLOR~&` **and**
   `DRAW_COLOR~&`, clear `PAL_FG_IS_TRANSPARENT%`, mark `STATUS_NEEDS_REDRAW%`.

Coordinates: `RAW_X/Y − dispX/Y` → local, `/ renderScale!` → native, then `− ADVCP_title_h%`
before handing Y to the widget (widget space excludes the title bar).

## Color model — left = FG everywhere; **X key swaps FG/BG**

LEFT-click
anywhere in the picker sets the **foreground**; right-click is the history **context
menu**. The widget stays FG/BG-agnostic; `ADVCP.editTarget%` remains for a possible future
BG path but is effectively 0 (FG). Rick dropped right-click = BG on 2026-09-07: don't bring it back.

## Shade selector, history, context menu

- **Shade rows** are built each render by `ADVCP_apply_shade_config`
  from the preset + spreads; the widget model is
  `value = base + c·delta + shift` per HSV axis. A row-count change **reallocates the
  widget buffer and resizes the panel** — the widget's height is runtime, not a `CONST`.
- **MY COLORS and LAST USED** - DRAW's own lists (`MYC()`, `CP_COLOR_HISTORY()`, GUI/COLOR-WINDOW), copied
  into the widget each render; nothing is pushed here (`COLORMIXER_tick` calls `MYC_used`). A right-click on a
  place, or a click on the name MY COLORS and then a place, saves (`ADVCP_save_mine`). Dump `ACPS`, test
  `advcp-my-colors.sh`.
- **Names stand beside the rows** in both layouts (`ACP_STATE.sideLabelW`).
- **Context menu** (`ADVCP_open_context_menu`, `ADVCP_render_context_menu`,
  `ADVCP_context_menu_act`): **Create Palette** → `ADVCP_history_to_palette` writes the
  history to `PATHS_data$("PALETTES/CREATED/")*.gpl`, rescans, and loads it into the palette
  bar; **Clear History** → `ACP_history_clear`.

## Quantize Steps slider + the gear (2026-11-07)

- **Slider** — between the wheel and the shade rows, drawn by the widget when
  `ACP_STATE.quantBar%` (from `CFG.ADV_COLOR_PICKER_QUANTIZE_BAR%`, Settings →
  Panels → "Show Quantize Slider", default on). Left end = OFF (0), right end =
  32; drag state `ACP_DRAG_QUANT`. On `ACP_STATE.quantChanged%` the wrapper copies
  the steps into `CFG.ADV_COLOR_PICKER_QUANTIZE%`, re-syncs the wheel to the FG
  (`ACP_set_rgb ADVCP.lastSyncColor~&`, so crossing values doesn't drift the
  color) and `CONFIG_save`s when the drag ends. The paint color does not change
  until the next pick. One row (`ACP_QUANT_ROW_H` = 10 native px): the wrapper
  draws "QUANTIZE" left and the value / "OFF" right and sets
  `ACP_STATE.quantInsetL/R` from their widths; the widget draws the track between.
  The row is tucked `ACP_QUANT_TUCK` px up into the wheel's bottom padding, so the
  widget grows only 5 px: a docked picker below a bar has ~8 px to spare in the
  514px-tall QA window (`dock-native-advcolorpicker.sh` "below the editbar").
  Two rows (+27 px) or an untucked row (+14 px) pushed it off screen.
  Every widget drag keeps feeding `ADVCP_mouse_input` outside the panel
  (`ACP_STATE.dragging% <> ACP_DRAG_NONE` in the MOUSE.BM gate).
- **Gear** — 11x11 native px at the top right of the body, under the title bar
  (`ADVCP_gear_rect` / `ADVCP_over_gear%` / `ADVCP_draw_gear`), fires action
  **2029** "Advanced Color Picker Settings" → `SETTINGS_open_at
  SETTINGS_TAB_PANELS, "Advanced Color Picker"`.
- **`SETTINGS_open_at tab, section`** (`GUI/SETTINGS.BM`) opens Settings on a tab
  scrolled so a section is at the top. A tab renderer calls
  `SETTINGS_jump_mark "<header>", y% - startY%` just before that section's
  `SW_draw_section_header`; the markup page needs the same jump (`SETUX_jumps$`).
- **QA:** `ACPQ <track x y w h> <steps> <gear x y w h>` in the dock dump;
  `<dump>.settings` = `SETTINGS <tab> <scrollY> <section y> <section>` while
  Settings is drawn (CRLF line end). Test: `QA/tests/gui-advcp-quantize-gear.sh`.

## Persistence + config

The `CFG.ADV_COLOR_PICKER_*` fields (commented in `CFG/CONFIG.BI`) persist to `DRAW.cfg`: visibility, place,
scale, the shade rows, quantize steps + bar, ring thickness, hue neighbors, history, VARIATIONS, background.

**Standing rule:** every picker option lives in the **Settings dialog** (Settings → PANELS
→ Advanced Color Picker), mirroring Krita's config tabs — **not** a separate config panel.
Add new options there, and follow gotcha #15 discipline (reset any new tool/panel state in
all three document-creation paths) for any new stateful field.

## Gotchas

- **Widget owns height.** Never hard-code the panel height; read `ACP_STATE.h` and let
  `ADVCP_apply_shade_config` resize `panelImg`/`dispH` when the line count changes.
- **`sync_from_paint` one-way.** `ADVCP_sync_from_paint` pulls `PAINT_COLOR~&`
  into the widget; a widget-driven change pushes back out in `ADVCP_mouse_input`. Don't add
  a second sync path or you'll fight the drag.
- **`UI_CHROME_CLICKED%` discipline.** Context-menu and history-strip presses set it so the
  release frame doesn't fire a spurious history save (per project gotcha #5).
- **Neighbor drag ≠ color change.** `ACP_DRAG_NEIGHBOR` changes only the shade range;
  `ADVCP_mouse_input` force-repaints (`SCENE_DIRTY%`) without touching the paint color.

## Antialiased wheel (2026-11-17)

The ring, triangle and markers are drawn with edge coverage, always (UI chrome):
`ACP_build_ring` - alpha = (ro - d + 0.5) + (d - ri + 0.5) - 1 from each pixel centre;
`ACP_build_triangle` - fill alpha = inside distance to the nearest edge + 0.5
(`ACP_edge_in!`), with the 1px black outline built in (1 - distance to the nearest edge
segment, `ACP_seg_dist!`) - the old `LINE` outline in `ACP_render_all` is gone; both written
straight-alpha with `_DONTBLEND` onto their clear images. Hit tests are unchanged.

**Markers** (Rick 2026-12-29: "circle indicators look bad"): the wrapper sets `ACP_STATE.hostMarks%`, so
`ACP_render_all` leaves them out, and calls `ACP_draw_markers` on screen 0 AFTER `HSC_put`: in the native
picture their soft edges were scaled up to blocks. `ACP_marker n` = place, radius, color (0 hue, 1 / 2 its
neighbors, 3 the triangle's); `ACP_dot` draws one (dark line, white ring, dark line, the color itself inside)
on a whole pixel, so it is symmetric. It sets `_SOURCE` for its `POINT` (the old bands forgot to and blended
with another picture). Dump `ACPM n x y r` (window px), test `adv-picker-markers.sh`.
