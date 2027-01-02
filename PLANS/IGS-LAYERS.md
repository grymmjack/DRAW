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

## Rights

- Credit in ABOUT and the manual: Larry G. Mears' Instant Graphics! (the terms of his 2.17 source ask for it, also for ideas).
- SyncTERM (GPL / AGPL parts, Atari ROM data) and icy_engine (no licence of its own, maybe EmuTOS code): behavior only, no code, tables or fonts.
- Font: our own glyphs. Effects 0-19: the tables are in Mears' 2.17 source (free with credit; the GIST player isn't).
- Sample art has no stated terms: local tests only. Shipped tests and SAMPLES are ours, unless the artists say yes.

## Not in a picture

`<`, `?`, `X 3`, `X 5`, `X 6`, loading over the line: for a live BBS. Shown in the list, kept as they are.

## Questions for Rick (pick)

1. First release: open, show, play with sound, export first; tools and editing second (pick) - or everything at once.
2. Opening a file: paused at the finished picture, PLAY starts it (pick) - or it plays at once.
3. Version written: 2.19+ with polylines (pick, smaller files) - or only what 1.01 knows.
4. Sound: off until PLAY, follows DRAW's sound volume (pick).
5. Sample art: Rick asks Josh Renaud (breakintochat.com) if DRAW may ship some (pick) - or only our own.
