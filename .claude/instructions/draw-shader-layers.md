# Shader layers and live effects (manual Ch. 26)

Plan: `PLANS/SHADER-LAYERS.md`.

## The runner `native/shader_pass.h` (`shp_`)

It runs in `SUB _GL`, which is in `_DISPLAYORDER` only while a job waits: `SHD_run%`. A run without a window (a
command-line export) shows the window only for that; no display = an error text.

## Shader layers (`TOOLS/SHADER` `SHD_`, code layer kind `CLAY_KIND_SHADER` 6, 3920-3939)

`//$INPUT` lines are its uniforms. Shipped ones: `ASSETS/SHADERS`, checked by `DEV/shaders-check.py`. Command line
`--shader`.

## Live effects (`TOOLS/LAYER-FX` `LFX_`, 3940-3979)

- A stack per layer, by historyId. What a layer shows = `LL_src&` -> `LFX_shown&`; exports use `LFX_now&`.
  **A new merge / flatten path must bake or run the stack.**
- Page `GUI/LAYER-FX-PANEL` (`LFXP_`), undo `HISTORY_KIND_LAYER_FX` 28, chunk `drFX`, styles `.lfx`, command line
  `--effect`.
- **Keys on an entry's settings**: entry e = row `CLAY_MAX + e` of the `CLAY_LN_*` lanes, kept as the `~KEYS=` line of
  `LFX_VALS(e)`: `LFX_keys_sync` / `_store`, `LFX_vals_at$`; `LFX_plain$` = without it; what can have keys =
  `LFX_keyables`. The X-sheet's `ANIM_XL_*` take them through `CLAY_xl_row%`; `ANIM_XL_base_n%` = the layer's own
  lanes only.
- The FILM shader is also EFFECTS > FILM GRAIN (`FXW_film&`).
- Anti-aliasing: `draw-antialiasing.md`.

Dumps `SHD` / `SHDP` / `LFX` / `LFXE`. QA `shader-layer.sh`, `layer-effects.sh`, `layer-effects-keys.sh`.
