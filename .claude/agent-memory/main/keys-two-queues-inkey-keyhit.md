---
name: keys-two-queues-inkey-keyhit
description: QB64-PE queues each press twice (INKEY$ and _KEYHIT); a reader of one leaves the press in the other, and the next screen reads it again - the palette's Enter closed the dialog it opened
metadata:
  type: project
---

QB64-PE keeps **two key queues** with the same presses: `INKEY$` (15 keys) and `_KEYHIT`. Reading one does not
take the press out of the other. The command palette reads `INKEY$`, the main loop and every dialog read `_KEYHIT`.

Shipped bug (found 2026-12-18 from gui-dialog on DAW [Windows], fixed 6ddcdbeb): an Enter that landed between the
frame's `_KEYHIT` read (DRAW.BAS) and the palette's `INKEY$` read ran the command, and the dialog it opened then
read the queued 13 as OK and closed in its first frame. "Brightness overlay should be visible - identical".
The fix: `INPUT_keyhit_note` sets `KEY_ENTER_NOTED` when an Enter was read; `CMD_drop_enter` takes the 13 out of
`_KEYHIT` before the command runs when it was not.

**Why:** the window is a fraction of a frame, so it shows as a rare "the dialog did not open", on any OS.
**How to apply:** when something that reads `INKEY$` opens something that reads `_KEYHIT` (or the other way), take
the press out of the second queue first. To prove such a race, build a probe with a `_DELAY .1` between the two
reads and an env switch that turns the fix off: gui-dialog went 6 / 6 fail without, 6 / 6 pass with. Delete the
probe binary after. See also [[keyhit-drained-after-render]], [[qb64pe-keyheld-race]].
