# Ch. 04  📚 Layer System Deep Dive

<!-- films: playlist 4 1 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLMPCWAELh23Y" title="DRAW in detail 4: Layers and selections"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 4: Layers and selections](https://www.youtube.com/playlist?list=PLMPCWAELh23Y) · <a href="https://www.youtube.com/playlist?list=PLBYvy-MhhJy0" title="DRAW Basics"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW Basics](https://www.youtube.com/playlist?list=PLBYvy-MhhJy0)
<!-- /films -->

> **What you'll learn:** How to use DRAW's 256-layer system, opacity and visibility, the 19 blend modes, layer groups, multi-layer selection, alignment, and the unique **symbol layer** system for repeated artwork.

---

## Layer Basics — Create, Delete & Reorder

<!-- films: 14 -->
<a href="https://youtu.be/_7Xl4hVCpLg" title="Layers, the basics"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Layers, the basics](https://youtu.be/_7Xl4hVCpLg)
<!-- /films -->

> 🎯 **Goal:** Work with multiple layers.

DRAW supports up to **256 layers** per canvas, of any kind (`NUM_LAYERS` in Settings > GENERAL). The Layer Panel on the right lists every layer top-to-bottom in render order — top of the list is on top of the canvas.

| Action | Shortcut |
| --- | --- |
| New Layer | `Ctrl+Shift+N` |
| Duplicate Layer | `Ctrl+Shift+D` |
| Delete Layer | `Ctrl+Shift+Delete` |
| Move Up / Down in stack | `Ctrl+PgUp` / `Ctrl+PgDn` |
| Move to top / bottom | `Ctrl+Shift+]` / `Ctrl+Shift+[` |
| Rename | Right-click → Rename |

**Duplicate** copies every selected layer. The copies sit side by side above the topmost one, are selected, and one undo removes them all. If there is no room for all of them, DRAW says so and copies none; *Settings → General → Maximum Layers* raises the limit, up to 256.

You can also **drag a layer row** with the left mouse button to reorder. The panel shows where it will land: a **line** between two rows, indented as the layer will be, or a **group's row lit up** when it goes into that group. On a group, the top edge of its row means above it and the middle means into it. To put a layer below a group, drop it on the upper half of the next layer, or on the bottom edge of the last row. With several layers selected, drag any one of them: they all go, and land side by side in the order they had. Drop them on **+** to duplicate them, on the **folder** to group them, or on **X** to delete them. Each is one undo. **Right-click** any layer for its menu. RENAME, DUPLICATE, MERGE DOWN and DELETE are in it; the rest is in second menus: **BLEND MODE** (the row shows the one in use), **TURN IT INTO** (vector, ANSI, ASCII, PETSCII, UNICODE, a symbol, pixels), **LIVE EFFECTS** (on a layer that has some), **GROUP**, **SELECT ITS PIXELS** and **THIS PANEL**. A layer's own rows, such as EDIT SOURCE for a code layer, are there too. On a short window the menu is taller than the screen: turn the wheel, or rest the pointer on the arrow at its cut edge, and it slides to the rest.

<div align="center">
  <img src="images/ch04-layer-menu.png" alt="Chapter 4 - a layer's menu, TURN IT INTO open" style="max-width: 4.5in; width: 67%; height: auto;" />
</div>

> 🎨 **Try it — multi-layer sprite**
> 1. Layer 1: scene/background.
> 2. Layer 2: character outline.
> 3. Layer 3: character base colors (with Alpha Lock — see below).
> 4. Layer 4: highlights and effects.

<div class="page-break"></div>

## Opacity, Visibility & Alpha Lock

<!-- films: 15 -->
<a href="https://youtu.be/UZVRkrLon2c" title="Hide, fade and lock layers"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Hide, fade and lock layers](https://youtu.be/UZVRkrLon2c)
<!-- /films -->

> 🎯 **Goal:** Control transparency and protect existing pixels.

Each layer row has three persistent controls:

- **Eye icon** — toggle visibility. **Alt+Click the eye** for **Solo mode**: hide every other layer. Press on one and drag up or down over the others to sweep the visibility state.
- **Opacity bar** — drag, or hover and use the mouse wheel, for 0–100%.
- **Lock icon** — **Alpha Lock**. When enabled, drawing tools can only modify pixels that are *already opaque*. Perfect for recoloring within a finalized silhouette without bleeding outside.

> 🎨 **Try it — alpha-locked recolor**
> 1. Draw a character on one layer (transparent background).
> 2. Toggle the lock icon on that layer.
> 3. Take a giant brush and slosh new color over the whole canvas. Notice it only paints inside the silhouette.

### Several layers at once

`Ctrl`+click layers to select more than one. Then a change on any of them goes to all of them:

- **Eye** and **Alpha Lock** — every selected layer becomes what the one you clicked becomes, also when they were mixed before.
- **Blend mode** — all of them take it.
- **Opacity** — if they are all the same, they take the new value. If they differ, they go up or down together and keep their distance. You can drag past 0 or 100 % and back, and the distance is still there until you let go.

A click on a layer that is not selected changes only that one.

**Drag** any of the selected layers and they all move, side by side, to the blue line. Hold **`Alt`** in the drag to leave them where they are and put **copies** there: the line turns yellow and shows **+** and how many. One undo takes the copies away again. It works with a single layer too.

### The layer bar

A bar under the panel's title holds the controls for the **current layer**, and two for **all layers**:

- **Blend mode** (the dropdown) — click it for the list, or use the mouse wheel on it: one mode a notch, stopping at NORMAL and at LUMINOSITY. A middle click is NORMAL again. (Settings → GENERAL → THE WHEEL GOES ROUND AT THE ENDS if you would rather have it go on at the other end. Both work the same on every blend mode list.)
- **Eye** — hide every visible layer. Click it again to show those same layers again; a layer you had hidden before stays hidden.
- **Lock** — Alpha Lock on every layer but the current one, so nothing else can be painted by accident. Click it again to unlock all layers.
- **Opacity** (the slider) — click or drag along it, use the mouse wheel on it, or point at it and press `1` … `9`, `0` for 10 % … 100 % (anywhere else those keys set the paint opacity).

**Right-click the bar** to put it **at the bottom** (over the buttons), back **at the top**, or **hide** it. With the bar hidden, **Show Layer Bar** is in the layer's right-click menu, under **This Panel**. It is also in **Settings → Panels → Layer Bar**, and `LAYER_PANEL_BAR=TOP|BOTTOM|OFF` in `DRAW.cfg`. The Command Palette has **Layer Opacity −10 % / +10 %**, **Show / Hide All Layers** and **Lock All Layers but the Current One / Unlock All**, to put on keys of your own.

### What the marks in a row mean

Names start in one line on the left. Everything DRAW has to say about a layer sits on the right, just before the opacity bar. Rest the pointer on a mark to read what it is.

| Mark | Means |
|---|---|
| A picture of the kind, or `[T]` text, `[AI]`, `[C]` clip | What kind of layer it is. Pixel layers have none. On a code layer it is a button: run it again, or open its code. |
| A blend picture (a box with two bars for Pass Through) | The blend mode, when it isn't Normal. |
| **FX** | Live effects. Click it to open them. Dim means switched off, red means one has a mistake. |
| A crossed-out brush | You can't paint here: a group, or a layer DRAW draws for you. |
| A film strip with an arrow | Same on every frame. |
| **R** | Reference layer: shown, left out of exports. |

When the panel is too narrow for all of them, the ones that only inform go first. FX and a code layer's button stay.

A theme can bring its own pictures: `IMAGES/LAYERS/layer-type-text.png`, `layer-icon-fx.png` and so on. DRAW uses each one as soon as it exists.

### Layer thumbnails

**Settings → Panels → Thumbnails** puts a small picture of each layer before its name: **Off**, **Tiny** (16 px), **Small** (32 px) or **Medium** (48 px). The rows grow to fit. In an animation a thumbnail shows the current frame. Two more settings sit under it:

- **Thumbnail Shows** — **Content** (the default) zooms in on what's on the layer: the box round its non-transparent pixels, so a small logo on a big canvas is still easy to see. An empty layer shows just the checkerboard. **Canvas** shows the whole canvas, the same framing for every layer.
- **Min Crop (px)** — for Content, the smallest area a thumbnail shows, in canvas pixels each way (default 16). It caps the zoom, so a single dot stays a dot instead of filling the thumbnail. Set it to 1 for no limit.

**Right-click a thumbnail** for the same choices in place: **Tiny**, **Small** or **Medium** (the current size is checked), **Show Content** or **Show Canvas**, and **Hide Thumbnails**. With thumbnails off, **THIS PANEL → SHOW THUMBNAILS** in the layer's right-click menu brings them back (Small). A pick is saved like the setting.

**Selections from thumbnails.** `Ctrl`+click a layer's thumbnail and the selection becomes that layer's pixels, without changing the current layer (the same as **Selection from Layer**). `Ctrl+Shift`+click another layer's thumbnail to add its pixels. `Ctrl+Shift`+click a layer that is already in to take its pixels out again: where another layer in the selection has pixels too, those stay selected. `Ctrl+Shift`+click a thumbnail on a selection made some other way (a marquee, Select All) to add to it.

In `DRAW.cfg`: `LAYER_THUMBNAILS=OFF|TINY|SMALL|MEDIUM`, `LAYER_THUMBNAIL_FIT=CONTENT|CANVAS`, `LAYER_THUMBNAIL_MIN_CROP=16`.

<div class="page-break"></div>

## Blend Modes — All 19 Explained

<!-- films: 4.03 -->
<a href="https://youtu.be/oaw9PWwTD78" title="Blend modes, shadow and light"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Blend modes, shadow and light](https://youtu.be/oaw9PWwTD78)
<!-- /films -->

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

To step through the blend modes without opening the dropdown, turn the **mouse wheel** over it in the layer bar. It stops at NORMAL and at LUMINOSITY; **Settings → General → THE WHEEL GOES ROUND AT THE ENDS** makes it start again at the other end. A middle-click is NORMAL.

> 🎨 **Try it — three-layer lighting study**
> 1. Base sprite on layer 1, Normal mode.
> 2. Layer 2: Multiply mode, paint cool desaturated tones for shadows.
> 3. Layer 3: Screen (or Add) mode, paint warm highlights.

<div class="page-break"></div>

## Layer Groups, Symbols & Advanced Operations

<!-- films: 4.07 -->
<a href="https://youtu.be/3SdsnRfk9Jg" title="Layers, the fine tricks"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Layers, the fine tricks](https://youtu.be/3SdsnRfk9Jg)
<!-- /films -->

> 🎯 **Goal:** Organize complex artwork.

### Groups

<!-- films: 4.04 -->
<a href="https://youtu.be/zwjqhzWIWLA" title="Layer groups"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Layer groups](https://youtu.be/zwjqhzWIWLA)
<!-- /films -->

| Action | Shortcut |
| --- | --- |
| Create empty group | `Ctrl+G` |
| Group selected layers | `Ctrl+Shift+G` |
| Ungroup | `Ctrl+Shift+U` |

With the **Move tool**, a layer in a group moves alone. Select the group's own row to move everything in it.

Groups can be nested arbitrarily and use a special **Pass Through** blend mode that lets each child blend naturally with what's below the group.

### Merge operations

- **Merge Down** — `Ctrl+Alt+E`
- **Merge Visible** — `Ctrl+Alt+Shift+E`
- **Merge Selected** — fold a multi-selection into one layer.
- **Merge Group to Single Layer** — flatten a group while preserving its visual result.

### Multi-layer selection

`Ctrl+Click` toggles individual selection. `Shift+Click` also works like `Ctrl` because Mac users need that. Once multiple layers are selected, every relevant operation — clear, fill, flip, scale, rotate — runs against the whole selection. There is also `Select All in Group`.

### Alignment & distribution

<!-- films: 4.05 -->
<a href="https://youtu.be/ePVyrjWf_Ik" title="Line up and spread layers"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Line up and spread layers](https://youtu.be/ePVyrjWf_Ik)
<!-- /films -->

DRAW provides six alignment commands (Left / Center H / Right and Top / Middle V / Bottom) and two distribution commands (horizontal, vertical). Combined with multi-layer selection, this is the fastest way to lay out drawn objects in pleasing ways.

<div class="page-break"></div>

### Symbol Layers

<!-- films: 4.06 -->
<a href="https://youtu.be/xxAPTp04qfY" title="Symbols, draw once, use often"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Symbols, draw once, use often](https://youtu.be/xxAPTp04qfY)
<!-- /films -->

A **Symbol Parent** (the original) can have any number of **instances**. Paint on the original, and when you let go every instance shows it - and an undo takes it back everywhere. Each instance has its **own place, size, flip and rotation** (Move tool, V). Use this for repeated elements like coins, enemies, tiles, or recurring UI components.

- **Layer → Create Instance** puts one on a new layer above the original. **Select Parent** goes from an instance to its original.
- **Detach Instance** makes an instance a layer of its own. It keeps what it shows and no longer follows.
- **Rasterize Symbol** makes the original a normal layer again, and all its instances with it.
- An instance itself can't be painted on. **Sync Symbols** draws all instances again; you should never need it.

Create them via `Layer → New Symbol Layer` or `Layer → Convert to Symbol`.

<div align="center">
  <img src="images/ch04-symbol-layers.png" alt="Chapter 4 - Symbol Layers" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

### Code Layers

<!-- films: 9.01 -->
<a href="https://youtu.be/02nyGd94u_c" title="Code layers, a first look"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Code layers, a first look](https://youtu.be/02nyGd94u_c)
<!-- /films -->

A **code layer** is a layer whose picture is drawn by a small QB64-PE program — a `.DRAW.BAS` file. DRAW compiles the program, runs it, and puts the PNG it writes on the layer. Change the program, save it, and the layer redraws itself. Plasma, starfields, fractals, mazes, clocks: anything you can program, you can layer.

**Making one**

- `Layer → New Layer of Kind → New Code Layer...` — pick a `.draw.bas` file, or type a new name: DRAW writes a starter program from its template and opens it in your editor.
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
- **TURN IT INTO → PIXELS (RASTERIZE CODE)** — turn it into an ordinary picture layer you can paint on (undoable).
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

### DRAW String Layers

<!-- films: 9.04 9.05 -->
<a href="https://youtu.be/jOSK9mmlG38" title="Draw with letters, the DRAW string"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Draw with letters, the DRAW string](https://youtu.be/jOSK9mmlG38) · <a href="https://youtu.be/zi5AW7ObKQc" title="A picture that draws itself"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A picture that draws itself](https://youtu.be/zi5AW7ObKQc)
<!-- /films -->

A **DRAW string layer** holds one QB64 `DRAW` command string — `C4 R10 D10 L10 U10` — and draws it with QB64-PE's own `DRAW`, inside DRAW: nothing to compile, nothing to trust, it redraws as you type. `Layer → New Layer of Kind → New DRAW String Layer` (or the command palette) adds one, a star in the foreground colour from the middle of the canvas.

**The DRAW String panel.** While a DRAW string layer is the current layer, a panel under the canvas shows its string as code (`View → Panels → DRAW String` turns it off and on):

- **Colours by kind**: moves (`U D L R E F G H M`), the prefixes `B` and `N`, pen state (`C S A TA`), paint (`P`), calls (`X`), numbers, and in an expression the quotes, `+`, `VARPTR$(...)` and comments. The colours are theme keys (`STRED_*`).
- **Mistakes underlined**: a command QB64 would refuse gets a red zigzag line, and the line under the editor says what is wrong.
- **Live**: every keystroke redraws the layer. A burst of typing is one undo step (it ends when you stop for a moment, press `Esc` or click elsewhere); `Ctrl+Z` / `Ctrl+Y` work while you type.
- **Help**: point at a command (or put the cursor in it) and the line under the editor says what it does — `R10: right 10 units` — while the reference card on the right (when the panel is wide enough) lights its row.
- **Bytes**: the string's length, for DRAW golf.
- **Editing keys**: arrows, `Home` / `End` (`Ctrl` = the whole string), `Ctrl+←/→` a word, `Shift` to select, `Ctrl+A / C / X / V`, double-click selects a command. While the editor has the keyboard DRAW's own shortcuts wait; `Esc` or a click outside gives them back.
- **Variables without quotes**: type `VARPTR$(name)` straight into the string — `N15 ND15 X VARPTR$(PART$) R=VARPTR$(SIZE%)` — and its input appears in Layer Properties. No quotes and no `+` are needed (they still work).
- **Each number its own `=`**: QB64 reads a variable only right after `=`, so a command with two numbers needs two: `P=VARPTR$(FILL),=VARPTR$(BORDER)` (in a program `"P=" + VARPTR$(FILL) + ",=" + VARPTR$(BORDER)`). Without the second `=` QB64 stops with *Illegal function call*, and so does `"," + VARPTR$(BORDER)`. The panel says so and where; press **F8** in the editor, or click the help line, and DRAW writes the missing `=` for you (`C VARPTR$(K)` becomes `C =VARPTR$(K)` the same way). It is part of the typing's undo step.
- **Step through it**: the row of buttons under the editor watches the string draw, a command at a time. What is drawn so far is solid, the rest faint, and a small arrow on the canvas (the turtle) shows where the pen is, which way it points (`A` / `TA`) and its colour. The command just drawn is lit in the editor, and the line under it says what it was, with the pen's place, angle and scale.

  | Button | Key (while the editor has the keyboard) | What it does |
  |---|---|---|
  | `\|<` | | Back to the start: nothing drawn yet |
  | `<` | `Shift+F10` | Back one command (over an `X` substring) |
  | `>` | `F10` | The next command; an `X` substring runs whole |
  | `IN` | `F11` | The next command, into an `X` substring |
  | `OUT` | `Shift+F11` | To the end of the substring you are in (outside one: the end) |
  | `>\|` | | To the end: all drawn |
  | `PLAY` / `PAUSE` | `F5` | Play the commands one after another |
  | `STOP` | `Shift+F5` | Stop stepping: the layer is drawn whole again |
  | `-` / `+` | | Play speed, 1 to 60 commands a second (`DRAW_STRING_STEP_SPEED` in DRAW.cfg) |

  Click or drag the bar on the right to go to any command. Stepping makes no undo step and does not change the layer; you can keep editing while you step. Any command you run meanwhile (an export, *Copy Merged*, a merge or flatten) sees the whole drawing, never the faint part, and the stepping carries on after it. It stops when you pick another layer, hide the panel or save. On a document with frames, a layer drawn frame by frame (keyframed values, or *REVEAL*) is stepped through on the frame on show, with that frame's values; go to another frame and the stepping follows it there.
- **Its colours are the theme's**: besides the command colours, `STRED_HOVER` is the command under the pointer, `STRED_SELECT` selected text, `STRED_STEP` the step just drawn, `STRED_STROKE` / `STRED_HANDLE` the outline on the canvas and its end points, `STRED_LABEL_BG` / `STRED_LABEL_FG` the LABELS. In Theme Edit (Ctrl+Alt+`) the panel's CODE EDITOR, REFERENCE CARD and HELP LINE, and the DRAW STRING STROKES / LABELS on the canvas, are parts you can pick.
- **Strokes and commands**: click a line on the canvas (with a painting tool — it can't paint this layer anyway) and its command is selected in the editor. Point at a command in the editor, or select one, and its strokes are outlined on the canvas (`STRED_STROKE` in the theme): lines thick with a ring at their end, `B` moves dotted, `P` fills as a cross.
- **Record**: press **REC** at the end of the step row (or run *DRAW String: Record* from the command palette) and draw on the canvas with a painting tool: each stroke is added to the end of the string as you draw. It starts with a `B` move from where the pen was (relative, so the Move tool still moves everything), then the stroke's corners: straight runs along DRAW's eight directions become `U D L R E F G H` (a run merged: `R1 R1 R1` is `R3`), anything else `M+x,y`; a stair-step pixel line becomes one `M`. Hold **Shift** to snap every part to the eight directions. If the string left the pen turned or scaled, `TA0 S4` comes first. Each stroke is one undo step; press REC again to stop.
- **Drag an end point**: a line's end point you can drag shows a square (white; `STRED_HANDLE` in the theme) when the line is outlined. Drag it (or any end point, with a painting tool) and its command's number is written again as you go: `U D L R E F G H` get the new length along their direction (turned by `TA` and counted in `S` units, never below 0), `M x,y` the new point, `M +x,y` new offsets. The layer redraws live; the whole drag is one undo step. Only commands written with numbers can be dragged — not ones whose number is a `VARPTR$`, and not those inside an `X` substring.

Its string and settings are also in the **Layer Properties** panel:

| Input | What it does |
|---|---|
| **DRAW** | The string, in a box several lines tall (line breaks count as spaces; in an expression a `'` comment runs to the end of its line): every command QB64 knows — `U D L R E F G H`, `M x,y` / `M +x,-y`, the `B` (move without drawing) and `N` (draw and come back) prefixes, `C`, `P fill,border`, `S`, `A`, `TA` — or a QB64 string expression: `"R=" + VARPTR$(size%) + "D10"`. |
| **X**, **Y** | Where the pen starts, in canvas pixels (it moves there; nothing is drawn). Or pick the **Move tool** and drag the layer: the drag changes X and Y (one undo step), and the arrow keys nudge them (`Shift` = a bigger step). |
| **COLOR** | The pen's colour before any `C`. |
| **COLORS** | **PALETTE**: `C` and `P` take indexes into the palette strip, and the layer redraws when the palette changes. **RGB**: 32-bit values, as QB64 takes them on a 32-bit screen (`4294901760` = `&HFFFF0000`, red). |
| **SCALE**, **ANGLE** | `S` and `TA` before the string: 4 = a pixel a step; the whole drawing turned. |
| one per variable | Each `VARPTR$(name)` gets an input: a number after `=` (`R=` + `VARPTR$(n%)`, or `R=VARPTR$(n%)` typed into the string), a string of DRAW commands after `X` (`"X" + VARPTR$(part$)`, or `X VARPTR$(part$)`). |

Middle-click any input to put it back to its first value. **RANDOM** (the panel's bar) keeps the drawing on the canvas: X and Y land inside it, COLOR is a palette index (or an opaque RGB colour), SCALE stays 1–16 and a variable 0–64; COLORS is left alone.

**Presets.** The PRESET box on the panel's bar starts with twenty examples (scroll the mouse wheel over it to step through them):

| Group | Presets |
|---|---|
| **SHAPE** | arrow, asterisk, diamond, house, plus, spiral, square, stairs, star, triangle, zigzag — drawn in your COLOR, so pick one first |
| **FILL** | a flag (palette colours), a heart and a target (32-bit colours) — `P` fills inside a border |
| **FUN** | BIG + SMALL (one shape at two `S` scales), HI! (letters from `M` moves) |
| **VAR** | BOX W X H, PINWHEEL, ROSETTE, SUNBURST (RGB) — strings built from `VARPTR$`: each brings its own variable inputs, so change W or RAY and watch it redraw |

**Copy as QB64.** *Layer > DRAW STRING > COPY DRAW STRING AS QB64* puts QB64-PE statements that draw the layer on the clipboard, ready to paste into a program with a 32-bit screen (`SCREEN _NEWIMAGE(640, 480, 32)`): a comment naming the layer, one `DRAW` for where it starts (`BM x,y C... S4 TA0`), then your string. When the string draws the same on a 32-bit screen (COLORS is RGB, or it has no `C` / `P`), it is copied as you wrote it, each `VARPTR$` variable `DIM`'d with its value. Otherwise it is copied *baked*: one `DRAW` of what DRAW really gets — palette colours as 32-bit values, `X` substrings written in, variables' values as numbers (listed in a comment). A value no number in a DRAW string can say (a negative absolute `M` x) stays a variable. The values are the ones the layer has now.

**Export as a program.** *File > QUICKBASIC > EXPORT DRAW STRINGS AS A PROGRAM...* (or `--export picture.draw.bas`) writes one QB64-PE program that opens a canvas-sized 32-bit screen and draws every shown DRAW STRING layer, bottom to top, then waits for a key. Each layer draws on an image of its own and is put over the ones below, so a `P` fill only sees its own lines, as in DRAW. Layers of other kinds are named in a comment and left out; an empty layer adds nothing, and a bottom layer of one colour becomes the screen's backdrop (`CLS`). When nothing else is left, the program says **MADE WITH DRAW**: it is the whole picture. A layer's opacity and blend mode are not kept (a comment says so).

**Labels.** The panel's **LABELS** button (or *DRAW String: Labels* in the command palette) writes each drawing command's text on the canvas beside its stroke, for screenshots and tutorials. A `VARPTR$` number shows its value (`R=VARPTR$(N)` is labelled `R0` while N is 0), and `B` moves and colour changes have no label. Labels that would cover another one move to the other side or further out, or are left off: zoom in to fit more. The labels are drawn over the canvas only; they are never part of the layer or of an export.

**Reveal over the frames.** On a document with frames (a sprite sheet: ANIM), a DRAW STRING layer's *REVEAL* setting in LAYER PROPERTIES draws a little more of the string in each frame's cell, so playing the frames shows it being drawn. **EVEN** spreads the string over all the frames (the last frame shows all of it). **PER FRAME** adds *REVEAL_N* drawing commands a frame, then holds the finished picture. Only commands that draw count (lines and fills, not colours or `B` moves). Inserting or deleting frames redraws the layer for the new count. The frames export like any animation (*ANIM > EXPORT*, `--export-anim out.gif`).

**Convert a pixel layer.** *Layer > DRAW STRING > CONVERT TO DRAW STRING* traces the current pixel layer into a new DRAW STRING layer above it that draws exactly the same pixels. Each colour is walked as strokes along its pixels (`U E R F D G L H` runs, `R0` for a pixel alone, `BM` to jump to the next stroke). A stroke never crosses another colour, so nothing is painted over. The colours are palette numbers when every one is in the palette, else 32-bit values. Half-transparent pixels are drawn solid (the status line counts them). The pixel layer stays as it was, under the new one, so hide it to see the DRAW STRING on its own. It works best on pixel art: about 1.7 bytes a pixel, at most 256 colours. On the command line: `--draw-string-trace` (the opened picture's layer).

**From an SVG.** *Layer > NEW LAYER OF KIND > NEW DRAW STRING FROM SVG...* reads an `.svg` file's shapes (paths with every command including arcs, lines, polylines, polygons, rectangles with or without round corners, circles, ellipses) and draws their outlines as DRAW moves. Group and element transforms and the `viewBox` are applied, and each shape takes its stroke colour (else its fill colour). Curves are cut into straight moves that stay within half a pixel of the curve. Moves along a row, a column or a diagonal become letter runs (`R20`, `F5`), others `M+x,y`. One SVG pixel is one pixel; a picture bigger than the canvas is made smaller to fit. Text, images and `<use>` are left out, and the status line names them. On the command line: `--draw-string-svg FILE`.

**Linked to a file.** A DRAW STRING can come from a file instead of living in the document: *Layer > DRAW STRING > LINK DRAW STRING TO A FILE...* picks a `.txt` or `.bas` file, or type its path into *LAYER PROPERTIES > SOURCE > FILE*. DRAW reads the file now and again whenever it changes (it looks twice a second), so you can write the string in your own editor and watch the canvas follow. In a `.txt` the lines are joined with spaces, and a line starting with `'` is a note. In a `.bas`, *WHICH* says which `DRAW` to use. A number picks the program's first, second, third `DRAW` (empty = the first); a name picks `DRAW HOUSE$`, or the string `CONST` or variable `HOUSE$` even if it is never drawn (the `$` may be left off). A `DRAW` built from pieces reads as it does for an import (see below), and its `VARPTR$` variables take the program's values. The status line says when the string was read again, or why it could not be (a missing file keeps the string as it was). The document keeps the last string read, so it still opens without the file. Clear *FILE* to keep the string in the document again. Linking is one undo step; reading the file again is not. On the command line: `--draw-string-set LINK=FILE` (and `LINK_DRAW=`).

**Into a TEXTMODE layer.** *Layer > DRAW STRING > DRAW STRING INTO TEXTMODE* lays the current DRAW STRING layer's picture on the nearest TEXTMODE layer under it and turns it into half-blocks, the same way the drawing tools draw on a TEXTMODE layer. *PAINT WITH*, the character brush and the alpha lock apply as they do to a stroke, and a colour the cells already show still counts. A thin line becomes the halves it passes through, so draw with `S` (scale) for bolder lines. The whole change is one undo step. Afterwards the DRAW STRING layer is hidden (its picture is in the cells now) and the TEXTMODE layer is current. On the command line: `--textmode ansi --draw-string "..." --draw-string-textmode --export art.ans`.

**Import from a program.** *File > QUICKBASIC > IMPORT DRAW STRINGS FROM A PROGRAM...* reads a `.bas` file and finds its `DRAW` statements. A menu offers them all as one layer, each as its own layer, or any one of them. A string built from pieces comes in when DRAW can work out every piece: literals, `+`, string variables and `CONST`s set earlier to plain values, `STR$`, `CHR$`, `LTRIM$` / `RTRIM$` / `_TRIM$`, and `VARPTR$(name)`. A `VARPTR$` becomes the layer's variable, holding the value the program gave it. A `PSET` / `PRESET (x, y)` before a `DRAW` sets where it starts. Otherwise each layer starts where the one before it left the pen, with that pen's colour, scale and angle, as the program would draw it. A program's first `DRAW` starts in the middle of its `SCREEN`. A `DRAW` that uses something DRAW cannot know (a value read from a file, a loop counter) is left out, and the status line says which and why. The whole import is one undo step. On the command line: `--draw-string-import FILE` (each its own layer) or `--draw-string-import-one FILE`.

A preset leaves X and Y alone: it draws where the layer already is. Save your own with SAVE; they are kept per form, beside the examples. A string QB64 would refuse (`R10 Q5`) is not drawn: the layer keeps its picture, its button turns red, and hovering it says what is wrong and where. Like a code layer it is read-only (rasterize it to paint on it), every change is one undo step, presets and keyframes work, and the `.draw` keeps it. From the command line: `--draw-string "C4 R10 D10" --draw-string-set X=5 --draw-string-set Y=5` (`V_<NAME>=` for a variable). Pixels are square: a 32-bit picture has no SCREEN 1–13 aspect correction.

---

➡️ Next: [Chapter 5 — Selection & Clipboard](05-selection-clipboard.md)
