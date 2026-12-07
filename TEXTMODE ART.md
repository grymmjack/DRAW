# FREE TEXT DRAW MODE

Our current text mode acts more like a traditional line based text editor.
We need to add free text movement, with cursor keys.

When the user moves the arrow keys, it should allow it
All the way up to the edge and bottom of the screen.

When they move up, down, left, or right, it should not
be restricted or jump to the end of the line in this mode.

Instead it should allow free positioning, like PabloDraw, and Moebius.

This should be a toggleable option on the text toolbar.

Let's call it TEXTMODE mode, and it should work like this:


[TEXTMODE] [ASCII|ANSI|PETSCII v] Button enables dropdown choice
CANVAS: 80x25, 80x50, 40x25 | FONT: _FONT 16, _FONT 8, PETSCII
[IMPORT] (loads a textmode file as textmode) [EXPORT] (exports as textmode) (if ANSI [iCE COLOR]) [9px WIDTH] [EDIT SAUCE]

## Functions that this mode should have:

- Fkey mapping: (it's already setup) F1, F2, F3, etc.
- NEW: Clicking a row in the character map however, adjusts the Fkeys to use those chars

> When inserting and deleting rows/cols, the cursor stays in the current position and the adjustment is made directly on it.

- NEW: INSERT ROW: ALT+UP Arrow
- NEW: DELETE ROW: ALT+DOWN Arrow
- NEW: INSERT COLUMN: ALT+RIGHT Arrow
- NEW: DELETE COLUMN: ALT+LEFT Arrow

- NEW: CTRL-A Select All Text
- NEW: ESC DESELECT any selection (might already be there)
- NEW: START Selection: ALT+B (block selection, free form column/rows)
- NEW: END Selection: ALT+B (block selection)
- NEW: MOVE Block: Arrows and mouse when block selection (pickup and move)
- NEW: COPY Block: CTRL-C when selection
- NEW: PASTE Block: CTRL-V when selection
- NEW: FILL Block: ALT+F when selection fills with attributes, background/foreground blocks
- NEW: STAMP Block: ALT+S - floats selection, move with arrows/mouse, SPACE = stamp, ENTER = done, ESC = done
- NEW: ROTATE Block: ALT+R - Rotates text by 90 degree increments
- NEW: FLIP Block X: ALT+X - Flips block horizontally
- NEW: FLIP BLOCK Y: ALT+Y - Flips block vertically
- NEW: PASTE AS SELECTION: CTRL+ALT+V - pastes, but and enters STAMP mode

- In block mode when moving/copying/pasting/stamping:
  - use T for transparent
  - use O for over on top
  - use U for underneath

- NEW: COLOR Change hotkeys:
  - CTRL+UP Arrow = Previous FG Color
  - CTRL+DOWN Arrow = Next FG Color
  - CTRL+LEFT Arrow = Previous BG Color
  - CTRL+RIGHT Arrow = Next BG Color
  - ALT+U = pickup fg/bg under cursor
  - ALT+X = swap FG/BG colors
  - ALT+0 - 7 = Set BG Color to BLACK ... GRAY
    Press multiple times to get to high intensity version:
    ALT+0 = black BG, ALT+0 while already black BG = bright black bg
    .. cycle over and over between high/low intensity
  - CTRL+0 - 7 = Set FG Color to BLACK ... GRAY
    CTRL+3 = Cyan BG, press CTRL+3 again = High Intensity Bright Cyan FG
    .. cycle over and over between high/low intensity

- NEW: ALLOW TDF Fonts to be used and stay textmode.



### SAUCE EDITOR

(look at what we have for this and allow a dialog for editing)

Should auto populate if SAUCE already exists, etc.
