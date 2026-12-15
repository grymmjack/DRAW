# Ch. 04  📚 Layer System Deep Dive

> **What you'll learn:** How to use DRAW's 64-layer system, opacity and visibility, the 19 blend modes, layer groups, multi-layer selection, alignment, and the unique **symbol layer** system for repeated artwork.

---

## Layer Basics — Create, Delete & Reorder

> 🎯 **Goal:** Work with multiple layers.

DRAW supports up to **64 layers** per canvas. The Layer Panel on the right lists every layer top-to-bottom in render order — top of the list is on top of the canvas.

| Action | Shortcut |
| --- | --- |
| New Layer | `Ctrl+Shift+N` |
| Duplicate Layer | `Ctrl+Shift+D` |
| Delete Layer | `Ctrl+Shift+Delete` |
| Move Up / Down in stack | `Ctrl+PgUp` / `Ctrl+PgDn` |
| Move to top / bottom | `Ctrl+Shift+]` / `Ctrl+Shift+[` |
| Rename | Right-click → Rename |

You can also **drag a layer row** with the left mouse button to reorder. **Right-click** any layer for the full context menu (rename, duplicate, delete, group, blend mode, etc.).

> 🎨 **Try it — multi-layer sprite**
> 1. Layer 1: scene/background.
> 2. Layer 2: character outline.
> 3. Layer 3: character base colors (with Opacity Lock — see below).
> 4. Layer 4: highlights and effects.

<div class="page-break"></div>

## Opacity, Visibility & Opacity Lock

> 🎯 **Goal:** Control transparency and protect existing pixels.

Each layer row has three persistent controls:

- **Eye icon** — toggle visibility. **Alt+Click the eye** for **Solo mode**: hide every other layer. Drag horizontally across multiple eye icons to sweep the visibility state.
- **Opacity bar** — drag, or hover and use the mouse wheel, for 0–100%.
- **Lock icon** — **Opacity Lock**. When enabled, drawing tools can only modify pixels that are *already opaque*. Perfect for recoloring within a finalized silhouette without bleeding outside.

> 🎨 **Try it — opacity-locked recolor**
> 1. Draw a character on one layer (transparent background).
> 2. Toggle the lock icon on that layer.
> 3. Take a giant brush and slosh new color over the whole canvas. Notice it only paints inside the silhouette.

### The layer bar

A bar under the panel's title holds the controls for the **current layer**, and two for **all layers**:

- **Blend mode** (the dropdown) — click for the list of blend modes, or use the mouse wheel on it to step through them.
- **Eye** — hide every visible layer. Click it again to show those same layers again; a layer you had hidden before stays hidden.
- **Lock** — Opacity Lock on every layer but the current one, so nothing else can be painted by accident. Click it again to unlock all layers.
- **Opacity** (the slider) — click or drag along it, use the mouse wheel on it, or point at it and press `1` … `9`, `0` for 10 % … 100 % (anywhere else those keys set the paint opacity).

**Right-click the bar** to put it **at the bottom** (over the buttons), back **at the top**, or **hide** it. With the bar hidden, the layer's right-click menu ends with **Show Layer Bar**. It is also in **Settings → Panels → Layer Bar**, and `LAYER_PANEL_BAR=TOP|BOTTOM|OFF` in `DRAW.cfg`. The Command Palette has **Layer Opacity −10 % / +10 %**, **Show / Hide All Layers** and **Lock All Layers but the Current One / Unlock All**, to put on keys of your own.

### Layer thumbnails

**Settings → Panels → Thumbnails** puts a small picture of each layer before its name: **Off**, **Tiny** (16 px), **Small** (32 px) or **Medium** (48 px). The rows grow to fit. In an animation a thumbnail shows the current frame. Two more settings sit under it:

- **Thumbnail Shows** — **Content** (the default) zooms in on what's on the layer: the box round its non-transparent pixels, so a small logo on a big canvas is still easy to see. An empty layer shows just the checkerboard. **Canvas** shows the whole canvas, the same framing for every layer.
- **Min Crop (px)** — for Content, the smallest area a thumbnail shows, in canvas pixels each way (default 16). It caps the zoom, so a single dot stays a dot instead of filling the thumbnail. Set it to 1 for no limit.

**Right-click a thumbnail** for the same choices in place: **Tiny**, **Small** or **Medium** (the current size is checked), **Show Content** or **Show Canvas**, and **Hide Thumbnails**. With thumbnails off, the layer's right-click menu ends with **Show Thumbnails** (Small). A pick is saved like the setting.

