# Modal windows, boxes and the shared parts they are made of

Every window here is a UX form (`draw-gui-sdk.md`). Each writes a QA dump beside the dock dump
(`<dump>.artw`, `.box`, ...), named at its entry.

| Module | What | Dump | QA |
|---|---|---|---|
| `GUI/UX-WINDOW` (`UXW_`) | what a modal window made of one UX form shares; its lists | | `enter-in-dialogs.sh`, `enter-value.sh` |
| `GUI/BOX-WINDOW` (`BOXW_`) | message, question, one value, longer text | `.box` | `box-window.sh` |
| `GUI/FILE-WINDOW` (`FLW_`) | OPEN / SAVE / CHOOSE A FOLDER | `.flw` | `file-window-open.sh`, `file-window-save.sh`, `browser-icons.sh`, `code-layer-new-name.sh` (OPEN with a NAME: set `FLW_FRESH` to what a new name makes, before `DRAW_open_file$`; the answer may be a file that is not there yet) |
| `GUI/BROWSER-FORM` (`BRF_`) | the same form inside the BROWSER panel | `.brf` | `browser-panel.sh`, `browser-place.sh` |
| `GUI/COLOR-WINDOW` (`CLW_`) | CHOOSE A COLOR, and the COLOR MIXER panel | `.clw`, `CMIX` / `CMXM` / `CMXB` / `CMXN` | `color-window.sh`, `color-mixer-panel.sh` |
| `GUI/ART-WINDOW` (`ARTW_`) | a picture at the left, options at the right | `.artw` | `ansi-import.sh`, `ansi-export.sh`, `anim-ansimation-*.sh`, `anim-take-*.sh`, `textmode-transition.sh` |
| `INPUT/API-LOSPEC` (`LOSPEC_`) | LOAD FROM LOSPEC (1514) | `.artw` | `lospec-window.sh` |
| `GUI/GRADIENT-WINDOW` (`GEDW_`) | GRADIENT EDITOR | `.artw` (`ARTWX` = the bin as text) | `gradient-editor.sh` |
| `GUI/PALETTE-PICKER` | PALETTE PICKER (1505 / 1506) | `.artw` (`ARTWX` = colors matching picked columns chip gap left) | `palette-picker.sh` |
| `GUI/CANVAS-WINDOW` (`CVW_`) | small windows that show their result on the canvas | `.cvw` | `crt-window.sh`, `stroke-window.sh`, `resize-window.sh`, `blend-window.sh` |
| `GUI/FX-WINDOW` (`FXW_`) | the effect window | `.fxw` | `fx-window-*.sh` |
| `CORE/CRASH` (`CRASH_notice`) | the notice line at the top | `NOTICE` | `crash-notice.sh` |

QA helpers: `QA/box-lib.sh`, `file-window-lib.sh`, `art-window-lib.sh`, `canvas-window-lib.sh`,
`fx-window-lib.sh`, `convert-lib.sh`.

## `GUI/UX-WINDOW`: start here for a new window with text fields

- **Set `UXW.part` (`THC_P_*`) before `UXW_open`**: the window is drawn in that part's colors (STYLE MAP, `draw-theme-edit.md`);
  left at 0 it is found by the title (`THC_window_part%`), else OTHER WINDOWS.
- `UXW_open` / `UXW_input` / `UXW_show` / `UXW_close`, `UXW_css$`, `UXW_foot$` (what is wrong, `{ERR}`,
  while OK waits; else the hint under the mouse). The first user was EDIT SAUCE, `GUI/TEXTMODE-SAUCE`.
- **Enter** in a text field takes the value (a sum becomes its number) and drops the caret. It is OK
  only when no caret exists anywhere, or when that field is the window's only one (`UX_fields&` = 1,
  search boxes `FIND` / `Q` excepted: a name, one value). In a `<textarea>` it is a new line, and
  Ctrl+Enter is OK. **A window that reads its own keys asks `UXW_enter%` first.** What Enter in one
  field does (search, save a preset) = `UXW.from` with `UXW.ok` 0.
- In a QA test type, then `key Return Return`: right for both cases, because a second Enter is dropped
  until 0.25 s after the window under a box is drawn again.
- `UXW.grab`: the owner reads the keys. `UXW.tabq`: Tab is the window's own. `UXW.key`: a key the form
  had no use for. `UXW.keysq`: plain keys come to `UXW.key` while no text field is typed in.
- One value or name: `DRAW_ask$(title, message, default, rule)` (`GUI/GJ-DIALOG-SCALE`) with a rule of
  `QB64_GJ_LIB/MSG_BOX/MB-CHECK` (`INT lo hi`, `NUM`, `SIZE`, `NAME what@DIR*.EXT`), which says what is
  wrong while typing. Read numbers with `GJ_val#` (it knows sums).
