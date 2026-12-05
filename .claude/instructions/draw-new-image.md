# File > New: the NEW IMAGE dialog

Design and behaviour: `PLANS/NEW-IMAGE-DIALOG.md`. User docs: manual ch. 10 "New image". Keys: SHORTCUTS.md "NEW IMAGE dialog".

## Code

| Where | What |
|---|---|
| `GUI/NEW-IMAGE.BI` | `NEWIMG_SPEC` (w, h, bg, nFrames, nLayers, grid mode / size / snap / align / offset / show, pxW, palName), layout CONSTs (`NEWIMG_Y0` / `GY` / `OY` row tops), field ids `NEWIMG_F_*`, the tile sizes |
| `GUI/NEW-IMAGE.BM` | `NEWIMG_dialog%` (the modal loop), `NEWIMG_factory` / `NEWIMG_clamp` / `NEWIMG_sheet`, presets (`NEWIMG_preset_save% / _load% / _delete% / _list%`), QA dump |
| `TOOLS/DRW.BM` | `DRW_new_canvas` = unsaved prompt + dialog + `DRW_new_document`; `DRW_new_document` builds on `DRW_create_canvas_at_size` |
| `TOOLS/CUSTOM-BRUSH.BM` | `CUSTOM_BRUSH_make_solid w, h`: the 2x1 pixel shape's brush (FG colour, recolour mode) |
| `ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/` | the dialog's own black / white icons (grid types, snap to edge / centre, pixel 1x1 / 2x1), theme first then DEFAULT (`NEWIMG_icon&`) |
| `GUI/GJ-DIALOG-SCALE.BM` | `DRAW_pick_color&` (BG COLOR's picker: theme, the Color Mixer's Scale, right-click = `DRAW_pick_scale_menu`, re-opened) and `DRAW_modal_menu%` (a POPUP_MENU run as its own modal over screen 0) |

- **`DRW_new_document` order matters.** Set `GRID.*` and `CFG.GRID_*` *before* `DRW_create_canvas_at_size`: its `GRID_reinit_preserve` keeps `GRID.*`, and `GRID_init` reads the offset from CFG. Then fill layer 1 and add the extra layers. `LAYERS_new%` records a Layer Add each time, so follow it with `HISTORY_clear`. Set up frames last, with `ANIM_set_layout%` and then `ANIM.count` / `wanted` / `current`, after `ANIM_reset`.
- **Gotcha #15:** File > New no longer has its own reset list. It shares `DRW_create_canvas_at_size`'s list, and the two lists were identical when merged (2026-12-04). `QA/tests/grid-reinit-on-new-source-guards.sh` checks that `DRW_new_canvas` → `DRW_new_document` → `DRW_create_canvas_at_size` → `GRID_reinit_preserve` still holds.
- **Fields are QB64_GJ_LIB TEXT_INPUT** (9 of the 16 slots), in the theme font, set up the same way as the workspace-name dialog.
  - Number fields take only digits (offsets also take `-`).
  - The typed text is read into the spec every frame without clamping. Clamping happens when focus moves, and on OK.
  - `NEWIMG_fields_show` only rewrites a field whose text differs, so the cursor is not reset while typing.
