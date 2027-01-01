# DRAW — UI: menus, commands, toolbar, organizer, bars, panels

Windows and boxes: `draw-windows.md`. Docking: `draw-docking.md`. UX forms: `draw-gui-sdk.md`.

---

## Menu Bar (`GUI/MENUBAR.BI` / `GUI/MENUBAR.BM`)

Root menus in order: FILE, EDIT, VIEW, SELECT, TOOLS, BRUSH, LAYER, PALETTE, IMAGE, EFFECTS, AI, ANIM, HELP, AUDIO. AI is registered only when `CFG.AI_ENABLED` is on, and a workspace can hide roots (`MENU_ROOT_REMAP`), so a root's index is not fixed. `MENUBAR_rebuild` is called when the flag is toggled, so the menu appears / disappears at once.

The item table starts at `MENU_MAX_ITEMS` and grows by itself (`REDIM _PRESERVE`): a fixed cap overflowed three times, and an overflow was a silently missing menu entry.

- **A tap on ALT does not open the menu bar** (switched off 2026-03-16, 1b23920e: it got in the way of Alt+click color picking, and of macOS - Rick, 2026-12-29: leave it off); no key opens it, a click does
- **Keyboard nav (`kbActive%`)**: Arrow keys navigate items. When `kbActive% = TRUE`, mouse hover is ignored until mouse actually moves.
- **Recent files submenu**: Cascading submenu for action ID 213. Right arrow opens, Left/Escape closes.
- **Status bar = parts** (`STATUS_cell kind, long$, short$` in `STATUS_render`, `STC_*`): add a part there, a click's list in `STATUS_cell_menu`, its tip in `STATUS_cell_tip$`. X Y keeps its width with the pointer off the canvas, or ZOOM would move away from the click. Dump `STC`, test `status-parts.sh`.
- **Tooltip texts keep the form** `"m - MOVE - Position ..."` / `"ALT clones."`: `TIP_split` takes name, keys and text apart, `TIP_mark$` + `TIP_text_put` draw the keys as caps (`TIP_keycap%`, the help card's too). User data (a layer's name, a note, code) is shown as it is. Test `tooltip-parts.sh`.
- **A menu's keys start at one x**: `MENU_KEY_W`, set by whoever measures the rows (`POPUP_level_width%`, `MENUBAR_rows_w%`) right before they are drawn; color `MENU_SUB_KEY_FG`. Test `menu-key-column.sh`.
- **Every menu has one look and one set of keys**: the shared painter `MENU_row_draw` / `MENU_row_mark` / `MENU_row_rule` (GUI/POPUP-MENU.BM), theme keys `MENU_SUB_*` (+ `MENU_SUB_mark`, `MENU_SUB_delete_fg`). **The menu bar is one row table**: `MENUBAR_rows lv` fills `MENU_ROW()` for a level (0 the dropdown, 1 its second menu, 2 the menu beside that = PREVIEW > RECENT, 3 `MENU_LV_MORE` the `>>` list), and drawing, hit test (`MENUBAR_row_at%`), clicks and keys (`MENUBAR_row_run lv, r, byKey`) all read it - a new second menu is a kind in `MENUBAR_fly_kind%` + its rows, never a copy of the code. Rows with a checkbox stay open when clicked (`MENUBAR_row_stays%` lists the exceptions); one of several = `MENUBAR_is_round%`. **Popups**: `POPUP_MENU_add` with `POPUP_box%(on)` (on / off, stays open) or `POPUP_round%(on)`, second menus between `POPUP_MENU_sub_begin` and `_sub_end`, `POPUP_MENU_rule`, `POPUP_MENU_FLAG_CAPTION`; keys `POPUP_keys%` / `POPUP_key%`; Enter becomes a click on the lit row in the next mouse frame. Menus with rows of their own (palette list, Swatches, Color Picker) read keys through `MENU_key_is$` and hold the lit row with `MENU_kb_take` / `MENU_kb_has%` until the mouse moves by more than 2 px. `MENU_has_keys%`: no key is a shortcut while a menu is open - a new menu goes in there. QA: `QA/menu-lib.sh` (`MROW` lines: `mn_open`, `mn_row LEVEL NAME`, `mn_hover`, `mn_click`, `mn_lit`), `dk_menu_sub` / `dk_pick` / `dk_lpmenu_show` open the second menu a row is in, `dk_mb_close`; tests `menu-bar-keys.sh`, `menu-popup-keys.sh`.
- **View → Panels** (Rick 2026-11-23, "the view menu is so large it's requiring scrolling"): every panel's show / hide is a checked row in the generic category flyout `PANELS` (`MENUBAR_view_panel label, hotkey, act, catPn` = `MENUBAR_register_submenu_child` + `MENUBAR_last_checkbox`). Add a new panel's toggle there, not to View's own list. A flyout row cannot open a flyout, so the hand-coded PREVIEW WINDOW ▶ menu (2012) stays in View and PANELS carries the plain show / hide (434). CANVAS RECORDING... (2710) is not a panel and stays in View too. The generic flyout's width includes the hotkey column (it was label-only, so long labels ran into hotkeys). QA dump `MENUG x y w h <id:checked>...` (the open flyout, `DOCK_dump_write`); test `view-menu-panels.sh`.
- **Dynamic state sync**: `MENUBAR_update_checkboxes` syncs checkboxes from live state (grid, snap, tool visibility, undo/redo availability, recent files).
- **Click dispatch**: `MENUBAR_handle_click` → `CMD_execute_action(item.actionId)`

