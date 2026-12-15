# Code-layer keyframes (UX-35)

Rick, 2026-12-14: *"for these layer properties - i'd like to be able to key frame them! in
animation x-sheet ... so like after-effects. but a diamond button next to each property to
create a new keyframe if we have more than 1 frame (is animating) ... then i can change
them over time!"* - with a screenshot of the X-sheet's existing lane rows (Background's
PIXELATE lane: a curve, diamonds, `+ LANE`, the value in the name column).

## What the user sees

- **LAYER PROPERTIES, animating** (the document has more than one frame): a diamond in a
  gutter left of each keyable value (slider, number box, checkbox).
  - empty diamond outline, dim = not animated (one value for every frame)
  - hollow diamond, bright = animated, no key on this frame
  - filled diamond = a key on this frame
  - click: key the value here (not animated yet: the lane starts with this key) / remove
    the key here (the last key removed = not animated again)
- An **animated value follows the current frame**: the form shows the value at this frame
  (between keys: linear for numbers, held for checkboxes); changing it keys this frame
  (After Effects' auto-key once a property has a stopwatch).
- **X-sheet**: a code layer gets the disclosure arrow; open, a lane row per animated value
  (its name, the curve, diamonds - the existing `ANIM_XL_row`) and `+ LANE`, whose menu
  offers the form's keyable values. Dragging a key, double-click to add, right-click
  menus: as for the other lanes.
- **The picture**: an animated code layer renders **once per frame**: the program runs for
  each frame cell with that frame's values and `DRAW_FRAME` / `DRAW_FRAMES` (and the cell
  size as `DO_CW` / `DO_CH`), each output put into its cell. A layer without keys renders
  as before (once, the whole canvas).

## Model (as built)

- Per entry k (TOOLS/CODE-LAYER-RUN.BI): `CLAY_LN_N(k)` lanes; lane i is
  `CLAY_LN_NAME(k, i)` (the value's name), `CLAY_LN_KEYS(k, i)` (the lanes' 8-byte keys,
  `CLIP_lk$`: frame - 1, value, ease), `CLAY_LN_STEP / KIND / LO / HI` (the control's
  step, `CLAY_LK_NUM` / `CLAY_LK_CHECK` / `CLAY_LK_CHOICE`, its min / max) and
  `CLAY_LN_OPTS(k, i)` (a choice lane's choices, LF after each - `UX_choices$`, taken
  when the lane is made). At most `CLAY_LN_MAX` (16).
  A lane with no keys is dropped (`CLAY_lane_drop`, `CLAY_xl_prune`).
- `CLAY_VALS(k)` keeps the values that do not change (and, for a keyed one, the value
  the form showed last - what it falls back to when its last key goes).
- `CLAY_animated%(k)`: a lane and `ANIM.count >= 2` (with at least 2 cells).
- `CLAY_vals_at$(k, f)`: `CLAY_VALS` with each lane's value at frame f
  (`CLIP_lane_keyed!`, rounded on the step; a checkbox -1 / 0; a choice its text,
  `CLAY_lane_opt$`). A choice key's value is the choice's place (`CLAY_lane_num!` turns
  the form's text into it); checkbox and choice keys are always held (ease 4).
- Undo: `CLAY_state$` ends with `lp(CLAY_lanes$)` (per lane lp(name) + MKS$(step) +
  MKI$(kind) + MKS$(lo) + MKS$(hi) + lp(keys) + lp(choices)); a state without it = no
  lanes.
- `.draw`: `drCd` version 3 - after version 2's values trailer, a lanes trailer
  (MKL$(layerId) + lp(lanes) per layer). A version 2 reader stops before it.
- X-sheet lane ids: `CLAY_XL_BASE` (1000) + (k - 1) * 16 + (i - 1) - the id alone names
  entry k's lane i, so `CLIP_lane_name$` / `ANIM_XL_vtext$` / `CLIP_lane_clamp!` (no
  slot) decode it (`CLAY_xl_of%`); `ANIM_XL_*` dispatch on `CLAY_of%(slot)`
  (`CLAY_xl_lane%`, `ANIM_XL_bad%`, `ANIM_XL_order%(slot, i)`). Code lanes have no
  modulators; the Animation panel's LANES page leaves code layers out (LAYER
  PROPERTIES and the X-sheet key them).
- A choice lane is one of the X-sheet's stepped lanes (`ANIM_XL_stepped%`, like BLEND /
  BLUR TYPE): the choice's text over each span, its menu lists the choices
  (`XL_V_CHOICE` 31400 + m, at most `XL_CHOICES` 100), a typed value is a choice's name
  (names first: choices can be numbers) or its place.

## Rendering per frame (as built)

- `CLAY_job_start`: an animated layer's job renders `ANIM.count` frames, the current
  one first, then round. Each frame is its own run of the compiled program
  (`CLAY_vars_build_at slot, out, f`: `FRAME` f, `FRAMES`, `DO_CW` / `DO_CH` the cell,
  the values at f); `CLAY_job_done` puts the picture in frame f's cell (cleared first;
  the whole layer once after a whole-canvas picture) and starts the next frame -
  unless new values are queued (a dragged slider): then the job stops and the queued
  run starts again from the current frame, so the frame on screen follows the drag.
- The status bar says `FRAME f (n/N)`. The timeout is per run.
- `CLAY_schedule` renders keyed layers again when the frame layout changes
  (`CLAY_anim_sig$`: count, cell size, gutter, margin, canvas width).

## LAYER PROPERTIES (as built)

- `LPP_keys_scan`: the form's keyable values (range, `ux-number`, checkbox) with step /
  min / max from their attributes (`LPP_KN / KK / KS / KLO / KHI`).
- A gutter `LPP_GUT` px left of the form while `LPP_keying%`; diamonds drawn with
  `ANIM_XL_key_glyph` at each control's box (`UX_box&`), hit by `LPP_key_at%`.
- `LPP_sync`: keyed, the form shows `CLAY_vals_at$(k, current frame)` (`LPP.src` = what it
  was set to, so a frame change or a key sets it again, and nothing else does).
- `LPP_take_vals%`: a change goes to `CLAY_VALS`, or - the value has a lane - keys the
  current frame (auto-key). Presets and RANDOM go through it too (they key this frame).
- QA dump: `LPPK NAME state x y` (0 one value, 1 animated, 2 a key here).

## Phases

1. Model + per-frame render + LAYER PROPERTIES diamonds + undo + `.draw` (QA: key two
   frames, the cells differ; undo; save / reopen).
2. X-sheet lanes through `ANIM_XL_*` (QA: the lane row shows, drag a key, + LANE).
3. Choices (select / radio) as held lanes (the choice's index), eases from the lane menu.
