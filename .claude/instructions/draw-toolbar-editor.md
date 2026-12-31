# Toolbar editor: button lists + Customize Toolbars

Plan: `PLANS/_/TOOLBAR-EDITOR-PLAN.md`.

## One button model (`GUI/BUTTON-LIST.BI/BM`, prefix `BL_`)

Each panel is an ordered list of entries `BL(panel, i)` with `BL_N(panel)` entries:

| panel | const | live source |
| --- | --- | --- |
| toolbox | `BL_TOOLBOX` (1) | **`TOOLBAR_BUTTON_ORDER()`** — `BL(BL_TOOLBOX)` is only a working copy (the editor loads it with `TBED_tb_load` and writes it back with `TOOLBAR_layout_apply%`) |
| edit bar | `BL_EDITBAR` (2) | `BL(BL_EDITBAR)` itself — `BL_bar_draw%` / `BL_bar_hit%` / `BL_bar_click` |
| advanced bar | `BL_ADVBAR` (3) | `BL(BL_ADVBAR)` itself |
| PANELS bar | `BL_PANELSBAR` (4) | `BL(BL_PANELSBAR)` itself (`GUI/CMDBARS`, 2026-11-22) |
| I/O bar | `BL_IOBAR` (5) | `BL(BL_IOBAR)` itself |

`BL_PANELS` (5) is the panel count: every per-panel loop runs `BL_TOOLBOX TO BL_PANELS`.

### The PANELS and I/O bars (`GUI/CMDBARS.BI/BM`, prefix `CBAR_`)

