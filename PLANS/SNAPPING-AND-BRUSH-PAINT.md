# Snapping bar, brush paint, fade per side, effect lanes

Mockup with questions: https://claude.ai/artifact/DG2Gvwe7nyvGuvurWafuAk (private). Nothing is built until Rick has answered.

## Agreed (2026-12-24)
- Snapping is a section in the bar left of the canvas: one button per snap and a master on / off.
- SNAP TO OBJECTS catches vector nodes, edges, centers and boxes, and the box round what is drawn on pixel layers.
- A small mark on the caught point, no guide lines. The user takes it or leaves it.
- The nearest snap wins; SNAP TO PIXELS is applied last.

## Asked for, waits for answers in the mockup
- BRUSH in the PAINT list of FILL AND STROKE; fill and stroke with a brush, pattern or gradient each, with their own transforms. Works today through FROM: BRUSH, in tiles. New: a brush laid ALONG the line.
- Transparency for the fill and the stroke apart (today one fade for the object, `VEC_O().tg`).
- A mark beside the cursor of the Fill, Gradient and Transparency tools: a slanted line = stroke, a box = fill.
- Rick draws: `eb-snap`, `-grid`, `-guides`, `-slices`, `-objects`, `-pixels` (16x16), `cursor-on-stroke`, `cursor-on-fill` (about 7x7).
- Live effects panel: each effect's on / off, MIX and BLEND in its lane of the list (wheel works over them), only its own settings below; lanes dragged to reorder (today UP / DOWN only).
