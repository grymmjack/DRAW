# Ch. 02  🖌️ Core Drawing Fundamentals

<!-- films: playlist 2 1 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLLKJWRBbI6b0" title="DRAW in detail 2: Drawing"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 2: Drawing](https://www.youtube.com/playlist?list=PLLKJWRBbI6b0) · <a href="https://www.youtube.com/playlist?list=PLBYvy-MhhJy0" title="DRAW Basics"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW Basics](https://www.youtube.com/playlist?list=PLBYvy-MhhJy0)
<!-- /films -->

> **What you'll learn:** Free-hand brushwork, geometric shapes, polygons, the flood-fill tool, the spray can, and the eraser — the seven tools that account for 90% of pixel art.

---

## Tool Options

<!-- films: 2.01 -->
<a href="https://youtu.be/K75JIg1Mvhk" title="Tool Options"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Tool Options](https://youtu.be/K75JIg1Mvhk)
<!-- /films -->

**Tool Options** is the bar of settings for the tool in your hand. It sits in a row above the canvas and changes when you change tools. The space stays reserved, so picking a tool never moves the canvas. Turn it off with **View → Panels → Tool Options**.

- **Sliders** take the same input everywhere: **drag** or **click** the track, turn the **wheel** over it (`Shift` = ×10), **double-click the value** to type one, and **middle-click** (or double-click the track) to reset it. The **large tick** in the track is that default, and the knob has a dark line while it stands on it. Sliders with few steps show a **small tick** for each. Where values go below 0, the filled part starts at the default. What the ticks look like, and whether they show at all, is up to you (Chapter 12, CONTROLS).
- **Values stick.** What you set on the bar is what the next stroke or shape starts with. Keys pressed while you drag (arrow keys, digits) change only the shape you are drawing.
- **Docking.** It is a normal dock panel. Drag its handle to a column on the left or right, a row along the top or bottom, or let it float. In a narrow place its controls wrap into more lines, and the bar is always exactly as tall as its lines. If it is ever given less height than it needs, turn the wheel over it (away from a slider) to scroll it. Right-click the handle for its own **Scale**.
- **The text tool's options are the Text Bar.** It shows in the same place, moves with Tool Options and shares its Scale.

| Tool | On the bar |
| --- | --- |
| Brush, Dot | SIZE (px), SHAPE (round / square / `/` / `\`), SOFT (round and slant nibs), OPACITY, PIXEL PERFECT / AA, SYMMETRY (off / H / V / both). Brush also has **MIX** (the pigment mix brush) with SMUDGE / LENGTH / RADIUS, and **TILE** (pattern tile view, canvases up to 512×512). |
| Eraser | The painting set, plus **ALL LAYERS**: erase every visible layer under the brush without holding `Shift`. With it on, `Shift` erases the current layer only. |
| Spray | The painting set (AA reads AIRBRUSH), plus **SPREAD** and **DENSITY** (% of what the size gives), and **FLOW** with the airbrush. |
| Line | The painting set, START / END caps (none / arrow / cube / dot), SPOKES, angle SNAP 15 / 30 / 45 / 90 / PIXEL (for `Ctrl+Shift`). |
| Rectangle, Ellipse | The painting set, plus DIVIDE \| / DIVIDE − (rectangle) or SLICES / RINGS (ellipse). |
| Polygon, Bezier | The painting set, angle SNAP, FINISH / CANCEL (polygon), HANDLES / COMMIT / CANCEL (bezier). |
| Smart Shapes | The KIND chips (pick any of the ten shapes), **OUTLINE / FILLED** (right-drag draws the other one), then every option of that shape: polygon SIDES / DEPTH / SNAP / LOCK, pie SLICES / HOLE, RADIUS, tab FLAT side, pill ROUND / SEGMENTS, pac-man MOUTH / HOLE, dice D4–D30 with DEPTH / TILT / TURN and the LIGHT angle / height / power, bevel BEVEL / BORDER / INNER / OUTER, arrow STEM / HEAD / FLARE / THICK, 3D text THICK and DEPTH / TILT / TURN. |
| Fill | SAMPLE: LAYER / MERGED / ALL LAYERS / REPLACE ALL. **TOLERANCE** (0 = exact colour) and **CONTIGUOUS** (off = every matching pixel on the layer). STYLE: SOLID / BANDS (a banded gradient: press and drag). GRID CELL, ADJUST (Fill Adjust), and the gradient BLEND space (SRGB / OKLAB / LINEAR / PIGMENT). |
| Picker | SAMPLE: MERGED / LAYER / REFERENCE, AREA 1 / 3×3 / 5×5 (the average of the pixels round the point), LOUPE zoom. |
| MyPaint | SIZE (DRAW's brush size, or the brush's own when **SIZE = BRUSH** is off), OPAQUE, PRESSURE (the mouse's), TWIST, and buttons for the BRUSHES palette and the full SETTINGS panel. |
| Move | FLIP H / V, ROTATE CCW / CW, SCALE 50% / 2X — the selection, or the layer. While a **transform** is up (any tool): APPLY / CANCEL. |
| Crop | W / H of the crop box, APPLY / CANCEL, TRIM (to the artwork), WHOLE IMAGE (box the whole canvas). |
| Retouch tools | MODE, the brush, what each tool needs, STRENGTH, ADDS UP, COLORS, PREVIEW: see [Retouch Tools](#retouch-tools). |
| Zoom, Pan | ZOOM − / +, 100%, FIT, CENTER. |
| Marquee, Lasso, Polygon Lasso, Magic Wand | The selection options — see Ch. 05, *Tool Options (the Selection Bar)*. |
| Text | The Text Bar — see Ch. 07. |

The values that belong to your setup (fill sample / tolerance / contiguous, spray spread / density / flow, picker sample / area, the snap angles, the selection options) are saved in `DRAW.cfg`. The shapes' values last for the session.

---

## Brush, Dot & Freehand Drawing

<!-- films: 04 2.06 -->
<a href="https://youtu.be/c7o8owWmRuo" title="Brush, Dot and Freehand"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Brush, Dot and Freehand](https://youtu.be/c7o8owWmRuo) · <a href="https://youtu.be/959CJN19myM" title="Smooth or crisp edges"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Smooth or crisp edges](https://youtu.be/959CJN19myM)
<!-- /films -->

> 🎯 **Goal:** Master basic freehand pixel drawing.

The two beginner tools you'll meet first are the **Brush** (`B`) for freehand strokes and the **Dot** (`D`) for single-pixel placement. Both share the same brush size and shape state.

| Tool | Icon | Key | Behaviour |
| --- | :---: | :---: | --- |
| Brush | ![brush](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/brush.png) | `B` | Drag to paint a continuous stroke. |
| Dot | ![dot](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/dot.png) | `D` | Click to stamp one pixel (or one brush footprint). |

**Brush size** runs from 1 to 101 pixels in odd steps (1, 3, 5, 7 ...) and is adjusted with `[` (smaller) and `]` (larger). The **brush shape** toggles between circle and square with `\`. With AA on both get soft edges; a square one stays crisp where its stroke runs level or upright. An outline round the pointer shows what the brush will cover; the backtick key (`` ` ``) hides it and brings it back.

DRAW follows the universal "left = foreground, right = background" convention. **Left-click paints with the FG color**, **right-click paints with the BG color**. Holding `Shift` while drawing constrains the stroke to a perfectly horizontal or vertical axis. Holding `Shift` and right-clicking draws a **connecting line** from the previous click to the current position — invaluable for stitching together long straight lines without ever touching the Line tool.

If you have a steady hand but find that single-pixel stairsteps creep into your strokes, enable **Pixel Perfect mode** with `F6`. DRAW will retroactively remove L-shaped corners as you draw, leaving cleaner outlines.

The Organizer widget on the left contains **four brush size presets** (1, 3, 5, 9 pixels for sprite work).

<div class="page-break"></div>

> 🎨 **Try it — your first 16×16 sprite**
> 1. `Ctrl+N`, then double-click the **16×16** tile in the NEW IMAGE dialog.
> 2. Press `D` for the Dot tool, set size to 1 with `[`.
> 3. Sketch out the silhouette of a simple character.
> 4. Switch to `B` (Brush), increase to size 3, and fill the larger regions.
> 5. Save as `.draw` so you can come back later.

![Dot Brush Preview](images/ch02-brush-preview.png)

<div class="page-break"></div>

### Pen Tablets & Pressure

<!-- films: 2.08 -->
<a href="https://youtu.be/JSF1hgumxwM" title="Thick and thin lines"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Thick and thin lines](https://youtu.be/JSF1hgumxwM)
<!-- /films -->

DRAW reads **pen pressure** from a drawing tablet: Wacom, Huion, XP-Pen and Surface Pen are all supported, plus a Force Touch trackpad on a Mac. Pressure can change the Brush and Eraser **size** and **opacity**, and how much paint the mix brush lays down. It changes smoothly within a single stroke. A mouse is not affected - unless you turn on **Mouse Pressure** (below), which gives the mouse a made-up pressure.

**View → Panels → Pen Control** opens a small panel with everything in one place, on four tabs: **PRESSURE** (below), **SMOOTHING** and **SPEED** (see *Stroke Smoothing* further down), and **MOUSE** (see *Mouse Pressure*). The panel remembers the tab you left it on.

On the **PRESSURE** tab:
- **Live meter:** shows how hard you're pressing.
- **Size, Opacity, Mix Paint:** each has a checkbox and a **LIGHT** slider, which is the value at the lightest touch. Full pressure always gives 100%.
- **Curve slider:** shapes the response; 1.00 is linear.
- **TIP slider:** the tip threshold. The pen draws only once it presses at least this hard (default 3%). It's shown as a red mark on the meter. This stops stray dots when the pen grazes the tablet and registers a click. A graze that never passes the threshold draws nothing and adds no undo step.
- **Response graph:** plots the curve, with a dot that follows your pen. You can also drag the graph itself: the red dot in the middle bends the **Curve**, the one at the bottom moves **TIP**.

Every slider has a number beside it: click it, type and press `Enter` (sums like `100/3` work). In a window that first `Enter` only takes the number; `Enter` again, with no box being typed in, is OK. A double-click or middle-click on a slider or a dot brings back its default, and **RESET** does that for the whole tab you're on.

Opacity by pressure shows live as you draw. Going over the same spot again never builds the paint up past the strongest pressure you used there.

**The anti-aliasing button.** The AA button in the toolbox (also **Edit → ANTI-ALIASING**) turns soft edges on or off everywhere at once: the drawing tools, new vector objects and new text, the Warp tool, a scaled CLONE copy, and the Magic Wand's edge. Each of those keeps its own setting, so you can still change one by itself afterwards; the next press of the button sets them all again. When the current layer is a vector, text, 3D or clip layer, the button also shows and changes that layer, and one undo takes that back. Your other layers keep the look they have, and so does a picture you made before: each of those layers remembers its own setting in the .draw file. A layer with keyframe lanes remembers one for how its lanes turn and scale it; the button on that layer sets it as well. Turning PIXEL PERFECT on turns anti-aliasing off, and the other way round.

Right-click the button for its menu:

- **ANTI-ALIASING**: the same as pressing the button.
- **PALETTE ONLY**: soft edges use only the colors in your palette. Where paint meets paint, the in-between pixel takes the palette color closest to the mix. Where paint meets nothing, there is no in-between: a pixel that is at least half covered is solid, the rest stay clear. The Spray tool sprays plain dots instead of its soft airbrush. The button shows three small color chips while this is on. It's also at **Edit → ANTI-ALIASING: PALETTE ONLY**.

With anti-aliasing on, making something exactly 2, 3, 4 or more times as big keeps its pixels crisp. Every other size is smoothed.

The **Fill** tool runs in under soft edges when anti-aliasing is on, so no pale rim is left between a smooth shape and the new color. TOLERANCE works as before.

With a 1 px brush, a stroke is smooth and a single click is one solid pixel.

With **Antialias** on and a round brush, a pen stroke sizes smoothly through every width - 1, 2, 3, 4 px and the fractions between - instead of jumping between odd sizes, and thin parts of the stroke (down to 1px) stay soft-edged. Overlapping parts of one stroke never darken each other. With Antialias off, pen strokes stay crisp whole-pixel circles.

Mouse strokes get the same treatment: with **Antialias** on and a round brush, a stroke keeps soft edges however much it overlaps itself. It follows the pointer's exact position between pixels (at a display scale of 2 or more, and when zoomed in), and its path rounds off the one-pixel steps of slow movement. Thick lines from the Line, Rectangle, Polygon, Bezier and smart-shape tools are drawn as one smooth shape, and soft edges on a transparent layer no longer turn dark. Curves - thick Ellipse outlines, Bezier curves and smart-shape arcs - follow their exact path rather than the nearest whole pixels, so their edges stay smooth instead of stepping.

With **Antialias** on, **Edit > Transform** (Scale, Rotate, Shear, Distort, Perspective) resamples smoothly (bicubic) instead of picking the nearest pixel, so rotated and scaled art keeps soft, even edges; shrinking averages the pixels it covers. Exactly 2x, 3x and so on stays crisp. While you drag a handle the preview uses the quick nearest-pixel version and sharpens when you let go. With Antialias off, transforms stay pixel-exact for pixel art.

Rounded smart shapes (rounded rectangle, tab, pill, Pac-Man) follow their exact curves with **Antialias** on, solid dice and 3D text get smooth face edges, and the divider lines of the Rectangle and Ellipse tools (and the Line tool's spokes) are drawn with your brush size and softened like the outline. Zoomed out below 100%, the canvas view averages the pixels each screen pixel covers, so thin lines and fine detail stay visible instead of breaking up. The Advanced Color Picker's hue ring, triangle and markers are always drawn smooth.

- **Setup.** Install the tablet maker's driver.
  - **Windows:** leave **Windows Ink** turned on in the driver's pen settings.
  - **macOS:** keep the driver's tablet app running in the menu bar.
  - **Linux:** most tablets work without any setup, and the maker's driver works too.
- **Settings → Pen Control → Pen Tablet:**
  - **Pen Pressure** turns the feature on or off.
  - **Pressure Sets Brush Size** controls whether pressure changes the size. It applies to brushes bigger than 1px; a 1px pencil stays 1px.
  - **Lightest Touch Size %** is the size at the lightest touch (default 20% of the brush).
  - **Pressure Curve** sets how pressure maps to size, opacity and paint. 100 is linear, lower makes light touches count more, and higher means you press harder.
  - **Tip Threshold %** is the pressure the pen needs before it draws (default 3%).
  - **Pressure Sets Opacity** and **Lightest Touch Opacity %** (default 10%): a light touch paints faintly. Off by default.
  - **Pressure Sets Mix Paint** and **Lightest Touch Paint %**: with the mix brush, a light touch smears and full pressure lays paint.
- **Export.** Pressure-varied strokes export to BAS/QB64 as pixels.

### Mouse Pressure (No Tablet Needed)

No tablet? The **MOUSE** tab of Pen Control makes up a pressure from what the mouse is doing, so mouse strokes go thick and thin, fade, or come to a point. The made-up pressure goes through everything a pen's does: Size / Opacity / Mix Paint by pressure and their LIGHT sliders, the curve, and MyPaint brushes. A pen keeps its own pressure. Turn on **Size** (or **Opacity**) on the PRESSURE tab to see it.

Pick a mode:
- **OFF:** mouse strokes draw at full pressure, as before.
- **FIXED:** every stroke presses at **LEVEL %**. A light or heavy hand.
- **SPEED:** slow strokes press hard and quick ones lightly, down to **LIGHT %** at **FAST** px a second. **SMOOTH** evens out the speed so the width doesn't flicker. **FAST = HEAVY** swaps it round. Good for inking: lines thin out where you flick them.
- **WHEEL:** scroll the mouse wheel **while drawing**. Up presses harder, down lighter, **STEP %** a notch (hold `Shift` for four times that). Each stroke starts where the last one left off. While a stroke is in progress the wheel never zooms.

**TAPER IN / OUT** (px; any mode) make a stroke grow from a point over its first pixels and end in one over its last. The end is redrawn when you let go - DRAW only knows where the stroke ends once the button comes up. MyPaint brushes take the taper in.

The meter under the mode row shows the pressure of the stroke you're drawing. The same settings are on the Settings → Pen Control tab under **Mouse Pressure**, and **Pen Control: Next Mouse Expression Mode** (command palette, bindable) steps through the modes. Try the **Mouse Ink** example preset: speed pressure with tapered ends.

The made-up pressure comes from `MOUSE_PRESSURE` in QB64_GJ_LIB, so other QB64-PE programs can use it too.

### Stroke Smoothing

<!-- films: 2.07 -->
<a href="https://youtu.be/EbPwoP2MFRM" title="Steady lines"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Steady lines](https://youtu.be/EbPwoP2MFRM)
<!-- /films -->

Shaky hands, a jittery tablet or a fast flick can make lines wobble. Pen Control can steady the **Brush** and **Eraser** while you draw, in the spirit of Lazy Nezumi. Position smoothing works with a **mouse as well as a pen**.

**SMOOTHING tab — Smooth Position.** Turn it on, pick a mode and set the **Amount**:

| Mode | How it feels | Good for |
|------|--------------|----------|
| **String** (Pulled String) | The line hangs on a string *Amount* screen pixels long. It only moves when the pointer pulls it. | Slow, detailed work with sharp corners |
| **Average** (Moving Average) | The line follows the average of where the pointer has been. | Curved lines, soft corners |
| **EMA** (Exponential Moving Average) | Every movement pulls the line part of the way. | Massive smoothing, long curves |
| **Inertia** | The line has a little weight and glides after the pointer. | Fast, flowy lines |

- **Catch Up** (Average and EMA): when you stop moving or lift, the line keeps going until it reaches the pointer, so a stroke ends where you let go. Turn it off and the stroke stops where the smoothed line was.
- **Guide Line** and **Guide Cursor:** while you draw, a line from the drawing point to the pointer and a ring at the drawing point show how far the line is trailing. Their color is set in Settings.
- Shapes, fills and the Shift smart erase are not smoothed.

**SMOOTHING tab — Smooth Pressure** (pen only). It tames line dynamics:
- **Fixed:** constant pressure, set by *Amount* (%).
- **Hold:** takes the pressure of the first few samples of a stroke, then holds it.
- **Average / EMA:** smooths out flicker in the pressure.

**SPEED tab — Speed Scaling** (pen only). It scales pressure by how fast the pen moves. That gives calligraphy-like strokes, thicker or fainter when you move fast:
- **Slow** is the gain at rest and **Fast** the gain at the **Speed** (screen pixels a second) and above, with an S-curve between. A gain of 1.00 is the pressure as the pen gives it.
- **Smooth** evens out the measured speed.
- The graph plots speed against gain. After each stroke it marks that stroke's **average** speed (dashed) and **top** speed (red). While you draw, a dot shows the live speed. **NOW / AVG / TOP** give the same figures as numbers. Draw a few strokes at your natural pace, then set *Speed* around your top speed.

**Tooltips.** Rest the pointer on any control of the Pen Control panel - a checkbox, a slider, each mode chip, the meter or a graph - for a tooltip that says what it does, how it behaves, and a **TRY:** example with values to start from. The same text shows on the Settings → Pen Control tab.

**Presets.** Right-click the Pen Control panel (anywhere below its title) for **Pen Control Presets**: your saved presets (a tick marks the one your settings are now), then **Save Preset…** (name it; an existing name is replaced), **Rename Preset…** and **Delete Preset…** (they act on the ticked one), and **Open Presets Folder**. A preset holds every Pen Control setting - pressure, smoothing, speed scaling - so you can switch tablets or jobs in one click. They are plain text files (`<name>.pen`) in DRAW's data folder under `PEN-PRESETS`.

All of these are also on the **Pen Control** tab of Settings (`Ctrl+,`), under Position Smoothing, Pressure Processing and Speed Scaling. The command palette has **Pen Control: Toggle Smoothing**, **Next Smoothing Mode**, **More / Less Smoothing** (±5), **Toggle Pressure Smoothing** and **Toggle Speed Scaling**, so you can bind them to keys.

### Pen Control Guide: Example Presets

DRAW ships eleven example presets. The first time you open the presets menu, they are copied into your `PEN-PRESETS` folder, next to your own. They are ordinary presets: apply one, tweak it, and **Save Preset…** under a new name. Delete or rename one and it stays that way - an example is only ever copied in once.

| Preset | What it sets | Use it for |
|--------|--------------|------------|
| **Clean Inking** | String 30, Average pressure 20, Light size 15% | Crisp ink lines with sharp corners and tapered ends |
| **Smooth Curves** | Average 45 + Catch Up, Average pressure 25 | Soft, even curves that still end where you lift |
| **Long Sweeps** | EMA 70 + Catch Up, EMA pressure 40, Light size 10% | Hair, rope, long contour lines |
| **Gesture Sketch** | Inertia 35, curve 0.80, opacity by pressure from 30% | Loose, flowing construction lines |
| **Flick Strokes** | Speed scaling (slow 0.40, fast 2.20 at 700 px/s), String 12, curve 1.20 | A brush-pen feel: quick flicks swell bold, slow lines stay fine |
| **Technical Pen** | Fixed pressure 70, String 20 | One even line weight every stroke |
| **Even Hatching** | Hold pressure 20, Average 20 | Hatching where each line keeps the weight it landed with |
| **Soft Shading** | Opacity by pressure from 5%, Light size 60%, curve 0.70, EMA 25 | Building up tone stroke by stroke |
| **Mouse Lines** | String 45 | A mouse: turns a wobbly hand into clean lines |
| **Mouse Ink** | Mouse pressure by speed (light 20% at 1100 px/s), taper in 14 / out 28 px, String 30, Light size 8% | A mouse that inks: thick-and-thin lines with pointed ends |
| **Raw Pen** | The factory settings, every filter off | Back to plain pen input |

**Try it - a five-minute tour.** Open **View → Panels → Pen Control**, pick the Brush (`B`) at about 8px, and on a scratch layer:

1. **Raw Pen**, then draw a slow spiral. That is your hand as the tablet reads it.
2. **Clean Inking**, the same spiral. The green guide line is the string: the brush only moves once you pull it taut, so the wobble is gone but corners stay sharp.
3. **Smooth Curves**, then **Long Sweeps**: the same spiral gets rounder and lags further behind. With Catch Up on it still ends where you lift.
4. **Gesture Sketch**: draw fast loops. The brush carries momentum and swings through the curves.
5. **Technical Pen**: press lightly, then hard - the width doesn't change. Then **Even Hatching**: each hatch keeps the weight you put it down with.
6. **Flick Strokes**: draw one slow line and one quick flick. On the **SPEED** tab, read **TOP** after your fastest stroke and move **SPEED** a little under it.

Then make your own: start from the closest example, adjust it (each control's tooltip has a **TRY:** value), and save it as a preset.

## Lines, Rectangles & Ellipses

<!-- films: 05 -->
<a href="https://youtu.be/54Vk8wQNWI8" title="Lines, rectangles, ellipses"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Lines, rectangles, ellipses](https://youtu.be/54Vk8wQNWI8)
<!-- /films -->

> 🎯 **Goal:** Draw clean geometric shapes.

When freehand stops being precise enough you reach for the geometric trio. All three respect the current brush size, color, and symmetry settings.

| Tool | Icon | Outlined | Filled |
| --- | :---: | :---: | :---: |
| Line | ![line](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/line.png) | `L` | — |
| Rectangle | ![rect](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/rect.png) ![rect-filled](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/rect-filled.png) | `R` | `Shift+R` |
| Ellipse / Circle | ![circle](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/circle.png) ![circle-filled](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/circle-filled.png) | `C` | `Shift+C` |

**Tip:** While dragging any shape, hold SPACE to move the entire shape with the mouse instead of resizing it. Release SPACE to resume resizing from the new anchor. This works for all geometric and Smart Shape tools, and honors grid snap.

The shared modifier vocabulary across all three:

- **Shift** — constrain (line: H/V; rect: square; ellipse: circle).
- **Ctrl while drawing the rect or ellipse** — anchor from the *center* instead of the corner. Press it after you start dragging: `Ctrl`+click moves the symmetry center.
- **Ctrl+Shift while drawing the rect or ellipse** — both: a perfect square / circle around its center.
- **Ctrl+Shift while drawing a line** — angle snap, in steps of 45° unless you pick 15°, 30°, 90° or PIXEL under SNAP in Tool Options.

<div class="page-break"></div>

> 🎨 **Try it — house in 30 seconds**
> 1. Filled rectangle for the body. `Shift+R`
> 2. Two lines forming the roof triangle. `L`
> 3. Filled circle (the sun). `Shift+C`
> 4. A few short lines for the sun's rays. `L`
> 5. Filled rectangle for the ground. `Shift+R`

![Try it - house](images/ch02-tryit-house.png)

<div class="page-break"></div>

## Polygons & the Fill Tool

<!-- films: 06 2.02 2.12 -->
<a href="https://youtu.be/x3HStGUjDb4" title="Fill, picker and eraser"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Fill, picker and eraser](https://youtu.be/x3HStGUjDb4) · <a href="https://youtu.be/AfFXtsnl0Ro" title="Polygons and curves"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Polygons and curves](https://youtu.be/AfFXtsnl0Ro) · <a href="https://youtu.be/--LcVtQISY4" title="Patterns and banded fills"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Patterns and banded fills](https://youtu.be/--LcVtQISY4)
<!-- /films -->

> 🎯 **Goal:** Draw complex shapes and fill regions.

The **Polygon** tool comes in two flavours: outlined (`P`) and filled (`Shift+P`). Each click adds a corner. Close it by clicking the first corner again; the filled one also closes with `Enter`. As with the line tool, **Ctrl+Shift** snaps the segment angle.

The **Flood Fill** tool (`F`, ![fill](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/fill.png)) pours the FG color into every pixel contiguous with the click point that shares its starting color. By default it samples only the active layer; hold `Shift` to sample from the **merged visible composite** (useful when you have outlines and fills on separate layers).

DRAW's flood fill is unusual in two ways:

1. It supports **custom brushes as a tiled fill** — with a captured brush in hand (Chapter 9) **STYLE** on Tool Options is on **BRUSH**, and the fill is tiled with that brush (with **SAMPLE** on **LAYER** and symmetry off; otherwise it is the flat color). With **Fill Adjust** (`F8`) on you can move, scale and turn the tiles before `Enter` keeps them.
2. It also honours the **paint mode** — set Pattern or Gradient mode (Chapter 9) and your fill becomes a dithered gradient or tiled pattern instead of a solid color.

**STYLE** on the Fill tool's Tool Options bar switches from **SOLID** to **BANDS**: a gradient in flat bands, the look of hand-shaded pixel art. Press inside the area to fill and drag to where the gradient should end; a click lays it across the whole area. The left button starts from the FG colour, the right from the BG, and a transparent colour fades out. `Shift` keeps the drag level or upright, `Ctrl+Shift` snaps its angle as for lines, and `Esc` cancels it.

- **BANDS** — how many flat colours, 2 to 64.
- **SHAPE** — LINEAR, RADIAL, CONICAL or DIAMOND.
- **RULE** — NONE for clean edges, or an ordered dither where two bands meet (STAGGER, BAYER 2, BAYER 4, USER).
- **COLORS** — FG > BG, or the gradient picked in the Drawer. BLEND sets how the colours mix.

SHAPE, RULE and COLORS are shared with GRADIENT on the TEXTMODE panel's FILL tab (where RULE is called DITHER) (Chapter 7), which also has the repeat and curve settings. BANDS fills one layer: with SAMPLE set to ALL LAYERS or REPLACE ALL, with symmetry on, or with GRID CELL on, the fill is solid.

Press `F8` to enable **Fill Adjustment overlay**. Now when you fill using pattern mode or gradient mode, or with custom brushes in color mode (loaded from the bins), a box lies around some of the tiles, the same box patterns on vector layers have: drag its far corner to size the tiles, the ends of its sides to stretch them one way, and its round handle to turn them (hold `Ctrl` for 15° steps). Drag anywhere else to move the tiles; the mouse wheel scales them. `Enter` applies, `Esc` cancels. Tap `D` to dither the fill (any gradient: a pixel dither between its stop colors; a pattern or brush fill is thinned), `D`+wheel sets the amount (for a gradient, how wide the dithered band between two stops is), `D`+drag moves the pattern, `D`+`Shift`+`1`–`9` saves a preset and `D`+`1`–`9` recalls it. While you adjust, the pointer is a plain crosshair: a custom brush comes back to it when you are done.

With the toolbox's **AA** button on, tiles that are turned or scaled get soft edges, and so does the outline of a filled ellipse or polygon. Tiles at their own size, exactly 2, 3 ... times as large or turned by 90° keep their pixels as they are. With **PALETTE ONLY** the in-between pixels take colors of your palette. Press the button while the box is up to compare.

<div class="page-break"></div>

> 🎨 **Try it — tileable pattern fill**
> 1. Draw a small 8×8 motif.
> 2. Capture it as a custom brush (see Chapter 9).
> 3. On a fresh layer, flood-fill a large rectangle with the brush active.
> 4. Press `F8` and experiment with scale, rotation, and offset.

![Fill Adjustment Handles](images/ch02-fill-adj.png)

<div class="page-break"></div>

## Spray Tool & Eraser

<!-- films: 2.05 06 -->
<a href="https://youtu.be/ADzL9m5pWSU" title="Spray and see-through paint"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Spray and see-through paint](https://youtu.be/ADzL9m5pWSU) · <a href="https://youtu.be/x3HStGUjDb4" title="Fill, picker and eraser"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Fill, picker and eraser](https://youtu.be/x3HStGUjDb4)
<!-- /films -->

> 🎯 **Goal:** Use spray-can effects and clean up mistakes.

The **Spray** tool (`K`, ![spray](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/spray.png)) emits randomized dots within a circular nozzle. The nozzle radius is about **twice the brush size**, and density scales with radius — small brush = pinpoint mist, large brush = thick coverage. Spray respects custom brushes too: every "drop" stamps the brush instead of a single pixel, which is wonderful for foliage, dust, and confetti.

The **Eraser** (`E`, ![eraser](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/eraser.png)) paints fully transparent pixels — it does not paint with the BG color, it removes alpha. Two non-obvious tricks make it indispensable:

- **Hold `E` to temporarily eraser anything** while a different tool is active. Release `E` to return to your previous tool. Held without a click, `E` leaves you on the Eraser, the same as a tap. This is the fastest way to nudge an outline or clean a stray pixel.
- **Smart Erase** (`Shift` while erasing) operates on **all visible layers at once**, with per-layer history tracking so each layer's undo step is independent.

The eraser uses your current brush size, shape, and even custom-brush stamp. The status bar shows `FG:TRN` to remind you transparent painting is active.

**Any tool erases with a transparent color.** Click the status bar's **X** chip (left-click = FG, right-click = BG), and the brush, dot, spray, line, rectangle, ellipse, polygon, bezier, smart shapes, fill, text and custom brush all erase instead of painting, in gradient and pattern paint modes too. While you drag, the shape shows the transparency checkerboard where it will erase, and a custom brush's cursor shows its footprint as the checkerboard.

> 💡 **Tip:** Combine the eraser with a layer's **Alpha Lock** (Chapter 4) to clean up overpaint while preserving the layer's silhouette.

---

## Retouch Tools

<!-- films: 2.15 2.16 -->
<a href="https://youtu.be/XC_eVXFVn68" title="Repair a photo"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Repair a photo](https://youtu.be/XC_eVXFVn68) · <a href="https://youtu.be/09NcG3AvBkU" title="Light, shade and blur"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Light, shade and blur](https://youtu.be/09NcG3AvBkU)
<!-- /films -->

> 🎯 **Goal:** Fix a photo or a painting by hand: copy over it, take spots out, lighten, darken, sharpen, blur.

Eight brushes, in **Tools → RETOUCH** and the command palette. The **Default** and the **Photoshop** workspace have their buttons at the bottom of the toolbox; **CUSTOMIZE TOOLBARS** puts them in any other. They work on picture layers.

| Tool | Left button | Right button |
|---|---|---|
| ![clone](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/clone.png) **CLONE** | copies another place of the picture under the brush | the same |
| ![heal](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/heal.png) **HEAL** | takes a spot out and fills it from what is round it | the same |
| ![dodge](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/dodge.png) **DODGE** | lighter | darker |
| ![burn](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/burn.png) **BURN** | darker | lighter |
| ![sharpen](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/sharpen.png) **SHARPEN** | harder edges | softer |
| ![blur](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/blur.png) **BLUR** | softer | harder edges |
| ![pixelate](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/pixelate.png) **PIXELATE** | big squares | the same |
| ![scramble](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/scramble.png) **SCRAMBLE** | mixes the pixels up, no new colors | the same |

The brush **shows what a click would do** before you press (**PREVIEW** in Tool Options turns that off). A stroke is one undo step; `Esc` while you drag takes it back. `Shift` and a press draws a straight line from the end of the last stroke. `[` and `]`, or `Ctrl` + wheel, size the brush; `Alt` + wheel changes its feather.

**CLONE.** `Alt`-click the place to copy from, then paint. (**SOURCE: SET** and a click does the same as `Alt`-click.) **COPIES** says how:

- **RELATIVE**: the source keeps its distance to the brush, stroke after stroke.
- **ABSOLUTE**: every stroke starts from the source's point again.
- **STAMP**: one press puts down one whole copy. Hold the button to move it before you let go.

The **SOURCE** buttons change the copy, and the brush shows it: **FLIP H**, **FLIP V**, **90 CW**, **90 CCW** and **SCALE** (25 to 400%; **SMOOTH** mixes colors, off keeps the pixels). They add up until **RESTORE**. The custom brush's keys do the same while CLONE is in hand: `Home` / `End` flip, `>` / `<` turn, `PgUp` / `PgDn` scale by two, `/` is 100%. **MAKE BRUSH** turns what a click would put down into your custom brush and picks the Brush tool.

**HEAL.** Rest on a scratch or a speck: what it takes for the spot turns red. Click, and it is gone. **FINDS** sets how faint a spot may be. **ALL UNDER IT** takes everything under the brush. For a bigger thing, use OUTLINE.

**MODE: OUTLINE** (HEAL only) needs no filling in. Draw a line round the thing and let go, or click its corners, or both. What will go is red. Everything inside is healed when you close it:

| To | Do |
|---|---|
| close it and heal | let go of a line that went most of the way round; or click the first point, double-click, right-click, press `Enter` or **FINISH** |
| take the last piece back | `Backspace` or `Ctrl+Z` |
| drop it | `Esc` or **CANCEL** |

A line that did not go round stays open: carry on with corners. The heal is one undo step. If the thing is already selected, press **HEAL THE SELECTION**.

In Tool Options:

- **MODE**: **SOFT** is a round brush with its own RADIUS and FEATHER, **BRUSH** the one you paint with, **CUSTOM** the custom brush. HEAL also has **OUTLINE** (above).
- **STRENGTH**: kept for each tool.
- **ADDS UP**: **ONCE A STROKE** never goes further than the strength, however often you pass; **KEEPS GOING** gets stronger the longer you rub, or hold still.
- **COLORS**: **PALETTE ONLY** gives only colors of your palette, for pixel art.
- **RANGE** (DODGE, BURN): all, or mostly the SHADOWS, MIDTONES or HIGHLIGHTS.
- **READS** (CLONE, HEAL): this layer, or the picture as you see it. Painting on an empty layer with **ALL LAYERS** leaves the original as it is.

A selection and the layer's alpha lock hold the strokes in.

A toolbox you arranged yourself does not get new buttons on its own: add them with **View → Customize Toolbars**.

---

## Smart Shapes & Advanced Tools

> 🎯 **Goal:** Draw parametric shapes, 3D dice, and advanced curves.

### Smart Shapes Tool Group

<!-- films: 2.03 2.04 -->
<a href="https://youtu.be/h8uhVtjngIQ" title="Smart shapes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Smart shapes](https://youtu.be/h8uhVtjngIQ) · <a href="https://youtu.be/vxod0ifkUHs" title="Dice, arrows, solid letters"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Dice, arrows, solid letters](https://youtu.be/vxod0ifkUHs)
<!-- /films -->

The **Smart Shapes** tool group is accessed from the toolbar or with `S` (press it twice quickly for the next shape). **Long-press or right-click** the Smart Shapes button to open a flyout menu and pick a sub-tool. Each shape has live drag-time arrow-key tweaks and unique modifiers.

**Tip:** While dragging any Smart Shape, hold SPACE to move the entire shape with the mouse instead of resizing it. Release SPACE to resume resizing from the new anchor. Grid snap is honored.

**Sub-tools:**

---

### Smart Shapes — Detailed Controls & Behaviors

![Smart Shapes Example](images/smart-shapes.png)

The idea of smart shapes is that you begin drawing, then use keys to modify the shape as you create it. All smart shapes snap to the grid and honor grid/symmetry settings, just like regular rectangles and ellipses.

Below are the controls and behaviors for each smart shape:

#### Polygon
> Minimum sides: 3, Maximum: 30

Draws a regular polygon. While dragging, use:
- **Up arrow**: Add edges
- **Down arrow**: Remove edges
- **Left arrow**: Decrease point/star depth (makes a star/burst)
- **Right arrow**: Increase point/star depth

#### Pie / Donut
> Create pie charts or donut shapes with equidistant or custom slices. Left/right arrows add a hole (donut mode).
> Minimum slices: 0, Maximum: 30. Max hole radius: 90% of shape size.

- **Up arrow**: Add segments
- **Down arrow**: Remove segments
- **Left arrow**: Decrease hole size
- **Right arrow**: Increase hole size

#### Rounded Rectangle
> Rectangle with rounded corners. Corner radius can be 1 (almost square) up to 30 (fully rounded), but never so large that corners intersect.

- **Up arrow**: Increase corner radius
- **Down arrow**: Decrease corner radius

#### Tab
> Rounded rectangle with one flat edge. Flat edge can be cycled to any side (top, bottom, left, right).

- **Up arrow**: Round top corners more
- **Down arrow**: Round top corners less
- **Left arrow**: Cycle flat edge left
- **Right arrow**: Cycle flat edge right

#### Pill
> Capsule/oval with dividers for options (like a segmented control). Horizontal by default.

- **Up arrow**: Increase roundness
- **Down arrow**: Decrease roundness
- **Left arrow**: Decrease segments
- **Right arrow**: Increase segments

#### Pac-Man
> Pie chart with a single slice cut out (the mouth). Mouth can be opened/closed. Inner hole for dial/knob effects.

- **Up arrow**: Increase mouth size
- **Down arrow**: Decrease mouth size
- **Left arrow**: Decrease inner hole
- **Right arrow**: Increase inner hole

#### 3D Cube / 3D Polygon (Dice)
> Draws a 3D cube or polyhedral dice wireframe. Press number keys while dragging for dice types: 4 = D4, 6 = D6, 8 = D8, 0 = D10, 1 = D12, 2 = D20, 3 = D30.

- **Up arrow**: Increase Z-depth
- **Down arrow**: Decrease Z-depth
- **Left arrow**: Rotate left
- **Right arrow**: Rotate right
- **Mouse wheel up**: Rotate up
- **Mouse wheel down**: Rotate down

#### Bevel Rect
> Rectangle with beveled (angled) edges. Bevel and border size adjustable. Can switch between inner/outer bevel.

- **Up arrow**: Increase bevel size
- **Down arrow**: Decrease bevel size
- **Left arrow**: Decrease border size
- **Right arrow**: Increase border size
- **I**: Switch to inner bevel
- **O**: Switch to outer bevel
- **Mouse wheel up**: Increase bevel size
- **Mouse wheel down**: Decrease bevel size

#### Arrow
> Arrow with an adjustable stem and head.

- **Up arrow**: Make stem fatter
- **Down arrow**: Make stem skinnier
- **Left arrow**: Make arrow head shorter
- **Right arrow**: Make arrow head longer
- **Mouse wheel**: Make the head wider or narrower (50 to 200 %)

---

- **Right-click drag** — solid mode (BG color fill, FG color wireframe)

- Dice type: `4`/`6`/`8`/`0`/`1`/`2`/`3` for D4/D6/D8/D10/D12/D20/D30

### Bezier Curve Tool (`Q`)

<!-- films: 2.02 -->
<a href="https://youtu.be/AfFXtsnl0Ro" title="Polygons and curves"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Polygons and curves](https://youtu.be/AfFXtsnl0Ro)
<!-- /films -->

- **Click** — a corner point; **click and drag** — a smooth point with handles
- `` ` `` — show or hide the handles
- `Backspace` — take back the last point
- `Enter` — draw the curve; `Escape` — cancel

### Line Tool — End Caps

<!-- films: 2.01 -->
<a href="https://youtu.be/K75JIg1Mvhk" title="Tool Options"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Tool Options](https://youtu.be/K75JIg1Mvhk)
<!-- /films -->

While dragging the Line tool, press `s` / `e` to cycle the start / end cap shape (none → arrow → cube → dot). End caps render in the same FG color as the line.
---

➡️ Next: [Chapter 3 — Color & Palette Mastery](03-color-palette.md)
