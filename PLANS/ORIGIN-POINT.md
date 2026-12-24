# Origin point for the transform handles

Asked for by Rick, 2026-12-24. Not built: mockup with 7 questions at https://claude.ai/artifact/BRGCTtQHmc5CS8DdPM9EUt (private), waiting for the answers.

## Asked for
- An origin point on the vector transforms (the Move tool's scale handles and its rotate / skew handles).
- Snaps to the center and the corners and sides: TL, T, TR, L, C, R, BL, B, BR. Can be dragged anywhere.
- It is remembered. Starts at the center; dragging it back to the center resets it.

## Proposed (in the mockup)
- Each object and group keeps its own, in the object's own space, so moves, turns and scales carry it. At the center = none stored. Saved in the .draw, moving it is one undo step.
- `Ctrl+Shift` ignores the nine spots. Origin on the side being scaled: the opposite side holds, as now.
- Too small an object: no ring, only the nine buttons.

## Today
`VECA_box_drag%` (`TOOLS/VECTOR-ARROW.BM`): rotate about the box's middle, scale from the opposite side (`Alt`: the middle), skew with the opposite side held. `VECA_about` = flip / rotate 90 / half / 2x.
