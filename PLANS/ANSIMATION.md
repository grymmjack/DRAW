# ANSIMATION — animated ANSI from TEXTMODE layers

Status: **parts 1 and 2 built** (2026-12-09, Rick: "go ahead and work on the multiple layer ansi stuff, then ... the ansimation plan"): phases 1-4 of 2.10. Park markers (phase 5) not started. ANIM > IMPORT ANSIMATION built (AN-14). RECORD (part 3) built: RECORD TAKE (AN-15: a per-pass cell diff instead of a hook in the write routine - every edit path is caught with no tool change), the take in the .draw (AN-16: a TK01 block after the layer's grid, no version bump), EXPORT TAKE (AN-17: REAL / CAPPED / EVEN, SPEED, FPS, TRIM; `--export-take`), TAKE TO FRAMES (AN-18: at pauses / every n changes, a new document). Questions 7 / 8 taken as proposed: cell changes only (cursor moves an option, `TAKE_CURSOR_MOVES`), idle gaps capped at 2 s by default (`TAKE_IDLE_CAP`), RECORD after the frames work.
Part 2 took open questions 3-6 as proposed: frames up to 80x25, or 80x50 for a frame taller than 25 rows; default 14400 baud; "sequencer" = the lightbox frames + X-sheet holds; no park markers yet (HIDE CURSOR instead). The dialog has no FRAMES or FPS choice yet: all frames in play order, at the animation's FPS.
Open questions 1 and 2 taken as proposed: EXPORT writes VISIBLE LAYERS (Settings > TEXTMODE > EXPORT ALL VISIBLE LAYERS turns it off); a CLEARBG glyph over nothing keeps "no BG".
Builds on TEXTMODE ART (`PLANS/TEXTMODE-ART.md`, `.claude/instructions/draw-textmode.md`) and
the animation work (`PLANS/ANIMATION.md`, `.claude/instructions/draw-animation.md`).

Two parts, in this order:

1. **Layer composite export**: what you see is what you save. EXPORT writes all visible TEXTMODE
   layers composited top-down, not only the current layer. It's useful on its own, now, and part 2
   builds every frame from it.
2. **Ansimation export**: the animation's frames as one `.ans` stream. Each frame is written as a
   diff against the frame before it, with the cheapest cursor moves, and timed by baud-rate padding.

---

## Rick's idea (2026-12-09), as he put it

- Mark where the cursor leaves a frame and enters the next. Only move it there in the ANSI codes.
- Diff the previous frame against the current one and change only what changed, not a full redraw
  each time: "like GIF optimization with keep background".
- Pauses (FPS, holds) the old way: **save / restore cursor codes** (`ESC[s` / `ESC[u`) as padding.
  "There might be a new way to do it."
- Ansimation works from the **X-sheet and the sequencer** (the lightbox's frames and holds). It does
  not need the stacked sheet view of the plain canvas.
- Layers: "we could use multiple layers and render the ansi with layers? no blend modes or anything
  but composite layers down up? so it renders what is visible? that would be VERY HELPFUL for me. it
  would render/save on EXPORT what i am seeing".

Claude's read: agreed. The diff is the right engine. The changes and additions are below; the
exit marker became optional (section 2.3).

---

## Part 1: layer composite export

### What

File > EXPORT (and Save As to `.ans` / `.asc` / `.bin` / `.xb` / `.seq` / `.bas` / `.petmate`) on a
TEXTMODE layer writes the **composite of every visible TEXTMODE layer**, as the canvas shows it.
Today `TM_export_file% (s, fn)` writes one slot, the current layer.

### The cell rule (top layer down, per cell)

Each cell already carries what is needed (`TOOLS/TEXTMODE.BI`):

- `TM_F_EMPTY`: never written, neither glyph nor BG.
- `TM_F_CLEARBG`: a glyph with no BG fill; the BG shows through.

For each cell, walk the visible TEXTMODE layers from the top:

1. `TM_F_EMPTY`: look at the next layer down.
2. `TM_F_CLEARBG` with a glyph: the result takes this glyph and FG. Its BG comes from the first layer
   below that has a BG in this cell (glyph cells without CLEARBG, or BG-only cells). If none has one,
   the result keeps CLEARBG (the format's own "no BG": black / the PETSCII screen colour, as export
   does today).
3. Anything else: this cell wins, stop.
4. Every layer empty: the result is `TM_F_EMPTY` (written as a space, FG 7, BG 0, as today).

### Which layers count

| Layer | In the composite? |
|---|---|
| TEXTMODE, visible (its own eye and every parent group's eye) | yes |
| TEXTMODE, hidden | no |
| Blend mode / opacity < 100 % | **ignored**: a cell is there or it isn't (Rick: "no blend modes or anything") |
| A pixel layer, plain text layer, reference layer | no; the export says so in one line ("2 pixel layers left out") |
| TEXTMODE on another grid: another font cell size, kind (ASCII / ANSI / PETSCII), size or offset | no, with a note. The composite grid is the current layer's |

Palette: one export, one palette, the current layer's. Layers of the same kind share the cell
format (4 bytes, palette indices), so no colour matching is needed.

### How (sketch)

- Built as `TM_composite_into s, order$` (writes into the current slot, put back after) + `TM_export_order$`. Beyond the sketch: stacked **half-block** cells combine per half (a red upper half over a green lower half = one cell), as the canvas shows them.
- `TM_composite_slot% (s)`: builds a temporary slot the size of slot `s` from the layer stack. It is
  pure cell work on `TM_CELLS()` strings, layers top-down.
- `TM_export_file%` exports that slot instead of `s` when more than one TEXTMODE layer is visible.
  It's the same trick `TM_export_cells%` uses (show the block in the slot, export, put it back), or a
  spare pool slot.
- EXPORT SELECTION (`TM_export_cells%`) composites the same way, inside the selection.
- Option: Settings > TEXTMODE > EXPORT `CURRENT LAYER` / `VISIBLE LAYERS` (default `VISIBLE LAYERS`).
  The export dialog shows which one it does.
- SAUCE comes from the current layer's record.

### Tests

- Unit (`QA/unit/textmode-unit.bas`): two or three slots → composite → the expected cells. Cover
  EMPTY falls through, CLEARBG takes the BG from below, an opaque cell wins, hidden is skipped.
- QA `textmode-export-layers.sh`: two TEXTMODE layers (a BG layer and a text layer with CLEARBG),
  EXPORT `.ans`, re-import, compare cells; hide the top layer and export again; a pixel layer left
  out with its note.

---

## Part 2: ansimation export

### 2.1 Frames

- The frames are the animation's frames, in X-sheet order, each with its **hold** (`hold 3` = three
  ticks at the FPS). Duration of frame *i* = `hold(i) / FPS` seconds.
- Each frame's picture = the **part 1 composite** of the visible TEXTMODE layers, inside that frame's
  cell. A frame cell must be a whole number of character cells (frame W / H, gutter and margin
  multiples of the font cell). The export refuses otherwise and says which.
- Clip layers and other X-sheet features count as far as they put TEXTMODE cells in the frame.
  Pixel-only effects are left out (as part 1).
- Only from the lightbox / X-sheet (Rick). Sheet view isn't needed for this.

### 2.2 The diff

For frame *i* > 1: compare each cell (glyph, FG, BG, flags) with frame *i − 1* **as written** (the
encoder's own screen model, not the source frame: the cell (80, 25) rule below can make them
differ). Only the changed cells are written.

Frame 1: `ESC[0m ESC[2J ESC[1;1H`, then the full frame. (`ESC[2J` alone homes the cursor on
ANSI.SYS but not on a VT100: always home it explicitly.)

### 2.3 Cursor moves: the cost model

The encoder always knows where the cursor is, because it wrote every byte. For each run of changed
cells (row by row, left to right) it picks the cheapest way there:

| Move | Bytes |
|---|---|
| absolute `ESC[r;cH` (`ESC[H` for 1;1) | 4–8 |
| right `ESC[nC` (`ESC[C` for 1) | 3–5 |
| down `ESC[nB`, up `ESC[nA`, left `ESC[nD` | 3–5 |
| `CR LF` to the start of the next row | 2 |
| **re-print the unchanged cells in between** | 1 per cell (plus any colour change) |

Short gaps (up to ~3 cells with no colour change) are cheaper to re-print than to jump. When a frame
changes most of the screen, a full redraw (`ESC[2J` + all) can be smaller than the diff: the encoder
writes whichever is smaller.

**Rick's exit marker becomes optional**: by default the next frame starts wherever the last frame's
last write left the cursor (that is "use the last position", automatically). A per-frame **park the
cursor here** marker stays as an artistic choice: old viewers always show the cursor (ANSI.SYS
cannot hide it), so where it rests during a hold is visible. Hiding it (`ESC[?25l`, then `ESC[?25h`
at the end) is an export option for modern terminals and viewers.

### 2.4 Colours (SGR)

Track the current attribute (FG 0-15, BG 0-7 / 0-15 with iCE, blink) and write only what changes:
`ESC[1m` / `ESC[5m` for bright / blink, `3x` / `4x` for colours, combined in one sequence
(`ESC[1;31;44m`). Going from bright to normal needs `ESC[0m` and then the rest again; the encoder
picks the shorter of a reset or a full set. iCE colours (bright BG via blink) as TEXTMODE handles
them now, plus the SAUCE iCE flag.

### 2.5 Timing: bytes are time

ANSI has no clock. Classic ansimations used the **modem's speed** as the clock, and viewers emulate
it (PabloDraw, Moebius, ACiDView-era players: a baud-rate setting). So:

- The export takes a **target baud**: 2400 / 9600 / 14400 / 19200 / 28800 / 38400 / 57600 /
  115200. At 8N1 that is baud / 10 bytes a second (14400 → 1440 B/s).
- Frame *i*'s **byte budget** = `duration(i) × baud / 10`.
- If its diff is smaller, pad the rest with **`ESC[s ESC[u` pairs** (6 bytes, invisible, leave the
  cursor where it is): Rick's old trick. A remainder under 6 bytes is dropped (at most 4 ms at 14400).
  A hold with no change is pure padding.
- If the diff is **bigger** than the budget, the frame runs long: drawing it takes
  `bytes / (baud / 10)` seconds. Not an error. That visible drawing at low baud is the authentic
  look. The export lists the overruns: "frame 12: 2400 bytes = 1.7 s at 14400, its hold is 0.5 s".
- The drawing order is part of the look: top-down, left to right (an option later: per-layer order,
  "type it in" order).

No padding (`baud = 0`): the bare diff stream. It's for players that set their own speed and for
appending to other art.

### 2.6 The "new way": formats with real timing

There is no ANSI escape for "wait". Modern options carry the **same diff stream** with timestamps:

- **asciinema `.cast`** (v2: a JSON header, then `[time, "o", "<bytes>"]` lines): exact timing, plays
  in a browser (asciinema-player) and in a terminal (`asciinema play`). No padding needed.
  Needs CP437 → UTF-8 for the glyphs and a font note.
- **QB64 `.bas` player**: TEXTMODE already exports a `.bas` that redraws the grid
  (`TM_bas_stream$`). An ansimation `.bas` plays the frames with `_LIMIT` / timer holds.
- `.ans` with baud padding stays the main format: it plays on BBSes and in every ANSI viewer.

### 2.7 Rules the encoder must keep

- **Never write cell (80, 25)** (the last cell of the last row): many terminals scroll. If a frame
  changes it, leave it as it is on screen and warn once. (Old fix for later: write it and re-insert.)
- **Don't trust the cursor after writing the last column**: ANSI.SYS wraps at once, a VT100 defers
  the wrap. The next write after column 80 always starts with an absolute move.
- **Frames fit the screen**: positions are absolute, so a frame is at most the screen size (80×25,
  or 80×50 with a 50-row font). A taller frame is refused: scrolling would break every move.
- The end: `ESC[0m`, cursor shown again if hidden, the cursor parked below the art or at the last
  frame's park marker, then SAUCE (`ANSi`, the frame size, iCE flag, font name).
- Looping: an `.ans` plays once (viewers may loop). `.cast` and `.bas` get a LOOP option.

### 2.8 Export dialog (sketch)

`FILE > EXPORT ANSIMATION...` (lightbox only):
- FORMAT: `.ANS` / `.CAST` / `.BAS`
- BAUD: dropdown (`.ans`); `NONE` = bare
- FPS: the animation's
- FRAMES: ALL / SELECTED / IN-OUT
- CURSOR: `LAST POSITION` / `PARK MARKERS`, plus `HIDE (MODERN)`
- FULL REDRAW WHEN SMALLER: on
- A summary line: frames, bytes, play time at the baud, overruns (listed)

### 2.9 Tests

- **Round trip through DRAW's own `.ans` importer.** Feed the stream to the importer's ANSI
  interpreter frame by frame (cut at each frame's end offset, which the encoder logs). Each screen
  must equal the frame's composite. Every cursor-move choice gets checked against a real interpreter.
- Unit: the cost model picks the cheapest move (table cases); SGR minimal sequences; padding bytes
  = budget − diff; cell (80, 25) never written; an absolute move after column 80.
- Byte budget: a 3-frame animation at 2400 baud, holds 1 / 2 / 1 at 10 FPS → the stream's bytes
  between frame marks match the budget within 6 bytes.
- QA: the export dialog's summary line; an overrun is reported.

### 2.10 Phases

1. Part 1: layer composite export (+ unit + QA).
2. Encoder core: a pure function (frames + holds + options → bytes + frame offsets + report), unit
   tested, with the round trip through the importer.
3. `.ans` export from the lightbox + dialog + SAUCE.
4. `.cast` and `.bas` players (Rick 2026-12-09: "i love the idea of a .bas export that's very
   custom and specific with .cast support for deliberate timings"). The `.bas` is a full player
   program, not just a dump: frame data + holds + loop, readable and editable.
5. Park markers in the X-sheet (a per-frame cursor cell), if wanted after trying 3.
6. RECORD mode (part 3): the event log, take export, take → frames.

---

## Part 3: RECORD mode (live takes)

Rick (2026-12-09): "how would we draw something then erase it procedurally? would we have a record
as-is mode so that every single input would record - this is how TheDraw used to work I believe!"

### Draw, then erase: two ways

- **Frames (part 2)**: draw it on frame 1; on frame 2 the same cells are cleared. The diff writes
  spaces there: erasing is just another change.
- **A recorded take (this part)**: the edits themselves are the animation, in the order and with
  the timing they were made: typing appears letter by letter, a block appears, then gets erased.

### RECORD on a TEXTMODE layer

- A RECORD toggle (Text bar's TEXTMODE controls, a key, a REC badge like canvas recording's). While
  on, every change to the layer's cells is logged as an **event**: time, cursor cell, the changed
  cells (index, old cell, new cell). This covers typing, deletes, blocks / stamps / fills, colour
  changes, undo / redo (an undo is just more changes).
- Optional: cursor moves with no change, so the take shows the cursor wandering as it did.
- One hook point: the TEXTMODE cell write routine every edit already goes through (the same one its
  undo captures). It needs no change to each tool.
- The take is kept with the layer (in the `.draw` file, its own section); RECORD again appends or
  starts a new take.

### Playing / exporting a take

The same encoder as part 2, fed events instead of frames:
- each event = a diff (only the changed cells), written with the cheapest cursor moves, colours
  minimal
- timing: `REAL` (the recorded gaps), `REAL, IDLE CAPPED AT n s` (default: long pauses shortened),
  or `EVEN` (a fixed rate per event); then padded to the baud (`.ans`) or timestamped (`.cast`,
  `.bas`)
- TRIM: drop events before / after a point; SPEED x0.5 – x4

### Takes and frames together

- **Take → frames**: cut a take into X-sheet frames (a frame at every pause longer than n s, or
  every n events), so it can be edited and retimed like any animation.
- **Frames → playback**: part 2 already. A frame-based ansimation can also play a take inside one
  frame span (later).

Related, not the same: DRAW's canvas recording (`TOOLS/CANVAS-REC`) records the pixel canvas as a
video of the drawing. RECORD logs cell edits, which is what an `.ans` needs: small, exact, replayable.

(About TheDraw: Claude believes TheDraw could save the screen being drawn as an animation, but isn't
sure of the details: to check before calling RECORD "the TheDraw way".)

---

## Open questions for Rick

1. Part 1 default: EXPORT writes **visible layers** (proposed) or keeps **current layer**, with the
   other as the option?
2. A CLEARBG glyph over nothing: keep "no BG" (black / PETSCII screen colour, as today). OK?
3. Ansimation size: 80×25 only at first, or 80×50 too from the start?
4. Is "sequencer" the lightbox's frame strip + transport, or something else you have in mind?
5. Default baud for the export: 14400? 28800?
6. Park markers: worth a per-frame cursor cell in the X-sheet, or is "last position" enough?
7. RECORD: should cursor moves with no change be in the take by default? Should idle gaps be capped
   by default, and at how many seconds?
8. RECORD vs frames first: which does the first build need more?
