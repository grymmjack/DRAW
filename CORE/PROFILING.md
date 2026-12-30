# Where a frame's time goes

```bash
./DRAW.run --perf
```

DRAW then times the parts of every frame and writes a report every 120 frames to `DRAW-perf.log`,
in the folder it was started in (and to QB64-PE's log, when that is on). Draw, move the mouse,
open what you want to know about, then read the file. No rebuild: without `--perf` the timing
calls return at once.

```
==== PERF REPORT (120 frames) ====
  Path distribution: GUI-only=0 DirtyRect=68 Full=3 Idle(skipped)=49
RENDER TOTAL: avg=2.9ms total=208ms hits=71
  full: layers: avg=17ms total=52ms hits=3 (603% of render)
  ...
  Frame budget: 33ms @ 30fps | Render uses 8%
==== END PERF ====
```

- **avg** is a time per hit, **total** over the 120 frames, **hits** how often the part ran.
- **% of render** is the part's average against the average of ALL renders. A part of the full
  render goes over 100% when most frames took a cheap path.
- **Frame budget** is `FPS_LIMIT` from DRAW.cfg.
- The clock is `TIMER(0.001)`: trust averages over many hits, not one small number.

## The ways a frame is drawn

`SCREEN_render` (`OUTPUT/SCREEN.BM`) takes the cheapest that will do:

| Path | When | What it does |
|---|---|---|
| idle | nothing happened (`FRAME_IDLE%`) | `SCREEN_render` is not called |
| GUI only | `GUI_NEEDS_REDRAW%`, the scene is unchanged | the kept scene, the panels and bars on it |
| status only | the pointer moved, only the status bar changed (counted as GUI only) | the status strip and the parts round the pointer |
| dirty rect | the scene is unchanged | the kept scene in the parts round the pointer and the selection |
| full | `SCENE_DIRTY%` | everything: panels, checkerboard, layers, grids, symmetry, tool previews, GUI, then the scene is kept for the paths above |

What sets `SCENE_DIRTY%` without need is the usual reason for a slow DRAW: look at the path
distribution first. Next come layers marked `contentDirty%` though their pixels did not change.
See `.claude/instructions/draw-rendering.md`.

## The benchmark

```bash
./DRAW.run --bench-render [layers]     # 20 layers when not given
```

It stacks that many see-through layers, draws 300 frames each way (layers merged before, merged
again every frame, only the pointer moved), prints the milliseconds a frame and ends. It needs a
display.

[Linux] Under Xvfb OpenGL is software: `_DISPLAY` times from there say nothing about a real card.

## Timing something else

The parts are the `PERF_*` constants in `CORE/PERF.BI`. To add one:

1. `CONST PERF_MY_PART = N` (the next number) and `PERF_SECTION_COUNT` one higher.
2. Its name: `PERF_names(PERF_MY_PART) = "my part"`, further down in the same file.
3. `PERF_start PERF_MY_PART` ... `PERF_stop PERF_MY_PART` round the code. Every way out of the
   code between them needs the `PERF_stop`.
