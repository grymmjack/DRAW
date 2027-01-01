# Chapter 23 — 🧩 Code Layers

> 🎯 **Goal:** Make layers that draw themselves. A code layer's picture comes from
> a small QB64-PE program: edit the program, save it, and the layer redraws.

<!-- films: playlist 9 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLXrYICT3E7UM" title="DRAW in detail 9: Code, shaders and 3D"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 9: Code, shaders and 3D](https://www.youtube.com/playlist?list=PLXrYICT3E7UM)
<!-- /films -->

A **code layer** is a layer whose picture is drawn by a small QB64-PE program, a
`.DRAW.BAS` file. DRAW compiles the program, runs it, and puts the PNG it writes on
the layer. Edit the program, save it, and the layer draws itself again.

Plasma, starfields, fractals, mazes, a clock that keeps time: if you can program it,
you can layer it. Paint over a code layer on other layers, blend it, fade it, group
it, export it. It behaves like any other layer, except that its pixels come from its
program.

DRAW ships samples to try in `SAMPLES/CODE-LAYERS` (the same text is its `README.md`).
This chapter explains everything about code layers:
how to make one, how a program talks to DRAW, when layers redraw, how they are saved,
and what to do when something goes wrong.

---

## Contents

1. [Quick start](#quick-start)
2. [The samples](#the-samples)
3. [What you need](#what-you-need)
4. [Making a code layer](#making-a-code-layer)
5. [Writing a code layer program](#writing-a-code-layer-program)
6. [Directives: the `'$DRAW:` lines](#directives-the-draw-lines)
7. [What DRAW tells your program](#what-draw-tells-your-program)
8. [Inputs: the LAYER PROPERTIES panel](#inputs-the-layer-properties-panel)
9. [The layer in DRAW](#the-layer-in-draw)
10. [When a code layer redraws](#when-a-code-layer-redraws)
11. [Saving, moving and sharing](#saving-moving-and-sharing)
12. [Trust: code layers are programs](#trust-code-layers-are-programs)
13. [Settings > CODE](#settings--code)
14. [Editing the source](#editing-the-source)
15. [The compile log](#the-compile-log)
16. [From the command line](#from-the-command-line)
17. [Troubleshooting](#troubleshooting)
18. [Platform notes](#platform-notes)
19. [Effects: programs that change a picture](#effects-programs-that-change-a-picture)

---

## Quick start

<!-- films: 9.01 -->
<a href="https://youtu.be/02nyGd94u_c" title="Code layers, a first look"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Code layers, a first look](https://youtu.be/02nyGd94u_c)
<!-- /films -->

1. Start DRAW.
2. **FILE > OPEN...** (`Alt+O`) and pick `SAMPLES/CODE-LAYERS/SUNSET.draw.bas`.
3. DRAW opens a new 320 x 200 picture with one code layer, **SUNSET**. Its code
   button (on the layer's row) turns while the program compiles and runs. A moment
   later the sunset is on the layer.
4. Under the Layers panel, **LAYER PROPERTIES** shows SUNSET's inputs. Drag **SUN
   HEIGHT** and the sun moves; untick **SUN GAPS**, set **HILLS** to 1.
5. Right-click the layer and choose **EDIT SOURCE**. The program opens in your editor.
   Change `SEED` near the top, save, and watch the hills change in DRAW.

That's all there is to it. The program is ordinary QB64-PE: it draws on an image and
saves that image as a PNG where DRAW asks.

You can also **drag** any `.draw.bas` file from your file manager onto DRAW's canvas.
It becomes a code layer in the open picture.

---

## The samples

<!-- films: 9.10 7.13 -->
<a href="https://youtu.be/9ahbxpehxTw" title="A New Year's show in one layer"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A New Year's show in one layer](https://youtu.be/9ahbxpehxTw) · <a href="https://youtu.be/dXpEjbygjFM" title="Direct the ball drop"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Direct the ball drop](https://youtu.be/dXpEjbygjFM)
<!-- /films -->

| File | What it draws | Redraws |
|------|---------------|---------|
| `PLASMA.draw.bas` | A classic sine plasma, in full colour. Its waves move with the clock, so each run is a little different. Add `'$DRAW:REFRESH EVERY 2` to watch it flow. **Inputs**: SPEED, WAVE SIZE, BANDS and COLORS (rainbow, fire, ice, mono). | when saved |
| `STARFIELD.draw.bas` | Twinkling stars on a **transparent** layer. Put it over your own sky. Click the code button to re-twinkle. | when saved |
| `MANDELBROT.draw.bas` | The Mandelbrot set, smoothly coloured. Change `CX#`, `CY#` and `ZOOM#`, save, and it draws the new view. Opens at 480 x 320. | when saved |
| `MAZE.draw.bas` | A new maze on every run. Its corridors are DRAW's **grid cells**: set the grid size first (it reads `DRAW_DO_GRD_W` / `DRAW_DO_GRD_H`). White walls, transparent floor. | `MANUAL`: click the button |
| `SUNSET.draw.bas` | A gold-to-violet sky, a banded retro sun and three ranges of hills. Change `SEED` for other hills. **Inputs**: SUN HEIGHT, SUN SIZE, SUN GAPS and HILLS. Opens at 320 x 200. | every 2 seconds |
| `RINGS.draw.bas` | Rings out from the middle: round, square or diamond, with a twist, a see-through gap and four palettes. Its form is **its own HTML file**, `RINGS.html` + `RINGS.css` beside it (see [A form of your own](#a-form-of-your-own)). It uses `DRAW-LAYER.BM`, a copy of which sits beside it. | when saved |
| `KALEIDO.draw.bas` | A kaleidoscope: random shapes thrown into one wedge, then turned and mirrored around the middle. Its form (`KALEIDO.html` + `.css`): **tabs**, a segmented row, a seed with a NEW SEED button, a switch. | when saved |
| `LIFE.draw.bas` | Conway's Game of Life and its cousins, run some generations from a random start, drawn as cells (coloured by age or neighbours). Its form: a dropdown of **grouped rules**, a number box with buttons, a radio group, a RESEED button. | when saved |
| `CITY.draw.bas` | A skyline: hazy far towers, lit windows, antennas, a billboard with **your own words**, a sky for the time of day, a river. Its form: **radio buttons** in fieldsets, a text field, a slider shown only when lights are on. | when saved |
| `BANNER.draw.bas` | Big pixel lettering in QB64's 8x16 / 8x8 font: outline, shadow, wave, slant and fills (gradient, stripes, rainbow, chrome, LED). Its form: a **multi-line text box**, tabs, grouped fills, colour fields, toggle buttons. | when saved |
| `ISLAND.draw.bas` | A map of an island from above: noise hills, beaches, a climate's colours, hill shading and contour lines. Its form: a seed + NEW ISLAND, a **grouped climate list**, a tide **progress bar**, sections, a RESET button. | when saved |
| `SPIRO.draw.bas` | A spirograph (hypo- or epitrochoid) with a glow, dots, an even-odd fill and a gradient ink. Its form: gear sliders, **toggle buttons**, **colour fields**, a switch that greys INK2 (`enable-if`). | when saved |
| `TILES.draw.bas` | Truchet tiles: arcs, mazes, bars, triangles, pies, dots, with a bias, two inks and a grid. Its form: the patterns are **pictures** (`<img>`, `TILES-IMAGES/`), a SHUFFLE button, grouped palettes. | when saved |
| `WEAVE.draw.bas` | Woven cloth: warp and weft stripes in plain, twill, basket or satin - a tartan in a few stripes - rotated, shaded, fuzzy. Its form: WARP / WEFT / WEAVE **tabs**, colour fields, a segmented weave, a progress bar. | when saved |
| `GRID.draw.bas` | A grid of any kind: square, graph paper, dots, brick, log paper, isometric (true or pixel 2:1), triangle, hex, polar, and a synthwave **perspective** floor (with a ceiling for a tunnel). Key SHIFT Y over the frames and the floor rolls. Its form: a **grouped KIND list**, controls that show only for their kind (`show-if`), colour fields. | when saved |
| `VAPORWAVE.draw.bas` | A 1980s synthwave scene: a sunset or night sky with stars, a sun cut by bands, wireframe or solid mountains, palms, a glowing grid floor (grid, rays, rows or dots), **chrome lettering** and scanlines. Key SCROLL from 0 to one step less than the CELL size (CELL 20 over 20 frames: 0 to 19) and the floor rolls without a stop. Its form: SKY / LAND / FLOOR / FX **tabs**, dropdowns, colour fields, a text field. | when saved |
| `MOIRE.draw.bas` | Two sets of rings, stripes or squares laid over each other: a moire where they cross. It also **runs on its own with its form** (set `$LET STANDALONE = 1` at its top): build it and run it with no arguments, and a window shows the picture beside the same form (see [On its own, with its form](#on-its-own-with-its-form)). **Inputs**: SHAPE, SPACING, SPREAD, TURN, INK, PAPER, SOFT EDGES. Opens at 320 x 200. | when saved |
| `GAMUT.draw.bas` | An arcade game's **title screen**: a big title (11 fonts, 5 styles, a wave, glow), a synthwave grid or stars or your own picture, an emblem, a high score table with you in it, lives, PRESS [KEY] TO START, marching invaders, a coin-op corner, credits, scanlines and curved glass. Its form (`GAMUT.html` + `.css`) uses **every control there is** - the comment at its top says where each one is: tabs, a tree, two tables, a menu and a right-click menu, a picture browser, lists of one and of many, a key field, file / folder / save fields, a meter, an accordion and the rest. Animated over frames, it moves. It also runs on its own with its form (`$LET STANDALONE = 1`). Opens at 480 x 360. | when saved |
| `BALLDROP.draw.bas` | The **New Year's ball drop**: a countdown, a crystal or disco ball, a city that the fireworks light up, twelve kinds of shells with adjustable physics, a **show script** of your own, and a drone show that builds any **SVG logo**, dances and blows it up. Key **CLOCK** and the whole evening plays; it writes its own **soundtrack** for the X-sheet, and runs on its own as a live countdown. [`BALLDROP.md`](../../SAMPLES/CODE-LAYERS/BALLDROP.md) is its guide, with a keyframe tutorial; `BALLDROP-DEMO.draw` is keyed and ready to play. Opens at 320 x 200. | when saved |
| `CLOCK.draw.bas` | An analog clock showing the time now, on a transparent layer. | `EVERY 5` seconds |
| `DRAW-VARS.draw.bas` | Prints every value DRAW gives a program (canvas size, grid, colours, layer state...). Run it to see what your own programs can read. Opens at 640 x 400. | when saved |

"When saved" is the default (`AUTO`): the layer redraws when you save the
`.draw.bas` file. You can change that in Settings > CODE or with a
[`'$DRAW:REFRESH`](#directives-the-draw-lines) line in the file.

### More samples, in folders

| Folder | What is in it |
|--------|---------------|
| `TUTORIAL/` | **A code layer from scratch**, in six steps: a star drawn by a plain program (`STEP1`), then given inputs (`STEP2`), a form of its own (`STEP3`), CSS (`STEP4`), tabs, show-if and a palette list (`STEP5`) and motion over frames (`STEP6`). [Code layer forms](24-code-layer-forms.md) walks through each step. |
| `LEARN/` | Eleven short lessons, numbered: hello, inputs, layout, an HTML form, see-through pixels, fast pixels, text, pictures, random seeds, frames and errors. Each one is small enough to read in a minute. |
| `DEBUG/` | Tools for while you work: rulers, a grid and guides (`DEBUG-RULER`); test cards for colour and alpha (`DEBUG-COLORS`); which frame is this and when was it drawn (`DEBUG-FRAMES`); every `DRAW_<NAME>` a run was given, on the layer (`DEBUG-VARS`). |
| `UI/` | Fourteen pieces of user interface drawn by code, for mock-ups and game screens: a badge, button, checkbox, dialog, menu, panel, progress bar, scrollbar, slider, tabs, text field, toolbar, tooltip and window, each with its own form and presets. `UI/README.md` lists them. |

Every sample with a form comes with **factory presets**: pick one from the presets
bar on top of its form (see [Kept with the picture](#kept-with-the-picture)).

---

## What you need

**QB64-PE**, the compiler that turns `.BAS` programs into programs your computer
runs. Get it from <https://www.qb64phoenix.com>. DRAW looks for it on its own: on the
`PATH`, in `~/git/qb64pe`, and in the usual install places for your system. If DRAW
says `QB64PE NOT FOUND - SET ITS PATH IN SETTINGS > CODE`, point **Settings > CODE >
COMPILER** at the `qb64pe` program (`qb64pe.exe` on Windows).

Nothing else. DRAW does the compiling and running itself, in the background, while
you keep drawing.

---

## Making a code layer

<!-- films: 9.03 -->
<a href="https://youtu.be/zro9ACZ8Iz8" title="Write your own code layer"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Write your own code layer](https://youtu.be/zro9ACZ8Iz8)
<!-- /films -->

There are five ways in.

| Way | Result |
|-----|--------|
| **Layer > NEW LAYER OF KIND > NEW CODE LAYER...** | A file picker for `.draw.bas` files. Pick one, or type a new name in **NAME** and click **MAKE IT**: DRAW writes a starter program there from its template, adds the layer, and opens the new file in your editor. |
| **Drag** a `.draw.bas` file onto the canvas (or the layer panel) | A code layer in the open picture, at its canvas size. |
| **File > Import Image** a `.draw.bas` file | The same: a code layer in the open picture. |
| The **Browser** panel (View > Panels > BROWSER) | It lists `.draw.bas` files (under ALL SUPPORTED, or alone under CODE LAYERS). Double-click one: a **new picture** with it, as File > Open. Drag one onto the layer panel: a code layer in the open picture; onto the canvas: a new picture. |
| **File > Open** (`Ctrl+O`, or **OPEN...** `Alt+O`) a `.draw.bas` file, or name one on DRAW's command line | A **new picture** with the code layer on it. Its size comes from the file's `'$DRAW:SIZE` line, else from your NEW IMAGE default size. Opening one is not an undo step: the picture starts with a clean history. |

The file name must end in `.draw.bas` (any case: `.DRAW.BAS` works too).

### "Not a valid code layer"

DRAW checks a file before it adds it. It needs two things:

- the `'$DRAW:LAYER` line, so that no ordinary `.BAS` file ever runs by accident, and
- an assignment to `OUTPUT$`, the name of the PNG it writes.

If either is missing, DRAW names the file and lists what is missing:

```
MY-PROGRAM.draw.bas
- is not a valid code layer
  (missing '$DRAW:LAYER magic comment directive)
- is missing OUTPUT$ RGBA 32bit image render file

[ADD TO SOURCE]                                                        [OK]
```

**ADD TO SOURCE** puts the missing pieces into the file: the header block (after any
leading comments, `$` metacommands and `OPTION` lines) and the footer that saves the
image (before the first `SUB` / `FUNCTION`, or before the closing `END` / `SYSTEM`).
Then it adds the layer. Look over what it added: your program still has to draw on
the image.

---

## Writing a code layer program

Here is the template DRAW uses for a new code layer, without its opening comments:

```vb
'$DRAW:LAYER
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed ' an error ends the run with its message (DRAW shows it on the layer)
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)

' DRAW CODE LAYER processing here...
LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), _RGB32(255, 255, 255), B

_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE ' the message to the console (DRAW's log), not into the picture
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
```

Line by line:

| Line | Why |
|------|-----|
| `'$DRAW:LAYER` | Marks the file as a code layer. Required. |
| `$CONSOLE:ONLY` | No window. The program runs in the background and never pops up over DRAW. |
| `ON ERROR GOTO LayerFailed` | An error ends the run with its message: the part after `LayerFailed:` prints it for DRAW's log. |
| `OUTPUT$ = COMMAND$(1)` | The PNG DRAW wants. DRAW passes its path as the first argument. |
| `DO_CW&`, `DO_CH&` | The canvas width and height, the second and third arguments. |
| `_NEWIMAGE(DO_CW&, DO_CH&, 32)` | A 32-bit RGBA image the size of the canvas. Draw on this. |
| `_DEST OUTPUT_IMAGE&` | `PSET`, `LINE`, `CIRCLE`, `PRINT`... all go to the image. |
| `CLS , _RGBA32(0, 0, 0, 0)` | Start fully transparent, so the layers under it show through wherever you draw nothing. |
| `_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"` | Hand the picture to DRAW. |
| `SYSTEM 0` | Exit with code 0 = success. |

The fallbacks (`OUTPUT.PNG`, 320 x 200) let you run the program yourself outside DRAW
to test it: it writes `OUTPUT.PNG` beside itself.

### The rules

- **Draw on an image, never on a screen.** A `$CONSOLE:ONLY` program has no window, so
  `SCREEN`, `_DISPLAY`, `_LIMIT`-driven animation loops and input statements have nothing to
  work with. Make an image with `_NEWIMAGE`, set `_DEST` to it, draw, save.
- **Write the PNG to `OUTPUT$`.** Nothing else is read. If the program ends without
  writing it, the layer shows `NO OUTPUT IMAGE (OUTPUT$ NOT WRITTEN)`.
- **Exit 0.** Any other exit code counts as a failure (`PROGRAM EXITED 3`), and the
  layer keeps its old picture. You can use that on purpose: `SYSTEM 1` when your
  program finds something wrong.
- **Alpha counts.** The image is RGBA: transparent pixels let the layers below show
  through, and partly transparent ones blend. Use `_RGBA32(r, g, b, a)` for
  see-through colour.
- **Size.** An image bigger than the canvas is cropped; a smaller one sits at the top
  left. Use `DO_CW&` / `DO_CH&` and your layer will fit any canvas, including after
  **IMAGE > RESIZE CANVAS...** (which redraws every code layer at the new size).
- **Finish in time.** A compile or a run that takes longer than **Settings > CODE >
  TIME LIMIT** (120 seconds by default) is stopped.
- **Watch names.** QB64-PE reserves many words. `DIM OUTPUT AS STRING` fails with
  `Name already in use` (`OUTPUT` is a keyword), which is why the template uses
  `OUTPUT$`. The same goes for `pos`, `color`, `screen`, `width`, `timer` and friends.
- **Where it runs.** DRAW starts the program in the folder the `.draw.bas` file is in,
  but a QB64-PE program moves to its own `.exe`'s folder (DRAW's cache) as it starts.
  `_STARTDIR$` is the folder it was started in: load your own images, fonts or data
  files with `_STARTDIR$ + "/sprite.png"`, not a bare relative path.

### Using `DRAW-LAYER.BI`

`ASSETS/CODE/DRAW-LAYER.BI` reads every value DRAW gives a program into a variable
(see the [table below](#every-value)). Copy it next to your `.draw.bas` and include it:

```vb
'$DRAW:LAYER
$CONSOLE:ONLY
'$INCLUDE:'DRAW-LAYER.BI'

DIM img&
img& = _NEWIMAGE(DRAW_DO_CW, DRAW_DO_CH, 32)
_DEST img&
CLS , _RGBA32(0, 0, 0, 0)
LINE (0, 0)-(DRAW_DO_GRD_W - 1, DRAW_DO_GRD_H - 1), DRAW_DO_C_G, B ' one grid cell, in the grid's colour
OUTPUT$ = DRAW_OUTPUT
_SAVEIMAGE OUTPUT$, img&, "PNG"
SYSTEM 0
```

Keep the `OUTPUT$ = ...` line even when you use `DRAW_OUTPUT`: DRAW's validity
check looks for an `OUTPUT$` assignment. Outside DRAW every value is empty or 0, the
output falls back to `OUTPUT.PNG` and the canvas to 320 x 200.

---

## Directives: the `'$DRAW:` lines

Directives are one-line comments that start in column 1. They can be anywhere in the
file, but the top is the natural place.

| Directive | Values | What it does |
|-----------|--------|--------------|
| `'$DRAW:LAYER` | (none) | **Required.** This file is a code layer. |
| `'$DRAW:SIZE W H` | e.g. `'$DRAW:SIZE 320 200` | The canvas size when the file is **opened** on its own (File > Open, command line). Import and drop use the open picture's size. |
| `'$DRAW:REFRESH` | `MANUAL`, `AUTO`, `EVERY n` | When the layer redraws by itself. `MANUAL`: only when you click its button. `AUTO`: when you save the file. `EVERY 5`: every 5 seconds while it is visible. |
| `'$DRAW:EMBED` | `MANUAL`, `AUTO`, `SIZE < n KB`, `NETWORK` (combine them) | Whether a copy of the source is kept inside the `.draw` file. See [Saving](#saving-moving-and-sharing). |
| `'$DRAW:OVERRIDES` | `ALLOW` (default), `DENY` | `DENY` also locks the layer's own **EMBED SOURCE** toggle, so the file's choice always stands. |

A file's own directives always beat Settings > CODE. Settings fill in whatever a file
leaves out.

```vb
'$DRAW:LAYER
'$DRAW:SIZE 256 256
'$DRAW:REFRESH EVERY 10
'$DRAW:EMBED SIZE < 64 KB NETWORK
'$DRAW:OVERRIDES DENY
```

---

## What DRAW tells your program

DRAW passes information three ways.

### 1. The command line

By default DRAW runs your program as:

```
program "@OUTPUT@" @DO_CW@ @DO_CH@
```

so `COMMAND$(1)` is the PNG path, `COMMAND$(2)` the canvas width and `COMMAND$(3)`
the height. You can change this line in **Settings > CODE > RUN ARGUMENTS**. Any
`@NAME@` in it is replaced with that value.

### 2. The environment

Every value is also set as an environment variable named `DRAW_<NAME>` while your
program runs:

```vb
gridW& = VAL(ENVIRON$("DRAW_DO_GRD_W"))
layerName$ = ENVIRON$("DRAW_DL_NAME")
```

`DRAW-LAYER.BI` does exactly this for all of them.

### 3. `@NAME@` templates in Settings

The compiler's ENVIRONMENT and ARGUMENTS, the RUN ARGUMENTS, and the editor's
ENVIRONMENT and ARGUMENTS settings all replace `@NAME@` with the value. For example
the editor's default arguments are `"@S_FQPN@"`: the `.draw.bas` file's full path.

### Every value

Settings > CODE > **VARS** shows the same list inside DRAW. The prefixes:
**S** = the `.draw.bas` source, **D** = DRAW itself, **DO** = this document,
**DL** = the code layer.

| Name | Meaning | Type |
|------|---------|------|
| `OUTPUT` | The PNG to write (RGBA, `DO_CW` x `DO_CH`) | STRING |
| `INPUT` | An effect's picture to work on (PNG, `DO_CW` x `DO_CH`; see [Effects](#effects-programs-that-change-a-picture)) | STRING |
| `PREVIEW` | 1 = an effect's preview run (`INPUT` may be a crop) | 0 / 1 |
| `FRAME` | The frame being drawn (0 = the whole canvas at once; see [Keyframes](#keyframes-values-that-change-over-the-frames)) | INTEGER |
| `FRAMES` | Frames in the document (1 = none) | INTEGER |
| `S_FQPN` | The `.draw.bas` file, full path | STRING |
| `S_PN` | The folder it is in | STRING |
| `S_FN` | Its file name | STRING |
| `D_FQPN` | DRAW's program, full path | STRING |
| `D_PN` | DRAW's folder | STRING |
| `D_FN` | DRAW's program file name | STRING |
| `DO_CW` | Canvas width (a frame's width when it draws frame by frame) | LONG |
| `DO_CH` | Canvas height (a frame's height when it draws frame by frame) | LONG |
| `DO_LGN` | Name of the group the layer is in (empty = none) | STRING |
| `DO_NUMLAY` | Number of layers | INTEGER |
| `DO_C_G` | Grid colour | RGBA `~&` |
| `DO_C_PG` | Pixel grid colour | RGBA `~&` |
| `DO_C_CG` | Character grid colour | RGBA `~&` |
| `DO_C_T1` | Transparency checker colour 1 | RGBA `~&` |
| `DO_C_T2` | Transparency checker colour 2 | RGBA `~&` |
| `DO_C_APR` | Apron / border colour | RGBA `~&` |
| `DO_FG` | The foreground (paint) colour | RGBA `~&` |
| `DO_BG` | The background colour | RGBA `~&` |
| `DO_AA` | The AA button is on: draw with soft edges | `-1` / `0` |
| `DO_HAS_TM` | The document has a TEXTMODE layer | 0 / 1 |
| `DO_HAS_RI` | A reference image is showing | 0 / 1 |
| `DO_ZOOM` | Canvas zoom | SINGLE |
| `DO_OP_OVR` | Overridden opacity for grids and checkers | 0.0 - 1.0 |
| `DO_RI_O` | Reference image opacity | 0.0 - 1.0 |
| `DO_RI_X` | Reference image X | SINGLE |
| `DO_RI_Y` | Reference image Y | SINGLE |
| `DO_RI_S` | Reference image scale | SINGLE |
| `DO_RI_IMG` | Reference image file, full path | STRING |
| `DO_GRD` | Grid on | 0 / 1 |
| `DO_GRD_W` | Grid cell width | INTEGER |
| `DO_GRD_H` | Grid cell height | INTEGER |
| `DO_GRD_O` | Grid opacity | 0.0 - 1.0 |
| `DO_GRD_P` | Pixel grid on | 0 / 1 |
| `DO_GRD_C` | Character grid on | 0 / 1 |
| `DL_NAME` | The layer's name | STRING |
| `DL_INGRP` | The layer is in a group | 0 / 1 |
| `DL_VIS` | The layer is visible | 0 / 1 |
| `DL_ALOCK` | The layer's alpha lock | 0 / 1 |
| `DL_BMODE` | Its blend mode (0 = NORMAL) | INTEGER |
| `DL_OPAC` | Its opacity | 0.0 - 1.0 |
| `DL_ZINDEX` | Its place in the stack (1 = bottom) | INTEGER |
| `DL_XPOS` | Its X position (always 0) | SINGLE |
| `DL_YPOS` | Its Y position (always 0) | SINGLE |
| `DL_IMG_A` | Its cache image (alpha) | STRING |
| `DL_IMG_P` | Its cache image (pixels) | STRING |
| `DL_CACHED` | It has a cache | 0 / 1 |
| `DL_CTIME` | When the cache was made (UNIX time) | UNIX `~&` |

Colours are 32-bit RGBA numbers, the same as `_RGBA32` makes: store them in an
`_UNSIGNED LONG` (`~&`). Decimal values (zoom, opacity) are rounded to a few places.

Run `DRAW-VARS.draw.bas` to see the real values for your document.

---

## Inputs: the LAYER PROPERTIES panel

A program can ask for its own settings. Each `'$UX:INPUT` line in the file becomes a
control in the **LAYER PROPERTIES** panel, which sits under the Layers panel while a
code layer is the current layer (**View > Panels > LAYER PROPERTIES** turns it off and
on). Move a slider, tick a box or pick a choice and the layer redraws with the new
value. Nothing is compiled again: the program DRAW already built just runs with the new
values. While a run is going, only the newest values wait for the next one.

```vb
'$DRAW:LAYER
'$UX:INPUT SPEED RANGE 0 4 1 0.1 "SPEED"
'$UX:INPUT COLORS SELECT RAINBOW|FIRE|ICE|MONO RAINBOW "COLORS"
'$UX:INPUT SECTION "SUN"
'$UX:INPUT GAPS CHECK TRUE "SUN GAPS"
```

Each line is `'$UX:INPUT NAME TYPE arguments "LABEL"`. The label is optional (the name
is shown without one). `'$UX:INPUT SECTION "TITLE"` starts a heading that folds the
inputs after it.

| Type | Arguments | The value your program gets |
|------|-----------|-----------------------------|
| `RANGE` | `min max [default [step]]` | a slider, with its number beside it |
| `NUMBER` | `min max [default [step]]` | a number box |
| `CHECK`, `SWITCH` | `[TRUE \| FALSE]` | `-1` when on, `0` when off |
| `SELECT` | `a\|b\|c [default]` | the choice, as text (a dropdown) |
| `RADIO` | `a\|b\|c [default]` | the choice, as text (buttons) |
| `COLOR` | `[#RRGGBB]` | `#RRGGBB` |
| `TEXT` | `["default text"]` | the text |
| `FILE`, `FOLDER` | `[filter]` | a path |

A choice may contain spaces: `SELECT FG/BG|TWO COLOURS|GRAY TWO COLOURS "LOOK"` makes three
choices with TWO COLOURS picked. The default is read as the words after the last choice that
name a choice (else the last word). Quoting also works: `SELECT "A|B C" "B C" "LABEL"`.

The controls work like DRAW's own:

| Do | On | It |
|----|----|----|
| Mouse wheel | a slider, a number box, or the number beside a slider | one step up or down (`Shift` + wheel: ten steps) |
| Mouse wheel | a dropdown | the choice above or below |
| Middle-click | a slider, a number box, a dropdown | back to the form's own value (the default in its `'$UX:INPUT` line) |
| Double-click | a slider | the same |
| Double-click | the number beside a slider | type a value (it snaps to the slider's steps and stays inside its range) |

Each is one undo step.

### Reading the values

Each value is an environment variable named `DRAW_<NAME>` while your program runs (and
`@NAME@` works in the Settings > CODE command lines, like DRAW's own values). Keep a
default for when it is not set, so the program still runs on its own:

```vb
speed = 1: IF LEN(ENVIRON$("DRAW_SPEED")) THEN speed = VAL(ENVIRON$("DRAW_SPEED"))
pal$ = ENVIRON$("DRAW_COLORS"): IF pal$ = "" THEN pal$ = "RAINBOW"
```

`ASSETS/CODE/DRAW-LAYER.BM` does that for you. Copy it beside your `.draw.bas` and
include it at the end of the program, after `SYSTEM 0`:

```vb
speed = DRAW_NUM#("SPEED", 1)
pal$ = DRAW_IN$("COLORS", "RAINBOW")
...
SYSTEM 0
'$INCLUDE:'DRAW-LAYER.BM'
```

An input may not use the name of one of DRAW's own values (`DO_CW`, `DL_NAME` ... see
[Every value](#every-value)): the panel leaves it out and says so under the form.

### Kept with the picture

- The values are saved in the `.draw` file, per layer. Open it again and the layer
  has the values you left it with.
- **Undo**: each change is one undo step: a whole slider drag, or a text box from the
  first key until you click away. `Ctrl+Z` puts the old value back and the layer
  redraws.
- **Presets**: the bar on top of every form. The dropdown lists the program's presets
  and names the one the values are now (`(NONE)` when they match none): pick one,
  or turn the mouse wheel over it, to use it. **SAVE** keeps the values under a name,
  **REN** renames the preset shown, **DEL** deletes it (the values stay). A preset named
  **DEFAULT** gives a new layer of that program its first values. Right-click the panel
  for the same, plus **RESET TO THE FORM'S VALUES** (the defaults in the file) and
  **OPEN PRESETS FOLDER**. Presets are `NAME=value` text files (`.uxp`) in DRAW's data
  folder, under `CODE-LAYERS/PRESETS/<program name>/`; presets work on any layer of the
  same program.
- **Factory presets**: the samples come with presets of their own, shipped in
  `ASSETS/PRESETS/CODE-LAYERS/<form id>/`. The first time a form's presets are listed DRAW
  copies them into your presets folder, once per name: rename or delete one and it stays
  that way; presets a later DRAW adds still arrive. To ship presets with your own program,
  put `.uxp` files in `ASSETS/PRESETS/CODE-LAYERS/<its form id>/` (the form id is the
  `<form id>` of its HTML, else the program's name in capitals).
- **RANDOM**: the bar's second row. **GO** moves every value toward a random one by
  the **AMOUNT** (100% = anything, 20% = a nudge): sliders and number boxes stay within
  their min / max on their steps, dropdowns, radio buttons and checkboxes change with
  that chance, colours mix toward a random colour. Text is left alone, and so is a
  control greyed out, or one marked `random="off"` (in your own HTML: on the control or
  on a row around it - a SEED you want to keep, say). One undo step: `Ctrl+Z` takes it
  back. DRAW remembers the AMOUNT (`LAYER_PROPS_RANDOM` in DRAW.cfg).

### Keyframes: values that change over the frames

<!-- films: 9.02 7.12 -->
<a href="https://youtu.be/mzMv5NcdA-c" title="A code layer that moves"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A code layer that moves](https://youtu.be/mzMv5NcdA-c) · <a href="https://youtu.be/3Kozq2fJb2E" title="Keys on a code layer"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Keys on a code layer](https://youtu.be/3Kozq2fJb2E)
<!-- /films -->

When the document has frames (ANIM: a sprite sheet), the LAYER PROPERTIES panel
shows a diamond left of each slider, number box, checkbox, dropdown and radio group -
like After Effects'
stopwatch:

| Diamond | Means |
|---------|-------|
| dim outline | one value for every frame |
| bright outline | the value changes over the frames; no key on this frame |
| filled | a key on this frame |

- **Click** a diamond: a key on the current frame with the value shown. Click a filled
  one to take that key away (the last key gone: one value again, the one shown).
- Once a value has a key, **changing it keys the frame you are on**: go to another
  frame (`Num 5` / `Alt+.`), drag the slider, and that frame has a key. The form shows
  each frame's values as you step through.
- Between keys numbers go smoothly (linear; the X-sheet sets other eases), checkboxes,
  dropdowns and radio groups hold until the next key (the X-sheet names the choice
  over each span; right-click a frame there to pick one).
- **The X-sheet**: the code layer's arrow opens a lane per keyed value - its curve and
  its keys, the value on this frame beside the name. Drag a key (along = when, up /
  down = the value), double-click to add one or type a value, right-click for eases,
  Delete Key and Remove Lane. **+ LANE** lists the values that have no keys yet.
- With keys the layer **draws once per frame**: DRAW runs the program for each frame
  with that frame's values, `DRAW_FRAME` = 1, 2 ... (`DRAW_FRAMES` = how many) and
  `DRAW_DO_CW` x `DRAW_DO_CH` = the frame's size, then puts each picture in its frame.
  Draw `DO_CW` x `DO_CH` as always and the program needs nothing new. A layer without
  keys draws once, the whole canvas, as before.
- Larger frames: **Image > Resize Canvas**, then FRAMES. Every frame is drawn again at the
  new size, several at once, so a program should not count on the order of its frames.
- Keys are undoable and saved in the `.draw`.

### A form of your own

For more than a list of controls, write the form in HTML between `'$UX:FORM` and
`'$UX:END FORM` (each line a comment), or put it in a file beside the program named
like it, `SUNSET.html` (with `SUNSET.css` if you like). Any element with a `name` is
an input, the same as an `'$UX:INPUT` line. Edit the form and the panel shows the
new one straight away.

`RINGS.draw.bas` is the example: open `RINGS.html` and `RINGS.css` beside it. A form of
your own can do what `'$UX:INPUT` lines can't:

| Write | It |
|-------|----|
| `<div role="segmented" name="SHAPE"><button value="CIRCLE">...` | buttons that pick one value |
| `show-if="SHAPE <> 'CIRCLE'"` | shows the element only while the expression is TRUE |
| `enable-if="PALETTE <> 'MONO'"` | greys it out unless the expression is TRUE |
| `{RINGS} {SHAPE} RINGS` in text | works the expression out again whenever a value changes |
| `<output>{RINGS}</output>` after a slider | the number beside it (the wheel, middle-click and double-click work on it too) |
| `status="..."` | the hint DRAW's status bar shows while the mouse is over it |
| `<details open><summary>COLOR</summary>` | a section that folds |
| `var(--ux-accent)`, `var(--ux-field)` ... in the CSS | DRAW's theme colours, so the form follows the theme |

Expressions are BASIC: `= <> AND OR NOT`, `'text'`, `IIF`, `LCASE`, `MIN`, `MAX` and
friends. The file opens in a web browser too.

**[Code layer forms](24-code-layer-forms.md)** is the whole story: every control and attribute,
expressions, buttons, styling with CSS, how each value reaches your program and how
to read it there, and a tutorial that builds one form from nothing.

---

### Inspecting a form

While you write a form, **INSPECT FORM...** (the command palette, or right-click the LAYER
PROPERTIES panel) opens the **UX INSPECTOR** on it. In the CODE EFFECT dialog, **F12**
inspects the form under the pointer.

- The form is on the left. The pointer outlines the element under it; a click picks it.
- **ELEMENTS** lists every element (`tag#id.class[name=...]`), indented by nesting.
- **STYLES** lists the picked element's CSS: `*` = its own (a rule for it, or set on it),
  `-` = the default (with **DEFAULTS TOO**), the rest inherited. Its box is above.
- Type a property and a value and press Enter (or **SET**) to try a style on the live form;
  **CLEAR** takes it away. Nothing is saved: copy what works into your HTML or CSS.
- Esc leaves a field; Esc again closes the inspector.

### On its own, with its form

A code layer runs in DRAW with its form in LAYER PROPERTIES. With `DRAW-LAYER-FORM.BI` /
`.BM` (in `ASSETS/CODE`, copies beside `MOIRE.draw.bas`) the same program shows the same
form **outside DRAW**: run it with no arguments and a window opens with the picture on the
left and the form on the right; every change draws it again. ESC (or the window's close
button) quits, CTRL+S saves the picture as `OUTPUT.PNG`. Run with an output file
(`./MOIRE.draw out.png 640 400`) it draws once and opens nothing - what DRAW does.

The form comes from the source beside the program (`MOIRE.draw` reads `MOIRE.draw.bas`; set
`DRAW_FORM_SOURCE` to name another), its size from `'$DRAW:SIZE`. Each value reaches the
program as `DRAW_<NAME>`, exactly as in DRAW, so `DRAW_IN$` / `DRAW_NUM#` need no change.

`MOIRE` and `GAMUT` ship with this switched off - `$LET STANDALONE = 0` at their top - so
they need no library and DRAW can run them anywhere (the UX library is in DRAW's source, not
in a release of DRAW). Set it to `1`, and point the two library paths at your copy of
`QB64_GJ_LIB`, to build them to run on their own.

What the program needs (see `MOIRE.draw.bas`):

| Line | Why |
|------|-----|
| `$CONSOLE` and `$SCREENHIDE` (not `$CONSOLE:ONLY`) | A window it can show. In DRAW it stays hidden - but DRAW then needs a display to run the layer (a plain `$CONSOLE:ONLY` layer does not) |
| `'$INCLUDE:'.../QB64_GJ_LIB/UX/UX.BI'` + `'$INCLUDE:'DRAW-LAYER-FORM.BI'` at the top | The UX library (in DRAW's source, `includes/QB64_GJ_LIB/UX`; set the path to your copy) and the form's state |
| `IF DRAW_FORM_standalone%(DO_CW&, DO_CH&) THEN ... DO: IF DRAW_FORM_frame%(img&) THEN MyDraw img&: LOOP UNTIL DRAW_FORM_done%` | Run by hand: the window; `DRAW_FORM_frame%` is TRUE when the values changed |
| `$LET STANDALONE = 0` / `1` and `$IF STANDALONE = 1 THEN ... $END IF` around the library parts (optional) | One file for both: without the library DRAW still runs it |
| `DRAW-LAYER.BM`, `DRAW-LAYER-FORM.BM`, then `UX.BM` + `UX-HOST-DEFAULT.BM` at the end | The functions |

Linking the UX library makes the first build of such a layer slower (RmlUi is a large
library); later runs reuse the program.

## The layer in DRAW

### The code button

A code layer has a button at the right of its row in the layer panel.

| Look | Means |
|------|-------|
| Refresh arrows | Compiled, last run fine. |
| Turning in 90° steps | Compiling or running now. |
| Red | It failed. **Hover** the button: the tooltip shows the file and the first error. |
| "No cache" | Not compiled on this computer yet. The picture is the one saved with the file. |

**Click** the button to recompile and run, whatever its state.

The status bar says `RENDERING CODE LAYER: name (file)...` while it works, then
`CODE LAYER RENDERED: name` or `CODE LAYER FAILED: name - first error`.

### Right-click menu

Right-click a code layer's row. The same items are in the **Layer** menu, for the
current layer (greyed when the current layer is not a code layer).

| Item | Does |
|------|------|
| **EDIT SOURCE** | Opens the program in your editor. See [Editing the source](#editing-the-source). |
| **REFRESH CACHE** | Recompile and run (the same as clicking the button). |
| **SHOW COMPILE LOG** | The compiler's and the program's output, the last failure on top. See [The compile log](#the-compile-log). |
| **EMBED SOURCE** | Keep a copy of the program inside the `.draw` file. A tick shows it is on. |
| **TURN IT INTO → PIXELS (RASTERIZE CODE)** | Turn it into an ordinary image layer you can paint on. Undoable with `Ctrl+Z`. |

### A code layer is read-only

Its pixels come from its program, so DRAW protects them. Brushes and every paint tool,
Move, Cut, Paste into it, Clear, Flip, Rotate, Scale, Stroke, Transform, Convert to
Symbol, Merge Down onto it, and the image effects all leave it alone. The status bar
says why. With several layers selected, an effect skips the code layers and works on
the rest.

To paint on it, **RASTERIZE** it first. Or, usually better: paint on a new layer above
it.

Everything else works the same as any layer: name, visibility, opacity, blend mode,
groups, reordering, duplicating (the copy is a code layer too), exporting.

### Undo

- **Adding** a code layer (NEW CODE LAYER, drop, Import) is one undo step.
- **RASTERIZE** and the **EMBED SOURCE** toggle are undo steps.
- A change in **LAYER PROPERTIES** is an undo step (a whole slider drag is one), and so
  is a preset or RESET. Undoing it redraws the layer with the old values.
- A **redraw is not**. The picture is the program's output, not an edit, so `Ctrl+Z`
  never steps back through renders.

### Canvas Recording

With **Canvas Recording** on, every redraw that changes the picture is a step in the
recording, named `CODE LAYER: <layer name>`, so a time-lapse shows your code layers
changing along with your painting. A layer on `EVERY n` adds a step each time it
redraws; the recording's size limit thins the oldest steps as usual. Hide the layer,
or use `MANUAL` / `AUTO`, to keep it from filling the recording.

---

## When a code layer redraws

| Setting | Redraws |
|---------|---------|
| `AUTO` (default) | When you **save** the `.draw.bas` file. DRAW checks the file about once a second; it reruns only when the contents really changed. |
| `EVERY n` | Every *n* seconds, while the layer is **visible**. Hide the layer and it stops. |
| `MANUAL` | Only when you click its button or choose REFRESH CACHE. |
| (any) | When the canvas size changes: every code layer redraws at the new size. |

Set the default in Settings > CODE > REFRESH; a file's `'$DRAW:REFRESH` line
beats it.

### Compiling and running

- **One job at a time.** Several code layers wanting a redraw wait their turn.
- **Compiled once.** The program is compiled into DRAW's cache folder, under a name
  made from a hash of its source (`~/.cache/DRAW/CODE/<hash>/` on Linux; run
  `./DRAW.run --dirs` for yours). `AUTO` and `EVERY` runs reuse it and compile again only when
  the source changed. The button and REFRESH CACHE always recompile.
- A small program compiles in a couple of seconds once QB64-PE has built its own
  libraries (the very first compile after installing QB64-PE takes longer).
- Nothing runs while DRAW is idle unless a layer is waiting, so code layers cost no CPU
  when nothing changes.

---

## Saving, moving and sharing

A `.draw` file stores a code layer as:

- its **pixels**, as an ordinary image layer, so the picture always opens, even in an
  older DRAW (which shows it as a plain image layer), and
- a code-layer block: the source's full path, its path relative to the `.draw` file,
  a hash of the source, the time of the last render, the last error, and (if
  embedding is on) **a copy of the source**.

When you open the `.draw` file, DRAW looks for the source at its full path, then at its
relative path beside the `.draw` (so a folder you moved or copied as a whole still
works), then for a copy EDIT SOURCE wrote back out before (below), and finally uses
the embedded copy.

### When the source file is gone

If the `.draw.bas` was deleted (or its whole folder was), the layer still renders from
the embedded copy. **EDIT SOURCE** then writes that copy back out to a file so you can
edit it:

1. **Where:** in the source's own folder if that folder still exists; else **beside the
   `.draw` file**; else (a picture not saved yet) in DRAW's data folder,
   `CODE-LAYERS/RECOVERED/` (`~/.local/share/DRAW/CODE-LAYERS/RECOVERED/` on Linux).
   The status bar names the file.
2. **Never over another file.** If a different file of that name is already there, the
   copy gets a free name: `PLASMA-2.DRAW.BAS`, `PLASMA-3.DRAW.BAS`, ...
3. **Remembered.** DRAW notes the old path and the new file in
   `CODE-LAYERS/RECOVERED.txt` in its data folder. EDIT SOURCE on that layer again opens
   the same file, with your edits - it never writes the old embedded text over them -
   and opening the `.draw` reads that file, even if you closed it without saving.
4. **The picture has unsaved changes** (the layer's source moved). Save it, and the
   `.draw` points at the new file from then on, with the edited source embedded.

### Embedding

| Setting / directive | Embeds the source |
|---------------------|-------------------|
| `AUTO` (default) | Always. |
| `MANUAL` | Only for layers whose **EMBED SOURCE** is ticked. |
| `SIZE < n KB` | Only sources smaller than *n* KB. |
| `NETWORK` | Always when the source is on a network drive (the drive might not be there next time). |

Embed when you send a `.draw` to someone else, or keep it somewhere the `.draw.bas`
files are not.

---

## Trust: code layers are programs

A code layer runs a real program on your computer, with your permissions. A `.draw`
file from someone else can contain one. So:

- When you open a `.draw` whose code layers have **not run on this computer before**,
  DRAW asks once for the whole document: **RUN** or **NOT NOW**.
- **NOT NOW** keeps the pictures the layers were saved with. Nothing runs until you
  click a code button (which asks again).
- **RUN** trusts those sources. Trust is kept as a list of source hashes in
  `TRUSTED.txt`, in the `CODE-LAYERS` folder of DRAW's data folder. Change the source
  and it is a different program: it asks again.
- Code you add yourself, and documents you save, are trusted automatically.
- Batch and headless runs never ask; they never run untrusted code.

Read a program before you trust it, the same as any program you download.

---

## Settings > CODE

Settings > CODE has seven sections.

| Section | Setting | `DRAW.cfg` key | Default | What it does |
|---------|---------|----------------|---------|--------------|
| REFRESH | REFRESH | `CODE_REFRESH` | `AUTO` | When layers redraw: MANUAL, AUTO (when the file is saved), EVERY. |
| | EVERY (SECONDS) | `CODE_REFRESH_SECS` | 10 | EVERY's seconds. |
| | TIME LIMIT (S) | `CODE_TIMEOUT` | 120 | Seconds a compile or a run may take before DRAW stops it. |
| EMBED SOURCE IN THE .DRAW | EMBED | `CODE_EMBED` | `AUTO` | AUTO: always; MANUAL: only layers whose EMBED SOURCE is ticked. |
| | NOT WHEN LARGER THAN THE LIMIT, LIMIT (KB) | `CODE_EMBED_SIZE`, `CODE_EMBED_KB` | off, 1024 | AUTO embeds only sources smaller than the limit. |
| | ALWAYS WHEN ON A NETWORK DRIVE | `CODE_EMBED_NETWORK` | off | Always embed a source on a network file system. |
| QB64-PE COMPILER | COMPILER | `CODE_QB64PE` | (found on its own) | The `qb64pe` program. |
| | ENVIRONMENT | `CODE_COMPILER_ENV` | (none) | `NAME=VALUE;NAME=VALUE` set for the compile only. |
| | ARGUMENTS | `CODE_COMPILER_ARGS` | (none) | Extra `qb64pe` arguments. DRAW always passes `-w -x -m -o`. |
| RUNNING | RUN ARGUMENTS | `CODE_RUN_ARGS` | `"@OUTPUT@" @DO_CW@ @DO_CH@` | The program's command line. |
| TEXT EDITOR | OPEN WITH | (sets `CODE_EDITOR`) | SYSTEM | SYSTEM, VS CODE or QB64PE IDE. |
| | EDITOR | `CODE_EDITOR` | (the system's text editor) | The editor program. A bare name (`code`) is looked up on the `PATH`. |
| | ENVIRONMENT | `CODE_EDITOR_ENV` | (none) | `NAME=VALUE;NAME=VALUE` set for the editor only. |
| | ARGUMENTS | `CODE_EDITOR_ARGS` | `"@S_FQPN@"` | The editor's command line. `@S_LINE@` is the line to open the file at (EDIT SVG SOURCE: the selected object's), for example `-g "@S_FQPN@":@S_LINE@` for VS Code. |
| INSPECTOR | FONT | `CODE_VIEW_FONT` | 8X8 | The font of the list in VIEW > PANELS > INSPECTOR ([chapter 17](17-history.md)): QB64's own 8X8, 8X14 or 8X16, or FILE. Its SETTINGS button opens Settings here. |
| | FONT FILE | `CODE_VIEW_FONT_FILE` | (none) | With FILE: a TTF / OTF font. One that will not load gives the 8X8. |
| | SIZE | `CODE_VIEW_FONT_SIZE` | 12 | With FILE: its size (6-64). |
| | AUTO-COLLAPSE LONG STEPS | `CODE_VIEW_FOLD` | ticked | A step of more than MORE THAN statements starts folded in the panel (its arrow opens it). |
| | MORE THAN | `CODE_VIEW_FOLD_ROWS` | 20 | How many statements a step may have before it starts folded (2-9999). |
| | MONOSPACED | `CODE_VIEW_FONT_MONO` | ticked | With FILE: every character one width, so the code lines up. Untick it for a proportional font (one whose letters differ in width): monospaced, it gets gaps between its letters. |
| VARS | | | | Every value DRAW gives a program, laid out like source. Click its line to open it. |

`@NAME@` works in every ENVIRONMENT and ARGUMENTS field.

---

## Editing the source

**EDIT SOURCE** opens the layer's `.draw.bas` in the editor Settings > CODE names:

- **SYSTEM** (the default): your computer's text editor, the one it opens plain text
  files with. The QB64-PE IDE has its own button below.
- **VS CODE**: DRAW finds VS Code (`code` on the `PATH`, or its usual install folder)
  and fills in the path. `--reuse-window "@S_FQPN@"` in ARGUMENTS opens the file in your
  open VS Code window rather than a new one.
- **QB64PE IDE**: the `qb64pe` your compiler setting uses.

Or put any editor in **EDITOR** and its command line in **ARGUMENTS**:

| Editor | EDITOR | ARGUMENTS |
|--------|--------|-----------|
| VS Code, same window | `code` | `--reuse-window "@S_FQPN@"` |
| VS Code, at a line | `code` | `--goto "@S_FQPN@":20` |
| Kate | `kate` | `"@S_FQPN@"` |
| Notepad++ | `C:\Program Files\Notepad++\notepad++.exe` | `"@S_FQPN@"` |
| A terminal editor | `x-terminal-emulator` | `-e vim "@S_FQPN@"` |

The editor starts in the `.draw.bas` file's folder. The status line under EDITOR says
whether DRAW found it (`FOUND: /usr/bin/code`) or not (`NOT FOUND ON THIS COMPUTER`).

Save in your editor, and with `AUTO` the layer redraws by itself.

---

## The compile log

**SHOW COMPILE LOG** opens the last compile's and run's output in a viewer:

- the last failure on top, then everything `qb64pe` printed, then, under
  `--- THE PROGRAM'S OUTPUT ---`, what your program printed on its last run. That
  makes `PRINT` an easy way to debug, but print to the console, not the image:
  `_DEST _CONSOLE: PRINT "x ="; x: _DEST OUTPUT_IMAGE&`;
- drag the title bar to move it; drag its **right edge**, **bottom edge** or the
  **bottom-right corner** to resize it;
- scroll with the scrollbars, the mouse wheel, `Shift`+wheel (sideways), the arrow keys,
  `PgUp` / `PgDn`, `Home` / `End`;
- **COPY** (or `Ctrl+C`) puts the whole log on the clipboard;
- **FIND** (`Ctrl+F`) lights every place a word is in; `Enter` or `F3` goes to the next one, `Shift+F3` to the one before;
- **OK**, `Enter` or `Esc` closes it.

A compile error looks like:

```
LAST FAILURE: LINE 35: Syntax error

QB64-PE Compiler V4.8.0
Beginning C++ output from QB64 code...
Syntax error
Caused by (or after):THIS IS NOT BASIC (
LINE 35:THIS IS NOT BASIC (
```

`LINE 35` is the line in your `.draw.bas`.

---

## From the command line

```bash
./DRAW.run SAMPLES/CODE-LAYERS/MANDELBROT.draw.bas               # open it as a new picture
./DRAW.run SAMPLES/CODE-LAYERS/PLASMA.draw.bas --export plasma.png   # render and export
./DRAW.run picture.draw --export picture.png                      # a .draw with code layers
```

A command-line export waits for every code layer to finish before it writes the file.
Batch runs never ask about trust and never run untrusted code: the saved pixels are
exported instead.

---

## Troubleshooting

| You see | Do |
|---------|----|
| `QB64PE NOT FOUND - SET ITS PATH IN SETTINGS > CODE` | Install QB64-PE, or point Settings > CODE > COMPILER at it. |
| Red button, `LINE n: ...` | A compile error on line *n*. Hover the button or open SHOW COMPILE LOG. |
| `Name already in use (output)` | A reserved word as a name. Rename it (`OUTPUT$`, not `OUTPUT`). |
| `PROGRAM EXITED n` | Your program ended with `SYSTEM n` (not 0), or crashed. The log has its last output line. |
| `... : Illegal function call` (or another runtime error) | Your program hit a runtime error. DRAW runs it with `QB64PE_NOPROMPT=Y`, so the error goes to the log and the layer turns red - never a dialog. The template traps errors itself (`ON ERROR GOTO LayerFailed`) and prints `ERROR n ON LINE n: ...`; keep that trap, and keep its `_DEST _CONSOLE`, or the message is drawn into your picture. |
| `NO OUTPUT IMAGE (OUTPUT$ NOT WRITTEN)` | It finished without `_SAVEIMAGE OUTPUT$, ...`. Check that it reaches that line and saves to `OUTPUT$`. |
| `TIMED OUT AFTER 120 S` | It took too long. Make it faster, or raise Settings > CODE > TIME LIMIT. A program waiting for input (`INPUT`, `SLEEP`, a key loop) never ends. |
| `SOURCE NOT FOUND: ...` | The `.draw.bas` moved and there is no embedded copy. Put it back, or turn embedding on next time. |
| `EDIT SOURCE: ... IS GONE AND NOT EMBEDDED` | The source was deleted and the `.draw` has no copy of it. Put the file back (or RASTERIZE the layer to keep its pixels). |
| The layer reads `NAME-2.DRAW.BAS` | Its source was gone; EDIT SOURCE wrote the embedded copy there (see *When the source file is gone*). Save the picture to keep the new path. |
| The picture is old, nothing redraws | Check the refresh mode: `MANUAL` needs a click, `EVERY` needs the layer visible. NOT NOW at the trust question also stops it: click the button. |
| A brush does nothing on the layer | It is read-only. Paint on a layer above, or RASTERIZE it. |
| EDIT SOURCE opens the wrong program | SYSTEM uses the program your computer opens plain text files with. Change it there, or in Settings > CODE > OPEN WITH: VS CODE (or your editor). |
| `EDIT SOURCE: EDITOR NOT FOUND` | The EDITOR setting names a program DRAW cannot find. Give its full path. |
| `SCREEN` / window statements fail | Code layers have no window. Draw on a `_NEWIMAGE` image. |

---

## Platform notes

- **Linux / macOS:** compiles and runs go through `sh`. DRAW stops a timed-out job and
  everything it started.
- **Windows:** each compile and run is a small batch file in the job's cache folder
  (`_compile.cmd`, `_run.cmd`), so you can run it yourself to see exactly what DRAW
  did. A timed-out job is stopped with everything it started.
- On every system the exact command DRAW ran is written beside its log in the cache
  folder.

---

## Effects: programs that change a picture

<!-- films: 9.06 -->
<a href="https://youtu.be/p0i6jsdFi4w" title="Fire, snow and other code effects"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Fire, snow and other code effects](https://youtu.be/p0i6jsdFi4w)
<!-- /films -->

An **effect** is the same kind of program as a code layer, with one difference: DRAW
hands it a picture and it hands back a changed one. **EFFECTS > CODE EFFECT...** (or
the command palette: *code effect*) opens a dialog that lists every effect, shows the
picked one's controls, and previews it as you change them.

Each effect also has a row of its own in the EFFECTS menu: **EFFECTS > FILTER >
BLUR...** opens a dialog for that one effect, with no effects list. Each folder of
effects is a submenu, and your own effects are under **MY EFFECTS**. In the command
palette, type *effect: blur* (each effect is a command named *Effect: FILTER > BLUR...*).
The menu is made when DRAW starts, so an effect you add shows there after a restart.
The CODE EFFECT dialog lists it straight away.

The picture an effect works on is the **current layer**, or, with a selection, the
**selection's box** of the current layer. Text layers, groups, symbol children, clip
layers and code layers are refused: rasterize a text layer first. With
EFFECTS > CLIP EFFECT TO SELECTION on, only the selected pixels change.

### The dialog

The window can be made bigger: drag its right or bottom edge, or the corner. It opens at
that size again. The line at the bottom explains what is under the mouse, and shows how
long the last preview took.

| Part | What it does |
|------|--------------|
| The effects list | Grouped by folder: the shipped effects (`ASSETS/EFFECTS/<FOLDER>/`, a heading per folder), then **MY EFFECTS** (`EFFECTS` in DRAW's data folder, its sub-folders as groups of their own), then **OPENED** (files run with OPEN). A-Z in each group. Arrow keys, Home and End move through it. |
| OPEN | Run any `.draw.bas` effect file. |
| NEW | A new effect of your own, copied from a template into your effects folder and opened in your text editor (Settings > CODE > TEXT EDITOR). |
| EDIT | Open the picked effect in your text editor. One that came with DRAW is copied to your effects folder first, and the copy opens. Save it and the preview runs again. |
| LOG | The last run's compile log and program output. |
| Preview | The effect's result. The mouse wheel zooms, a middle-button drag pans, a middle click fits. **BEFORE** shows the picture without the effect. **B**, **W**, **T** and **M** under the preview choose what you see it on: black, white, the transparency checks, or **merged** with the layers under this one. |
| Controls (right) | The effect's own `'$UX:INPUT` form, the same controls as a code layer's [inputs](#inputs-the-layer-properties-panel). A change runs a new preview. |
| PRESET, SAVE, DEL | The effect's presets. A preset named **DEFAULT** gives the values the effect opens with. |
| OK (Enter) | Apply to the layer: one undo step. |
| CANCEL (Esc) | Close, with the layer as it was. In a text field, the first Esc leaves the field. |

The first run of an effect compiles it, which takes a few seconds. After that, the
compiled program is reused until the source changes. A compile error or a crash shows
**FAILED** with the first error; LOG shows the rest.

An effect opens with the values you last used. **EFFECTS > REDO LAST EFFECT**
(Ctrl+F) runs the last code effect again on the current layer with the same values,
without the dialog.

### Preview size

A picture up to 640 x 480 pixels previews whole. For a bigger picture, the preview
runs on a 480 x 360 crop from its middle, with `DRAW_PREVIEW` = 1, so the preview stays
quick. OK then runs the effect on the whole picture (OK reuses the preview's result
when the preview was already of the whole picture, with the same values).

### Writing an effect

Start with **NEW** in the dialog, or copy `ASSETS/CODE/NEW-EFFECT.draw.bas`. An effect
is a code layer program with these changes:

- The directive `'$DRAW:EFFECT` (in column 1) marks the file as an effect. Without
  it, DRAW says the file *is not an effect*.
- `DRAW_INPUT` names a PNG of the picture to work on. Load it, change it, and save a
  PNG **of the same size** to `OUTPUT$` (`COMMAND$(1)`).
- `DRAW_PREVIEW` is 1 for a preview run (the picture may be a crop), 0 for the run that
  applies the effect.
- `DRAW_DO_CW` and `DRAW_DO_CH` are the picture's size, not the canvas's.
- `'$UX:INPUT` lines make the controls, read as `DRAW_<NAME>`, as in a code layer.
- A control named `ANTIALIAS` (`'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"`) starts as the
  toolbox's AA button is. In the effects kit, use `FX_Cov!` for an edge: soft with the box on,
  whole pixels with it off.

Run by hand, the shipped effects and the template make a test picture, so you can try
one without DRAW.

#### The effects kit: FX-KIT.BI and FX-KIT.BM

The shipped effects are written on a small kit, `ASSETS/EFFECTS/FX-KIT.BI` (the top of
the program) and `FX-KIT.BM` (its routines). DRAW keeps a copy of both in your effects
folder, so an effect of yours can use the kit too:

```basic
'$DRAW:EFFECT
'$UX:INPUT AMOUNT RANGE 0 100 50 1 "AMOUNT"
'$INCLUDE:'FX-KIT.BI'
DIM i&, amount!
amount! = FX_Num!("AMOUNT", 50) / 100
FOR i& = 0 TO W& * H& - 1: PX(i&) = FX_Mix~&(PX(i&), FX_FG~&, amount!): NEXT i&
FX_Done
'$INCLUDE:'FX-KIT.BM'
```

(In a sub-folder of your effects folder, include `'../FX-KIT.BI'` and `'../FX-KIT.BM'`.)
The kit loads the picture into `PX()` (`&HAARRGGBB`, `i = y * W& + x`), keeps the
original in `FX_ORIG()`, and gives you DRAW's colours in `FX_FG~&` / `FX_BG~&`.
`FX_Done` saves the result. Its routines:

| Kind | Routines |
|------|----------|
| Inputs | `FX_In$`, `FX_Text$`, `FX_Num!`, `FX_On%`, `FX_Color~&` (`#RRGGBB`, `FG`, `BG`) |
| Numbers | `FX_Clamp!`, `FX_Cov!` (how much of a pixel an edge covers, by ANTI-ALIAS), `FX_Smooth!` (smoothstep), `FX_C255&`, `FX_Hex~&` |
| Pixels | `FX_At~&` (the original, edges clamped), `FX_Sample~&` (smooth), `FX_Plot`, `FX_Put`, `FX_Dot`, `FX_LineAA` |
| Colour | `FX_Mix~&`, `FX_Over~&`, `FX_Fade~&`, `FX_Lum!`, `FX_Shade~&`, `FX_Light~&`, `FX_Ramp~&` (a gradient through `"#hex #hex ..."`; in a loop make a table once with `FX_RampLut` and read it with `FX_RampAt~&`), `FX_HexOf$` |
| Blending | `FX_Blend~&(under, over, mode$, amount)`: REPLACE, OVER, BEHIND, INSIDE, MULTIPLY, SCREEN, OVERLAY, DIFFERENCE, ADD, SOFT LIGHT (in a loop: `id% = FX_ModeId%(mode$)` once, then `FX_BlendId~&`) |
| Noise | `FX_SetSeed`, `FX_Rnd!`, `FX_Noise!`, `FX_Perlin!`, `FX_Fbm!`, `FX_Turb!`, `FX_Ridged!`, `FX_Worley!` |
| Shape | `FX_Inside%`, `FX_Distances` (how far each pixel is from the shape's edge, inside and out), `FX_SDist!`, `FX_Normal` |
| Blur | `FX_BlurMap` |

The kit's copy in your folder is replaced when DRAW's changes. To change the kit,
copy it under another name.

An effect without the kit:

```basic
'$DRAW:EFFECT
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
$CONSOLE:ONLY
DIM OUTPUT$, SRC&
OUTPUT$ = COMMAND$(1)
SRC& = _LOADIMAGE(ENVIRON$("DRAW_INPUT"), 32)
' ... change SRC&'s pixels, AMOUNT = VAL(ENVIRON$("DRAW_AMOUNT")) ...
_SAVEIMAGE OUTPUT$, SRC&, "PNG"
SYSTEM 0
```

### The shipped effects

Each one also has factory presets (PRESET in the dialog). SHAPE effects work on
what is drawn on the layer: their glows, smoke, icicles... go into its see-through part.
RENDER and TEXTURE effects end with MODE (how the result is laid on the picture: REPLACE,
OVER, BEHIND, INSIDE, MULTIPLY, SCREEN, ...) and AMOUNT.

| Effect | What it does |
|--------|--------------|
| FILTER > BLUR | A smooth box blur: radius, smoothness (passes), edges (clamp, wrap, clear), blur transparency too. |
| FILTER > DITHER | To a small palette (MONO, GAMEBOY, CGA, EGA, C64, SEPIA) by nearest colour, Bayer, Floyd-Steinberg or Atkinson. |
| FILTER > HALFTONE | A print screen of dots, squares or lines: cell size, angle, ink and paper colours. |
| FILTER > POSTERIZE | Fewer levels per channel, with an optional ordered dither and grayscale. |
| RENDER > CLOUDS | Soft fractal clouds between two colours (FG / BG, or SKY, SUNSET, SMOKE, GRAY...), smooth or TURBULENT, laid on the picture by MODE. Its preset DIFFERENCE CLOUDS is the classic. |
| RENDER > GRID | A grid laid on the picture: square, dots, crosses, isometric, triangles, hex; graph paper, blueprint, synthwave; perspective floor, glow, fade. |
| RENDER > LENS-FLARE | A camera lens flare: lens kinds (50MM, 35MM, 105MM, zoom, anamorphic, starburst), the light's place, rays, ghosts, tint. |
| RENDER > SKY | A sky by time of day (day, morning, sunset, dusk, night, space, overcast, alien): clouds, sun, stars, haze. |
| RENDER > TERRAIN | A lit fractal landscape map: earth, atlas, desert, arctic, volcanic, alien or a height map; sea level, mountains, islands, contours. |
| SHAPE > BACKLIGHT | Light rays streaming out from behind what is drawn: ray length, count and contrast, halo, the light's place, rim light, silhouette. |
| SHAPE > CORONA | Wispy streamers growing out of the shape's edge (solar flare, eclipse, plasma), with an optional gap and inner glow. |
| SHAPE > CUTOUT | The shape becomes a hole: an inner shadow from a light angle, a floor (picture, darker, a colour, clear), a lit lip. |
| SHAPE > DRIP | Paint, slime, honey... running down from the shape's lower edges, ending in drops, with a wet gloss. |
| SHAPE > ELECTRIFY | Forked electric bolts and crackle around the edge, with a glow (electric, violet, toxic, fire, gold...). |
| SHAPE > FIRE | Flames rising from the shape: height, tongue size, turbulence, wind, flames up the sides, glow, a scorched top. |
| SHAPE > GLASS | The shape as bevelled glass: it bends what is drawn, a tint (clear, aqua, ruby, amber...), shine, flaws, streaks. |
| SHAPE > ICICLES | Tapered icicles hanging from the downward edges, on a coat of ice. |
| SHAPE > MOTION-TRAIL | A smear or ghost copies trailing behind the shape in any direction, fading, with speed streaks. |
| SHAPE > RUST | Crusty rust patches, rust creeping in from the edges, pits and rain stains (or verdigris, tarnish). |
| SHAPE > SMOKE | Smoke curling up from the shape (or every edge): plumes, curl, wisps, wind; smoke, soot, steam, toxic. |
| SHAPE > SNOW | Lumpy snow settled on the shape's tops, sliding off steep sides, with shading, sparkle and falling flakes. |
| SHAPE > WATER-DROPS | Water drops beaded on the shape (or everywhere) that refract what is under them, with rims, glints, shadows. |
| TEXTURE > ANIMAL-FUR | Fur from strands: length, density, direction, curl; coats (tabby, tiger, leopard...) and markings; on a shape its edges go fuzzy. |
| TEXTURE > BRICK-WALL | Bricks in six colours and six bonds (running, stack, Flemish, English, herringbone, basketweave), mortar, wear, relief. |
| TEXTURE > BRUSHED-METAL | Brushed steel, aluminium, gold... - linear, circular, radial or engine-turned swirls, with sheen and scratches. |
| TEXTURE > DIAMOND-PLATE | Tread plate in steel, aluminium, chrome, brass..., with bumps, brushing, grime and light. |
| TEXTURE > LIGHTNING | Lightning bolts from one point to another, with forks, glow and an optional darkened sky. |
| TEXTURE > MARBLE | Veined marble in eight stones (Carrara, Calacatta gold, Nero Marquina, verde...), cloudy, optionally in tiles. |
| TEXTURE > REPTILE-SKIN | Lit scales: lizard, gecko, snake, crocodile, with blotches and gloss. |
| TEXTURE > RIPPLES | Rings, rain, waves or a pond: bends the picture (DISPLACE), or lays a lit water surface on it. |
| TEXTURE > STONE-WALL | Rubble, cobbles, flagstones, dry stone, ashlar or brick, lit as relief, in eight stones. |
| TEXTURE > TEXTURE-NOISE | Film grain, colour noise, paper, canvas, stucco, speckle, brushed - added to the picture or blended on it. |
| TEXTURE > WEAVE | Plain, basket, twill or herringbone weave in straw, wicker, linen, denim, tartan, or the picture's own colours. |
| TEXTURE > WOOD | Wood grain in nine species: flat, quarter or end-grain cut, rings, fibres, knots, planks. |

### Where effects and presets live

| What | Where |
|------|-------|
| Shipped effects | `ASSETS/EFFECTS/<FOLDER>/*.draw.bas` (a folder = a group + an EFFECTS submenu) |
| The effects kit | `ASSETS/EFFECTS/FX-KIT.BI` + `FX-KIT.BM`, copied into your effects folder |
| Your effects | `EFFECTS/` in DRAW's data folder (`./DRAW.run --dir-data`); NEW puts them there. Its sub-folders are groups too (one level). |
| Presets | `EFFECTS/PRESETS/<effect>/*.uxp` in the data folder (`.last` = the values last used) |

---

See also: [Chapter 4 — Layers](04-layers.md#code-layers) · [Chapter 12 — Settings](12-settings.md)

➡️ Next: [Chapter 24 — Code Layer Forms](24-code-layer-forms.md)
