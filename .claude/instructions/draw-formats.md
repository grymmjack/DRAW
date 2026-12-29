# The EXPORT window, machine formats, Netpbm, thumbnails, pixel shape

`.draw` itself: `draw-fileformat.md`. QuickBASIC files: `draw-quickbasic.md`. EXPORT LAYERS: `draw-export-layers.md`.

## EXPORT window (`GUI/EXPORT-DIALOG` `EXPD_`, 3980-3989, `Alt+Shift+E`; manual Ch. 27, `PLANS/EXPORT-DIALOG.md`)

- **A new format goes in `EXPD_formats`.** The tiles are the NEW IMAGE `.nip` files; `SYSTEM=` picks the machine.
- Presets `<data>/EXPORT-PRESETS/*.xep`, `--export-preset`.
- RESIZE TO FIT SYSTEM (`SHRINK`: on in the window, off on the command line): `EXPD_shrink` / `rfm_source`.
- The CLASHES layer. Dump `.export`. QA `export-dialog.sh`, `export-resize-fit.sh`.

## Machine formats (glue `TOOLS/RETRO-FMT` `RFMT_`: open + `--export`)

| Native part | What |
|---|---|
| `native/retro_fmt.h` (`rfm_`) | Apple ][ / IIGS / Mac / C=64: convert, write, read, clashes, `.d64` / `.dsk` |
| `native/retro_sys.h` (`rfx_`) | the engine and table of every other machine |
| `native/retro_tiles.h` (`rft_`) | consoles |
| `native/retro_micros.h` (`rfu_`) | more home computers |

**A new machine format = a row in `RFX_F` / `RFU_FMTS` / `RFT_FMTS`, a writer, a reader, a unit case**
(`DEV/retro/unit.cpp`).

- Files beside the main one = `rfm.more` (`RFMT_in_the_way$` guards a stranger's).
- `RFMT_knows%` = an extension DRAW may open; `RFMT_FILTER` for file dialogs.
- Which were seen in an emulator: the list in the plan.
- QA `retro-formats.sh`, `retro-systems.sh`.

## Any picture file (`TOOLS/NETPBM` `NPM_`, `native/netpbm.h` `npm_`)

- `SXL_load&` opens any picture file (machine format, Netpbm, sixel, else `_LOADIMAGE`); `NPM_save f, img` is
  `_SAVEIMAGE` that knows these too. **Use the two for a file the user picked.**
- Options `PLAIN` / `UNDER` / `BW` / `BW_LEVEL` in `QBGX_OPTS`; the EXPORT window goes through `EXPD_netpbm&`.
- Unit `DEV/netpbm/unit.cpp`, QA `netpbm.sh`.

**Thumbnails** (`OUTPUT/THUMBS`): a format DRAW opens must be in `THM_reads%` + `THM_picture&` (machine formats are by
`RFMT_knows%`). QA `file-thumbnails-machines.sh`.

## Pixel shape (`CORE/PIXEL-SHAPE`)

How wide : tall a pixel is on the machine's screen: `PXS_W` : `PXS_H`, 1:1 = square. It comes from a preset's
`PIXEL_SHAPE=`, NEW IMAGE's PX SHAPE or a machine format's `RFMT_shape`, and is kept in the `drSy` chunk. EXPORT
stretches by `PXS_size%` (`SHAPE`, `SQUARE`; `RFMT_shape_fix%`, `EXPD_shape%`).

**A new SYSTEMS preset needs its `PIXEL_SHAPE=`** (measure it in the emulator).

Dump `PXS`, `.newimg` `NEWIMGA`. QA `pixel-shape.sh`, unit `QA/unit/pixel-shape-unit.bas`. The view that shows it:
"True pixel shape" in `draw-rendering.md`.
