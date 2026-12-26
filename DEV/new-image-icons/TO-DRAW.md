# Everything still to draw

The one list: buttons, icons, cursor marks and pictures. New ones are added here; a finished one
moves to **Done** at the end. Transparent background for all of them. Nothing waits for a
picture: until it exists DRAW shows a word, a name or what it shows today.

| Group | How many | Size |
|---|---|---|
| NEW IMAGE > SYSTEMS (and EXPORT) | 23 | up to 32 x 32 |
| Reselect (optional) | 1 | 16 x 16 |

## Reselect (2026-12-24, optional)

`ASSETS/THEMES/DEFAULT/IMAGES/COMMANDS/reselect.png`, 16 x 16: Select > RESELECT as a button on the
bars (a text tile until then). Idea: `deselect.png` with an arrow that comes back.

## RIP workspace: RIP SELECT

Done 2026-12-24 (`IMAGES/TOOLBOX/rip-select.png`, DEFAULT and DARK).

## 3D buttons

Done 2026-12-24 (`IMAGES/TOOLBOX`, DEFAULT and DARK).

## NEW IMAGE > SYSTEMS (and EXPORT)

2026-12-23. From the EXPORT dialog spec and the retro format tracker (Systems, Future and
Text modes tabs), compared with the pictures in the folder below.

**Where:** `ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/<name>.png`
**Size:** up to 32 x 32, transparent background. Smaller is fine, DRAW centres it.
**Themes:** one set is enough. DARK uses the DEFAULT pictures unless it has its own.
**Name:** exactly as in the File column; the preset finds it by that name.

**Proposals (2026-12-25, not used by DRAW yet):** `systems-proposals/`, made by Claude in ANSI32 at Rick's request
(`make.py` writes the PNGs; the PSD has one layer a picture). An approved one is copied to the folder above.

Draw them in any order. A tile with no picture shows its name, so nothing waits for one.

### First: this round (Apple and C64)

| File | Machine | Screens it gets | What to draw |
|---|---|---|---|
| `Unicode.png` | Unicode text (new, 2026-12-24) | 80x25 cells, 256 colors | Yours: a modern terminal, say |
| `C=128.png` | Commodore 128 | 640x200, 16 colors (80-column VDC) | Flat beige wedge, keypad on the right |

### New machines

| File | Machine | Screens it gets | What to draw |
|---|---|---|---|
| `Atari TT.png` | Atari TT030 | 320x480, 256 colors; 640x480, 16; 1280x960 mono | Desktop box, separate keyboard |
| `Atari Falcon.png` | Atari Falcon030 | 640x480, 256 colors; 320x200, 65,536 | ST-shaped, darker keys |
| `Amstrad Plus.png` | Amstrad CPC Plus | CPC screens, 4,096-color palette, sprites | Pale CPC, disk drive on the right |
| `SEGA Master System.png` | Sega Master System | 256x192 tiles, 64-color palette | Black console, red lines |
| `ColecoVision.png` | ColecoVision | 256x192, 16 colors, 2 per 8x1 line | Black box, controllers with number pads |
| `PC-98.png` | NEC PC-98 | 640x400, 16 of 4,096 colors | Beige desktop PC, two floppy drives |
| `X68000.png` | Sharp X68000 | 512x512, 65,536 colors | Two slim dark towers side by side |
| `SAM Coupe.png` | SAM Coupe | 256x192, 16 of 128 colors; 512x192, 4 | White slab, blue feet |
| `Oric.png` | Oric-1 / Atmos | 240x200, 8 colors, one pair per 6x1 cell | Atmos: black with red |
| `Archimedes.png` | Acorn Archimedes | 320x256, 256 colors | Beige, red function keys |
| `Thomson.png` | Thomson MO5 / TO7 | 320x200, 16 colors, 2 per 8x1 cell | Small dark machine, light pen |
| `Timex 2048.png` | Timex Computer 2048 | 256x192, 2 colors per 8x1 cell | Silver-grey Spectrum relative |
| `Minitel.png` | Minitel terminal | 40x25 text, 8 levels | Beige terminal, fold-down keyboard |
| `ZX81.png` | Sinclair ZX81 | 64x48 blocks, black and white | Tiny black wedge, flat keys |
| `TRS-80.png` | TRS-80 Model I | 128x48 blocks, black and white | Silver and black, screen above |

`ZX81` and `TRS-80` are not in the EXPORT spec's list; the tracker's Text modes tab has them.

### Game engines (your own motif, no company logos)

| File | Engine | Screens it gets | Idea |
|---|---|---|---|
| `AGI.png` | Sierra AGI | 160x168 double-wide, 16 colors | Text prompt under a tiny castle |
| `SCI.png` | Sierra SCI0 | 320x190, 16 colors dithered | A dithered sunset, or a window with a sword |
| `SCUMM.png` | LucasArts SCUMM | 320x200, 256 colors | A panel of verbs |

### Text and terminal (one terminal-window motif, three variations)

| File | For | Idea |
|---|---|---|
| `Unicode.png` | UNICODE GLYPHS | Window with block pieces |
| `Sixel.png` | SIXEL | Window with a small picture, six rows a band |
| `UTF-8 ANSI.png` | UTF-8 ANSI | Window with colored blocks |

### Optional

`RIPscrip.png`: RIPSCRIP borrows the `IBM PC-AT` picture today.

### No new picture needed

These reuse one you have already drawn: C=64 FLI / IFLI / NUFLI / SPRITES, Apple ][e DOUBLE HI-RES
and MouseText, Atari ST SPECTRUM 512, Amiga EHB / HAM6 / AGA / HAM8 / ASCII, BBC MODE 0-5, Amstrad
MODE 1 / 2, ZX ULAPLUS / MULTICOLOR / GIGASCREEN, MSX2 / MSX2+, Atari 800 GR.8 / 9 / 15 and ATASCII,
Prestel and BBC Mode 7 (Teletext).

## Done

- `Apple IIGS.png` (2026-12-23)
- The nine snapping buttons (2026-12-25)
- Layer kinds: all of `IMAGES/LAYERS/layer-type-*.png` (2026-12-24)
- Layer marks: `layer-icon-fx.png`, `layer-icon-same.png`, `layer-icon-reference.png`, `layer-blend-passthrough.png` (2026-12-25)
- Cursor marks: `cursor-on-stroke.png`, `cursor-on-fill.png` (2026-12-25)
- INSPECTOR button: `STATUS/inspector.png`, `STATUS/inspector-small.png` (2026-12-25)
