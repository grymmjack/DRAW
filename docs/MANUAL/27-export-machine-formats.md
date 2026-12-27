# Chapter 27 — EXPORT and the Machine Formats

← [Chapter 26 — Shaders and Live Effects](26-shaders-live-effects.md) | [Manual contents](../MANUAL.md)

**File > EXPORT...** (`Alt+Shift+E`) has every kind of file DRAW writes in one dialog, with what your picture becomes beside what it was. For a machine such as the Apple ][ or the C=64 it converts the picture to what that machine can show, and tells you what it had to change.

## The dialog

- **COMMON**: PNG, GIF, JPEG, APNG, SVG, PDF and the rest.
- **SYSTEMS**: the machines of the NEW IMAGE dialog, with the same pictures. Pick one and its formats are listed. A dimmed machine has no formats yet.
- **QB**: a tile for each QuickBASIC SCREEN; BSAVE, PUT arrays, palettes, programs.
- **TEXT**: ANSI, XBIN, PETSCII, sixel, RIPscrip, teletext.
- **USER**: your presets.

A picture you made from a SYSTEMS preset remembers its machine, so EXPORT opens on it.

| Setting | What it does |
|---|---|
| **EXPORT** | The document, this layer or the selection. |
| **FRAMES** | With an animation: a file for every frame, the current one, some of them, or the whole sheet. |
| **LAYERS AS** | One picture, or a file for each layer that shows. |
| **MATCH** | How the nearest color is found. OKLAB goes by what the eye sees. |
| **DITHER**, **STRENGTH** | Mixes the machine's colors: ordered (BAYER) or spread (FLOYD-STEINBERG, ATKINSON). |
| **SIZE** | ONE TO ONE takes the picture from its top left corner, FIT scales all of it into the machine's screen. |
| **RESIZE TO FIT SYSTEM** | Lit from the start: a picture bigger than the machine's screen is made smaller until all of it fits, its shape kept. One that fits already stays pixel for pixel. The PC systems' BMP and GIF have it too. |
| **PAD** | The color around a smaller picture and under see-through pixels. |
| **CLASHES** | What to do where the picture breaks the machine's color rules. FIX uses the nearest legal colors. STOP writes nothing until you have fixed them. |
| **NAME** | `{name}` the document, `{frame}`, `{layer}`, `{system}`. |
| **INTO** | A file, or a disk image with the file on it: `.d64` for the C=64, `.dsk` (DOS 3.3) for the Apple ][. |
| **VERIFY** | Reads the file back and compares every pixel. |

The line at the bottom gives the size, how many places lose colors and how many colors were replaced. **MARKS** outlines those places in the preview, which shows before and after split, side by side, flickering or one at a time. The wheel zooms, a middle drag pans. **B**, **W** and **T** show it on black, white or the transparency checks.

**CLASH LAYER** closes the dialog and draws the marks on a layer named CLASHES over your picture, so you can go from one to the next and repaint. EXPORT leaves that layer out, and the button draws it afresh each time. Delete it when you are done.

**EXPORT AGAIN** (`Ctrl+Shift+E`) writes the same file with the same settings, without the dialog.

## Presets

SAVE keeps every setting under a name; IMPORT and EXPORT take and give a `.xep` file. From the command line:

```
DRAW picture.draw --export-preset "MY KOALA" --export out.koa
DRAW picture.png --export out.hgr --export-set DITHER=FS
DRAW picture.png --export disk.d64 --export-set FORMAT=C64-MC-PRG
```

`--export-set` takes any setting: `MATCH` `DITHER` `DITHER_STRENGTH` `SIZE` `PAD_COLOR` `CLASH` `SOURCE` `INTO` and the format's own. `FORMAT=` says which one when several share an extension.

## The formats

| Machine | Format | File | `FORMAT=` |
|---|---|---|---|
| APPLE ][ HIRES | Hi-res screen, 280 x 192 | `.hgr` | `A2-HGR` |
| APPLE ][ DOUBLE HIRES | 140 x 192 in 16 colors | `.dhgr` | `A2-DHGR` |
| | 560 x 192 black and white | `.dhgr` | `A2-DHGR-MONO` |
| APPLE ][ LORES | 40 x 48, and double lo-res 80 x 48 | `.lgr` `.dlgr` | `A2-LGR` `A2-DLGR` |
| APPLE IIGS | Super hi-res, 16 colors a line | `.shr` | `GS-SHR` |
| | 3200 colors | `.3200` | `GS-3200` |
| MAC CLASSIC | MacPaint, 576 x 720 | `.mac` | `MAC-PAINT` |
| C=64 MULTICOLOR | Koala Painter, and compressed | `.koa` `.gg` | `C64-KOALA` `C64-KOALA-GG` |
| | Advanced Art Studio, Amica Paint | `.ocp` `.ami` | `C64-OCP` `C64-AMICA` |
| | A program that shows it | `.prg` | `C64-MC-PRG` |
| C=64 HIRES | Art Studio, Doodle, plain bitmap | `.art` `.dd` `.hbm` | `C64-ART` `C64-DOODLE` `C64-HBM` |
| | A program that shows it | `.prg` | `C64-HI-PRG` |
| C=64 SPRITES | SpritePad, raw blocks | `.spd` `.spr` | `C64-SPD` `C64-SPR` |
| | For an assembler, BASIC DATA lines | `.asm` `.txt` | `C64-SPR-ASM` `C64-SPR-BAS` |

- **Hi-res color on the Apple ][** comes from neighboring dots: seven at a time share either purple and green or blue and orange. DRAW tries the dots of each line together and keeps the closest line.
- **C=64 multicolor** is 160 wide pixels across. A 4 x 8 cell has the background and three colors of its own; a hires cell has two.
- **Sprites**: the picture is cut into boxes of 24 x 21, row by row. MODE AUTO makes them multicolor when they have more than one color. SHARED COLOR 1 and 2 are the two every sprite uses.
- **An Apple disk** starts by itself when it holds a hi-res or lo-res picture and LOADER is on.
- **A disk for the C=64**: `LOAD"*",8` and, for the programs, `RUN`.

DRAW opens these files as well: File > OPEN, the Browser (with thumbnails) and drag and drop. The document is then one of that machine, and exports back.
Sprite files, disk images and the double hi-res monochrome files are written only.
