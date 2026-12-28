# TEXTMODE ART — cell-grid text layers (implementation guide)

Spec: `TEXTMODE ART.md` (Rick). Plan + decisions: `PLANS/TEXTMODE-ART.md`. States:
`PLANS/diagrams/TOOLS/TEXTMODE-STATES.DOT`. QA: `QA/tests/textmode-art.sh`, unit
`QA/unit/textmode-unit.bas`.

A TEXTMODE layer works like PabloDraw / Moebius editing inside DRAW's Text tool. It is a grid of
character cells with a free cursor; typing overwrites. You can insert and delete rows and columns,
and rectangular blocks move, stamp, rotate and flip. Colour keys and F-key character sets are
built in. ANSI / ASCII / BIN / PETSCII files come in and go out, with SAUCE.

## Model: a text layer with a cell grid

- A TEXTMODE layer is an ordinary **text layer**: `LAYERS(i).layerType = LAYER_TYPE_TEXT`, whose
  `textDataIdx` points at a `TEXT_LAYER_DATA` slot. Moving, duplicating, deleting, history layer
  payloads and the Layers panel all work as they do for any text layer. `TM(slot).active` marks the
  slot as TEXTMODE.
- `TM(slot)` (`TOOLS/TEXTMODE.BI`) holds:
  - the grid size: `cols`, `rows`, `cellW`, `cellH`
  - `nineCol` (9 px cells; never on PETSCII: `TM_img_ensure` clears it), `kind` (`TM_KIND_ASCII` / `_ANSI` / `_PETSCII`), `ice`
  - `palN`, `fontIdx`, and the cursor `curCol` / `curRow`
- Per-slot strings sit next to it:
  - `TM_FONT(slot)`: the FONT_LIST display name, e.g. `QB64 8x16`, `PETSCII unshifted 8x8`.
  - `TM_SAUCE(slot)`: SAUCE fields as `KEY=VALUE` lines (`TM_sauce_get$` / `TM_sauce_set`; setting
    `""` removes a key).
  - `TM_PAL(slot, 0..15)`: the layer's palette.
- `TM_CELLS(slot)` is **one STRING with 4 bytes per cell**, row-major: char (CP437 or PETSCII
  screen code), FG index, BG index, flags.
  - `TM_F_CLEARBG` = 1: the BG shows through.
  - `TM_F_EMPTY` = 2: a cell never written; nothing is drawn.
  - Colours are **palette indices**, so iCE / bright / 16-colour export are lossless. A FG / BG
    picked anywhere else maps to the nearest layer colour (`TM_nearest%`).
- **The palette follows the kind** (`TM_pal_kind`). ASCII / ANSI use EGA in **VGA order** (0 black,
  1 blue, 2 green, 3 cyan, 4 red, 5 magenta, 6 brown, 7 grey, +8 bright). PETSCII uses the
  **C=64's 16 in its own order** (0 black, 1 white, 2 red, 3 cyan, 4 purple, 5 green, 6 blue,
  7 yellow, 8 orange ... 15 light grey). A PET font (`PETSCII PET 8x8`) gives the PET's two.
  `TM_pal_switch` changes the palette and remaps every cell's FG / BG to the nearest new colour; a
  kind change on the bar does this inside one undo step.
- `TOOLS/TEXTMODE.BI/BM` is **pure**: it reads nothing of DRAW's but `TEXT_LAYER_POOL_SIZE`, so
  the unit test runs it headless. Run unit binaries with `env -u DISPLAY -u WAYLAND_DISPLAY`: a
  runtime error otherwise opens a dialog on the desktop.

## Files