---

## Command System (`GUI/COMMAND.BI` / `GUI/COMMAND.BM`)

`CMD_execute_action(action_id%)` is the one dispatcher for every action (menus, keys, command palette, toolbar clicks, Actions). The big `SELECT CASE` is in `CMD_execute_action_run`; it hands whole ranges to their modules (`ANIM_*`, `TM_action`, `VECM_*`, ...).

**The list of actions is the code**: `CMD_init` registers name, key, category and id. Free ids: `python3 DEV/check-action-ids.py --free 20`. A duplicate `CASE` is silent dead code (CLAUDE.md gotcha 17); `make` fails on one.

### Command Palette

Opened with Ctrl+Shift+P. Fuzzy search (`CMD_fuzzy_match%`) checks characters appear in order. Keyboard navigation: up/down/page. Mouse click to execute.

---

## Toolbar (`GUI/TOOLBAR.BI` / `GUI/TOOLBAR.BM`)

4 columns, `TB_ROWS` 10 rows, `TB_TOTAL` 41 slots: 4 x 8 buttons, a divider, 4 x 2 buttons. Every slot's place comes from `TB_SLOT_X` / `TB_SLOT_Y`; what is in it from the button list (`draw-toolbar-editor.md`: the user and a workspace can change it). `TOOLBAR_BUTTON_ORDER` maps position → icon, `TOOLBAR_BUTTON_TO_TOOL` position → tool.

The default order (left→right):

```
Row 0: Move          | Pan            | Zoom           | Crop
Row 1: Select Rect   | Select Free    | Select Poly    | Select Ellipse
Row 2: Select Wand   | Picker         | Text           | Eraser
Row 3: Dot           | Brush          | Spray          | Fill
Row 4: Line          | Polygon        | Polygon Fill   | Save
Row 5: Code Export   | Rect           | Rect Filled    | Export Sel
Row 6: Help          | Ellipse        | Ellipse Fill   | Open
Row 7: Direct Select | Slice          | Transparency   | Warp
       (divider)
Row 8: Clone         | Heal           | Dodge          | Burn
Row 9: Sharpen       | Blur           | Pixelate       | Scramble
```

Rows 8 and 9 are commands (`TB_CMD_BASE` + action id, `draw-retouch.md`), not tools of their own.

Icon PNGs: `ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/*.png`

### Active Button Indicator

1. Filled rect (`LINE ... BF`) in `THEME.TOOLBAR_btn_overlay~&` over the whole button
2. Four non-overlapping border rects in `THEME.TOOLBAR_btn_stroke~&`

Four-rect approach (not `LINE ... B`) avoids double alpha-compositing at corners.

### Marquee Variant Tracking

All 5 marquee variants set `CURRENT_TOOL% = TOOL_MARQUEE` but `MARQUEE.VARIANT` stores which variant (`TOOL_SELECT_*`). The toolbar checks `MARQUEE.VARIANT` when highlighting the active button. Set it in every activation path (toolbar, keyboard, command).

Each variant maps to a distinct cursor via `POINTER_marquee_cursor_for_variant%`:
`TOOL_SELECT_RECT`→13, `_FREE`→14, `_POLY`→15, `_ELLIPSE`→16, `_WAND`→11, fallback→5