- A window the user can resize: `UXW_SIZE_OBJ` + `UXW_sizing%` / `UXW_resize` / `UXW_grip` (CODE EFFECT,
  the text window, every built-in effect's window). QA `code-effect-size.sh`, `fx-window-size.sh`.
- `UXW_reload`: a dropdown's list changed.

Windows on it: CUSTOMIZE CONTROLS `GUI/CONTROLS` (`CTLW_`; `BINDINGS_HOLD` = nothing counts until OK;
dump `.ctl`, `controls-edit.sh`), DRAW KIT `GUI/KIT-DIALOG` (`KITW_`, over `TOOLS/KIT-IO`'s scan / apply;
dump `.kit`, `kit-window.sh`), CONVERT TO `GUI/TEXTCONV` (`TC_`, helpers `QA/convert-lib.sh`), AI
`AI/AI-DIALOG` (`AIW_`: GENERATE / TOOLS / STYLES / PROMPTS; dump `.ai`, `ai-window.sh`).

### Lists drawn in a window

`UXW_LIST_OBJ`: `UXW_list_init l, "ELEMENT_ID"`, `_fit`, `_feed`, `_key%`, `_pick`, `_back`, `_text`. Wheel,
bar, keys and double-click in one place: **a new list uses it**. `UXW.listq` = Up / Down / PgUp / PgDn
go to the list even while a text field is typed in.

Its windows: the text window `GUI/TEXT-VIEW` (`TXV_`), EXTRACT IMAGES `TOOLS/EXTRACT-IMAGES`, CANVAS
RECORDING `TOOLS/CANVAS-REC`, THEDRAW FONTS `GUI/TDF-BROWSER` (`TDFB_`), PIXEL ART ANALYZER
`GUI/PIXEL-ANALYZER` (`PA_`, engine `PIXEL-COACH/`). QA `text-view.sh`, `file-extract-images.sh`,
`canvas-recording*.sh`, `thedraw-window.sh`, `pixel-analyzer.sh`.

## `GUI/BOX-WINDOW`

Behind `DRAW_message_box%`, `DRAW_input_box$`, `DRAW_ask$`, `DRAW_input_box_multiline$`. The library's `MB_`
box shows only before the first frame (`BOXW_ready%`).

- **Every question has buttons in its own words, never YES / NO**:
  `DRAW_confirm%(title, message, "SAVE|!DON'T SAVE|CANCEL")`. The first = Enter, the last = Esc, `!` = red;
  the first letters are keys, so keep them different.
- Unsaved changes = `DRAW_unsaved_ok%(title, note, stay)` (offers SAVE; a cancelled save stops).
- Deleting = `DRAW_delete%(what, name, note)`.

## `GUI/FILE-WINDOW`

Behind `DRAW_open_file$` / `DRAW_save_file$` / ... in `GUI/GJ-DIALOG-SCALE`: a UX form with own-drawn panes
(places, list, preview; pictures on an overlay at window px) over the library's `FD_` engine (`FD_STATE`,
`FD_entries`, `FD_FS_*`, previews, thumbnails), which is not changed.

- SAVE never writes over a file without REPLACE IT (`FLW_state`). DELETE asks, then trashes
  (`native/file_ops.h`, unit `DEV/file-ops/unit.cpp`).
