# 3D layers (`TOOLS/LAYER-3D` `L3D_`, actions 3860-3914; manual Ch. 25)

A code layer of kind `CLAY_KIND_3D` (5) whose source is a text scene (`scene` / `node` lines). Plan:
`PLANS/LAYER-3D.md`. The code-layer rules in `draw-code-layers.md` hold here too.

- **Core** `native/r3d.h` (`r3d_`): OBJ + MTL, glTF / GLB, shapes, boards from layers, keys, picking, the software
  renderer with bands / palette / dither / outline. Unit `DEV/3d/unit.cpp`.
- **Glue** `TOOLS/LAYER-3D`: the canvas pointer, G R S, camera, undo, files watched, sheet, turntable, `--model` /
  `--3d-set`.
- **Panel** `GUI/L3D-PROPS` (`L3P_`, `ASSETS/UI/layer-3d.html`).
- Models are kept in the `drCd` chunk, by hash.
- Dump `L3D` / `L3DC` / `L3DN`. QA `layer-3d.sh`, `layer-3d-files.sh`. Samples: `DEV/3d/samples.py`.
