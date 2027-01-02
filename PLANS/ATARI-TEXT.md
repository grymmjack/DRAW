# ATARI TEXT ART: VT-52 (ST) and ATASCII (400, 800, XL, XE)

**BUILT 2027-01-01** (Rick took all six picks) except CONVERT TO with VT-52 / ATASCII as its own kinds. ATASCII starts as hue 9, screen 2, letters 5 (`134EA0`, `79B4FF`). How it works: `.claude/instructions/draw-textmode.md`.

Rick, 2027-01-01: "let's also add VT-52 support as an ST themed support release ;)", "again this is already in syncterm";
"ATASCII would be a good fit too. so VT-52, with ST GEM extensions, IGS, and ATASCII :)".
Mockup:
https://claude.ai/artifact/P4oS54kJ9YayL9MaVMXjhQ

Sources: `https://freemint.github.io/tos.hyp/en/VT_52_terminal.html` (TOS), `https://en.wikipedia.org/wiki/VT52`,
`https://breakintochat.com/wiki/VT52` (history and demos), SyncTERM's manual (`src/conio/cterm.adoc`, behavior only, no code).
ATASCII: `https://en.wikipedia.org/wiki/ATASCII`. Samples, local only: `~/.cache/igs-ref/vt52/` (`fujiboin.txt`, from `http://cd.textfiles.com/crawlycrypt2/demos/fuji_txt/`).

## VT-52: what it is

- Codes: `ESC A B C D H` cursor, `E` clear + home, `I` up with scroll, `J K d l o` erase, `L M` insert / delete line, `Y row+32 col+32`,
  `b n` / `c n` text / background color (the low 4 bits), `p q` reverse on / off, `v w` wrap on / off, `e f` cursor, `j k` save / restore.
  Wrap is off at the start; LF, VT and FF go down a line.
- Screens: LOW 40 x 25, 16 colors; MEDIUM 80 x 25, 4 (white, red, green, black); HIGH 80 x 25, 2 (white, black), letters 8 x 16. A file
  doesn't say which.
- Colors are hardware registers in TOS's start palette = `ASSETS/PALETTES/ATARI-ST (16).GPL`: 9-14 are LIGHT (`$733 $373 $773 $337 $737 $377`).
  The table Rick pasted has dark ones there; SyncTERM and the TOS values don't.
- **The character set has no blocks**: no full or half blocks, no shades (176-223 are accents, signs and Hebrew letters). Art is made of spaces
  on a colored background. Checked with the demo: 5401 background changes, no block characters.
- Files are often animations: one stream, cursor positions, drawing over itself. SAUCE has no type for it.

## ATASCII: what it is

- 40 x 24 (80 x 25 with an XEP80), 128 characters, bit 7 = the same one inverse. 0-26, 96, 123 are graphics: lines, corners, quarter and half
  blocks, triangles, a ball, card suits. `ASSETS/FONTS/RETRO/atascii.ttf` has them (by Unicode), but for the thin bars 2, 13, 14, 22.
- Control bytes: 155 end of line, 125 clear, 28-31 cursor up / down / left / right (they wrap), 126 backspace, 127 tab, 156 / 157 delete / insert line,
  158 / 159 tab stops, 253 bell, 254 / 255 delete / insert character. 27 = the next byte is shown, not done. SyncTERM's manual says it
  shows that one inverse, by screen code: **compare with a real Atari's editor (an emulator) before building.**
- Color: one background for the screen; the letters take its hue, only the brightness is their own. `ASSETS/PALETTES/ATARI-8BIT (256).GPL`.
- No escape sequences, no SAUCE type (SAUCE can name the font). A file is known by 155 as its line end and no 13 / 10, or by its name (`.ata`, `.atascii`).

## Build

`console()` / `escape()` in `native/igs_script.h` already are the terminal (the demo runs through them and looks right).

1. `TM_KIND_VT52` and `TM_KIND_ATASCII` in TEXTMODE: VT-52 a palette per screen and the ST's character order (`pc()` in `igs_script.h`), 25 rows;
   ATASCII like PETSCII: a font of its own, 24 rows, inverse as its FG / BG swapped, one screen color.
2. Open: by content (`ESC Y`, `ESC b`, `ESC c`, no `ESC [`, no `G#`), name second. A cursor column past 39 = 80 columns. Animation: as ansimations. ATASCII: see above.
3. Export: shortest stream (`ESC Y` or spaces, color changes only), frames as one stream; every export read back and compared in the unit test.
4. CONVERT TO from ANSI: full block = space with that background; half blocks and shades: nearest cell. HALF BLOCK and the shade gradients off.
5. MODEM PREVIEW, INSPECTOR (each code in words), `--export OUT.vt52`, NEW IMAGE presets with a text screen, manual, tests.
   In MODEM PREVIEW and the test board: look at it in SyncTERM too (Atari ST screen modes).

## Questions (my pick in bold)

1. **Kinds of TEXTMODE**, or layer types of their own?
2. **One screen to start (25, ATASCII 24), longer allowed** (it scrolls), or never more?
3. **DRAW's 8 x 8 / 8 x 16 letters now** (the ST's font belongs to Atari), an ST lookalike by Rick later?
4. Saved as **`.vt52` and `.ata`** (`.txt` also possible)?
5. ATASCII colors: **the machine's rule** (one screen color, letters in its hue), any of its 128 colors?
6. **VT-52, IGS, ATASCII, blinking text and fitted sixels together as 3.6**, the Atari release?
