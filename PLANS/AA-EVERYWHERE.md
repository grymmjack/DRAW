# Anti-aliasing everywhere

Rick, 2026-12-27: "when that AA button is on in toolbox, EVERYTHING, i mean EVERYTHING gets AA if
it's off nope ... like mesh warp, resize, scale, all the effects, etc. etc."
Task AAEV, branch `aa-everywhere`. Rick 2026-12-27: "go with your picks, start on the switch". Status: **all seven steps built and in main** (2026-12-27).

## Decided (Rick, 2026-12-27)

| Question | Answer |
|---|---|
| Vector, text, Warp, CLONE, wand have switches of their own | AA rules them all: a press sets every one; each can still be changed after, until the next press |
| Layers drawn again (vector, text, 3D, clips) | Each layer remembers, saved in the `.draw`. A press changes the current layer and new ones. Old pictures open as they looked |
| In-between colors | PALETTE ONLY option: the nearest palette color |
| Effects | An ANTI-ALIAS checkbox in the window that starts as the AA button |
| Scaling to exactly 2x, 3x, 4x | Stays crisp with AA on; every other size is smoothed (a change: they are smoothed now) |
| 1 px freehand strokes | Smooth strokes; a single click is one solid pixel |
| Filling up to a soft edge | The color runs in under the edge |
| Where PALETTE ONLY lives | Right-click the toolbox AA button; the same rows in the Edit menu; a mark on the button |

## My picks (say no to any)

- Pressing AA on a vector / text / 3D / clip layer is one undo step.
- Pixel Perfect and AA stay either / or, as now.
- 90 degree turns and flips stay exact: nothing to smooth.
- PIXELATE, POSTERIZE, THRESHOLD, DITHER and color-only effects get no checkbox: they move no edges.
- TEXTMODE, RIP, teletext and the machine formats never get AA: they have a fixed grid or palette.
- While a handle is dragged the preview is smooth when the picture is small enough to keep up, else on release.
- PALETTE ONLY works on the pixels a tool or effect just made, never on the rest of the layer.
- AA off gives the same bytes as today everywhere (the rule the AA work has had from the start). Checked by tests.

## What it looks like

    right-click the toolbox AA button        an effect window (TWIRL)
    +---------------------------+            ANGLE        [=====|-----]  90
    | [x] ANTI-ALIASING         |            ANTI-ALIAS   [x]
    | [ ] PALETTE ONLY          |            MIX          [=========|]  100
    +---------------------------+
    the button: lit = AA on; a small palette dot in its corner = PALETTE ONLY on too

## Today (audit of the code)

- Follows CFG.ANTIALIAS%: brush, eraser, spray, line, curve, polygon, ellipse, smart shapes, dice, 3D
  text, ellipse / lasso / polygon selections, grow / shrink, IMG_scale_into users (scale, resize,
  move handles), Transform after release, image import, custom brush scale.
- Own switch: vector (`VECM_aa%`, one for the whole document, not per layer), text (`TEXT_BAR.aaActive%`,
  per layer already), Warp (`WARP_HARD`), CLONE (`CLONE_SMOOTH`), wand (`WAND_ANTIALIAS`).
- Ignores it: WAVE, TWIRL, PINCH, KALEIDOSCOPE, OUTLINE, GROW / SHRINK, STAINED GLASS, CRYSTALLIZE,
  MOSAIC, EXTRUDE, 3D layers, code effects, Move Brush turns, clip turns / scales (`CLIP_draw_cel_xf`).

## Steps, each with its tests, docs and a build to try

1. **The switch.** (Done 2026-12-27.) One place that answers "is AA on here" and one that sets them all; right-click menu,
   Edit menu rows, the button's mark, PALETTE ONLY (`AA_PALETTE`), applied where a stroke, shape or
   transform is committed. Whole-number scaling stays crisp.
2. **Layers remember.** (Done 2026-12-27.) Vector AA per layer (`draw:aa` on its `<svg>`), text as before,
   `.draw` keeps it; a file without it opens as today. 3D and clips get their flag in step 6, with
   their drawing.
