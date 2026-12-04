# File > New: the NEW IMAGE dialog

Design and behaviour: `PLANS/NEW-IMAGE-DIALOG.md`. User docs: manual ch. 10 "New image". Keys: SHORTCUTS.md "NEW IMAGE dialog".

## Code

| Where | What |
|---|---|
| `GUI/NEW-IMAGE.BI` | `NEWIMG_SPEC` (w, h, bg, nFrames, nLayers, grid mode / size / snap / align / offset), layout CONSTs, field ids `NEWIMG_F_*`, the tile sizes |
| `GUI/NEW-IMAGE.BM` | `NEWIMG_dialog%` (the modal loop), `NEWIMG_factory` / `NEWIMG_clamp` / `NEWIMG_sheet`, presets (`NEWIMG_preset_save% / _load% / _delete% / _list%`), QA dump |
| `TOOLS/DRW.BM` | `DRW_new_canvas` = unsaved prompt + dialog + `DRW_new_document`; `DRW_new_document` builds on `DRW_create_canvas_at_size` |

- **`DRW_new_document` order matters.** Set `GRID.*` and `CFG.GRID_*` *before* `DRW_create_canvas_at_size`: its `GRID_reinit_preserve` keeps `GRID.*`, and `GRID_init` reads the offset from CFG. Then fill layer 1 and add the extra layers. `LAYERS_new%` records a Layer Add each time, so follow it with `HISTORY_clear`. Set up frames last, with `ANIM_set_layout%` and then `ANIM.count` / `wanted` / `current`, after `ANIM_reset`.
- **Gotcha #15:** File > New no longer has its own reset list. It shares `DRW_create_canvas_at_size`'s list, and the two lists were identical when merged (2026-12-04). `QA/tests/grid-reinit-on-new-source-guards.sh` checks that `DRW_new_canvas` → `DRW_new_document` → `DRW_create_canvas_at_size` → `GRID_reinit_preserve` still holds.
- **Fields are QB64_GJ_LIB TEXT_INPUT** (9 of the 16 slots), in the theme font, set up the same way as the workspace-name dialog.
  - Number fields take only digits (offsets also take `-`).
  - The typed text is read into the spec every frame without clamping. Clamping happens when focus moves, and on OK.
  - `NEWIMG_fields_show` only rewrites a field whose text differs, so the cursor is not reset while typing.
- **Drain every `_KEYHIT` each frame.** The loop runs at `FPS_DIALOG` (30). Reading one key per frame made typed names lose letters: QA typed "QA One" and got "QA".
- Right-click is read as an edge on `_MOUSEBUTTON(2)` after `DIALOG_poll_mouse`, because `DIALOG_CTX` has no right button. `rbWas` starts TRUE.
- The preset list is drawn by the dialog itself, opening upward from the name field. While it is open it takes the click, the wheel and the keys.
- Icons are the Drawer's own files (`grid-on/off-rect|45|isometric|hex.png`, `grid-snap-*`). They are loaded from the current theme, falling back to DEFAULT, and freed on close.

## QA

- Modal dialogs stop the main-loop dump, so the dialog writes `<DOCK_DUMP>.newimg` itself whenever it changes:
  - `NEWIMG <open 1/0> <result 1/0/-1> <w> <h> <bg RRGGBBAA> <frames> <layers> <gridMode> <gridW> <gridH> <snap> <align> <offX> <offY> <tile> <focus> <listOpen> |<preset>`
  - `NEWIMGC <control> x y w h`: control positions in **viewport px = `ctx.x + x`**, like `CTRLKEY`. Do not multiply by `ctx.scale`: under QA that sends clicks to twice the real position.
  - `NEWIMGP <n> |name|name...`: the saved presets.
- Dock dump lines added for it: `GRIDM mode snap align` (`GRID` keeps its old fields: tests read its last field) and `L1PX RRGGBBAA` (layer 1's top-left pixel).
- `QA/tests/new-image-dialog.sh`: 29 checks. QA sandboxes only `XDG_CONFIG_HOME`, so the test exports a scratch **`XDG_DATA_HOME`** and relaunches DRAW. Without that, presets would be written into the user's real data folder.
- Not automated: the colour picker (left-click BG COLOR).
