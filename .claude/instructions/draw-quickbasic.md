# QuickBASIC formats (`TOOLS/QB-GFX`, `TOOLS/QB-GFX-IO`)

Plan and stages: `PLANS/QB-HERITAGE.md`. Actions 3400-3419, File > QUICKBASIC.

- **`TOOLS/QB-GFX` (`QBG_`) is pure**: bytes <-> index strings (a byte a pixel), no DRAW in
  it. `QA/unit/qb-gfx-unit.bas` checks it headless against QB64-PE's own GET and PAINT.
- **`TOOLS/QB-GFX-IO` (`QBGX_`) is the document side**: read, lay out, take pixels, write
  files, generate BASIC.

## In

`QBGX_file_kind%` looks at the bytes, not the name: any BSAVE file opens through
`DRW_load`, a drop, `--export`'s input. The Browser shows `.bsv` / `.put` only.

| Kind | Segment | Becomes |
|---|---|---|
| S13 | &HA000 | SCREEN 13; a palette after the 64,000 bytes, else NAME.pal / .apf |
| PLANE | &HA000, a plane's length | with its three siblings (`QBGX_sibling$`: .blu .grn .red .int, or 0-3 / 1-4 in the name or extension) a 16-colour picture; alone SCREEN 11 or one plane |
| CGA | &HB800, 16,000+ | SCREEN 1 or 2 (`QBG_cga_mode%`: SCREEN 1 art has more coloured pairs) |
| TEXT | &HB800 | a TEXTMODE layer (`ANS_parse_raw%` -> `QBGX_parse_text%`) |
| ARRAY | anything else | GET arrays (`QBG_get_walk%`): packed, at a fixed distance, or one |

Lone plane or 25 rows of SCREEN 13: `QBG_row_noise&` (the true row length repeats best).
Arrays: `QBGX_SP()` holds the sprites; masks come from NAMEm.EXT, a DATA label ending in
Msk / Mask, or sprites stored in turn with their masks (`QBGX_fold_masks%`). One size = a
frame sheet (`ANIM_set_layout%`), else rows. A `.bas` (never `.draw.bas`) opens by its DATA.

### Library files (stage 5, `PLANS/QB-ARCHIVE.md` has the formats)