---

## Organizer Panel (`GUI/ORGANIZER.BI` / `GUI/ORGANIZER.BM`)

A 4×3 grid of widgets beneath the toolbar (it has a flat and a split layout too, when docked elsewhere):

```
Row 0: [COLOR MIXER]   [OPACITY]   [BRUSH SIZE]    [PATTERN MODE]
Row 1: [PALETTE OPS]   [  "    ]   [    "     ]    [GRADIENT MODE]
Row 2: [SYMMETRY MODE] [GRID VIS]  [GRID SNAP]     [COLOR MODE]
```

OPACITY and BRUSH SIZE are two rows high. The wheel over a widget steps it: brush size its 4 presets, palette ops on / off, symmetry its 4 states, grid visibility its modes (must call `GRID_draw`), grid snap + alignment.

Each widget has up to 4 state images loaded from the theme directory. Icon filenames in code must exactly match filenames on disk.

## Drawer Panel (`GUI/DRAWER.BI` / `GUI/DRAWER.BM`)

`DRAWER_SLOT_COUNT` 96 slots a mode, 3 columns × 10 rows seen at once in the classic layout (`DRAWER_GRID_COLS` / `_ROWS`, up to `DRAWER_MAX_COLS` 6 when wider), the rest by scrolling. Three modes: Brush, Pattern, Gradient. Keys and clicks: SHORTCUTS.md, "Drawer". An import (Shift+Right Click) is queued as a deferred dialog (`DRAWER_queue_slot_import`).

Brush drawer slots load into the custom brush pipeline. Pattern and gradient drawers switch `DRAWER.paintMode%` for the active drawing tools.

The drawer context menu uses `POPUP_MENU_*` helpers and has mode-specific actions plus drawer-set management: load `.dset`, save `.dset`, clear active set, explore folder, **Load Images** (batch-import images into consecutive slots), and gradient editing when in gradient mode.

## Preview Window (`GUI/PREVIEW.BI` / `GUI/PREVIEW.BM`)

Floating live preview panel toggled with `F4` / action ID `434`.