| File | Role |
|---|---|
| `TOOLS/TEXTMODE.BI/BM` | `TM_` grid model: on / off, cells, resize, insert / delete rows + cols, rects, blocks (`TM_block_make$`, flip / rotate with CP437 glyph maps `TM_glyph_maps_init`; a PETSCII layer flips with `glyphs = FALSE` and then `TM_block_remap$` by `TM_FMAP` from `TM_font_maps` in TEXTMODE-EDIT - built from the layer's font atlas: same glyph, else an exact twin (same half first, the reversed set included), else nearest within an eighth of the cell, else kept; ECM only glyphs 0-63; cached by font + ECM, test `textmode-petscii-flip.sh`), palettes, SAUCE fields, `TM01` serialize |
| `TOOLS/TEXTMODE-EDIT.BI/BM` | glue: font atlas (`TM_atlas%`, 1 byte per pixel, 6 fonts kept), the grid image `TM_IMG(slot)` + partial redraw (`TM_changed`, `TM_draw_cells`), cursor, the bar's settings `TMS`, actions 2800-2829 (`TM_action`), start / re-edit (`TM_start%`, `TM_begin_edit`), canvas fit, keys (`TM_owns_key%`, `TM_keyboard%`, `TM_key`), colour keys, blocks / float / stamp (`TMSEL`, `TMFLT`), F-key sets, typing (`TM_type`: TDF face, PETSCII screen codes, `TM_put_char`), session undo |
| `TOOLS/TEXTMODE-IO.BI/BM` | files: `TM_import_file%` (ANSI importer `ANS_parse_raw%` → cells, SAUCE `TM_sauce_read`), `TM_export_file%` (`.ans` / `.asc` / `.bin` + `TM_sauce_build$`), PETSCII `.seq` in / out (`TM_import_seq%`, `TM_seq_stream$`), `.bas` (`TM_bas_stream$`) |
| `GUI/TEXTMODE-BAR.BI/BM` | the Text bar's controls `[TEXTMODE] [kind v] CANVAS FONT [IMPORT] [EXPORT] [ICE COLOR] [9PX] [EDIT SAUCE]`, its dropdown (`TMB.dd`), tooltips (39000+), QA dump lines (`TMB_dump$`) |
| `GUI/TEXTMODE-PANEL.BI/BM` | the TEXTMODE dock panel (`TXP_`, `DP_TEXTMODE`): every TEXTMODE control in collapsible sections; see "The TEXTMODE panel" below |
| `GUI/TEXTMODE-SAUCE.BI/BM` | the EDIT SAUCE window (`TM_sauce_dialog`, a UX form on `GUI/UX-WINDOW`) |

Hooks elsewhere:
- `GUI/TEXT-LAYER.BM`: `TEXT_LAYER_render` hands a TEXTMODE slot to `TM_render`.
  `TEXT_LAYER_serialize$` / `deserialize` append / read the `TM01` block, so text undo, history
  payloads and duplicate carry the grid.
- `TOOLS/TEXT.BM`: `TM_session_end` on commit, giving one global `HISTORY_KIND_TEXTMODE` step per
  editing session. The cursor is drawn through `TM_draw_cursor`.
- `INPUT/KEYBOARD.BM`: `TM_keyboard%` goes first. `INPUT/INPUT.BM`: `TM_owns_key%` keeps
  dispatched bindings off keys TEXTMODE uses.
- `INPUT/MOUSE.BM`: `TM_mouse_press%` / drag / release.
- `GUI/CHARMAP.BM`: `TM_charmap_pick`. A click types the glyph and makes its row the F-key set.
- `GUI/TEXTMODE-FKEYS.BI/BM` (R4-48, Rick 2026-12-08): the FKEYS dialog (`TM_fkeys_dialog`, action
  `TM_ACT_FKEYS` 2822, the Text bar's `TMB_FKEYS`): Icy Draw's "F-Key Character Set", a UX form in `UXW_` since 2026-12-25 - SET 1-12 joined
  buttons, the canvases KEYS and GRID (32 x 8 of the layer's glyphs, `TMFK_sheet&` from the atlas), CODE
  (typed; a refused number gives the key back `TMFK_KEPT`), EMPTY THE KEY, DEFAULTS THIS SET / ALL 12 SETS, RESET (all sets to
  `TM_FKEYS_DEF`), OK = `TM_FKEYS` + `CFG.TEXTMODE_FKEYS` (`TM_fkeys_str$`: 12 x 24 hex, comma split;
  "" = the defaults; read back by `TM_fkeys_from`) + `CONFIG_save` + the shown set picked. Edits a
  copy (`TMFK_WORK`). Dump `.fkeys` (`FKD` / `FKS` / `FKC SET_n F:n CODE EMPTY THISSET ALLSETS OK ...`). Twelve sets
  now (PabloDraw's 0-11 = Icy Draw's 1-12; a saved set 12-15 loads as 5). `TM_fkey_set_keys`:
  Alt+F1-F12 or Ctrl+F1-F12 (exactly one of them held) pick 0-11 (edge slots 32-43); with `CFG.TEXTMODE_ALT_FKEYS` (Settings > TEXTMODE > ALTERNATE FKEYS, R4-68) Ctrl+Alt+Shift+F1-F12 instead (`TM_fkey_set_name$` = the keys, for hints).
- **Rebindable keys** (R4-67, Rick 2026-12-08): every TEXTMODE hotkey is key SLOT n = action
  `TM_KEY_BASE` (2840) + n (`TM_KEYS` 66; the slot list in TEXTMODE-EDIT.BI - 0-51 are the old
  edge / repeat ids, 52-53 undo / redo, 54-65 typing F1-F12). `TM_register_keys` (from
  `INPUTS_register_all`) registers each as a QUERIED keyboard bind: `dispatched` FALSE (the
  dispatcher never fires it) + `INPUT_BINDS.queried` TRUE, `requireCtx CTX_TEXTMODE_EDIT` (bit 18,
  set while `TM_edit_slot%`), category `CAT_TEXTMODE` ("TEXTMODE" in Customize Controls). The
  editing loop asks `TM_hot%(slot)`: any of the slot's binds (`TM_KB`, cached by `TM_keys_index`
  - rebuilt when `BINDINGS_GEN` / the bind count changes) has its key down (`TM_key_down%`:
  letters either case, F11 / F12 by both codes) with EXACTLY its Ctrl / Alt / Shift. The bindings
  engine treats queried like dispatched for rebinding (`BINDINGS_apply` pass 1 / 3, the
  keymap-wins pass among queried binds only, `BINDINGS_hotkey$`, `CTRL_bind_rebindable%`), and
  `BINDINGS_find_conflict%` keeps TEXTMODE binds and DRAW's own apart (the ctx bit). `TM_owns_key%`
  also owns any key a slot was moved to (`TM_key_bound%`). ALTERNATE FKEYS moves the F-key sets'
  DEFAULT keys (`TM_fkey_binds_sync`: def* + live when not overridden; the Ctrl ones become none).
  Menus show `TM_key_name$(slot)`. SHORTCUTS.md's index marks them `queried`. Test
  `textmode-rebind.sh` (a DRAW.bindings in `$QA_CONFIG_DIR`). QA dump
  `<dump>.fkeys`: `FKD open result set sel`, `FKS c1..c12`, `FKC name x y w h`, `FKG x y cw ch cols
  rows`; `textmode-fkeys.sh`.
- `TOOLS/DRW.BM`: the `.draw` **v31** TEXTMODE section (count + per layer `TM_serialize$`).
  `TM_reset_all` runs on every document load / new.
- `GUI/COMMAND.BM`: `CASE 2800 TO 2829` → `TM_action`.

## Rendering

Each slot keeps its grid as pixels in `TM_IMG(slot)`. An edit redraws only the cells it touched
(`TM_changed s, c1, r1, c2, r2, FALSE`); a size / font / palette change passes `full = TRUE` and the
next `TM_img_ensure` rebuilds it all. `TM_render` copies the image into the layer, so typing never
re-renders the screen. `TM_draw_cells`:
- draws the BG (none when clear / empty), then the glyph in FG;
- for a 9 px cell, repeats the glyph's last column for C0-DF, as VGA does;
- shows BG 8-15 as 0-7 without iCE (blink), **except on PETSCII**, where 8-15 are colours of their
  own.

**iCE follows a bright BG (R4-35, Rick 2026-12-07).** On an ANSI layer, choosing a BG of 8-15 while
iCE is off turns iCE on (`TM_ice_follow_bg`, called after `TM_color_keys` in `TM_keyboard%`; a status
flash says so). It acts only when the BG *changes* to a bright one, so turning iCE off by hand with a
bright BG chosen sticks until the next bright pick. ASCII and PETSCII layers are left alone. QA:
`textmode-ice-auto.sh`.

The cell size follows the font's atlas (`TM_img_ensure`). `TM_fit_canvas` sizes the canvas to the
grid (at most `TM_CANVAS_MAX_PX` = 16384) and asks first when that would cut picture pixels.

## Editing

States EDIT → BLOCK (marking / marked, `TMSEL`) → FLOAT (lifted block, `TMFLT`; stamp mode). Keys:
SHORTCUTS.md "TEXTMODE ART"; the table in `PLANS/TEXTMODE-ART.md`. Rules:
- **Ctrl / Alt combos use `_KEYDOWN` edges** (`TM_edge%` / `TM_rep%` with ids 0-47), never
  `_KEYHIT`. Plain typing drains `INKEY$`, like the Text tool, so fast typing and OS auto-repeat
  are kept.
- **Alt+X** flips a selected block or float, else swaps FG / BG (action 517). It is DRAW's EXIT
  everywhere else.
- **Canvas recording (R4-39, Rick 2026-12-08).** A session's edits live on the Text tool's undo
  stack (the global history gets one step at the end), so `TEXT_UNDO_SEQ` - bumped by every
  `TEXT_UNDO_push` / `_undo` / `_redo` - is part of `CREC_sig$`: each settled edit is a frame,
  labelled TEXTMODE (TEXT on an ordinary text layer). QA `textmode-timelapse.sh`.
- **Block keys without Alt (R4-37, Rick 2026-12-08).** While `TMSEL.state` or `TMFLT.active`, a
  typed key goes to `TM_block_key` (from `TM_key`) instead of the grid: B / E / F / R / S / X / Y /
  U do what Alt+ does (a float's T / O / U blend comes first), Backspace erases a marked block,
  anything else flashes the keys that work. F-keys type nothing either. Esc / Enter / arrows /
  Home ... are unchanged. Before, a key dropped the float and typed - so a stamp float was lost to
  a plain X, and the next Space typed a space. QA `textmode-block-keys.sh`.
- **Stamp with the mouse (R4-34, Rick 2026-12-07: "let the mouse paint with the stamp like a
  custom brush").** The keyboard stamp still works, and the mouse can paint with a stamp float
  (Alt+S, Ctrl+Alt+V) too:
  - **Following:** the float follows the pointer, centred on its cell. `TM_mouse_hover` is called
    from `MOUSE_dispatch_tool_release` on button-up frames with the Text tool. It only moves when
    the pointer reaches another cell (`TMFLT.hc / hr`). `TM_stamp_hover_init` notes the pointer's
    cell when stamping starts, so Alt+S with the mouse resting on the grid leaves the float where
    the keys put it.
  - **Stamping:** a press on the grid stamps (`TM_mouse_press%`: `TM_stamp_follow`,
    `TM_stamp_undo`, `TM_float_stamp`; `TMSEL.drag = 3`). A drag stamps at every cell it enters.
    Off the grid nothing happens. T / O / U blend as for any float.
  - **Undo:** one step per press, and per Space. `TM_stamp_undo` pushes the grid without the
    float. Ctrl+Z / Ctrl+Y no longer drop a stamp float. `TEXT_UNDO_undo` / `_redo` call
    `TM_float_before_undo` (the float comes off the grid, so the redo copy has no float) and
    `TM_float_after_undo` (a stamp floats on over the restored grid; a float being moved is
    dropped, because the step already put the grid back).
  - **Ending:** Esc cancels as before. Enter after the mouse has stamped (`TMFLT.mouse`) ends
    like Esc, so no extra copy is left where the pointer happened to be. Without mouse stamps,
    Enter puts the float down as before.
  - A stamp float is a brush, never put down implicitly (Rick 2026-12-12: "i clicked 9px on the textmode panel and it stamped it down"): `TM_float_drop` takes a stamp float off its slot (`TMFLT.slot`, set in `TM_float_begin`) and clears the mark, so every implicit drop (`TM_apply_grid`, `TM_session_end` - now first, so the history step records the grid without it -, a click off the grid, SAUCE, Ctrl+A ...) stamps nothing. Only Space / click / drag (`TM_float_stamp`) and Enter with no mouse stamps (`TM_float_put`) leave its cells. `TM_apply_grid` floats the stamp again where it was (a grid / font change keeps it loaded). QA `textmode-blocks.sh` 2e.
  - Ending a stamp leaves nothing marked (Rick 2026-12-12: Esc "maintains the selection block"): `TM_float_cancel` (only ever a stamp: Esc, Enter after mouse stamps, another bin picked) ends with `TM_sel_clear`, and so does Enter on a stamp put down with Space; a moved / pasted block stays marked after Enter as before. QA `textmode-blocks.sh` (`sel_none`).
  - QA: `textmode-stamp-mouse.sh`.
- **Undo, two levels.** While editing, every edit calls `TEXT_UNDO_push` (the Text tool's stack:
  the whole slot serialized, grid and cursor included), and Ctrl+Z / Ctrl+Y walk it. On commit,
  `TM_session_end` records one global `HISTORY_record_textmode` step (before / after
  `TM_content$`). Dialogs used outside an editing session (EDIT SAUCE) record their own
  `HISTORY_record_textmode` step.
- `TMS` (the bar's choices) is what the next TEXTMODE layer is made with. While a layer is being
  edited, the bar shows and changes that layer, and `TM_begin_edit` syncs `TMS` from it.
  `TM_apply_grid` mode 2 (CANVAS / kind) resizes and sets the font; mode 1 (FONT) sets only the
  font; mode 3 (9PX) changes neither. All three then remap the palette and refit.
- **ICE COLOR / 9PX act on the layer in front of you (Rick, 2026-12-07).** With nothing being
  edited, `TM_action` first calls `TM_open_target%`: the current layer if it is TEXTMODE, else the
  topmost TEXTMODE layer by zIndex, re-entered with `TM_re_edit` - so 9PX re-renders that layer,
  never makes a new one. `TM_fit_canvas` grows / shrinks the canvas to the grid; `TM_black_grown`
  fills the strips it gains on the bottom picture layer (`TM_bottom_pic%`: the lowest IMAGE / AI
  layer) with opaque black - only when the old edge pixel there is opaque (a see-through canvas
  stays see-through); never BG / FG / gray. `TM_pixels_outside%` ignores opaque black on that
  layer, so 9PX off trims the strip without the "pixels outside" question. Characters are kept.
- **Fonts (Rick, 2026-12-07):**
  - A CANVAS pick brings its font (`TM_canvas_fontsel%`): 80X25 `_FONT 16`, 80X50 `_FONT 8`, and
    PETSCII (any canvas) the PETSCII font. ANSI / ASCII 40X25 gets `_FONT 16`.
  - A font picked off the Text bar's own font list while TEXTMODE is on (`TEXT_BAR_select_font` →
    `TM_font_picked`) becomes the TEXTMODE font if `TM_font_fits%` (QB64's built-ins, bitmap
    fonts): the edited layer's (mode 1, undoable), else the next one's. Anything else other than
    QB64 8x16 / 8x8 / PETSCII is `TM_FONTSEL_OTHER` (-1), named in `TMS_FONT`. TrueType and colour
    bitmap fonts flash a status hint and change nothing. TheDraw fonts are left alone, because
    typing stamps them.
  - The other way, KIND / CANVAS / FONT picks set the font list to the TEXTMODE font
    (`TM_bar_font_sync`, guarded by `TM_FONT_SYNC`), unless the list holds a TheDraw font.
  - Everything else follows too (Rick 2026-12-08: "they need to match"): `TM_font_follow`, once a
    frame from `LOOP_start`, keys on the edited layer's `TM_FONT` (else, TEXTMODE on, the next
    layer's `TM_fontsel_name$`) against `TM_FONT_SEEN` and syncs on a change - an opened /
    converted / imported file (SAUCE / XBIN font), an undo, another layer. A font TEXTMODE can't use
    picked off the list (`TM_font_picked`, TrueType / colour bitmap) clears `TM_FONT_SEEN`, so the
    list goes back next frame; the wheel on the font button steps only through `TM_font_usable%`
    fonts (fixed-cell, TheDraw, C=64 TTF) while TEXTMODE is on.
  - PETSCII is the exception: the list shows `TM_PETSCII_TTF` ("C64 Pro v1.0 STYLE") at size 8,
    unless it already holds a C64 TTF (`TM_is_c64_ttf%`) or a PET bitmap font. Picking a C64 TTF
    off the list sets fontSel PETSCII (the layer itself always draws from the PETSCII bitmap fonts).
    Both call `CHARMAP_want_unicode`, so the char map opens on its first Unicode page: Style's C=64 fonts put
    screen code n at U+EE00 + n / U+EF00 + n (unshifted / shifted; v1.0, the one shipped) or
    U+E000 + n / U+E100 + n (later releases) - `TM_c64_pua_set%` knows both. A click there types
    `TM_cp_code%` (cp AND 255).
  - [Linux, QB64-PE v4.6] QB64-PE clips every TrueType glyph to the font's line box, and C64 Pro
    draws its top row above it, so canvas text in it loses that row at every size (probe:
    sizes 8-12). The char map draws those cells of a C64 TTF from "PETSCII unshifted /
    shifted 8x8" instead (`CHARMAP_petscii_cell%`). The TEXTMODE layer is unaffected.
- **Typing:**
  - A TheDraw face picked on the bar: `TM_tdf_type%` stamps the letter's cells, skipping blank
    ones, and moves past it by width + gap + extra spacing. Enter steps down a letter's height
    (`TM_line_rows%`).
  - Each typed letter is noted (`TM_tdfl_push`: slot, cell, advance, the cells it covered,
    its own cells; `TM_TDFL_*`). Backspace at the last letter's end lays the covered cells back
    (`TM_tdf_back%`; letters overlap under a tight spacing, so clearing would bite the one
    before) - only while its cells still match, else a plain Backspace and the list resets.
    Left / Right step letter to letter (`TM_tdf_arrow%`). Typing anywhere but after the last
    letter starts a new run. The TheDraw Fonts dialog opens on the face in use
    (`TDFB_LAST_FACE`).
  - A font / 9PX change resizes the cells: `TM_grids_follow` gives the character grid the new
    cell (`CHARMAP_char_grid_update_size` reads the edited TEXTMODE layer's cell, else the current layer's (`TM_io_slot%`), else with TEXTMODE on and no layer `TMS.nineCol` makes an 8 wide font 9; `CHARMAP_char_grid_follow` in LOOP_start re-sizes it when the current layer / its cells change - Rick 2026-12-14 "rendering at 8px even when 9px is on", test `textmode-chargrid-9px.sh`) and DRAW's
    grid too while it matched the old cell. Alt+E erases a block (`TM_block_clear`).
  - A PETSCII layer: typed ASCII becomes screen codes (`TM_ascii_sc%`).
  - F-keys and the char map type the raw code (`TM_put_char`).

## Files in and out

- **Open** (R4-44, Rick 2026-12-08): File > Open, the command line, an OS drop (open here) and
  the Browser (open / drop on the canvas) open `.ans .xb .bin .xbin .tnd .asc .nfo .diz .txt`, and
  (R4-62) PETSCII `.seq` / `.petmate` (`TM_is_text_art%`) as a new document holding one TEXTMODE layer: `TM_open_document%` parses
  first (`ANS_parse_raw%`), makes a canvas of the grid's size (`DRW_create_canvas_at_size`,
  capped by `TM_MAX_COLS` / `TM_MAX_ROWS` / `TM_CANVAS_MAX_PX`), then `TM_import_file%` - so the
  file is editable cells, not pixels. File > IMPORT ANSI still renders pixels. The Open filter
  has a TEXTMODE category, and ALL SUPPORTED lists the text-art types (FILE_DIALOG's
  `FD_FILTER_ENTRY.pattern` is 512 long since: at 128 the list was cut and `.nfo .diz .txt`
  vanished). A 300,000-line `.txt` opens capped (an alert says so).
  - `.seq` / `.petmate` (R4-62, Rick: "add .seq and .petmate (check ~/git/kaleidotron) to open
    too"): `TM_open_document%` sizes the canvas cols x 8 by rows x 8 first (`TM_seq_grid$` /
    `TM_petmate_grid$`), then `TM_import_file%` (.petmate → `TM_import_petmate%`). `.petmate` =
    kaleidotron's decode/petmate.rs format: JSON `{version, screens, framebufs:[{width, height,
    backgroundColor, borderColor, charset "upper"|"lower", framebuf [[{code, color}]]}]}` (or the
    flat `screencodes` / `colors` form); screens stack vertically, one screen colour (`TM_BG_ONE`)
    when they share one. A small JSON reader lives beside it (`TMJ_ws&` / `TMJ_end&` /
    `TMJ_get$` / `TMJ_item$`). Written back by `TM_petmate_stream$` (one screen; a cell on a BG
    other than the screen colour goes out reversed: code XOR 128, FG = its BG) - Save / Ctrl+S /
    EXPORT. Browser thumbnails: `TM_petscii_file_image&` (via `gj_tc_render`). QA
    `textmode-open.sh` (`k-petscii.seq`, `l-work.petmate` two screens + write-back).
- **ASCII's characters** (2026-12-25): the grid `TC_MASK(, TC_ASCII)` is the one truth; the four set switches put
  characters in / out of it (`TC_in_set%` / `TC_set_on%`), USE ONLY overrides it until a grid click takes it over
  (`TC_only_to_grid`). `gj_tc_ascii` uses exactly those. DETAIL 0 = `ink_grid()`, kaleidotron's matcher by ink. Presets:
  `MAP=` 64 hex. `TCP_seed_fix` replaces an untouched old shipped preset, keeps a saved-over one and writes the new one
  beside it as "<name> KALEIDOTRON". QA `textmode-convert-ascii.sh`.
- **CONVERT TO > ANSI / ASCII / PETSCII** (R4-49, Rick 2026-12-08: "right click on the AI layer,
  convert to > ASCII, ANSI, PETSCII", like kaleidotron): `GUI/TEXTCONV.BI/BM` (`TC_`) + the matchers
  in `native/textconv.h` (-O3). `gj_tc_petscii` = kaleidotron's `petscii_grid` (`src/thumb.rs`) - one
  global bg (least block-only error, or forced), per cell every glyph x nearest fg, non-block
  penalty from purity. ANSI + ASCII were rewritten 2026-12-08 (Rick: "the ANSI conversion sucks
  ... the petscii is AWESOME, the ASCII and ANSI is not good"; Icy Draw / Moebius / PabloDraw have
  no picture converter to borrow from - Icy Draw pastes a picture as a Sixel layer) as one shape
  matcher, `match_grid`: per glyph (its real bitmap, from the atlas) the cell is scored on
  sub-block coverage (shades read as the mix they show) + pixel-exact (`pixW` = 0.15 x DETAIL) +
  the cell's tone (`toneW`), the least-squares F*, B* solved per glyph and the 3 nearest allowed
  palette colours of each tried exactly, a chroma penalty for two-hue shades (SMOOTH), glyph
  penalties, cell Floyd-Steinberg error diffusion (DITHER, clamped +-96), all in OKLab x 255 with
  the a / b tint weighed x2 (dark browns stay brown). `gj_tc_ansi(..., glyphs, pal, palN, prm[9])`:
  space / 219 / the chosen shades (each + 30 x np: flat areas stay flat) / halves / 254; ALL GLYPHS
  > 0 adds the rest of the font at (1 - all) x a penalty; bg 0-7 unless iCE; fg = bg cells come out
  as 219 (black: a space). `gj_tc_ascii(..., prm[2] = dither, detail)`: lightness only (white ink
  on black, inverted for INVERT), 1st..99th percentile stretch mixed 30% with histogram
  equalisation, gamma 1.2, scaled to the set's densest glyph; coarse sub-blocks (gw/2 x gh/4: a
  letter is picked by its ink, not its outline), toneW 3, a bonus for repeating the left / upper
  cell's glyph (runs, not a jumble of look-alikes); then COLOUR = the palette entry (not paper)
  nearest in OKLab to the cell's mean, brightened ^0.75, else the ink. Tuned by eye on Rick's AI
  turkeys against chafa; `gj_tc_adjust` (kaleidotron's adjustment chain, below) first;
  `gj_tc_render` + `gj_tc_shrink` the preview). Each box-shrinks the layer (alpha weighted) to the
  grid's pixels (cols * cellW x rows * cellH), so the glyph masks are the TEXTMODE atlas
  (`TM_ATLAS_BITS`, copied into a `_MEMNEW` block). Out: int32 per cell `ch | fg << 8 | bg << 16`,
  bit 24 = see-through (-> `TM_F_EMPTY`). Actions 2830-2832 (`TC_ACT_ANSI` + `TC_*`; command
  palette "LAYER: Convert to ..."), the layer right-click menu (`TC_can_convert%`: pixels, not a
  group / symbol child / TEXTMODE layer) and Layer > CONVERT TO flyout. `TC_dialog%` (EXPL_
  controls; options in `TC` for the session, `TC_defaults`: ANSI dither 0.3, smooth 0.5, detail 1,
  all glyphs 0; ASCII dither 0, detail 1, printable + colour; PETSCII purity 1), `TC_make_layer`: `LAYERS_new_text%` above the
  source (`CURRENT_LAYER%` = it first), `TM_on` + font + `TM_pal_kind`, cells, iCE when a bright
  bg, PETSCII `TM_BG_ONE` + scrBg 0, `TM_fit_canvas` only when the grid is bigger than the canvas,
  `HISTORY_record_layer_add` (one undo), `TM_begin_edit`. Grid: FIT = canvas \ cell (the picture
  stretched by under a cell to fill it); COLUMNS n = rows from the picture's shape. QA dump
  `<dump>.tconv`: `TCD open result kind cols rows gw gh bg ms sat con` (SATURATION / CONTRAST x 100),
  `TCS cells glyphs clear`, `TCV zoom aa panx pany pvw pvh fullw fullh split wB wA`, `TCN nine cellW`, `TCM view allowed hex`, `TCG x y cw ch`, `TCO |only`, `TCLK locks`, `TCK key value` (x 100),
  `TCP mod |name`, `TCW x y w h screenw screenh`, `TCL open x y w rowh top n`, `TCC name x y w h dis`
  (true = 1). Tests: `DEV/textconv/unit.cpp`, `QA/tests/textmode-convert.sh`,
  `QA/tests/textmode-convert-presets.sh` (scratch `XDG_DATA_HOME`).
- **The CONVERT dialog, round 4r** (Rick 2026-12-08: the buttons fell off the bottom; "zoom in to
  see the actual rendered ansi at 50% and 100% ... pan ... sliders with ... shift+wheel, wheel, and
  click to edit ... presets ... saved, overwritten, and deleted"):
  - **The window is a UX form since 2026-12-25** (`GUI/UX-WINDOW`; `TC_html$` builds it, one options
    column `OPTS` that scrolls, tabs ADJUST | BLOCKS | CHARACTERS, preview `TCPV` and the grid
    `TCGRID` as canvases). Ids are the QA names with `_` for `:` (`V:COLUMNS` = `V_COLUMNS`).
    `TC_pull%` takes the form's changes, `TC_push` shows DRAW's: a frame in which a button changed
    something pushes, it never pulls (else the old value comes straight back). `TC_place` finds the
    canvases each frame, `TC_spot$` says what the mouse is on, `TC_mouse%` drags. `UXW.tabq`: Tab
    with no field being typed in = the next kind. `TC_free_images` comes BEFORE `UXW_close`: the
    preview image holds the dialog's font.
  - Views (`TC_VIEW`, `VW:0-3`): YELLOW LINE (source | text, `TC_SPLIT` = the text's share, starts
    0.5; the line drags anywhere, middle-click = the middle), BOTH, TEXT, SOURCE.
  - Presets in the dropdown: `(CHANGED)`, DEFAULT, LAST USED (`.last.tcp`, written at CONVERT), then
    the saved ones; RESET at the foot = the kind's defaults.
  - Sliders: one table `TC_SL*` (`TC_sl_setup`: key, label, range, step, default, `TC_F_*`
    format, `TC_K_*` kinds mask, column). One row per key AND kind (DITHER is ANSI's and ASCII's,
    each its own field). Every option is read / written by key: `TC_get!` / `TC_put` (also the
    switches: FONT8 LOWER HALVES LIGHT MEDIUM DARK ICE AUTOSCREEN COLOUR INVERTCH UPPER BLOCKS BOX
    CONTROL); sliders, presets and QA all go through them. A slider and its number
    box share a name in the form; the wheel, Shift+wheel, middle-click and a double-click on the
    slider or the name are the library's value keys. COLUMNS shows `TC_COLS` (FIT = `TC.cols`
    0), SCREEN shows the auto colour and setting it turns AUTOSCREEN off.
  - ADJUST: `gj_tc_adjust(img, w, h, prm[11])` = kaleidotron's default op order (brightness,
    contrast, gamma, shadows, highlights, posterize, invert, hue, saturation, vibrance, sharpen;
    see-through pixels skipped), ranges = kaleidotron's. `TC_adjusted&` caches the adjusted
    source in `TC_ADJ` keyed by `TC_adj_sig$` ("" = none: `TC_SRC` itself).
  - Preview: `TC_run` renders the cells 1:1 into `TC_FULL`; `TC_preview_draw` shows it at
    `TC_ZOOM` (`TC_Z_FIT/50/100/200`; FIT = whole times when >= 1) panned by `TC_PANX/Y` (zoomed
    px; `TC_view_size` / `TC_view_area` / `TC_pan_clamp`; `TC_set_zoom` keeps the middle). Under
    100% with `TC_AA` it uses `TC_PREV` = `gj_tc_shrink` at that size (`TC_PREV_KEY`), else a
    nearest `_PUTIMAGE` of the source rectangle. Scrollbars `HBAR` / `VBAR` (`TC_SB` thick,
    `TC_thumb`, `TC_bar_jump`), drags in `TC_DRAG` (`TC_DR_PAN` / `HBAR` / `VBAR` /
    `TC_DR_SLIDER` + row), ended when `mb1raw` lifts. `TC_free_images` at close.
  - 9PX (Rick 2026-12-08: "a [x] 9px font width in this too above preview"): the `NINE` check after
    SMOOTH, `TC.nine` (starts as `CFG.TEXTMODE_9PX`; dialog state, not in presets). `TC_nine_on%` =
    ANSI / ASCII with it on (a stamp: the layer's `nineCol`, the box greyed; PETSCII never);
    `TC_cw%` = the font's width + 1. The matchers still work on 8 px glyphs; FIT counts `TC_cw%`
    cells and the rows keep the shape with it (`TC_grid`), `gj_tc_render(..., nine)` draws the
    ninth column (192-223 repeat the eighth, else BG - as `TM_draw_cells`), `TC_make_layer` sets
    `nineCol`. QA dump `TCN nine cellW`.
  - kaleidotron's controls, ADDED (R4-64 / R4-65, Rick 2026-12-08: "i love what you have,
    already, i just want to have more control. don't lose what we have but suplement it") - every
    new option's default gives the old result exactly:
    - ROWS (`TC.rows`, 0 = the picture's shape; slider "ROWS" beside COLUMNS, handled like it in
      `TC_sl_set%` / `_type%` / `_reset%`): `TC_grid` - ROWS alone = the columns keep the shape,
      both = that grid (stretched), FIT clears both. Size chips (`G:WxH`) set both.
    - Column B's views (`TC_PICK`: 0 ADJUST, 1 BLOCKS, 2 CHARS; tabs `W:n`, RESET per view).
      BLOCKS (ANSI): `TC_block$` = checkbox `BK:<key>` (LIGHT / MEDIUM / DARK / SQUARE /
      HB_UP / HB_DN / HB_LT / HB_RT, + `BK:HALVES`: the same options as column A's) + the glyph
      (`TC_glyph` from the atlas) + a USE slider (`USE_*`, table column 3, drawn with lw 0).
      Native `gj_tc_ansi` prm 9-16 = the uses: bias (0.5 - u) x 2400 x cell px on the candidate's
      error (0.5 = none), 17 square on, 18-21 the halves, 22 swap (INVERT: FG / BG swapped; no
      iCE → BG & 7). CHARS: `TC_MASK(code, kind)` (1 = allowed), passed to all three matchers as
      `allowed` - only when < 256 allowed, so ALL is byte-for-byte the old path. The 16 x 16
      grid (`TC_grid_paint`, sheet `TC_pick_sheet` via `gj_tc_render`, 8 x 8 fonts at 2x, cells
      `TC_PK_CW` x `TC_PK_CH`), click / drag paints (`TC_DR_CHARS`, `TC_PICK_PAINT`), ALL / NONE
      / INVERT. Empty sets are safe: ANSI falls back to 32, ASCII always has 32, PETSCII 32.
    - ASCII USE ONLY (`TC_ONLY`, a text field) → `gj_tc_ascii` onlyP / onlyN
      (the four set switches greyed while set). PETSCII PALETTE (`TC.c64pal`, chips `PL:n`:
      COLODORE = `TM_HEX_C64`, `TC_HEX_PEPTO` / `_PETMATE` / `_VICE` - kaleidotron's, VIC order);
      `TC_make_layer` copies `TC_PAL` into the layer's `TM_PAL` when it is not Colodore.
    - Presets: keys ROWS, SQUARE, HB_*, USE_*, SWAP, PALETTE; `CHARS=` 64 hex digits (bit 3 of a
      digit = its first code) when not all, `ONLY=` hex; `TC_kind_defaults` resets them (mask all,
      ONLY ""). `kaleidotron-presets.py` maps shade_half_on / _use (F5-F8), shade_invert,
      shade_fit_rows / petscii_rows, petscii_palette (k 0-3 petmate / colodore / pepto / vice →
      2 / 0 / 1 / 3), ascii_chars → ONLY; shade_f1-f3 are kaleidotron's tone levels, not uses.
    - QA dump `TCM view allowed hex`, `TCG x y cw ch` (CHARS open), `TCO |hex`; test
      `textmode-convert.sh` section 7.
  - Round 4s (R4-66, Rick 2026-12-08 evening):
    - Split preview (Photoshop's save-for-web): `TC_panes` gives `wB` / `wA`; one pan / zoom for
      both: the view is measured on the narrower pane (`TC_pane_w%`), the hbar spans the box
      (`TC_hbar_len&`). The source = `TC_SFULL` (ADJUSTED, at `TC_FULL`'s size, cached by
      `TC_SFULL_KEY`), its AA cache `TC_SPREV`; `TC_pane_draw which`. Moving the line never
      reconverts.
    - Presets: `[<] combo [>]` (`P:PREV` / `P:NEXT`) + the wheel over any of the three →
      `TC_preset_step%(d)` (round the list; none loaded = first / last).
    - Image menu (parent 8): `---` + 2830-2832, enabled by `TC_can_convert%(CURRENT_LAYER%)` in
      `CASE 2830 TO 2832` (greys Layer > CONVERT TO too). QA dump `MENUX ids` = the open menu's
      greyed rows (GUI/DOCK).
    - Per kind: `TC_kind_to k` saves the old kind's `TC_KOPT` / `TC_KPRESET` / `TC_KMOD` /
      `TC_KSEEN` and brings k's back (or its defaults); `nine` / `autoH` cross over. Every kind
      switch (K:*, Tab, `TC_action`) goes through it, so a preset never shows under another kind.
    - AUTO HEIGHT (`TC.autoH`, start TRUE, `AUTOH`): FIT with both cols and rows set → rows 0 (keeps
      the columns); otherwise FIT → both 0 (the canvas fit).
    - Slider text: `TC_dec$(v, places)` formats by integers (STR$ gave `-7.000000000000001D-02`);
      `TC_num$` 2 places, `TCP_num$` 4.
    - SQUARE (254) off by default (Rick: "not authentic"): `TC_kind_defaults`, BRESET, the python
      DEFAULTS (shipped presets regenerated with `SQUARE=0`).
    - BLOCKS locks: `TC_BLOCK_LOCK(0 TO TC_LOCKS)` (0 LIGHT 1 MEDIUM 2 DARK 3 SQUARE 4 HALVES
      5-8 HB_UP DN LT RT; keys `TC_lock_key$(i, 0 on / 1 use)`), `TC_lock` draws the layer panel's
      lock icons 2x (`LK:n`, `TC_LOCK_W` column); `LK:NONE` = UNLOCK ALL on the view's top row.
      `TCP_load%` reads the locked values first and puts them back after the file (ANSI); not in
      presets, kept for the session. QA dump `TCLK` 9 x 0/1. Test section 8.
  - Presets: `TCP_*`, `<data>/CONVERT-PRESETS/<KIND>/<name>.tcp`, `KIND=` then `KEY=VALUE`
    (`TCP_keys$(kind)`: the kind's keys + the 11 ADJUST; COLUMNS raw `TC.cols`, 0 = FIT; SCREEN raw
    `TC.bg`). `TCP_load%` starts from the kind's defaults + `TC_adjust_reset`, applies the keys it
    knows, then `TC_stamp_fix` (a stamp keeps its layer's iCE / screen colour). Shipped presets
    `ASSETS/PRESETS/CONVERT/<KIND>/`, copied by `TCP_seed` once per name ever (`.examples-copied`
    there, as the Pen presets). They are made by `DEV/textconv/kaleidotron-presets.py` from Rick's
    kaleidotron `app.ron` (`pixelfx`, convert_method 7 / 8 / 9) + DRAW's own (`DRAW_PRESETS`); the
    adjustments transfer exactly, the ANSI / ASCII options by a mapping (DITHER 0.3 x shade_amount,
    DETAIL 0.7 + shade_detail ...), palettes / post FX / pixelate not at all. `TC_PRESET` +
    `TC_PRESET_MOD` (`TC_mod` on any hand change; cleared when the kind changes), the list
    `TC_list_box` / `TC_list_draw` under `P:LIST`, `TC_preset_save%` / `TC_preset_delete` ask via
    `DRAW_message_box%` / `DRAW_input_box_ex$`. The dialog registers ~100 controls (BLOCKS view): `EXPL_MAXC` 192.
  - **MAINTAIN ASPECT** (`TC.aspect`, preset key ASPECT, on by default; 2026-12-25): COLUMNS and ROWS both set = `TC_framed&`
    centres the source in whole cells of that grid, see-through around it (matcher and SOURCE pane both use it). A preset
    saved before it has no key, so it keeps the shape too.
  - **Wide symbols** (2026-12-25): nothing in the format says "wide". A character Unifont draws 16 px wide (`uc_wide`,
    the DUF2 page file's wide bits + 32-byte glyphs) is OPEN when the cell right of it is a gap (`TM_gap%`: empty or a blank,
    any BG): `TM_wide%(s,c,r)` = the head, `TM_tail%` = its right cell; else its squashed 8 px glyph is drawn. **Anything
    that writes into a cell calls `TM_part` first** (a head whose right half it is goes), a character goes in through
    `TM_put_wide%` (head + blank tail, FALSE in the last column). `TM_draw_cells` redraws one column more each side.
    `TMU_wink%` = the ink over two cells. Files: a blank after it is written, not after `uc_two` ones (East Asian Width
    W / F: emoji), and `INPUT/ANS-PARSE` steps two columns for those. QA `textmode-wide.sh`.
  - **CONVERT TO UNICODE** (2026-12-25, action 2834, `TC_UNICODE` 3): `native/unicode_conv.h` (`uv_convert`) writes the
    layer's 4-byte cells + palette in one go: DRAW WITH `TC.uway` 0-5 HALF / QUADRANT / SEXTANT / OCTANT (start) / BRAILLE /
    LETTERS, COLORS `TC.ucol` 0 24-BIT / 1 xterm 256 / 2 the strip's. A layer's colors 0-15 stay the standard ones, so
    24-BIT has 240 of the picture's own. LETTERS uses the pages ticked in the PAGES tab (`TC.upages`, start 1 + 13 = Latin,
    box drawing) by ink. Preset keys FONT8 WAY COLORS PAGES. Preset key BEHIND (LETTERS: 0 BLACK, 1 COLOR). Dump `TCY way colors used letters pages...`, `TCYB behind wide` (wide = the ticked pages' characters that take two cells). Unit test
    `DEV/textconv/unicode.cpp` (g++ from the repo root), QA `textmode-convert-unicode.sh`.
- **Command line** (2026-12-17): `DRAW art.seq --export o.seq --export o.ans --export o.png` - `BATCH_export%` sends `.ans .asc .bin .xb .xbin .seq .petmate .txt .nfo .diz` to `TM_export_slot%` on `TM_save_slot%` (none: "the document has no TEXTMODE layer", exit 1). `BATCH_run%` first calls `BATCH_render_text_layers`: text layers draw in `SCREEN_render`, and a batch export runs before any frame, so the PNG of a text document was fully transparent. QA `textmode-cli-export.sh`; retro-lab's `retro-roundtrip c64-seq` prints the exported `.seq` on a VICE C64 and matches DRAW's render pixel for pixel.
- **Save** (R4-47, Rick 2026-12-08): `SAVE_image` (Ctrl+S) on a document whose file is text art
  (`TM_is_text_save_ext%`: `.ans .asc .bin .xb .xbin .seq .txt .nfo .diz`) with a TEXTMODE layer
  (`TM_save_slot%`: edited / current, else the first) writes it back through `SAVE_text_write%`
  → `TM_export_file%`, before the sidecar branch (the cells are the content). `.tnd` is not
  written: Ctrl+S asks, prefilled `.ans`. Save / Save As dialogs: `SAVE_dialog_filters$` adds a
  TEXTMODE type (first when `TM_io_slot%`, default ext `.ans`), and a typed text-art name goes
  to `SAVE_text_write%` + `SAVE_set_document_file`. `.txt .nfo .diz` = `TM_asc_stream$`, SAUCE
  only when `TM_SAUCE(s)` has a record. `.xb` = `TM_xbin_stream$` (palette as 6-bit DAC, the
  atlas's font when 8 wide, uncompressed pairs, iCE flag 8; SAUCE DataType 6, TInfo 0). The
  central Ctrl+S / Ctrl+Shift+S forbid `CTX_TEXT_ACTIVE`, so `TM_keyboard%` fires actions
  202 / 204 itself (edge slots 49 / 50). QA: `textmode-save.sh`.
- **Export Selection** (R4-51, Rick 2026-12-08): `SAVE_selection` (Ctrl+Alt+S, action 205) on a
  TEXTMODE layer (`SAVE_tm_sel_cells%`: `TM_io_slot%`, the TEXTMODE block while it is edited,
  else the cells under the marquee - a marquee off the grid gives none) lists TEXTMODE first,
  default `.ans`; a text-art name goes to `TM_export_cells%` (TEXTMODE-IO: the grid cut to the
  rectangle for the call, `TM_export_file%`, then put back - SAUCE gets the block's size), an
  image name exports the block's pixels (with no marquee the box comes from the cells). With
  neither, it arms the marquee as before. While editing `TM_keyboard%` fires 205 itself (edge
  slot 51). QA: `textmode-export-selection.sh`.
- **Import Image as a stamp** (R4-50, Rick 2026-12-08): `IMPORT_image` (action 208) with
  `TM_io_slot%` set lists TEXTMODE types first; a text-art file (`TM_is_text_art%` or `.seq`) goes
  to `TM_stamp_file%` (TEXTMODE-IO: `ANS_parse_raw%` cells, or `TM_seq_grid$` - the `.seq`
  printer factored out of `TM_import_seq%`, its trailing blank rows dropped -, colours through
  `TM_nearest%` into the layer's palette), a picture to `TC_stamp_picture%` (GUI/TEXTCONV: the
  CONVERT dialog with `TC_STAMP` = the slot - kind / font (`TM_font_idx%`) / palette (`TM_PAL`)
  / iCE / a PETSCII TM_BG_ONE screen colour are the layer's, FIT = the picture at the font's
  size shrunk into the layer's grid, the button reads STAMP; `TC_dialog%(0)` takes the picture
  already in `TC_SRC`; the fixed options go back to the user's after). Both end in
  `TM_stamp_block` (TEXTMODE-EDIT: editing begun when it was not, then `TM_float_up` - the
  paste's float, stamp = TRUE: one undo step). PSD / Aseprite still come in as layers. QA:
  `textmode-import-stamp.sh`.
- **Thumbnails + preview** (R4-45): the Browser and the file dialogs draw text art through
  FILE_DIALOG's host loader (`$LET FD_HAS_HOST_LOADER`, GUI/BROWSER.BI): `FD_HOST_is_image_ext%`
  / `FD_HOST_load_image&` (GUI/BROWSER.BM) parse at most the **top 100 rows**
  (`ANS_PARSE_ROW_CAP`, honoured by the stream / BIN / Tundra parsers via `ANS_row_limit%`) and
  render them with `ANS_render_cells_image&`. The library then shrinks them **smooth** (area
  average, `native/box_shrink.h` `gj_box_shrink` via `FD_shrink_smooth&`): a thumbnail is the
  top square, and the preview pane keeps a shrunk copy at the size shown (`FD_PV_SMALL`).
  QA: `textmode-open.sh` (every format by CLI, File > Open, the Browser's thumbnails, the
  preview's 100-row cap + an antialiasing colour count).
- **Import** (`[IMPORT]`, action 2810): `.ans .asc .nfo .diz .bin .xb .xbin .tnd .adf .idf .pcb
  .ice .cia .lit` go through the ANSI importer (`ANS_parse_raw%`, INPUT/FILE-ANS.BM) into a new
  layer named after the file. kaleidotron's readings (`~/git/kaleidotron`), in INPUT/FILE-BINANSI.BM:
  - `.adf` ArtWorx `ANS_parse_adf%`: version byte, 64 x 3 DAC (the 16 used: slots 0-5, 20, 7,
    56-63), a 256 x 16 font, 80-column pairs, iCE.
  - `.idf` iCEDraw (`ANS_is_idf%`: 0x04 "1.4" / "1.5") `ANS_parse_idf%`: width = x2 + 1 (header
    byte 9), a 1 starts a run (count at +2, pair at +4 / +5), font + 6-bit palette at the end.
  - PCBoard `@Xbf` codes (`ANS_is_pcb%`: three or more) become SGR in the ANSI branch
    (`ANS_pcb_to_ansi$`; `@CLS@`, `@@`). `.ice .cia .lit` are ANSI.
  - `ANS_body$` strips SAUCE + COMNT + the 0x1A from the binary formats first.
  - The file's own palette is used when it has one (`ANS_IMPORT_HASPAL`).
  - The file's own font (XBIN / ADF / IDF, `ANS_IMPORT_GLYPHS`) is written by
    `ANS_import_font_to_user%` to `<data>/FONTS/ANSI Imports/<name>.Fhh` (`ANS_IMPORT_FONTPATH`),
    the list rescanned, and `TM_font_at_path$` makes it the layer's font. 512 glyphs: the first 256.
    A rescan re-sorts FONT_LIST (an imported bitmap font joins tier 2, ahead of every system TTF
    and any later-named bitmap font), so `FONT_LIST_scan` keeps each old index's name + path
    (`FONT_LIST_OLD_KEY`) and `FONT_LIST_remap` re-points every live holder: text layers'
    `fontIdx` + `TL_FONT_IDX`, the Text bar's selected / picked font, the text clipboard,
    `SS_TEXT`, and drops the handle + char map caches. `.draw` files carry a font name table
    (v32, `TOOLS/DRW` - re-pointed by name on load; QA `draw-font-names.sh`). Undo payloads
    (`TEXT_LAYER_serialize$`) end with a "TFN1" block of the same names, re-pointed in
    `TEXT_LAYER_deserialize` (`TEXT_LAYER_font_names$` / `_apply`), so an undo past a rescan
    restores the right font. QA dump `TXTFONT slot chars |first char's font|default`.
  - Else the SAUCE font (TInfoS) picks one (`TM_sauce_font$`, by prefix, must `TM_font_fits%`):
    IBM VGA50 / EGA43 → QB64 8x8, IBM EGA → 8x14, IBM VGA → 8x16, Amiga Topaz 1 / 2, P0T-NOoDLE,
    MicroKnight, mOsOul, C64 PETSCII unshifted / shifted. None for ATASCII. Else 8x8 / 8x16 from
    the file.
  - `ice` = SAUCE TFlags bit 0 or any bright BG; `nineCol` = letter spacing `10b` with an IBM (or
    no) SAUCE font - Amiga / C64 fonts are 8 wide. The aspect bits are only stored.
  - QA: `textmode-import-formats.sh` (fixtures made by python; a scratch `XDG_DATA_HOME`, since the
    XBIN font is written to the data folder).
  - The **whole SAUCE record** is kept on the layer (TITLE, AUTHOR, GROUP, DATE, DATATYPE,
    FILETYPE, TINFO1-4, TFLAGS, FONT, COMMENTS, COMMENT1..n).
