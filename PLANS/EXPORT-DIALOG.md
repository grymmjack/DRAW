# The EXPORT dialog and the machine formats

Branch `export-dialog`. From Rick's EXPORT dialog spec; his answers: beside the old rows first, then in their
place; Export Layers keeps its own dialog; presets are `.xep`; warn at export and be able to show the illegal
places so they can be fixed; Apple first, then C64. Manual: Ch. 27. QA: `export-dialog.sh`, `retro-formats.sh`,
`DEV/retro/unit.cpp`.

## Pieces

| Where | Prefix | What |
|-------|--------|------|
| `native/retro_fmt.h` | `rfm_` | The core, no DRAW in it: a table of formats, picture -> the machine's bytes (match, dither, the machine's rules), bytes -> picture, clash boxes, C64 / Apple disk images. Written from the published layouts |
| `native/retro_sys.h` | `rfx_` | Included by it: the shared engine (chosen palettes, two colors a cell), the table of the newer formats, Atari ST, Sinclair, MSX, Coleco |
| `native/retro_tiles.h` | `rft_` | Consoles: palettes for cells, each tile once, merging to a maximum; Game Boy, NES, SNES, Master System, Genesis ROMs + tiles + `.asm` |
| `native/retro_micros.h` | `rfu_` | The rest: Atari 8-bit / TT / Falcon / 2600, SAM, CPC, BBC, Archimedes, Oric, Thomson, TRS-80, VIC-20, C=128, Minitel, X16, PICO-8, TIC-80, MAG, AGI, SCI |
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
- No system is without a format (2026-12-27); one that had none would be dimmed and say so.
- A file beside the main one (`.pal`, `.nam`, `.map` ...) is `rfm.more`; `RFMT_in_the_way$` finds one that is
  somebody else's: the dialog asks, `--export` refuses.

## Menus

- File: EXPORT... and EXPORT AGAIN lead; the first-class formats (ANSI, SVG, PDF, RIPSCRIP, QB64) keep their own
  rows; EXPORT AS > stays until EXPORT has been lived with; the parts (layer, layers, slices, selection, brush)
  and the rest (sixel, EPS, kit) are two submenus.
- Layer: the kinds of layer are one submenu, NEW LAYER OF KIND >; what belongs to one kind (DRAW STRING, RIP) is
  that kind's submenu.

## Checked in emulators (2026-12-27, [Linux], `DEV/retro/emu-shot.sh`)

Shown right: Spectrum tape, ZX81, MSX `.sc2` + cartridge, ColecoVision, Game Boy, NES, SNES, Master System,
Genesis, 2600, PICO-8, TIC-80, CPC modes 0 + 1, Plus mode 0, BBC mode 1, Atari 8-bit programs, VIC-20, X16, C=128
(with 64K video memory). Read by another program (netpbm): ST `.pi1` `.pi3` `.neo`.
2026-12-28, with retro-lab: the raw files loaded by the machine and compared with its screen (`retro-loadvideo`):
C=64 `.koa` `.ocp` `.art` `.dd` `.hbm`, Apple `.hgr` `.dhgr`, IIGS `.shr`, Spectrum + MSX, CPC modes 0 - 2, BBC modes
0 - 2, ST `.pi1` `.pc1` `.neo`, Atari `.gr8` `.mic`. Starting by itself: the C=64 disk, CPC disks (all by name), BBC
disks, TIC-80, PICO-8. The Apple disks have no DOS on them: they show the picture once DOS 3.3 is booted.

Readers checked with files other programs made (retro-lab's samples, 540 read): every C=64 one, Apple + IIGS (packed
SHR too), MacPaint, all DEGAS + NEOchrome, TT, Falcon, Atari `.gr8` `.mic` `.pic`, BBC, CPC (packed too), MSX, Timex,
ULAplus, SAM, Oric, MAG. Not read: APF, `.3201`, 8 of 35 Atari `.pic`, a 240-line `.mic`, `.spd`, Amiga `.acbm`.

Written but not seen on a machine yet: SAM, Oric, Thomson, TRS-80, Minitel, TT, Falcon, Archimedes, MAG, AGI, SCI,
Atari Koala, Timex, `.3200`, MacPaint, `.ami` `.gg`, ST `.pi2` `.pc2` `.pc3`, `.lgr` `.dlgr`, the tile files.

`SAMPLES/SYSTEMS/` has one picture in every format, its README the command that shows it.

## Later

C=64 tapes; sprites for the consoles; the loading video.
