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

## Out

| Call | Writes |
|---|---|
| `QBGX_export_bsave%` | .bsv (planar: .blu .grn .red .int), .pal when it is not the mode's own, `LOADER=1` NAME-load.bas; a TEXTMODE layer = a page |
| `QBGX_export_get%` | .put (+ NAMEm.put, .pal, loader) or a .bas with DATA |
| `QBGX_export_palette%` / `QBGX_export_tile%` | .pal / .bas; a PAINT tile program |

`QBGX_OPTS` = "KEY=VALUE" + CHR$(0) each: SCREEN, LOADER, MASK, TRIM, FLAT, DEMO, READ. The
EXPORT dialog to come is meant to fill the same string. CLI: `--export` by extension
(.bsv .put .put.bas .pal .pal.bas .tile.bas) + `--export-set`.

## Gotchas

- `QBG_*` functions return through globals (`QBG_W`, `QBG_NREC`, `QBG_LEN`). Never read one
  in the expression that calls the function: C++ picks the order. Cost two false failures.
- SCREEN 1's colours are 0 black, 1 cyan, 2 magenta, 3 white; DRAW's CGA1-HIGH palette lists
  magenta before cyan. So the fixed-colour modes map by colour, never by index.
- In the 16-colour modes colour i goes through DAC register 16-23 (SCREEN 7 / 8, from 8 up)
  or 20 and 56-63 (SCREEN 9 / 12): `QBGX_pal_code$`.
- PAINT tiles are 8 pixels wide, 4 in SCREEN 1 and **1 in SCREEN 13** (bands only).
- A failed open sets `QBGX_OPEN_FAILED`: a batch run stops instead of exporting a blank page.
- Tests: `qb-bsave.sh`, `qb-get-put.sh`, `qb-palette-tile.sh` (each with a decoder of its own).
