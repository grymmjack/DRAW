# QB ARCHIVE - the QuickBASIC libraries' own file formats

Stage 5 of `PLANS/QB-HERITAGE.md`: download each library, write its formats down, and
open the ones with art worth loading. Code: `TOOLS/QB-GFX` (pure, `QBG_`) +
`TOOLS/QB-GFX-IO` (`QBGX_`); how it fits together: `.claude/instructions/draw-quickbasic.md`.
Every importer sniffs the bytes, so a file opens whatever it is called.

## Tracker

| Library | Got it from | Formats | DRAW opens | Test |
|---|---|---|---|---|
| PIXELplus 256 (Chris Chadwick, 1997) | QB64-Museum copy + `pp256doc.txt` | .PUT .CLP .DEM, .APF / .PAL, .DES, .IMG, GRADS\\GRADIENT.nnn, PP256*.DAT, .BAS | all but .BAS designs | `qb-pixelplus.sh` |
| DirectQB 1.71 (Angelo Mottola, 1998-2002) | phatcode.net id=202, `dqb171.zip` | .FNT, .CUR, "DQBPaCk" datafiles, BMap | .FNT .CUR, datafiles' IMG / PAL / FNT / CUR | `qb-directqb.sh` |
| QuickScreen (Crescent Software) | ethanwiner.com `QSCREEN.ZIP` (demo) | .SCR, .PSL | both (TEXTMODE) | `qb-quickscreen.sh` |
| Graphics QuickScreen (Crescent) | ethanwiner.com `GQSCREEN.ZIP` (demo) | .GSL (PCX + .FRM) | the PCX screens | `qb-quickscreen.sh` |
| GraphPak Professional (Crescent) | ethanwiner.com `GRAPHPAK.ZIP` (demo: an .EXE only) | - | - | - |
| QuickPak Professional (Crescent) | ethanwiner.com `QUICKPAK.ZIP` (demo: an .EXE + ROUTINES.LST) | - | - | - |
| PDS 7.x UI Toolbox | to inspect | | | |
| VBDOS .FRM forms | to inspect | | | |
| PBClone / BasWiz | to inspect | | | |
| Future.Library, UGL, SVGAQB, RelLib | to inspect | | | |

The annex.retroarchive.org Crescent folder did not answer (2026-12-21); Ethan Winer's site
has demos only (the full products were sold, and no freeware release was found). The
demos carry the screen files QuickScreen and Graphics QuickScreen save, which is enough to
read them.

## PIXELplus 256

All SCREEN 13. Folders: IMAGES, PALETTES, SCREENS, GRADS, CLIPS - the program will not
start without them.

- **.PUT / .CLP / .DEM** - BSAVE of GET arrays, packed one after another (each starts on
  the next INTEGER: `MakeImageIndex`). A .CLP holds one image. Opened in stage 2 already.
- **.APF / .PAL** - 256 LONGs, `blue * 65536 + green * 256 + red`, 6-bit. NAME.APF in
  PALETTES belongs to IMAGES\\NAME.PUT (`QBGX_side_palette$`).
