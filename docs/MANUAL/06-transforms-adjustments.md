# Ch. 06  🔄 Transforms & Image Adjustments

<!-- films: playlist 4 3 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLMPCWAELh23Y" title="DRAW in detail 4: Layers and selections"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 4: Layers and selections](https://www.youtube.com/playlist?list=PLMPCWAELh23Y) · <a href="https://www.youtube.com/playlist?list=PLJ0r4EPxWRj8" title="DRAW in detail 3: Color and effects"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 3: Color and effects](https://www.youtube.com/playlist?list=PLJ0r4EPxWRj8)
<!-- /films -->

> **What you'll learn:** Quick flips, rotations and scales, the on-canvas Transform overlay (Scale / Rotate / Shear / Distort / Perspective), the Move tool with Smart Guides, and DRAW's image-adjustment dialogs (Brightness/Contrast, Hue/Sat, Levels, etc.).

---

## Quick Transforms — Flip, Rotate & Scale

<!-- films: 16 -->
<a href="https://youtu.be/bECozR02UtA" title="Flip, turn and double"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Flip, turn and double](https://youtu.be/bECozR02UtA)
<!-- /films -->

> 🎯 **Goal:** Transform layers and selections quickly.

These are the no-dialog shortcuts you'll reach for hundreds of times a session.

| Action | Shortcut | Icon |
| --- | --- | :---: |
| Flip Horizontal | `H` | ![flip-h](../../ASSETS/THEMES/DEFAULT/IMAGES/EDITBAR/eb-flip-horizontal.png) |
| Flip Vertical | `Ctrl+Shift+H` | ![flip-v](../../ASSETS/THEMES/DEFAULT/IMAGES/EDITBAR/eb-flip-vertical.png) |
| Rotate 90° CW | `>` | ![rot-cw](../../ASSETS/THEMES/DEFAULT/IMAGES/EDITBAR/eb-rotate-cw.png) |
| Rotate 90° CCW | `<` | ![rot-ccw](../../ASSETS/THEMES/DEFAULT/IMAGES/EDITBAR/eb-rotate-ccw.png) |
| Scale Up (2×) | `PgUp` | ![scale-up](../../ASSETS/THEMES/DEFAULT/IMAGES/EDITBAR/eb-scale-up.png) |
| Scale Down 50% | `PgDn` | ![scale-down](../../ASSETS/THEMES/DEFAULT/IMAGES/EDITBAR/eb-scale-down.png) |

All of the above operate on the active selection if there is one, otherwise on the active layer (or the multi-selected layers). For canvas-level flips that move *every* layer at once, use the corresponding entries under the `Image` menu.

<div class="page-break"></div>

## Transform Overlay — Scale, Rotate, Shear, Distort, Perspective

<!-- films: 4.08 -->
<a href="https://youtu.be/oUX__b9jiKE" title="Transform, five ways to bend"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Transform, five ways to bend](https://youtu.be/oUX__b9jiKE)
<!-- /films -->

> 🎯 **Goal:** Use the interactive on-canvas transform tool.

Open it with `Edit → TRANSFORM…` (or via the Command Palette). Note that **Transform is not a toolbar tool** — it's a temporary overlay you commit or cancel.

The overlay supports five modes; switch between them with the menu bar items and use the corresponding hotkeys:

1. **Scale** — drag handles. `Shift` locks aspect ratio.
2. **Rotate** — drag *outside* the bounding box. `Shift` snaps to 15° increments; `Ctrl` snaps by the angle snap setup (Settings: **Snap Degrees**, or **Pixel Art Angles** - the same angles `Ctrl+Shift` lines use).
3. **Shear** — drag a corner: the whole top or bottom edge slides along.
4. **Distort** — drag each corner independently.
5. **Perspective** — drag a corner. `Shift` moves the other corner of the same top / bottom edge the opposite way.

**Straight walls and floors.** Hold `Ctrl` while you drag a corner in Perspective or Distort. The corner slides along one edge, and the other edge lands on an angle from the angle snap setup (**Snap Degrees** or **Pixel Art Angles**):

| Drag with `Ctrl` | What happens |
|---|---|
| Up or down | The top or bottom edge gets the angle and the side stays upright, like a wall |
| Left or right | The side edge gets the angle and the top or bottom stays level, like a floor |
| Add `Shift` | Both corners of that side move, mirrored |

In Shear, `Ctrl` snaps the angle the sides lean at.

While a transform is up, undo, redo and other edits are refused, and so are clicks in the Layers panel. Finish it first.

The overlay frame and handles are themeable in `THEME.CFG`. Press `Enter` to apply (full undo step is recorded), `Esc` to cancel without modifying anything.

<div align="center">
  <img src="images/ch06-distort.png" alt="Chapter 6 - Distort Transformation" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

<div class="page-break"></div>

## Move Tool & Smart Guides

<!-- films: 17 -->
<a href="https://youtu.be/sOylD7AxewY" title="Move tool and smart guides"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Move tool and smart guides](https://youtu.be/sOylD7AxewY)
<!-- /films -->

> 🎯 **Goal:** Reposition layer content precisely.

The **Move** tool (`V`, ![move](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/move.png)) translates the active layer (or multi-selection). Modifiers:

- **Drag** — move.
- **Arrow keys** — nudge 1px (10px with `Shift`).
- **Alt+Drag** — clone stamp; the original stays where it was and the dragged duplicate is stamped on the same layer.
- **Ctrl+Arrows** — move selection content 1px (`Ctrl+Shift+Arrows` for a larger step; hold `Alt` to clone). *(Ctrl+Arrows resizes only while placing an imported/pasted image.)*
- **Shift+Click** — auto-select the topmost layer under the cursor.

> Pro-tip: If you have an active selection, you can clone in Selection mode while holding `Ctrl+Alt`

### Smart Guides

When you move a layer, DRAW can render **Smart Guides** — temporary alignment lines that snap to canvas edges, canvas centers, and other layers' edges. This makes pixel-perfect alignment between sprites trivial.

| Toggle | Shortcut |
| --- | --- |
| Show Smart Guides | *View → SMART GUIDES* |
| Snap to Smart Guides | *Edit → SNAPPING → SNAP SMART GUIDES* |

Smart-guide colors and opacity are themeable.

<div align="center">
  <img src="images/ch06-smart-guides.png" alt="Chapter 6 - Smart Guides" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

<div class="page-break"></div>

### Guides + Rulers

<!-- films: 2.10 -->
<a href="https://youtu.be/dKRiY-g1JNE" title="Guides and rulers"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Guides and rulers](https://youtu.be/dKRiY-g1JNE)
<!-- /films -->

A **guide** is a line across the canvas that things snap to. Guides belong to the document: they are saved in the `.draw`, and `Ctrl+Z` undoes them.

1. **View → GUIDES + RULERS → RULERS** shows a ruler along the top and the left.
2. Drag from a ruler onto the canvas for a new guide. **NEW GUIDE...** takes places instead: `x 160, y 50%`. **AT EQUAL PARTS...** takes columns x rows: `4 x 4`.
3. Draw near a guide: shapes, selections, slices, vector objects and moved layers land on it. `Ctrl+Shift` goes past it. The brushes are not pulled.

With the Move or Direct Select tool you can drag a guide (with the Slice tool, hold `Ctrl`); drop it on a ruler to delete it. **LOCK GUIDES** keeps them in place. **FROM SELECTION** and **FROM SLICES** put guides round what is there, and **SLICES FROM GUIDES** cuts the canvas along them.

**Edit → SNAPPING → SNAP TO GUIDES** and **SNAP TO SLICES** switch the snapping on and off.

### The snapping buttons

<!-- films: 2.09 -->
<a href="https://youtu.be/2p3k4gt99tI" title="Snapping and clean angles"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Snapping and clean angles](https://youtu.be/2p3k4gt99tI)
<!-- /films -->

The bottom of the edit bar has a button for every kind of snapping, with **ALL SNAPPING** above them. ALL off stops every one at once. Each keeps its own switch: a line under a button shows it comes back when ALL does. If the bar is taller than the window, scroll it with the mouse wheel.

| Button | Snaps to |
| --- | --- |
| Grid, character grid | The lines of the grid or the character cells |
| Guides | [Guides](#guides--rulers) |
| Smart guides | The canvas and other layers, while you move a layer |
| Slices | The edges of slices |
| **Objects** | What is drawn: nodes, edges, corners and centers of vector objects, and the box round what is on a picture layer |
| **Angles** | The angles from Settings, for lines and turns, without holding a key. `Ctrl+Shift` (lines) and `Ctrl` (turns) then switch it off |
| Pixels | Whole pixels, for vector objects |

**SNAP TO OBJECTS** and **SNAP ANGLES** start off.

While you drag with SNAP TO OBJECTS on, a small mark appears on the point you would land on:

- **Let go** to take it. The thing you drag jumps there as you release.
- **Keep moving** to leave it.
- **Hold `Ctrl+Shift`** to ignore it.

It works with the shape tools, the Move and Direct Select tools, selections and Edit → Transform. When several things are near, the nearest wins, and SNAP TO PIXELS is applied last.

**Settings → GRID → REACH** is how close you have to be, in pixels on the screen. It starts at 8, and guides and slices use it too.

## Image Adjustments — Color Correction & Effects

<!-- films: 3.08 -->
<a href="https://youtu.be/X6fmng7b2yw" title="Color and light adjustments"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Color and light adjustments](https://youtu.be/X6fmng7b2yw)
<!-- /films -->

> 🎯 **Goal:** Apply per-layer color adjustments.

DRAW has two flavors of adjustment: **dialog-based** (with live preview, scrollable parameters) and **one-shot** (instant, undoable).

### Dialog-based (live preview)

- **Brightness / Contrast** — Change the values and intensities of colors.
- **Hue / Saturation** — Rotate the colors on the color wheel and make them more or less colorful.
- **Levels** — Input Min / Max (what becomes black and white) and Output Min / Max. (Gamma is an effect of its own: EFFECTS → ADJUST.)
- **Color Balance** — Red, Green and Blue, with **PRESERVE BLACKS**.
- **Blur** — five types: **Box**, **Gaussian**, **Motion** (a streak along the angle), **Zoom** (out from the middle) and **Spin** (around the middle). **Radius** is how far it smears in pixels; for Zoom and Spin it is the smear at the corners, less toward the middle. The X-sheet's **BLUR**, **BLUR TYPE** and **BLUR ANGLE** lanes animate the same blurs per frame.
- **Sharpen** — adjustable intensity.
- **Posterize** — N levels, with optional dithering.
- **Pixelate** — block size.
- **Remove Background** — makes the background color transparent.

Hover any slider and use the **mouse wheel** for fine control.

> 🎨 **Try it:** `SAMPLES/COLOR-TEST` has pictures to try colors on: 11 test charts with known values (grays, color bars, skin tones, soft blends) and 10 free photographs and screenshots. An effect that seems to do nothing shows itself on `COLOR-BARS`. What each is for: its [README](../../SAMPLES/COLOR-TEST/README.md).

### The effect window

<!-- films: 3.09 -->
<a href="https://youtu.be/eKSFC-RkwJo" title="The effect window"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[The effect window](https://youtu.be/eKSFC-RkwJo)
<!-- /films -->

Every adjustment with values, and every effect of the EFFECTS menu, opens in the same window.

- **Preview:** left of the **yellow line** is the picture as it was, right of it the picture with the effect. Drag the line, drag the picture to move it, zoom with the wheel or **- / +**. Hold **BEFORE** to see all of it without the effect.
- **B**, **W**, **T** and **M** under the preview choose what you see it on: black, white, the transparency checks, or **merged** with the layers under this one. DRAW remembers the choice, and it changes only the preview. CODE EFFECT and TRACE BITMAP have the same four buttons; EXPORT has the first three.
- **Values:** drag a slider, use the wheel over it, type the number, or turn the dial of an angle. A name is **yellow** while its value is not the default; **double-click the name** to put the default back. **RESET** puts all of them back.
- **Color** (Drop Shadow, Glow, Outline and others): starts as the FG or BG color and can be changed in the window; your FG / BG stay as they are. A color you picked is remembered. **USE BG** (or **USE FG**) goes back to it.
- **CENTER** (Pinch / Bulge, Kaleidoscope, Lens Flare): click the picture where it should be. The button beside it puts it back to the default place.
- **ANTI-ALIAS** (the effects that bend or cut: Wave, Twirl, Pinch / Bulge, Kaleidoscope, Outline, Grow / Shrink, Long Shadow, Crystallize, Stained Glass, Mosaic, Extrude, Pointillize, Remove Background): soft edges, seen in the preview. It starts as the toolbox's AA button is and can be changed for this one effect. With PALETTE ONLY on, the in-between pixels use your palette's colors. In Remove Background, soft edges beside the color that goes stay soft instead of keeping a dark or pale rim. Presets and Actions saved before this box existed stay hard-edged.
- **Size:** drag the window's right edge, bottom edge or corner. The preview gets most of the room. DRAW keeps the size for all of these windows, also after a restart.
- **MIX AND BLEND** (click to open): **MIX** is how much of the effect you get, 0 = none. **BLEND** is how it goes over the picture.
- **PRESET:** **SAVE** keeps the values under a name, **DEL** deletes a saved one. **DEFAULT** and **LAST USED** are always in the list (LAST USED after the first OK).
- The window opens with the values you **used last**, also after DRAW was closed. **CANCEL** and `Esc` do not change them. `Ctrl+F` applies the last effect again with these values, without a window.
- `Enter` is **OK**. In a number box it takes the number first, and the next `Enter` is OK. With several layers selected, all of them get the effect in one undo step.

### Blend Last Effect

`Ctrl+Shift+F` changes how much of the effect you used last stays: **OPACITY** (0 = the picture before it) and **MODE** (any blend mode), shown on the picture. Hold **HOLD TO SEE BEFORE** to compare. **ISOLATE ONTO NEW LAYER** puts the effect on a layer of its own and the layer below back as it was.

### One-shot

- **Invert** (RGB negative)
- **Desaturate** (luminosity grayscale) (note you can use `Ctrl+Shift+Alt+G` to toggle Gray Scale Mode preview ON or OFF)

Every adjustment **preserves the alpha channel** and is undone in a single `Ctrl+Z`.

## The EFFECTS Menu — Photoshop / "Eye Candy" Style Effects

<!-- films: 3.10 -->
<a href="https://youtu.be/2MRps0vwgP8" title="Shadow, glow and other effects"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Shadow, glow and other effects](https://youtu.be/2MRps0vwgP8)
<!-- /films -->

> 🎯 **Goal:** Stylize a layer with a large library of filters and generative effects.

Beyond the Image-menu adjustments, DRAW has a dedicated **EFFECTS** menu organized
into **categories** (point at one and its effects open beside it). Every
effect opens in the [effect window](#the-effect-window). Effects apply per-layer (multi-layer aware), preserve
alpha where appropriate, and undo in a single `Ctrl+Z`.

- **ADJUST →** Gamma, Sepia, Threshold, Colorize, Gradient Map, Solarize, Duotone / Tritone
- **STYLIZE →** Glow, Film Grain, Vignette (black, or any **COLOR**), Outline / Stroke, Edge Detect (Sobel), Grow / Shrink (dilate / erode), Chromatic Aberration, **Emboss** (with a **Light Angle**), Wind
- **LAYER FX →** **Drop Shadow** (Distance / **Angle** / Softness / Opacity), Long Shadow (Length / **Angle** / Soften / Fade), **Bevel** (Height / Strength / **Light Angle** / Direction), Outer Glow, Inner Glow, Chrome / Metallic
- **DISTORT →** Wave / Ripple, Twirl, Pinch / Bulge (spherize), Kaleidoscope (auto mandala)
- **PIXELATE →** Crystallize, Stained Glass, Mosaic / Tessellate (**USE CUSTOM SIZE** gives tiles their own width and height), Extrude, Pointillize
- **NOISE →** Add Noise, Median / Despeckle, Dust & Scratches
- **RENDER, SHAPE, TEXTURE and more →** effects that are programs you can read and change: Clouds, Fire, Glass, Wood, Brick Wall and many others ([Chapter 23](23-code-layers.md)). They need QB64-PE on your computer.

**GRADIENT MAP** colors a picture by its brightness: its darkest places get the DARK color, its
lightest the LIGHT one. Tick **USE THE DRAWER'S GRADIENT** to use every color of the gradient picked
in the drawer (`F2`) instead; the strip shows it from dark to light. Where the gradient is
see-through, the picture stays as it is. **SWAP THE ENDS** turns it round. A preset, a recorded
action and `Ctrl+F` keep the gradient's colors, also when you change the bin later.

> 💡 Effects that draw *outside* the shape (Drop Shadow, Outer Glow, and code
> effects such as Fire, Smoke, Icicles, Backlight) work best on a
> **transparent layer** so there's room around the artwork — add one with
> `Ctrl+Shift+N`. Effects that use a colour (Inner/Outer Glow,
> Gradient Map, Duotone, Drop/Long Shadow) start with the current **FG / BG**
> colours; change them in the window.

### CODE EFFECT... (effects you write)

<!-- films: 9.06 -->
<a href="https://youtu.be/p0i6jsdFi4w" title="Fire, snow and other code effects"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Fire, snow and other code effects](https://youtu.be/p0i6jsdFi4w)
<!-- /films -->

At the bottom of the menu, **CODE EFFECT...** runs an *effect program*: a small QB64-PE
program that gets the layer (or the selection's box of it) and hands back a changed
picture. Its dialog lists the shipped effects (BLUR, DITHER, HALFTONE, POSTERIZE) and
your own, previews the picked one live, keeps presets, and applies as one undo step;
**REDO LAST EFFECT** (`Ctrl+F`) repeats it. Writing your own: [Chapter 23 — Effects](23-code-layers.md#effects-programs-that-change-a-picture).

---

➡️ Next: [Chapter 7 — Text System](07-text.md)