- **Export** (`[EXPORT]`, 2811), by extension:
  - `.ans`: SGR only where the colour changes, VGA → SGR order, bright FG `;1`, bright BG `;5`.
    CR LF only after a row shorter than the grid. Characters ANSI acts on (7 8 9 10 13 26 27) go
    out as spaces.
  - `.asc`: plain text.
  - `.bin`: char + attribute pairs, DataType 5, FileType = cols / 2.
  - Each of these is followed by EOF (26) and SAUCE: the layer's fields plus the grid size, iCE /
    letter spacing / aspect flags, and the font (default `IBM VGA` / `IBM VGA50`).
- **PETSCII** (`TOOLS/TEXTMODE-IO.BM`):
  - `.seq` **out**:
    - CLR, then the case set (142 upper / 14 lower), then the rows.
    - Colour codes are written only where the colour changes, RVS ON / OFF around reversed cells.
      A short row ends in CR (which ends RVS); a full 40-column row wraps. Trailing blank rows are
      left off. No SAUCE: a C=64 would print it.
    - One screen colour: the BG most cells have. A cell on another BG goes out reversed in that
      colour (exact when its FG is the screen colour).
  - `.seq` **in**: printed the way a C=64 prints it.
    - Colour codes, RVS, CR / 141, cursor keys 17 / 145 / 29 / 157, HOME 19, CLR 147, DEL 20, and
      the case switches 14 / 142 (which pick the shifted / unshifted font).
    - 40 columns; as many rows as were printed, 25 at least; light blue on blue to start.
  - Screen code ↔ PETSCII: `TM_sc_petscii%` / `TM_petscii_sc%`. Colour codes: `TM_c64_code%` /
    `TM_c64_col%`.