- What a type keeps is said by `FLW_keeps$`: **a new format gets a line there**.
- Icon sizes (Ctrl+wheel; `FILE_ICONS_LIST` / `_DETAILS` / `_PLACES`): a row's height is `FLW_cell_h%`, a place's
  `FLW_pl_h%` / `FLW_pl_y&`, never `FLW_ROW` (that is the headings').

### The BROWSER panel (`GUI/BROWSER-FORM` inside `GUI/BROWSER`)

`FLW.mode = FLW_PANEL`. The panel and the OPEN window share `FLW` / `FD_STATE`: the panel's side is put away
(`BRF_in` / `BRF_out`, `BRF_bring_back`) while a file window is open. Typing in it is its own
(`INPUT/KEYBOARD`). Read its dump with `FW_DUMPF` + `QA/file-window-lib.sh`.

Place, size and pane widths (`BROWSER_PLACES_W` / `_PREVIEW_W` / `_PREVIEW_H`, 0 = default;
`BROWSER_panes_keep`) are cfg + workspace keys. It never goes over the bars (`BROWSER_get_work_area`,
`BROWSER_rescale` after a scale change). The lines between panes = `FLW_divider`.

## `GUI/COLOR-WINDOW`

`CLW_run%`, behind `DRAW_pick_color&`: square, hue, RGB + HSL / HSV, LEVELS, HEX, PICK, the palette with USE
THE NEAREST, MY COLORS, last used, FG TO BG. The COLOR MIXER panel (`GUI/COLOR-MIXER`) is the same parts on a `CLW` of
its own: **every `CLW_` call for it stands between `COLORMIXER_in` and `COLORMIXER_out`.**
MY COLORS and LAST USED are `MYC_` (same file; `CFG.MY_COLORS`, `CFG.LAST_COLORS`): one set for all of DRAW,
never changed by a theme. A color that was used goes through `MYC_used`. Test `color-my-colors.sh`.

## `GUI/ART-WINDOW`

On `GUI/UX-WINDOW`: zoom / pan, a before | after line, a box dragged on the picture, a player (PLAY, slider), a
second canvas STRIP. Rows: `ARTW_seg_row$` (joined buttons), `ARTW_pick_row$` (usual numbers + a tick and a
box for any other), `ARTW_num_row$`, `ARTW_check$`. A window that lays itself out but wants the same rows and
foot uses `ARTW_css$` + `ARTW_foot$` (F-KEYS, MAKE LEGAL, KEY FOR AN ACTION `CTRL_assign_key%`).

- IMPORT / EXPORT ANSI = `GUI/ANSI-WINDOWS`. EXPORT / IMPORT ANSIMATION, EXPORT TAKE, TAKE TO FRAMES,
  TRANSITION TO FRAMES = `GUI/ANSIMATION` (`ANSP_` plays `ANSM_F` or the decoder's screens).
- LOAD FROM LOSPEC: search, results with their colors (one palette a frame, `LOSPEC_fetch_detail`), DOWNLOAD
  the ticked or the clicked one, USE IT RIGHT AWAY. Offline for tests: `DRAW_LOSPEC_DIR=<folder>` with files
  named as the address ends.
- GRADIENT EDITOR: a drawer gradient bin edited in place, given back on CANCEL.
- `PALETTE_PICKER_show~&(color, title)`: own-drawn chips (`PALETTE_PICKER_CHIP_*`, `_COLUMNS`). Set
  `PALETTE_PICKER_NO_CLEAR%` before the call where transparent makes no sense.

## `GUI/CANVAS-WINDOW`

CRT EFFECT SETTINGS, STROKE SELECTION, RESIZE IMAGE WITH CONTENT, BLEND LAST EFFECT. `CVW_run%(kind)` = the
form + the canvas redrawn behind it (`CVW_apply` / `CVW_backdrop`; a slow one waits for the slider). It gives 0
CANCEL, 1 OK, 2 ISOLATE. The owner sets `CVW.*` before, keeps undo + Actions, and puts back on 0. CRT
presets: `<data>/CRT-PRESETS/*.uxp`.

## `GUI/FX-WINDOW`

**Every** built-in adjustment / effect with values (42 forms). The RENDER / SHAPE / TEXTURE ones are code
effects (`draw-code-layers.md`). `GUI/IMAGE-ADJ` keeps the pixel work.

**A new effect** =
1. one line in `FXW_def`: `CASE id: FXW_is n, "file", "undo label", FXW_K_*, "flags"`;
2. its controls in `ASSETS/UI/effects/<file>.html`, **one `<label>` a line** (the names are what Actions
   record);
3. a CASE in `FXW_render&`.

- Kind = how it is put on the layer: ADJUST / SPATIAL / EDGE / EDGE_IN / INOUT; `FXW_K_ALL` = every visible
  layer (REMAP TO PALETTE: the preview is the flattened picture, no MIX / BLEND).
- Flags: `whole` (preview the whole buffer: a pattern not anchored to the canvas), `pad=N`, `pick=NAME` (a
  point clicked in the preview, `FXW_T_POINT`), `mix=NAME`. Dropdowns: `FXW_T_LIST`.
- An effect that bends or cuts has the checkbox `ANTIALIAS` (`IMGADJ_SOFT`, drawn by `native/fx_soft.h`, unit
  `DEV/fx/unit.cpp`; QA `aa-effects*.sh`).
- Never call `FXW_index%` while a window is open.
- The window adds preview, MIX / BLEND, presets (`<data>/EFFECTS/WINDOWS/<form id>/*.uxp`), the last values
  (`.last`, written at OK) and Ctrl+F (`FXW_repeat`).
- REMAP TO PALETTE's color pairs, palette list and hover light: `GUI/FX-REMAP` (`RMP_`, value types
  `FXW_T_PALETTE` / `FXW_T_PAIRS`, `REMAP_*` in `GUI/PALETTE-LOADER.BI`, `native/pal_near.h`; dump `RMP` / `RMPC`,
  QA `remap-pairs*.sh`).
- Random numbers for noise and textures come from `native/noise_hash.h` (`gj_noise*`), never a hand-written
  hash: those showed bands (unit `DEV/noise/unit.cpp`, QA `fx-noise-random.sh`).
- QA: press `fx_reset` first (it opens with the last values). `fx-window-all-*` = every control of every
  window, `fx-window-place-*` = preview equals result.

## `CRASH_notice title, text, secs, CRASH_NOTE_INFO / _ERROR`

A line at the top of the window that never waits and goes by itself (an error has SAVE + SHOW THE REPORT).
Drawn by hand on purpose: no UX in it, since it may be reporting that something broke. `DRAW_TEST_ERROR=1` makes an error.
