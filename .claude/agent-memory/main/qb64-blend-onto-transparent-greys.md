---
name: qb64-blend-onto-transparent-greys
description: QB64-PE _BLEND (PSET / LINE / _PUTIMAGE) onto a pixel with alpha < 255 darkens soft pixels - copy raw with _DONTBLEND, composite with gj_sel_over
metadata:
  type: project
---

[Linux, QB64-PE main 2026-11-18, probed with a standalone program] QB64's 32-bit blend is wrong
whenever the DESTINATION pixel is not opaque:

- 50% white blended onto an empty pixel stores `807F7F7F` (alpha right, colour halved = grey).
- 25% red over 50% white gave `A0FFBFBF`; over opaque white it is right (`FFFEFEFE`).
- Same for `PSET` / `LINE` with `_BLEND` onto alpha 0.

`_PUTIMAGE` blends only when BOTH source and destination have `_BLEND` on (images default to
on): `_DONTBLEND` on either one makes it a raw copy. A probe that leaves the source on
`_DONTBLEND` "proves" blending is fine - set both flags deliberately when probing.

**Why:** soft pixels (AA strokes, MyPaint strokes, feathered selections) live on transparent
layers, so every blended copy of them into a fresh image or onto a transparent layer greys
their rims. Rick 2026-11-18: a feathered paste got grey rims; the Move preview of a soft hole
was darker than the commit.

**How to apply:**
- Copying pixels into a new / cleared image: `_DONTBLEND dst` around the `_PUTIMAGE`, or `_COPYIMAGE`.
- Compositing a soft image ONTO a layer (src over dst): `gj_sel_over` in `native/selmask.h`
  (straight-alpha over; wrapper `MOVE_put_float` in TOOLS/MOVE.BM), or per pixel
  `PAINT_cover_over` (TOOLS/BRUSH.BM).
- [Linux, 2026-11-18] The layer composite (SCREEN_render's composite buffer + group flushes), the
  merges and `LAYERS_flatten&` now use `MOVE_image_over` / `MOVE_image_over_rect` (native
  `gj_over_rect`). Proven by a control build with them reverted: two overlapping airbrush clouds
  (soft over soft, on an empty Background) merged down came out with a dark grey halo (2885 px
  off); the Preview-open composite path showed no difference either way. Test
  `QA/tests/soft-composite.sh` - it needs REAL soft pixels: an "ANTIALIAS=TRUE" line drew only
  hard pixels (3 colours), so the first version of the test passed on the broken build too.
  Check a soft-pixel test's colour count before trusting it.
- Audit scanner: `_NEWIMAGE` followed by a `_PUTIMAGE` into it with no `_DONTBLEND` between
  (38 sites on 2026-11-18). Related: [[antialiasing]], [[selection-mask-readers]].
- [Linux, 2026-11-23] The picker's merged read `PICKER_compose_region` (the canvas loupe + a click)
  was another site: it blended each layer into a cleared scratch image and again into the result,
  so a 50% white pixel was picked as `#3F3F3F` (Rick: the loupe showed a dark grey over the
  checkerboard). Now a raw `_DONTBLEND` copy, then `LAYER_blend_composite` (the native layer kernel,
  which keeps the colour over alpha 0) for every layer. It also ignored the apron offset of a
  promoted layer (gotcha 14). Test `QA/tests/picker-loupe-alpha.sh` (LOUPE line carries alpha).
- [Linux, 2026-12-09] Audit after the .draw loader darkened soft pixels (DRW_load_binary PSET,
  now row `_MEMPUT`). Fixed the same way: custom brush capture / stamp / preview cache / outline /
  PNG export (stamp = `CUSTOM_BRUSH_put_over` -> `MOVE_image_over`), TDF + CBF glyph rasters,
  Drawer gradient sample + GRAD_DEF preview, Flip Canvas H / V (`CMD_ml_flip_h/_v`), and the
  merged composites of Fill ALL LAYERS + both merged magic wands (`MOVE_image_over` at
  `-apronW, -apronH` - the old `_PUTIMAGE , layer` also STRETCHED a promoted layer to the canvas).
  Tests `custom-brush-alpha.sh`, `flip-canvas-alpha.sh`, `file-draw-alpha-roundtrip.sh` (read the
  saved bytes with `QA/fixtures/png-chunk.py has-pixels / runs`). Scanners that found them: a
  routine with `_NEWIMAGE(..32)` + PSET / `_PUTIMAGE` into it and no `_DONTBLEND`; POINT->PSET copy
  loops. The remaining scanner hits are UI chrome or generated .bas code.
- [Linux, 2026-12-09] PAINT OPACITY was applied TWICE by the brush / smart shapes / clipped
  rect: `DRAWER_resolve_paint_color` -> `PAINT_apply_opacity` folds it into the colour AND the
  stroke buffer (`STROKE_begin` .. `STROKE_commit`, or the pen-opacity mask `TABLET.opStroke`)
  lerps it again - a 50 % brush with Antialias off left red `80 00 00 3F` (25 %, darkened).
  Rule now: while a stroke buffer is up `PAINT_apply_opacity` returns the colour unchanged.
  Smart shapes recorded their undo step before `STROKE_commit` (redo = full strength):
  `SS_history_finalize` commits first. A see-through FG (the picker takes alpha) goes through
  `PAINT_put_px` / `PAINT_put_box` / `SEL_put_px` in straight alpha. Test `soft-fg-paint.sh`
  (opacity / picked soft FG x rect / brush / fill / Stroke Selection, read from the saved bytes).
  A test that picks a colour must leave the Picker before tool keys: it takes R itself.
- A held custom brush stamped once a FRAME at the same spot (and twice at each frame joint), so
  a soft brush built up opacity with hold time - `BRUSH_custom_stamp_once` (AnimBrush exempt).
- [Linux, 2026-12-09] Same sweep, more blended writes of a soft colour: the custom brush's
  per-pixel tile fills only run under FILL ADJUST (F8) - without it a filled shape tiles with
  stamps - so a test of those paths must turn F8 on (custom-brush-fill-alpha.sh). 1 px shape
  paths with Antialias off (rect outline LINE B, clipped rect, ellipse outline + rings,
  polygon / bezier edges, Fill Adjust) also ignored the apron: `RECT_apron` + LINE_OX / OY
  (apron-outline-after-move.sh; set the brush back to 1 px - the thick path was already right).
- `png-chunk.py runs` scans the project bytes at every offset: a GUI-saved .draw also holds
  repeated colours that are not layer pixels (palette / drawer data, e.g. a30000ff, so a
  shifted 0000ffa3) - assert on the run you expect, never on 'only these runs'.


**Printed glyphs and `_MAPTRIANGLE` (R4-87 / R4-88, 2026-12-09, [Linux] probe):** a blended
`_PRINTSTRING` / `_UPRINTSTRING` or `_MAPTRIANGLE` onto alpha-0 pixels mixes every soft
(antialiased) pixel with the RGB under it - black on an empty pixel. No straight-over variant
exists for these, so tint instead: before the blended draw, give the empty pixels in its box the
colour at alpha 0 (`TL_tint_clear img, x1, y1, x2, y2, col`, GUI/TEXT-LAYER.BM), and afterwards put
the ones still empty back to 0 (`TL_tint_reset img`: other code compares empty pixels with 0). A
glyph mask printed into its own image: `CLS , col AND &HFFFFFF` instead of `CLS , 0`. Probe (red
"O", DejaVu Sans 32, mask then map): 138 / 140 edge px dark untinted, 132 mask-only, 120
layer-only, 0 with both. Blend rounding may give FE for FF.