- **.DES** (screen design) - BSAVE of `DesignType` records, 4 INTEGERs: ImageNo, Xpos,
  Ypos, DisAct. Record 0 is all zero; `DisplayDesign` draws 1 to the end. DisAct's low
  byte: 1 PSET, 2 PRESET, 3 OR, 4 XOR, 5 AND (the high byte is not looked at). Masked
  sprites are an AND of the mask, then an OR of the sprite. The design does not name its
  images: they are IMAGES\\NAME.PUT, its palette PALETTES\\NAME.APF (the designer is started
  with the image file). DRAW: `QBG_design_items%` / `QBG_design$` (checked against
  QB64-PE's own PUT in the unit test), `QBGX_design_read%`, a 320 x 200 picture; items
  whose image the file lacks are counted, off-screen parts cut off.
- **.IMG** - BSAVE of the SCREEN 13 memory (a design saved "as Screen"). Stage 1 opens it.
- **GRADS\\GRADIENT.nnn** - gradient styles: BSAVE of 10,000 bytes, a 100 x 100 picture in
  colours 0 - 7 (the 8 steps of the gradient there; all eight must be used). 32 standard
  ones (.000 - .031) plus the user's. DRAW: `QBG_is_gradient%`, shown in colours 0 - 7.
- **PP256IMG.DAT / PP256CHR.DAT** - the program's own icons and 8 x 8 font: GET arrays in a
  BSAVE file whose first byte is 0, not &HFD. DRAW reads such a file as BSAVE when its
  length is the header's and it is all GET arrays (`QBGX_raw$`).
- **.BAS** - images (+ palette) or a design as DATA. Images open by their DATA (stage 2);
  a design's DATA (a count, then the records) does not yet.

## DirectQB

SCREEN 13 library (assembler). Its manual's appendix C documents the formats.

- **.FNT** (DQB Tools) - 2,305 bytes: 256 characters x 8 bytes (a byte a row, bit 7 on
  the left), then each one's width (256 bytes, 0 - 8), then the height of them all (1 - 8).
  DQB Tools 1.0 wrote 2,048 bytes (fixed 8 x 8): read by the .fnt name only. DRAW: a sheet
  of 256 frames of 8 x height, on = colour 15, off = clear. The widths are not kept.
- **.CUR** - 64 bytes: the screen mask's 16 rows, then the cursor mask's; a word a row,
  bit 15 the left pixel. Screen 0 + cursor 0 = black, 0 1 = white, 1 0 = transparent,
  1 1 = inverted. The mouse driver's own format (INT 33h AX=9). DRAW: 16 x 16, inverted
  shown as grey 7. By size and the .cur name only (Windows cursors are never 64 bytes).
- **Datafile** (DQBENC) - "DQBPaCk", the packet count - 1, 256 LONG offsets (1,032 bytes),
  then the packets. Each packet is RLE (255, n, b = n times b; a single 255 is 255, 1, 255)
  and, with a password (up to 8 characters, not stored), each byte had the password's next
  character added. Packet ids: "FNT", "IMG", "SND", "PAL", "BMA", "CUR", "USR" + CHR$(254).
  IMG: width, height (INTEGERs), then the pixels a byte each. PAL: 768 bytes, 6-bit.
  DRAW: images, fonts and cursors laid out together in the first palette; sounds, blender
  maps and user data left out; `--export-set PASSWORD=` for a datafile made with one
  (without it: refused, saying so).
- **BMap** (blender maps) - "BMap", first and last foreground colour, 256 bytes for each: a
  colour table, no art.
- Images otherwise come and go as BMP / PCX (`DQBloadImage`), which DRAW already opens.

## QuickScreen

Text-mode data-entry screens.

- **.SCR** - a BSAVE file (segment &H8242 in the demo): 4 bytes (two INTEGERs whose meaning
  was not found; the second's high byte is 25), then one screen.
- **A screen** - top, left, bottom, right (1-based bytes), then the cells of that rectangle
  row by row: character, attribute; 7, n, character, attribute = n + 1 of them.
- **.PSL** (a library) - BSAVE: the screen count (INTEGER), 12 bytes, then 14 for each
  screen (an INTEGER, its length in bytes, 2 bytes, an 8-character name), then the screens
  one after the other.
- DRAW: a TEXTMODE layer (`QBG_qs_page$` -> `QBGX_parse_text%`, the BSAVE text-page road);
  a library = a layer for each screen, named for it, the first on top and the only one
  showing (`QBGX_qs_rest`). Field definitions are not in these files.

## Graphics QuickScreen

- **.GSL** - a library: the file count (INTEGER), then 20 bytes each - its name (12
  characters), size, place (LONGs) - then the files: each screen is a .PCX (QB64-PE reads
  it) with its fields in a .FRM. DRAW: the PCX screens laid out together, their colours
  merged into one palette exactly (`QBGX_add_picture%`); the .FRM files left out.
