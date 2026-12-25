# Everything still to draw

The one list: buttons, icons, cursor marks and pictures. New ones are added here; a finished one
moves to **Done** at the end. Transparent background for all of them. Nothing waits for a
picture: until it exists DRAW shows a word, a name or what it shows today.

| Group | How many | Size |
|---|---|---|
| Snapping bar and cursor marks | 8 | 16 x 16, 7 x 7 |
| Layers panel: types and marks | 16 | 8 x 9 |
| NEW IMAGE > SYSTEMS (and EXPORT) | 23 | up to 32 x 32 |

## Snapping bar and cursor marks (2026-12-24)

**Buttons:** `ASSETS/THEMES/DEFAULT/IMAGES/EDITBAR/<name>.png`, 16 x 16 like the rest of the bar.
Until one exists its button shows a short word.

| File | Button |
|---|---|
| `eb-snap.png` | All snapping on or off |
| `eb-snap-grid.png` | Snap to grid |
| `eb-snap-guides.png` | Snap to guides |
| `eb-snap-slices.png` | Snap to slices |
| `eb-snap-objects.png` | Snap to objects |
| `eb-snap-pixels.png` | Snap to pixels |

`eb-snap-grid.png` can wait: `COMMANDS/toggle-snap-to-grid.png` is 16 x 16 and does the same job.
Angle snap, character grid and smart guides have icons already.

**Cursor marks:** `ASSETS/THEMES/DEFAULT/IMAGES/<name>.png`, about 7 x 7. They sit beside the cursor
of the Fill, Gradient and Transparency tools.

| File | Mark | What to draw |
|---|---|---|
| `cursor-on-stroke.png` | The stroke is under the pointer | A short slanted line |
| `cursor-on-fill.png` | The fill is under the pointer | A small box |

## Layers panel: types and marks (2026-12-24)

**Where:** `ASSETS/THEMES/DEFAULT/IMAGES/LAYERS/<name>.png`. A DARK version is optional.
**Size:** 8 x 9, like `layer-code-refresh.png`. Up to 9 x 9 fits.
**Must read on:** the dark grey row and the blue selected row.

DRAW picks each one up at its next start, as soon as the file exists (`GUI/LAYER-MARKS.BM`). How they look today
and where they sit: `DEV/layer-icons/layer-types-labelled.png` and `row-layout-mockup.png`.

| File | Layer | Today |
|---|---|---|
| `layer-type-text.png` | Text | `[T]` in letters |
| `layer-type-textmode.png` | TEXTMODE (all four kinds) | `[T]`, the same as Text |
| `layer-type-draw-string.png` | DRAW STRING | the CODE icon |
| `layer-type-vector.png` | Vector | drawn in code |
| `layer-type-rip.png` | RIP | drawn in code |
| `layer-type-teletext.png` | Teletext | drawn in code |
| `layer-type-3d.png` | 3D | drawn in code |
| `layer-type-shader.png` | Shader | drawn in code |
| `layer-type-ai.png` | AI | `[AI]` in letters |
| `layer-type-clip.png` | Clip (AnimBrush) | `[C]` in letters |
| `layer-type-symbol.png` | Symbol | a tinted row |
| `layer-type-instance.png` | Symbol instance | a darker row |

| File | Size | Means | Today |
|---|---|---|---|
| `layer-icon-fx.png` | 10 x 8 | Live effects (DRAW dims it when they are off) | drawn in code |
| `layer-icon-same.png` | 8 x 9 | Same on every frame | `[=]` in letters |
| `layer-icon-reference.png` | 8 x 9 | Reference layer | `[R]` in letters |
| `layer-blend-passthrough.png` | 16 x 14 | A group's Pass Through | `PT` in letters |

## Reselect (2026-12-24, optional)

`ASSETS/THEMES/DEFAULT/IMAGES/COMMANDS/reselect.png`, 16 x 16: Select > RESELECT as a button on the
bars (a text tile until then). Idea: `deselect.png` with an arrow that comes back.

## RIP workspace: RIP SELECT (2026-12-24)

| File | Size | Means | Today |
|---|---|---|---|
| `rip-select.png`, in `ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/` and `ASSETS/THEMES/DARK/IMAGES/TOOLBOX/` | As `rip-button.png` and `rip-region.png` beside it | RIP SELECT: click a button, a region or anything drawn on a RIP layer to move, resize or change it | The tool is being built. A text tile until the picture exists |

Idea: the arrow pointer on the dashed box of `rip-region.png`.

## 3D buttons

Done 2026-12-24 (`IMAGES/TOOLBOX`, DEFAULT and DARK).

## NEW IMAGE > SYSTEMS (and EXPORT)

2026-12-23. From the EXPORT dialog spec and the retro format tracker (Systems, Future and
Text modes tabs), compared with the pictures in the folder below.

**Where:** `ASSETS/THEMES/DEFAULT/IMAGES/NEW-IMAGE/SYSTEMS/<name>.png`
**Size:** up to 32 x 32, transparent background. Smaller is fine, DRAW centres it.
**Themes:** one set is enough. DARK uses the DEFAULT pictures unless it has its own.
**Name:** exactly as in the File column; the preset finds it by that name.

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

## Status bar: INSPECTOR

| File | For | Idea |
|---|---|---|
| `IMAGES/STATUS/inspector.png` (16x16) | The INSPECTOR's on / off button, left of the palette name, over the color strip and the status bar (the button is 20 x 22). The letter i until the picture exists | A magnifier over code lines, or `< >` under a lens |
| `IMAGES/STATUS/inspector-small.png` (9x9) | The same button when the color strip is on another edge: only the thin status bar is left | The lens alone |

## Done

- `Apple IIGS.png` (2026-12-23)
