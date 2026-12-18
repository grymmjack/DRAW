---
name: mouse-late-drain-dropped-notches
description: the mouse is drained twice a frame; the second drain (before the render) must hand wheel notches / presses to the next frame - MOUSE_late_drain
metadata:
  type: project
---

DRAW's main loop drains `_MOUSEINPUT` twice a frame: `MOUSE_input_handler`, then again right before the render for
the freshest pointer (since 60342525). The second one used to keep only the position: a wheel notch or a whole click
read there was lost, on every OS. Found 2026-12-18 from brush-palette on DAW [Windows] (SOFT 20 after three
Shift-notches, 2 of 3 runs), fixed 2ef5bf85: `MOUSE_late_drain` (INPUT/MOUSE.BM) keeps them in `MOUSE_LATE_*` and the
next frame's drains start from those; `MOUSE_late_clear` after dialogs.

**Why:** any extra `DO WHILE _MOUSEINPUT: LOOP` eats wheel + sub-frame clicks; only right after a dialog is that wanted.
**How to apply:** a new per-frame reader of `_MOUSEINPUT` starts from `MOUSE_LATE_WHEEL` / `_B1..3` and calls
`MOUSE_late_clear`. To test it, send the notch right behind a move with no wait (an idle DRAW skips the second drain):
QA wheel-every-notch.sh. `--developer` logging hid the race (22 of 22 passes). See also [[keys-two-queues-inkey-keyhit]].

Dialogs have their own one drain (`DIALOG_poll_mouse`): it latched only button 1, so a right-click
inside one frame was lost (0 of 12 taken, 2026-12-18, [Linux] measured, seen on [macOS]). Read `ctx.mb2raw` /
`ctx.mb3raw` there, never `_MOUSEBUTTON(2)` / `(3)`. Test `dialog-quick-buttons.sh`.
