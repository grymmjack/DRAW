# Working on several layers at once, Paste, Reselect

Mockup: https://claude.ai/artifact/69AcLPPr7WBwQMFsS6DLpM (2026-12-24)

## Built (branch `layers-paste-duplicate`)

- Paste (`Ctrl+V`, `Ctrl+Shift+V`): a new layer, in place, one undo. In place into the current layer: `Ctrl+Alt+V`. The lightbox still floats on the current layer.
- Duplicate: every selected layer, neighbours above the topmost, selected, one undo; no room for all = none, and it says so.
- Drag selected layers in the panel: neighbours where they land; on + duplicated, on the folder grouped, on X deleted. One undo each.

## Waiting for Rick's answers (questions on the mockup)

- `Alt` while dragging layers: copies at the drop line, a yellow line with + and the count.
- Select > RESELECT (`Ctrl+Alt+D` suggested): the last whole selection, with everything added and taken away.
- One change for every selected layer: blend mode, lock, visibility; opacity: equal = the same value, different = relative, all sliders move live.

## After that, already planned

`PLANS/SNAPPING-AND-BRUSH-PAINT.md` part 3 (effect lanes), then part 4 (snapping bar).
