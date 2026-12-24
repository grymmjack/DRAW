# Working on several layers at once, Paste, Reselect

Mockup: https://claude.ai/artifact/69AcLPPr7WBwQMFsS6DLpM (2026-12-24)

## Built (branch `layers-paste-duplicate`)

- Paste (`Ctrl+V`, `Ctrl+Shift+V`): a new layer, in place, one undo. In place into the current layer: `Ctrl+Alt+V`. The lightbox still floats on the current layer.
- Duplicate: every selected layer, neighbours above the topmost, selected, one undo; no room for all = none, and it says so.
- Drag selected layers in the panel: neighbours where they land; on + duplicated, on the folder grouped, on X deleted. One undo each.

- `Alt` while dragging layers (before or after the press): copies at the drop line, yellow, + and the count (`LAYERS_duplicate_to`). `Alt`+click on a row still takes its color: the press waits (`LAYER_PANEL_alt_press%`). No loupe during a layer drag.
- Select > RESELECT (1415, `Ctrl+Alt+D`): the last whole selection, two deep, so it swaps (`RESEL_*` in `TOOLS/MARQUEE`). Pixel selections only, not a vector layer's objects.
- One change for every selected layer: eye, lock, blend (all follow the one clicked), opacity (equal = the value, different = relative, distance kept while the slider is held) (`LAYERS_shares%`, `LAYERS_user_opacity`). Not undone, as before. The layer bar's own eye and lock still mean all layers.

Tests: `reselect.sh`, `layer-drag-alt.sh`, `layer-share-props.sh`, `layer-drag-bunch.sh`, `layer-duplicate-multi.sh`, `paste-new-layer.sh`.

## After that, already planned

`PLANS/SNAPPING-AND-BRUSH-PAINT.md` part 3 (effect lanes), then part 4 (snapping bar).