- Title-bar drag to move
- Resize handle in the bottom-right corner
- Independent wheel zoom and pan when follow-pointer is off
- Follow-pointer checkbox lives in the title bar and persists to config
- Minimize/close buttons live in the title bar
- Position is clamped to the current work area so the window stays recoverable
- **Two modes**: `PREVIEW_MODE_FOLLOW` (0) = canvas magnifier tracking pointer, `PREVIEW_MODE_FLOAT` (1) = display a loaded image file
- **Bin Quick Look**: When enabled (`CFG.PREVIEW_BIN_QUICK_LOOK%`), hovering a drawer slot shows its brush/pattern/gradient content in the preview pane; managed by `binQuickLookActive%`, `binQuickLookSlot%`, `binQuickLookImg&`
- **Color Picking**: When enabled (`CFG.PREVIEW_COLOR_PICK%`), Alt+click inside the preview samples FG color, Alt+right-click samples BG; dispatched by `PREVIEW_pick_color_at`
- **View box** (R4-36, Rick 2026-12-07, "like photoshop navigator"): in FOLLOW mode `PREVIEW_render` records the pane's mapping (`PREVIEW.mapSX/SY/KX/KY/CX/CY`: canvas x = mapSX + (pane x - mapCX) / mapKX) and `PREVIEW_draw_view_box` outlines `PREVIEW_view_rect%` - the canvas view (`ZOOM_viewport_rect` through the canvas's draw origin, clamped to the canvas; none when all of it is in view) - in `THEME.PREVIEW_view_outline~&` (alpha 0 = none; cfg `PREVIEW_VIEW_BOX`, right-click VIEW BOX). A left press on the box (`PREVIEW_nav_start%`, before the pane's own pan) drags it: `PREVIEW_nav_move` re-centres the canvas view with `ZOOM_center_on`, keeping the grab point's offset. Not drawn for a Quick Look, a floating image or the Animation frame view. QA dump `PVVB drawn x1 y1 x2 y2 (viewport px) cx1 cy1 cx2 cy2 (canvas) dragging cfg`; test `preview-view-box.sh`.
- **Recent Preview Images**: Up to 10 recently loaded floating images tracked via `RECENT_PREVIEW_FILES()` / `RECENT_PREVIEW_COUNT%`; managed by `RECENT_PREVIEW_add_file` / `RECENT_PREVIEW_clear`
- **VIEW > PREVIEW WINDOW** is a kind of the one row table (*Menu Bar* above): actions 2012-2020, state in `MENU_BAR.pvw*` / `MENU_BAR.pvwRecent*`.

---

## Floating panel look (`GUI/FLOAT-PANEL.BI` / `GUI/FLOAT-PANEL.BM`)

Hand-drawn floating panels (3D Color Space, Pen Pressure) must look like the Color Mixer. `FPANEL_*` holds that look in one place: the themed UI font (`THEME.GLOBAL_FONT_*`, loaded once, shared) and the mixer's geometry, derived from the font height exactly like `CP_THEME_scale_geometry` (`FPANEL.titleH/rowH/sliderH/gap/section/pad`). The drawing helpers mirror the CP library's renderers and use `THEME.CP_*` colors: `FPANEL_title_bar` (close box with hover), `FPANEL_chip` (posterize-chip states), `FPANEL_track` (slider well + fill + thumb) and `FPANEL_checkbox`.

- Wrap panel drawing in `oldFont& = FPANEL_begin&` … `_FONT oldFont&`. Never draw panel text with `_FONT 8`, which is the blocky built-in font the mixer doesn't use.
- Derive layout from `FPANEL.*`, never fixed pixel constants (see `PENP_layout`), so a theme font change re-flows the panel.
- Library widgets take the font via their own hook; for example, `C3D_set_font FPANEL.font&` resizes the C3D rows to fit it.
- **One title bar everywhere.** The Advanced Color Picker and the Preview window use `FPANEL_title_bar` too: `ADVCP_title_h%` and `PREVIEW_title_h%` return `FPANEL.titleH`, so `THEME.PREVIEW_title_height%`/`button_*` no longer drive the Preview. The Preview adds a minimize box (one `titleH` square left of the close box) and its FP/CP `FPANEL_checkbox` after the title (`PREVIEW_cb_x%`/`PREVIEW_cb_w%`). The close button everywhere is the drawn cross `FPANEL_close_icon`, and the Color Mixer's comes from the same cross in `CP_RENDER_title_bar`.
- **One width.** The color / pen panels share `FPANEL_panel_w%`, which is the Color Mixer's CP `dialogW`. The ACP wheel, the C3D widget (inside `pad`) and `PENP.panelW` are all sized from it.

**Placement (snap + no overlap).** The floating windows run their title-bar drag through `FPANEL_place` (= `LAY_place` in `QB64_GJ_LIB/LAYOUT` over `FPANEL_obstacles`, the other shown windows; see `draw-layout.md`). `FPANEL_float_region%` lists them: Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control, Browser, Preview, Customize Toolbars, Animation, Swatches.

- **Snapping.** Edges snap within `FPANEL_SNAP` (6 viewport px), and the nearest target wins. Targets are: butting against another floating window's side, top or bottom (when the rows or columns overlap, or come within the snap distance); lining up with any other window's left, right, top or bottom edge, wherever it is; and the work-area chrome edges.
- **No overlap.** A spot that overlaps another floating window is replaced by the nearest free spot, whose edges touch an obstacle or the work area, so a dragged window slides along what it hits. If nothing is free, it keeps its previous spot when that is free, else the nearest spot inside the work area (over another window, never over the docks). A window too big for an axis keeps its top-left edge in.
- **Where the rects come from.** Other windows' rectangles are read from `REGION_BOUNDS_TABLE`. Input runs before the next render, so it holds last frame's footprints, and hidden windows never block.
- **Drag pattern.** Remember prev x/y → set desired → own clamp → `FPANEL_place` → own clamp. Each window's clamp (`*_clamp_to_work_area`, `TBED_clamp`) keeps its own work area and ends in one `LAY_clamp` (inside, moved only as far as needed; too big pins the top-left; a minimized Preview only needs its title bar to fit).
- **Opening.** The four color/pen panels also call `FPANEL_place` when toggled open.
- **Startup + work-area changes.** `FPANEL_settle`, after each rendered frame in `DRAW.BAS`, runs on the first frame (pulls apart windows restored from overlapping saved positions) and again whenever the work area changes (a dock column grows, the window is resized): any floating window that overlaps another or sits outside the work area moves to the nearest free spot. Docked windows are skipped (their slot is outside the work area). Test: `dock-float-workarea`.
- **Adding a floating window.** Add it to `FPANEL_float_region%`, `FPANEL_get_pos` and `FPANEL_set_pos`, and bump `FPANEL_FLOAT_COUNT`.
- **Not covered.** Resizing (Preview, Image Browser) is not constrained.

---

## Edit Bar (`GUI/EDITBAR.BI` / `GUI/EDITBAR.BM`)

Vertical icon bar that mirrors Edit menu actions as clickable icon buttons. Dockable LEFT (adjacent to layers panel) or RIGHT (adjacent to toolbox/drawer). Toggle with F5 or action ID 435.

- **32 slots**: 25 action icons + 7 dividers. Shown and docked LEFT by default
- **Groups**: History (Undo/Redo) | Clipboard (Cut/Copy/CopyMerged/Paste/PasteInPlace) | Layer ops (CutToLayer/CopyToLayer) | Clear | Fill/Stroke (FillFG/FillBG/StrokeSelection) | Quick transforms (FlipH/FlipV/Scale-/Scale+/RotateCW/RotateCCW) | Smart Guides (Enable/Snap) | Pixel Perfect | Flip Canvas (H/V)
- **Config**: `EDIT_BAR_VISIBLE%`, `EDIT_BAR_DOCK_POSITION$` ("LEFT"/"RIGHT")
- **Theme fields**: `EDIT_BAR_WIDTH%`, `EDIT_BAR_*_BORDER_WIDTH%`, `EDIT_BAR_ICON_PADDING%`, `EDIT_BAR_DISABLED_ALPHA%`, plus 20 `EDIT_BAR_ICON_*$` filename strings and color fields (`EDIT_BAR_BG~&`, `EDIT_BAR_HOVER~&`, `EDIT_BAR_BORDER*~&`)
- **Icon dir**: `ASSETS/THEMES/DEFAULT/IMAGES/EDITBAR/*.png`

### Disabled Icon Dimming

When an action is unavailable (e.g., Undo when history is empty, Paste when clipboard is empty), the icon is rendered with reduced alpha (`EDIT_BAR_DISABLED_ALPHA%`). The button is visually dimmed and unclickable, providing clear feedback about which actions are currently enabled.

### Lazy Icon Loading (Critical Pattern)

Icons are loaded in `EDITBAR_load_icons`, called on **first render** — NOT in `EDITBAR_init`. This is mandatory because `EDITBAR_init` runs inside `SCREEN_init` (called inline from `SCREEN.BI`), but `THEME.BI`, later in `_ALL.BI`, sets the compiled-in icon filenames **after** `SCREEN_init` executes. Reading `THEME.EDIT_BAR_ICON_*$` in init returns empty strings, causing `_LOADIMAGE` to receive a bare directory path and crash with `std::bad_alloc`.

The `iconsLoaded%` flag guards one-time loading in `EDITBAR_render`:

```qb64
IF NOT EDIT_BAR.iconsLoaded% THEN
    EDITBAR_load_icons
END IF
```

### Auto-Hide Visibility Pattern

`EDITBAR_init` follows the `PREVIEW_init` pattern: it sets `showEditBar% = FALSE` + `editBarManuallyHidden% = TRUE`, only clearing `ManuallyHidden` when config says visible. Without this, the auto-hide restore logic makes the panel visible on the first frame.

---

## Advanced Bar (`GUI/ADVANCEDBAR.BI` / `GUI/ADVANCEDBAR.BM`)

Vertical bar of toggles. Dockable LEFT or RIGHT, on its own (default: shown, RIGHT). Toggle with Shift+F5 or action ID 449.

- **30 slots** (`ADVBAR_TOTAL_SLOTS`): 24 icons + 6 dividers. Groups: panels (434, 435), character tools (2050, 2053, 2054), grid / fill (440, 907-909), assists (607, 414, 2020), reference image (1501-1504), align (1901-1906), distribute (1907, 1908). A workspace's `[ADVANCED_BAR] BUTTONS=` picks which show (`draw-workspaces.md`)
- **Config**: `ADV_BAR_VISIBLE%`, `ADV_BAR_DOCK_POSITION$` ("LEFT"/"RIGHT")
- **Theme fields**: `ADV_BAR_WIDTH%`, `ADV_BAR_*_BORDER_WIDTH%`, `ADV_BAR_ICON_PADDING%`, plus 26 `ADV_BAR_ICON_*$` filename strings and color fields (`ADV_BAR_BG~&`, `ADV_BAR_HOVER~&`, `ADV_BAR_BORDER*~&`)
- **Icon dir**: `ASSETS/THEMES/DEFAULT/IMAGES/ADVANCEDBAR/*.png`
- **Disabled dimming**: Unavailable toggles render with reduced alpha and are unclickable
- **Lazy icon loading**: Same pattern as EditBar — `ADVBAR_load_icons` on first render, not init
- **Auto-hide visibility**: Same `PREVIEW_init` pattern as EditBar

---

## Help card (`GUI/HELP-CARD.BI` / `GUI/HELP-CARD.BM`, prefix `HCARD_`)

A gesture reference that is **not** a tooltip: docked to an edge of the canvas work area
(`CFG.HELP_CARD_EDGE`: 0 bottom — just above the palette strip —, 1 top, 2 left, 3 right),
colored gradient header, 2-column table of rows drawn as keycaps + a 9x13 mouse glyph
(pressed button / wheel / drag arrow / "2x"). Cards: `HCARD_PALOPS` (hover the strip in Palette
Ops) and `HCARD_CYCLE` (same, while `PCYC.ENABLED`): cycling gestures + live hovered-range line +
band legend. Key names come from the live binding (`HCARD_key_for_action$`, follows rebinds).
- `HCARD_update` runs right after `TOOLTIP_update` (DRAW.BAS); the idle block keeps frames live
  while the delay counts (`HCARD.WANT <> NONE AND SHOWN = NONE`). Show/hide sets `SCENE_DIRTY`
  (the card sits over the canvas).
- `HCARD_render SCRN.CANVAS&` is called right before **each** of the 3 `TOOLTIP_render` sites,
  `HCARD_reblit_to_screen0` before each `TOOLTIP_reblit_to_screen0` (above floating panels).
- Config: `HELP_CARD_ENABLED`, `HELP_CARD_EDGE` (BOTTOM/TOP/LEFT/RIGHT), `HELP_CARD_DELAY`;
  Settings → General → Cursors & Tooltips. QA: `palette-ops-help-card.sh`, `-top.sh`.
- Adding a card: a `HCARD_*` const, rows in `HCARD_build`, a want-rule in `HCARD_update`.

## Text in a box: centred by its ink (Rick 2026-12-06)

Rick: "if there is 2px padding on the top it should have 2px padding on the bottom, same for left
and right - it must be consistent." Centring by the font's line height
(`y + (h - _UFONTHEIGHT) \ 2`) does not do that: the font keeps space above its capitals, so Tiny5
sat 4 rows from the top and 8 from the bottom of Settings' 18 px boxes. Use the ink helpers in
`GUI/DIALOG.BM` for every text drawn inside a box (buttons, toggles, fields, drop-downs, list rows):

| Helper | Gives |
|---|---|
| `DIALOG_ink_y%(boxY, rows)` | the `_UPRINTSTRING` y that puts the capitals in the middle of `rows` rows. `LINE (x, y)-(x2, y + h)` covers **h + 1** rows. |
| `DIALOG_ink_x%(boxX, cols, text$)` | the x that centres `text$`'s ink (side bearings left out). Pass the text uppercased. |
| `DIALOG_ink_w%(text$)` | its inked width |
| `DIALOG_ink_left%(boxX)` | left-aligned box text: `DIALOG_TEXT_PAD` (7) empty columns after the border - the same as a TEXT_INPUT field's |
| `SW_text_y%(y)` | a Settings row label / its box's text (one line for both) |

`DIALOG_ink_measure` prints the current font's capitals into a scratch image once per font
(`DIALOG_INK_TOP/H/LEAD/TRAIL`; keyed by handle + size, so a reused handle is caught). Fonts differ
per theme - `ASSETS/THEMES/DEFAULT/FONTS/Tiny5-Regular.ttf` puts the capitals 2 rows below the
`_UPRINTSTRING` y, the fallback `ASSETS/FONTS/` copy 6 - so never hard-code an offset. Exact
symmetry needs an even spare: rows - ink height (Tiny5's capitals are 5 rows: odd box rows) and,
across, cols - ink width (`EXPL_fit_w%` widens a button by one when it isn't). TEXT_INPUT
(QB64_GJ_LIB) does the same for `_PRINTSTRING` in `TI__ink_y%`, so a field's text sits in the
middle of any height.

Icons are centred the same way, by the pixels they draw, not their image size. An icon whose drawn height is even can't sit exactly
in an odd box - it is a row off; redraw it an odd number of pixels tall to fix that. Text that
means "not set" (CURRENT, NONE, CLEAR) uses `DIALOG_toggle_fg`, never `DIALOG_field_hint_fg`
(Rick: "purple, I can barely see it").

## Dialog title bar [x] (`GUI/DIALOG`, Rick 2026-12-12)

Every `DIALOG_` dialog has a close box: `DIALOG_draw_frame` draws it (`DIALOG_draw_close`,
the floating windows' drawn cross, red box on hover) and `DIALOG_poll_mouse` takes its
click as Esc - `ctx.closed = TRUE: ctx.done = TRUE: ctx.result = FALSE` - before the
title-bar drag starts. Dialogs need nothing of their own; one whose Esc means more than
Cancel reads `ctx.closed` (Save Your Workspace: skip). A frame whose loop reads no mouse
(the EXTRACTING... progress) sets `ctx.noClose` around its `DIALOG_draw_frame`.
QA: `<dump>.dialog` (`DLG 1 x y w h titleH noClose` / `DLG 0 closed result`, viewport px;
`DIALOG_qa_dump`), test `dialog-close-x.sh`. The QB64_GJ_LIB dialogs (file dialog,
message box, color picker) have their own [x].

## Settings Dialog (`GUI/SETTINGS.BI` / `GUI/SETTINGS.BM` / `GUI/SETTINGS-TABS.BM` / `GUI/SETTINGS-WIDGETS.BM`)

Opened with `Ctrl+,` (action ID `ACTION_SETTINGS = 2100`): a modal window, tabs at the left, the tab's page at the right.

15 tabs, `SETTINGS_TAB_*` in `GUI/SETTINGS.BI`: GENERAL, GRID, PALETTE, PANELS, AUDIO, FONTS, APPEARANCE, COLORS (id 14, shown here), DIRS, BROWSER, ANIMATION, PEN, TEXTMODE, CODE, VECTOR. **A page is markup**, `ASSETS/UI/settings-<page>.html`, its inputs named for cfg keys: a new setting goes there (`draw-gui-sdk.md`, "Settings tabs in markup"). `SETTINGS-TABS.BM` / `SETTINGS-WIDGETS.BM` hold the BASIC pages, the fallback.

### Architecture

- **Shadow config**: on open, `CFG` is copied to `SETTINGS_CFG` and every edit changes the copy. OK / Apply write it back, Cancel drops it. `pendingChanges` turns the Apply button on.

## Layers panel

**Marks at the right of a row** (`GUI/LAYER-MARKS.BI`, `LMK_`): `LMK_plan` places them from the right, says where the name ends (`LMK_LEFT`) and drops the telling ones first when the panel is narrow; `LMK_draw`; `LMK_at%` for clicks + tooltips. Pictures `IMAGES/LAYERS/layer-type-*.png`, `layer-icon-*.png`, `layer-blend-*.png`; letters until one exists. **A new mark goes there, not in `LAYERS.BM`.** Dump `LMARK` / `LNAME`, `lm_at ROW WHAT` in `QA/dock-lib.sh`, QA `layer-marks.sh`.

**Rows** are `LAYER_ROW_H%` tall, never less than `LAYER_ROW_HEIGHT_MIN`. **The list's extent is `LAYER_LIST_top_off%` / `LAYER_LIST_bot_off%`** (header / button bar + the layer bar on its side), never the raw theme heights.

**Thumbnails** (`CFG.LAYER_THUMBNAILS%` 0-3; what they show `CFG.LAYER_THUMB_FIT%` 0 content / 1 canvas; `CFG.LAYER_THUMB_MIN_CROP%`): `LAYER_PANEL_thumb` draws the current frame's cell cropped to the layer's content box (`LAYER_PANEL_thumb_box`: a row is `_MEMGET` into a string and compared with a zero row, only differing rows go pixel by pixel). The boxes are cached per layer in `LAYER_THUMB_BOXES`, keyed on `LAYER_THUMB_GEN`, which history commit / undo / redo / clear bump. Right-click a thumbnail: its own menu (`LAYER_PANEL_thumb_pick`). Ctrl+click = Selection from Layer, Ctrl+Shift+click = add / take out (`LAYER_PANEL_thumb_select`, `LAYER_alpha_mask&` + `SELECTION_merge_mask`; which layers are in: `LAYER_SEL_FROM`, valid while `LAYER_SEL_holds%`).

**Layer bar** (`CFG.LAYER_PANEL_BAR%` 0 off / 1 top / 2 bottom, `LAYER_BAR_*` in LAYERS.BM): blend dropdown, eye, lock (opacity lock on all but the current), opacity slider; digits 501-510 go to the layer while `LAYER_BAR_hot%`. Actions 740-743. QA pins it off. Dumps `LPBAR`, `LPBPOP(R)`, `LPSEL`, `LPTHUMB`, `LPMENU(R)`, `LPGEO <list top> <row> <list bottom>`.

In a QA test, an on / off row leaves its menu open: press Esc after it (`dk_menu_shut` in `QA/dock-lib.sh`).

## UX controls in panels that draw their own lists (`GUI/PANEL-UX`, `PUX_`)

A panel keeps its own list, layout and click code; its buttons, boxes and sliders are a UX form.

- **A flowing form** (HISTORY, ACTIONS, INSPECTOR, CHARACTER MAP, SWATCHES, 3D COLOR SPACE, the command palette): `PUX_form id, body$` every render (made again only when the body or the theme changed), `PUX_put` for what changes (`{NAME}` in the body), `PUX_draw`, `PUX_box` for the dump and hit tests. Clicks come to `PUX_event`.
- **Placed controls** (ANIMATION, LAYERS, MYPAINT, BRUSH PALETTE, DRAW STRING, Tool Options, Text bar, WORKFLOW, lightbox bar, MODEM PREVIEW): `PUX_at_begin id, x, y`, the controls at the px the click code knows, `PUX_at_draw w, h`. `FPANEL_chip` / `ANIMP_chip` / `FPANEL_checkbox` go into the open form by themselves; `PUX_ink_*` = a picture or text on top. These forms only look: the panel's own click code acts.
- What changes every frame (a playing seek bar, a time) is drawn on top, not in the form: a changed value lays the form out again.
- Hover: `PUX_over%` says whether the pointer is on the panel with nothing in front; a loop of its own (MODEM PREVIEW) passes `hot`.
- A button's border next to a dock seam reads as a double seam (`dk_seams` fails): `PUX_AT_BAR = 2`.
- **A new user** needs an id (its `DP_*`, else one past `DP_COUNT` in `GUI/PANEL-UX.BI`), its line in `PUX_over%` and, for a flowing form, a `CASE` in `PUX_event`. Placed controls: `PUX_at_btn` / `_field` / `_check` / `_track` / `_meter` / `_menu` / `_pic`. The class names `.r .c .x .h .l .v .p .s .b` belong to `TXP_css$`: don't use them again. Test `panel-ux.sh`.
- A control whose place moves only with the layout is cheap; one whose place is in the body and moves with the mouse makes the form again each time - use a value.

## A dimmed menu row says why

`MENU_ITEMS(i%).enabled%` is set in `MENUBAR_update_checkboxes`. When the reason is not plain from the row's name, `MENUBAR_why$(action)` (GUI/MENUBAR.BM) returns it as `REASON` + `CHR$(10)` + `HOW TO GET IT`: the status bar shows the first line, the tooltip (`TOOLTIP_SRC_MENU`, `MENUBAR_tip%`) both. VIEW > PANELS > 3D ... CODE use `LPP_page_why$`. Test `menu-dim-why.sh`.

A row that makes a kind of layer, or turns one into it, shows that kind's picture in the gutter: `MENU_row_icon` (GUI/POPUP-MENU.BM, menu bar and right-click menus) draws what `LMK_of_action%` (GUI/LAYER-MARKS.BM) names for the row's action. **A new layer kind's actions go in `LMK_of_action%`.** Rows with a mark box have none. Test `menu-layer-icons.sh`.

## Menus taller than the screen

`POPUP_slide_frame` (GUI/POPUP-MENU, called from `POPUP_MENU_hover_row%`) scrolls every popup menu: the
wheel (`POPUP_WHEEL`, set in INPUT/MOUSE while a menu is open), the keys (`POPUP_FOLLOW`), resting on an
arrow strip. A press on a strip returns -1 with `POPUP_STAY`: **an owner closes its menu only when
`POPUP_STAY = 0`**. A second menu does not scroll. QA `lane-menu-scroll.sh`.