- **Drain every `_KEYHIT` each frame.** The loop runs at `FPS_DIALOG` (30). Reading one key per frame made typed names lose letters: QA typed "QA One" and got "QA".
- **Palettes are keyed by file, not name** (`NEWIMG_palette_key$`: `PALETTE_LIST().filename` without `.GPL`, e.g. `EGA (16)`; a path for the user's). `PALETTE_LOADER_load_gpl%` renames a list entry to the file's `Name:` line the first time it loads (`EGA (16).GPL` says `HW CGA (16)`), so a name stops matching. `NEWIMG_palette_index%` tries the key, then the name. `DRW_new_document` loads it after the canvas (which resets palette ops): `PALETTE_LOADER_load_by_index%`, `PAL_set_defaults_by_size`, scroll 0 - as the palette menu does. Blank = keep the current palette.
- **PIXEL 2X1** = the user's wide-pixel template: `NEWIMG_set_pixel` fills the grid fields (square 2 x 1, snap on, CENTRE - centre puts a 2-wide stamp's left edge on even x, edge would put it on odd x - offset 0); 1X1 again puts back the opening grid (8 x 8 when that was 2 x 1 too). `DRW_new_document` makes `CUSTOM_BRUSH_make_solid 2, 1` after the palette (FG known) and runs action 101 (Brush). It works because brush / line / shape stamping calls `GRID_snap_xy` for every stamp along the path.
- **SHOW** sets `GRID.SHOW%` before the canvas (`GRID_reinit_preserve` keeps it).
- **Controls match Settings' (Rick 2026-12-04, "it should be consistent").** SHOW and SNAP are checkboxes drawn as `SW_draw_checkbox` (`NEWIMG_checkbox`, `SW_CHECKBOX_SIZE`, `DIALOG_CHECKBOX_*` - `NEWIMG_CHECKBOX` is an owner in `DEV/theme-share-audit.py`); the PRESET row is one drop-down (the name field with the arrow at its right end, `NEWIMG_combo_arrow`, sharing its border) + plain SAVE / DELETE buttons (`NEWIMG_PS_*` CONSTs); the close is `DIALOG_draw_close` / `DIALOG_close_hit%` (a drawn cross at the title bar's end, `DIALOG_CLOSE_FG / _HOVER_BG / _HOVER_FG`), not a boxed button. Drop-down arrows are a drawn triangle (`NEWIMG_arrow`): the theme font has no glyph at CHR$(25).
- **BG COLOR's picker is `DRAW_pick_color&`**, not the library's `CP_pick_color&` (that one is unthemed and always 1x). It sets `CP_OPTIONS.hostMenu`: a right-click ends the picker with `CP_RESULT_MENU`, `DRAW_pick_scale_menu` runs, and the picker opens again with its colour (OLD kept) at the new Scale - the Color Mixer's (`FPANEL_set_scale DP_MIXER` once the picker closes). The scale is capped at what the window holds (3x ran off a 1080p window); bigger steps are greyed. `CP_STATE.result` is put back after the mixer's re-init (its `CP_init` resets it).
- Right-click is read as an edge on `_MOUSEBUTTON(2)` after `DIALOG_poll_mouse`, because `DIALOG_CTX` has no right button. `rbWas` starts TRUE.
- The lists are drawn by the dialog itself (`NEWIMG_list_box` / `NEWIMG_list_draw`, `listOpen` = `NEWIMG_LIST_PRESETS` / `_PALETTES`): presets open upward from the name field (8 rows), palettes down from the PALETTE box (16 rows, chips from `PALETTE_PREVIEW_*` - the list sets `PALETTE_PREVIEW_BUDGET%` each frame). While open a list takes the click, the wheel, the keys and the hint line.
- **Theme Edit:** every hand-drawn part is in its own SUB that calls `THEMEED_seen` with `"@<SUB>"` (so `CFG/THEME-USES.BM` gives its keys) - panels `NI:SIZES` / `NI:CANVAS` / `NI:PRESET` with their parts nested, tiles, icon buttons (+ the icon file under `THEMEED.root`), swatch, PALETTE dropdown, lists, hint, sheet text, the TEXT_INPUT fields (`@NEWIMG_field_theme`). `NEWIMG_TILE` / `NEWIMG_ICON_BUTTON` are owners of `DIALOG_TOGGLE_*` in `DEV/theme-share-audit.py`. The inspector's DIALOGS menu has NEW IMAGE (209).
- Icons are loaded from the current theme's `IMAGES/NEW-IMAGE/`, falling back to DEFAULT's, and freed on close. They started as black / white copies of the Drawer's grid icons (2026-12-04) for Rick to redraw.

## QA

- Modal dialogs stop the main-loop dump, so the dialog writes `<DOCK_DUMP>.newimg` itself whenever it changes:
  - `NEWIMGX <gridShow 1/0> <pxW> |<palette key>` and, while a list is open, `NEWIMGL <kind> <top> <rows> |name|...` (its rows are `NEWIMGC ROW<i>`).
  - `NEWIMG <open 1/0> <result 1/0/-1> <w> <h> <bg RRGGBBAA> <frames> <layers> <gridMode> <gridW> <gridH> <snap> <align> <offX> <offY> <tile> <focus> <listOpen> |<preset>`
  - `NEWIMGC <control> x y w h`: control positions in **viewport px = `ctx.x + x`**, like `CTRLKEY`. Do not multiply by `ctx.scale`: under QA that sends clicks to twice the real position.
  - The picker writes `<DOCK_DUMP>.modal`: `MODAL picker <scale> <mixer scale>`; its menu `MODAL pickmenu x y w h` + `ROW <value> x y w h` per item (viewport px; values 100 = Auto, 100 + k = kx).
  - `NEWIMGP <n> |name|name...`: the saved presets.
- Dock dump lines added for it: `GRIDM mode snap align` (`GRID` keeps its old fields: tests read its last field), `L1PX RRGGBBAA` (layer 1's top-left pixel) and `NEWDOC <brush on> <w> <h> <recolour> <tool> <palette colours> |<palette file>`.
- `QA/tests/new-image-dialog.sh`: 47 checks (the picker: opens, right-click Scale menu, re-opened at 1x, Enter = OK sets BG). QA sandboxes only `XDG_CONFIG_HOME`, so the test exports a scratch **`XDG_DATA_HOME`** and relaunches DRAW. Without that, presets would be written into the user's real data folder.