3. **Drawing.** (Done 2026-12-27.) 1 px freehand strokes (a click = one solid pixel), Fill under soft
   edges (`native/fill_soft.h`), Transform while dragging (up to 40,000 px), Move Brush turns
   (`native/xf_soft.h`), line end caps, a transparent 1 px line. Warp / CLONE / wand: step 1.
4. **Effects that bend.** (Done 2026-12-27.) WAVE, TWIRL, PINCH, KALEIDOSCOPE (sampling between pixels). Presets and
   Actions made before keep AA off for that effect, so they give what they gave.
5. **Effects that cut.** (Done 2026-12-27, `native/fx_soft.h`; BEVEL and CHROME move no edges: no box.) OUTLINE, GROW / SHRINK, STAINED GLASS, CRYSTALLIZE, MOSAIC, EXTRUDE, and a look
   at POINTILLIZE, BEVEL, CHROME, LONG SHADOW, REMOVE BACKGROUND.
6. **Code effects, 3D and clips.** (Done 2026-12-27.) Every code layer / effect is told the button as
   `DRAW_DO_AA`; the shipped ones that draw edges (GRID, HALFTONE, ICICLES, DRIP, WATER DROPS, SNOW,
   LIGHTNING) have an ANTI-ALIAS box = `DRAW_ANTIALIAS`, starting as the button (they were always soft:
   a preset or Action without it stays so). 3D: the scene's `aa=1`, drawn 3x as big (2x when huge) and
   averaged after bands, dither and outline, whose line and pattern stay one real pixel; a big one
   is hard while dragged. Clips and keyframe lanes: a flag each, last in their saved lanes.
7. **A sweep test.** (Done 2026-12-27: `aa-sweep.sh`, `aa-effects*.sh`, `aa-own-layers.sh`.) Every tool and
   effect once with AA on (in-between colors there), once off (none, and the same picture as the build
   before), once with PALETTE ONLY (no color outside the palette).

8. **Fill adjustment, live effects, shader layers.** (Done 2026-12-29, Rick: "the brush adjust and rotating and
   so on do not AA - also the code and live effects do not".) F8: turned / scaled brush and pattern tiles and
   the ellipse / polygon outline (`native/tile_soft.h` `tls_`, `FILL_ADJ_soft_brush`). Shaders: 4 x 4 places a
   pixel (`shp_soft`, `shp_full` in `native/shader_pass.h`), key `ANTIALIAS` in the values, no key = hard (older
   pictures); `//$ANTIALIAS OFF | OWN` in the file. A vector object's pattern, not only its brush, is soft when
   its layer is. TERRAIN, STONE WALL and DIAMOND PLATE got the box (not said = off). The other shipped code
   effects were looked at one by one: they are soft by themselves or about colors.
   QA `aa-fill-adjust.sh`, `aa-live-effects.sh`.

## Found on the way

- PALETTE ONLY did not count for a live effect or shader layer on the command line either: `AA_tick` before the job.

- The Line tool's plain 1 px line skipped AA unless a selection or a paint mode was active: fixed in step 1.
- The SQUARE brush's slanted strokes, lines and outlines stayed hard with AA on (the sweep test): the square
  is now swept along the stroke with soft edges (`PAINT_aa_box`). One dab and level / upright strokes stay hard.
- PALETTE ONLY did not count for a 3D layer made on the command line (drawn before the first frame): fixed.
- New text layers ignored the AA setting (always hard): fixed in step 2 (`AA_TEXT_NEW`).
- The Line tool's end caps painted outside the selection and through the opacity lock: fixed in step 3.
- FILL EVERY LAYER (`FILL_flood_global`) replaces a color everywhere, on each layer: it keeps its hard
  way, there is no one edge to go under.

## Risks

- 3D's pixel-art look (bands, dither, outline) and AA pull against each other: judged by eye with Rick.
- PALETTE ONLY on a partly transparent edge: the color goes to the palette and the alpha stays soft, or
  the pixel is all or nothing. A palette-only edge means **solid** pixels, so: over a solid pixel mix,
  then nearest; over a transparent one half or more = solid, less = clear.
