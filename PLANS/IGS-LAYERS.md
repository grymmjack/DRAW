# IGS LAYERS - Instant Graphics and Sound (Atari ST)

Rick, 2027-01-01: "let's also plan for IGS ... just need to deep dive on it and get it implemented - a new LAYER type i
presume, with the spec fully implemented", "IGS also has sound and music! <3". Status: **steps 1 to 5 built (not: MIDI, sound in SAVE VIDEO, PLAY to IGS); next: 6, tools and editing**; Rick's answers
to the questions at the end come first. The language itself: `PLANS/IGS-REFERENCE.md`.

## The layer

A code layer of its own kind, as RIP and teletext are (`draw-code-layers.md`): `CLAY_KIND_IGS`, the source is the text, saved in `drCd`.

- **The command list is the document.** Every byte of an opened file belongs to an item; an item nobody edited is written
  back as it was. Open + save = the same file.
- Documents: 320 x 200 (16 colors) and 640 x 200 (4 colors, pixels twice as tall). High (640 x 400) opens; IGS can't switch to it.
- A file seldom says its resolution: guessed from its coordinates, one click changes it.
- Tools draw as IGS commands (line, polyline, box, rounded box, circle, ellipse, arc, pie, fill, text, pencil, spray, marker, blit).
- Unlike RIP: undo, any item can be moved, changed or removed, and there is time: loops, pauses, sound.

## Parts

| Part | What | Like |
|---|---|---|
| `native/igs_script.h` | reader (lossless items), interpreter, pens / registers, drawing, loops, blits, VT52 text, a clock | `native/rip_script.h` |
| `native/igs_sound.h` | YM2149 chip, effects 0-19, notes `n`, music `N` -> samples | new |
| `TOOLS/IGS-LAYER` (`IGSL_`) | the layer, open / export, tools, undo, command line, dumps | `TOOLS/RIP-LAYER` |
| `GUI/IGS-PROPS` | panel: the list, what is in force at the insert point, play / step | `GUI/RIP-PROPS` |
| MODEM PREVIEW | plays the file at a baud rate with its sound | `TOOLS/MODEM` |
| INSPECTOR, workspace, NEW IMAGE row, EXPORT (.ig, .gif, video) | | RIP's |
| Compiler: any picture -> .ig | after the editor | `native/rip_compile.h` |

## Order of work (each step: unit test, QA test, manual, commit)

1. Reader + list: every sample opens and saves byte for byte the same.
2. Drawing core + text; compared with icy_tools' small test pictures (local, not in the repository).
3. Layer, File > Open / EXPORT, INSPECTOR, command line.
4. Loops, blits, pauses, color rotation: player in the panel and in MODEM PREVIEW.
5. Sound: chip, effects, notes, music; also in SAVE VIDEO.
   - MODEM PREVIEW keeps the tempo: a note (`G#n`) waits its own time, what came in early waits in the buffer; a modem too
     slow for the notes drags, as it did (a 21 byte note of 30/200 s: fine at 2400 baud, late at 1200). `N` is loaded, then plays.
   - **PLAY to IGS** (Rick, 2027-01-01): a QB64-PE `PLAY` string becomes `G#n effect, voice, volume, MIDI note, time in 1/200 s,
     stop` lines: O and letters / N = the note number, T and L (dots too) = the time, V = 0-15, MS / MN / ML = when the note is
     let go, its voices = the chip's three. Notes of a chord have time 0 but the last. With the music editor (step 7) the
     other way too.
   - Check every step with the real thing: `DEV/bbs-test.py` and SyncTERM.
6. Tools, panel, workspace, selecting and editing items.
7. Music editor (three voices), mouse zones, compiler.
8. Input while it plays: **built 2027-01-02** (`<`, zones of `X 4`, a key ends a `t` pause; loopback zones). The answer goes nowhere without a
   board. Files with a `<`: IGS-DEMO, FUNCT, FUNCT-215, TYPE3. Test `igs-input.sh`.

## For part two: the IGS course

Rick's course on IGS (2027-01-01, on Rick's machine: `~/git/learning/igs`, chapters in `kb/`) collects the sources in one place. What
part two takes from it:

- `examples/01` - `15` are small scripts, one subject each (pens, fills, loops, sprites, XOR, cycling, a tune): test pieces
  for the drawing tools and the compiler. `tools/igs-dump.py FILE` lists a script as a terminal reads it.
- `kb/15-disagreements.md`: where the programs differ (`U`'s flag, `z` and the draw-to point, `X 8` pens or registers,
  partial grabs, LF-only files). To settle with Hatari and the original accessory, not by another reading.
- Notes: a wait is in 1/200 s, so a quarter note = 200 x 60 / tempo; the notes of a chord wait 0 but the last; the 20
  effects are the instruments; `N` holds 1666 notes, a wait of at most 255. Long tunes: one loop with all notes in it.
- What artists used (18 files, 18541 commands): `P L C S B O f` are most of it, `U J K Q Y N g` not once. Tools in that order.
- Files are written with CR LF, every command chained with `>`, colors set after the resolution.

## Rights

