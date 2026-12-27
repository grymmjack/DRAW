# Sharp zoom: the canvas at the window's own pixels

**Built 2026-12-27** (`OUTPUT/SHARP`, `native/sharp_zoom.h`); open: what 100% means (Rick, below).

Rick 2026-12-27: "is it possible to increase the quality of the canvas zooming? ... zooming is pixelated ...
it's applying display scaling in addition to the zoom ... this is a 100% image and it's pixelated."

## What happens now
- `SCREEN_render` draws everything into `SCRN.CANVAS&` = window / display scale; `SCREEN_present_canvas`
  enlarges that (`native/upscale.h`). At 3x one canvas px at 100% is 3 x 3 screen px, and at 33% - where an
  image could be shown 1 : 1 - it is averaged down to a third (`RENDER_minify_put`), then enlarged again.
- The averaging (AA on) is right; it is done at too low a resolution.

## Plan
1. `RENDER_layers` at zoom < 100% and display scale > 1: keep what it drew in the canvas's box (LOW, viewport
   px, before grids / previews / panels) and which picture it came from (the composite or the one layer).
2. Present: for each viewport px in the box that is still the LOW px (nothing drawn over it), its
   scale x scale screen px come from the picture averaged to zoom x scale; every other px is enlarged as now.
   Native, only the visible box, only what changed; the fine picture is kept while neither the picture nor
   the view changes (a moved pointer costs nothing).
3. Transparent parts: the checker under them as it is, the fine picture blended over it the same way.
4. AA off = as now (nearest), but at the window's pixels.
5. All partial-present paths (menu open, status only, cursor only) go through the same routine.
6. A zoom step where one image px = one screen px (33% at 3x), VIEW > ACTUAL PIXELS; the status bar says 1:1.
7. Tests: a 1 px checker at 1:1 is that checker on the screen; an overlay stays over it; the time of a frame
   (a 4K window) before / after; unit test of the native part.

## Rick's choice
What 100% means. My pick: it stays "one image px = display scale screen px" (pixel art, every size and cursor
is made for it); ACTUAL PIXELS is a step of its own. The other way: 100% = 1 : 1 with the screen.
