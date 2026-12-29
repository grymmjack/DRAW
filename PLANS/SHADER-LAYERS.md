# Shader layers + live effects

Spec: Rick's Claude Doc "Shader layers + live effects" (2026-12-22), read 2026-12-23. Status: **built**, branch `shader-layers` is in main.
Shaders for things that move or react to what is under them; code layers for programs. Both also work as effects
that stay changeable on any layer.

## What it is

- **Runner** (`native/shader_pass.h` `shp_`, `SHD_run%`): a job of pictures and passes, drawn off-screen in `SUB _GL`
  and read back. QB64-PE stops the program for `SUB _GL` every frame it is in the display order, so it is in it only
  while a job waits (12 - 30 ms a job). No card or driver: `SHD_run%` is FALSE and says why.
- **Shader layer**: a code layer of kind `CLAY_KIND_SHADER` (6) whose source is a `.frag`. Values, presets, keys on the
  X-sheet, undo and the `drCd` chunk are the code layer's; the source is always kept in the `.draw`.
- **Live effects** (`LFX_`): a flat ordered list of entries by the layer's `historyId` - shader or code effect, on / off,
  mix, blend mode, values, source. What they make is kept per layer (`LFX_IMG`) with a signature of what went in
  (`LFX_make_sig$`), so it is made again only when something changed. The layer's own pixels are never touched.
- `LL_src&` (what a layer shows) goes through `LFX_shown&`; exports and flattening go through `LFX_now&`, which
  waits for it. A group's stack runs on the group flattened by itself (`LFX_on_group`).
- `.draw`: chunk `drFX` (the entries with their sources, and the picture last shown, used and marked SHOWN AS SAVED
  where there is no graphics card). An older DRAW skips the chunk and shows the layer without its effects.
- Styles: `.lfx` text files, `ASSETS/EFFECTS/STYLES` and `<data>/EFFECTS/STYLES`.

## Parts

| Part | Where |
|------|-------|
| Runner, declared-for-you uniforms, ShaderToy names, errors by line | `native/shader_pass.h` |
| Inputs, shader layers, LIVE, points on the canvas, CLI, dump | `TOOLS/SHADER` (`SHD_`, actions 3920-3939) |
| The stack, cache, apply, merges, styles, chunk, badge | `TOOLS/LAYER-FX` (`LFX_`, actions 3940-3979) |
| Its page in LAYER PROPERTIES | `GUI/LAYER-FX-PANEL` (`LFXP_`) |
| Shaders and styles | `ASSETS/SHADERS/GENERATE FILTER STYLE`, `ASSETS/EFFECTS/STYLES` |
| Tests | `shader-layer.sh`, `layer-effects.sh`; `DEV/shaders-check.py` draws every shipped shader |

## Decisions

- GLSL 1.20 unless the source says `#version`: it runs on every desktop OpenGL (macOS stops at 2.1 for these contexts).
- Pictures may differ by a level or two between graphics cards, so tests compare flat colors and places, not whole
  pictures of soft shaders.
- MERGE VISIBLE leaves out a group's own effects and says so.
- Effects see the canvas part of a layer that is bigger than the canvas.
