# Ch. 18  🎓 Real-World Pixel Art Workflows

> **What you'll learn:** Step-by-step recipes for the most common pixel-art tasks: a 16×16 sprite, a seamless tile, isometric building, mandala, ANSI art, sprite-sheet assembly, and converting a photo into pixel art.

---

## Workflow — Game Sprite (16×16 Character)

> 🎯 **Goal:** Create a complete game character sprite.

1. **`Ctrl+N`** — in the NEW IMAGE dialog: the 16×16 tile, GRID WIDTH / HEIGHT 1, SNAP on. Save it as a preset to reuse it.
2. **Choose a limited palette** — NES or PICO-8 are great starting points.
3. **Layer 1: Outline** — draw the outline in a single dark color, closed all the way round.
4. **Layer 2: Base colors** — a new layer below the outline. Fill each region with `Shift`+Click of the Fill tool (`F`): it looks at all layers, so it stops at the outline.
5. **Shading** — turn on Alpha Lock for the base layer (now that it has pixels) and paint darker colors of the palette in the shadow areas. Nothing lands outside the figure.
6. **Highlights** — the same with lighter colors, on edges facing your imaginary light source. (Multiply and Screen layers work too, but mix colors that are not in the palette.)
7. **Run the Pixel Art Analyzer** (Help menu) — fix orphans, doubles, jaggies, banding.
8. **Export** — File → Export As → PNG (plain) for engines, or save as `.draw` to keep the layers editable.

<div class="page-break"></div>

## Workflow — Seamless Tile Texture

> 🎯 **Goal:** Create a tileable background pattern.

1. **`Ctrl+N`** — the 32×32 or 64×64 tile in the NEW IMAGE dialog.
2. **View → Pattern Tile Mode** — enable Pattern Tile Mode. The 3×3 preview will reveal seams instantly.
3. Draw your base pattern.
4. Watch the seams in the preview. Fix them at the canvas edges by painting through the wrap.
5. Capture the result as a custom brush (`Ctrl+A`, `Ctrl+B`).
6. Make the canvas bigger with **Image → Resize Canvas...** (a new document would drop the brush). Click a new layer with the Fill tool (`F`): with the brush in hand it lays tiles, and they show any seam. **Fill Adjust** (`F8`) lets you move and scale them.
7. Export as a plain PNG tile.

<div class="page-break"></div>

## Workflow — Isometric Pixel Art

> 🎯 **Goal:** Create isometric buildings and objects.

1. **`Ctrl+'` × 2** — set grid geometry to Isometric (square → diagonal → isometric), and `'` to show the grid. Or pick it as the GRID TYPE in the NEW IMAGE dialog.
2. **`;`** — enable snap.
3. The grid guides ensure perfect 2:1 ratio. (Also try Edit → SNAPPING → ANGLE SNAP: PIXEL ART)
4. Turn on Edit → GRID CELL FILL: with the grid showing, the Fill tool fills one triangle a click, so the top, left and right faces of a cube are two clicks each. Use the Polygon tool for other angled surfaces.
5. Put each face on its own layer.
6. Use Multiply / Screen blend modes for light/shadow on each face.
7. Group the layers per object so you can move it as a unit.

<div class="page-break"></div>

## Workflow — Symmetrical Mandala / Pattern

> 🎯 **Goal:** Create complex symmetrical artwork.

1. **`F7` × 3** — enable 8-way (asterisk) symmetry.
2. **`Ctrl+Click`** the canvas center.
3. Draw one slice — eight reflections appear instantly.
4. Layer subsequent strokes on different layers with different blend modes.
5. Vary opacity for depth.
6. Use custom-brush stamps (small flowers, dots, geometric shapes) for ornamentation.

<div class="page-break"></div>

## Workflow — ANSI / Text Art with Character Mode

> 🎯 **Goal:** Create text-mode art using block characters.

1. **`Ctrl+N`** — SYSTEMS tab, ANSI TEXT 80 x 25. The picture starts with a TEXTMODE layer, ready to type on ([Chapter 7](07-text.md#textmode-art--cell-grid-text-layers)).
2. Go anywhere with the arrow keys and type.
3. `Ctrl+0`–`7` sets the letter's color, `Alt+0`–`7` the color behind it. The same key again makes it bright.
4. Use `F1`–`F12` for the block-shading characters (`░ ▒ ▓ █ ▀ ▄ ▌ ▐`), `Alt+F1`–`F12` for other sets of them.
5. `Alt+U` picks the colors of the cell under the cursor.
6. Paint with the drawing tools: on a TEXTMODE layer they draw in half blocks.
7. Mark a block with `Shift`+arrows. The TEXTMODE panel puts a frame round it, `Alt+W` a shadow.
8. **File → Save As** → `.ans`, and watch it come in with **View → MODEM PREVIEW** (`Num .`). To put loose characters on a picture layer instead, use Character Mode with the Character Map (`Ctrl+M`).

<div class="page-break"></div>

## Workflow — Sprite Sheet Assembly & Export

> 🎯 **Goal:** Assemble sprites into a sheet and re-extract.

1. Create individual sprites on separate layers.
2. Name each layer: the names go into the files. They may lie anywhere, even on top of each other.
3. **File → EXPORT PART → EXPORT LAYERS...** — turn on TRIM TO CONTENT and choose a SPRITE SHEET: HORIZONTAL, VERTICAL or PACKED ([Chapter 10](10-file-io.md#export-layers--every-layer-as-its-own-file)).
4. Tick JSON or CSV under DATA FILES to tell your game where each sprite lies on the sheet.
5. A movement (a walk, a jump) belongs in **frames**, not layers: **Anim → EXPORT → SPRITE SHEET + FRAME DATA...** writes its sheet ([Chapter 28](28-animation.md)).
6. Use **Extract Images** to decompose a sheet into individual PNGs (Chapter 10).
7. Save the project as `.draw` to preserve layers for future edits.

<div class="page-break"></div>

## Workflow — Photo to Pixel Art

> 🎯 **Goal:** Convert a photograph into pixel art.

1. **`Ctrl+O`** — open the photo.
2. **Image → RESIZE IMAGE WITH CONTENT...** — make it small, 160 pixels wide for example.
3. Lift the contrast with **Image → LEVELS...** or BRIGHTNESS/CONTRAST..., the colors with HUE/SATURATION....
4. **Palette → REMAP TO PALETTE...** — choose a limited palette under TO (Endesga 32 is a great default).
5. In the same window, try **DITHER**: off gives calm areas, on gives smoother steps.
6. Turn on **POSTERIZE FIRST** if you want pixel-art-friendly value steps.
7. A color went the wrong way? Change it under **PAIRS**, then OK.
8. Clean up with the brush and dot tools: outlines, stray pixels, highlights.
9. For a small sprite, draw it yourself instead: load the photo as a reference image (`Ctrl+R`), set its opacity to ~60% with `Ctrl+Shift`+Wheel and trace the key shapes on a new layer.

---

➡️ Next: [Chapter 19 — Tips, Tricks & Advanced Techniques](19-tips.md)
