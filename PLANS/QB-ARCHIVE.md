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
| Visual Basic for MS-DOS forms | one text form in the ABC packets (`abc1996/BINARY.ABC`, frmPostit); 8 binary ones in UGL's `src/tools/builder/forms` | .FRM as text, .FRM binary | text forms (TEXTMODE) | `qb-vbdos-form.sh` |
| Future.Library 3.5 (Jorden Chamid, Michael Rye Sorensen) | phatcode.net id=199, `fl35.zip` `fl35font.zip` `fl35add.zip` | .FNT; SaveScreen / SavePal files; GIF / PCX / BMP | .FNT (and any headerless 256-character .FNT) | `qb-bitmap-fonts.sh` |
| RelLib 5 (Richard Eric M. Lope, 2004) | phatcode.net id=192, `rellib5.zip` | GET-array .PUT, .PAL (768 / 1024), PCX / BMP | all - already (stage 1) | `qb-get-put.sh` |
| UGL 0.23b (v1ctor, Blitz) | phatcode.net id=195, `ugl023b.zip` | .UVF vector fonts; BMP / PCX | - (no .UVF files shipped) | - |
| PDS 7.x UI Toolbox, SVGAQB, PBClone, BasWiz | none allowed: qbasic.net's robots.txt shuts out Claude, Simtel on synchro.net wants a login, discmaster forbids robots | - | - | - |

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

## Visual Basic for MS-DOS forms

VBDOS saves a form (.FRM) either as text or in a binary form; DRAW reads the text one.

- **Text** - `Version 1.00`, then `BEGIN Form name` ... `END`, each control a nested
  `BEGIN Kind name` ... `END` (frames and picture boxes hold controls). Properties are
  `Name = value` lines, one a line: `Char(n)` (a size or place in character cells),
  `QBColor(n)`, `"text"` (`""` inside = a quote), numbers (`-1` / `0` for TRUE / FALSE).
  A property left out has its default: VBDOS writes only what differs.
- **Places** - the form's `Left` / `Top` are on the screen; a control's are inside its
  parent's border: the form's interior starts one cell in (any BorderStyle but 0), a
  frame's too. Checked on frmPostit: a form 51 x 18 has a 49 x 16 client area, a frame
  25 x 10 one of 23 x 8, and the controls fill them exactly.
- **DRAW** (`TOOLS/QB-FORM` `QBF_page$`, pure): an 80 x 25 page (taller if the form is),
  the form's border (single, or double for BorderStyle 3) with its caption centred in the
  top line; controls as VBDOS draws them as far as known - no VBDOS was at hand to compare:
  a button 1 high `< OK >`, 3 high a box; frames a box with the caption in the top line;
  `[X]` / `( )` check and option buttons; text boxes, lists, combo boxes (an arrow),
  scroll bars (arrows, thumb, track), picture boxes; the `&` access key bright white.
  Timers, menus and anything with `Visible = 0` are left out. Then the text-page road
  (`QBGX_parse_form%` -> `QBGX_parse_page`) into a TEXTMODE layer.
- **Binary** - starts `FC 08`, like QuickBASIC's binary .BAS: the form's description and
  the tokenised code together. Eight are in UGL's builder; with no text copy of any of them
  to check places against, it is not decoded. VBDOS saves a form as text from its Save As
  dialog.

## Future.Library

- **.FNT** - INTEGER width (8), INTEGER height (12, 14 or 16 in `fl35font.zip`), then the
  256 characters, height bytes each, a byte a row, bit 7 on the left (checked on OLDENG's
  `A`). DRAW: 256 frames of 8 x height, on = white, off = clear (`QBG_fl_font_h%`,
  `QBG_bit_glyph$`). A .FNT of exactly 256 x h bytes (h 6 - 32), no header - a VGA ROM
  dump, many libraries' and programs' own fonts - opens the same way (`QBG_raw_font_h%`).
- **SaveScreen** - "the current screen to a 64 KB file"; **SavePal** - the palette. No
  source ships with the library and no such file with its examples: not read (a file of
  64,000 bytes is not enough to say it is one).

## RelLib

Its sprites are GET arrays in .PUT files and its palettes .PAL files of 768 or 1,024
bytes - both open since stage 1. `TOWN.PUT`'s palette is `RELPAL.PAL`, not a file of the
same name, so it opens in the default palette: open the .PAL after it. `RELPAL.RGB` is
empty.

## UGL

UGL's own format is the **.UVF** vector font, made from TrueType by its `ttf2uvf`; the
structures are in `src/inc/font.inc` (a FONT header - type, first / last glyph ... -, a
glyph table, polygons). The library ships no .UVF files, so there is nothing to test an
importer on: written down only.

## Not found

SVGAQB, PBClone, BasWiz and the PDS 7.x UI Toolbox: qbasic.net has them, but its
robots.txt shuts out Claude's crawlers; Simtel's BASIC area on synchro.net asks for a login
(`BASWIZ31.ZIP`, `PBC32.ZIP` came back as 175-byte refusals); discmaster forbids robots.
Copies Rick has would let them be looked at.
