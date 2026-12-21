# QUICKBASIC HERITAGE - DOS QuickBASIC's picture formats in DRAW

Spec: the Claude Doc "QuickBASIC heritage spec" (Rick, 2026-12-21: "Let's do this").
Related docs: "DRAW string layer spec" (its own job, after this one) and "DRAW EXPORT
dialog spec" (the formats here take a format + KEY=VALUE options, so that dialog's QB
row can call them as they are). How the code works: `.claude/instructions/draw-quickbasic.md`.

## Stages

- [x] 1. BSAVE in and out: SCREEN 13, planar SCREEN 7 / 8 / 9 / 12, CGA SCREEN 1 / 2,
      SCREEN 11, text pages (a TEXTMODE layer), loaders
- [x] 2. GET / PUT arrays in and out: one picture, frames, fonts; AND masks; BSAVE
      files, DATA lines, programs
- [x] 3. Palette (.PAL, DATA) and PAINT tile strings; DOS .PAL files in Swatches
- [x] 4. Text UI kit: TEXTMODE blocks for window frames, buttons, fields, scroll bars; a
      shadow that changes attributes only; explode / implode / wipe / dissolve / slide /
      palette fade; a screen with windows as save / restore code
- [ ] 5. Archive pass: each library's formats documented, importers for those with art
      (PIXELplus 256 first - its .PUT and .PAL / .APF already open -, then DirectQB
      fonts and cursors, Crescent screens). Tracker + formats: `PLANS/QB-ARCHIVE.md`.
      Done: PIXELplus 256, DirectQB, QuickScreen, Graphics QuickScreen; VBDOS text forms,
      Future.Library (and headerless) fonts; RelLib, UGL looked at (2026-12-21).
      Left: VBDOS binary forms (no text copy to check against), Future.Library
      SaveScreen files (no sample); PDS UI Toolbox, SVGAQB, PBClone, BasWiz - no allowed
      source found, Rick's copies wanted

Not done from the spec's table: a live preview of PUT's actions (PSET PRESET AND OR XOR),
the VGA font export (INT 10h, AX=1110h), page-flip frames.

## Decided while building

- Programs run in QB64-PE and are written for DOS QuickBASIC too (`'$DYNAMIC`, INTEGERs
  below 32,768, OUT for the palette). The modes QB64-PE has no video memory for (plane
  files, CGA) say so in their loader. **Not tried in a real DOS QB**: none was found on
  Rick's drives.
- A GET array does not say which SCREEN it is from. The mode whose records fill the
  memory wins; SCREEN 13 before 1 / 2. `--export-set READ=9` overrules it.
- An export replaces only files an export wrote (a loader by its first line, a .pal by
  its length, a plane file by its BSAVE header).

- `ASSETS/PALETTES/VGA (256).GPL` is a VGA palette rounded another way (255 entries, 67 off by
  up to 25). It stays; `VGA REAL (256).GPL` is the BIOS's own (Rick, 2026-12-21), the same
  256 as QB64-PE's SCREEN 13. Not GrafX2's: no skin of it shares more than 8 colours.
  The New Image presets SCREEN 13 / VGA / SVGA use the real one (Rick, 2026-12-21).

- Stage 4 (2026-12-21):
  - The kit is a block set, `UI KIT` per kind (`DEV/textmode/blocks-starter.py`): windows
    in each frame style, buttons, check boxes, option buttons, fields, scroll bars. A
    block with a shadow has a shape: stamped OVER, its empty corners leave what is there.
  - The shadow is a cell flag (`TM_F_SHADE`): colours only, the character from the
    layers below (as PDS's UI Toolbox: attribute 8, two columns wide on 8x16 cells, one
    on square cells, a row below). SHADOW (`Alt+W`) puts one round the marked block,
    DIM (`Alt+D`) dims the block itself; FRAME n draws a frame round it.
  - Transitions are pure (`TOOLS/TEXTMODE-FX`, `TMFX_`) and used three ways: EXPORT >
    ANSIMATION's BETWEEN (steps between frames, `ANSIMATION_FX*`), ANIM > TRANSITION
    TO FRAMES (a window over the layers under it, opening / closing, as a new document),
    and the program EXPORT SCREEN + WINDOWS writes (`TOOLS/QB-UI`: the same sums in
    QuickBASIC, checked cell for cell against DRAW's frames by `qb-ui-program.sh`).
    IMPLODE = EXPLODE closing. The palette fade dims through the palette's own nearest
    colours (3 levels), not PALETTE / OUT: a text screen's 16 attributes stay as they are.
  - The program: the lowest visible TEXTMODE layer is the screen, each one above it a
    window (a style in its name, "HELP (WIPE DOWN)", is its FX). `DEF SEG = &HB800` +
    POKE; QB64-PE maps it for 80 x 25 / 80 x 50 / 40 x 25 (tried). `_BLINK OFF` only when
    a bright background is used (QuickBASIC: delete it - they blink).

## Open questions (Rick)

- Which libraries' formats matter most for stage 5?
- Are there PDS 7.1 / VBDOS / QB 4.5 copies to test with?