**Selections from thumbnails.** `Ctrl`+click a layer's thumbnail and the selection becomes that layer's pixels, without changing the current layer (the same as **Selection from Layer**). `Ctrl+Shift`+click another layer's thumbnail to add its pixels. `Ctrl+Shift`+click a layer that is already in to take its pixels out again: where another layer in the selection has pixels too, those stay selected. `Ctrl+Shift`+click a thumbnail on a selection made some other way (a marquee, Select All) to add to it.

In `DRAW.cfg`: `LAYER_THUMBNAILS=OFF|TINY|SMALL|MEDIUM`, `LAYER_THUMBNAIL_FIT=CONTENT|CANVAS`, `LAYER_THUMBNAIL_MIN_CROP=16`.

<div class="page-break"></div>

## Blend Modes — All 19 Explained

> 🎯 **Goal:** Use blend modes creatively.

A layer's blend mode determines how its pixels combine with the composite below it. DRAW implements all the modes you would expect from a modern raster editor:

| Family | Modes |
| --- | --- |
| **Basic** | Normal · Multiply · Screen · Overlay |
| **Math** | Add (Linear Dodge) · Subtract · Difference |
| **Comparison** | Darken · Lighten |
| **Dodge / Burn** | Color Dodge · Color Burn |
| **Light** | Hard Light · Soft Light · Vivid Light · Linear Light · Pin Light |
| **Color / Difference variants** | Exclusion · Color · Luminosity |
| **Group only** | Pass Through (Chapter 4 / EP15) |

Common pairings:

- **Multiply** — for shadows and ambient occlusion. Multiplying any color by a darker color produces a richer darker color.
- **Screen / Add** — for highlights, glow, fire and lights. Screen is the gentler companion; Add can blow out very quickly.
- **Overlay** — for contrast and saturation boost passes.
- **Color** — apply hue and saturation while preserving the underlying luminosity. The classic photograph-tinting trick.
- **Luminosity** — the inverse: apply brightness while preserving the underlying color.

To cycle a layer's blend mode without opening the dropdown, **`Shift`+Right-click** on the layer row.

> 🎨 **Try it — three-layer lighting study**
> 1. Base sprite on layer 1, Normal mode.
> 2. Layer 2: Multiply mode, paint cool desaturated tones for shadows.
> 3. Layer 3: Screen (or Add) mode, paint warm highlights.

<div class="page-break"></div>

## Layer Groups, Symbols & Advanced Operations

> 🎯 **Goal:** Organize complex artwork.

### Groups

| Action | Shortcut |
| --- | --- |
| Create empty group | `Ctrl+G` |
| Group selected layers | `Ctrl+Shift+G` |
| Ungroup | `Ctrl+Shift+U` |

Groups can be nested arbitrarily and use a special **Pass Through** blend mode that lets each child blend naturally with what's below the group.

### Merge operations

- **Merge Down** — `Ctrl+Alt+E`
- **Merge Visible** — `Ctrl+Alt+Shift+E`
- **Merge Selected** — fold a multi-selection into one layer.
- **Merge Group to Single Layer** — flatten a group while preserving its visual result.

### Multi-layer selection

`Ctrl+Click` toggles individual selection. `Shift+Click` also works like `Ctrl` because Mac users need that. Once multiple layers are selected, every relevant operation — clear, fill, flip, scale, rotate — runs against the whole selection. There is also `Select All in Group`.

### Alignment & distribution

DRAW provides nine alignment commands (Left/Center/Right × Top/Middle/Bottom) and two distribution commands (horizontal, vertical). Combined with multi-layer selection, this is the fastest way to lay out drawn objects in pleasing ways.

<div class="page-break"></div>

### Symbol Layers

A **Symbol Parent** layer can have one or more **Symbol Children**. Drawing on the parent automatically syncs to every child — but each child can be **independently scaled and repositioned**. Use this for repeated elements like coins, enemies, tiles, or recurring UI components.

When you finish a child or want to have a child no longer inherit changes from it's parent:

- **Rasterize** — bake the child into a normal pixel layer (severs the link permanently).
- **Detach** — break the sync but keep the child as an independent layer.

Create them via `Layer → New Symbol Layer` or `Layer → Convert to Symbol`.

<div align="center">
  <img src="images/ch04-symbol-layers.png" alt="Chapter 4 - Symbol Layers" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

### Code Layers

A **code layer** is a layer whose picture is drawn by a small QB64-PE program — a `.DRAW.BAS` file. DRAW compiles the program, runs it, and puts the PNG it writes on the layer. Change the program, save it, and the layer redraws itself. Plasma, starfields, fractals, mazes, clocks: anything you can program, you can layer.

