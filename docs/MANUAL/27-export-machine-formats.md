# Chapter 27 — EXPORT and the Machine Formats

<!-- films: playlist 10 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLAn40ETx9rKA" title="DRAW in detail 10: Files and old computers"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 10: Files and old computers](https://www.youtube.com/playlist?list=PLAn40ETx9rKA)
<!-- /films -->

← [Chapter 26 — Shaders and Live Effects](26-shaders-live-effects.md) | [Manual contents](../MANUAL.md)

**File > EXPORT...** (`Alt+Shift+E`) has every kind of file DRAW writes in one dialog, with what your picture becomes beside what it was. For a machine such as the Apple ][ or the C=64 it converts the picture to what that machine can show, and tells you what it had to change.

## The dialog

<!-- films: 23 10.02 -->
<a href="https://youtu.be/B_hKhmEXyrU" title="EXPORT, one window for all"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[EXPORT, one window for all](https://youtu.be/B_hKhmEXyrU) · <a href="https://youtu.be/Im2pvKHRoKg" title="Every layer its own file"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Every layer its own file](https://youtu.be/Im2pvKHRoKg)
<!-- /films -->

- **COMMON**: PNG, GIF, JPEG, APNG, PPM and its family, SVG, PDF and the rest.
- **SYSTEMS**: the machines of the NEW IMAGE dialog, with the same pictures. Pick one and its formats are listed. Every machine has at least one.
- **QB**: a tile for each QuickBASIC SCREEN; BSAVE, PUT arrays, palettes, programs.
- **TEXT**: ANSI, XBIN, PETSCII, VT-52, ATASCII, sixel, RIPscrip, teletext.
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
| **CORRECT PIXEL SHAPE** | Lit from the start. On many machines a pixel is not square: on a C=128 it is about twice as tall as wide, so a normal picture came out thin. This stretches the picture first, so it looks there as it does in DRAW. A picture of exactly the screen's size (or 2, 3 ... times that) was drawn for it and is not touched; one that fits already is only ever made a whole number of times wider or taller, so its pixels stay crisp. On the command line: `--export-set SHAPE=1`. |
| **MAKE ITS PIXELS SQUARE** | Only for the COMMON formats, when your document is for a machine whose pixels are not square: a PNG that looks on any screen as the picture does on the machine. |
| **PAD** | The color around a smaller picture and under see-through pixels. |
| **CLASHES** | What to do where the picture breaks the machine's color rules. FIX uses the nearest legal colors. STOP writes nothing until you have fixed them. |
| **NAME** | `{name}` the document, `{frame}`, `{layer}`, `{system}`. |
| **INTO** | A file, or a disk image with the file on it: `.d64` for the C=64, `.dsk` (DOS 3.3) for the Apple ][, `.dsk` for the Amstrad CPC, `.ssd` for the BBC Micro. |
| **VERIFY** | Reads the file back and compares every pixel. |

The line at the bottom gives the size, how many places lose colors and how many colors were replaced. **MARKS** outlines those places in the preview, which shows before and after split, side by side, flickering or one at a time. For **JPEG** and **GIF** the after side is the file itself, written and read back, with its size in bytes. The wheel zooms, a middle drag pans. **B**, **W** and **T** show it on black, white or the transparency checks.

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

<!-- films: 10.07 -->
<a href="https://youtu.be/mGkUku4Swwk" title="Art for old computers"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Art for old computers](https://youtu.be/mGkUku4Swwk)
<!-- /films -->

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
| ATARI ST | DEGAS, low / medium / high, and packed | `.pi1` `.pi2` `.pi3` `.pc1` `.pc2` `.pc3` | `ST-PI1` ... `ST-PC3` |
| | NEOchrome | `.neo` | `ST-NEO` |
| ATARI TT, FALCON | 256 colors | `.pi4` `.pi7` | `TT-PI4` `FALCON-PI7` |
| ATARI 400 | Micro Painter, Koala | `.mic` `.pic` | `A8-MIC` `A8-KOALA` |
| | A program that shows it | `.xex` | `A8-MIC-XEX` |
| ATARI 800 | Graphics 8, and a program | `.gr8` `.xex` | `A8-GR8` `A8-GR8-XEX` |
| ATARI 2600 | A cartridge that shows it | `.a26` | `A26-ROM` |
| ZX SPECTRUM | SCREEN$, and a tape that shows it | `.scr` `.tap` | `ZX-SCR` `ZX-TAP` |
| TIMEX 2048 | Hi-color screen | `.scr` | `TX-SCR` |
| ZX81 | A program that shows it | `.p` | `ZX81-P` |
| SAM COUPE | SCREEN$, mode 4 | `.ss4` | `SAM-SS4` |
| AMSTRAD CPC | Screen in mode 0, 1 or 2 (`.pal` beside it) | `.scr` | `CPC0` `CPC1` `CPC2` |
| AMSTRAD PLUS | The same with 4096 colors | `.scr` | `CPC+0` `CPC+1` |
| MSX | SCREEN 2, and a cartridge | `.sc2` `.rom` | `MSX-SC2` `MSX-ROM` |
| COLECOVISION | A cartridge; tables; assembler | `.col` `.pc` `.asm` | `COL-ROM` `COL-RAW` `COL-ASM` |
| BBC MICRO | Screen in mode 2, 1 or 0 (`.pal` beside 1 and 0) | `.bb2` `.bb1` `.bb0` | `BBC-M2` `BBC-M1` `BBC-M0` |
| ACORN ARCHIMEDES | Sprite file | `.ff9` | `ARC-SPR` |
| ORIC ATMOS | Hires tape, plain screen | `.tap` `.hir` | `ORIC-TAP` `ORIC-HIR` |
| THOMSON MO5 | MAP | `.map` | `THO-MAP` |
| TRS-80 MODEL I | A program that shows it | `.cmd` | `TRS-CMD` |
| VIC-20 | A program that shows it (8K more memory) | `.prg` | `VIC-PRG` |
| C=128 80 COLUMNS | A program for the 80 column screen | `.prg` | `C128-PRG` |
| MINITEL | A videotex page | `.vdt` | `MIN-VDT` |
| COMMANDER X16 | A program that shows it (16 colors), the same with a `.bmx` beside it (256); BMX: 320 x 240 in 256 colors, 640 x 400 in 16, 640 x 480 in 4 | `.prg` `.bmx` | `X16-PRG` `X16-PRG256` `X16-BMX` `X16-BMX4` `X16-BMX2` |
| GAME BOY | A ROM; tiles (`.tilemap` beside); assembler | `.gb` `.2bpp` `.asm` | `GB-ROM` `GB-TILES` `GB-ASM` |
| NES | A ROM; tiles (`.nam` `.pal` beside); assembler | `.nes` `.chr` `.asm` | `NES-ROM` `NES-CHR` `NES-ASM` |
| SNES | A ROM; tiles (`.map` `.pal` beside); assembler | `.sfc` `.4bpp` `.asm` | `SNES-ROM` `SNES-4BPP` `SNES-ASM` |
| MASTER SYSTEM | A ROM; assembler | `.sms` `.asm` | `SMS-ROM` `SMS-ASM` |
| GENESIS | A ROM; assembler | `.gen` `.asm` | `MD-ROM` `MD-ASM` |
| PICO-8, TIC-80 | A cartridge that shows it | `.p8` `.tic` | `P8-CART` `TIC-CART` |
| PC-98, X68000 | MAG | `.mag` | `PC98-MAG` `X68-MAG` |
| SIERRA AGI, SCI | Picture resource | `.agp` `.p56` | `AGI-PIC` `SCI-PIC` |
| LUCASARTS SCUMM | What the rooms were painted in: LBM, BBM, BMP, GIF | `.lbm` ... | |

- **Hi-res color on the Apple ][** comes from neighboring dots: seven at a time share either purple and green or blue and orange. DRAW tries the dots of each line together and keeps the closest line.
- **C=64 multicolor** is 160 wide pixels across. A 4 x 8 cell has the background and three colors of its own; a hires cell has two.
- **Sprites**: the picture is cut into boxes of 24 x 21, row by row. MODE AUTO makes them multicolor when they have more than one color. SHARED COLOR 1 and 2 are the two every sprite uses.
- **An Apple disk** starts by itself when it holds a hi-res or lo-res picture and LOADER is on.
- **Programs, cartridges and ROMs** show the picture by themselves: open one in an emulator, or put it on the real machine.
- **Files beside it**: some formats keep their colors or their map in a file of their own with the same name. Keep them together; DRAW reads them when it opens the picture. It asks before it writes over one that was there already.
- **Tiles** (Game Boy, NES, SNES, Master System, Genesis): each different tile is kept once. A picture with more tiles than the machine has room for gets the nearest ones merged, and the line at the bottom says so. Plain areas and patterns that repeat cost little; dither costs a lot.
- **Two colors in a cell** (Spectrum, MSX, ColecoVision, Oric, Thomson): paint with that in mind, or let CLASHES show where it matters.
- **DEGAS colors**: the ST has 512 colors; STE gives 4096.
- **A disk for the Amstrad or the BBC** has a program on it that shows the picture. BBC: SHIFT + BREAK.
- **A disk for the C=64**: `LOAD"*",8` and, for the programs, `RUN`.

DRAW opens these files as well: File > OPEN, the Browser and drag and drop. The Browser and the OPEN window show each as a small picture, and bigger in the preview. What DRAW cannot open (disk images, listings, the `.pal` beside a picture) has an icon. The document is then one of that machine, and exports back.
**To see them all at work:** `SAMPLES/SYSTEMS/` has one picture in every machine's format, and its [README](../../SAMPLES/SYSTEMS/README.md) says how to show each in an emulator.

Sprite files, disk images, assembler text and the double hi-res monochrome files are written only. A cartridge, ROM or program opens when DRAW made it; it does not take pictures out of games.
The ending decides: a `.pic`, `.map`, `.scr` or `.prg` that is not a picture DRAW knows is left alone.

---

➡️ Next: [Chapter 28 — Animation](28-animation.md)