| What | Pure (`QBG_`) | Glue (`QBGX_`) |
|---|---|---|
| PIXELplus .DES design | `QBG_design_items%`, `QBG_design$` (replays PUT's actions) | `QBGX_design_read%`, images from `QBGX_near$` (IMAGES\NAME.PUT) |
| PIXELplus gradient style | `QBG_is_gradient%` | in `QBGX_read%` |
| PIXELplus PP256*.DAT (0 for &HFD) | - | `QBGX_raw$` (every BSAVE read goes through it) |
| DirectQB .FNT / .CUR / datafile | `QBG_dqb_font_ok%`, `_glyph$`, `_cursor$`, `_count%`, `_unpack$` | `QBGX_lib_kind%` 1-3, `QBGX_lib_read%` |
| QuickScreen .SCR / .PSL | `QBG_qs_screen$`, `_lib%`, `_name$`, `_page$` | `QBG_kind%` calls them TEXT; `QBGX_parse_text%` (screen `QBGX_QS_PICK`), `QBGX_qs_rest` (a layer each) |
| Graphics QuickScreen .GSL | `QBG_gsl_count%`, `_name$`, `_file$` | `QBGX_lib_kind%` 4, `QBGX_add_picture%` (PCX via `_LOADIMAGE` 32-bit, palette merged exactly) |
| Future.Library .FNT, headerless 256 x h .FNT | `QBG_fl_font_h%`, `QBG_raw_font_h%`, `QBG_bit_glyph$` (byte a row, any stride) | `QBGX_lib_kind%` 5 / 6, `QBGX_add_font f, at, h` |
| VBDOS form (text .FRM) | `TOOLS/QB-FORM` (`QBF_`): `QBF_is_form%`, `QBF_read%` (controls into `QBF_KIND` / `_NAME` / `_PROPS` / `_UP`), `QBF_page$` (draws them) | `QBGX_is_form%` -> `QBGX_file_kind%` = TEXT; `ANS_parse_raw%` -> `QBGX_parse_form%` -> `QBGX_parse_page` |

`QBGX_file_kind%` answers `QBG_K_LIB` for the library files that are no BSAVE file; they go
through `QBGX_read%` -> `QBGX_lib_read%` -> `QBGX_SP()` + `QBGX_lay_out` like GET arrays.
Don't use `_LOADIMAGE(..., 256)` for exact colours: it maps to QB64-PE's default palette
("adaptive" only samples the picture).

## Out

| Call | Writes |
|---|---|
| `QBGX_export_bsave%` | .bsv (planar: .blu .grn .red .int), .pal when it is not the mode's own, `LOADER=1` NAME-load.bas; a TEXTMODE layer = a page |
| `QBGX_export_get%` | .put (+ NAMEm.put, .pal, loader) or a .bas with DATA |
| `QBGX_export_palette%` / `QBGX_export_tile%` | .pal / .bas; a PAINT tile program |
| `QBUI_export%(s, fn)` (`TOOLS/QB-UI`, action 3405) | .ui.bas: the TEXTMODE layers on s's grid as a program - the lowest the screen, each one above a window |

`QBGX_OPTS` = "KEY=VALUE" + CHR$(0) each: SCREEN, LOADER, MASK, TRIM, FLAT, DEMO, READ. The
EXPORT dialog to come is meant to fill the same string. CLI: `--export` by extension
(.bsv .put .put.bas .pal .pal.bas .tile.bas .ui.bas) + `--export-set`.

### EXPORT SCREEN + WINDOWS (`TOOLS/QB-UI`, stage 4)

- The program is QuickBASIC 4.5 syntax (DECLAREs, DEFINT, no `_` keywords but `_BLINK OFF`,
  written only when a bright BG is used). Screen and windows in DATA, 40 cells a string
  (lines < 255). A window cell: `ccaa`, `....` nothing, `~~aa` shadow, `cc~f` clear BG.
- Its runtime lives as text in `QBUI_runtime_main` / `QBUI_runtime_subs` (`QBUI_L`: a
  backtick is a quote). `WinStep` must stay the same sums as `TMFX_frame$`
  (TOOLS/TEXTMODE-FX): `qb-ui-program.sh` compiles it, runs it offscreen with its main
  part replaced by a SCREEN() dump, and compares EXPLODE steps 3 and 5 with DRAW's own
  TRANSITION TO FRAMES cells. Change one, change both.
- A window's FX: `--export-set FX= DIR= STEPS= DELAY=`, or a style word in the layer's
  name (`QBUI_name_fx%`). Fade dims through `TMFX_DK` (in DATA), not the palette.

## Gotchas

- `QBG_*` functions return through globals (`QBG_W`, `QBG_NREC`, `QBG_LEN`). Never read one
  in the expression that calls the function: C++ picks the order. Cost two false failures.
- SCREEN 1's colours are 0 black, 1 cyan, 2 magenta, 3 white; DRAW's CGA1-HIGH palette lists
  magenta before cyan. So the fixed-colour modes map by colour, never by index.
- In the 16-colour modes colour i goes through DAC register 16-23 (SCREEN 7 / 8, from 8 up)
  or 20 and 56-63 (SCREEN 9 / 12): `QBGX_pal_code$`.
- PAINT tiles are 8 pixels wide, 4 in SCREEN 1 and **1 in SCREEN 13** (bands only).
- A failed open sets `QBGX_OPEN_FAILED`: a batch run stops instead of exporting a blank page.
- Tests: `qb-bsave.sh`, `qb-get-put.sh`, `qb-palette-tile.sh` (each with a decoder of its own),
  `qb-ui-program.sh`; library files `qb-pixelplus.sh`, `qb-directqb.sh`, `qb-quickscreen.sh`,
  `qb-bitmap-fonts.sh`, `qb-vbdos-form.sh` (also: `--export` of a file DRAW cannot read exits 1 -
  `DRW_load_from_png` sets `QBGX_OPEN_FAILED` and shows no Load Error dialog in a batch run)
  (their files made by the test, from the formats in `PLANS/QB-ARCHIVE.md`).
- `STRING$(n, s$)` repeats only the first character of s$ - a page of char + attribute
  pairs is `SPACE$` and a loop.
