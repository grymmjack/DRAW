# The EXPORT dialog and the machine formats

Branch `export-dialog`. From Rick's EXPORT dialog spec; his answers: beside the old rows first, then in their
place; Export Layers keeps its own dialog; presets are `.xep`; warn at export and be able to show the illegal
places so they can be fixed; Apple first, then C64. Manual: Ch. 27. QA: `export-dialog.sh`, `retro-formats.sh`,
`DEV/retro/unit.cpp`.

## Pieces

| Where | Prefix | What |
|-------|--------|------|
| `native/retro_fmt.h` | `rfm_` | The core, no DRAW in it: a table of formats, picture -> the machine's bytes (match, dither, the machine's rules), bytes -> picture, clash boxes, C64 / Apple disk images. Written from the published layouts |
| `TOOLS/RETRO-FMT` | `RFMT_` | Glue: formats by id / extension, `--export NAME.koa`, opening these files (the document gets the machine's system preset) |
| `GUI/EXPORT-DIALOG` | `EXPD_` | File > EXPORT... (3980, Alt+Shift+E): the format list of every tab, the form, preview, presets, EXPORT AGAIN, VERIFY, CLASH LAYER |

A format is one row: tab, system, name, extension, size, note, how it is written (`RFM` the core, `IMG`
`_SAVEIMAGE`, `DOC` the writer `--export` uses for that extension) and its options,
`KEY=KIND:DEFAULT:LABEL[:choices];` with kind PEN, LIST, CHECK or NUM. The form's FORMAT OPTIONS are made from that text,
so a new format is a row and its writer - no dialog code.

Everything goes through values (`KEY=VALUE` lines): the form's, a preset's, `--export-set`'s and EXPORT
AGAIN's are the same text. Keys: SYSTEM FORMAT SOURCE FRAMES LAYERS_AS MATCH DITHER DITHER_STRENGTH CLASH SIZE
PAD_COLOR NAME INTO VERIFY, and a format's own.

## Rules

- A file the machine can't show is never written silently: the core converts, the preview marks the cells that
  lost colors, the line beside EXPORT counts them. CLASH = STOP refuses while there are any. CLASH LAYER puts
  the marks on a layer of the document (SIZE = CROP: canvas pixel = machine pixel).
- DOC formats write the document as `--export` does: SOURCE, FRAMES and CONVERSION are off for them.
- VERIFY reads the written file back through the core (or `_LOADIMAGE`) and compares every pixel.
- Systems with no format yet are dimmed and say so.

## Menus

- File: EXPORT... and EXPORT AGAIN lead; the first-class formats (ANSI, SVG, PDF, RIPSCRIP, QB64) keep their own
  rows; EXPORT AS > stays until EXPORT has been lived with; the parts (layer, layers, slices, selection, brush)
  and the rest (sixel, EPS, kit) are two submenus.
- Layer: the kinds of layer are one submenu, NEW LAYER OF KIND >; what belongs to one kind (DRAW STRING, RIP) is
  that kind's submenu.

## Later

Atari ST, Spectrum, Amiga and the rest of the tracker; tape images and disk writing beyond .d64 / .dsk;
the emulator check; the loading video.
