---
name: true-pixel-shape
description: TRUE PIXEL SHAPE - two view scales (PXV_X / PXV_Y); what was left in pixels on purpose; vx_xy in QA uses both
metadata:
  type: project
---

View > TRUE PIXEL SHAPE (2026-12-28, Rick took all five picks of the mockup): off at first, remembered (since 2027-01-02 an old machine's FILE opens in its shape whatever the setting: `PXS_machine`, `PXV_DOC%`, saved in the .draw as PIXEL_VIEW=; ANSI files don't; `--rip` / `--teletext` don't); menu + a PX box in the status bar; Shift = round on the screen; Preview / full screen / lightbox too; only ever stretches bigger.

**Why:** WATERFALL.prg looked wide in DRAW and thin on the C=128: its pixels are 15:32.

**How to apply:** `SCRN.zoom!` is the user's zoom, the scale is that times `PXV_X!` / `PXV_Y!`. Left in canvas pixels on purpose: the arrow's 8 directions, angle snapping, 3D text, the Selection bar's FIXED RATIO, a floating image in the Preview, the effect windows' previews. C=64 and C=128 shapes were measured in VICE, the rest are from known clock rates. QA: `vx_xy` / `vn_at` take across and down apart; a test with its own `w / cw` helper is wrong in y while the view is on.