**Making one**

- `Layer → New Code Layer...` — pick a `.draw.bas` file, or type a new name: DRAW writes a starter program from its template and opens it in your editor.
- **Drag** a `.draw.bas` file onto the canvas — it becomes a code layer in the open picture.
- `File → Open` a `.draw.bas` file — a new picture, sized by the file's `'$DRAW:SIZE` line (or your New Image default), with the code layer on it.
- `File → Import Image` a `.draw.bas` file — a code layer in the open picture.

DRAW ships a set of examples in `SAMPLES/CODE-LAYERS` — PLASMA, STARFIELD, MANDELBROT, MAZE, SUNSET, CLOCK and DRAW-VARS (which prints every value DRAW hands the program). Open one to see how they work.

**The code button**

A code layer has a button on its row. Click it to recompile and redraw. While the program runs the button turns; a red button means it failed — hover it for the first error. A third look means it has not been compiled on this computer yet (no cache) — the picture is the one saved with the file.

**Right-click menu** (also in the `Layer` menu, for the current layer)

- **Edit Source** — opens the program in your editor (Settings → CODE → Text Editor: the system's, VS Code, the QB64-PE IDE or any program).
- **Refresh Cache** — recompile and redraw.
- **Show Compile Log** — the compiler's and the program's output, the last failure on top, in a window you can move, resize and scroll.
- **Rasterize Code Layer** — turn it into an ordinary picture layer you can paint on (undoable).
- **Embed Source** — keep a copy of the program inside the `.draw` file, so the picture still works if the `.draw.bas` file is moved or lost.

**What a program gets**

The program's command line holds the PNG file to write and the canvas width and height. Every other DRAW value — grid size, colours, layer position, document name and more — is in an environment variable `DRAW_<NAME>`; the list, with a description of each, is in Settings → CODE → VARS, and `ASSETS/CODE/DRAW-LAYER.BI` reads them all for you.

**Inputs — the Layer Properties panel**

A program can ask for its own settings: each `'$UX:INPUT` line (`'$UX:INPUT SPEED RANGE 0 4 1 0.1 "SPEED"`) becomes a slider, check box, choice, colour or text box in the **Layer Properties** panel, under the Layers panel while a code layer is current (`View → Panels → Layer Properties`). Change one and the layer redraws with it, without compiling again; the program reads it as `DRAW_<NAME>`. The values are saved in the `.draw`, every change is one undo step, and right-clicking the panel saves and loads **presets** (one named DEFAULT gives a new layer its first values). PLASMA and SUNSET have inputs. Details: [Chapter 23 — Inputs](23-code-layers.md#inputs-the-layer-properties-panel).

**Directives** — comment lines at the top of the program:

| Line | Means |
|------|-------|
| `'$DRAW:LAYER` | Required: this file is a code layer. |
| `'$DRAW:SIZE 320 200` | The canvas size when the file is opened on its own. |
| `'$DRAW:REFRESH AUTO` | When to redraw: `MANUAL` (button only), `AUTO` (when the file changes), `EVERY 5` (every 5 seconds). |
| `'$DRAW:EMBED AUTO` | Whether to keep a copy in the `.draw`: `MANUAL`, `AUTO`, `SIZE < 64 KB`, `NETWORK`. |
| `'$DRAW:OVERRIDES DENY` | Also locks the layer's own Embed Source toggle (the default is `ALLOW`). |

A file's own lines always beat Settings → CODE; settings fill in whatever the file leaves out.

If a file is not a valid code layer, DRAW says what is missing and offers **Add to Source**, which adds the lines it needs.

**Things to know**

- **A code layer is read-only.** Brushes, moves, flips, effects and pastes leave it alone and the status bar says why. Rasterize it to paint on it.
- **Trust.** A code layer is a program. When you open a `.draw` whose code layers have not run on this computer, DRAW asks once: **Run**, or **Not Now** (the pictures they were saved with stay, and nothing runs until you click a code button).
- Resizing the canvas redraws every code layer at the new size.
- You need QB64-PE installed. DRAW looks for it in the usual places; set it in Settings → CODE → Compiler if it says it cannot find it.

The whole story — writing programs, every value DRAW passes, refresh, saving, editors, the compile log, troubleshooting — is in **[Chapter 23 — Code Layers](23-code-layers.md)**.

---

➡️ Next: [Chapter 5 — Selection & Clipboard](05-selection-clipboard.md)
