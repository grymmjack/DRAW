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
- [ ] 4. Text UI kit: TEXTMODE blocks for window frames, buttons, fields, scroll bars; a
      shadow that changes attributes only; explode / implode / wipe / dissolve / slide /
      palette fade; a screen with windows as save / restore code
- [ ] 5. Archive pass: each library's formats documented, importers for those with art
      (PIXELplus 256 first - its .PUT and .PAL / .APF already open -, then DirectQB
      fonts and cursors, Crescent screens)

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

## Open questions (Rick)

- Which libraries' formats matter most for stage 5?
- Are there PDS 7.1 / VBDOS / QB 4.5 copies to test with?
