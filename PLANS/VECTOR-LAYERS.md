# Vector layers

Rick's spec "DRAW vector layers spec" (Claude Doc, decisions settled 2026-12-16), built on branch
`vector-layers` from 2026-12-22. The spec's text is at the end. Status: the checklist at the end of
the design part.

## Design

**The layer.** A code layer (`LAYER_TYPE_CODE`) of the kind `CLAY_KIND_VECTOR` (2), beside PROGRAM
and DRAW STRING. Its source is one line of SVG in `CLAY_VALS(k)` (`SVG=...`), so undo
(`CLAY_state$` / `CLAY_record` / `CLAY_history_apply`), the `drCd` chunk, duplicate, rasterize and
the layer row all come from the code layer. An older DRAW keeps the last pixels.

| Piece | Where | What |
|---|---|---|
| Core (pure) | `TOOLS/VECTOR` (`VEC_`) | the object list (`VEC_OBJ` TYPE array), nodes, styles, gradients, matrices, SVG write + read, bounding boxes, flattening, hit tests. No DRAW globals. `QA/unit/vector-unit.bas` |
| Geometry (native) | `native/vector_geom.h` (`vg_`) | Pixel-Perfect rasterizer, booleans, offsets, curve fitting, tracing. In and out: path text (`d`), so it has its own g++ unit test and no state |
| The layer's glue | `TOOLS/VECTOR-RUN` (`VECX_`) | which layer the model holds, render into the cache, undo steps, tools, selection, menu actions, QA dump |
| UI | `GUI/VECTOR-PANEL`, Settings VECTOR tab, VECT menu | FILL AND STROKE panel, options |

**One model in memory.** `VEC_O()` holds the objects of one layer at a time (`VECX_use% slot`:
reads the layer's SVG again only when it changed). Work across layers (scope ALL VECTOR LAYERS)
goes layer by layer. A change is: edit the model, `VECX_commit label` = SVG out, render, one undo step.

**Objects** are a flat list in drawing order, a group before its members (`par` = the group's id).
Every object has its own matrix (parent then child), a kind (path, rect, ellipse, star, smart shape,
group), its parameters or its nodes (packed in one string), and its style. Shapes turn into a path on
CONVERT TO PATH or when a node is edited.

**Coordinates** are canvas pixels; pixel (3, 4) covers 3..4 x 4..5, its centre is (3.5, 4.5). The
snap default puts nodes on centres, so a 1 px stroke covers one pixel row. An object with no stroke
snaps to pixel edges instead (its fill then covers whole pixels).

**Drawing** AA = QB64-PE's own loader (`_LOADIMAGE(svg, 32, "memory")`, nanosvg; confirmed in
`internal/c/parts/video/image/image.cpp`): paths, flat / linear / radial paint, caps, joins, dashes,
fill rule. Pixel-Perfect = `vg_raster`. Corners, midpoints and smart shapes are baked first.

**Commands.** `VECX_cmd_filter%` runs first in `CMD_execute_action` (as `CLAY_cmd_filter%` does): on a
vector layer the ordinary commands (copy, paste, clear, flip, rotate, scale, group ...) get their
vector meaning; so the keys, menus and palette need no second set. New ids from 3500.

## Keys that clashed

| Key | DRAW today | On a vector layer |
|---|---|---|
| Ctrl+Shift+C / Ctrl+Shift+V | Copy Merged / Paste from OS clipboard | COPY STYLE / PASTE STYLE while objects are selected; else as today. COPY AS SVG has no key of its own (the spec names Ctrl+Shift+C twice: style wins, plain Ctrl+C also puts the SVG on the OS clipboard) |
| A | nothing | Direct Select everywhere (off a vector layer it only says what it is for) |
| V | Move | the black arrow (same tool) |
| H | flip horizontal | flips the selected objects; with Direct Select it shows / hides handles |
| Shift+C / S / Y / A | filled ellipse / - / - / - | node types, only with Direct Select and nodes selected |
| Ins, Del / Backspace, Shift+B / J / L / U | - / clear, fill / - | Direct Select: insert node, delete node, break path, join ends, segment to line / to curve |
| Ctrl held | symmetry centre click | swaps the arrows with one of the two arrow tools |
| Ctrl+G / Ctrl+Shift+G | new layer group / group from selection | group / ungroup objects while objects are selected |

## Direct Select (V7)

`TOOLS/VECTOR-NODES` (`VEC_`, pure, on `VEC_ND()`; the selected nodes have `.sel`): `VEC_sel_move`,
`VEC_handle_put` (the other handle by the type), `VEC_node_type`, `VEC_split&`, `VEC_insert&`,
`VEC_delete_nodes` (one curve fitted by least squares to what the run looked like: `VEC_fit1`, the
brush path uses it too), `VEC_break&`, `VEC_join%`, `VEC_segs_to&`, `VEC_bend`, `VEC_near_seg&`.
`TOOLS/VECTOR-DIRECT` (`VECD_`): `VECD_white%` = which arrow it is now (the tool, turned round while Ctrl
is held, fixed at the press); the drag shares `VECA.mode`. An object shows its nodes when it or its
group is selected; the selected nodes are `VECD_NS` (layer, object, node, place), on several layers
with that scope. Commands go through `VECD_do` (every layer with selected nodes, one undo step). A
shape with parameters becomes a path at its first real node edit; dragged with all its nodes it only
moves. A line dragged moves, a curve dragged bends. The nodes and handles land on pixel middles (edges
without a stroke), the grid, and DRAW's Smart Guides (`VECA_guides`, the black arrow's drags too).
Alt also counts when it goes down after the button. The bend is the least-norm answer for the two
handles: h1 = d B1 / (B1^2 + B2^2), h2 = d B2 / (B1^2 + B2^2).

## Corners and stroke styles (V8)

A node's `ct` / `cr` = its corner (sharp, fillet, chamfer, inverted) and radius; the node stays the sharp
point, `VEC_bake` cuts it when it is drawn. `VEC_corner%` = the way into a corner, its angle and room;
`VEC_corners&` sets them. A selected corner has a ring inside it (`VECD_corner_at%`, handle
`VEC_H_CORNER`): drag = the radius (r = distance along the bisector * sin(half the angle)), Alt+click or
Shift+K = the next kind, double-click = a number. All four nodes of a rect, round: it stays a rect with
`rx`; `VEC_nodes_of` gives a rect with rx = ry as four round corners. With the black arrow the corner
commands take every corner of the object (`VECD_corners_of&`). VECT > STROKE: `VECS_action` (width, ends,
joins, miter limit, dash presets in stroke widths, dashes, offset) through `VECS_do`. QA
`vector-corners.sh`, `vector-stroke.sh`.

## Magic Wand and SELECT SAME (V9)

`TOOLS/VECTOR-WAND` (`VECW_`): `VECW_R()` = what to be the same as (the clicked object, the selected
ones, FG / BG), `VECW_take&` marks the matches on every layer in the scope by the selection mode
(`VEC_same%`: fill, stroke paint, width; `WAND_TOLERANCE` per channel). Objects in a group are taken by
themselves; a selected group that is still whole stays selected as one. The tool options bar shows
SELECT BY FILL / STROKE / WIDTH (`VECTOR_WAND`), TOLERANCE, FILL = FG / BG and SCOPE. QA `vector-wand.sh`.

## Arrange (V10)

