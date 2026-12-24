# Origin point for the transform handles

Asked for by Rick, 2026-12-24, and built that day after the mockup (https://claude.ai/artifact/BRGCTtQHmc5CS8DdPM9EUt, private). Code: `TOOLS/ORIGIN` (`ORG_`). QA: `vector-origin.sh`, `transform-origin.sh`, `QA/unit/vector-unit.bas`.

## Asked for
- An origin point on the vector transforms (the Move tool's scale handles and its rotate / skew handles).
- Snaps to the center and the corners and sides: TL, T, TR, L, C, R, BL, B, BR. Can be dragged anywhere.
- It is remembered. Starts at the center; dragging it back to the center resets it.

## How it works
- Each object and group keeps its own, in the object's own space, so moves, turns and scales carry it. At the center = none stored. Saved in the .draw, moving it is one undo step.
- `Ctrl+Shift` ignores the nine spots. Origin on the side being scaled: the opposite side holds, as now.
- Too small an object: no ring, only the nine buttons.

## Rick's answers
1. Scaling and skewing go round it as soon as it is moved; at the center the opposite side holds.
2. Several objects: one origin for the selection, starting at the center; each object keeps its own.
3. Flip, Rotate 90, Half and 2x go round it too.
4. The nine buttons are in the Move tool's Tool Options.
5. The ring shows with rotate + skew; with scale once it is moved. (Changed by Rick after trying it, 2026-12-24: always, with scale in the middle too.)
6. Scale / Rotate / Shear of Edit > Transform get the same, pixel layers too.
7. Built before fade per side, the effect lanes and the snapping bar.

## How it is kept
- One object or group: `VEC_O().og / gx / gy`, `draw:origin` in the layer's SVG. `VEC_apply` carries it.
- Several objects, and a pixel layer: `ORG_K()`, found by what is selected and its box, so an undo finds the old one. Until DRAW quits; not in the file, not an undo step.
