# 3D layers

Spec: Rick's Claude Doc "3D layer" (2026-12-22), read 2026-12-23. Status: **built**, branch `layer-3d` is in main.
A staging tool, not a modeler: models come in, are placed, lit and seen by a camera, and come out as pixel art.

## What it is

- A code layer of kind `CLAY_KIND_3D` (5). Its source (`CLAY_VALS`: `R3D=` + text) is the scene: a `scene` line
  (camera, light around, pixel settings) and a `node` line a thing (model, light, pivot) with what differs
  from the defaults, keys as `key=frame,ease,nine numbers`.
- Models are kept by the hash of what they hold (`native/r3d.h` `r3d_keep` / `r3d_pack`), one copy however many
  use them; the `.draw` has the ones its scenes name, after the kinds in the `drCd` chunk (`L3D_chunk$`). An older
  DRAW reads the layer's pixels and stops before them.
- The file a model came from is remembered: when it changes, it is read again (the live link; bu1ld0r's EXPORT).

## Parts

| Part | Where |
|------|-------|
| Core: scene text, OBJ + MTL, glTF / GLB, shapes, boards, software renderer, bands, palette, dither, outline, picking, drags, keys | `native/r3d.h`, `DEV/3d/unit.cpp` |
| The layer: render, canvas as its view, G R S, undo, files, sheet, turntable, CLI, dump | `TOOLS/LAYER-3D` (`L3D_`, actions 3860-3899) |
| Its panel in LAYER PROPERTIES | `GUI/L3D-PROPS` (`L3P_`), `ASSETS/UI/layer-3d.html` |
| Tests | `layer-3d.sh`, `layer-3d-files.sh` |

## Decisions

- Software renderer: the same pixels on every system, works with no window, tests can compare it. A GL one would go
  behind `r3d_render` (D8); the sizes DRAW works at (320 x 200 and about) render in a few ms, so it has not been needed.
- The pointer: a drag moves over the ground (as the screen lies when the camera is level), a handle along one axis.
  Middle drag orbits, with Shift pans, the wheel goes nearer; Ctrl / Alt + wheel stay DRAW's.
- A thing with keys gets one at the frame it is moved in; a thing without stays the same in all frames.
- Vector layers as planes: BOARD makes a board of any layer (its opaque pixels, as thick as wanted), and any
  model can show a layer as its picture. Both follow the layer (at the next undo step, once a second at most).
- bu1ld0r: its exported `.obj` is read (a `.bld` finds it beside `models/`): its shapes and cuts are its own to
  build. Its protocol (`C0NSTRUCT0R.md`) needs the program running; a watched file does the same with nothing running.
- TEXTMODE: CONVERT TO > ANSI works on the layer as on any picture.

## Left out

Skinned / animated glTF, normal maps, shadows. glTF with Draco or KTX2 is refused with a message.
