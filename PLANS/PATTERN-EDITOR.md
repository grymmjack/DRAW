# PATTERN EDITOR - edit a drawer pattern with every DRAW tool

Rick 2026-12-13: "can we have a pattern editor? right click a pattern and choose
edit. opens a dialog, lets you paint a pattern with fg, bg, any colors you want, but
FG and BG are special in that they auto adopt whatever is fg and bg, and same with
transparency - then show a preview with it tiled that can be panned around, etc.
zoomed in for precise editing sorta like dazzle draw?" ... "would basically allow
any draw tools to be used inside it, but the colors, etc. are what are specific?"
... "then i could make patterns from this stuff" (a sheet of 1-bit tiles).

Decided (Rick, same day): **on the canvas**, not a dialog of its own. The picture you
are on is put aside (like Capture / Annotate do) and comes back on DONE; its undo
history does not survive the trip (the same as Annotate).

## 1. Ink roles

Today a pattern is an RGBA picture and its kind is guessed (`DRAWER_analyze_1bit`):
one colour on clear, or two colours with the minority as FG. Painting with such a
"1-bit" pattern turns its FG colour into the current FG and the other into the BG
(or clear when the BG is transparent); any other pattern paints its own colours.

New: a pattern can carry a **role per pixel**:

| role | paints as |
|------|-----------|
| 0 COLOUR | the pixel's own colour (clear when its alpha is 0) |
| 1 FG INK | the current FG colour |
| 2 BG INK | the current BG colour (clear while the BG is transparent) |

Clear is a pixel with alpha 0 and stays clear. A pattern with roles can mix inks
and its own colours (FG ink stripes over a fixed brick red). A pattern without
roles is read as today (the 1-bit guess), so every existing set keeps painting the
way it did. `DRAWER_pattern_role%(slot, x, y)` answers for both.

Kept per slot as a string of w*h bytes (`DRAWER_PATTERN_ROLES`), with the image
handle and size it belongs to; dropped wherever a slot's picture changes.

Files: a .dset in PATTERN mode gets a block after its slots ("DSP1", after the DSX1
block when there is one); a .draw gets a "drPr" PNG chunk. An older DRAW stops
reading before both, so it sees the pattern's plain colours (the inks as the colours
they were edited in).

## 2. The session

- The bin menu (PATTERN mode): EDIT PATTERN... on a pattern, NEW PATTERN... on an
  empty bin (8x8).
- Start: the picture is saved to the cache (`pattern-edit-previous.draw`, always -
  even an untitled one comes back at its size), with its name, changed flag, zoom
  and pan; the pattern opens as a new page (`DRW_new_from_image%`), Tile Preview
  Mode on (3x3 wrap, paint across the seams; the Preview window mirrors it), zoom to
  fit.
- The inks while editing: FG INK and BG INK are two colours fixed for the session -
  the FG and BG when it started (nudged by one step when a colour of the pattern's
  own already is that colour, or when FG = BG). A pixel of exactly an ink colour IS
  that ink. So any tool paints ink by painting with the ink colour, and undo / redo
  need nothing special. Any other colour is the pattern's own.
- DONE (Ctrl+Enter): the page's visible layers, flattened, become the pattern; the
  roles from the ink colours; the picture comes back (its .draw carries the old
  drawer, so the edited pattern is put in the bin AFTER the restore); the set is
  marked changed.
- CANCEL: the picture comes back, the bin is untouched.
- Opening, New, Capture or quitting while a session is on: the session ends as
  CANCEL first (the put-aside picture is restored, so it is never lost).

## 3. The PATTERN bar

A slim bar across the top of the page while the session is on (`ZORDER_FLOATING`):
EDIT PATTERN WxH, FG INK / BG INK chips (left click: paint it as FG, right click: as
BG), TWO COLOURS -> INKS (a pasted black-and-white tile: the less used colour
becomes FG ink, the other BG ink), TILE (Tile Preview on / off), DONE, CANCEL.

## 4. Steps

Status 2026-12-13: steps 1-4 done (QA `pattern-edit.sh`, 22 checks). The page keeps
your drawer (`DRW_create_canvas_at_size` skips `DRAWER_reset` while `PATED_BUSY`); the
PATTERN bar became menu bar chips beside the SYSTEM chip (INKS = the two inks as FG /
BG again; AUTO INKS changes the inks, never a pixel). Drawer changes made during a
session are lost on DONE / CANCEL (the put-aside .draw brings its drawer back).

1. Roles: data, `DRAWER_pattern_role%`, the samplers (paint, fill, the bin picture),
   .dset + .draw, bin swap / clear. QA: a .dset with roles round-trips.
2. The session: menu items, stash / restore, tile mode, inks, DONE / CANCEL, the
   other document paths. QA: edit, paint with ink + a colour, DONE, paint with the
   pattern after changing FG.
3. The PATTERN bar. QA: its buttons.
4. Docs: manual chapter 9, SHORTCUTS.md.
