---
name: qb64-draw-varptr-each-number
description: QB64-PE DRAW reads a VARPTR$ variable only right after = ; a two-number command needs P=VARPTR$(f),=VARPTR$(b) - the forum's "," + VARPTR$(b) fails too
metadata:
  type: reference
---

QB64-PE's `DRAW` (libqb `draw_num`) reads a `VARPTR$` value only right after `=`, and each
number needs its own `=`. Verified 2026-12-22 [Linux, QB64-PE 4.6+] with a console test on a
SCREEN 13 image (FILL=4, BORDER=15):

- `"P=" + VARPTR$(F) + ",=" + VARPTR$(B)` - works (the inside is 4).
- `"P=" + VARPTR$(F) + "," + VARPTR$(B)` - *Illegal function call*, nothing filled. This is the
  form a QB64 user (paul doe, Discord) suggested to Rick - it is wrong.
- `P=VARPTR$(F),VARPTR$(B)` typed bare into a DRAW STRING - refused the same way.

DRAW's checker (`DSTR_parse%`) already matched QB64; since then the message names the fix,
`DSTR_FIX` / `DSTR_vp_fix$` give the place, and the DRAW STRING panel's F8 (or a click on the
help line) writes the `=`. Test `draw-string-varptr-fix.sh`. See [[qb64pe-varptr-recompile-passes]].
