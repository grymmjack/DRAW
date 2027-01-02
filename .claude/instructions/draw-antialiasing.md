# The anti-aliasing switch (`TOOLS/AA` `AA_`, action 958)

Plan: `PLANS/AA-EVERYWHERE.md`. How a soft edge is drawn: "AA quality" in `draw-pen-pressure.md`.

- `AA_toggle` -> `AA_set on, layerToo` sets every AA setting. **A new AA setting goes in `AA_set`.** `AA_now%` = what
  the button shows (the current vector / text layer's own). The button's menu = `AA_menu_*` on the dock menu.
- Layers with their own: vector `VECX_aa%`, text, 3D `L3D_soft%`, clip `CLIP_INST().aa`, lanes `LL_AA`, shader + live
  effect `SHD_aa_put` / `LFX_aa_put` (key `ANTIALIAS`, `shp_soft`, `//$ANTIALIAS OFF|OWN` in the `.frag`).
- **Drawing code asks `AA_DRAW`, never `CFG.ANTIALIAS%`** (per frame, `AA_tick`): it is off while the current layer is made of cells
  (`AA_CELLS`: TEXTMODE, teletext), and the AA / SOFT buttons are hidden there. The setting itself stays.
- An effect with an ANTI-ALIAS box asks `AA_PALQ`. F8's tiles: `native/tile_soft.h` (`tls_`).
- **PALETTE ONLY** (`CFG.AA_PALETTE%`, 2146): writers ask `AA_PAL` (per frame, `AA_tick`), never the two settings.
  Pixels go through `native/aa_palette.h` (`aap_cover` paint, `aap_fit` resample, `aap_box` SSAA; unit
  `DEV/aa/unit.cpp`).
- Exactly 2x, 3x ... stays crisp: `IMG_scale_rect`, `TRANSFORM_whole%`.

Dump `AASW`. QA `textmode-aa-tools.sh`, `aa-switch.sh`, `aa-palette-only.sh`, `aa-fill-adjust.sh`, `aa-live-effects.sh`, `aa-effects*.sh`.