- Credit in ABOUT and the manual: Larry G. Mears' Instant Graphics! (the terms of his 2.17 source ask for it, also for ideas).
- SyncTERM (GPL / AGPL parts, Atari ROM data) and icy_engine (no licence of its own, maybe EmuTOS code): behavior only, no code, tables or fonts.
- Font: the ST's system fonts, Atari's design, gathered by Josh Renaud (Rick's decision, 2027-01-01). Effects 0-19: the tables are in Mears' 2.17 source (free with credit; the GIST player isn't).
- Sample art has no stated terms: local tests only. Shipped tests and SAMPLES are ours, unless the artists say yes.

## Not in a picture

`<`, `?`, `X 3`, `X 5`, `X 6`, loading over the line: for a live BBS. Shown in the list, kept as they are.

## Questions for Rick (pick)

1. First release: open, show, play with sound, export first; tools and editing second (pick) - or everything at once.
2. Opening a file: paused at the finished picture, PLAY starts it (pick) - or it plays at once.
3. Version written: 2.19+ with polylines (pick, smaller files) - or only what 1.01 knows.
4. Sound: off until PLAY, follows DRAW's sound volume (pick).
5. Sample art: Rick asks Josh Renaud (breakintochat.com) if DRAW may ship some (pick) - or only our own.

## For part two: JoshDraw, an editor that writes IGS

https://breakintochat.com/atari/igs.js/ (Josh Renaud; Rick 2027-01-01: "this is helpful too"). A paint program
in the browser that keeps what you draw as IGS commands and exports `.ig`, PNG and JSON. Look at how it
works, not at its code, unless its license says we may. What its window has, and what ours wants as well:

- Colors: the 16 registers with their numbers; a double-click gives one another color (IGS `S`).
- Fill patterns as a list with their pictures: HOLLOW, SOLID, INTENSITY LEVEL 2, 4 ... and BORDER AROUND FILLED SHAPES (IGS `A`).
- Drawing mode (IGS `M`), TRANSPARENT named as "good for patterns".
- Text with the ST's own sizes, said in pixels ("20 pt system (16x32)").
- Blits are a tool: mark a rectangle, then place it. SHIFT snaps lines and moved blits to 45 degrees, makes squares and circles.
- A right-click ends a polyline and closes a polygon.
- A loupe, a pixel grid, X / Y of the pointer; undo takes back a command.

To try for the mockup: one drawing made there, its `.ig` opened in DRAW - the two pictures must be the same.

## From Josh Renaud (2027-01-01, to Rick)

- IGS's `E` knows six text sizes, 8 9 10 16 18 20; the last three are the first three doubled. Whether TOS / VDI has others: not sure.
- **The ST's fonts**: GEM `.fnt` files Josh gathered (6x6, 8x8, 8x16, 256 characters each) and a converter; "you can find them in
  various places, such as EmuTOS or MIST cores". Credit Josh if the script is used (Rick said yes). EmuTOS is GPL. On Rick's
  machine only: `~/.cache/igs-ref/josh-atari-st-zip`. Shipped since 2027-01-01 (Rick: yes), with credit: `ASSETS/FONTS/ATARI/README.txt`.
- **Build around the original art of the time, not only IGNITE.** Josh's board guardian.synchro.net has it: text files > IGS
  GALLERY 1-3 (1990s), 4 (2020s), VT-52, ATASCII. SyncTERM's Alt+C captures a session raw.
  Josh may pack them into a ZIP: better, as Synchronet does not send some low bytes (0x01, 0x02 ...) that a few files use.
- **Larry Mears and Steve Turnbull can both be asked** about shipping their example art (Josh, 2027-01-01). Mears made a few new
  pieces in recent years; Turnbull's mouse-driven IGS Blackjack, Wildcardz!, runs on Josh's board: a test for a live IGS session.

## For part two: how an artist worked ([TURN] in IGS-REFERENCE.md)

- **A command ends up on one line with `>`**: each chained one saves four bytes. Our writer should chain, up to a line's length.
- **`L` then `D`, `D`, `D`** for a run of lines: half the bytes, much faster. The author says `D` loses its start at a line's end,
  so every line we write starts again with an `L` (DRAW reads both ways).
- **Settings before the shape** they are for; write one only when it changes.
- **Drawn unseen, then shown**: set the colors to the screen's, draw, set them right again. A picture that should appear at
  once could be exported that way (an EXPORT choice).
- **`F` (flood fill) is very slow on an ST**: prefer filled shapes, and say so in the panel when a picture has many.
- **Moving something**: grab it with enough empty screen around it that the next place covers the last (`G>1,3` then `G>2,3`);
  replace for moving, transparent for things that stay. This is what a MOVE ALONG tool of ours should write.
- **Start and end clean**: `I>0:s>0:` first, and last when the colors were changed, or the board's text stays in them.
- **The calling card**: a box `B>50,30,590,150,1`, under 3000 bytes and a minute, with a name, a place and how to reach you. A
  good NEW IMAGE preset, a walkthrough, and something to ask people for when 3.6 is out.

## Drawing, sound and music in DRAW (Rick, 2027-01-02)

Mockup: https://claude.ai/artifact/MDJcoBEqSZZpHigzz6s6vR . Rick asked for, in this order of work:

1. **Drawing** (`TOOLS/IGS-DRAW`, `native/igs_edit.h`): DRAW's tools add commands after the one shown (the finished picture: where
   it ends). Text in all the ST's sizes (8 9 10 16 18 20), turns and styles, as JoshDraw has them.
2. **Picking** with the Move tool: move, recolor, remove, earlier, later.
3. **Pauses, delays, loops** put in between the commands; a loop (`&`) where one can do it, else the commands again.
4. **Blits**: an area copied on the screen, to memory and back, with the 16 modes.
5. X-sheet rows **IGS MUSIC** and **IGS SOUND**, the sounds with little icons (Rick draws them: TO-DRAW.md; a number until then).
6. **Piano roll**: three voices, the 20 instruments, a PLAY string both ways. Later the same one for ANSI MUSIC on ANSI layers.
7. **COMPILED...**: any picture as an .ig.
8. **The rest** (2027-01-02): a box that moves over the picture, click zones and waiting for a key / line / click (ASK tab), video and
   GIF of a file playing, a picture that appears at once.

All eight are built (branch `theme-course`). Open: ANSI MUSIC in the piano roll, the sound icons, a moving box with a mask
(see-through corners), a look on a real ST.