Rick 2026-11-22: two more bars "just like advanced and edit bars" - PANELS (every View panel toggle, lit while that panel shows) and I/O (New / Open / Import / Save / Export). One `CBAR(1 TO CBAR_N)` array, `CBAR_PANELS` = 1 / `CBAR_IO` = 2; map with `CBAR_dp%` (DP_PANELSBAR 16 / DP_IOBAR 17), `CBAR_bl%`, `CBAR_region%` (REGION_PANELS_BAR 41 / REGION_IO_BAR 42), `CBAR_act%` (2770 / 2771, View > Panels > PANELS Bar / I/O Bar), `CBAR_section$` (`PANELS_BAR` / `IO_BAR`: cfg section, workspace section, dump name). Off by default (`CFG.PANELS_BAR` / `IO_BAR`); first shown, `DOCK_cbar_place` puts PANELS in a new column beside the advanced bar, I/O beside the edit bar.
- Lit = `BL_cmd_enabled%` ANDs `CBAR_action_enabled%`, which reads each panel's state directly (the menu checkmarks only update while the menu bar draws).
- Columns 1-4 (`*_BAR_COLUMNS`, `CBAR_NCOLS` from a workspace); a wider docked column flows more icon columns.
- Customize Toolbars tabs PANELS / I/O; prose uses `TBED_panel_name$` ("I/O BAR"). Workspaces: `[PANELS_BAR]` / `[IO_BAR]` `ORDER=` / `COLUMNS=` (the writer's section list in `WSC_save` must name them - it dropped them once); universal: `PANELS_BAR_ORDER` / `IO_BAR_ORDER`.
- Dividers / gaps per panel (Rick 2026-11-23): `BL_DIVSZ` (size + 1; 0 = default - read through `BL_div_size%` / `BL_div_px%`: the theme's `ICON_BAR_DIVIDER_MARGIN` on a bar, 0 in the toolbox), `BL_SHOWDIV` (a line, theme `ICON_BAR_DIVIDER_FG`), `BL_SHOWGAP` (a dotted cell outline, `BL_gap_outline`). Editor row: DIVIDER - n +, SHOW DIVIDERS, SHOW GAPS. Workspace `DIVIDER_SIZE=` / `SHOW_DIVIDERS=` / `SHOW_GAPS=` in each section (`TBED_store_style`, also Save Current Layout; read by `WS_apply_bl_style%`, reset by `WS_bars_reset`). Toolbox: slot y adds `TOOLBAR_divs_before%(i) * px * scale`; every toolbox height formula adds `TOOLBAR_divs_h%(scl)` (render, background, is_over_area, `TOOLBAR_rows_h%`, `DOCK_fixed_h_units%`). Sideways bars in a top / bottom row (`BL_bar_draw_h%`, width `BL_hbar_span%` / `BL_hbar_w%`) are one even grid while both are off (Rick 2026-11-16, no breaks); with `BL_SHOWDIV` a divider (not the last entry) ends the icon column, takes `BL_hbar_div_w%` = max(px, 1) and draws a vertical line; with `BL_SHOWGAP` a gap takes an outlined cell (Rick 2026-11-23). QA `tbed-dividers-row.sh`. Dump `TBSTYLE panel size px showDiv showGap`; QA `tbed-dividers-gaps.sh`.
- Dump: `CBAR <panels_bar|io_bar> wanted visible x1 y1 x2 y2 hover scroll contentH cols entries`; buttons in `BTN` / `BTNS` as `panelsbar` / `iobar`. QA `cmd-bars.sh`.
- **The shipped lists are Rick's own setup** (2026-12-30): edit / advanced in `BL_set_default`, PANELS / I/O in `CBAR_set_default`; `BL_SHOWDIV` starts TRUE on the bars (a hidden line is saved as `SHOW_DIVIDERS=FALSE`), the themes' divider margin is 8. Shipped workspaces name no bar list of their own (the built-in one is used), except `default-2`, which must be kept the same; a list we shipped before is recognized in `WS_editbar_upgrade$`. QA `toolbar-shipped-lists.sh`.

Entry kinds: `BL_TOOL` (id = `TB_*` toolbox button), `BL_CMD` (id = action id), `BL_DIV` (divider: ends the row), `BL_GAP` (empty cell).

- The bars' old fixed tables (`EDIT_BAR_ITEMS`, `ADV_BAR_ITEMS`) are now only the **default lists** (`BL_set_default`) and the **icon catalog** (`BL_cmd_icon&` looks an action's icon up there).
- A command without an icon draws a **text tile**: up to 3 letters of its name in Tiny5 in an outline (`BL_tile_text$`, `BL_cmd_tile&`, 18x16, cached per action, `BL_TILE_MAX` must stay above the number of commands: a full cache draws nothing, QA `tbed-list-pictures.sh`; freed on theme reload by `BL_free_tiles`).
- A command's name: the command palette's (`CMD_LIST`), else its **menu label** (`BL_menu_item%`) — ~30 menu-only commands (Paste in Place, Flip, …) have no palette entry.
- **Theme art for commands** (`BL_cmd_file_icon&`): a command with no bar icon loads `ASSETS/THEMES/<theme>/IMAGES/COMMANDS/<slug>.png` (16x16; `BL_cmd_icon&` falls through to it) and, for toolbox cells, `COMMANDS/TOOLBOX/<slug>.png` (11x11, drawn at cell scale; `TOOLBAR_draw_cmd_cell` tries it first). `<slug>` = `BL_cmd_slug$` (name, lower case, `-` joined) or `cmd-<id>`; active theme then DEFAULT; misses cached; freed with the tiles on theme reload. **A new command needs a picture**: `DEV/tools/command-icons.py --todo` lists those without (the test fails on one); write a grid in `DEV/tools/command-icons/newer-2026-12.txt`, then `make-command-icons.py --write` (both sizes, both themes; never over a PNG edited by hand). 16 px art is never drawn in an 11 px cell: `TOOLBAR_draw_letters`, and the snap buttons have 11 px files in COMMANDS/TOOLBOX. The work list for artists is `PLANS/_/COMMAND-ICONS.csv`, generated by `DEV/tools/command-icons.py` (mirrors `BL_cmd_slug$` / `BL_tile_text$` — change both together).
- Tooltips are keyed by entry: a command on a bar → its bar tooltip if it has one, else name + hotkey (`BL_cmd_tooltip`); a tool on a bar → its toolbox tooltip.
- A tool on a bar draws its 11px toolbox button centred in a 16px cell with the active-tool mark (`BL_draw_tool_button`); a click is `TOOLBAR_activate_tool%` (the toolbox click body, extracted).

### Toolbox codes (`TOOLBAR_BUTTON_ORDER`)

`-1` gap, `TB_DIV_CODE` (-2) divider (ends a row), `TB_CMD_BASE + action` (1000+) a command cell (`TOOLBAR_draw_cmd_cell`), else a `TB_*` tool. A command cell that is a toggle and on draws pushed like the current tool (`TOOLBAR_cmd_on%`: 958 / 959 / 609 directly, else its menu item's checkmark from `MENUBAR_update_checkboxes`; `TOOLBAR_draw_pushed`). 959 (the bars' button, once the shared PP / AA Edge-Mode button) is Pixel-Perfect only - no right-click, no AA tag (2026-11-21). Customize Toolbars draws toolbox-tab command rows through `TOOLBAR_draw_cmd_cell` too (theme cell art, not the 16px bar icon). QA: `toolbox-toggle-pushed.sh`, `edge-mode-button*.sh`. `TB_MAX_SLOTS` = 96. Row/col of a slot: `TOOLBAR_slot_rc` (dividers end rows); rows: `TOOLBAR_rows_for%`. **`TB_SLOT_X/Y(i)` is recorded for every slot during render** (gaps too) and every hit loop uses it — never recompute row/col from `i \ cols`.

### Names in workspace files

Existing names stay (`move`, `undo`, `preview`, …); any other command is `cmd:<action id>` (a bare number also works), except a workspace switch, which is `ws:<workspace id>` (2026-12-12, WS-2: its action is `WS_ACT_SLOT0` + its place in the list, so `cmd:24xx` re-pointed when a workspace file came or went; `WS_cmd_name$` / `WS_cmd_from_name%`, a gone workspace's button is left out; a rescan that moves the list sets `WS_ORDER_MOVED` and `WS_tick` re-applies the buttons, not while Customize Toolbars is open; QA `workspace-button-by-name.sh`); `|` divider; `-` gap. Bar names (`undo`, …) are valid in `[TOOLBOX] BUTTONS=` too (`BL_bar_cmd_by_name%`). `[EDIT_BAR]/[ADVANCED_BAR]/[PANELS_BAR]/[IO_BAR] ORDER=` is an ordered list; the legacy `BUTTONS=` is a visibility filter over the default order (`WS_apply_bar_list%`).

## Customize Toolbars (`GUI/TOOLBAR-EDITOR.BI/BM`, prefix `TBED_`)

Non-modal floating window, same frame model as the Pen Pressure panel but drawn at the **dialog scale** (`TBED_scale%` = `USCALE.dialog`, like Edit → Settings — not `USCALE.mixer`, the floating panels' scale, = the UI Scale by default since 2026-11-10), about Settings' size (`FPANEL_*` look, Tiny5, `REGION_TOOLBAR_EDITOR` = 31, 7th window in `FPANEL_float_region%`, F11 hide-all, auto-hide while drawing over it). Opened by action **2460** (View menu, command palette, `TBED_ACTION`) and the dock handle menu → **Customize Buttons…** (`DOCK_ACT_CUSTOMIZE`) on the toolbox / bars.

- **Available** list: the toolbox tools (`TOOLS`), then commands by `CMD_CAT_*`, then `MENU COMMANDS` (menu rows the palette lacks) — minus what the tab's panel shows; filtered by the search text. Tool-select commands that duplicate toolbox buttons are hidden (`TBED_TOOL_ACTS$`). Rebuilt when `TBED.avDirty` or the panel list's checksum (`TBED_list_sig&`) changes.
- **The form** (2026-12-26): everything but the two lists is a UX form (`TBED_html$`, `TBED_form_ready`, `TBED_events`; `TBED_in` / `TBED_out` keep the form that was current). It is thrown away (`TBED_form_drop`) when the size, theme or column limit changes. The old control names stay in the `TBC` dump lines (`TBED_dump_box$`) and `undo` is new. FIND marks the first match (Up / Down / Enter = add / Esc). UNDO is the snapshot of `TBED_begin` put back (`TBED_op_undo`, again = redo). QA `tbed-form.sh`.
- **PICTURES 1X..8X** (Rick 2026-12-30: small on a 4K display; `CFG.TOOLBARS_ZOOM`, `TBED_zoom_apply` sets `TBED.zoom / rowH / rows`): larger rows, the name wraps beside the picture (`TBED_draw_name`), the window keeps its size. QA `tbed-picture-size.sh`.
- **SIMULATED VIEW** (Rick 2026-12-30; `CFG.TOOLBARS_SIMULATED`, off by default): off = `TB_PLAIN` while `TBED_draw_icon` draws: no pushed frame, no dimming, in the lists only. QA `tbed-simulated-view.sh`.
- **Every change** goes `TBED_begin` (snapshot every panel) → change `BL()` → `TBED_commit_mask(mask)` (apply each panel, then `TBED_save%(mask)`). Ops: `TBED_op_add_to`, `TBED_op_remove_at`, `TBED_op_move(srcPanel, srcIdx, dstPanel, dstAt)` (same panel or across), `TBED_op_insert` (divider / gap), `TBED_op_reset`, `TBED_op_cols`.
- **Saving is always into a workspace** (`TBED_save%`): in a workspace → `WSC_load` + `TBED_store_keys` + `WSC_save%` (a built-in gets a user copy). In Default → into CURRENT, no name asked (`WSC_from_default_begin%`, `WSC_save_and_use`; `draw-workspaces.md`). A failed save puts every touched panel back from the snapshot.
- Keys: the search field takes typing (`TBED_keys%` from `KEYBOARD_input_handler`); `TBED_typing%` blocks the central dispatcher, the eraser-hold handler and Space-pan while typing, and the Delete binding while Delete removes an entry.

**The same buttons in every workspace** (2026-11-18, Rick: "the same button content (not the
same layout/width/height/scale) ... universal for me across all the workspaces"):
`CFG.BUTTONS_UNIVERSAL` + `CFG.TOOLBOX_BUTTONS` / `EDIT_BAR_ORDER` / `ADV_BAR_ORDER` (DRAW.cfg,
workspace names). `GUI/WORKSPACE-APPLY` "The same buttons in every workspace" block:
`WS_apply_toolbox` and `WS_apply_bar_list%` take the universal list over the workspace's
BUTTONS / ORDER (COLUMNS, ICON.* stay the workspace's); Default gets them from
`TOOLBAR_layout_restore` (end), `WS_bars_reset` (`WS_buttons_universal_bars`) and
`WS_startup` (`WS_buttons_universal_default`). Action **2461** `TBED_ACT_UNIVERSAL` (View menu,
checkbox, palette) = `WS_buttons_universal_toggle`: on captures the live lists, off re-shows
each workspace's (`WS_buttons_reapply`). While on, `TBED_save%` writes the lists to DRAW.cfg
(`CONFIG_save`) and only falls through to the workspace path for a column change;
`TBED_store_keys` then writes COLUMNS only; `TBED_target_name$` = "every workspace". The
workspace configurator's Bars tab still edits a workspace's own lists (shown only with the
setting off). **Opt-out per workspace:** `[TOOLBOX] OWN_BUTTONS=TRUE` (in `[TOOLBOX]`, not
`[WORKSPACE]`: `WSC_save%` only writes NAME / DESCRIPTION there, every key of the other
sections). `WS_own_buttons%` / `WS_buttons_shared%` (= on and not opted out) gate the lists, the
editor's save path and its SAVES TO name; an opted-out workspace naming no buttons gets the
stock ones (`TOOLBAR_layout_stock` - `TOOLBAR_layout_restore` is stock + the shared list - and
`BL_set_default` in `WS_apply_bars`). Action **2462** `TBED_ACT_OWN` toggles it on the active
workspace (`WSC_save_key`, then `WS_buttons_reapply`). Annotate ships opted out. QA:
`toolbar-universal-buttons.sh`.

The workspace configurator's Toolbox and Bars tabs have a **Customize Toolbars…** row (`WSCW_editor_row$`): it saves pending edits, switches to the selected workspace and opens the editor after the modal loop (`WSC.openEditor`). The Bars tab's checkboxes edit `ORDER=` when the workspace has one (else `BUTTONS=`).

### Edit mode (while the window is shown)

`TBED_edit_mode%`. `MOUSE.BM` routes a left press on the toolbox / bars to `TBED_panel_press%` instead of running the button (right / middle clicks do nothing there). The press selects the entry in the editor (switching its tab) and starts a drag (`TBED.itemDrag = 2`, `itemFromPanel`); `TBED_item_drag` tracks the drop target each frame (the editor's lists, or a real panel via `TBED_panel_at%` + `TBED_panel_insert_at%`, which also sets the insertion line `TBED.markX1..Y2`). Release: moved onto a list / panel, removed when dropped on Available or off every panel. Dragging an Available row onto a panel adds it there. `TBED_draw_panel_marks` draws (on screen 0, after the window) the selected entry's outline on its panel, the insertion line, and the dragged entry under the pointer. `UI_CHROME_CLICKED` is held TRUE through the whole drag so no tool stroke starts.

## QA

- `--option WORKSPACES_DIR=<path>` (run-only, never saved; `WS_DIR_OVERRIDE`) moves the user workspaces folder so tests never write the user's own.
- The dock layout dump (`DOCK_DUMP=<path>`) also carries `BTN` (every panel entry + rect), `TBED` (state, current tool, workspace) and `TBC` (the window's controls) lines — `TBED_dump$`. Helpers: `QA/tbed-lib.sh`. Tests: `QA/tests/tbed-*.sh`.

## Gotchas

- `TBED_AV_HEADER` vs a function named `TBED_av_header$` → "Name already in use": QB64 names are case-insensitive across CONST / FUNCTION.
- The bar entry rects (`BL().x/y/w/h`) are set while drawing; 0 size = not drawn this frame (scrolled away, a divider).
- The toolbox must keep one button (`TBED_op_remove_at` refuses the last).