- **`.bas`** (any layer): a standalone QB64-PE program — `CONST`s, palette DATA, the used glyphs
  as hex bit rows taken from the font atlas (a 9 px cell's ninth column included), one DATA line
  per row (`ccfb`; `-` = clear BG, `----` = empty cell) — that redraws the grid and SLEEPs.
- **EDIT SAUCE** (2814): one UX form on the shared window shell `GUI/UX-WINDOW` (`UXW_`): TITLE 35,
  AUTHOR 20, GROUP 20, DATE 8 (TODAY; empty = the day of the export), FONT (a list, AUTO = by the cell
  height; a font of the file's own is added to it), ICE, LETTERS 8 / 9 PX, LEGACY ASPECT, and COMMENTS:
  one `<textarea>`, cut into the record's lines by `TMSD_lines$` (64, at a space). Text is CP437 on the
  layer, UTF-8 in the form (`UXW_u8$` / `UXW_437$`). `ERR` (a wrong date, > 255 lines) disables OK.
  OK writes the fields, rebuilds TFlags, and applies iCE / 9 px to the layer (`TMSD_store`).

## QA dumps (the dock dump, `TMB_dump$`)

| Line | Fields |
|---|---|
| `TMB` | on kind canvas fontSel ice nine dd editSlot |
| `TMBC` | id x y w |
| `TMBDD` | x y w h |
| `TMBF` | x y w fits \|name (the Text bar's font button and font; fits -1 = TEXTMODE can draw it) |
| `TMG` | slot cols rows cellW cellH kind ice nine curCol curRow \|font |
| `TMR` | row \|cells (`.` blank, 32-126 as is, `#` other) |
| `TMC` | col row ch fg bg flags (the cell **left** of the cursor) |
| `TMF` | set row f1 f2 |
| `TMSEL` | state c1 r1 c2 r2 float |
| `TMFL` | active stamp blend c r |
| `TMK` | fg bg (DRAW's FG / BG as layer indices) |
| `TMPAL` | n RRGGBB... |
| `TMTDF` | face rows |
| `TMSA` | \|KEY=V\|... |

The SAUCE dialog writes `<dump>.sauce` (`SAUCED open result focus ice nine aspect`,
`SAUCEC name x y w h`). Drive file dialogs with `--option LAST_DIR_IMPORT=DIR`: type the name and
press Return. For save, BackSpace x40 and type the full path.

## Gotchas met here

- QB64 names ignore case: an array `NEWIMG_LT_TILE` clashes with a SUB `NEWIMG_lt_tile`. `base` is
  reserved. A failed `make` deletes DRAW.run, and Rick builds from the same checkout: build each
  new routine straight away.
- A TEXT_INPUT `placeholder` is `STRING * 128`, NUL-filled when unset, and draws as boxes. Set it to
  `""`.
- Building a long cell string by appending is quadratic. Preallocate with `SPACE$` and fill with
  `MID$`.
- Generated `.bas` files use CRLF line endings; a `sed` matching `^SLEEP$` misses them.

## View (Rick 2026-12-07)

- Home / End (`TM_key`): onto the row's first / last non-blank cell (`TM_row_first%` / `TM_row_last%`); pressed
  there again (or on a blank row) the left / right edge.
- `TM_fit_canvas` resizing the canvas (CANVAS / FONT / 9PX) ends with `ZOOM_reset`: 100 %, and a canvas
  bigger than the view shows its top / left (an axis that fits keeps offset 0, centred on the window).
- New Image: `TEXTMODE_9PX` sets `TMS.nineCol` (the next layer's); ANSI presets start 9PX at 720 x 400.
- [TEXTMODE] on calls `PREVIEW_textmode_view` (`TM_on_defaults`): follow pointer off and the Preview fitted to the whole picture, the PabloDraw / Moebius overview. The Preview's own options (right-click: zoom, SMOOTH (AA), transparency fill) are in `GUI/PREVIEW.BM`; smooth = a box filter over at most 6 x 6 source pixels zoomed out, and at an in-between zoom in (132%) the coverage of the one or two source pixels under each output pixel (`PREVIEW_aa_taps`, R4-109) - a whole-number zoom in stays hard (`PREVIEW_smooth_put`, cached in `PVAA_IMG` by `PVAA_KEY` + `PREVIEW_SRC_GEN`) - `_PUTIMAGE _SMOOTH` does not filter software images.

## External editors (Rick 2026-12-07)

The Text bar's `[EDITOR...]` (`TMB_EDITOR` 10, action 2815 `TM_ACT_EDITOR`; code at the end of
`TOOLS/TEXTMODE-IO.BM`, `TM_ed_*`). The list is one cfg string, `CFG.TEXTMODE_EDITORS` =
`NAME|PATH;NAME|PATH` (`TM_ed_count%` / `_name$` / `_path$`, `TM_ed_put` rewrites it and saves;
`|` and `;` are stripped from names / paths). A PATH may be a command on the PATH; `~/` is the home
folder; a macOS `.app` opens with `open -a`. The layer is exported first (`TM_ed_file$`: the
last `[EXPORT]` file, `TM_LAST_EXPORT(slot)`, when it is .ans / .asc / .bin / .seq, else
`<cache>/TEXTMODE-EDIT/<layer name>.ans` - `.seq` for PETSCII), then started with `SHELL _DONTWAIT`.
Click: none - ADD (file dialog, named by the file name) then open; one - open; several - the list
(`DRAW_modal_menu%` "tmeditors"). Right-click (MOUSE.BM, before the FG / BG swatch toggles): the
list + ADD EDITOR... (value 1000, only adds). `DRAW_MODAL_RPICK` makes the modal menu report a
right-click on a row (`DRAW_MODAL_RIGHT`): a right-clicked editor gets "tmeditor" - EDIT EDITOR...
(name, then path: input boxes) / DELETE. QA: `textmode-editors.sh` (fake editors that log their
argument, a scratch `XDG_CACHE_HOME`).
ARGS / ENV (R4-70, Rick 2026-12-08: like a KDE menu entry): an entry may be `NAME|PATH|ARGS|ENV`
(`TM_edl_field$` 1-4; `TM_edl_put$` keeps an entry's args / env, `TM_edl_put_ex$` sets them; with
both empty the entry is written `NAME|PATH` exactly as before). `TM_ed_launch pth, fn, args, envs`:
`TM_ed_args_for$` puts the quoted file at `%f %F %u %U` (`%%` = %, other `%x` dropped; none: the
file last, the old command), `TM_ed_env_prefix$` turns `NAME=VALUE` tokens (spaces apart, `""`
around a value with spaces; a bad NAME is logged and left out) into `env 'N=V' ` (Linux / macOS),
`--env 'N=V' ` after macOS `open` (an `.app`: the file via `open`, or in `--args` when ARGS place it)
or `set "N=V"&& ` (Windows `start`). The command is `_LOGINFO`ged. Settings shows them as each
editor's second row, ARGS / ENV boxes (`SETTINGS_tm_editor_more`, QA boxes `ED<k>ARGS` / `ED<k>ENV`;
OK on an emptied box clears it, Cancel keeps it - `MB_STATE.result`). `textmode-editors.sh` 4.

## Settings > TEXTMODE tab (Rick 2026-12-07)

`SETTINGS_TAB_TEXTMODE` = 11 (`SETTINGS_render_textmode`, end of `GUI/SETTINGS-TABS.BM`; action
2816 `TM_ACT_SETTINGS` "TEXTMODE: Settings..." opens it). It edits the shadow `SETTINGS_CFG`:
- DEFAULT SAUCE: `TEXTMODE_SAUCE_AUTHOR` / `_GROUP` (20 chars) - `TM_new_defaults` writes them into a
  new layer's SAUCE (`TM_start%`).
- TEXTMODE EDITORS: two rows per `TEXTMODE_EDITORS` entry (`SETTINGS_tm_editor_row`: NAME / PATH boxes
  ask with input boxes, `...` a file dialog, `X` deletes - `TM_edl_put$` on the shadow string; the
  `TM_edl_*` helpers take the list as an argument so the tab and the button share them), `[ADD]`.
- TEXTMODE DEFAULTS: what `[TEXTMODE]` on applies (`TM_on_defaults`, only from the toggle - New
  Image sets `TMS.want` itself): `TEXTMODE_SHOW_CHARMAP`, `_CHARMAP_PAGES`, `_CHAR_GRID`,
  `_CHAR_SNAP` only turn things ON (FALSE leaves them); `_9PX` sets the next ASCII / ANSI layer's
  cells either way.
- DEFAULT COLORS: `TEXTMODE_ANSI_FG/BG`, `_PETSCII_FG/BG` - KEEP (-1: DRAW's FG / BG stay) or a
  palette index, swatches from `TM_HEX_EGA` / `TM_HEX_C64` (`TM_hex_rgb~&`).
- CHARACTER MAP (R4-30, moved here from Panels / Fonts + Text): `CHARMAP_VISIBLE`,
  `_CELLS_PER_ROW` (where a docked map starts; it then flows into its column's width - R4-29),
  `_CELL_W/H`, `_CELL_PADDING`, `_TAB_CHARS`, `_MIN/MAX_FONT_SIZE`. Its Panel Scale stays with the
  other panel scales (Panels). Dump `SETTMCM visible cellsPerRow`, boxes `CMVIS` / `CMCOLS`.
`QA/DRAW.qa.cfg` is rebuilt from DRAW.cfg.default by the harness every launch, so the TEXTMODE
tests pin `TEXTMODE_9PX=FALSE TEXTMODE_SHOW_CHARMAP=FALSE` and the four colours `-1` in their own
`QA-OPTIONS`. Dump: `<dump>.settings`
`SETTM author|group|charmap pages grid snap nine bgMode|aFg aBg pFg pBg|editors` and `SETTMB key x y w h`
per box (viewport px; keys AUTHOR GROUP EDnNAME/PATH/BROWSE/DEL ADD CHARMAP PAGES CHARGRID
CHARSNAP NINE AFGK AFG0..15 ...). QA `textmode-settings.sh`.

## Delete / INSERT / OVERTYPE (Rick 2026-12-07)

`TM_row_shift slot, c, r, d` (pure, `TOOLS/TEXTMODE.BM`, unit-tested): d -1 cell c goes and the row
closes up (a blank cell at the end), d 1 a blank cell at c and the last one drops off. Delete with
no block uses it (-1). `TM_INSERT_MODE` (editor-wide, the Insert key, `ASC(k, 2) = 82` in
`TM_keyboard%`): `TM_put_char` shifts right first (typed keys, F-keys, the char map); Backspace
closes the row up. TheDraw letters still overtype. The status bar (`GUI/STATUS.BM`) shows
`TEXTMODE COL:c ROW:r INS|OVR` while a TEXTMODE layer is edited. Dump `TMINS insert`.

## [CANVAS...]: any size (Rick 2026-12-07)

`TMB_CSIZE` 11 on the Text bar, action 2817 `TM_ACT_CANVAS_SIZE` -> `TM_canvas_size_dialog%` (one
input box, "160X100", like DRAW's own Resize Canvas; clamped to `TM_MAX_COLS` 400 / `TM_MAX_ROWS`
2000 / `TM_CANVAS_MAX_PX` 16384 px). The size lives in TMS as `TM_CANVAS_CUSTOM` (3) + `TMS.cols` /
`.rows` (`TM_canvas_cols%` / `_rows%` read it), so the next layer gets it too. With a layer being
edited `TM_apply_grid s, 4`: `TM_resize` (top left kept, cells past a new edge dropped, new cells
blank), the font kept, the canvas refitted; one undo step. Re-editing a layer of an odd size sets
TMS to CUSTOM at its size (`TM_begin_edit`). The CANVAS dropdown still lists the 3 presets and
shows the layer's own size when it is none of them. QA `textmode-canvas-size.sh`.

## PETSCII BG modes (R4-24, Rick 2026-12-07)

`TM(s).bgMode` (`TM_BG_FREE` 0 / `_ONE` 1 / `_ECM` 2) + `TM(s).scrBg` (`STRING * 4`: the screen
colours $D021-$D024, palette indices; `TM_scr_bg%` / `TM_scr_bg_set`; power-on 6 1 2 3). A **view +
export rule**, PETSCII only (`TM_bg_mode%` is FREE for any other kind): the cells keep the BG they
store, and `TM_look_cell$` gives the cell as it shows - ONE: BG = scrBg 0; ECM: BG = the screen
colour matching the stored BG (`TM_ecm_reg%`, none -> 0) and glyph `AND 63`; on ONE / ECM an empty
cell is a space on the screen colour (nothing clear: a C=64 screen has no transparency).
`TM_draw_cells`, `.seq` (`TM_main_bg%` = scrBg 0 off FREE) and `.bas` read cells through it.
`TM_c64_screen_code%` = the code a real C=64 holds (ECM: glyph + register in the top 2 bits).
`TM_bg_mode_set`: from FREE the screen colours come from the most used BGs (`TM_top_bgs$`, ties
to the lower index). ONE: `TM_set_color` for BG (Ctrl+Left / Right, Alt+digits, the menu) sets
scrBg 0 too - POKE 53281 - one undo step (`TM_NEW_LAYER` skips it while `TM_new_defaults` sets a
new layer's colours); ECM: a BG that is no screen colour flashes a warning. Text bar `TMB_BGMODE`
12 (dropdown, PETSCII only) + `TMB_SCREEN` 13 (ONE / ECM; `TM_screen_menu`: modals `tmscreen` ->
`tmscreencol`), actions 2818-2820 `TM_ACT_BGMODE + mode`, 2821 `TM_ACT_SCREEN`. New layers:
`TMS.bgMode` (cfg `TEXTMODE_PETSCII_BG_MODE`, read by `TM_on_defaults`; New Image `TEXTMODE_BG`
FREE|ONE|ECM - the C=64 + PET presets say ONE; Settings > TEXTMODE's PETSCII BG buttons, SETTMB
`BGM0-2`, the 6th SETTM bool). `.draw` / undo: the `TM02` block = TM01 + bgMode + scrBg
(`TM_deserialize&` reads both). Dump `TMBG mode bg0 bg1 bg2 bg3`. QA `textmode-petscii-bg.sh`,
unit cases in `textmode-unit.bas`.

## Drawing tools draw half-blocks (R4-32, Rick 2026-12-07)

"when i am on a textmode layer i would like all the drawing tools to work in text mode ... use halfblock mode for the tools like rect, circle, etc. like in moebius". `TOOLS/TEXTMODE-HB` (`TM_hb_`) + the pure model's half-block calls in `TOOLS/TEXTMODE`.

- **Model (pure, unit-tested):** a cell is two "pixels", top and bottom. `TM_hb_get` reads a cell's halves (palette index, `TM_HB_CLEAR` = -1). A half-block glyph, a full block or a blank reads as its colours; any other glyph reads as its BG both halves, or its FG when FG = BG. `TM_hb_put` writes them in the fewest glyphs: both clear = an empty cell; one colour = full block; one clear = the half glyph on a clear BG (`TM_F_CLEARBG`); two colours = the one a BG can be (`TM_hb_bg_ok%`: 0-7, any with iCE / PETSCII) as the BG; two brights without iCE = the bottom dimmed (`AND 7`). `TM_hb_set%(slot, x, halfY, col)` = Moebius's `set_half_block`. The glyphs are `TM_HB_G(slot, TM_HB_UP / _DN / _FULL)`: CP437 223 / 220 / 219 from `TM_on`, or a PETSCII font's own codes found in its atlas (`TM_hb_glyphs`: top half all ink and bottom none, the reverse, all ink - a C=64's 226 / 98 / 160).
- **Every tool, unchanged:** each tool draws pixels on the layer's grid image as it would on any layer, so symmetry, selections, brushes, fills, gradients, opacity and MyPaint all work. Then the stroke becomes half-blocks at commit: the pixel record subs (`HISTORY_record_shape_common` (rect / ellipse), `_line`, `_polyline` (polygon, bezier), `_fill`, `_brush` (brush, dot, spray, eraser, smart shapes, MyPaint)) call `TM_hb_commit%(layerSlot, beforeImg, label)` first. For a TEXTMODE layer it does the work, frees `beforeImg` and returns TRUE, so the pixel record is skipped. Per half-cell, comparing `beforeImg` against the layer image (rows that did not change are skipped): the half is painted when a changed pixel lies on its middle row or column, so a 1 px line between half centres is Moebius's line at half-block resolution. It is also painted when `1 / TM_HB_AREA_DIV` of its pixels changed. The colour is the changed pixel's: alpha < 128 = clear (the eraser), else `TM_nearest%`. Then `TM_changed` on the cells' box, one `HISTORY_record_textmode` step (none when `TM_content$` did not change), and `dirty` - the re-render replaces the stroke's pixels with the grid, so a stroke off the grid leaves nothing. `HISTORY_record_transform` / `_rasterize` are not hooked.
- **Guards lifted:** `MOUSE_dispatch_tool_hold` / `_release` no longer say "Cannot draw on text layer" on a TEXTMODE layer (`TM_hb_slot%` = 0 keeps the guard for plain text layers). `TEXT_char_mode_on_text_layer%` is FALSE on one, because its cells are not the `TL_` stream.
- **What counts as the stroke (R4-102):** `TM_hb_convert%` diffs the layer's image against the snapshot **with the cells as they are now drawn over it** (`TM_render` into a copy), not the bare snapshot. While a stroke shows live the layer redraws from the cells already converted, and a VGA font's half block is not exactly half its cell (8x16: ▄ inks a row of the top half), so the bare diff read that row as paint and filled the other half - a 1 px brush drew full blocks / uneven rows.
- **Paint in the colour already there (keyed grid, Rick 2026-12-13: "this seems to not let me paint to overtop the skull with the checkers"):** the diff above cannot see white paint over a white full block - no pixel changes - so the character brush (and PAINT WITH CHARACTER / COLOR: FG / BG) never landed on such cells. `TM_stroke_key` (MOUSE, on a B1 / B2 press just before `MOUSE_dispatch_tool_hold`) sets `TM_KEY_SLOT` / `TM_KEY_LI` for brush, eraser, dot, spray, MyPaint, line, rect and ellipse (filled too) on a TEXTMODE layer, and redraws the layer's buffer from a rebuilt `TM_IMG`: while keyed, `TM_draw_cells` into `TM_IMG(slot)` (only that image) XORs every colour with `&H10000` (red's lowest bit; a clear BG stays 0). Invisible, but no paint colour equals it, so the tool's snapshot, its dabs and `TM_hb_convert%`'s base (`TM_render` from the keyed `TM_IMG`) all agree and every touched pixel differs. `TM_stroke_unkey` (LOOP_start, first frame with no button down) draws the buffer true again at once, so nothing (export, picker) reads keyed pixels. Polygon / bezier / smart shapes / fill / picker are not keyed (they land clicks later or read pixels). QA `textmode-paint-same-colour.sh`.
- **Pointer snap (R4-32c):** `TM_hb_snap%` (first in `MOUSE_input_handler`'s snap block, before the char grid / grid snaps; Ctrl+Shift skips it). For the drawing tools on a TEXTMODE layer it moves `MOUSE.X/Y` (and `FX/FY`) to the middle of the half under the pointer. Strokes then step a half at a time and shapes' corners sit in half centres. The brush's in-between pointer samples (`MOUSE_brush_samples`), the smoothed points (Pen Control) and Catch Up snap the same way (`MOUSE_hb_pt%`, R4-102), with the antialias target moved along - otherwise a fast sideways stroke wandered off the halves' middle rows. Fill uses `UNSNAPPED_X/Y` as always.
- **QA:** dump `TMHG slot cols rows cellW cellH startX startY up dn full` + `TMHR row |cells` (two characters a cell: 0-F / `.` clear / `##` a glyph) for the current layer when it is a TEXTMODE layer, any tool (`TM_hb_dump$`). Test `textmode-halfblock.sh`: rect + undo / redo, a 45° line with no staircase, a snapped line from off-centre points, fill, eraser, ellipse, brush, a pixel layer leaving the cells alone, the live brush (halves while held, one undo step), a rect's held preview = its result, then (last, because the MyPaint palette docks in and moves the canvas) MyPaint live + one undo step - the test re-reads the geometry and starts the stroke where the canvas shows. Unit tests in `textmode-unit.bas` ("hb:").
- **Live look (R4-32d).** The stroke shows as half-blocks while the button is down:
  - **Freehand tools (brush, eraser, dot, spray, MyPaint):** `TM_hb_live_tick` runs after `MOUSE_dispatch_tool_hold` on every frame B1 is held. It hands the tool's own press snapshot (`BRUSH_HISTORY_BEFORE_IMG` with `BRUSH_HISTORY_LAYER%`, `DOT.` / `SPRAY.HISTORY_BEFORE_IMG`, MyPaint's `MYPAINT.beforeImg` + `layerSlot` while `MYPAINT.active`; R4-32f) to `TM_hb_live`. That runs the same diff as the commit, `TM_hb_convert%` (the commit's diff, split out), writes the cells, and marks the layer dirty, so the frame shows the grid instead of the pixels. The tool keeps painting onto the redrawn grid, and later frames convert the same halves to the same cells. The cells as the stroke began are kept in `TM_HB_LIVE_BEFORE`, keyed by layer slot, history id and snapshot handle, and reset on the press frame. `TM_hb_commit%` uses them as the undo step's "before", so a live stroke is still one step.
  - **Shapes, lines, polygons, bezier and smart shapes:** these draw their preview into `SCREEN_render`'s canvas-sized `shpImg`. `TM_hb_quantize` (called before `TRANSPARENCY_paint_marked`, not for Move Brush) redraws that overlay as the cells will draw. It uses the same half rule, the layer's nearest palette colour, whole cells for one colour, and the font's own ▀ / ▄ ink rows (`TM_hb_ink_rows%`), because a VGA font's half blocks are not exactly half the cell. Nothing off the grid stays. The held preview and the landed shape are pixel-identical (QA).
  - **Not live:** MyPaint (its own surface), fill (one click).

## The char map's PETSCII view, PETSCII F-keys, the character brush (Rick 2026-12-13)

- **PETSCII view** (`GUI/CHARMAP` `CHARMAP_pet_*`, state `CMP_*` in CHARMAP.BI; Petmate's character palette). `CHARMAP_pet_view%` = the current layer (`TM_io_slot%`: edited with the Text tool *or* drawn on with any tool) is a PETSCII TEXTMODE layer; then `CHARMAP_render` / `_handle_click` / `_update_hover` / `_scroll` hand off to it. Layout (`CHARMAP_pet_layout`): the layer's palette in rows of 8 swatches, the 256 screen codes 16 x 16 with a 1 px gutter (the panel BG), a footer C:$xx/nnn + CHARSET (screen codes 1-3 as the set draws them: ABC / abc) and a BRUSH row; the cell = the largest that fits, snapped to a whole multiple of the glyph when that wastes little. Glyphs = `CMP_SHEET`, the font's 256 drawn in the FG on the BG (`CHARMAP_pet_bg%`: the screen colour in ONE mode), rebuilt on a key change. FG swatch framed white, BG a white corner mark, picked code a 2 px frame in `THEME.CHARMAP_CURRENT_FG` (Rick 2026-12-13: a colour of its own, "find things easier"; the inner px stays the flash colour when the code is on an F-key too - the ANSI view frames `CHARMAP.selectedIdx%` the same way), F-key codes the flash colour's frame. Clicks: code left = type it (Text tool) + brush / brush only (other tools), right = brush only; swatch left FG / right BG (`TM_set_color`); CHARSET = `TM_charset_toggle` (unshifted <-> shifted, the whole layer); BRUSH = `TM_cb_toggle`. Outside a Text session `TEXT_UNDO_push` is a no-op, so the click records a main undo step itself (`TM_undo_step`: `TM_content$` before / after -> `HISTORY_record_textmode`). Dump `CMPET gx gy cw ch sx sy sw sh n footY csX1 csX2 sel hov brushX2 brush`. **Zoom** (Rick 2026-12-13): the character hovered, else picked, drawn big - the PETSCII view in the room under its footer (a scaled `CMP_SHEET` glyph), the ANSI / ASCII view in a strip above the page bar (`CHARMAP_zoom_h%`, at most `CHARMAP_ZOOM_MAX_H` = 128 tall, taken off `CHARMAP_view` and added to `CHARMAP_full_h%`; `CHARMAP_zoom_draw` from the TM atlas in the layer's FG / BG); dump `CMZ code x y scale`; tests `textmode-charmap-zoom.sh`, `charmap-petscii.sh`.
- **PETSCII F-key sets** (TOOLS/TEXTMODE-EDIT): screen codes are not CP437, so a PETSCII layer has its own twelve sets - cfg `TEXTMODE_PETSCII_FKEYS` / `TEXTMODE_PETSCII_FKEY_SET`. One table is live at a time (`TM_FKEYS`, `TM_FKEYS_DEF`, `CFG.TEXTMODE_FKEY_SET`); `TM_fkeys_follow` swaps it when the layer's kind changes (called from `TM_fkey_code%`, `TM_fkey_set`, the FKEYS dialog, the bar dump), keeping the other table's set in `TM_FKEY_SET_OTHER`; `CONFIG_save` writes each key from the right side; the dialog's OK = `TM_fkeys_store`. An F-key that just picked a set (`TM_fkey_set_keys`) types nothing until it is let go (`TM_FK_EAT`): Alt often comes up a frame before the F-key, and that frame saw a bare F<n> (QA's Alt+F6 typed set 6's F6, 2026-12-13; test `textmode-petscii-flip.sh`). Defaults (`TM_fkeys_defaults`, Rick 2026-12-13): the ANSI sets key for key, each CP437 glyph swapped for the nearest PETSCII screen code (picked from a CP437.F08 / PETSCII unshifted.F08 pixel match plus same-meaning overrides): sets 1-4 = single-line box `70 6E 6D 7D 40 5D 6B 73 71 72` (no double lines on the C=64), set 6 = shades + blocks `5C 66 DC A0 E2 62 61 E1`, the rest nearest shapes; F11 / F12 = space.
- **Character brush** (TOOLS/TEXTMODE-HB, Rick: "when i pick a character from the character map, i should be able to paint with it if i drag around"): `TM_CHAR_BRUSH` (-1 = half-blocks) is set by `TM_charmap_pick` (any char map pick while editing) and the PETSCII view; action 2833 (`TM_ACT_CHAR_BRUSH`, `TM_cb_toggle`) turns it off / back on. While on, `TM_hb_convert%` / `TM_hb_quantize` look at whole cells (`nH = 1`, `TM_CB_AREA_DIV`) instead of halves and write `TM_cb_set%` - the code in the stroke's colour on the BG, as typing it (`TM_put_char`), erased = an empty cell; the shape preview draws the glyph (`TM_cb_glyph`); `TM_hb_snap%` snaps to cell middles. QA `charmap-petscii.sh`.
- **The Fill tool on a TEXTMODE layer** (`TM_fill%`, TOOLS/TEXTMODE-HB, hooked first in `MOUSE_tool_fill`; Rick 2026-12-13: "fill with character boundary or color boundary in textmode, or both", "fills only color or only char or both", "pixel adjacents visible adjacents", "if opacity lock is on, it would fill with color and not character"). The Tool Options bar (GUI/SEL-BAR) adds STOP AT (`SBC_L_TMSTOP`, chips `SBC_FL_T0` 175-177, cfg `FILL_TEXTMODE_STOP` CHARACTER / COLOR / BOTH) and FILL WITH (`SBC_L_TMPUT`, chips `SBC_FL_P0` 179-181, cfg `FILL_TEXTMODE_PUT`) while the current layer is TEXTMODE. FILL WITH BOTH / CHARACTER: a BFS over cells (`TM_fill_key`: char -1 for a blank / empty cell, FG -1 if no ink, BG -1 clear / -2 hidden by a full glyph / -3 PETSCII ONE) - the brush character in the FG colour (no brush: a full block), CHARACTER keeps each cell's colours (`TM_fill_put%`); with no character brush and a half-block cell clicked, BOTH floods half-blocks (`TM_hb_set%`). FILL WITH COLOR (and any fill with the layer's opacity lock on) = `TM_fill_color`: a BFS over the layer's pixels as they show (`TM_fill_px_key%`: FG / BG index, -1 clear, through `TM_look_cell$(TM_legal_cell$)` and the 9th column), the clicked colour's pixels joined 4-way; STOP AT CHARACTER / BOTH also keeps to cells of the clicked one's character (half-block glyphs and blanks one class). Painting, every reached cell takes DRAW's FG and BG through `TM_paint_part%` 4 then 3, the same as PAINT WITH COLOR (Rick 2026-12-13: "yes"); erasing, a reached BG pixel clears its cell's BG (not PETSCII ONE / ECM); opacity lock: clear stays clear, nothing is cleared. FILL WITH COLOR: FG / COLOR: BG (Rick 2026-12-13: "we need COLOR: FG COLOR:BG buttons too"; chips `SBC_FL_FG` 190 / `SBC_FL_BG` 191 between COLOR and BOTH, cfg values 3 / 4 = `COLOR_FG` / `COLOR_BG`) = the same flood with `part` 1 / 2: every reached cell takes the FG swatch as its FG (empty cells skipped) / the BG swatch as its BG (an empty cell becomes a blank, transparent BG = CLEARBG; PETSCII ONE / ECM refused with a status flash). CONTIGUOUS off = every match; a selection keeps what it covers; one main undo step (`TM_undo_step`). Gradient / pattern fills are flat colour here. QA `textmode-fill.sh` (dump `TMCR row |cells`: code FG BG hex a cell, `....` never written).
- **PETSCII colour ORDER** (Rick 2026-12-13: "an option for the PETSCII colors to use this EGA-ish setup ... it's just the way they are applied/arranged for an ANSI artist"): cfg `TEXTMODE_PETSCII_ORDER` C64 / EGA (Settings > TEXTMODE `ORD0/1`, the panel's ORDER chips `ORDC64` / `ORDEGA`, actions `TM_ACT_ORDER` 2825-2826). `TM_ord_*` (TOOLS/TEXTMODE-EDIT): on a 16-colour PETSCII layer in EGA order (Rick's pick, option C of a side-by-side comparison: 0 black 1 blue 2 green 3 cyan 4 red 5 purple 6 orange 7 lt grey 8 dk grey 9 lt blue 10 lt green 11 grey 12 lt red 13 brown 14 yellow 15 white), else the palette's own: `TM_ord_n%`, `TM_ord_idx%(s, slot)`, `TM_ord_slot%`, `TM_ord_step%`, `TM_ord_key%` (Ctrl / Alt + n, again n + 8). The Character Map's swatches and the TEXTMODE panel's are slots; the colour keys and FG / BG < > step slots. Cells, files and TM_PAL stay C=64 numbers. QA `textmode-petscii-order.sh`.
- **PAINT WITH / SELECT BY** (Rick 2026-12-13: "add PAINT WITH in textmodes for all the other drawing tools ... and for magic wand SELECT BY CHARACTER, COLOR, BOTH"). PAINT WITH: Tool Options `SBC_L_TMPAINT` + chips `SBC_PT_P0` 183-185 (`SELBAR_list_paint%` and the MyPaint list, on a TEXTMODE layer), cfg `PAINT_TEXTMODE_PUT` (default BOTH). `TM_paint_mode%(li)` = 1 (COLOR) when the layer's opacity lock is on, else the cfg. `TM_hb_convert%` (the commit) and `TM_hb_quantize` (the preview - it writes into the cells, draws, then puts `TM_CELLS` back) both go through `TM_paint_put%`: 0 CHARACTER = `TM_fill_put% ..0` (erase: char 32, colours kept), 1 COLOR = whole cells: `TM_paint_part%` BG then FG - the character kept, the cell takes DRAW's FG and BG (Rick 2026-12-13: "this section here won't adopt my background and foreground color"; the old per-half `TM_paint_color%` painted only the crossed part in the stroke colour, so a cell never took the BG) - not the BG on PETSCII ONE / ECM; an empty cell becomes a blank; erase = clear BG; lock: nothing cleared, a clear BG stays clear, 2 BOTH = the old path (`TM_cb_set%` / `TM_hb_set%`), 3 / 4 COLOR: FG / COLOR: BG (chips `SBC_PT_FG` 192 / `SBC_PT_BG` 193 between COLOR and BOTH, `SELBAR_list_paint_with%`; Rick 2026-12-13) = `TM_paint_part%`: the FG swatch into the FG (empty skipped, erase nothing) / the BG swatch into the BG (empty -> blank, erase / transparent = CLEARBG, PETSCII ONE / ECM nothing - `TM_hb_convert%` flashes it once; lock: nothing cleared, clear stays clear); the opacity lock keeps 3 / 4. Modes 0 / 2 with a character brush, and modes 0 / 3 / 4 always, go one sample per cell (nH = 1). SELECT BY: `SBC_L_TMWAND` + chips `SBC_WD_B0` 187-189 in the wand's list, cfg `WAND_TEXTMODE_BY`; `TM_wand%` (hooked first in `MAGIC_WAND_select_with_mode` / `MAGIC_WAND_select_all_color`) builds a cell mask (`TM_wand_mask&`, matching like the fill's STOP AT: char, FG + BG, both) and `SELECTION_merge_new`s it. Dump: SELBARF adds the two keys (fields 15, 16). QA `textmode-paint-with.sh`.

## A TEXTMODE layer stays TEXTMODE (R4-100 / R4-101, Rick 2026-12-09)

- **Empty is fine:** `TEXT_commit` / `TEXT_cancel` delete an empty text layer (BUG-29) - not a TEXTMODE one (`TM_ok%`): an empty grid is a canvas to draw on.
- **Never baked behind the user's back:** `TEXT_apply` (Esc with the Text tool) ends a TEXTMODE edit as `TEXT_commit` does. Commands that need pixels - effects, Ctrl+T (`TRANSFORM_activate`), Image > Scale -50% / 2x - are refused on a TEXTMODE layer with a status word (`TM_keeps_cells%` in `TOOLS/TEXTMODE-EDIT`); Layer > RASTERIZE TEXT / RASTERIZE ALL TEXT still bake it when asked. Delete with no selection empties the cells (the half-block commit) instead of deleting the layer. Duplicate Layer copies the grid: `TEXT_LAYER_copy_data` calls `TM_copy_slot` (it was written for that and never called - a copy was a plain, empty text layer).
- **The effect pre-step** in `CMD_execute_action_run` bakes a live text layer before an effect only for `CMD_is_effect%` ids. It was every id 2001-2281, which took in the Character Map (Ctrl+M) / Char Grid / Color Mixer / Pen Control / Preview toggles - showing a panel on any text layer rasterized it.
- QA: `textmode-stays.sh`.

## Layer composite export (PLANS/ANSIMATION.md part 1, Rick 2026-12-09)

"render/save on EXPORT what i am seeing": text art export (File > EXPORT / the Text bar's [EXPORT], Save / Save As to `.ans .asc .bin .xb .seq .bas .petmate .txt`, EXPORT SELECTION, OPEN IN EDITOR) writes every visible TEXTMODE layer stacked, not only the current one.

- **Which layers** (`TM_export_order$` in `TOOLS/TEXTMODE-IO`): z top-down, visible (its eye and `LAYERS_groups_shown%`), a TEXTMODE layer on the current layer's grid (`TM_same_grid%`: kind, cell size, cols / rows, startX / startY). Anything else visible is counted as left out. `""` = the current layer alone: `CFG.TEXTMODE_EXPORT_VISIBLE` off (Settings > TEXTMODE > EXPORT ALL VISIBLE LAYERS, `TEXTMODE_EXPORT_VISIBLE`), only it visible, or none visible; a hidden current layer with one other visible exports that one. Sets `TM_EXPORT_NOTE` ("3 TEXTMODE LAYERS AS SEEN; 2 OTHER LAYERS LEFT OUT") for the status line / EXPORT SELECTION alert.
- **The cell rule** (`TM_composite_into s, order$` = `TM_comp_cell$` per cell, in the pure `TOOLS/TEXTMODE`, unit-tested): no blend modes or opacity, a cell is there or not. EMPTY falls through; half-block readable cells (`TM_hb_readable%`: a half glyph, full block, blank) combine per half - clear halves fall through, the result from `TM_hb_cell$`; a glyph on a clear BG takes the colour of the LOWER half of the first cell below that has one there (`TM_hb_get`: a full block's is its FG - its BG byte is 0; a clear lower half: on down; none: stays clear) - Icy Draw's `make_solid_color` (`~/git/icy_tools`, `icy_engine/src/text_buffer/mod.rs`: the underlying char's `lower_block_color`), aligned 2026-12-10 (was: the upper half when the lower was clear); any other cell wins; a glyph under halves already set fills the clear halves with its BG. A cell from one layer alone is kept byte for byte.
- **The screen shows the same cell (TX-3, Rick 2026-12-10: a shade over a half block showed both halves through its holes - "that should not be possible")**: `TM_stack_follow` (LOOP_start, once a frame) keeps `TM_BELOW(slot)` = the visible same-grid TEXTMODE slots under each one, nearest first, rebuilt (and every TEXTMODE image redrawn) when the signature of the TEXTMODE layers (slot, z, eye + groups, kind, size, cell, place) changes. `TM_draw_cells` draws a CLEARBG cell of a slot with a stack as `TM_comp_cell$(slot, MKI$(slot) + TM_BELOW(slot))` - opaque, so the pixel stack shows the one cell; `TM_changed` calls `TM_changed_above`: the slots stacked over the changed one redraw the same cells. A layer's own image (thumbnail, RASTERIZE) therefore holds the colours under its clear cells.
- **Legal cells (`TM_legal_cell$` / `TM_legal_block$`, pure, unit-tested)**: without iCE (ANSI / ASCII) a BG of 8-15 is the blink bit, so a cell asking for one becomes the same picture legally - a blank = a full block in that colour, a full block drops its BG, a half block with a dark FG swaps for the other half (FG <-> BG), a shade with a dark FG swaps light <-> dark (176 <-> 178; 177 swaps its colours), else the BG dims (AND 7, what a screen shows). Every writer reads through it (`TM_io_cell` - .ans / .bin / .xb / .asc -, the .bas writer, `ANSMX_frames$`, `TAKEX_frames$`) and so does `TM_draw_cells`: the screen and the file agree. iCE, PETSCII, EMPTY and CLEARBG cells pass as they are.
- **The write**: `TM_export_file%` composites into the current slot's cells, `TM_export_slot%` writes them (the old body: palette, font, SAUCE = the current layer's), the cells are put back. `TM_export_cells%` composites first, then cuts the block.
- QA: `textmode-export-layers.sh` (Ctrl+S with a copy layer: both in the .ans; the copy hidden: not; the setting off: the current layer alone); `textmode-layers-new.sh` (NEW TEXTMODE LAYER, the click rule, the screen's one-BG cell sampled with ImageMagick, the .ans's SGR); unit "composite cell:" / "legal:" checks in `textmode-unit.bas`.

## More than one TEXTMODE layer (TX-1 / TX-2, Rick 2026-12-10)

- **NEW TEXTMODE LAYER** (`TM_ACT_NEW_LAYER` 2823 → `TM_add_layer%`; Layer menu, command palette, the Text bar's `[+ LAYER]` = `TMB_NEWLAYER` 16 - the last control, so the older `TMBC` numbers stay; Layer > NEW TEXT LAYER (712) while `TMS.want`): an empty TEXTMODE layer above the current layer on the grid of `TM_target_layer%` (edited, else current, else topmost TEXTMODE layer): kind, cols / rows / cell, place, font, 9PX, iCE, palette, `TM_HB_G`, PETSCII BG mode + screen colours, SAUCE, cursor; named TEXTMODE n; being edited. None yet: `TM_start%`. (Not `TM_new_layer%`: QB64 names ignore case and `TM_NEW_LAYER` is a variable.) Before this only Duplicate Layer made a second one: every click inside a grid re-edited the topmost.
- **The click rule** (`TM_mouse_press%`): the cursor's layer while editing; else `TM_current_at%` (the current layer, if it is a visible TEXTMODE layer under the point - picked in the Layers panel), else `TM_layer_at%` (the topmost), else with TEXTMODE on a new one (`TM_start%`).
- **Text systems open ready to type** (`DRW_new_document`, after `NIO_apply`): a preset with `TEXTMODE=1` (SYSTEMS: ANSI 80X25 / 80X50, C=64 / PET PETSCII) gets `TM_start%` over the BG layer, then `HISTORY_clear` - the document starts with it, being edited. QA `new-image-text-systems.sh` checks 2 layers + an edited grid of the preset's size.
- An empty TEXTMODE layer is never deleted on commit (only plain text layers are: `TEXT_commit` / `TEXT_cancel` skip `TM_ok%` slots).

## ANSIMATION export (PLANS/ANSIMATION.md part 2, Rick 2026-12-09)

ANIM > EXPORT > ANSIMATION (TEXTMODE)... (`ANIM_ACT_EXPORT_ANSI` 2599 → `ANSMX_action`) writes the animation's frames, each the visible TEXTMODE composite (part 1), as one `.ans` stream, an asciinema `.cast` or a QB64 player `.bas`. Three layers, pure to glue:

- **`TOOLS/ANSIMATE`** (`ANSM_`, pure, `QA/unit/ansimate-unit.bas`): `ANSM_begin%(cols, rows, n)` (FALSE past 80 x 50; `scrRows` 25, or 50 for a frame taller than 25), fill `ANSM_F(i)` (TM cells) + `ANSM_HOLD(i)` (ticks), set `ANSM.fps / baud / hideCursor / clearWhenSmaller / modern / utf8`, `ANSM_encode$`. Frame 1 on `ESC[0m ESC[2J`; then a diff against the encoder's own screen model (3 bytes a cell): cheapest move of absolute / CR / `ESC[nA/B` / CR+LF / `ESC[nC/D`, or re-print a gap of <= `ANSM_REPRINT_MAX` cells; minimal SGR (a reset only to turn bright / blink off; a blank keeps whichever FG is cheaper); a full redraw when shorter. **Never writes the screen's last cell** (80, scrRows) - it scrolls (`ANSM.lastCellSkipped`); after the last column the cursor is unknown (ANSI.SYS wraps at once, a VT100 later), so the next move is absolute. Baud padding = `ESC[s ESC[u` pairs to each frame's hold, the remainder carried; frames whose changes alone run longer are `ANSM.overruns` + `ANSM_REPORT`. **Every frame ends in at least one pair** (an overrun, or under 6 bytes left, too; that pair is not paid back) - the pause is what IMPORT ANSIMATION cuts at (without it, frames merged). `ANSM_DRAWN(i)` / `ANSM_END(i)` = stream offsets. Control chars 0/7/8/9/10/13/26/27 print as spaces. `ANSM_cast$` (asciinema v2: modern SGR 90-107, UTF-8 from CP437, one event a frame at its time) and `ANSM_bas$` (SCREEN 0 player, `DATA row, col, fg, bg, kind, "text"` runs, hex for runs with control / high / `"` chars, `CONST FPS, LOOPS`; a frame's `' frame N` comment on its own line - after DATA a `'` is data, READ got ERR 2 and the player drew nothing; unit `data_quote_ok$`).
- **`TOOLS/ANSIMATE-IO`** (`ANSMX_`): `ANSMX_frames$(s)` builds the frames from the lightbox order (`ANIM_play_order%`), the frame cell offset by the layer's `startX/Y`, cells off the grid blank; refuses PETSCII and frames not whole cells / past 80 x 50. `ANSMX_body$` adds SAUCE for `.ans` (frame size, iCE when a bright BG was written). `ANSMX_batch%` for the CLI (`--export-ansim PATH`, format from the extension; the current layer, else the topmost visible TEXTMODE layer).
- **`GUI/ANSIMATION`** (`ANSMD_dialog%`, a UX form in `UXW_` since 2026-12-25: `ANSMD_html$`, ids `R_ALL` `F_CAST` ..., `WAYS` greys TOWARD; its four siblings IMPORT / TAKE / TAKE TO FRAMES / TRANSITION are `GUI/ART-WINDOW` windows beside it): FRAMES ALL / TAG (the X-sheet's selected tag of 2+ frames, which `ANIM_EXPORT_action` put in `ANIM_EXP_A/B`; `ANSMD_range%` switches and loads the frames again; the tag's name drawn as typed), FORMAT .ANS / .CAST / .BAS, BAUD (NONE 2400 ... 115200, .ANS only), HIDE CURSOR (not .BAS), LOOP (.BAS only), a summary from the real encode (frames, size, bytes, play time, overruns, last cell). EXPORT saves the options: `ANSIMATION_FORMAT$` / `_BAUD&` (14400) / `_HIDE_CURSOR%` / `_LOOP%`.
- **IMPORT ANSIMATION** (ANIM > IMPORT ANSIMATION..., `ANSMI_ACT_IMPORT` 2910 → `ANSMI_action`): the other way. `ANSM_decode&` (pure, in `TOOLS/ANSIMATE`) cuts a stream with `ANSM_cuts&` - at its pauses (after an `ESC[s`/`ESC[u` run that follows a printed glyph; a run with nothing printed since makes the last frame longer; before an `ESC[2J` that follows a print), timed by bytes / (baud / 10 / fps), or every tick at a baud - then plays it **once** through `ANS_parse_stream%` with snapshots (`ANS_SNAP_AT` cuts → `ANS_SNAP` distinct screens, 9 bytes a cell, `ANS_SNAP_OF` cut → screen, `ANS_SNAP_MAX` cap) (a snapshot re-reads only the rows written since the last one - `ANS_SNAP_LAST` / `ANS_SNAP_LO` / `_HI`; once `ANS_SNAP_MAX` screens are kept and a new one comes, `ANS_SNAP_STOP` ends the parse: every tick of a 200 KB file took 6.3 s a decode, now 0.3 s, the same frames) and merges runs of one screen into holds (<= 99; a longer pause is several frames, so `ANSM_DS` / `ANSM_DH` grow past the cut count - they were sized to it: ERR 9). Glue `ANSMI_load%` (SAUCE: size, iCE, 8x8) / `ANSMI_decode&` (frame size: SAUCE's when <= 80 x 50, else 80 x 25, 50 when drawn below row 25; the stream wraps at the frame's width, as the ANSI importer - it wrapped at 80; at most `ANSMI_cap&` frames = a <= 4096 px sheet on a TEXTMODE grid) / `ANSMI_build%` (a new document: `DRW_create_canvas_at_size`, one TEXTMODE layer holding the sheet, `ANIM_set_layout%`, holds, fps). Window IMPORT ANSIMATION (GUI/ANSIMATION, dump `.artw`): CUT AT ITS PAUSES / EVERY TICK (default: pauses when the file has `ESC[s`/`ESC[u`), BAUD, FPS, a real decode as the summary. Dumps `<dump>.ansid` (`ANSID open result pause baud fps frames`, `ANSIDS`, `ANSIDC`) and `<dump>.ansimi` (`ANSMI frames cols rows cellH cut`, `ANSMIH` holds). Unit "decode" checks compare tick by tick with the encoder's frames; QA `anim-ansimation-import.sh` (pauses, re-export played back, ticks). Not handled: a stream that scrolls (it is read on a growing grid, the top 50 rows kept); an overrun frame (no pause after it) merges with the next.
- **Importer split:** the ANSI interpreter moved to `INPUT/ANS-PARSE` (`ANS_parse_stream%` ...) so the unit test plays streams back (and hostile ones: a lone ESC at the end, `ESC[32767B` twice, 32800 line feeds, 4200 tabs - the cursor's y / x now clamp at 8191 in LONG arithmetic, `_ANDALSO` before reading past the end); `ANS_PARSE_CLEAR` makes `ESC[2J` clear the grid (off for file import, which keeps the old behaviour).
- QA dumps: `<dump>.ansim` (`ANSMD open result fmt baud hide loop`, `ANSMDR ALL|TAG tag frames`, `ANSMDS k text`, `ANSMDC name x y w h`) and `<dump>.ansimx` (`ANSMX fmt n cols rows bytes overruns lastCell ice`, `ANSMXE` frame ends, `ANSMXN` note). Test `anim-ansimation-export.sh` (dialog, .ans played by its own ANSI.SYS model, SAUCE, padding, CLI .cast / .bas, the .bas compiles and PLAYS: a console copy of it - sed: `$CONSOLE:ONLY`, each run PRINTed, no waits - must READ every run with no error).

## RECORD TAKE (PLANS/ANSIMATION.md part 3, AN-15..)

ANIM > TAKE (TEXTMODE) > RECORD TAKE (`TAKE_ACT_REC` 2911, a checkbox; also the Text bar's REC TAKE toggle `TMB_REC` 15 and a click on the status bar's TAKE badge) logs every change to a TEXTMODE layer's cells, timed, as an **event**; DELETE TAKE (2912, asks first) drops it; EXPORT TAKE... (2913) and TAKE TO FRAMES... (2914) below.
- **No hook in the edit paths:** `TAKE_tick` (DRAW.BAS, after `CREC_tick`) compares each recording slot's `TM_CELLS(s)` with `TAKE_SHADOW(s)` once a main-loop pass; `ANSM_cells_diff$` (pure, `TOOLS/ANSIMATE`; whole rows first) gives the changed cells. So typing, blocks, stamps, colour keys, TDF, undo / redo (an undo is just more changes) are all caught with no change to any tool, and changes made in one pass are one event. `CFG.TAKE_CURSOR_MOVES` (default FALSE, Rick's open question 7) also logs a cursor move alone.
- **Event** (`ANSM_take_event$` / `ANSM_take_ms&` / `ANSM_take_apply&`, pure): MKL$ ms, MKI$ cursor col, MKI$ row, MKL$ n, then n × (MKL$ cell index + the 4-byte new cell) - `ANSM_TAKE_HEAD` 12, `ANSM_TAKE_CH` 8. Only new cells: a take is replayed forward from `TAKE_START(s)` (the cells when it began). `TAKE_EV(s)` grows in 4 KB+ steps; `TAKE(s).bytes` is the length in use, `TAKE(s).n` the events, `TAKE(s).ms` the length when stopped.
- **State** (`TAKE_OBJ` in `TOOLS/TEXTMODE.BI`, per TM slot: `rec`, `t0#` (TIMER, midnight wrap in `TAKE_now_ms&`), `cols` / `rows`, cursor). `TM_take_clear` runs in `TEXT_LAYER_alloc` / `TEXT_LAYER_free` and `TM_reset_all`, so a new or freed slot, and every document load, starts with no take - **never in `TM_on` / `TM_off`**: an undo restores the layer through `TM_deserialize&` (TM_off + TM_on) and must keep the take (that bug wiped it on every Ctrl+Z). Stopped then started again goes on with the same take: its clock resumes and what changed meanwhile is one event. A grid of another size stops the take (and RECORD then starts a new one); a slot that is gone stops it.
- **Glue** `TOOLS/TAKE` (`TAKE_command`, `TAKE_toggle`, `TAKE_stop`, `TAKE_log`, `TAKE_info$`, `TAKE_badge_draw%` - "TAKE n" with a red dot while recording, dim when stopped, left of the CREC badge; `TAKE_BADGE_X1/X2` hit-tested in `STATUS_handle_click`). `CFG.TAKE_IDLE_CAP!` (default 2 s) is for the export's REAL IDLE CAPPED timing. RECORD on a grid whose size differs from the take's start clears it, even a take with no changes yet (AN-22: DELETE TAKE cannot reach an empty one, so it used to stop again at once, every time - `anim-take-resize.sh`). The sheet TAKE TO FRAMES / IMPORT ANSIMATION build is laid out by `ANSM_sheet_grid%` (pure, unit-tested): about square, but tall frames take every row that fits and go wider (a 40 x 50 grid of 8 x 16 cells used to refuse 31+ frames). **Full** (AN-20): a take keeps at most `CFG.TAKE_MAX_KB&` (default and most 12288 KB: its start + its events, `TAKE_full%`), so a layer's grid + take stay under `DRW_TM_BLOB_MAX` (16 MB, TOOLS/DRW.BI). The event that would go over is not logged: recording stops (a flash), `TAKE_SHADOW` stays where the take ends (QA dump `TAKES 1` = the take replays to the shadow, while `TAKEC` compares with the layer), and RECORD TAKE again only says it is full. Test `anim-take-full.sh` (TAKE_MAX_KB=1).
- **In the .draw** (AN-16): `TAKE_serialize$` appends a "TK01" block after the layer's TM02 grid in the TEXTMODE section's blob (no version bump: an older v32 build reads the grid and skips the rest); `TAKE_deserialize` reads it back stopped, checks it (`ANSM_take_unpack&`: start = cols x rows cells, every event whole, the count), drops one for another grid size, and rebuilds `TAKE_SHADOW` by replaying it (`ANSM_take_end$`), so RECORD goes on with it. A take being recorded is saved as it is so far. A blob over `DRW_TM_BLOB_MAX` is saved without its take (a warning); on open, a block over it is skipped with SEEK and the loop goes on (it used to `EXIT FOR`, losing that layer's grid and every later one). Not in `TM_serialize$`, which undo snapshots use.
- **EXPORT TAKE** (AN-17, `TAKE_ACT_EXPORT` 2913 → `TAKEX_action`; CLI `--export-take PATH`): `ANSM_take_frames&` (pure) turns the take into encoder frames - the screen (top left, <= 80 x 50, `ANSM_take_crop$`) after each event on `fps` ticks: timing `ANSM_TIME_REAL` / `_CAPPED` (a gap over the cap is the cap) / `_EVEN` (one step a change), then / speed; TRIM fromMs (earlier events make the first screen) / toMs (later ones left out); events on one tick are one frame, a screen that looks the same only makes the frame before longer; frame 1 = the screen as the take began, the last holds a second; at most `TAKEX_MEM_MAX` (64 MB) of cells / 32767 frames (`ANSM_TCUT`, `ANSM_TUSED` = events in them). Then the frames export's own writer (`ANSMX_body$` / `ANSMX_write%`: .ans + SAUCE / .cast / .bas, `ANSIMATION_*` options shared). Window EXPORT TAKE (GUI/ANSIMATION, dump `.artw`: TIMING, CAP, EVEN, SPEED, FPS, TRIM = the two ends dragged on the strip, FORMAT, BAUD, HIDE, LOOP, the summary measured by `ANSMD_measure`); EXPORT saves `TAKE_TIMING$` / `TAKE_IDLE_CAP!` / `TAKE_EVEN!` / `TAKE_SPEED!` / `TAKE_FPS%`; TRIM is not saved. A recording take is stopped first. QA dump `<dump>.taked` (`TAKED open result timing cap even speed fps from to fmt baud frames used cut`, `TAKEDS`, `TAKEDC`); test `anim-take-export.sh`.
- **TAKE TO FRAMES** (AN-18, `TAKE_ACT_FRAMES` 2914 → `TAKEF_action`): `ANSM_take_keys&` (pure) picks the take's key screens - the screen as it began, then the screen after an event the next one follows more than `pauseMs` later (CUT AT ITS PAUSES) or after every `everyN` events, and the end; a screen the same as the frame before is skipped; frames are the whole grid (not cropped to a screen), hold 1. `ANSMI_sheet%` (TOOLS/ANSIMATE-IO, split out of IMPORT ANSIMATION's builder: frames from the decoded snapshots or from TM cell strings) makes the new document - one TEXTMODE layer of the source's kind / font / SAUCE / iCE, the frames on a sheet (`TAKEF_cap&`: <= 4096 px, the grid limits). Dialog `TAKEF_dialog%` (CUT AT, PAUSE, EVERY, FPS, summary; the choice lasts the session: `TAKEF_BYPAUSE` / `_PAUSE` / `_EVERY` / `_FPS`), then the unsaved-changes question (the take stays in the old document). QA dumps `<dump>.takef` (`TAKEF open result bypause pause every fps frames used cut`, `TAKEFS`, `TAKEFC`), `<dump>.takefb` (`TAKEFB frames cols rows used cut`); test `anim-take-frames.sh`.
- QA: `<dump>.take` (`TAKE slot rec events bytes ms cols rows`, `TAKEC same` = the take replayed from its start equals the layer), dock dump `TAKEB x1 x2 y1 y2 rec events`. Unit "take" checks in `QA/unit/ansimate-unit.bas`; GUI `anim-take-record.sh`.

## The TEXTMODE panel (TXP, Rick 2026-12-12)

"the crowdedness of the text tool options is a problem" -> a dock panel, `GUI/TEXTMODE-PANEL`
(`TXP_`), `DP_TEXTMODE` 18, View > Panels > TEXTMODE / the PANELS bar / "View: TEXTMODE Panel"
(`TXP_ACT_PANEL` 2824, in `TM_action`'s range → `TXP_toggle`). A full dock panel: own header
(twirl + [x], History's pattern), Scale (`TEXTMODE_PANEL_SCALE`, handle menu + Settings Panel
Scale), docks in a column or a top / bottom row, floats and resizes, workspace keys.
- **Shows** (`TXP_wanted%`) while `CFG.TEXTMODE_PANEL` and a TEXTMODE layer is edited or current
  (`TM_io_slot%`) or the Text tool is in TEXTMODE (`TMS.want`); not while F11 hides the chrome.
  Placed above the char map in its column (`DOCK_textmode_place`), else under Layers.
- **While it shows, the Text bar keeps only TEXTMODE + KIND** (`TXP_slims_bar%`; `TMB_render`
  stops after them, `TMB_key$` includes it). With the panel off the bar is as before.
- **On our UX, tabs since 2026-12-25** (mockup approved by Rick; answers in the header of `TEXTMODE-PANEL.BI`): three UX forms -
  PIN (kind, FIND, colors, F-keys: on every tab), TABS, BODY (the tab: `TXPT_DRAW / BLOCK / FILL / PAGE / INFO`) - plus
  controls drawn by DRAW into slots of them (swatches, F-key glyphs, pictures, bins, the sheet, the curve, the USED list).
  `TXP_build_tab` lists rows (`TXP_buttons` / `TXP_pills` / `TXP_checks` / `TXP_slot` / `TXP_list` / `TXP_num` / `TXP_head` /
  `TXP_say`) into `TXP_R()` / `TXP_C()` / `TXP_S()`; `TXP_*_html$` writes them as markup, `TXP_form_make` lays the form out and
  reads every box back (`TXP_CB`), `TXP_draw_ctl` paints only the slots. **A new control: one `TXP_chip%` / `TXP_check%` line in
  the tab's SUB**, its code in the QA lib's `txp_tab_of`. A form is made again only when its markup changes.
  The tab is `CFG.TEXTMODE_PANEL_TAB`; a block marked goes to BLOCK without saving that (`TXP_watch`, `TXP_marked%` - one marked
  with Shift counts while still MARKING). In a wide row PIN is at the left of the body (`TXP.wide`). Dropdowns `TXPD_*` →
  `TXP_drop`; number boxes `TXP_num_*` (`TXPN code value` in the dump). QA helpers `QA/textmode-panel-lib.sh`: `txp_click CODE`
  goes to the control's tab first, `txp_pick CODE ROW`, `txp_num CODE VALUE`, `txp_tab`.
- **HELP** `GUI/TEXTMODE-HELP` (`TMH_`, action 2836, dock panel `DP_TMHELP` 22, cfg `TEXTMODE_HELP` / `_SCALE`): one form with all
  sections below each other, its image cut into sections; `TMH_layout` takes the fewest columns that show them all, else tabs. Keys
  live from `TM_key_name$(slot)`: **a new TEXTMODE key goes in `TMH_section$` too**. Until the user moves or sizes it (`TEXTMODE_HELP_PLACED`), `TMH_auto` -> `TMH_place` fits it: the narrowest that breaks no line, as high as the longest tab, over the canvas' middle, again when its Scale or the window changed; too high for the view = long tabs in two columns (`TMH_cut&`). Its note = `TMH_top`. Dump `TMH` / `TMHT`, QA `textmode-help.sh`.
- **FIND** (Rick 2026-12-25) over the sections: a one-field UX form (`TXP.ff`, `TXP_find_*`), its
  words in `TXP.find`; `TXP_build_found` then lists only what `TXP_find_in%` finds, on any tab,
  each under TAB > ITS HEADING (a click on it goes there). Hooks: `TXP_key%` (DRAW.BAS,
  KEYBOARD.BM: it also drains INKEY$), `TXP_find_frame%`, `CTX_TEXT_ACTIVE`. A press on the panel is
  used up before the frame hook sees it, so `TXP_click%` ends the typing itself. Dump `TXPF`, QA
  `textmode-panel-find.sh`.
- **Controls reuse existing actions** (`TM_ACT_*`, `TC_ACT_*`, `TAKE_ACT_*`, 2050 / 2053 / 2054 /
  205 / 517 / 1530) or `TM_menu_do(TMM_*)`; palette chips: click FG, right-click BG
  (`TM_set_color` while editing, else DRAW's FG / BG from `TM_PAL`); F-key chips type
  (`TM_fkey_type`); with nothing edited the block's part says "EDIT THE LAYER FIRST".
- **Tooltips name the keys** (TXP-TIP, Rick 2026-12-12: "for every button or function that has a
  supporting hotkey shortcut, that should show up as tooltips"): a TEXTMODE key slot through
  `TXP_k$(slot)` / `TXP_k2$` (" (KEY)" as bound now, "" when unbound - never a fixed "ALT+B"),
  a DRAW action's key added on hover by `TXP_tip_at%` via `TXP_act_key$` when the first line names
  none (plain character keys and binds the current `INPUT_CONTEXT` rules out are skipped: Ctrl+M
  is off while text is edited). The canvas right-click menu reads the same slots. The dock dump's
  `TIP` line ends `|text` for a TOOLTIP_SRC_SEL_BAR tip (lines joined by " / "). QA
  `textmode-panel-tips.sh`.
- **USED** (Rick 2026-12-25): what the layer / marked block uses, counted. Pure core `TOOLS/TM-USED`
  (`TXU_count` / `TXU_list` / names / `TXU_file$`, `QA/unit/tm-used-unit.bas`), glue `TOOLS/TM-USED-RUN`
  (`TXU_section`, `TXU_overlay` lights a row's cells, `TXU_replace`, EXPORT LIST window), actions 3852 /
  3853, dump `TXU` / `TXUR`, `<dump>.used`, QA `textmode-used.sh`. Names: `ASSETS/FONTS/UNIFONT/unicode-names.txt`
  from `DEV/textmode/unicode-names.py`. A new count is needed after any cell change: `TXU_sync` compares the cells.
- **BLOCKS** (BLK, Rick 2026-12-12: "TEXTMODE panel BLOCKS section, matching kind only,
  automatic"): `TOOLS/TEXTMODE-BLOCKS` (`TMBK_`): sets of blocks (`TM_copy_rect$` format) in
  `<data>/TEXTMODE-BLOCKS/<ASCII|ANSI|PETSCII>/<set>.tmbk` ("TMBK" + MKI$ version, kind, count, then
  MKL$ len + block each); `TMBK_ensure kind` (from the section's layout) loads the set last shown
  for the edited layer's kind (`.last-set`), so a kind never sees another's blocks. Starter sets
  `ASSETS/PRESETS/TEXTMODE-BLOCKS/<KIND>/STARTER.tmbk` (written by `DEV/textmode/blocks-starter.py`,
  seeded once per name: `.examples-copied`). Bins (`TXPK_BIN`, `TMBK_BIN_W` x `_H` units) draw the
  block 1:1 in the layer's font / palette (`TMBK_draw_block`, cached per look `TMBK_look_key$`),
  a big one shrunk once by area (`TMBK_shrink&` - `_PUTIMAGE ... _SMOOTH` samples two rows and
  dropped the 1 px lines of box glyphs whole). Click = `TM_stamp_block` (opens the layer for editing first); right-click =
  the dock menu (`DOCK_UI.menuTmbk`, `TMBK_MENU_NEXT`): STAMP / MOVE LEFT / RIGHT / DELETE / UNDO
  DELETE (one step); + ADD (`TMBK_add_marked`: the float, else the marked block), + FILE...
  (`TM_file_block$`, split out of `TM_stamp_file%`), < / > sets, NEW SET... (a name). Each change
  writes the set file at once. Dump `TMBK kind n binW binH |set`, `TMBKB i w h len`. QA
  `textmode-blocks.sh` (a scratch `DRAW_DATA_DIR`).
  - Picking another bin while stamping (BLK-2, Rick: "the click to select the new one draws on
    the canvas on the leftmost edge"): the float followed the pointer under the docked panel (the
    grid runs on under it) and the pick's press stamped there. `TM_float_up` now cancels a stamp
    float (puts the grid back) instead of dropping it, and the pointer drives the float only where
    `POINTER_build` reached its tool cursors that frame (`POINTER.CANVAS_X/Y`, else -32768) - the
    region table cannot tell, `REGION_clear_all` empties it on frames that do not redraw the GUI.
    Dump `TMFLB n` = non-blank cells of the grid under the float.
  - IMPORT SET... / EXPORT SET... (BLK-4, Rick: "a way to import and export block set!"): chips
    `BSETIMP` / `BSETEXP` (`TXPO_BINIMP` / `_BINEXP`). `TMBK_export_set` writes `TMBK_bytes$` of the set
    shown; `TMBK_import_set` -> `TMBK_import_file$` parses (`TMBK_parse%`: magic, version <= ours, kind
    0-2, the valid blocks) and writes them anew into the file's own kind's folder - the name from the
    file stem, "NAME 2" ... on a clash (case ignored). Same kind: shown; another kind: that kind's
    `.last-set` (`TMBK_remember_as`). Not a set: `DRAW_alert`, nothing written. Both dialogs start in
    `LAST_DIR_KIT` (shared with the DRAW Kit dialog). QA `textmode-blocks-share.sh`.
  - Stamp colours (BLK-3, Rick: "a stamp mode: MULTI-COLOR | SINGLE COLOR"): `CFG.TEXTMODE_STAMP_SINGLE`
    (cfg `TEXTMODE_STAMP_COLORS=MULTI|SINGLE`), chips in BLOCK and BLOCKS, canvas menu items
    `TMM_STAMP_MULTI` / `_SINGLE`, Alt+C (key slot 66) = `TM_stamp_colors_set`. SINGLE: `TM_float_place`
    lays `TM_block_tint$` (fg = DRAW's FG index, bg = BG unless the BG is transparent or the cell is
    CLEARBG; EMPTY cells untouched) - the block itself keeps its colours. `TMFLT_TINT` = the tint
    last laid; `TM_stamp_colors_watch` (each key pass) re-lays when FG / BG change. Dump `TMFLC fg bg`
    = the grid's colours at the float's first non-empty cell. QA `textmode-stamp-colors.sh`.
- QA dump (dock dump): `TXP vis x y w h scroll contentH viewY viewH cols hover |open`,
  `TXPC i x y w h vis on dis kind code |label` (units; PSURF maps to the viewport).
  The QA config pins `TEXTMODE_PANEL=FALSE` (qa-harness DRAW adapter) so the older tests keep
  the full Text bar; `textmode-panel.sh` turns it on.

## Starting in TEXTMODE from the command line (TXC, Rick 2026-12-12)

- `--textmode [ansi|ascii|petscii|pet]` = a new page from the SYSTEMS preset (`ANSI 80X25`; ascii = that + `TEXTMODE_KIND=ASCII`; `C=64 PETSCII`; `PET PETSCII`) **and** the built-in `textmode` workspace (`ASSETS/WORKSPACES/textmode.workspace`: TEXTMODE panel, char map, layers, Preview, a trimmed toolbox, `HOTKEY=Ctrl+Shift+F12`). The kind word is taken only when it is one of those, so `--textmode art.ans` opens the file in the workspace. `--workspace NAME` beats the textmode workspace (`WS_startup`).
- `--new [PRESET]` + repeatable `--new-set KEY=VALUE`: `NEWIMG_cli_start%` (GUI/NEW-IMAGE.BM) runs on the first frame in place of the startup NEW IMAGE dialog and calls `DRW_new_document`. `NEWIMG_find_preset$`: a file, a saved preset, then SYSTEMS / QB by NAME / SHORT / file stem without its `NN-` (case, spaces, punctuation ignored - `NEWIMG_norm$`), else the first that starts so. No PRESET: DEFAULT, else factory. `--new-set` goes through `NEWIMG_nip_key%` - the same per-key reader as a `.nip` file. A preset not found or a bad key: `NEWIMG_cli_warn` (`_ECHO` to the console, never `_DEST _CONSOLE`; the log; a status flash), and the dialog opens as usual. A FILE on the command line wins over `--new`.
- The file-argument skippers in DRAW.BAS ask `NEWIMG_cli_takes%` how many arguments each of the three flags uses.
- QA: `textmode-cli.sh` (`DRAW_EXTRA_ARGS`, TMG / CANVAS / TBED / TXP from the dock dump).

## Text UI kit and transitions (PLANS/QB-HERITAGE.md stage 4, 2026-12-21)

- **Shadow cells**: flag `TM_F_SHADE` (4). Colours only: `TM_comp_cells$` draws the
  character of the layers below in the shadow's colours (none below: a blank). `TM_shade`
  turns a written cell into its character in the shadow colours, an empty one into a shadow
  cell. `TM_shadow_cell$` = dark grey on black (PETSCII 11; none on a 2-colour palette);
  `TM_shadow_cols%` 2 on 8x16 cells, 1 on square ones. `TM_drop_shadow` / `TM_dim_rect` /
  `TM_frame_rect%` (`TM_FRAMES` styles, `TM_frame_glyphs$`; PETSCII its own glyphs).
- **Glue** (`TOOLS/TEXTMODE-EDIT`): `TM_block_ui s, op` - `TMM_SHADOW` 31, `TMM_DIM` 32,
  `TMM_FRAME` 33 + style - 1; keys `Alt+W` / `Alt+D` (slots 67 / 68, block keys `W` / `D`),
  the right-click block menu, the panel's BLOCK chips SHADOW / DIM / FRAMEn (greyed with no
  block). One undo step each.
- `TM_paste_block`: a block with a shadow cell has a shape - its empty cells never erase,
  even OVER (a kit window's corners). Shadow cells shade what they land on.
- **UI KIT sets**: `ASSETS/PRESETS/TEXTMODE-BLOCKS/<KIND>/UI KIT.tmbk`, made by
  `DEV/textmode/blocks-starter.py` (`ansi_kit` / `ascii_kit` / `pet_kit`; re-run it after a
  change, the STARTER sets are the same script's).
- **Transitions** `TOOLS/TEXTMODE-FX` (`TMFX_`, pure, `textmode-unit.bas`): `TMFX_window` (a
  window over a screen) or `TMFX_screens`, then `TMFX_frame$(style, dir, k, n)`. Used by
  EXPORT ANSIMATION's BETWEEN rows (`ANSMX_fx`, cfg `ANSIMATION_FX` / `_DIR` / `_STEPS`),
  ANIM > TRANSITION TO FRAMES (`TRFX_action`, action 2950, dialog `TRFD_` in
  GUI/ANSIMATION, dump `<dump>.trfx`; a new document via `ANSMI_sheet%`) and the QuickBASIC
  program of `TOOLS/QB-UI` (same sums: keep them in step). QA `textmode-ui-kit.sh`,
  `textmode-transition.sh`, `qb-ui-program.sh`.
- QA: columns under 9 of an 80-column page lie under the LAYERS panel at the default zoom -
  mark blocks right of it.

## Gradients, patterns and the Fill tool's BANDS (PLANS/TEXTMODE-GRADIENTS.md, 2026-12-22)

- **Core** `TOOLS/TM-GRAD` (`TGR_`, pure, `QA/unit/tm-grad-unit.bas`): ramp + stops -> a step table of
  (char, FG, BG), made legal once (`TGR_legalize%`: no bright BG without iCE, PETSCII's BG modes), then per
  cell `TGR_index%` (shape in pixels, repeat, reverse, curve, rule on the step index). Never dither by colour.
- **Glue** `TOOLS/TM-GRAD-RUN` (`TGRX_`): settings string `CFG.TEXTMODE_GRADIENT` read into `TGRXS`
  (`TGRX_settings_read`), `TGRX_setup%` (a layer's ramp / colours / legality) and `TGRX_shape_setup` (shape,
  repeat, curve, rule: no layer - BANDS uses it too), the armed drag (`Alt+G`, key slot 69), the Fill
  tool's GRADIENT / PATTERN (`TGRX_flood$`, `TGRX_fill_press%`), modes RECOLOR / SHADE. Actions 3420-3489.
- **Bins** `TOOLS/TM-GRAD-BINS` (`TGRB_`), **patterns** `TOOLS/TM-GRAD-PAT` (`TGRP_`): files in
  `<data>/TEXTMODE-GRADIENTS/`; their right-click menu shares `DOCK_UI.menuTmbk`.
- **BANDS** `TOOLS/BAND-FILL` (`BNDF_`): the same core on a picture layer, a colour per step. It owns the
  history snapshot from the press; `BNDF_reset` runs in `TM_reset_all`. `BNDF_ok%` before every `_MEM` write.
- A drag that keeps layer state (`TGRX.drag`, `BNDF.drag`) must be reset where a document loads.
- QA: `textmode-gradient.sh`, `-gradient-bins`, `-gradient-modes`, `-fill-gradient`, `-pattern`,
  `fill-bands.sh`; helpers `QA/textmode-panel-lib.sh`. An option pinned by `--option` is never saved:
  test saving with keys that are not pinned.

## Colors past the 16 (ANSI, 2026-12-25)

`TM_color%(s, rgb)` gives a color a number: itself on UNICODE and ANSI layers (a new one takes the next
free place from 16 up, 256 a layer, the places no cell uses given out again when full), the nearest on
ASCII / PETSCII. `TM_nearest%` adds only on UNICODE: a picture stamped on an ANSI layer stays in its
colors. FG / BG go through `TM_fg_index%` / `TM_bg_index%`, so a picked color is used as it is.
There is no stored mode: `TM_depth%` reads 16 / 256 / 24 from the colors the cells use. Colors past 16
are saved in the TMXP block (none used: the block as it always was). A BG of 16 and up has no blink bit:
never `AND 7` / `AND 15` it. Whatever holds 16 only (.bin, XBIN, .bas, ANSIMATION, QB programs) goes
through `TM_plain16$` / `TM_16%`. A cell from another layer's stack is renumbered in `TM_comp_cells$`.