`TOOLS/VECTOR-ARRANGE` (`VECG_`, VECT > ARRANGE / ALIGN / CONVERT) on pure model parts in
`TOOLS/VECTOR-NODES`: `VEC_roots$` (the selected objects not in a selected group), `VEC_group_sel&` (where
the top one was), `VEC_ungroup_sel&` (the group's opacity goes into its children), `VEC_order_sel%`. Each
runs through `VECS_do`: every layer of the selection, one undo step. Align = to the selection's box, one
object alone to the canvas; distribute = equal gaps. Keys: the layers' own arrange keys (Ctrl+G,
Ctrl+Shift+G / U / D / [ / ], Ctrl+PgUp / PgDn) mean the objects while some are selected
(`VECG_key%`; `INPUT_BY_KEY` tells a key from the LAYER menu's row or a button, which stay the
layers'); the ALIGN commands too unless several layers are selected. OBJECTS TO SYMBOL LAYER: symbol
layers are pixels, so the objects' picture becomes the symbol and they leave the vector layer.
QA `vector-arrange.sh`.

## Gradient table (V11) and drawing (V22)

**One table** `VEC_G` / `VEC_GS` (TOOLS/VECTOR): shape, line, spread, matrix, stops with midpoints;
`VEC_stop_add% / _del% / _move%`, `VEC_grad_flip`, `VEC_grad_t#`, `VEC_spread#`. The TEXTMODE gradients
and the Fill tool's BANDS read their colours through it (`TGRX_table_load`); their `STOPS=` text is
`VEC_stops$` ("0:000000:300;1000:FFFFFF", third part = midpoint). `TGRX_table_take` / `_give` carry a whole
gradient between a vector object and the TEXTMODE gradient.

**Two ways to draw** (`VECX_picture&`): anti-aliased = QB64-PE's SVG loader, unless the model has
something it leaves out (spread, focus, conical, transparency, see-through paint over paint:
`VECR_needed%`); that, and every Pixel-Perfect layer, is drawn by `TOOLS/VECTOR-RASTER` (`VECR_`) with
`native/vector_geom.h` (`vg_`; its own test: `DEV/vector/unit.cpp`). Pixel-Perfect: fills take the pixels
whose centre they touch, a stroke up to 1 px is a line without corner pixels, a wider one is as many
pixels as it is wide. QA `vector-raster.sh`.

## Gradient tool (V12)
`TOOLS/VECTOR-GRAD` (`VGR_`, `TOOL_GRADIENT` 47, Alt+G, actions 3577-3591), on vector and TEXTMODE layers.
- The state is only "which object, which stop, what is dragged"; every press reads the gradient text
  into `VEC_G`, changes it and writes it back (`VGR_put`), so undo and other edits need no sync.
- A radial keeps its turn and its second radius in the matrix (`VGR_radial`); `VEC_grad_fold` leaves a
  turned one alone, or its handle would jump to the right.
- TEXTMODE: the drag lays with the TEXTMODE gradient's own ramp / curve / rule. The shape, repeat and
  stops are lent to `TGRXS` for the lay and taken back, so the settings do not change
  (USE FOR TEXTMODE is what copies them). The handles live while the cells are the ones last laid.
- Colours: with this tool in hand `VECS_tick` hands over to `VGR_tick`: a picked colour is the picked
  stop's, never the objects'. A press on a palette chip / swatch / FG / BG chip is carried
  (`VGR_carry%`); the FG / BG chips' picker then opens on the release.
- QA: `vector-gradient.sh`, `vector-gradient-textmode.sh`; dump lines `VGR` / `VGRH` / `VGRS` / `VGRM`.

## FILL AND STROKE panel (V13)

`GUI/FILL-STROKE` (`FSP_`). No dock panel of its own: the LAYER PROPERTIES panel (`GUI/LAYER-PROPS`)
is one form for the current layer, and on a vector layer that form is
`ASSETS/UI/fill-stroke.html` (title FILL AND STROKE; VECT > FILL AND STROKE, the right-click menu
and View > LAYER PROPERTIES switch it). Tabs FILL / STROKE / STYLE, OPACITY and RULE below.

- The values are the topmost selected object's (`FSP_look`, kept until `VECX_SRC` or the selection
  changes); **only the values changed** go to every selected object, other layers in the scope too.
- `FSP_form$` puts a pair of rows a gradient stop in place of `<!--#STOPS F-->`; `FSP_key$` has the
  number of stops, so another number makes the form again (the tab is kept).
- A stop's change makes the whole stop list the other selected gradients' too; their lines stay.
- `LPP_poll` -> `FSP_take%` / `FSP_button%` (applied live), `LPP_commit` -> `FSP_commit`: one undo
  step a gesture, one group over several layers. The form waits while the canvas is dragged on
  (`FSP_busy%`). No presets, keyframes or right-click menu on it.
- PAINT to a gradient: `VGR_over` lays the TEXTMODE gradient's colours over the object's box.
- CORNER is where the spec's "fillet, chamfer or inverted" is picked. QA `vector-fill-stroke.sh`.

## Copy / Paste Style (V14)

COPY STYLE 3592 / PASTE STYLE 3593 (`VECS_style_action`; VECT > STYLE, the right-click menu, and
Ctrl+Shift+C / V while objects are selected - else, and from the EDIT menu, Copy Merged / Paste
from OS as before: `VECX_cmd_filter%`). `VEC_style_copy$` = the whole style record as SVG style
text on the OS clipboard; gradients go along as `-draw-fill` / `-draw-stroke` plus `-draw-box`, the
box they lay in, and `VEC_style_fit` lays them over the object that gets them. `VEC_style_text$`
reads CSS, a rule, `style="..."`, SVG attributes or an SVG's first shape; only what the text names
changes. The document's default style is the same text (`VECT_finish` fits it to the new shape).
QA `vector-style.sh`, 5 unit checks.

## The Brush as a freehand path (V15)

`TOOLS/VECTOR-BRUSH` (`VECB_`): while the Brush tool is on and a vector layer is current the
pointer goes to `VECB_mouse` (INPUT/MOUSE, beside the arrows), not to the pixel brush. Points =
the frame's in-between samples (sub-pixel, as MyPaint gets them) through Pen Control's smoothing;
the object is on the layer from the press and drawn as its joined points; at the lift
`VEC_fit_path` (TOOLS/VECTOR-NODES, pure: Schneider's fit - thinned points, corners at turns of 60
degrees, one least-squares curve a run, split where it is worst) makes the curves.
`CFG.VECTOR_BRUSH_SMOOTH` 0-100 (SMOOTHING on the Tool Options bar, Settings > VECTOR, VECT >
BRUSH SMOOTHING... 3594) = how far they may leave the stroke, 0.6 - 9.6 px. Left button FG, right
BG, a click a dot, Shift+click a line from the last stroke's end, an end near the start closes the
path (BG fills it), Esc takes a stroke back, symmetry makes copies. No pressure widths.
QA `vector-brush.sh`, 7 unit checks.

## Converting and the raster transforms (V17: `TOOLS/VECTOR-CONVERT` `VECC_`)

