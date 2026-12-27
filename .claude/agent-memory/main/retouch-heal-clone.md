---
name: retouch-heal-clone
description: HEAL's OUTLINE mode, CLONE's turned source, Ctrl/Alt+wheel on retouch tools - decisions and traps (2026-12-27)
metadata:
  type: project
---

Rick, 2026-12-27: HEAL MODE OUTLINE, CLONE flip / rotate / scale / restore / make brush, RELATIVE | ABSOLUTE | STAMP, Ctrl+wheel = RADIUS, Alt+wheel = FEATHER.

- HEAL took patches by how well the hole's edge matched only. On plain ground every patch matches, so another whole object could be copied in. `cost` in `rtc_piece` now adds what is in the patch and looks like nothing round the hole. Unit check "other things in the hole".
- Ctrl+wheel called BRUSH_SIZE_* directly, past MyPaint / Warp / retouch. `WHEEL_sizes%` (INPUT/MOUSE.BM) lists the tools that have a size; every other tool leaves the brush alone (Rick: "resizing regular brush should only happen for primitive drawing tools").
- A hover redraw must compare with where the ring was last DRAWN (`RTCH.hx`), not the last dab: else it is stale on that px and redraws all the time everywhere else.
- Test: a source shape smaller than CLONE's cross is hidden by it in screenshots - not a bug.
- Next big wish (NOT started, plan + questions first): the toolbox's AA button governs everything - mesh warp, resize, scale, all effects (AAEV in TASKS.md).

2026-12-27: with CLONE in hand the custom brush's keys (Home End PgUp PgDn > < /) go to its source, `RTCH_clone_key%`: on the key paths only (INPUT dispatcher, KEYBOARD.BM), so Image > Flip in the menu still does the layer. MAKE BRUSH showed that a custom brush never looked at the selection: `CUSTOM_BRUSH_render_in`.
