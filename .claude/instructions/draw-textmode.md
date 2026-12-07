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
  - `nineCol` (9 px cells), `kind` (`TM_KIND_ASCII` / `_ANSI` / `_PETSCII`), `ice`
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
| `TOOLS/TEXTMODE.BI/BM` | `TM_` grid model: on / off, cells, resize, insert / delete rows + cols, rects, blocks (`TM_block_make$`, flip / rotate with CP437 glyph maps `TM_glyph_maps_init`), palettes, SAUCE fields, `TM01` serialize |
| `TOOLS/TEXTMODE-EDIT.BI/BM` | glue: font atlas (`TM_atlas%`, 1 byte per pixel, 6 fonts kept), the grid image `TM_IMG(slot)` + partial redraw (`TM_changed`, `TM_draw_cells`), cursor, the bar's settings `TMS`, actions 2800-2829 (`TM_action`), start / re-edit (`TM_start%`, `TM_begin_edit`), canvas fit, keys (`TM_owns_key%`, `TM_keyboard%`, `TM_key`), colour keys, blocks / float / stamp (`TMSEL`, `TMFLT`), F-key sets, typing (`TM_type`: TDF face, PETSCII screen codes, `TM_put_char`), session undo |
| `TOOLS/TEXTMODE-IO.BI/BM` | files: `TM_import_file%` (ANSI importer `ANS_parse_raw%` → cells, SAUCE `TM_sauce_read`), `TM_export_file%` (`.ans` / `.asc` / `.bin` + `TM_sauce_build$`), PETSCII `.seq` in / out (`TM_import_seq%`, `TM_seq_stream$`), `.bas` (`TM_bas_stream$`) |
| `GUI/TEXTMODE-BAR.BI/BM` | the Text bar's controls `[TEXTMODE] [kind v] CANVAS FONT [IMPORT] [EXPORT] [ICE COLOR] [9PX] [EDIT SAUCE]`, its dropdown (`TMB.dd`), tooltips (39000+), QA dump lines (`TMB_dump$`) |
| `GUI/TEXTMODE-SAUCE.BI/BM` | the EDIT SAUCE dialog (`TM_sauce_dialog`, Settings-styled; reuses the Export Layers control helpers `EXPL_reg` / `EXPL_at%` / ...) |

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
  - A PETSCII layer: typed ASCII becomes screen codes (`TM_ascii_sc%`).
  - F-keys and the char map type the raw code (`TM_put_char`).

## Files in and out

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
- **EDIT SAUCE** (2814): TITLE 35, AUTHOR 20, GROUP 20, DATE 8 (TODAY), FONT 22, COMMENT1-5 (64);
  ICE, LETTER SPACING 8 / 9 PX, LEGACY ASPECT. Comment lines past the fifth are kept but not shown.
  OK writes the fields, rebuilds TFlags, and applies iCE / 9 px to the layer.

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