VECT > CONVERT (and the right-click menu): RASTERIZE TO PIXEL LAYER = the code layers' (`CLAY_rasterize`).
RASTERIZE TO TEXTMODE LAYER (3596) = a new TEXTMODE layer above it, on the grid of the topmost TEXTMODE
layer or a new one over the canvas (the Text bar's KIND + font). Per cell: the pixels' palette colours,
how much of each quarter the main one covers -> `VEC_cell_fit%` (pure) picks the nearest of the gradient
ramp's glyphs (their measured ink) and the half blocks; the second colour is the BG, more empty than that
= a clear BG. Shape matching with options stays CONVERT TO > ANSI / ASCII / PETSCII (it takes vector layers).
FLIP / ROTATE 90 / SCALE 2X / the Transform overlay on objects: `VECX_cmd_filter%`, `VECA_about`,
`VECA_tf_*` (scale, rotate, shear = a matrix; distort, perspective = every node through the quad, long
segments divided first). WARP is the Warp tool's (V33). QA `vector-convert.sh`, `vector-arrow.sh`.

## SVG files, clipboard, source (V18: `TOOLS/VECTOR-SVG` `VSV_`)

- **Open** (`DRW_load` -> `VSV_open%`, so File > Open, the browser, recent files, the command line
  and an OPEN drop): a document the SVG's size, its shapes on a vector layer. What `VEC_read%`
  cannot use falls through to QB64-PE's own loader (a flat picture). Import Image and a drop as a
  layer: `VECX_svg_layer%` (made smaller to fit).
- **Export** (File > EXPORT SVG..., VECT > SVG, `--export x.svg`): the visible vector layers
  bottom to top (`VSV_text$`). One layer: its elements; more, or an opacity / blend mode: a `<g>`
  each (`mix-blend-mode`). KEEP DRAW DATA (Settings > VECTOR, `VECTOR_SVG_DRAW_DATA`,
  `--export-set DRAW=1`): `draw:` attributes and `<g draw:layer draw:blend> ... </g><!--layer-->`,
  which `VSV_open%` splits into layers again. Gradient / object ids of layer n > 1 get `Ln` in front.
- **COPY AS SVG**: plain, the `viewBox` tight round the selection. Ctrl+C is the DRAW flavour
  (canvas-sized, so PASTE IN PLACE works). `VEC_text_kind%` says what clipboard text is (1 `<svg`,
  2 loose elements); `VEC_read_piece%` lays a foreign `<svg>`'s viewBox out and makes it fit. On a
  layer that is no vector layer PASTE makes one (`VSV_paste_new%`).
- **EDIT SVG SOURCE**: `<data>/CODE-LAYERS/SVG/NAME-PID-ID.svg` in Settings > CODE's editor
  (`@S_LINE@` = the selected object's line). `VSV_tick` (from `CLAY_tick`, every 0.5 s): the file's
  stamp changed -> `VSV_apply%` (checked by `VEC_xml_err$` first; one undo step, the selection kept
  by id), the layer's text changed -> the file is written. The files go when DRAW ends.
- **Selection <-> source**: an editor outside DRAW cannot be lit up, so the SOURCE CODE panel
  (`GUI/CODE-VIEW`) lists a vector layer's SVG, a row an element: selected objects' rows are lit, a
  click selects (Shift adds), hovering outlines the object. Its EXACT button is SVG: ON / OFF there.

## PDF and EPS (V19: `TOOLS/VECTOR-PDF` `VPD_` pure, `VSV_print%` DRAW's side)

- File > EXPORT PDF... / EXPORT EPS..., `--export x.pdf|x.eps`: the whole document, bottom to top;
  vector layers as shapes, other layers as pictures (`--export-set VECTOR=1`: left out). 1 px = 1 pt.
- One writer: `VPD_begin`, per layer `VPD_layer_begin` / `VPD_model` or `VPD_image` /
  `VPD_layer_end op, blend`, `VPD_end$`. Path text and the shading / function dictionaries are the
  same bytes in both formats. `VPD_PLAIN` leaves PDF streams unpacked (the unit test reads them).
- PDF 1.4: everything sits in one form under `1 0 0 -1 0 H cm` (a pattern's matrix counts from its
  form's space, so it is just the gradient's own). Opacity = `/ca /CA`; what must fade as one
  (groups, layers, an object with fill + stroke) is a transparency group; gradient alphas and a
  transparency gradient = a luminosity soft mask. Repeat / reflect = the stops written out over the
  canvas (300 turns at most); conical = 180 triangles over the same function (shading type 4).
- EPS (PostScript 3) has no transparency: colours are mixed with white by their alpha, blend modes
  left out, a picture's pixels there from half covered on; the message says which of it happened.
- Previews for V34: the PDF page's `/Thumb` (its dictionary starts `/DRAWThumb true`), the EPS's
  `%%BeginDRAWPreview: W H` comment lines (base64 of zlib RGB), at most 128 px.

## Export QB64 Project (V20: `VSV_qb64_mode%`, `VSV_qb64_emit`, called by `OUTPUT/FILE-QB64`)

- A vector layer is a SUB (badge `(SUB)`). Anti-aliased: its plain SVG in `svg = svg + "..."` lines
  (`'` for the attributes' quotes), `_LOADIMAGE(svg, 32, "memory")`. Pixel-Perfect: `LINE` / `PSET`
  statements of DRAW's own raster - per object with a comment when nothing is see-through, else the
  layer as a whole.
- What QB64 cannot say goes out as a PNG (badge `(IMG)`): anti-aliased = what the loader draws
  wrong (`VECR_needed%`), Pixel-Perfect = any gradient. The answer is kept per layer text
  (`VSV_QB_SRC`), as the badge is worked out after every undo.
- A duplicated vector layer has a SUB of its own (a pixel layer's copy calls its source's).

## RIPscrip (V21: `TOOLS/VECTOR-RIP` `VRP_`, `native/rip_script.h`, `VSV_rip%`)

- Written against TeleGrafix's own 1.54 document. The interpreter keeps the picture as a terminal
  shows it and, beside it, SVG shapes. `.rip` opens / imports / drops as an `.svg` does
  (`VSV_file_svg$`), 640 x 350. Left out and named in the status line: mouse fields, buttons, icons,
  text blocks, XOR drawing. A flood fill, a pasted clipboard, text and what a viewport cut are
  traced along their pixels (`native/vector_trace.h`). The BGI stroke fonts cannot be shipped: that
  text is drawn with the 8 x 8 font, scaled.
- The document's palette table swaps EGA 7 and 20 (light gray and brown); DRAW uses the real order.
- Out: File > EXPORT RIPSCRIP... (3603), `--export x.rip` (`FIT=0`: never made smaller). Visible
  vector layers only. `B` / `R` boxes, `o` / `C` / `O` ellipses, `i` pac-man, `p` / `P` / `l` / `L`
  sides, `Z` curves; a dash = a 16 bit line pattern; a stroke is 1 or 3 wide.
- What a command cannot say - holes, a self-crossing outline filled whole, gradients, transparency,
  strokes over 4 - goes out as filled polygons of its Pixel-Perfect pixels (`rip_areas`): holes
  joined on, no outline (a line pattern of 0).
- Colours: 16 of the EGA's 64 (`VRP_palette`), the standard ones where they are used. **A RIPscrip
  pattern mixes a colour with colour 0 and nothing else**, so a gradient's bands are the nearest
  colours or shares of them over colour 0 - "two colours mixed" as the spec wished cannot be written.
  A full-size flat box at the bottom becomes colour 0, the whole screen's colour.
- VECT > RIPSCRIP PREVIEW (3604, this session): every vector layer is drawn by reading its own export
  (`VRP_preview&` in `VECX_picture&`).
- Preset: NEW IMAGE > SYSTEMS > RIPSCRIP. A terminal's pixels are 1.29 times as tall as wide; DRAW
  shows them square.

## Booleans (V23: `TOOLS/VECTOR-BOOL` `VBL_`, `native/vector_bool.h`)

- VECT > PATH (3605-3609; also on the right-click menu while two or more objects are selected):
  UNION, SUBTRACT, INTERSECT, EXCLUDE, DIVIDE, on the current layer's selection. The lowest object
  takes the result and keeps its style and name; the ones above are used up. DIVIDE leaves the
  lowest object's pieces, inside and outside of each upper shape, each an object, all selected.
- A group above counts as all it covers. A group at the bottom that is cut stays a group; UNION and
  EXCLUDE make it one object with its lowest object's style. An unfilled open line at the bottom is
  cut as a line. Strokes do not count: outlines do (CONVERT > OUTLINE STROKE first).
- The method (own work, nothing taken over): sides cut where they turn in x / y and where they meet,
  places nearer than .002 px made one, pieces on each other made one, the winding of both shapes left
  and right of every piece, the wanted pieces walked into outlines, neighbours of one curve joined
  again. `DEV/vector/bool-fuzz.cpp` compares random shapes with point sampling (10 000 clean).

## Merge cuts (V24, `TOOLS/VECTOR-CUT`, `VMC_`)

The marquee, ellipse, lasso and polygon selections on a vector layer.

- **MERGE** (the default drawing mode): the selection is a cut path. Selecting changes nothing; the first
  drag inside it (a marquee tool or the arrow), Ctrl+arrow, Delete, Cut or Copy cuts, as one undo step.
  Plain arrow keys with a marquee tool still move the selection's outline, as on pixel layers.
- The path is the outline as drawn: a real ellipse, the polygon's corners, a free lasso fitted to curves
  (`VMC_note_*`). ADD / SUBTRACT / INTERSECT join the paths with the boolean core. A selection changed
  another way (grown, inverted, feathered) is traced from its pixels (`vt_outline`).
- An object wholly inside is moved as it is (its kind, name and numbers stay); one crossing the path becomes
  two paths; a group parts into two groups; an object without a fill is cut as a line.
- **Cut edges**: STROKED (the piece's stroke runs along the cut) or BARE (`VECTOR_CUT_STROKED`; a fill and an
  open line, grouped). Dragging with the right button turns it round for that cut; a right click is the menu.
- **OBJECT** mode: the same tools pick whole objects; a picked object can be dragged with the marquee tool.
- **SELECTION SCOPE**: this layer / every vector layer / the pixel layers too (their pixels move on release).
- Dump: `VMC mode active curves path`. QA `vector-cut.sh`, `vector-cut-keys.sh`.

## Eraser, Outline Stroke (V25, `TOOLS/VECTOR-OUTLINE`, `VOL_`, `native/vector_offset.h`)

- `vo_stroke` makes the outline of a stroke: each side offset by curves within 0.02 px of the true offset (a
  bend tighter than half the width runs backwards: a piece of its own), corners, ends, dashes; all pieces go
  one way round and `vector_bool.h` makes them one shape. `DEV/vector/offset-fuzz.cpp` compares random strokes
  with the distance to the line / DRAW's own rasterizer (about 1 in 700 wild self-crossing curves has a small
  notch at a cusp). A closed line that runs back over itself with dashes may give nothing: the command says so.
- **OUTLINE STROKE** (VECT > PATH, right click, 3610): the stroke is an object filled with its paint, gradients
  too, no stroke; an object with a fill keeps it below, both in a group that has the opacity / transparency.
- **Eraser tool**: the Brush tool's stroke (`VECB.rubs`), its size and shape. The pixels go while it is drawn,
  the objects are cut at the lift, one undo step; what falls apart is separate objects. An object without a
  fill is cut as a line, its gap as wide as the eraser (caps counted); where the eraser takes only part of the
  line's width the line becomes a shape first. Cut edges follow CUT EDGES. A marquee selection limits it;
  SELECTION SCOPE or the bar's ALL LAYERS reaches every vector layer (pixel layers stay). Esc takes it back.
- QA `vector-eraser.sh`.

## Text to Outlines (V26, `TOOLS/VECTOR-TEXT`, `VTX_`, `native/font_outline.h`)

- **TEXT TO OUTLINES** (3611: VECT > CONVERT, the Layer menu, right click on the text layer, the palette): a
  text layer becomes a vector layer in its place (name, opacity, blend mode), one undo step. A group per line,
  named with its text; in it the backgrounds (neighbours of one color are one box), then per character its
  shadow, its outline, its glyph, then underline and strike bars. Blanks make nothing.
- Where a character goes is `TEXT_LAYER_render`'s own arithmetic: with `TL_TAP_ON` it notes each place in
  `TL_TAP` instead of drawing.
- TrueType / OpenType: the font's curves (vendored `stb_truetype.h`; quadratic ones become cubic), on the
  baseline `_UPRINTSTRING` uses. Checked against 112 fonts at two sizes: within hinting (about a pixel).
- Bitmap, built-in, TheDraw and color bitmap fonts, and a font the reader does not know: along the glyph's
  pixels (`vt_outline`); a color font is a path per color (`vt_split`), in a group.
- Made-up bold (a copy a pixel to the right) and italic (a shear) are in the shape. A transparent glyph is a
  hole in its background, shadow and outline.
- A TEXTMODE layer is refused: it has its own conversion. SVG `<text>` is not read. Live text = a text
  object, below.
- QA `vector-text.sh` (text and paths, pixel for pixel).

## Text objects (`TOOLS/VECTOR-WORDS`, `VTO_`)

- A `VEC_SMART` object: `nm2` = `text BIUSA|font|words` (UTF-8, a line break is `\n`), p1 / p2 its corner, p5 the
  size; its path is the letters' outlines, made by the same code as TEXT TO OUTLINES. So fill, stroke, gradients,
  warp, keys and export need nothing of their own, and where the font is missing the outlines stay.
- The Text tool's click on a vector layer opens the window (3636), a double-click opens the object's; the canvas
  shows it live, OK is one undo step. FILL AND STROKE has SIZE and EDIT TEXT.
- One style for the whole object. Not built: text along a path, a style per letter.
- QA `vector-text-object.sh`.

## Pixels to vectors, exactly (V27, `TOOLS/VECTOR-TRACE`, `VTR_`, `native/vector_trace.h`)

- **TRACE PIXELS EXACTLY** (3612: VECT > CONVERT, a layer's right click, the palette): what the layer shows, or
  what of it is selected, as a new vector layer right above it. Every area of one color (pixels that touch by a
  side) is a path along its pixels' edges, a group a color; drawn again it is the same pixels, see-through ones
  too, hard-edged or anti-aliased. Past 4000 areas a path a color instead; past 4096 colors it asks for fewer.
  Text, TEXTMODE, symbol and code layers work the same way; the source stays.
- **TEXTMODE TO RECTANGLES** (3613), the spec's fast block mode: a cell made of whole stripes (full and half
  blocks, line pieces, a blank on a background) is a rectangle a stripe, a run of the same one rectangle. Any
  other cell lies on a rectangle of its background; a word of it is a path a color. A group a row. It reads the
  drawn cells, so every font, PETSCII and 9 pixel cells come out exactly.
- An 80 x 25 page of random blocks: about 3000 objects, made in well under a second.
- QA `vector-trace.sh` (picture against paths, pixel for pixel), `DEV/vector/unit.cpp`.

### V28 Smooth trace, colour trace, TRACE BITMAP... (built 2026-12-23)

- `native/vector_smooth.h` (`vs_`): written from the text of Selinger's Potrace paper (never its code): outline
  loops (`vtrace::steps`, corner rule), the polygon with the fewest sides, its corners moved to where the sides'
  best lines meet, a curve or a corner each, curves in a row joined within a tolerance measured point by point.
  `vs_mask` (darker than a light %; `vs_light` = Otsu's threshold), `vs_colors` (OKLab median cut + settling;
  layered = each colour drawn over the union of the lighter ones, or cut-out). 640x400 in 16 colours: 0.24 s.
- The dialog `GUI/TRACE-BITMAP` (`TRB_`, action 3614; VECT > CONVERT, the layer's right click, palette): MODE
  OUTLINE / COLORS / PIXELS (V27's exact trace, `VTR_exact&`), SOURCE layer / all visible, SELECTION ONLY, the
  tracer's values, a before | after preview with a line to drag, shapes / nodes / colours, presets
  `<data>/TRACE-PRESETS` (five shipped). The preview is the model the layer gets. All visible: above every layer.
- FINE PREVIEW (on): the shapes enlarged up to 8 times, smooth, next to the source's pixels; off: the layer's pixels.
- A segmented button gives no UX event: read `UX_changed$` after the `UX_poll%` loop.
- Tests: `DEV/vector/unit.cpp`, `DEV/vector/smooth-fuzz.cpp` (6000 random pictures: nothing inside a shape or
  outside it changes), `vector-trace-bitmap.sh`.

### V29 Pixel art (built 2026-12-23)

- `native/vector_pixelart.h` (`vp_`), from Kopf and Lischinski's paper: the similarity graph with its three rules
  for crossing diagonals, simplified Voronoi cells (a corner of the grid is one node, or two a quarter pixel off),
  the visible edges as quadratic B-splines, T-joints, the wiggles taken out by moving nodes a little.
  Each edge is computed once for the shapes on both sides, so they tile the picture (the fuzz checks the areas' sum).
- Differs from the paper: flat shapes, no color blending inside one (vector objects); square corners are kept where
  both sides run straight for two pixels (KEEP SQUARE CORNERS), not by the paper's table of patterns.
- The mode PIXEL ART of TRACE BITMAP (`VTR_art&`): a group a color; above 4000 shapes a path a color.
- Tests: `DEV/vector/unit.cpp`, `DEV/vector/pixelart-fuzz.cpp`, `vector-trace-bitmap.sh`.

## Slices (V31, `TOOLS/SLICE`, `SLC_`)

- `TOOL_SLICE` 48, Alt+K, any layer; actions 3700-3709 (range to 3719), TOOLS > SLICES, File > EXPORT SLICES...
- Drag on empty canvas = a new one (Shift: square); a click picks (Shift adds), a drag moves the picked ones
  together, eight handles resize; double-click / RENAME... names it; arrows (Shift: `NUDGE_N`), Ctrl+A, Del, Esc;
  right-click = its menu. Edges are whole pixels, the grid's while it snaps (Alt: free), and stay on the canvas.
- FROM FRAMES (the sprite sheet's cells, `ANIM_cell_rect%`), FROM GRID, FROM SELECTION.
- Export: `<name>.png` (or its FORMAT, times its SCALE) of `LAYERS_flatten&`, a name used twice (case ignored) gets " (2)"; `--export-slices DIR`.
- Of the document: chunk `drSl` ("SL02" + a line each: x y w h format scale name; "SL01" had no format and scale), undo `HISTORY_KIND_SLICES` 26 (the list
  before + after). `VAL("20 30")` is 2030 in QB64: cut the word out first.
- The SLICES panel `GUI/SLICE-PROPS` `SLP_`, form `ASSETS/UI/slices.html`: the LAYER PROPERTIES panel's page while
  the Slice tool is on (`LPP_sync_slices`, `LPP.layerId` = `SLP_ID`); a gesture or a typed box is one undo step.
- QA `slice-tool.sh`, `slice-props.sh`; dump `SLICE tool count picked`, `SLICEB i x y w h sel name`, `SLICEF i format
  scale file`.

## Bins on objects, patterns, stroke align (`TOOLS/VECTOR-FILL` `VFL_`, `TOOLS/VECTOR-PAT` `VPT_`)

- A pattern is a paint kind (`VEC_P_PAT`): its text is "P a b c d e f|<PNG base64>", the matrix from tile pixels to the
  canvas. SVG `<pattern>` + `<image>`; PDF / EPS the outline as a clip over a picture of the tiles; RIP as pixels.
- The Fill tool's style is the Drawer's (`VFL_style%`: custom brush > gradient > pattern > solid), as on pixels - not
  `CFG.FILL_TEXTMODE_STYLE`. After a press `VFL.obj` has its handles up: a gradient's are `VGR_*` working under
  TOOL_FILL, a pattern's `VFL_handle`. `VFL_tick%` swaps the paint when `VFL_sig$` (the bin, its colours) changes.
- Stroke align: `VEC_O().al` (`VEC_AL_*`), `-draw-align` / `draw:align`; counts only while every run is closed
  (`VEC_align%`). Drawn with twice the width and one side kept; exports without it get the stroke as a shape (`VOL_flat`).
  Actions 3628-3630.
- QA `vector-fill-paint.sh`, `vector-stroke-align.sh`, `vector-unit`; dump `VFL`, `VFLH`, `VECP`, `VECAL`.

## Transparency (V32, the Gradient tool with `VGR.what` = 2, `TOOLS/FADE` `FAD_`)

- `TOOL_TRANSPARENCY` 49, Alt+T, vector and picture layers; actions 3615 tool, 3616 REMOVE, 3617 APPLY (picture
  layers), 3618 a stop's opacity. Shape, repeat, reverse, stops, midpoints, Esc and Del are the Gradient tool's.
- A new one runs solid to clear. A stop is drawn as light as it is solid; double-click / right-click asks its
  opacity, the wheel over it is 5% a notch. FG / BG are not its colours.
- Vector: the object's `tg` (`draw:alpha`); a selected group gets it as a whole (written and read on `<g>` too,
  moves with it, goes to the children on UNGROUP). An SVG for others gets a `<mask>`.
- Picture layer: the layer holds the faded pixels, `FAD` the picture without the fade + the gradient, so nothing
  else in DRAW has to know. `FAD_sync` (an undo step came or went, another layer): painted pixels go into that
  picture (they fade from the next change on), a moved layer takes the gradient along, more than 60% other
  pixels (flip, scale, fill) = the handles go. The whole layer fades, a selection is not looked at.
- Chunk `drFd`, undo `HISTORY_KIND_FADE` 27 (`FAD_state$`: gradient + both pictures, deflated).
- Found on the way: the Alt of a tool's shortcut let go of a nudged float as a clone, so soft pixels were laid
  twice (`MOVE_apply_transform`: no clone where nothing moved).
- QA `transparency-tool.sh`, unit "fade:" in `DEV/vector/unit.cpp`; dump `VGR 2 ...`, `FADE has`.

### The Warp tool (V33)

`TOOL_WARP` 29, Alt+W, actions 3720-3728, `TOOLS/WARP` (`WRP_`) on `native/warp.h` (`wp_`, checked by
`DEV/vector/unit.cpp`). Modes in the options bar: PUSH, TWIRL, PINCH, BLOAT, RESTORE, MESH.

- **Pixels.** The layer's picture is kept as it was and each pixel has a place in it where it comes
  from; a dab bends that map (the map itself is sampled smoothly), so ten strokes sample the picture
  once. The kept picture lives as long as nothing else happens to the layer (`WRP_sig$`: undo step,
  layer, selection, frame); RESTORE shrinks the map back to nothing. HARD PIXELS (default) takes the
  nearest pixel, so a palette stays a palette; off, premultiplied bilinear. A selection (soft ones by
  their cover) and the current animation frame hold the warp in. An opacity-locked layer is refused.
- **Vectors.** The same dabs forward on nodes and handles; segments under the brush are split until
  shorter than 0.6 of its radius (lines get handles on the line first, and lose them again where they
  stayed straight). The selected objects, else all. No RESTORE: undo does that.
- **Mesh.** N x N cells (GRID, 1-8) over the selection, else over what is painted / the objects' box; a
  Catmull-Rom surface through the points, so a flat mesh is the identity. Every drag bends the picture
  / the nodes from before the mesh, not the last result. After an undo or redo the mesh is found again
  by what the layer looks like (`WRP_ST` / `WRP_SH`, 64 steps). RESET MESH is a step of its own.
- Shift: twirl the other way, pinch <-> bloat, a mesh point along one axis. `[` `]` size the brush.
- cfg `WARP_*`; dump `WARP` / `WARPP`; QA `warp-tool.sh`.

### The toolbox and the Inkscape keymap (V30)

- An eighth row (`TB_ROWS` 8, `TB_TOTAL` 32): DIRECT SELECT, SLICE, TRANSPARENCY, WARP - `TB_DIRECT` ..
  `TB_WARP` 30-33, workspace names `direct-select` (`white-arrow`), `slice`, `transparency`, `warp`. A set
  of four, so 4, 2 and 1 columns stay even. A click runs the tool's own command
  (`TOOLBAR_activate_tool%`). Icons for both themes: drawn by Rick (11 x 11).
- What a user already chose stays: a workspace, or BUTTONS_UNIVERSAL, that names its buttons gets the
  four from Customize Toolbars. The shipped `default-2` workspace has them.
- `ASSETS/PRESETS/inkscape.bindings`: Inkscape's own default keymap as far as DRAW has the command (47
  rows), in Customize Controls > LOAD PRESET. The Illustrator preset got G gradient and Shift+K slice.
- QA `toolbox-vector-tools.sh`, `QA/keymap-presets.sh`; the harness reads `TB_ROWS` from this checkout.

## Thumbnails (V34, done)

`OUTPUT/THUMBS` (`THM_`) is the one place that says how a file becomes a small picture. The Image
Browser and the file dialogs reach it through FILE_DIALOG's host hooks (`FD_HOST_*` in
`GUI/BROWSER.BM`), the desktop through `DRAW --thumbnail IN OUT.png --size N` (16-1024, default 256).

| File | Its thumbnail |
|---|---|
| .svg | the vector reader + `VECR_picture&`; a small one drawn bigger; over 400 KB QB64-PE's own SVG loader. The open layer's model is put aside for it (`THM_O`, `THM_ND`) |
| .rip | the interpreter's 640 x 350 screen |
| .pdf .eps .ps .ai | DRAW's own: the small picture inside. Others: `pdftoppm` (PDF) or Ghostscript when installed, beside DRAW's frames (`FD_LATER`, 20 s at most, one at a time, `-dSAFER`); else the file's icon |
| text art, PETSCII | its first screen (80 x 25, wider ones in proportion); the preview pane keeps 100 rows |
| .lbm .iff .ilbm .bbm | `LBM_load%` with `LBM_ONLY` |
| QuickBASIC, .draw, PNG ..., PSD, Aseprite | as before |

- **Cache:** `<cache>/thumbs/<md5 of path, time + size of the file, thumbnail size>.png`, in the
  OS's cache folder (the doc said config folder). Only what took over 6 ms is kept; past 4000
  files the oldest quarter goes.
- **Budget:** `FD_THUMB_tick` loads thumbnails for 12 ms a frame, one at least.
- **No window:** `CLI_is_thumb_run%` - no display needed, no instance slot, no config written,
  scratch files with the process id, so a thumbnailer may run several. Exit codes: 0, 1 (it cannot be
  made; the console says why), 2 (arguments). A run takes about 2 s on Rick's machine, over half of
  it QB64-PE / GLFW looking through `/dev/input` before DRAW's first line.
- The Browser's ALL SUPPORTED lists every format File > Open does; PDF / EPS show under ALL FILES.
- Left out: .obj / .glb / Constructor models (they need the 3D spec's renderer).
- QA `file-thumbnails.sh`.

## Animation (V35, `TOOLS/VECTOR-ANIM`, `VANM_`)

The canvas is the sheet, so a vector layer needs no frames of its own:

- **Cels.** An object belongs to the frame its middle is in. Moved in the lightbox partly out of its frame it stays there (`VEC_OBJ.fr`, `draw:frame` in the SVG; `VANM_sync`); moved on the open sheet it belongs to the cell it lands in. A frame shows only its own objects, cut at the cell's edge.
- **Frame operations** (`VANM_frame_op`, called beside `CLIP_remap_all`) move, copy and delete the objects of a frame; `VANM_resize` follows RESIZE FRAMES; COPY / PASTE FRAMES carry the objects (`VANM_CLIP`, this window only - the OS clipboard has the pixel layers' picture); a drawing dragged on the X-sheet moves its objects (Ctrl copies). Undo: the layers' texts and lanes are at the very end of `ANIM_OPS_snapshot$` ("VEC1" ... length, "VEX1").
- **Keys.** VECT > ANIMATE > KEY POSITION / SCALE / ROTATION / OPACITY / ALL, or + LANE on the X-sheet. The lanes are the code layers' own (`CLAY_LN_*`, named `id:X`), so the X-sheet edits them and undo and the .draw keep them. An object with keys is on **every** frame, moved about its own middle from where it is drawn; its strokes grow with SCALE. Dragged with the Move tool where a frame shows it, it gets a key there. No shape morphing (as the spec says).
- **KEYS TO CELS** makes an object of its own in every frame; COPY TO NEXT FRAME copies the selection there.
- **Pictures.** `VECX_picture&` goes through `VANM_picture&`: objects inside their cells in one go, the other frames one by one from the vectors with the document's anti-aliasing. The layer's pixels are the finished sheet, so playback, GIF / APNG / sheet export, onion skin and AnimBrush pickup need nothing special.

At most 64 lanes a layer. Pasting frames in another DRAW window brings the pixel layers only.

## Left out on purpose

- Live effects on a vector layer: depend on the shader layers spec, not built yet.
- OBJ / GLB / Constructor thumbnails: need the software 3D backend of another spec.
- Filters, masks, text on path, markers, mesh gradients (the spec's own "out of scope").
- Potrace's code is never read or ported (GPL): the trace is written from the paper.

## Smart Shapes (V16: `TOOLS/VECTOR-SHAPES` `VSH_` pure, `TOOLS/VECTOR-SMART` `VSM_` DRAW's side)

Every `SS_*_commit` asks `VSM_take%(tool)` first; on a vector layer it makes an object that keeps its
numbers (`draw:smart` + `draw:p` in the SVG): polygon, pie / donut, tab, pill, pac-man, bevel, arrow,
wire dice; the rounded rectangle is a plain rect with a radius. The solid dice and the 3D text are a
**group of faces** with the numbers on the group (nm2 `solid` / `text3d <flags>|font|text`); the faces
are made again when a number changes (`VSM_faces%`: new ones after the old, then the old go).
Direct Select + arrow keys = the keys of the pixel tools (Up / Down SIDES, Left / Right POINTS ...;
Shift = 5 steps; one undo step each), Ctrl+arrows still move. VECT > SHAPE NUMBERS... (3595) types
them. A face given one new colour with the others = the new base of the shades; faces moved by hand
(`VSM_whole%` compares them with a fresh bake) are never overwritten - the keys say so instead.
Dump lines `VSM id kind faces numbers`; QA `vector-smart.sh`, `vector-unit.bas` "smart shapes".

## Rick's spec (text copy, 2026-12-22)


DRAW vector layers spec
 · 

### Goals and scope

Add a vector layer type that stores editable SVG objects, rasterizes through the code layer cache, and converts freely to and from pixel and text mode layers. The bar is Inkscape's core fundamentals, not its full feature set.
In scope:
- Paths with editable nodes and handles; node types (cusp, smooth, symmetric, auto)
- Shapes that stay parametric: rect with corner radius, ellipse, polygon/star, DRAW's Smart Shapes
- Fill and stroke: flat color, linear and radial gradients, stroke width, caps, joins, miter limit, dashes
- Corner types per node: sharp, rounded (fillet), chamfer, inverted
- Groups, z-order, align and distribute, snapping
- Interchange: vector to pixel, vector to text mode, pixel to vector by tracing
Out of scope for v1: filters, masks, text on path, markers, mesh gradients, live path effects beyond corners.
DRAW layer types after this: group, pixel, text, text mode, code, vector.

### Architecture

The vector layer is a code layer whose source is an in-memory object list instead of a QB64 file. Everything after "produce an image" is inherited: cache, dirty flag, refresh, rasterize-to-pixel.
- Object model (QB64 TYPEs, below) is the source of truth while editing.
- Serialize to an SVG string on change.
- Rasterize with _LOADIMAGE(svg$, 32, "memory") into the layer cache image.
- Composite like any other layer: opacity, blend mode, groups, clipping.
- Overlay for interaction: during a drag, draw only the edited object's outline, nodes and handles with DRAW's own line routines; re-rasterize on release, or throttled during drag.
Edge mode. Pixel-Perfect vs AA is set at two levels: a global default in a new Vector tab in Settings, and a per-document override from View > Anti-alias or the toolbox AA button. There is no per-layer setting. QB64's SVG loader renders anti-aliased, so Pixel-Perfect needs its own path: flatten curves to polylines and scanline-fill with no coverage blending, or threshold the AA alpha at 50%. Own rasterizer is the better result for pixel art and is worth it.
Storage. Each vector layer saves its SVG text inside the .draw file's drAw chunk. DRAW-only data (Smart Shape params, corner types, node types) rides in a draw: namespace so plain-SVG export just drops it.
SVG subset. As far as I know QB64 PE's SVG loading is backed by nanosvg, which handles paths, basic shapes, flat fills, linear and radial gradients, stroke joins, caps and dashes, and fill-rule, but not text, patterns, masks or filters. Treat that as the render subset; anything outside it gets baked before rendering. Worth confirming against the QB64 PE source before committing.

### Object model

Every object is a path internally; shapes keep their parameters alongside so they stay editable until the user converts them.
- Node types follow Inkscape: cusp handles move freely, smooth keeps handles colinear, symmetric keeps them colinear and equal length, auto recomputes handles from neighbors.
- Corners are stored per node and baked at serialize time: fillet replaces the vertex with an arc approximated by a cubic (k = 0.5523 × r for 90°, generalize by angle), chamfer with a straight cut, inverted with a concave arc. The node keeps its sharp position for editing.
- Stroke: caps butt/round/square, joins miter/round/bevel, miter limit, dash array + offset.
- Gradients: one shared gradient table (stops, spread pad/repeat/reflect, units, transform) used by vector fills and the text mode gradient spec, so a gradient defined once works on every layer type.
- Groups nest; transforms compose parent to child.

### Tools on a vector layer

Existing tools create objects instead of pixels; editing uses the existing Move tool as the black arrow, made vector-aware, plus one new tool, the white arrow (Direct Select). Based on the tool list in the DRAW README.
| Tool | On a vector layer | Phase | 
| Move, black arrow (existing tool, made vector-aware) | Click selects a whole object or group; rubber-band from anywhere, even off-canvas; reuses the Transform overlay for scale, rotate, shear | 1 | 
| Direct Select, white arrow (new, A) | Selects nodes and segments, even inside groups; edits anchors, handles, node types, corners; Ctrl+click a segment to add a node | 2 | 
| Bezier (Q) | Creates a path; existing click = corner, drag = smooth maps straight to cusp and smooth nodes | 1 | 
| Line, Polygon | Open or closed path; angle snap and pixel-art angles carry over | 1 | 
| Rectangle | Rect object with rx/ry; row and column dividers become a compound path | 1 | 
| Ellipse | Ellipse object; spokes and rings become a compound path | 1 | 
| Smart Shapes | Parametric object, arrow-key tweaks still work after creation via the Direct Select tool | 4 | 
| Brush | Freehand path, simplified by curve fitting (Schneider's algorithm) with a smoothing slider | 3 | 
| Fill | Sets the clicked object's fill to BG; Shift+click sets its stroke to FG | 1 | 
| Picker (Alt) | Picks fill and stroke from an object; Shift picks stroke only | 1 | 
| Gradient (new) | On-canvas linear and radial handles; shared with the text mode gradient tool | 3 | 
| Eraser | Boolean difference with the stroke shape | 5 | 
| Text | Stays a text layer; Vect > Text to Outlines turns it into editable glyph paths | 5 | 
| Marquee, Ellipse marquee, Lasso, Polygon lasso, Magic Wand | Marquees and lassos cut objects apart in Merge mode, or select whole objects in Object mode; Magic Wand selects objects with the same fill, stroke color or stroke width (see Selection and Merge drawing) | 2 (Wand), 5 (cuts) | Grid snap (all four grid modes) and smart guides snap nodes, handles and bounding boxes. The Customize Controls keymap presets gain an Inkscape preset. Spray stays raster-only.
Raster commands work on vector layers too. Every transform DRAW has for pixel layers also works on a vector layer or selected objects, and stays lossless.
- Scale, rotate, flip, skew and free transform become a transform on the objects, so nodes stay exact and nothing gets resampled.
- Distort, perspective and warp move every node and handle through the same mapping. Long segments are subdivided first, so curves bend correctly instead of only their endpoints moving.
- Pixel-specific steps, such as pixel-art rotation and scaling algorithms, apply when the layer is rasterized, not to the vector data.
- Filters and effects run as live effects on the layer's rendered cache (see the shader layers and live effects spec), so the vectors underneath stay editable.

### Editing UI

Three surfaces cover editing: the Direct Select tool (white arrow) on canvas, on-canvas gradient handles, and a dockable Fill and Stroke panel.
Direct Select (white arrow)
- Anchors as squares (cusp), circles (smooth), diamonds (symmetric); handles as dots on lines. H keeps its current meaning of toggling handle display.
- Shift+C cusp, Shift+S smooth, Shift+Y symmetric, Shift+A auto (Inkscape's bindings).
- Insert node on segment, delete node (keeps shape by refitting neighbors), break path at node, join two endpoints, segment to line / segment to curve.
- Corner widget: with a node selected, a small arc handle drags out the corner radius; a toolbar dropdown picks fillet, chamfer or inverted.
Gradient handles and fill transform
- Fill transform: a gradient lives in its object's own space (SVG gradientTransform), so moving, scaling or rotating the object carries the gradient with it, and editing the gradient never touches the shape. Gradients stay live and editable until the layer is rasterized.
- Linear: square start, circle end. Drag either end to move, rotate or lengthen the ramp; drag the line to move it whole.
- Radial: center, a radius handle, a second radius handle for an elliptical or rotated gradient, and an optional focus handle.
- Stops sit on the line as small diamonds. Double-click the line to add a stop with the color already at that point; drag a stop along the line to move it; drag it off the line or press Delete to remove it.
- Stop colors: drag a color from the palette, swatches or the FG/BG chips onto a stop to set it; drop a color on the line between stops to add a stop in that color. Click a stop to set it from FG; Alt+click picks its color into FG.
- Midpoints: a small handle between each pair of neighboring stops sets where the blend reaches 50%, compressing the ramp toward one stop and stretching it toward the other. SVG has no midpoints, so SVG, PDF and EPS export add extra stops that follow the curve; DRAW keeps the real midpoint in its draw: namespace.
- The Fill and Stroke panel's stop list shows the same stops and midpoints as numbers.
- The same handles drive text mode gradients, so one gradient tool learns once.
- Mesh gradients are out of scope for now.
Color bar on vector layers. No new chip: foreground is the stroke color and background is the fill color. New objects draw with FG stroke and BG fill, unless a default style is set from the Vect menu.
- The chips are labeled Stroke and Fill while a vector layer is current, and FG and BG otherwise.
- The existing FG/BG swap key swaps stroke and fill.
- Each chip gets a None state, shown with a red slash, so a shape can have no stroke or no fill.
- With objects selected, picking a color sets their stroke (FG) or fill (BG) directly.
Fill and Stroke panel (docks left or right like the edit bar)
- Fill tab: none, flat, linear, radial; stop list editor; spread mode.
- Stroke paint tab: same as fill.
- Stroke style tab: width, cap, join, miter limit, dash presets plus custom dash array.
- Opacity and fill-rule at the bottom.
Object commands: z-order, group/ungroup, align and distribute (reusing smart guides math), duplicate, convert shape to path, object to symbol (DRAW's symbol layers).
Copy and Paste Style. Right-click an object, or use the Vect menu, to copy its whole style and paste it onto other objects.
- Copy Style (Ctrl+Shift+C) takes everything visual on the object: fill paint (none, flat, linear or radial, with stops and spread), stroke paint, stroke width, cap, join, miter limit, dash array, opacity and fill-rule. Geometry stays behind: no position, size, nodes or corner radius.
- Paste Style (Ctrl+Shift+V) applies it to every selected object at once, so it pairs with the Magic Wand and the selection scope: wand-select every red shape, paste, done.
- The style also goes to the system clipboard as SVG style text, so it can be pasted into the SVG source view, and Paste Style accepts SVG style text copied from elsewhere.
- Any property added to objects later joins Copy Style automatically, because it copies the object's whole style record.
Vect menu. A new top-level menu, named Vect to save room in the menu bar. It is grayed out unless the current layer is a vector layer. Every item is also in the command palette, and the object right-click menu repeats the Style and Path groups.
| Group | Items | 
| Style | Copy Style, Paste Style, Set Default Style from Selection, Save Default Style as Global, Reset Default Style | 
| Select | Drawing mode (Merge / Object), Selection scope (This layer / All vector layers / Vector + pixel), Select Same (fill, stroke color, stroke width), Select All, Inverse | 
| Path | Union, Subtract, Intersect, Exclude, Divide; Convert to Path, Outline Stroke | 
| Object | Group, Ungroup, Arrange (z-order), Align and Distribute, Object to Symbol | 
| Convert | Rasterize to Pixel Layer, Rasterize to Text Mode, Trace Bitmap, Text to Outlines, Copy as SVG, Edit SVG Source | Default style for new objects. Set Default Style from Selection takes the selected object's whole style (the same record Copy Style copies) and uses it for every new object drawn in this document. Save Default Style as Global writes it to the Settings Vector tab, which new documents inherit. This mirrors anti-aliasing: a global default with a per-document override. Reset Default Style drops the document back to the global one.
Outline Stroke. Turns a stroke into its own filled object, so it can be cut, merged and given a gradient like any shape.
- The path is offset by half the stroke width on each side, with the stroke's caps, joins and miter limit; dashes become separate pieces.
- The new object's fill is the old stroke paint, gradients included, and it has no stroke. If the original had a fill, that stays as its own object underneath, and the two are grouped.
- Offsetting uses curve approximation, then the Bezier booleans clean up self-overlaps, so the result has a few editable nodes.
Text to Outlines. Turns a text layer, or text on a vector layer, into paths: one compound path per glyph, grouped per line, on a new vector layer.
- TrueType and OpenType fonts use their real glyph outlines; quadratic curves become cubic ones.
- Bitmap fonts (DRAW fonts, .fon, .f8, .f16, color bitmap fonts) go through the pixel-exact tracer, so each glyph becomes crisp pixel-edged shapes. Color bitmap glyphs become one path per color.
- The text is no longer editable as text afterward; undo brings it back.

### Selection and Merge drawing

On a vector layer, the raster selection tools a pixel artist already knows cut shapes apart, Flash-style, and two arrows handle precise work. The aim is vector drawing for pixel artists: draw fast and rough, then take it apart and reassemble it like a tangram.
Drawing mode. A toolbar toggle with two modes. The global default lives in the Settings Vector tab, and ships as Merge.
- Merge (default): like Flash's merge drawing. Drag a marquee over the top-right quarter of a circle, then drag inside the selection: that quarter comes away as its own shape and follows the cursor. No new shape, no stacking, no Boolean menu.
- Object: shapes stay whole. Selection tools select every object they touch or enclose, and booleans run from Object commands.
How a cut works. The selection outline becomes a cut path: rectangle, ellipse, freehand lasso polygon or polygon lasso. For each object in scope that the cut path overlaps:
- The inside piece is the intersection of the object and the cut path; the outside piece is the object minus the cut path.
- Both use the exact Bezier booleans from the Hard geometry phase, so each piece keeps a few editable nodes and can be transformed afterwards.
- Both pieces keep the original fill and stroke style. The new cut edge follows the Cut edges option in the Settings Vector tab: Stroked (default) runs the stroke along the cut, Unstroked leaves it bare so the pieces fit back together. Right-drag flips the option for that one drag, so no modifier key is used: Ctrl, Shift and Alt keep their usual jobs. A right-click that moves less than 3 pixels still opens the context menu. The Magic Wand selects whole objects, so it never makes a cut edge.
- Nothing is cut when you select. The cut happens on the first drag, nudge, Delete, Cut or Copy, as one undo step, so selecting and changing your mind costs nothing.
Magic Wand on vectors selects whole objects by attribute, with no cut. Toolbar toggles pick what must match, combinable: fill color, stroke color, stroke width. Two shortcuts match against the current colors instead of a clicked object: "fill = FG" and "fill = BG". Color tolerance defaults to 0.
Selection scope. A toolbar dropdown shared by both arrows and all the selection tools:
- This layer (default): only objects on the current vector layer.
- All vector layers: every visible, unlocked vector layer in the document.
- Vector + pixel: vector objects are cut or selected as above, and pixel layers get the same selection shape as an ordinary raster selection, so one drag moves both.
When the current layer is a vector layer, a drag that starts off the canvas, on the pasteboard, always starts a rubber-band selection and never grabs an object.
Black and white arrows
| Action | Black arrow: Move tool (existing) | White arrow: Direct Select (A) | 
| Click | Selects the whole object, or the top-level group it belongs to | Selects the node or segment under the cursor | 
| Drag on empty space | Rubber-bands whole objects | Rubber-bands nodes, across objects | 
| Groups | Double-click a group to enter it; Esc leaves | Reaches inside groups without entering them | 
| Shift | Adds to or removes from the selection | Adds to or removes from the selection | 
| Alt+click | Cycles through objects stacked under the cursor | Selects the whole object inside its group | 
| Hold Ctrl | Switches to the white arrow while held | Switches to the black arrow while held | No separate black arrow. The Move tool already is the black arrow. On a vector layer, a click grabs the object under the cursor instead of the whole layer; same tool, same hotkey.
Toolbox: four new buttons
The toolbox is symmetrical, four columns by default, snapping down to two and one, so new tools come as a set of four.
| Tool | Layers | What it does | 
| White arrow (Direct Select) | Vector | Select and drag nodes and handles. Alt converts anchors: click a smooth node to make a corner, drag from a corner to pull handles out, drag one handle alone to break the pair. Replaces Illustrator’s Anchor Point tool. | 
| Slice | All | One tool, no separate Slice Select: drag on empty canvas to make a slice, click an existing slice to select, move or resize it, like the marquee. Slices can be generated from the existing sprite sheet grid. Exports each slice as its own image. | 
| Transparency | Pixel and vector | Xara-style: drag across to lay a transparency gradient (linear, radial, conical) with on-canvas handles. Shares the handle system and engine with the gradient tool; it drives alpha instead of color. On pixel layers it writes a mask so the handles stay live; on vector layers it is an object property. | 
| Warp | Pixel and vector | Kai’s Power Goo style, two modes: Liquify brush (push, twirl, pinch, bloat) and Mesh warp (drag grid control points). On pixel layers a nearest-neighbor option snaps results back to the palette to keep hard pixels; on vector layers it moves nodes, so curves stay crisp. | V and A follow Illustrator; if either clashes with DRAW's current keymap, the Customize Controls presets decide.

### Interchange

Every layer type converts to every other through two hubs: the rasterized image and the object model.
| From → To | How | 
| Vector → Pixel | Rasterize the cache image into a new pixel layer (code layers already do this) | 
| Vector → Text mode | Rasterize at cell resolution, then per cell: coverage picks the ramp step, colors pick fg/bg, using the text mode gradient spec's step table | 
| Pixel → Vector | Trace (next section) | 
| Text mode → Vector | Rasterize the cells with the active font, then trace; or a fast "block" mode that emits one rect per run of same-colored full and half blocks | 
| SVG file → Vector | Import: parse into VObjects. nanosvg's parser already outputs cubic paths with paints, so a native helper in native/ can feed it; shapes arrive as paths | 
| Vector → SVG file | Export plain SVG, draw: attributes optional | 
| Vector → QB64 source | QB64 export already classifies vector vs image layers; emit the SVG string plus _LOADIMAGE, or flattened LINE/PAINT calls for Pixel-Perfect | Clipping groups make this sing: a vector shape below, a code layer or gradient clipped above it.
Export formats
All three vector exports are direct writers from the object model, no external dependencies; each maps paths, fills and strokes almost 1:1.
| Format | Paths | Gradients | Notes | 
| SVG | d attribute | linearGradient, radialGradient | Plain by default; "Keep DRAW data" option writes the draw: namespace | 
| PDF | m l c h, f / S / B, re | Shading dictionaries: axial (type 2), radial (type 3), stops via stitching functions | Opacity via ExtGState; one page sized to canvas; raster layers embedded as images if exporting the whole document | 
| EPS | moveto lineto curveto closepath fill stroke | shfill (PostScript Level 3) | setlinewidth setlinecap setlinejoin setmiterlimit setdash; %%BoundingBox from canvas | If Ghostscript is installed, offer it only as an optional converter (EPS to PDF/PNG preview), never a requirement.
SVG on the clipboard and as source
The vector layer's SVG is a first-class, editable text form of what's on screen.
- Copy as SVG (right-click an object, or Ctrl+Shift+C on a vector selection): serialize the selected objects with styles inline and transforms baked into a standalone <svg> snippet; put it on the clipboard as text via _CLIPBOARD$.
- Paste SVG: if clipboard text starts with <svg, <path, <g, <rect and similar, parse it into objects on the active vector layer (or a new one).
- Edit SVG source: the same source-editor flow code layers use. Opens the layer's SVG text; on save, re-parse and re-render. Selecting an object highlights its element in the source, and vice versa.
- Parser: this needs DRAW's own SVG parser (elements, attributes, inline style, path d grammar, transforms), not nanosvg, so rects, ellipses and groups keep their identity. nanosvg stays the fallback importer for files that use features the own parser skips.

### Tracing

The feature is called bitmap tracing (Inkscape's Trace Bitmap). Build it in three modes, from simplest to hardest.
1. Pixel-exact outline. For pixel art: walk each same-color region's boundary along pixel edges, emit a polygon, merge colinear runs. Lossless, round-trips perfectly back to pixels, and is the most useful mode for DRAW users. A day or two of work.
2. Smooth trace (Potrace-style). For drawn or scanned art. The pipeline, from Peter Selinger's 2003 paper on Potrace:
- Decompose the bitmap into boundary paths (with a turn policy for ambiguous corners)
- Find the optimal polygon fitting each path
- Detect corners with an alphamax threshold (0 = all corners, 1.33 = all smooth)
- Fit cubic Beziers between corners; optionally merge curves within a tolerance
Expose: threshold, turd size (speckle filter), alphamax, curve tolerance.
3. Color trace. Quantize to N colors (DRAW's palette remap already does this), trace each color as a mask, stack results as objects. Two stacking options: layered (each color drawn over the union of lighter ones, no gaps) or cut-out (exact, may show hairline seams).
Pixel-art smoothing (stretch goal): Kopf and Lischinski's "Depixelizing Pixel Art" (2011) gives the smooth, cartoon-like upscale Inkscape ships as Trace Pixel Art. Heavier, but a showpiece.
License note. Potrace's code is GPL and DRAW is MIT. Implement from the paper, not by porting Potrace source, to keep DRAW MIT.
UI: Effects-style dialog with split live preview (reuse the effects dialog shell), source = layer, selection or merged, output = new vector layer.

### RIPscrip

RIPscrip was vector graphics for BBSes, so a vector layer maps onto it naturally; DRAW can export it, import it, and preview it. Command letters below are from memory of the RIPscrip 1.54 spec; verify each against the spec before coding.
Format basics. Text lines starting !|, commands separated by |, numbers as base-36 "MegaNums" (0-9, A-Z), two digits per coordinate. Screen is 640×350 EGA with 16 active colors picked from the 64-color EGA palette. Long lines continue with a trailing backslash.
Object mapping on export
| DRAW object | RIPscrip | Notes | 
| Rect, stroke | R rectangle | Filled: B bar, then R for the stroke | 
| Ellipse | O oval / o filled oval | Circles can use C | 
| Cubic segment | Z bezier | Segment count controls smoothness | 
| Closed path, filled | p filled polygon | Flatten curves to a polyline first | 
| Open path | l polyline |  | 
| Pie, arc Smart Shapes | I pie slice, A arc, V oval arc | Keeps Smart Shapes parametric in the output | 
| Text (later) | Y font style, @ text at XY |  | 
| Palette | Q set all 16 from the 64 | Emit once at the top | Constraints.
- Stroke width is 1 or 3 only. Map width under 2 to 1, otherwise 3; wider strokes get outlined and emitted as filled polygons.
- Colors quantize to the 16 active entries. Add a "RIPscrip" system constraint preset (640×350, EGA 64, 16 active, non-square pixels) so you draw inside the limits from the start.
- No gradients in RIPscrip. Render them as bands, each filled with an 8×8 user fill pattern (s) mixing two colors. That is the text mode gradient step table again, with a pattern ramp instead of a character ramp.
- Avoid flood fill (F) on export since results depend on draw order; filled polygons are deterministic.
Import and preview. A small RIPscrip interpreter (parse commands into VObjects) gives import, a live preview of the export, and makes DRAW a RIPscrip editor. Mouse regions and buttons are out of scope for v1.

### Thumbnails for every format

The Image Browser should thumbnail anything DRAW can open, using one decoder registry that also feeds desktop thumbnails.
| Format | Thumbnail source | 
| .draw | Already a PNG; use it directly | 
| ANS, ASC, NFO, DIZ, BIN, XB, TND, PETSCII | Render with DRAW's existing importers and fonts, first screen only (80×25 or the SAUCE size) | 
| SVG | Own parser or _LOADIMAGE from the SVG string | 
| RIP | The RIPscrip interpreter, 640×350 then scaled | 
| PDF, EPS written by DRAW | Embed a small PNG preview when exporting (PDF /Thumb on the page, EPS as a preview comment DRAW reads back) | 
| PDF, EPS from elsewhere | Ghostscript or pdftoppm if installed; otherwise a format icon | 
| OBJ, GLB, Constructor models | Software 3D backend, fixed three-quarter view, toon bands on | - Cache keyed by path + size + modified time in the config directory; generate in the background with a per-frame budget, like the palette chips in the palette dropdown.
- Headless CLI: DRAW --thumbnail <in> <out.png> --size 256 renders one thumbnail with no window. That makes DRAW the thumbnailer for everything else.
- Desktop: point pixelart-thumbcache at that CLI to fill ~/.cache/thumbnails/ so Dolphin previews ANSI, RIP, SVG and 3D files. Longer term, these decoders belong in Kaleidotron's plugin registry, so DRAW, Kaleidotron and the desktop share one set.

### Build order and decisions

Each phase ships something usable on its own.
- Foundation: vector layer type on the code layer base, object model, SVG serialize + cache, Select (black arrow) with selection scope and off-canvas rubber-band, create via Bezier/Line/Polygon/Rect/Ellipse, flat fill and stroke, save/load in .draw, plus-button menu entry.
- Node editing: Direct Select (white arrow), select-same Magic Wand, node types, insert/delete/break/join, stroke styles, corner types.
- Gradients: shared gradient table, on-canvas handles, Fill and Stroke panel, Copy and Paste Style, Brush-to-path with curve fitting.
- Interchange: live Smart Shapes, convert to path, rasterize to pixel and text mode, SVG import/export, Copy as SVG and SVG source editing, PDF and EPS export, QB64 export, RIPscrip export and import.
- Hard geometry: Pixel-Perfect rasterizer, booleans (union, difference, intersection, exclusion) with exact Bezier clipping, Merge-mode cuts with the marquees and lassos, vector Eraser, Outline Stroke, Text to Outlines.
- Tracing: pixel-exact, then smooth, then color, then depixelize.
- Vector animation (later, side note): each frame of a vector layer is its own editable vector cel, plus X-sheet keyframes on object transforms. The drawing stays vector the whole time; playback, frame export, GIF/APNG and anim brush pickup rasterize each frame on the fly with the document's anti-alias setting.
Decisions, settled 2026-12-16:
- Anti-aliasing: a global default in the Settings Vector tab, overridden per document from View > Anti-alias or the toolbox AA button. No per-layer setting, so there is one clear place the value comes from.
- Booleans: destructive, with undo; no live compound or clipping groups. The topmost selected shape is the operator and the bottom shape takes the result, so Subtract cuts the top shape out of the one below. Results use exact Bezier clipping, so they keep a few smooth, editable nodes instead of many short segments.
- Animation: transforms only on the X-sheet (position, scale, rotation, opacity). No shape morphing. Full vector animation comes later, as its own phase.
- Coordinates: nodes snap to pixel centers by default, so 1px strokes stay crisp. Turning snap off allows sub-pixel nodes.
- Drawing mode: Merge is the default, set in the Settings Vector tab; Object mode is the precise alternative. Marquee, ellipse marquee, lasso and polygon lasso cut shapes in Merge mode; Magic Wand selects same fill, stroke color or stroke width.
- Selection: the existing Move tool as the black arrow for objects and a new white arrow for nodes (Alt converts anchor points, so there is no separate Anchor Point tool), plus a scope dropdown (this layer, all vector layers, vector + pixel). A drag that starts off-canvas on a vector layer is always a rubber-band selection.
- Vect menu: a top-level menu named Vect, grayed out on non-vector layers, holding style, selection, path, object and convert commands. The selected object's style can become the default for new objects, per document or saved as global.
- Cut edges: a Settings Vector tab option, Stroked by default. Right-drag flips it for a single drag, so dragging a piece away normally keeps the stroke and right-dragging leaves the new edge unstroked. A right-click without a drag still opens the context menu.
- Colors: on vector layers the foreground color is the stroke and the background color is the fill, with a None state for each. No third chip.