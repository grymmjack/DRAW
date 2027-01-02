# Chapter 25 — ✒️ Vector Layers

<!-- films: playlist 8 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLWO1T0_wAWb8" title="DRAW in detail 8: Vector"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 8: Vector](https://www.youtube.com/playlist?list=PLWO1T0_wAWb8)
<!-- /films -->

> 🎯 **Goal:** Draw shapes that stay shapes. On a vector layer a line, a rectangle or a
> brush stroke is an object you can pick, bend, recolour and scale at any time, and still
> export as crisp pixels.

This chapter also covers three tools that work on ordinary picture layers too:
[Slices](#slices), [Transparency](#transparency) and [Warp](#warp).

## Contents

- [Making a vector layer](#making-a-vector-layer)
- [Drawing on it](#drawing-on-it)
- [Picking and moving objects](#picking-and-moving-objects)
- [Editing nodes](#editing-nodes)
- [Colours, strokes and styles](#colours-strokes-and-styles)
- [Gradients](#gradients)
- [Cutting, erasing and combining](#cutting-erasing-and-combining)
- [Pixels to vectors and back](#pixels-to-vectors-and-back)
- [Animation](#animation)
- [Files: SVG, PDF, EPS, RIPscrip, QB64](#files-svg-pdf-eps-ripscrip-qb64)
- [RIP layers](#rip-layers)
- [IGS layers](#igs-layers)
- [Teletext layers](#teletext-layers)
- [3D layers](#3d-layers)
- [Transparency](#transparency)
- [Warp](#warp)
- [Slices](#slices)
- [Settings](#settings)
- [Good to know](#good-to-know)

---

## Making a vector layer

<!-- films: 8.01 -->
<a href="https://youtu.be/ovNlh6bcK6Y" title="Vector layers, shapes that stay shapes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Vector layers, shapes that stay shapes](https://youtu.be/ovNlh6bcK6Y)
<!-- /films -->

- **Layer → NEW LAYER OF KIND → NEW VECTOR LAYER**, or right-click the **+** button of the Layers panel, which lists every kind of layer.
- **Open an `.svg`** (File → Open, drag and drop, the Image Browser). Its shapes become objects. A file with something DRAW cannot use as shapes opens as a flat picture.
- **Trace** a picture ([below](#pixels-to-vectors-and-back)), or turn a text layer into outlines.

While a vector layer is current the **VECT** menu is on. Right-clicking an object shows the commands for it.

By default objects are drawn with soft edges. The AA button in the toolbox (also **VECT → ANTI-ALIASING**; it sets the drawing tools too) switches the current layer to **hard pixels**, where a 1 px line is exactly one pixel wide and no colour in between appears. Each vector layer remembers its own choice, in the .draw file too, and changing it is one undo step. **VECT → ANTI-ALIASING: ALL VECTOR LAYERS LIKE THIS** gives every vector layer what the current one has. Objects and nodes land on whole pixels while **VECT → SNAP TO PIXELS** is on. For what is off the pixels already, select it and use **VECT → SNAP SELECTION TO PIXELS** (also on the right-click menu): with Direct Select it moves the selected nodes, with the Move tool every node of the selected objects. Shapes that keep their numbers, such as rectangles and stars, are fitted by their box.

## Drawing on it

The ordinary tools work as they do on pixels, with the same keys while dragging, but each shape becomes one object:

| Tool | Makes |
|---|---|
| Line `L`, Rectangle `R`, Ellipse `C`, Polygon `P`, Bezier `Q` | the shape, with dividers, spokes, rings and line caps |
| Smart Shapes | an object that remembers its numbers (sides, points, angles ...) |
| Brush `B` | a smooth path along your stroke. A stroke that ends where it began is closed and filled; a click is a dot; `Shift`+click draws a line from the last stroke's end |

**FG is the stroke, BG is the fill**, and the transparent colour means none. The status bar says **STROKE | FILL** there. The filled tools (`Shift+R` and so on) make a shape in FG with no stroke. The right button swaps the two.

To change a smart shape afterwards, pick it with Direct Select (`A`) or Move (`V`). Its sliders (SLICES, HOLE, SIDES, RADIUS ...) are in the Tool Options bar, as when you drew it, and in the FILL AND STROKE panel under the shape's name. They change the selected shape as you drag, one undo step a drag; several selected shapes with the same slider change together. With Direct Select the arrow keys do it too (`Shift` for steps of 5).

### Text

Click the layer with the Text tool (`T`) and type: `Enter` starts a new line, the canvas shows it as you go. Pick the **FONT**, **SIZE**, bold, italic, underline, strikethrough and alignment, then **OK** (or `Ctrl+Enter`).

- **Double-click** the text with Move or Direct Select to change it, or press **EDIT TEXT...** in FILL AND STROKE, which has its SIZE too.
- It is an object like any other: fill, stroke, gradient, turning, warping, keys.
- The whole text has one font and style. Use several objects to mix them.
- The `.draw` file keeps its shapes with its words, so it looks right on a computer without the font. To change it there, pick another font.

## Picking and moving objects

The **Move tool** (`V`) is the black arrow:

- **Click** an object to select it, `Shift`+click to add or remove one, `Alt`+click for the one underneath.
- **Drag on nothing** to draw a box; it takes what it touches. You can start outside the canvas.
- **Drag** to move (`Alt` leaves a copy), arrow keys to nudge, `Del` to delete.
- **Handles** scale. Click the selection again and they rotate (corners) and skew (sides).
- **Double-click** a group to work inside it, `Esc` to leave.

The layer keys mean the objects while some are selected: `Ctrl+G` / `Ctrl+Shift+G` group and ungroup, `Ctrl+PgUp` / `Ctrl+PgDn` and `Ctrl+Shift+]` / `Ctrl+Shift+[` change the order, `Ctrl+Shift+D` duplicates. **VECT → ALIGN** lines them up, one object alone to the canvas.

**Magic Wand** (`W`) selects every object like the clicked one: same fill, stroke colour or stroke width, set in Tool Options. **VECT → SELECT SAME** does it from the selection.

**VECT → SELECTION SCOPE** says how far a selection reaches: this layer, every vector layer, or the pixel layers as well.

### The origin point

The yellow ring is the **origin**: what rotating, scaling and skewing go round. It shows with the scale handles and with the rotate and skew handles. Scaling goes round it once you have moved it off the middle.

- **Drag the ring** anywhere. Near a corner, a side's middle or the center of the selection it snaps; `Ctrl+Shift` ignores that. The grid and guides catch it too.
- **ORIGIN** in the Tool Options bar has the same nine spots as buttons.
- It starts at the center. **Drag it back to the center**, or press the middle button, to reset it. At the center, scaling and skewing hold the opposite side, as if there were no origin.
- Each object and each group **remembers its own**. It moves and turns with the object, copies take it along, and it is saved in the `.draw` file.
- Several objects selected have one origin for all of them, which starts at their center. DRAW remembers it until you quit.
- Flip, Rotate 90, Scale 50% and Scale 2x go round it as well.
- If the origin is on the very side you drag, the opposite side holds.

A very small object has no ring, because it would cover the object. Use the nine buttons there.

**Edit > Transform**'s Scale, Rotate and Shear have the same ring and buttons, on picture layers too.

## Editing nodes

<!-- films: 8.02 -->
<a href="https://youtu.be/Vi7EXlmcFW8" title="Bend shapes with nodes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Bend shapes with nodes](https://youtu.be/Vi7EXlmcFW8)
<!-- /films -->

**Direct Select** (`A`) is the white arrow. It works on the points of a path; holding `Ctrl` swaps the two arrows.

- Drag a **node**, a **handle**, or a **curve** itself to bend it. A dragged line moves.
- `Ins` adds a node, `Del` removes one and refits the curve so the shape stays close.
- `Alt`+click a node makes a corner; `Alt`+drag pulls handles out of it.
- `Alt`+click a **piece of a smart shape** (a pill's segment, a pie's slice, a bevel's frame or middle) picks that piece; `Alt`+`Shift`+click adds one or takes it away. Colour it, drag it, delete it: the shape becomes a group of its pieces, and one `Ctrl+Z` makes it the smart shape again. Pick pieces and change nothing, and it stays a smart shape.

| Key | |
|---|---|
| `Shift+C` / `S` / `Y` / `A` | node type: cusp, smooth, symmetric, auto |
| `Shift+L` / `Shift+U` | segment to line / to curve |
| `Shift+B` / `Shift+J` | break the path / join two ends |
| `Shift+K` | next corner type: round, chamfer, inverted, sharp |
| `H` | show or hide the handles |

**Corners.** A selected corner has a small ring inside it. Drag the ring to round the corner; double-click it to type the radius. The corner stays editable, so it can go back to sharp later.

## Colours, strokes and styles

<!-- films: 8.03 -->
<a href="https://youtu.be/eiXHAclaGV0" title="Strokes, arrows and dashes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Strokes, arrows and dashes](https://youtu.be/eiXHAclaGV0)
<!-- /films -->

On one page, to print: [Stroke, fill and style](../stroke-fill-cheatsheet.pdf).

- With objects selected, any colour you pick goes to them: FG to the strokes, BG to the fills.
- **Fill** (`F`): a click fills an object with BG, a right-click with FG, `Shift`+click colours the stroke. It lays [gradients and patterns from the Drawer](#gradient-and-pattern-bins) too. **Picker** (`I`) takes both colours from an object.
- **`Ctrl+Shift+Wheel` over a stroke** changes its width, a pixel a tick, with any tool. Down to 0 it is NONE; up again it comes back. Over the outline of an object without a stroke it starts one, in FG. Over one of several selected objects, all of them change. Everywhere else the keys do what they always did.
- **VECT → FILL AND STROKE**, or a right-click on the Direct Select button (the white arrow) in the toolbox, shows or hides the panel with everything (it is there from the start, in LAYER PROPERTIES): colours, gradient stops, width, ends, joins, dashes, corners, opacity. Only the value you change goes to the selected objects; the rest of their styles stay.
- `Ctrl+Shift+C` / `Ctrl+Shift+V` **copy and paste a style**. It is CSS text, so it can also come from or go to a web page.
- A closed shape's stroke lies **on the outline, outside or inside** it: ALIGN in the panel, or **VECT → STROKE**. An open line keeps the setting until you close it. With hard pixels every side is equally thick: WIDTH 1 OUTSIDE is the ring of pixels just around the shape, INSIDE the shape's own edge pixels.
- **VECT → STYLE → SET DEFAULT FROM SELECTION** makes new objects in this document look like the selected one. **SAVE DEFAULT AS GLOBAL** does it for all documents.

### RULE: nonzero or evenodd

RULE says what counts as *inside* when a path crosses itself or has another outline within it.

- **NONZERO** fills everything the outline goes round: a five-pointed star drawn in one line is solid. An inner outline is a hole only when it runs the other way round.
- **EVENODD** switches at every line crossed: in, out, in. The star's middle is empty, and an inner outline is always a hole.

On a plain rectangle or circle they look the same.

## Gradients

<!-- films: 8.04 -->
<a href="https://youtu.be/fhm5HNbjpKY" title="Colors that flow, gradients on shapes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Colors that flow, gradients on shapes](https://youtu.be/fhm5HNbjpKY)
<!-- /films -->

The **Gradient tool** (`Alt+G`) lays a gradient over the selected objects, or on a TEXTMODE layer in characters. Drag from where it starts to where it ends; `Shift` keeps it level or upright, `Ctrl+Shift` snaps to the angle steps, as for lines.

- The **diamonds** on the line are its colour stops. Drag one along the line; drag it off, or press `Del`, to remove it. Double-click the line to add one.
- Click a stop to give it FG, right-click for BG, or drop a colour on it from the palette strip or the Swatches panel.
- The **dot between two stops** is where the blend is half way.
- Tool Options has linear, radial or conical, clamp, repeat or mirror, and whether it is on the fill or the stroke. `Shift`+drag moves the bright middle of a radial (its focus).

### Gradient and pattern bins

The **Fill tool** (`F`) lays the Drawer's bins on objects, just as it does on pixels. Pick a gradient (`F2`) or a pattern (`F3`), or use a custom brush, which is laid in tiles. STYLE in Tool Options switches between SOLID, GRADIENT and PATTERN.

1. **Click** an object to fill it, or **drag** across it to place the gradient or move the pattern. The right button turns a gradient round or swaps a pattern's FG and BG. With **AUTO** lit in Tool Options (as it starts), a click on the stroke colours the stroke and a click inside colours the fill. `Shift`+click does the stroke from anywhere.
2. The **handles stay up**. A gradient has the Gradient tool's. A pattern has a frame: its first corner moves it, the diamonds stretch it, the far corner sizes it (`Shift`: whole times), and the round one turns it (`Shift` or `Ctrl`: in steps).
3. **Click another bin** to swap the paint and keep its place.
4. `Enter`, `Esc` or a click on nothing ends it. Click the object with the Fill tool again to go on later.

The FILL AND STROKE panel has the pattern's scale, turn and place as numbers, with FLIP X and FLIP Y. A gradient bin's **dither** comes along and is drawn in the object; edit the bin in the GRADIENT EDITOR while its handles are up and the object follows. SVG and PDF files have the gradient smooth, because neither format knows dither (DRAW reads its own SVG files back with it). **FROM: DRAWER** puts the picked bin on every selected object, **FROM: BRUSH** the custom brush. BRUSH is also a STYLE of the Fill tool, on picture layers too.

### A brush as paint

In the FILL AND STROKE panel, **PAINT: BRUSH** paints with your custom brush. The fill and the stroke can each have their own brush, with its own scale, turn and place.

- **Swap it**: with the FILL or STROKE tab open on BRUSH, click another brush in the Drawer. It lies where the old one did.
- **LAID** (stroke): **TILE** cuts the stroke out of brushes in tiles. **ALONG** sets one brush after the other along the line, with one on every corner and on both ends of an open line.
- Along the line, **SCALE** is the brush's size (WIDTH and the dashes do not count), **GAP** the pixels between two brushes (less than 0: they overlap), and **FACING** turns each brush with the line (FOLLOW) or leaves it as it is (UPRIGHT). The gaps stretch a little so the brushes come out even.
- **ALIGN** OUTSIDE or INSIDE sets the brushes beside a closed shape's outline.
- A pattern or brush that is turned or scaled has soft edges when ANTI-ALIASING is on. When it is off it keeps to hard pixels in its own colours.
- The object keeps a copy of the brush: changing the Drawer bin later does not change the object. Moving, scaling or turning the object leaves the brushes along its line as big as they are.

Plain SVG and PDF files, and OUTLINE STROKE, turn brushes along a line into one picture.

## Cutting, erasing and combining

<!-- films: 8.05 -->
<a href="https://youtu.be/WlptQbHTKbY" title="Combine and cut shapes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Combine and cut shapes](https://youtu.be/WlptQbHTKbY)
<!-- /films -->

**Marquees and lassos cut.** Select an area across some objects and drag it: the objects are cut along the selection's edge, curves staying curves. `Ctrl`+arrow, `Del`, Cut and Copy cut too. Nothing is cut until then.

- **VECT → DRAWING MODE → STROKE CUT EDGES** decides whether the stroke runs along the new edge. Dragging with the right button does the opposite once.
- If you would rather pick whole objects, use **VECT → DRAWING MODE → OBJECT**.

**Eraser** (`E`) cuts what it passes over. A line rubbed through becomes two lines.

**VECT → PATH** combines the selected objects. The lowest one keeps its style: **UNION**, **SUBTRACT** (the upper ones cut out of it), **INTERSECT**, **EXCLUDE**, **DIVIDE** (the lowest in pieces). **OUTLINE STROKE** turns a stroke into a filled shape.

## Pixels to vectors and back

<!-- films: 8.06 -->
<a href="https://youtu.be/06k8QOIEjEM" title="Trace a picture into shapes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Trace a picture into shapes](https://youtu.be/06k8QOIEjEM)
<!-- /films -->

- **TRACE BITMAP...** (right-click a layer → TURN IT INTO; on a vector layer also VECT → CONVERT) makes shapes from a picture, with a before | after preview (**SEE IT ON**: black, white, checks or merged with the layers below) and presets. **RESET** puts the values back, a double-click on a name only that one:

  | Mode | Use it for |
  |---|---|
  | OUTLINE | ink drawings, logos, one colour |
  | COLORS | pictures, in a chosen number of colours |
  | PIXEL ART | sprites: smooth shapes instead of stairs |
  | PIXELS | exactly the pixels, as shapes |

- **TRACE PIXELS EXACTLY** goes straight to the last one. **TEXTMODE TO RECTANGLES** does it for text art.
- **TEXT TO OUTLINES** replaces a text layer by its letters as shapes. The text can no longer be typed in; undo brings it back. For words you want to change later, use a text object (above).
- **RASTERIZE TO PIXEL LAYER** / **TEXTMODE LAYER** go the other way.

## Animation

<!-- films: 8.07 -->
<a href="https://youtu.be/wgCTynTB4uw" title="Move a shape over the frames"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Move a shape over the frames](https://youtu.be/wgCTynTB4uw)
<!-- /films -->

On a sprite sheet with frames, an object belongs to the frame it lies in. Moving, copying and deleting frames takes the objects along.

To move one object over many frames without drawing it again, give it **keys**:

1. Select the object and choose **VECT → ANIMATE → KEY POSITION** (or SCALE, ROTATION, OPACITY, ALL). It now shows on every frame.
2. Go to another frame and drag it with the Move tool. That sets a key there, and DRAW fills in the frames between.
3. The keys are lanes on the **X-sheet**, where you can move them and change their easing. **+ LANE** adds more.

**KEYS TO CELS** makes an ordinary object in every frame, to touch up by hand. **COPY TO NEXT FRAME** copies the selection. Keys go on whole objects or groups; a shape cannot morph into another.

## Files: SVG, PDF, EPS, RIPscrip, QB64

<!-- films: 8.08 -->
<a href="https://youtu.be/joY8Y0w3kPQ" title="SVG files, in and out"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[SVG files, in and out](https://youtu.be/joY8Y0w3kPQ)
<!-- /films -->

| | |
|---|---|
| **.svg** | File → EXPORT SVG... writes the visible vector layers. **VECT → SVG → KEEP DRAW DATA IN SVG FILES** also keeps layers, smart shapes and node types, for opening in DRAW again. `Ctrl+C` puts the objects on the clipboard as SVG; SVG text can be pasted |
| **.pdf** **.eps** | the whole document; vector layers stay shapes, others are pictures. EPS knows no transparency, so see-through colours are mixed with white |
| **.rip** | RIPscrip, BBS vector graphics: File → Open makes a [RIP layer](#rip-layers) of one, with its commands as they are. **Layer → NEW LAYER OF KIND → NEW VECTOR LAYER FROM SVG...** (`--vector-svg`) takes its shapes as objects instead; pattern fills go out again as patterns. **VECT → RIPSCRIP PREVIEW** shows the layers as a RIP terminal would. NEW IMAGE → SYSTEMS → RIPSCRIP sets the size and palette |
| **.bas** | Export QB64 Project writes a vector layer as a SUB: its SVG, or `LINE` and `PSET` statements with hard pixels |

**VECT → SVG → EDIT SVG SOURCE** opens the layer in the text editor from Settings → CODE. Each save redraws the layer; a mistake is reported and changes nothing. The [INSPECTOR](17-history.md) (**View → PANELS → INSPECTOR**) lists the same source: click a row to select its object.

![A selected rectangle, and its line lit in the SVG source below](images/ch25-svg-source.png)

From the command line:

```bash
DRAW logo.svg --export logo.png
DRAW page.draw --export page.pdf
DRAW --thumbnail logo.svg logo.png --size 128     # one small picture, no window
```

## RIP layers

<!-- films: 6.12 -->
<a href="https://youtu.be/A0Y4k7WSb9Y" title="Draw a RIP screen"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Draw a RIP screen](https://youtu.be/A0Y4k7WSb9Y)
<!-- /films -->

RIPscrip is what bulletin boards sent to draw pictures over a modem: not pixels but commands, played one after another on a 640 x 350 screen with 16 colors. A **RIP layer** is such a recording. Every tool you use on it adds its commands at the end, and the layer shows exactly what a caller's terminal would.

**Layer > NEW LAYER OF KIND > NEW RIP LAYER** makes an empty one, **NEW RIP LAYER FROM FILE...** takes a `.rip` with its commands as they are. Both need a 640 x 350 document (File > New > SYSTEMS > RIPSCRIP, which starts with a RIP layer); in any other size the menu rows are grey.

| Tool | What is recorded |
|---|---|
| Line, Polygon, Rectangle, Ellipse, Bezier, Smart Shapes | Lines, boxes, circles, polygons and curves: **FG** is the line, **BG** the fill |
| Brush, Eraser | A line through the points that matter, 1 or 3 pixels wide. The Eraser draws in color 0 |
| Dot, Spray | Pixels, bars and discs. One press of the spray is one action |
| Fill | A flood up to the color around the spot you click |
| Text (`T`) | Click, then type. `Enter` writes the line and starts the next below it, `Esc` is done, the arrows move it, `Ctrl+Z` drops it. FONT and SIZE are in the panel: the 8x8 font and the ten stroke fonts callers' terminals have |

The status bar shows the recording's size and, with a tool in hand, what the next action will add (`RIP: 1.2 K +10`). The size is on the layer's row too.

The RIP panel (where LAYER PROPERTIES is) shows the recording's size, its number of commands and how long it takes at 2400 baud. **FILL**, **LINE** and **MODE** choose the pattern, the line style and copy or XOR for what you draw next.

### Buttons and regions

<!-- films: 6.13 -->
<a href="https://youtu.be/MqwccWRCkr0" title="Buttons on a RIP screen"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Buttons on a RIP screen](https://youtu.be/MqwccWRCkr0)
<!-- /films -->

A RIP screen can be clicked. The **RIP** workspace (`Layer > RIP > RIP BUTTON TOOL`, `RIP REGION TOOL` in any other) puts three more tools in the toolbox:

- **RIP Button**: drag a box and it is a button. FG is the color of its text, BG the button's. The panel sets its LABEL, what it SENDS to the BBS (`^M` is Enter), the KEY that presses it, and its LOOK.
- **RIP Region**: drag a box over anything you drew and it can be clicked too.
- **RIP Select** (`Layer > RIP > RIP SELECT TOOL`): click a button, a region or anything drawn to select it.

What you have just drawn is selected, so you can type what it SENDS right away. `Esc` lets go of it.

**Changing things.** With RIP Select, drag to move and use the handles to resize a button or region. `Shift` + click adds more, a drag from an empty place selects all it touches, and `Alt` + click reaches what lies below. The panel shows what is selected: its place and size, a button's LABEL, SENDS, KEY and LOOK, or a drawn text. Double-click to type into it. With several selected the panel aligns them (LEFT, CENTER, RIGHT, TOP, MIDDLE, BOTTOM) or spaces them evenly (ACROSS, DOWN), and so do the align commands you know from vectors. Every one of these changes can be undone, also with ONE UNDO on.

A flood fill is written as "fill from here", so moving the shape around it can open a gap. DRAW moves it as you asked and warns you when the fill spills out.

FLASH turns the colors while the mouse button is down, and CLEAR SCREEN wipes the caller's screen after the click. While one of the three tools is in hand, a dashed frame shows every place that can be clicked and what it sends. The frames are not part of the picture.

- **Colors**: 16 at a time, out of the EGA's 64. A new EGA color takes the place of one the picture does not use; anything else becomes the nearest.
- **Undo**: a recording only goes forward, so `Ctrl+Z` takes the last thing drawn back and no more. Turn **ONE UNDO** off in the panel for DRAW's usual undo.
- **EXPORT...** writes the recording as a `.rip`. File > EXPORT RIPSCRIP does the same when the RIP layer is the only one showing.
- **COMPILED...** throws the recording away and writes new commands for the finished picture: filled shapes, lines, floods and text that draw it again, pixel for pixel. After a lot of drawing over it is often shorter. What a caller sees while it loads is in another order.
- **Several layers**: with more than one layer showing, File > EXPORT RIPSCRIP compiles what you see, and buttons and regions stay clickable. This works for picture layers too, in a 640 x 350 document. DRAW replays the file and compares it before it is saved. Shaded and dithered pictures make long files.
- From the command line: `--rip FILE` (or `--rip new`), with `--export OUT.rip` or `OUT.png`. `--export-set COMPILE=1` compiles.

## IGS layers

IGS, **Instant Graphics and Sound**, is what bulletin boards sent to callers with an Atari ST: lines, boxes, circles, fills and text, and also loops, pauses and color changes, so a screen can move. Larry G. Mears wrote it in 1988. An **IGS layer** keeps such a file as it is and shows the picture it ends with.

**File > OPEN** takes a `.ig` / `.igs` and makes a document of the right size, with the picture's own colors as its palette (16 in LOW, 4 in MEDIUM, black and white in HIGH). **Layer > NEW LAYER OF KIND > NEW IGS LAYER FROM FILE...** adds one to a document of 320 x 200, 640 x 200 or 640 x 400.

The **IGS** panel (where LAYER PROPERTIES is) plays it:

- **PLAY** shows it as a caller saw it, with its pauses and its sound. At the end the finished picture stays.
- **It waits for you** where the file waits for its caller, and the panel says for what: **PRESS A KEY**, **TYPE, THEN ENTER**, or a click on one of its zones. While it waits, the keys go to the picture and not to DRAW's shortcuts. A key also ends a long pause. `Esc` stops there, and PLAY goes on from that point. There is no board to read the answer, so the picture is the same whatever you press.
- The **palette** has the colors of that moment while it plays, and the finished picture's at the end. Once you change the palette yourself, it is left alone.
- **<** and **>** go one command back or on, the slider anywhere, **ALL** to the finished picture. The list shows what each command does; click one to see the picture after it.
- **SPEED** is the modem's. It is the one MODEM PREVIEW uses too. Pauses keep their own time.
- **SCREEN** is the Atari's: LOW has 320 x 200 dots and 16 colors, MEDIUM 640 x 200 and 4, HIGH 640 x 400 in black and white. A file seldom says which, so DRAW guesses from its coordinates. If it looks wrong, try another. The canvas shows the pixels as tall as the ST's monitor did; the **PX** box in the status bar makes them square ([Ch. 11](11-canvas-view.md)).
- The list and the INSPECTOR name each sound: **SOUND 8 - LONG BELL**. A note names the sound it is played with.
- **SOUND** is there when the file has any: the twenty effects and the notes of the Atari's sound chip. It is as loud as an animation's soundtrack. MIDI in a file is not played.
- **EXPORT...** writes the file again, byte for byte. A name that ends in `.wav` gets its sound, `.gif` an animated GIF of it playing, and `.mp4` a video of it playing with its sound (`.webm` too when ffmpeg is there). GIF and video come in at SPEED, and hold the finished picture for two seconds.

The INSPECTOR lists the commands too. Click the picture there and the one that drew that spot lights up.

### Drawing IGS

**File > NEW > SYSTEMS > ATARI ST IGS** starts with an empty one; **Layer > NEW LAYER OF KIND > NEW IGS LAYER** adds one to a document of an ST's size. The tools you know write commands on it: Line, the boxes, ellipses, polygons and curves, Smart Shapes, Brush, Dot, Spray, Fill, Eraser and Text. FG draws lines, BG fills, as on a vector layer. Every action is one undo step.

What you draw goes **after the command the panel shows**. That is the end for the finished picture; `<`, a click on a row, or the slider takes you anywhere else, and what comes later stays as it was.

A color that is not on the screen becomes one of its free colors, as near as the ST can have it; when none is free, or something is drawn later, the nearest one is taken.

The **PEN** tab has what an ST draws with:

| Row | What it does |
|---|---|
| LINE, ENDS | Six line styles; plain ends, arrows or round ones. Lines wider than a pixel (the brush size) are always solid |
| FILL, EDGE | Nothing, solid, 24 patterns, 12 kinds of lines; below it you see the pattern, in the FG color. EDGE draws the outline of a patterned shape |
| MODE | REPLACE: the gaps of a pattern are color 0. CLEAR: they are see-through. XOR: turns what is there, twice is gone. REVERSE: draws the gaps |
| SIZE | The Text tool's letters: **8** is 6 x 6 pixels, **9** is 8 x 8, **10** is 8 x 16; **16**, **18** and **20** are the same twice as big |
| TURN, BOLD ... | Four directions; bold, light, slanted, outlined, underlined, together if you like |

For text click where it starts and type. `Enter` goes on a line below, the arrow keys move it, `Esc` is done.

### Changing what is there

With the **Move tool** (`V`) click anything drawn: a frame shows it, and the panel says what it is. Drag it, or move it with the arrow keys (`Shift`: bigger steps). `Shift` while you drag keeps it straight across or down. `Del` takes it out. **COLOR** draws it in the FG color, **EARLIER** and **LATER** change what covers what. Nothing else in the file changes.

### Pauses, loops and copies

The **ADD** tab puts things between the commands that no tool draws:

- **PAUSE**: so many seconds. A whole second can be ended by the caller with a key.
- **SOUND**: one of the twenty sounds IGS has. HEAR plays it first.
- **REPEAT**: what is picked, or else the last thing drawn, again and again, each a step further and after a wait. Where the ST's own loop can do it, it is one short command.
- **COPY**: select a box with the Marquee tool, COPY, and click where it goes. **KEEP** puts the box in the ST's memory and **PLACE** takes it out again, also after the screen was drawn over. MODE has the ST's sixteen ways of putting one picture over another.
- **MOVE THE SELECTED BOX**: a car drives past, a cursor crosses the screen. Select a box with the Marquee tool, press **MOVE TO...** and click where it is to go; `Shift` keeps the way straight. It goes there STEP pixels at a time, with WAIT seconds after each, and the picture it went over comes back behind it. **BEHIND** is what stays where it started: EMPTY (the color at the box's edge) or A COPY. The box moves as it is, with its corners, so cut it close. Move it again from where it ended and it goes on, around a corner or back. This uses the ST's memory: what KEEP put there is gone after it.

### Keys and clicks: what a file asks of its caller

The **ASK** tab is for menus and for screens that wait:

- **WAIT FOR** puts a stop in the file: **A KEY**, **A LINE** (typed, then `Enter`) or **A CLICK**. With **TELL THE BBS** the answer is sent to the board; without it only the picture waits.
- **CLICK ZONE**: select a box with the Marquee tool, type in **SENDS** what a click there should send, as if the caller had typed it, and press **ADD**. **THEN ENTER** sends `Enter` after it. An ST has 47 zones. A zone is not seen, so draw a button there, and put A CLICK after the zones.
- While the tab is open the zones are shown over the picture with their number and what they send. With the Move tool click one, drag it, or take it out with `Del`. Where two overlap, the lower number counts. **END ALL** forgets every zone from that command on.

PLAY tries it: it stops, and goes on when you answer.

### Music and sounds: the IGS X-SHEET

**View > PANELS > IGS X-SHEET**, `Num 8` on an IGS layer, or the button in the ADD tab opens a panel that shows the file in time, from left to right, at the speed the PLAY tab has:

- **SECONDS** and **PICTURE**: the marks are things being drawn, the thin line is a pause. Click there and the layer is as it was at that moment.
- **IGS MUSIC**: the tunes. Click an empty place and a new one begins there.
- **IGS SOUND**: the sound effects. Pick one of the twenty below (you hear it) and click where it should start. With a sound picked, clicking another name changes it.

Drag a tune or a sound to another time; **REMOVE** takes out the one picked. `Ctrl+wheel` zooms, the wheel scrolls, **ALL** shows everything. A gray box is sound out of a loop or the ST's memory: it is shown, but not changed here. The ST does one thing after another, so a sound put into a pause cuts the pause in two, and what comes after it stays where it was in time.

With a tune picked the panel has a **piano roll**. Up is higher, each line of a C has its name.

| To | Do |
|---|---|
| Put a note | Click. Drag to the right for a longer one |
| Move it | Drag it |
| Make it longer or shorter | Drag its right end |
| Take it out | Click it, or right-click |
| See more | The wheel for higher and lower, `Shift+wheel` for earlier and later, `Ctrl+wheel` to zoom |

The ST plays three notes at once: **VOICE** 1, 2 and 3, each in its color. **STEP** is where notes begin and end, **SPEED** is beats a minute for the whole tune, **VOLUME** and **INSTRUMENT** are for the next notes. An instrument is one of the twenty sounds, played at the note's height: 1 RED ALERT, 8 LONG BELL and 12 EERIE SOUND are the ones that hold a tune; 3, 11 and 16 slide, and the rest are noises, good for drums. **HEAR** plays only this tune.

**PLAY STRING...** shows the tune as a QB64-PE `PLAY` string to copy, and takes one: paste yours, press `Enter`, and it is the tune. Notes with commas between them sound together.

What is drawn while a tune plays goes between its notes, as it did in the files of the time. A new tune spreads what comes after it over its own length, up to the next pause.

### Any picture as IGS

**File > EXPORT IGS PICTURE...** writes what you see, whatever layers it is made of, as Instant Graphics commands: boxes, polygons, lines and fill patterns that draw it again pixel for pixel. DRAW runs the file and compares it before it is saved. The document has to have an ST's size, 320 x 200 (16 colors), 640 x 200 (4) or 640 x 400 (2); colors the ST does not have become the nearest one. The message afterwards says how long the file is and how long a caller waits for it. Clean shapes and few colors make short files. A photo or noise gets long: then the picture goes out as the ST's screen memory, 32000 bytes, which needs Instant Graphics 2.20 or later. A dither is drawn with patterns the file brings along (Instant Graphics 2.18 or later), so it is the same on every ST.

The caller sees it being drawn, color by color. If they should see it all at once, choose **SHOW IT ALL AT ONCE** in the EXPORT window (File > EXPORT, INSTANT GRAPHICS) or `--export-set ATONCE=1`: everything is drawn in one color, unseen, and the real colors come last.

**Layer > NEW LAYER OF KIND > IGS LAYER FROM THE PICTURE** makes an IGS layer of it instead, to go on with: sounds, music, pauses, more drawing.

From the command line: `DRAW --export picture.ig picture.png`, and `--export-set COMPILE=1` when the document has an IGS layer whose own file you don't want.

Right-click an IGS layer > RASTERIZE makes paint of it. Its letters are the Atari's own, in all six sizes; the fill patterns are DRAW's, so they can differ a little.

From the command line: `--igs FILE`, with `--export OUT.ig`, `OUT.png`, `OUT.wav` or `OUT.mp4`, and `--export-anim OUT.gif` for it playing.

Larry G. Mears' source of Instant Graphics! was used for this, and his program's sound effects, which are by Kevin Moody and Anthony Rau. How artists worked with IGS comes from Steve Turnbull's *Instant Graphics Made Simple!*. The Atari ST's fonts were gathered by Josh Renaud, whose [Break Into Chat](https://breakintochat.com) keeps the history of IGS and of the BBSes that used it.

## Teletext layers

<!-- films: 6.11 -->
<a href="https://youtu.be/kOmdj6EwNV8" title="A teletext page"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A teletext page](https://youtu.be/kOmdj6EwNV8)
<!-- /films -->

Teletext is the text and picture service televisions showed from the 1970s on: pages of 40 x 25 cells in 8 colors. A cell is a letter or a block of 2 x 3 dots, its sixels. A **teletext layer** is such a page. It needs a 480 x 500 document: File > New > SYSTEMS > TELETEXT, which starts with such a layer. **Layer > NEW LAYER OF KIND > NEW TELETEXT LAYER** adds more. A `.tti`, `.t42` or `.ep1` file opens as a document of its own, a layer a page. So do a `.bin` of 1000 codes and a short `.txt` with an edit.tf link in it.

Teletext has one rule that makes it hard to draw: a color change is a *control code*, and the code takes up a cell. You do not have to think about it. Paint with any of the drawing tools and DRAW puts the codes where they fit, hiding most of them.

- **Brush, Line, Rectangle, Ellipse, Polygon, Fill, Eraser ...** paint sixels in the nearest of the 8 colors.
- **Sixel Pencil** sets one sixel at a time: left button FG, right button BG.
- **Text** (`T`): click a cell and type. FG is the letters' color, BG what they stand on; right-click for the other way round. Enter goes to the next line, Esc ends it.

### Clashes

Now and then a color changes where no code fits. That cell is framed in orange and the status bar counts it. The TELETEXT panel (where LAYER PROPERTIES is) has three ways out:

| Button | What it does |
| ------ | ------------ |
| **MAKE ROOM** | The cell before gives way to the code. |
| **RECOLOR** | The cell keeps to the two colors it has there. |
| **ACCEPT** | The picture becomes what teletext shows now. |

### The panel

- **SHOW CODES** marks every cell that holds a code: `SR` sixels red, `AY` yellow text, `NB` new background, `HG` hold.
- **EDIT: CODES** turns DRAW's own placing off. Choose a **CODE** and put it in a cell with the **Place Code** tool; the same click again takes it out, a right-click takes up the code that is there.
- **DOUBLE HEIGHT**, **FLASH**, **CONCEAL** and **SEPARATED** (gaps between the sixels) go on what you paint and type from then on. Double height is for text. **REVEAL** shows what is concealed.
- **BIG LETTERS** makes the letters you type out of sixels, 4 cells wide and 3 high. **FONT**, under it while it is on, picks the 8 × 8 font they are of.
- **FROM LAYERS** turns what the other layers show into sixels, DITHER says how much it mixes colors.
- **LETTERS** picks the country's own characters. **PAGE** is the page number and subpage, **LINKS** where the red, green, yellow and blue keys go.
- **LEVEL 2.5** gives the page 8 colors of its own out of 4096, a color around it, side panels for wide screens, and orders that mend clashes without a cell. Older televisions show the page without them. Characters of a page's own (DRCS) are not supported.

### Files

**EXPORT...** in the panel writes `.tti`, `.t42` (packets, for a Raspberry Pi teletext inserter), `.bin` (1000 codes), an edit.tf link, or a `.gif` that flashes. Several teletext layers are several pages; layers with the same page number become its subpages. **COPY LINK** puts the page on the clipboard as a link that opens in edit.tf, and NEW TELETEXT LAYER FROM A COPIED LINK (command palette) reads one. On the command line: `--teletext FILE`, `--export page.tti`, `--export-anim page.gif`.

The **TELETEXT** workspace puts the Sixel Pencil, Show Codes and Place Code in the toolbox.

## 3D layers

<!-- films: 9.08 9.09 -->
<a href="https://youtu.be/NfT9m_C8Y-g" title="A 3D model as pixel art"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A 3D model as pixel art](https://youtu.be/NfT9m_C8Y-g) · <a href="https://youtu.be/xST4VmTw2CE" title="Your logo in 3D, turning"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Your logo in 3D, turning](https://youtu.be/xST4VmTw2CE)
<!-- /films -->

A **3D layer** is a small stage: models, lights and a camera, drawn as pixels. It is for placing and lighting models you already have and getting pixel art out of them, not for building models.

- **Layer > NEW LAYER OF KIND > NEW 3D LAYER** starts with a light. **NEW 3D LAYER FROM MODEL...** reads an `.obj` (with its `.mtl` and pictures), a `.glb`, a `.gltf`, or the model bu1ld0r exported beside a `.bld`. File > Open and dropping a file work too, and then the document is the model.
- The model is kept inside the `.draw`. While its file is still there DRAW watches it: save it again in your 3D program and the layer follows.
- `SAMPLES/3D` has a house and a ship to try.

### On the canvas

The **3D** workspace puts **Rotate**, **Scale**, **Orbit Camera** and **Add Light** in the toolbox and opens the 3D panel. The first three say what a drag does; the Move tool (`V`) makes it move again.

These work while the 3D layer is the current one. The drawing tools do not paint on it; RASTERIZE makes a picture layer to paint on.

| Input | |
|---|---|
| Click | selects a thing; beside everything, the camera |
| Drag a thing | moves it over the ground (or turns or scales it: DRAG in the panel) |
| Drag a colored handle | the same along X (red), Y (green) or Z (blue) only |
| `G`, `R`, `S` | move, turn, scale with the pointer; `X` `Y` `Z` keep to an axis, `Shift` with them to the other two; a number is exact; `Enter` or click keeps, `Esc` or right-click puts back |
| `Shift` while turning | steps of 15 degrees |
| `Ctrl` while moving | snapping on or off (SNAP in the panel) |
| Middle drag · `Shift` + middle drag | turns the camera · shifts it |
| Wheel | nearer, further. `Ctrl` + wheel zooms the canvas as ever |
| `Delete` | takes the selected thing out (COPY is in the panel) |

So `R` `Y` `45` `Enter` turns the selected thing 45 degrees.

### The 3D panel

It is where LAYER PROPERTIES is. When you do not see it: **View > Panels > 3D**.

- **The list** has the camera and everything in the scene. CUBE, BALL, TUBE, CONE, RING and PLANE are ready-made; there can be four lights. A thing **UNDER** another moves with it; a PIVOT is an empty point to hang things on.
- **The selected thing**: its place, turn and size as numbers, its color, and what it shows. PICTURE > LAYER puts another layer of the document on a model, so you can paint a texture and see it on the model as you go.
- **BOARD** makes a board of the layer under this one: its opaque pixels, as THICK as you like. This is how a vector logo becomes a 3D one. It follows the layer.
- **CAMERA**: FRONT, SIDE, TOP, BACK, FIT, and **ISO 2:1**, the pixel artist's isometric view, where edges on the ground step two pixels across and one down.
- **PIXELS**: how it is drawn. ANTI-ALIAS gives it soft edges: a new 3D layer has it when the toolbox's AA button is on, and the button on a 3D layer changes that layer only (one undo step). With PALETTE, or with the AA button's PALETTE ONLY, the soft edges use palette colors. SIZE makes blocks of 2 x 2 or 4 x 4, BANDS puts the light in 2 to 6 steps, PALETTE uses only the document's colors, with DITHER as much as you like, and OUTLINE draws lines around things or along their edges too. CLEAN LINES takes the double pixels out of corners.

### Moving

In a document with frames the panel has keys. **KEY HERE** remembers the selected thing (or the camera) at this frame; between two keys it moves, with the EASE you choose. A thing with keys gets a new one wherever you move it. **TURNTABLE** sends the camera once around over all the frames.

### What comes out

- **SHEET...** draws the scene from 4, 8 or 16 sides and saves a sprite sheet as a PNG, four pictures to a row.
- **RASTERIZE** makes a plain picture layer, **TEXTMODE...** opens the converter for ANSI, ASCII and PETSCII.
- Any export shows the layer as you see it. On the command line: `./DRAW.run --model ship.obj --3d-set VIEW=iso --3d-set BANDS=3 --export ship.png`.

DRAW draws 3D itself, without the graphics card, so a picture is the same on every computer. Shadows, moving skeletons and bump maps are not supported.

## Transparency

<!-- films: 4.10 -->
<a href="https://youtu.be/nM22sDyMnAM" title="Fade things out"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Fade things out](https://youtu.be/nM22sDyMnAM)
<!-- /films -->

The **Transparency tool** (`Alt+T`) fades objects, or a whole picture layer, from solid to clear along a line. It works like the Gradient tool; its stops are opacities. Turn the wheel over a stop for 5 % steps, or double-click it to type the number.

**The fill and the stroke fade on their own.** Start the drag on the fill to fade the fill, on the stroke to fade the stroke. A mark beside the cursor shows which one it will be: a box for the fill, a slanted line for the stroke, both for the whole object. The Fill and Gradient tools show it too.

**AUTO** in Tool Options takes the side under the pointer: the stroke on the stroke, the fill inside. The mark at the cursor's top right shows which. **BOTH / FILL / STROKE** hold the Transparency and Fill tools to one, wherever you click; AUTO lets go. BOTH fades the object as one piece; so does a group, always. An object faded as one stays that way until you remove its fade.

**REMOVE** takes every fade of the selected objects, or only the held side's.

On a picture layer the pixels underneath are kept, so the fade can be changed or removed later, even after saving. **Layer → TRANSPARENCY GRADIENT → APPLY TRANSPARENCY GRADIENT** makes it final. Flipping, scaling or filling the layer also does.

## Warp

<!-- films: 4.09 -->
<a href="https://youtu.be/g1qeVptNZzE" title="Push pixels about with Warp"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Push pixels about with Warp](https://youtu.be/g1qeVptNZzE)
<!-- /films -->

The **Warp tool** (`Alt+W`) bends pixels, and the paths of a vector layer. The modes are in Tool Options; `[` and `]` size the brush.

| Mode | |
|---|---|
| PUSH | smears along the drag |
| TWIRL | turns; `Shift` the other way |
| PINCH / BLOAT | pulls in / swells; `Shift` swaps them |
| RESTORE | brings back the picture from before (picture layers) |
| MESH | a grid of points to drag |

**HARD PIXELS** (on by default) never makes a new colour, so pixel art keeps its palette. A selection limits the warp.

## Slices

<!-- films: 10.05 -->
<a href="https://youtu.be/AotVlykrbko" title="Slices, many files from one picture"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Slices, many files from one picture](https://youtu.be/AotVlykrbko)
<!-- /films -->

A **slice** is a named box on the canvas that is exported as its own picture, for example one button of a mockup or one tile of a sheet.

1. Take the **Slice tool** (`Alt+K`) and drag a box, or use **TOOLS → SLICES** to make them from the frames, the grid or the selection.
2. Double-click a slice to name it.
3. **File → EXPORT PART → EXPORT SLICES...** writes a file for each. `--export-slices DIR` does the same from the command line.

While the Slice tool is on, the **SLICES** panel shows how many there are and which are selected. Click a row to select a slice (`Ctrl` adds, `Shift` takes all between), then set its name, X, Y, W, H, **FORMAT** (PNG, JPG, GIF, BMP, TGA, QOI) and **SCALE** (1 to 16 times). With several selected, a change goes to all of them. Right-click the Slice button in the toolbox to show or hide it (**View → Panels → Layer Properties** does, too).

**Divide.** Right-click a slice and choose **DIVIDE INTO COLUMNS...**, **ROWS...** or **A GRID...**. Type a number (`4`, or `4 x 2` for a grid) for that many equal pieces, or a size (`16px`) for as many of that size as fit. All selected slices are cut at once.

**Folders.** Each slice has a **FOLDER** under the export folder, such as `ICONS/SMALL`. `{group}` in it stands for the layer group the slice shows; the **GROUP** button puts it there. **EXPORT FOLDER...** picks one place for the whole document, kept in the `.draw` as seen from the file, and **EXPORT** then stops asking.

> Example, a theme sheet: put each theme's layers in a group named `DEFAULT` and `DARK`, set the slices' FOLDER to `{group}/IMAGES/TOOLBOX` and the export folder to `ASSETS/THEMES`. **EXPORT ALL** writes every icon to its place.

**Edit → SNAPPING → SNAP TO SLICES** makes the shape tools, moves and new slices line up with the edges of the slices ([Guides + Rulers](06-transforms-adjustments.md#guides--rulers)).

Slices are saved in the `.draw`.

## Settings

**Settings → VECTOR** has the defaults: soft edges, snap, brush smoothing, drawing mode, cut edges, selection scope, the style of new objects, and DRAW data in SVG files.

**Customize Controls → LOAD PRESET** has an **Inkscape** keymap.

## Good to know

- Effects, filters and painting tools such as Spray need pixels. Rasterize the layer, or a duplicate of it.
- An unfilled object is cut and erased as a line.
- An older DRAW shows a vector layer as the picture it last was.
- Up to 64 lanes of keys fit on one layer.

---

See also: [Chapter 4 — Layers](04-layers.md) · [Chapter 10 — File I/O](10-file-io.md) · [Shortcuts](../../SHORTCUTS.md)

➡️ Next: [Chapter 26 — Shaders and Live Effects](26-shaders-live-effects.md)
