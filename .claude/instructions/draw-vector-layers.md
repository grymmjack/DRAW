# Vector layers, Slice / Transparency / Warp, thumbnails

The design, a section per part with its reasons, is `PLANS/VECTOR-LAYERS.md` (Rick's spec at its end).
User docs: manual Ch. 25. This page is what you need before you change code.

## The model

- A vector layer is a **code layer** (`LAYER_TYPE_CODE`) of kind `CLAY_KIND_VECTOR`; its text in
  `CLAY_VALS(k)` is `SVG=` + one line of SVG. Undo, the `drCd` chunk, duplicate, rasterize and the
  layer row are the code layer's own.
- **One model in memory:** `VEC_O()` / `VEC_ND()` / `VEC_G` hold one layer at a time. Always
  `VECX_use%(slot)` first; never keep an index over a `VECX_use%` of another layer (keep `VEC_O(i).id`,
  find it again with `VEC_idx&`).
- **A change:** `VECX_begin`, edit the model, `VECX_commit slot, "LABEL"` = SVG out, picture, one undo
  step. On every layer of the selection: `VECS_do`.
- A new object field needs: `VEC_OBJ`, the writer and the reader in `TOOLS/VECTOR` (a `draw:` attribute
  if SVG has none), `VEC_dup&`, and a line in `QA/unit/vector-unit.bas`.
- Coordinates are canvas pixels, a pixel's centre is x + .5.
- Ctrl+Shift+wheel over a stroke = its width (`VECS_wheel%`). The Fill tool's AUTO | BOTH | FILL | STROKE =
  `TOOLS/VECTOR-SIDE`.

## Pictures

`VECX_picture&(flags, w, h)`: anti-aliased = QB64-PE's own SVG loader, or `VECR_` + `native/vector_geom.h`
when `VECR_needed%` says the loader draws it wrong; hard pixels = always `VECR_`. On a sheet with frames it
goes through `VANM_picture&` (each cell its own objects, keyed ones on all).

## Where commands go

- `VECX_cmd_filter%` runs early in `CMD_execute_action`: an ordinary command (copy, clear, flip, group,
  arrange ...) means the objects on a vector layer. **A new command that changes pixels goes there or
  in `CLAY_refuse%`.**
- `VECM_register_menu` / `VECM_register_commands` / `VECM_enabled%` / `VECM_checked%` / the action SELECT in
  `TOOLS/VECTOR-MENU`: menu, palette, greying and dispatch. Ids 3500-3699 (used to 3636).
- Keys that count only with Direct Select have the context `CTX_VEC_NODES` in `INPUTS_register_all`.
  `INPUT_BY_KEY` tells a key from a menu row (Ctrl+G is the objects', the LAYER menu's GROUP the layers').

## Modules

`TOOLS/VECTOR` `VEC_` pure model · `-NODES` nodes, fitting, order, align (pure) · `-RUN` `VECX_` glue ·
`-TOOLS` `VECT_` shapes from the tools · `-SHAPES` / `-SMART` `VSH_` / `VSM_` smart shapes · `-BRUSH` `VECB_` ·
`-ARROW` `VECA_` Move tool · `-DIRECT` `VECD_` · `-STYLE` `VECS_` · `-WAND` `VECW_` · `-ARRANGE` `VECG_` ·
`-SIDE` `VSD_` fill / stroke / both: `VSD.hold` (actions 3632-3634, chips `SBC_SD_ON0`), `VSD_now%` = the mark beside the cursor, dump `VSD hold now` · fades: `tg` the object as one, `tf` its fill's, `ts` its stroke's (exports split them into objects with only `tg`: `VOL_split`), `VGR.side` = the one in hand, dump `VGRF` · `-GRAD` `VGR_` / `VGT_` Gradient + Transparency tools · `-PAT` `VPT_` pattern paints (pure; a mark ` B0` / ` B1 gap face` before the `|` = BRUSH paint, in tiles / along the line: `VPT_along%`, native `vg_along`, `draw:brush` in SVG, `VECR_along$` its picture for exports) · `-FILL` `VFL_` the
Drawer's bins with the Fill tool · `-RASTER` `VECR_` · `-CONVERT` `VECC_` · `-SVG` `VSV_` ·
`-PDF` `VPD_` · `-RIP` `VRP_` · `-BOOL` `VBL_` · `-CUT` `VMC_` marquees · `-OUTLINE` `VOL_` eraser, strokes ·
`-TEXT` `VTX_` · `-WORDS` `VTO_` (text objects: a smart shape with the words in `nm2`) · `-TRACE` `VTR_` + `GUI/TRACE-BITMAP` `TRB_` (a `UXW_` window, RESET keeps SOURCE / INSIDE / FINE) · `-ANIM` `VANM_` · `-MENU` `VECM_` ·
`GUI/FILL-STROKE` `FSP_` (in the LAYER PROPERTIES panel). Any layer: `TOOLS/SLICE` `SLC_` + `GUI/SLICE-PROPS` `SLP_`, `TOOLS/FADE` `FAD_`,
`TOOLS/WARP` `WRP_`. `OUTPUT/THUMBS` `THM_`: every file thumbnail, `--thumbnail`.

**Origin point** (`TOOLS/ORIGIN` `ORG_`, `PLANS/ORIGIN-POINT.md`): what the arrow's handles, `VECA_about` and Edit > Transform's Scale / Rotate / Shear go round. One object: `VEC_O().og/gx/gy` (`draw:origin`), carried by `VEC_apply` / `VEC_apply_quad`; several objects and pixel layers: `ORG_K()`, keyed by selection + box. A new command that moves the selection through `VECA_apply` takes it along; one that writes `VEC_O` itself must call `VEC_apply`. The pad is `SBC_ORIGIN` (kind 6) in `GUI/SEL-BAR`. Dump `ORG`, helpers `QA/origin-lib.sh`.

## Rules

- The tracers are written from the papers. **Never read or port Potrace's code** (GPL).
- `native/stb_truetype.h` is vendored: see `DEV/UPSTREAM.md`.
- The toolbox icons (`direct-select`, `slice`, `transparency`, `warp`; DEFAULT + DARK) are Rick's own art.
- `CLAY_LN_MAX` is 64 lanes a layer, shared by code layers and vector keys.
- Frame commands call `VANM_frame_op` beside `CLIP_remap_all`; a new one must too, and the undo block of
  `VANM_snapshot$` stays the last thing in `ANIM_OPS_snapshot$`.

## Tests

- Pure BASIC: `QA/unit/vector-unit.bas`. Native: `g++ -O1 -Wall -Wextra -fsanitize=address,undefined
  DEV/vector/unit.cpp`. After a change to booleans, offsets or tracers also the fuzzers in `DEV/vector/`.
- GUI: `QA/tests/vector-*.sh`, `slice-tool.sh`, `slice-props.sh`, `slice-folders.sh`, `guides.sh`, `transparency-tool.sh`, `warp-tool.sh`, `file-thumbnails.sh`;
  helpers in `QA/vector-lib.sh`. Under Xvfb a press with Alt held never arrives: use `altdrag`.
- Slices + guides share one text (`SLC_text$`, chunk "SL03": export folder, `G v16 h40`, a line a slice with its folder) and one undo kind. Guides / rulers / snapping:
  `TOOLS/GUIDES` (`GDL_`, 3740-3759): `GDL_mouse%` runs in `MOUSE_should_skip_tool_actions%`, before every tool; `GDL_snap_px` (drawing tools' pixel, list `GDL_tool%`),
  `GDL_snap_edge%`, `GDL_snap_box` (Move, slices, `VECA_guides`), all after `GRID_snap_xy`. A new tool that places points goes in `GDL_tool%`.
- The Bezier tool's nodes are drawn by `BEZIER_overlay` with the vector marks (`VECD_mark_in`, `VECD_handle`), at screen size; its reach is in screen pixels.
- Dump lines: `VEC` / `VECO` / `VECD` / `VGR*` / `VMC` / `VANMO` / `VANMK` / `VFL*` / `VECP` / `VECAL` / `FADE` / `SLICE*` / `WARP*`.
