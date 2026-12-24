# Snapping bar, brush paint, fade per side, effect lanes

Mockup with questions: https://claude.ai/artifact/DG2Gvwe7nyvGuvurWafuAk (private). Rick answered 2026-12-24 (below). Built a part at a time, with a stop after each so Rick can try it.

## Agreed (2026-12-24)
- Snapping is a section in the bar left of the canvas: one button per snap and a master on / off.
- SNAP TO OBJECTS catches vector nodes, edges, centers and boxes, and the box round what is drawn on pixel layers.
- A small mark on the caught point, no guide lines. The user takes it or leaves it.
- The nearest snap wins; SNAP TO PIXELS is applied last.

## Asked for
- BRUSH in the PAINT list of FILL AND STROKE; fill and stroke with a brush, pattern or gradient each, with their own transforms. Works today through FROM: BRUSH, in tiles. New: a brush laid ALONG the line.
- Transparency for the fill and the stroke apart (today one fade for the object, `VEC_O().tg`).
- A mark beside the cursor of the Fill, Gradient and Transparency tools: a slanted line = stroke, a box = fill.
- Rick draws: `eb-snap`, `-grid`, `-guides`, `-slices`, `-objects`, `-pixels` (16x16), `cursor-on-stroke`, `cursor-on-fill` (about 7x7).
- Live effects panel: each effect's on / off, MIX and BLEND in its lane of the list (wheel works over them), only its own settings below; lanes dragged to reorder (today UP / DOWN only).

## Rick's answers (2026-12-24)
1. The snapping section goes at the bottom of the edit bar, under a divider.
2. In reach: the mark only; letting go takes it.
3. Reach is a number in Settings, 8 to start with.
4. A brush on a stroke: TILE and ALONG, both.
5. ALONG: the brush's size is its own SCALE, not the stroke's WIDTH.
6. ALONG: a brush always sits on each corner.
7. PAINT: BRUSH takes the current custom brush; clicking a Drawer brush swaps it.
8. The Fill and Transparency tools change the side under the pointer; BOTH / FILL / STROKE in Tool Options holds them to one.
9. Effect lanes: APPLY, SAVE STYLE and the rest stay at the bottom.
10. The brush in the object is a copy; editing the bin later changes nothing.
11. A turned brush follows the global anti-aliasing: on = smooth, off = hard pixels, no new colors.

## Order
1. Brush in the PAINT list, TILE / ALONG (GAP, FACING FOLLOW / UPRIGHT). Built 2026-12-24 (QA `vector-brush-paint.sh`), Rick to try. A corner's brush faces half way between its two sides. (Rick: yes, 2026-12-24)
2. Fade per side, the cursor marks, BOTH / FILL / STROKE. **Built 2026-12-24, Rick to try.** Nothing held = what is under the pointer; an object already faded as one, and a group, stay as one.
3. Effect lanes with drag to reorder. **Built 2026-12-24, Rick to try** (QA `layer-effects-lanes.sh`; the drag is the UX library's `reorder="NAME"`). In a narrow panel a lane has two lines: the name, then MIX and BLEND.
4. Snapping bar, SNAP TO OBJECTS, reach in Settings. **Built 2026-12-24, Rick to try** (QA `snap-objects.sh`, `snap-bar.sh`, `QA/unit/snap-unit.bas`). SNAP ANGLES is a switch of its own. Not snapped to objects: the Slice tool. An edit bar with its own saved order does not get the section by itself.
