# Ch. 09  🪄 Custom Brushes & Drawer Panel

<!-- films: playlist 5 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLRGqrXK0_sLA" title="DRAW in detail 5: Brushes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 5: Brushes](https://www.youtube.com/playlist?list=PLRGqrXK0_sLA)
<!-- /films -->

> **What you'll learn:** How to capture, transform, recolor and stamp custom brushes; the 96-slot Drawer panel for brush / pattern / gradient libraries; and DRAW's dithering algorithms.

---

## Custom Brushes — Capture, Transform & Paint

<!-- films: 5.01 -->
<a href="https://youtu.be/5OdDxl6hnCc" title="Make a brush from your art"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Make a brush from your art](https://youtu.be/5OdDxl6hnCc)
<!-- /films -->

> 🎯 **Goal:** Create and use custom brushes.

A **custom brush** is any selection captured into the brush slot — DRAW remembers the pixels and treats them as the active stamp for every drawing tool that supports stamping.

### Capturing

Make a selection, then press `Ctrl+B` to capture it as a brush (or hold `B` while you make the selection). `Ctrl+B` again puts the brush away. Two **Select** menu commands make the selection from what is drawn:

- **From Current Layer** — only non-transparent pixels.
- **From Selected Layers** — union mask across the multi-selection.

Non-rectangular shapes are preserved via the alpha channel.

> 🎞️ **Brushes that move:** a brush can have a picture per frame (AnimBrush) or travel across the frames (Move Brush).
> Those, clips, the X-sheet, keyframe lanes and sound are in [Chapter 28 — Animation](28-animation.md).

### Transform controls

| Action | Key |
| --- | --- |
| Flip Horizontal | `Home` |
| Flip Vertical | `End` |
| Scale Up | `PgUp` |
| Scale Down | `PgDn` |
| Reset Scale | `/` |
| Rotate 90° | `>` / `<` |

### Modes that work *with* a custom brush

| Tool | Effect |
| --- | --- |
| Brush / Spray | Stamp the brush at every step. |
| Line / Rect / Ellipse / Polygon | Stamp along the geometry. |
| Fill | **Tiled fill** of the brush as a seamless pattern. |
| Eraser | Stamp transparency in the brush shape. |

### Recolor and outline modes

- **Recolor** (`F9`) — paints the brush in the current FG color, preserving its alpha.
- **Outline** (`Shift+O`) — adds a BG-colored outline around the brush silhouette.

### Export

`F12` exports the current brush as a standalone PNG (alpha preserved) — perfect for sharing brushes between projects.

> 🎨 **Try it — leaf scatter**
> 1. Draw a small 8×8 leaf on a transparent layer.
> 2. Marquee around it; capture as custom brush.
> 3. Switch to Spray, increase brush size, set FG to a green family.
> 4. Spray a tree's foliage onto a new layer in seconds.

<div class="page-break"></div>

## MyPaint Brushes — Natural Media

<!-- films: 5.05 -->
<a href="https://youtu.be/YVZNasHG7SM" title="Paint with MyPaint brushes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Paint with MyPaint brushes](https://youtu.be/YVZNasHG7SM)
<!-- /films -->

DRAW paints with **MyPaint's brush engine** (libmypaint 1.6.1, built in - nothing to install) and loads MyPaint's own `.myb` brush files: pencils, charcoal, inks, watercolours, smudge and blend brushes, airbrushes, knives. The brushes that come with MyPaint ship with DRAW, all seven sets (196 brushes, CC0 - free for any use): Classic, Deevad, Dieterle, Experimental, Kaerhon, Ramon and Tanda.

### Picking a brush

**Tools > MyPaint Brush** picks the tool and opens the **MyPaint Brushes** palette (also **View > Panels > MyPaint Brushes**). A **right-click** on its toolbox button shows or hides that palette, whichever tool is in use. It is a dock panel like the others: it docks in a column on the right, floats, tabs, or docks along the top or bottom.

- **`<` / `>`** (or the wheel over the top rows) step through the groups - MyPaint's own grouping, then **MY BRUSHES** (your own).
- **Click a brush** to use it; that picks the MyPaint tool too. The brush in use has a coloured frame; the row above the grid names the brush under the pointer.
- **The wheel over the grid** scrolls it.
- The size shown at the right of the **LOAD / SAVE** row is the brush's base radius (before pressure and speed change it).

### Painting

Paint with the left button in the **FG** colour, the right button in the **BG** colour. It paints into the current layer, one undo step per stroke.

- **A pen** gives the brush its pressure and tilt (after Pen Control's pressure curve). The mouse paints at half pressure, as in MyPaint - or at the **PRESSURE** you set in the MyPaint Brush Settings panel.
- **`[` / `]`** make the brush smaller / bigger while the MyPaint tool is active (steps of 0.2 in MyPaint's log radius, about 22%). **MyPaint Brush: Reset Size** in the command palette (`?`) goes back to the size the brush was made at.
- **Smudge and blend brushes** pick up the colours already in the layer.
- It honours the **selection**: a feathered or antialiased selection fades the paint at its edges. It also honours the layer's **alpha lock** (the alpha stays).

### MyPaint Brush Settings

**View > Panels > MyPaint Brush Settings** opens a panel for the brush in use, with the settings MyPaint's Freehand tool has. The stroke at the top is painted by the brush itself, so you see what a slider does before you paint. Drag a slider or type in the box beside it. A **yellow name** is a setting you changed; **double-click the name** for the brush's own value. The panel docks and floats like any other, and **SHOW IT ALONG THE BOTTOM** puts the settings side by side under the picture.

| Setting | What it changes |
|---|---|
| **SIZE** | The brush size, the same as `[` / `]` and the Brush Palette (the brush's radius over its own when Size From Brush Size is off) |
| **OPAQUE** | How much paint each dab puts down (0..2) |
| **SHARP** | The dab's edge, soft (0) to hard (1) |
| **GAIN** | How strongly pen pressure acts (-1.8..1.8) |
| **PIGMENT** | 1 mixes the colours like paint, 0 like light |
| **SMOOTH** | The stroke lags behind the pointer, evening out shaky lines (0..10) |
| **PRESSURE** | The pressure the **mouse** paints with, % (a pen uses its own) |
| **TWIST** | The pen's barrel rotation in degrees, for the brushes that read it |

OPAQUE to SMOOTH change the loaded brush only: picking another brush brings back its own values. **RESET** puts every slider back to the brush as it was made. **SAVE** keeps the brush with your values in **MY BRUSHES**.

Every slider in DRAW takes the same mouse controls: **the wheel** moves it 1 (**Shift**: 10), **a middle-click** or **a double-click** on it resets it, and **a double-click on its value** lets you type one.

### Loading and saving brushes

- **LOAD** (or **Tools > Load MyPaint Brush...**) opens any `.myb` file, for example a brush pack downloaded for MyPaint.
- **SAVE** (or **Tools > Save MyPaint Brush...**) writes the brush as it is now - its size included - into **MY BRUSHES**. DRAW paints a preview thumbnail for it (`<name>_prev.png` beside it), the way MyPaint's own brushes have one.
- **Your brushes live in** `MYPAINT-BRUSHES/` in DRAW's data folder (`./DRAW.run --dir-data` prints it). Any `.myb` you copy there shows up in MY BRUSHES.

### Settings (DRAW.cfg `[MYPAINT]`)

| Key | What it does |
|---|---|
| `MYPAINT_BRUSH` | The `.myb` in use (empty: Classic / pencil) |
| `MYPAINT_SIZE_FROM_BRUSH` | `TRUE` (default): the MyPaint brush is DRAW's brush size (its diameter, 1–101 px). `FALSE`: each brush keeps its own size (command *MyPaint Brush: Size From Brush Size*) |
| `MYPAINT_SIZE` | With `MYPAINT_SIZE_FROM_BRUSH=FALSE`: size offset in tenths of a log step, -40..40 (`[` / `]`) |
| `MYPAINT_PANEL` | The palette shows |
| `MYPAINT_SET` | The group the palette shows |
| `MYPAINT_CELL` | Thumbnail size in px, 24..128 |
| `MYPAINT_SETTINGS` | The MyPaint Brush Settings panel shows |
| `MYPAINT_MOUSE_PRESSURE` | The mouse's pressure, % (default 50) |
| `MYPAINT_TWIST` | The barrel rotation every stroke gets, degrees |
| `MYPAINT_PANEL_SCALE` | The palette's own Scale (0 = the UI Scale; 1 to 8 in half steps, e.g. `1.5`) |

---

## Brush Palette — Shapes and Sizes

**View > Panels > Brush Palette**, or a **right-click on the toolbox's Brush button**, opens (and closes) a dock panel for the brush that the **Brush**, **Eraser**, **Line** and shape tools paint with. It works in any dock shape - a narrow column, two columns, along the top or bottom, or floating. The grid of sizes wraps to the width it gets and scrolls in the height.

- **The shape chips** at the top: **ROUND**, **SQUARE**, and two **SLANT** nibs (`/` and `\`), calligraphy pens that make thick and thin lines depending on the stroke's direction.
- **SIZE** picks the size (1 to 101 px, as `[` / `]`). **SOFT** fades the edge over that much of the radius: 0 is hard, 100 is feathered all the way from the centre. Soft works on round and slant brushes; a square brush stays hard.
- **The grid** shows every size as it paints, in the current shape and softness. Click one to use it. The wheel over the grid scrolls it, or changes the size when every size already shows.
- The sliders take the universal mouse controls: the wheel (**Shift** for 10), a middle-click or a double-click to reset, a double-click on the value to type one.

DRAW.cfg `[BRUSH_PALETTE]`: `BRUSH_PANEL` (it shows), `BRUSH_PANEL_SCALE`, `BRUSH_PANEL_CELL` (thumbnail px, 16..64), `BRUSH_SOFT` (the softness, kept between runs). A `.draw` file remembers a slant shape.

## Drawer Panel — 96 Reusable Slots

<!-- films: 5.02 -->
<a href="https://youtu.be/_UqAoA5U9_g" title="Your brush drawer"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Your brush drawer](https://youtu.be/_UqAoA5U9_g)
<!-- /films -->

> 🎯 **Goal:** Organize and reuse brushes and patterns.

The **Drawer panel** is a docked grid of 96 slots per mode that hold reusable brushes, patterns, or gradients. Each slot is one click away from being the active stamp.

<div align="center">
  <img src="images/ch09-brush-sets.png" alt="Chapter 9 - Brush Sets" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

### Drawer modes

| Mode | Shortcut | Use for |
| --- | --- | --- |
| Brush | `F1` | Stamping and painting. |
| Gradient | `F2` | Color transitions for fills. |
| Pattern | `F3` | Seamless tiled fills. |

### Storing and managing slots

| Action | Result |
| --- | --- |
| `Shift`+Left-click an empty slot | Store the current brush there. |
| Right-click any slot | Context menu — load, save, clear, replace, export, etc. |
| Drag-and-drop slots | Reorder. |
| Drop image files onto the panel | Batch import as slot brushes. |

**Load an AnimBrush from a file.** **ANIM → AnimBrush → Load…** makes an AnimBrush from an
animated GIF or APNG (its frames, as a player shows them), a PNG or `.draw` with frames (its
cells), or a plain picture that is a row or column of squares (a strip). The cels are cropped
to the area anything is drawn in, keeping each cel's place. Drop such a file on a Drawer bin
and it lands there as an AnimBrush bin (the bin under the pointer if it is empty, else the
first free one; with **Settings → General → Drag + Drop → Bins** set to *Import to Dropped
Bin*, the bin under the pointer, replacing its brush); a picture without frames dropped on a
bin is an ordinary brush, as before.

**AnimBrush bins.** `Shift`+click a bin while you hold an AnimBrush and the bin keeps every
cel: it shows cel 1 with a small film-strip badge holding the cel count, and while you hover
it the bin plays (at the animation's FPS) - so does the Preview's Bin Quick Look. Click the
bin to get the AnimBrush back, cels and all. Dragging the bin moves its cels with it; storing
a plain brush over it makes it one picture again. AnimBrush bins are saved in `.dset` sets and
in `.draw` files; an older DRAW opens those with the bin's first cel only.

<div class="page-break"></div>

### `.dset` import / export

The drawer state can be saved as a `.dset` file and reloaded later — a clean way to share brush packs and pattern libraries between projects or with other artists. **Right-click a bin → Save Drawer Set** suggests your own sets folder (`DRAWER-SETS`): a set saved there is in the right-click menu's list and on the wheel from then on. The sets that come with DRAW are in `ASSETS/DSETS` (`BRUSHES`, `GRADIENTS` and `PATTERNS`).

DRAW 2.8 has **96 slots** per mode (earlier versions had 30). Sets and `.draw` files keep working both ways: an older DRAW opens a new file with its first 30 slots, and a new DRAW opens an old file with the slots after 30 empty.

### Mini palette

The Drawer can show a **mini palette** beside its bins for quick FG / BG selection (left / right click). It is **off by default**: turn it on in **Settings → Panels → Drawer → Mini Palette**. With it off, the bins take its space (more columns and rows). For a full swatch panel, see **View → Panels → Swatches**.

### Narrow and wide toolboxes

The drawer fits the toolbox column's width (drag the toolbox's inner edge, or
set its columns in a workspace):
- **Wider than the default 4 columns:** up to 6 bin columns, so fewer rows.
- **Without the mini palette** (the default): as many bin columns as fit the width, up to 6.
- **Narrow:** fewer bin columns. When even one bin can't sit beside the mini palette (if it's on), the palette moves under the bins.
- **Not every row fits:** **`Shift`+wheel** over the bins scrolls them. The plain wheel still switches `.dset` sets.
- **The bins fill the width:** they grow to span the drawer, so no strip is left at the right.
- **See a bin big:** hover it and the Preview panel shows it enlarged (Bin Quick Look, see Chapter 11).
- **Zoom:** **`Ctrl`+wheel** over the bins zooms them: wheel up gives fewer, bigger bins per row (down to 1), wheel down gives more, smaller ones (up to 12). DRAW remembers the zoom (`DRAWER_BIN_COLS` in DRAW.cfg). To go back to the automatic size, right-click a bin and choose **Bin Size: Auto**. Docked in a row along the top or bottom, the bins run across the row instead, so there `Ctrl`+wheel sets how many rows of bins fit the row's height: wheel down gives 2, 3… rows of smaller bins (up to 6), wheel up goes back to one row as tall as the row (`DRAWER_ROW_BIN_ROWS`). For bigger bins than that, drag the row's edge to make it taller.
- **Show only some kinds of bin:** right-click a bin. Under **Show** you can tick which kinds of bin the drawer shows. Patterns and gradients: **Any Colors** (colours of their own), **FG + Transparent**, **BG + Transparent** and **FG + BG** (opaque FG and BG). Brushes: **Static Brushes** and **Anim Brushes**. The menu stays open, so you can tick several in a row. A pattern with FG, BG and transparent pixels shows only while both FG + BG and FG + Transparent are ticked, so FG + BG on its own gives only fully opaque patterns. DRAW paints a one-colour pattern in the FG colour, so patterns never have the BG + Transparent kind (it's greyed out). While bins are hidden, dragging bins to reorder them is off. DRAW remembers the choice for each mode (`DRAWER_FILTER_BRUSHES` / `_PATTERNS` / `_GRADIENTS` in DRAW.cfg).
- **Jump to a set:** the same menu has a second column listing every set for the mode (the ones the wheel steps through), with a tick on the loaded one. It sits beside the menu, its top level with the menu's top and no taller than the menu; when there are more sets than fit, scroll it with the wheel or the **- More Above -** / **- More Below -** rows. It opens scrolled to the loaded set. Click one to load it; the menu stays open, so you can try one after another.

### Editing a pattern

<!-- films: 5.03 -->
<a href="https://youtu.be/wV4wPI67CaI" title="Patterns that repeat"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Patterns that repeat](https://youtu.be/wV4wPI67CaI)
<!-- /films -->

Right-click a pattern bin and choose **Edit Pattern…** (**New Pattern…** on an empty bin, which starts an 8×8 pattern). The pattern opens as a page of its own, zoomed in, with Tile Preview on, so you see it repeat and can paint across the edges. Every tool works on it. The picture you were working on is put aside and comes back when you finish, though its undo history does not come back with it.

- **Inks:** the FG and BG colours when you start are the pattern's two *inks*. Pixels painted in exactly those colours are FG ink and BG ink: when you later paint or fill with the pattern, FG ink takes the FG colour of the moment and BG ink the BG colour (or stays clear while the BG is transparent). Any other colour stays as it is, so a pattern can mix inks with fixed colours. Clear pixels stay clear.
- **The menu bar** shows the session's chips: **Pattern W×H** · **Inks** (the two ink colours; click to make them the FG and BG again after painting with another colour) · **Auto Inks** (for a pasted two-colour tile: its less used colour becomes the FG ink, the other the BG ink) · **Tile** (Tile Preview on / off) · **Done** · **Cancel**.
- **Done** (`Ctrl+Enter`, the chip, or the bin's right-click menu): the page's visible layers become the pattern, and your picture comes back. **Cancel** brings the picture back and leaves the bin as it was.
- To make patterns from a sheet of tiles: copy one tile, start a **New Pattern…**, paste it, crop the page to the tile with the Crop tool, then **Auto Inks** and **Done**.
- Opening or making another document during the session ends it; DRAW asks first if the picture you put aside had unsaved changes.

The inks are saved with the pattern in `.dset` sets and `.draw` files. An older DRAW reads such a pattern in the colours it was edited in.

### 1-bit patterns

Patterns can be stored with **opaque backgrounds** (1-bit black/white) so that flooding with a 1-bit pattern under a colored FG produces classic Aldus PageMaker / DPaint dither patterns. A pattern of one colour on clear, or of two colours, without inks of its own (see *Editing a pattern*) is read this way: its less used colour paints as the FG, the other as the BG.

### Paint modes

The drawer ties into three paint modes that affect Fill and Brush behaviour:

- **Normal** — solid current FG color.
- **Pattern** — tile the active drawer slot.
- **Gradient** — interpolate between palette stops via the active gradient slot.

### GRADIENT EDITOR

<!-- films: 5.04 -->
<a href="https://youtu.be/Ga1c2iNWcko" title="Gradients for painting"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Gradients for painting](https://youtu.be/Ga1c2iNWcko)
<!-- /films -->

Right-click a gradient bin and pick **EDIT GRADIENT...**. The gradient is at the left, its colors on a bar at the right.

- **Click the bar** to add a color (up to 16). **Drag** a mark to move it. **DELETE** (`Del`) takes the picked one away, **FLIP** turns the order round, **SPACE EVENLY** puts the same room between all of them.
- **IS**: a color of its **OWN**, or always the current **FG** or **BG**. The box beside it opens the color picker.
- **AT** is where the color is, **ALPHA** how solid it is, both 0 to 100 %: drag or type.
- **SHAPE**: eight, each shown with your colors. **DITHER** mixes the steps with one of DRAW's dithers; **STRENGTH** says how much.
- **OK** keeps it in the bin, **RESET** puts it back as it was when the window opened, **CANCEL** leaves the bin alone.

### Dithering algorithms

When painting gradients you can pick from ten:

- **Ordered** — Bayer 2×2, 4×4, 8×8, 16×16.
- **Blue Noise** — perceptually uniform.
- **Random**, **Clustered Dot**, **Halftone**, **Spiral** and **IGN** (interleaved gradient noise).

Effects that work on the whole picture, such as Posterize, also have error diffusion, 22 in all:

- **Floyd-Steinberg** — error diffusion.
- **Atkinson** — classic Mac dither.
- **Stucki** — heavier diffusion.
- **Jarvis**, **Burkes**, **Sierra** and others.

---

➡️ Next: [Chapter 10 — File I/O & Export](10-file-io.md)
