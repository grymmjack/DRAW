# DRAW chrome geometry

For tests and layout math: the sizes of DRAW's own chrome, in **viewport px** (the window is viewport x
`DISPLAY_SCALE`). The numbers are the compiled defaults; a theme can change every `THEME.*` one, and a panel
with a Scale of its own is measured in its own units (`draw-docking.md`, "Panel surfaces").

**Where a panel is, is the dock's answer, not a formula.** Read the live rectangles from the dock dump
(`DOCK_DUMP`, `QA/dock-lib.sh`) or from the panel's rect fields. `SCREEN_compute_layout` sets
`SCRN.uiLeftEdge%` / `uiRightEdge%` (the canvas work area), `SCRN.menuBarLeftEdge%` / `menuBarRightEdge%`,
`SCRN.panelShiftX%` / `panelShiftY%`.

## Default arrangement

Menu bar on top (between the full-height columns), status bar + color strip at the bottom. Left: the edit bar.
Right: toolbox column (toolbox, organizer, drawer), layers, advanced bar. Rows along the top hold the text bar
and Tool Options while they show. All of it can be moved.

## Fixed sizes

| Part | Size | Where |
|---|---|---|
| Menu bar | `MENU_BAR_HEIGHT` 12; rows `MENU_ITEM_HEIGHT` 12, dividers `MENU_DIVIDER_HEIGHT` 5; at most `MENU_MAX_ITEMS` 800 items (overflow is logged), `MENU_MAX_ROOT` 16 titles | `GUI/MENUBAR.BI` |
| Status bar | `THEME.STATUS_height%` 11 | theme |
| Color strip | lines x (`CFG.PALETTE_CHIP_HEIGHT%` 8 + 1) + 3: 12 at one line, 30 at `PALETTE_MAX_ROWS` 3. Arrows `PALETTE_STRIP_ARROW_WIDTH` 12, chips 16 wide. It can stand on any window edge (`PALETTE_STRIP_EDGE`) | `GUI/PALETTE-STRIP` |
| Layers | `CFG.LAYER_PANEL_WIDTH%` 150; a row = `LAYER_ROW_H%` = the larger of `LAYER_ROW_HEIGHT_MIN` 20 and the thumbnail + 4; header and button bar 16 each (`THEME.LAYER_PANEL_header_height%`, `_btn_bar_height%`); icon buttons `LAYER_BTN_SIZE` 12 | `GUI/LAYERS` |
| Edit bar, advanced bar | 18 + 1 + 1 (borders) = 20 a column; both shown by default, edit bar left, advanced bar right | theme |
| Preview window | `PREVIEW_DEFAULT_W` x `_H` 120 x 100 (also the minimum); title 14 | `GUI/PREVIEW.BI` |
| Canvas scrollbars | `SCROLLBAR_THICKNESS` 8, thumb at least 16, gap 2 | `GUI/SCROLLBAR.BI` |
| Title strip of a titled dock slot | `DOCK_TITLE_H` 11 | `GUI/DOCK.BI` |
| Command palette | 0.55 of the viewport's width, 280 to 500; top at y 40 | theme |
| UI font | `Tiny5-Regular.ttf`, 8 | theme |

## Toolbox column

These scale by **TB** = `TOOLBAR_scale%` / `ORGANIZER_scale%` / `DRAWER_scale%` (1-4).

| Constant | Value |
|---|---|
| `TB_BTN_W` x `TB_BTN_H`, `TB_BTN_PADDING` | 11 x 11, 1 |
| `TB_COLS`, `TB_ROWS` | 4, 10 (the default grid: 4 x 8, a divider, 4 x 2; `TB_TOTAL` 41 slots with the divider) |
| `TB_MAX_SLOTS` | 96, what a workspace's button list may use |
| `ORG_COL_W`, row heights, `ORG_BRUSH_H`, `ORG_PADDING` | 11, 10 each, 21 (brush size: two rows), 1 |
| `THEME.BINS_BRUSH_WIDTH%` x `_HEIGHT%`, gaps, padding | 9 x 9, 1, 1 |
| `DRAWER_SLOT_COUNT`, `DRAWER_MAX_COLS` | 96 bins, 6 columns; `DRAWER_layout` flows them into the panel's width |

```
toolbox width   = cols x 11 x TB + (cols - 1) x TB + 2              4 columns: 47 x TB + 2
toolbox height  = rows x 11 x TB + (rows - 1) x TB + dividers       10 rows: 119 x TB (TOOLBAR_rows_h%)
organizer       = 47 x TB  by  3 x 10 x TB + 2 x TB = 32 x TB       full layout; it reflows when narrow or in a row
```

- A divider ends the row; it adds height only when the button list gives it one (`TOOLBAR_divs_h%`).
- `TOOLBAR_reflow` may use more columns than `TOOLBOX_COLUMNS` when the buttons do not fit the height.
- Read the slots (`TB_SLOT_X/Y`) and `TB_LIVE_ROWS`, not `TB_ROWS`: a workspace changes them. `TB_ROWS` must stay
  a plain number on its line, the QA harness reads it from the source (`adapters/draw/manifest.sh`).
- The mini palette at the drawer's right (about a third of its width) shows only with `DRAWER_MINI_PALETTE=1`.
  Off by default, on in the QA config; `drawer-minipal-off.sh` covers off.

## Smallest viewport

`SCREEN_chrome_min_w&(TB)` = 47 x TB + 442 and `SCREEN_chrome_min_h&(TB)` = the larger of 196 x TB + 24 and 235
(`OUTPUT/SCREEN.BM`) are the floor of the automatic display scale. `SCREEN_fit_min_w&` with `relaxed` (a scale the
user asked for) wants a canvas of only `CHROME_MIN_CANVAS_RELAXED` 64. These sums still count 7 toolbox rows,
7 px bins and 100 px of layers, so they are lower than what today's default column needs.
