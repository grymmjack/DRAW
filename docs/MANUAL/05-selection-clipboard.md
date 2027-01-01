# Ch. 05  ✂️ Selection & Clipboard

<!-- films: playlist 4 1 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLMPCWAELh23Y" title="DRAW in detail 4: Layers and selections"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 4: Layers and selections](https://www.youtube.com/playlist?list=PLMPCWAELh23Y) · <a href="https://www.youtube.com/playlist?list=PLBYvy-MhhJy0" title="DRAW Basics"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW Basics](https://www.youtube.com/playlist?list=PLBYvy-MhhJy0)
<!-- /films -->

> **What you'll learn:** Every selection tool DRAW offers, how selections clip drawing tools, the full clipboard vocabulary, and the Stroke Selection effect.

---

## Selection Tools — Marquee, Freehand & Wand

<!-- films: 12 -->
<a href="https://youtu.be/ALnDjmroHhY" title="Selecting, boxes and lassos"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Selecting, boxes and lassos](https://youtu.be/ALnDjmroHhY)
<!-- /films -->

> 🎯 **Goal:** Select regions for editing and manipulation.

A selection in DRAW does two things at once: it defines a region for clipboard operations, and it **clips every drawing tool** so paint only lands inside the marching-ants outline. That goes for a custom brush too.

Hard to see on your picture? **Settings → GRID & GUIDES → SELECTION OUTLINE** gives the marching ants your own two colors and a width of 1, 2 or 3 px. They always lie outside the selected pixels.

### Marquee variants

| Variant | Icon | What it does |
| --- | :---: | --- |
| Rectangle | ![marquee-rect](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/marquee-rect.png) | Drag to draw a rectangular selection. |
| Ellipse | ![marquee-ellipse](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/marquee-ellipse.png) | Oval / circular selection area. |
| Freehand | ![marquee-freehand](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/marquee-freehand.png) | Draw the selection boundary by hand. |
| Polygon | ![marquee-poly](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/marquee-poly.png) | Click each vertex; close by clicking the first one again, or with a right-click. |
| Magic Wand | ![marquee-wand](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/marquee-wand.png) | Click to select contiguous same-color pixels. |

The shared modifier vocabulary works across **every** selection tool:

- **`Shift`+drag/click** — *add* to the existing selection (union).
- **`Alt`+drag/click** — *subtract* from the existing selection.
- **`Shift+Alt`+drag/click** — *intersect*: keep only where the old and new selections overlap.

**Drag inside the selection** to move it, or nudge it with the **arrow keys** (1 pixel, 10 with `Shift`). Only the selection moves, not the picture. This works for any shape, also one put together from several pieces. A plain box has **resize handles** on its edges too.

### Tool Options (the Selection Bar)

Pick any selection tool and **Tool Options** (Ch. 02, *Tool Options*) shows the selection tools' options in its row above the canvas (the canvas stays where it is). Turn it off with **View → Panels → Tool Options**. Like any dock panel you can drag it into a column, where its controls wrap into more lines. Every value is saved in `DRAW.cfg` (`[SELECTION]` section).

| Group | Shown with | Controls |
| --- | --- | --- |
| Mode | every selection tool | **REPLACE / ADD / SUBTRACT / INTERSECT** — what a plain drag or click does. `Shift`, `Alt` and `Shift+Alt` still win while you hold them. |
| Feather | every selection tool | **FEATHER** slider (0–64 px): each new selection comes out with a soft edge that wide. **APPLY** feathers the current selection instead. |
| Wand | Magic Wand | **TOLERANCE** (0–255, how far a colour may be from the clicked one), **CONTIGUOUS** (off = every matching pixel on the layer), **SAMPLE MERGED** (match the visible image, not the layer), **AA EDGE** (soften the wand's edge). |
| Shape | Rectangle, Ellipse | **FREE / RATIO / SIZE** with **W** and **H**: RATIO keeps the W:H proportion, SIZE makes a box exactly W×H pixels. **FROM CENTER** draws from the press point outward (`Ctrl` flips it while held). |
| Path | Freehand, Polygon | **SMOOTH PATH** (0–4): rounds the outline before it becomes a selection. |
| Modify | every selection tool | **AMOUNT** slider (1–64 px) with **GROW**, **SHRINK** and **SMOOTH**, plus **INVERT** and **DESELECT**. |

**Soft selections.** A feathered (or antialiased) selection is partly selected along its edge. Everything that uses the selection honours that: painting, filling, the shape tools, `Delete`, cut / copy / paste, Move, Transform, image adjustments and effects, and Export Selection fade out across the edge instead of stopping at a hard line. With feather 0 and antialiasing off a selection is hard-edged, exactly as before — the pixel-art default.

<div class="page-break"></div>

### Magic Wand specials

<!-- films: 4.01 -->
<a href="https://youtu.be/kzD311x6kXI" title="The magic wand"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[The magic wand](https://youtu.be/kzD311x6kXI)
<!-- /films -->

- `Shift+Click` — add to selection.
- `Alt+Click` — subtract.
- **Hold `F` and click** — instant flood fill with FG, no selection step. This works on the current layer.
- **Hold `E` and click** — instant erase to transparent. This works on the current layer.
- **Hold `W` and click** — select that color everywhere on the current layer, touching or not. `Shift+W` and click does it on the merged picture of all visible layers.

### Selection commands

<!-- films: 4.02 -->
<a href="https://youtu.be/zMirnzTLIVM" title="Soft edges and outlines"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Soft edges and outlines](https://youtu.be/zMirnzTLIVM)
<!-- /films -->

| Command | Shortcut |
| --- | --- |
| Select All | `Ctrl+A` |
| Deselect | `Ctrl+D` |
| Reselect | `Ctrl+Alt+D` |
| Invert Selection | `Ctrl+Shift+I` |
| Expand / Contract | Select menu, or hold `M` and press `=` / `-` |
| Grow / Shrink / Feather / Smooth Selection | Select menu (by the Selection Bar's AMOUNT / FEATHER) |
| Selection from current layer | (non-transparent pixels) |
| Selection from selected layers | union mask |

**Reselect** brings back the last selection that went away, whole, with everything you had added and taken away. It doesn't matter how you lost it: Deselect, a click outside, a new selection or a paste. Press it again and it swaps with the one before.

<div class="page-break"></div>

## Copy, Cut, Paste & Clipboard Power

<!-- films: 13 -->
<a href="https://youtu.be/HX9tFjezWao" title="Copy, cut and paste"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Copy, cut and paste](https://youtu.be/HX9tFjezWao)
<!-- /films -->

> 🎯 **Goal:** Master clipboard operations.

DRAW has more clipboard verbs than most editors because it cares about both layer-aware and pixel-aware semantics:

| Action | Shortcut | Notes |
| --- | --- | --- |
| Copy | `Ctrl+C` | Selection → clipboard. |
| Cut | `Ctrl+X` | Copy + clear. |
| Paste | `Ctrl+V` | Puts the copy on a **new layer**, exactly where it was copied from, with the Move tool in hand. With a selection somewhere else, its top left goes on the selection's. One undo removes the layer. In the animation lightbox it floats on the current layer instead. |
| Paste in Place | `Ctrl+Alt+V` | Floats the copy on the **current** layer at its original position, so it becomes part of that layer when you deselect, switch tool or press `Enter`. |
| Copy Merged | `Ctrl+Shift+C` | Copies the visible composite, not just the active layer. |
| Copy to New Layer | `Ctrl+Alt+C` | One-step "duplicate selection onto a new layer above". |
| Cut to New Layer | `Ctrl+Alt+X` | Same, but removes from the source. |
| Paste from OS Clipboard | `Ctrl+Shift+V` | Brings in any image you copied from another application, on a new layer. With a selection its top left goes on the selection's; without one it lands in the middle of what you see. |
| Clear / Erase | `Ctrl+E` or `Delete` | Clears the selection (or the whole layer if no selection — no prompt). |

<div class="page-break"></div>

### Stroke Selection

`Edit → Stroke Selection` draws a line along the selection's edge. The stroke shows on the canvas while the window is open:

- **COLOR**: FG, BG, **ERASE** (takes pixels away), or the fourth box for any color.
- **WHERE**: OUTSIDE, ON or INSIDE the edge.
- **WIDTH**: 1 to 32 pixels. It starts at your brush size.

OK is one undo step. CANCEL (or `Esc`) leaves the picture as it was.

This is the cleanest way to outline finished sprites in a uniform thickness.

<div align="center">
  <img src="images/ch05-stroke-selection.png" alt="Chapter 5 - Stroke Selection" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

---

➡️ Next: [Chapter 6 — Transforms & Image Adjustments](06-transforms-adjustments.md)
