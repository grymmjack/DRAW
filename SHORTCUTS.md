# DRAW — Shortcuts (Keyboard + Mouse)

> The single, canonical reference for every keyboard and mouse input in DRAW.
> This supersedes the old `CHEATSHEET.md`.
>
> **Visual version:** <https://grymmjack.github.io/DRAW/cheatsheet.html> — an interactive
> full-keyboard cheatsheet of the default bindings (hold Shift / Ctrl / Alt to switch layers,
> hover a key for everything it does, mouse diagram, searchable list). Source:
> [`docs/cheatsheet.html`](docs/cheatsheet.html), published by GitHub Pages from `main`.
>
> **Status:** hand-authored and **reconciled against a source-level extraction** of the
> input tables (`INPUT/KEYBOARD.BM`, `INPUT/MOUSE.BM`, `INPUTS_register_all`, `CMD_init`,
> `MENUBAR`). Once the input registry is complete (Phase 1), this file becomes generated
> via `--dump-shortcuts`, so it can never drift. Full audit of registry coverage & gaps:
> `PLANS/SHORTCUTS-INVENTORY.md`. Plan: `PLANS/CUSTOMIZABLE-SHORTCUTS.md`.

---

## How to read this

**Modifier notation**

| Token | Meaning |
|-------|---------|
| **`Primary`** | The platform command modifier. **Ctrl** on Windows/Linux; **⌘ Cmd** on macOS *(planned — see note)*. Written as `Ctrl` throughout today because QB64-PE does not yet expose ⌘ on macOS, so DRAW uses Ctrl on all platforms. |
| `Ctrl` `Shift` `Alt` | Standard modifiers, held while pressing/clicking. |
| `Hold X + …` | A **hold-key chord**: hold a *non-modifier* key (e.g. `F`, `E`, `W`, `G`, `L`, `R`, `Space`) and then click/press/drag. Easy to miss — see [Hold-Key Chords](#hold-key-chords). |
| `A + B` | Press A and B together. |
| `A, B` | Press A, then B (sequence). |

> **macOS note.** QB64-PE does not detect the ⌘ Command key on macOS, so DRAW maps
> the `Primary` modifier to **Ctrl** on every platform today. `Ctrl+Click` is also
> converted to right-click by macOS — DRAW compensates (e.g. it still sets the symmetry
> center). See `MAC-USERS-README.md`. A future logical-`Primary` mapping (⌘ on macOS) is
> tracked in the customizable-shortcuts plan and depends on toolchain support.

**Mouse notation:** `L-Click` (left), `R-Click` (right), `M-Click` (middle),
`Wheel` (scroll), `Drag`, `Dbl-Click`. Region matters — the same button does different
things over the canvas vs. a panel; see [Mouse Reference](#mouse-reference).

**Context:** some bindings only fire in a context (text editing, a transform overlay,
Palette-Ops mode, over a specific panel). Context is noted in the row or section.

---

## Table of contents

1. [Global / Application](#global--application)
2. [File](#file)
3. [Edit · History · Clipboard](#edit--history--clipboard)
4. [View · UI · Zoom · Pan](#view--ui--zoom--pan)
5. [Tools](#tools)
6. [Drawing Modifiers](#drawing-modifiers)
7. [Selection · Marquee · Magic Wand](#selection--marquee--magic-wand)
8. [Layers · Groups · Symbols](#layers--groups--symbols) · [Vector Layers · Slices · Warp](#vector-layers--slices--warp)
9. [Color · Palette · Palette-Ops](#color--palette--palette-ops)
10. [Grid · Symmetry · Smart Guides](#grid--symmetry--smart-guides)
11. [Text · Character Map · Fonts](#text--character-map--fonts)
12. [Brush · Custom Brush · Spray](#brush--custom-brush--spray)
13. [Transform · Move](#transform--move)
14. [Image · Adjustments · Effects · CRT · AA](#image--adjustments--effects--crt--aa)
15. [Panels · Docking](#panels--docking) · [Workspaces · Capture · Annotate](#workspaces--capture--annotate)
16. [Animation](#animation)
17. [Audio · Music](#audio--music)
18. [Drag & Drop · Image Import](#drag--drop--image-import)
19. [Menu Bar · Command Palette](#menu-bar--command-palette)
20. [Mouse Reference](#mouse-reference)
21. [Hold-Key Chords](#hold-key-chords)
22. [Command Line](#command-line)
23. [Appendix: internal behaviors](#appendix-internal-behaviors)

---

## Global / Application

| Keys | Action |
|------|--------|
| `?` | Open/close the Command Palette (searchable command list) |
| `Ctrl+,` | Open Settings dialog |
| `Alt` (tap & release) | Open/close the menu bar |
| `Alt+X` | Exit DRAW (prompts if unsaved) |
| `Ctrl+Z` | Undo |
| `Ctrl+Y` | Redo |
| `Ctrl+Alt+N` | New Window — another isolated DRAW instance *(Settings → General → Allow Multiple Instances)* |
| `Ctrl+Alt+K` | Cancel the running AI generation (aborts the batch) *(AI enabled)* |

---

## File

### Documents & images
| Keys | Action |
|------|--------|
| `Ctrl+N` | New image — the NEW IMAGE dialog: size, background, palette, pixel shape (1×1 / 2×1), frames, layers, grid, the drawing setup (colors, overlays, snapping, starting tool, paint, text, workspace, reference image, CRT), presets and old-system set-ups (asks about unsaved changes first) |
| `Ctrl+O` | Open / import image (PNG, BMP, JPG, GIF) |
| `Alt+O` | Open DRAW project (`.draw`) |
| `Ctrl+S` | Save (silent if previously saved; dialog if new). A `.png` saves back into itself with the layers inside; a GIF/BMP/JPG… writes a `.draw` beside it, or overwrites itself flattened when Settings → General → *Save .draw Beside Images* is off. Text art (`.ans .asc .bin .xb .txt .nfo .diz`) with a TEXTMODE layer saves back as text art either way - also while typing in it |
| `Ctrl+Shift+S` | Save As (always prompts) |
| `Ctrl+Alt+Shift+S` | Flatten & Save — write the merged image back to the document's own file, in its own format, no `.draw` (asks for a name only when there is no image file to write) |
| `Ctrl+Alt+S` | Export selection as cropped image (nothing selected: the marquee is picked, and the next selection made is exported; `Esc` cancels). On a TEXTMODE layer the selected cells - the block, also while typing, or the cells under the marquee - export as text art (`.ans` default) |
| `Ctrl+Shift+Q` | QB64 Code Export — re-export to last project path (no dialog) |
| `Alt+Shift+E` | EXPORT... — every format in one dialog, with a before / after preview (manual Ch. 27) |
| `Ctrl+Shift+E` | Export Again — repeat the last export (same format, settings and file, no dialog) |
| `Ctrl+Shift+P` | Capture Screen — grab the screen, pick a region, annotate it (also `DRAW --capture`) |
| `Alt+1` … `Alt+9` | Open recent file #1–#9 |
| `Alt+0` | Open recent file #10 |

### NEW IMAGE dialog (`Ctrl+N`)
| Keys / mouse | Action |
|------|--------|
| Click COMMON · SYSTEMS · QB · USER | The size tiles · old computer / console set-ups · QBasic / QB64 SCREEN modes · your saved presets |
| Click a size tile | Set WIDTH × HEIGHT to it |
| Double-click a size tile | Set the size and make the image at once |
| Click a SYSTEMS / QB / USER tile · double-click it | Load it (size, palette, pixel shape, grid) · load it and make the image at once |
| Wheel over the SYSTEMS / QB / USER tiles | Scroll (when there are more than fit) |
| `Tab` / `Shift+Tab` | Next / previous field (selects its text) |
| Wheel over a number field | ±1 (`Shift`: ±10) |
| Middle-click a number field | Back to the value it opened with |
| Type in FIND · ONLY SET | Only the rows with those words · only the rows that are set |
| Click a section's name | Fold it · open it again (remembered) |
| Click the chain icon (beside WIDTH) · the flip icon (beside HEIGHT) | Link WIDTH and HEIGHT (one follows the other) · swap them |
| Click / right-click FILL | Color picker / transparent (right-click the picker for its Scale) |
| Click / right-click a setup color (FG / BG, grid, checks, outline, shadow) | Color picker / none (the theme's) |
| Middle-click a setup option | Back to the value it opened with |
| Click a list (START WITH, FONT, MYPAINT, WORKSPACE) | Open it — then `Home` / `End` / `PgUp` / `PgDn`, type to jump, `Enter` picks, `Esc` closes; the wheel moves 4 rows in long lists |
| Click / right-click REFERENCE | Pick an image file / none (clears the reference image) |
| CRT SETTINGS… | The CRT dialog, for the preset's CRT settings |
| OVERLAYS ALL | The grid, pixel grid and checks all on / off |
| Click PALETTE · wheel over it · middle-click it | The palette list · next / previous palette · back to CURRENT |
| PIXEL 1X1 / 2X1 | Square / wide pixels (2X1: a 2×1 FG brush on a 2×1 snapped grid, SHOW off) |
| GRID SHOW · SNAP checkboxes | The grid on / off for the new image · snap on / off |
| `▼` (end of the name field) · SAVE · DELETE (PRESET row) | Pick a preset · save the settings under the typed name · delete that preset (asks) |
| EXPORT… · IMPORT… (PRESET row) | Write a `.nip` to share (plus copies of the files it uses) · add a shared `.nip` to your presets (asks before replacing one) |
| RESET (a section's header) · RESET ALL · double-click / `R-Click` a row's name | That section · everything · that row back to DRAW's factory defaults (OK applies them); with `Shift`: left as DRAW has it. A mark beside a row = OK changes it |
| `Enter` | In a text box: take the value, leave the box. Else OK — make the image (zoomed to fit). The same in every window; `Ctrl+Enter` = OK at once |
| `Esc` / the title bar's close cross | Cancel |

### EXPORT LAYERS window (File → EXPORT PART → Export Layers…)
| Keys / mouse | Action |
|------|--------|
| Click a file under WHAT IT WILL WRITE | Leave it out of this export · take it back in |
| Click a word (under CUSTOM / CSV) | Add it to the template |
| Click a section's name | Fold it · open it again |
| PRESET · SAVE… · DELETE | Load a preset · save the choices under a name · delete the picked one (asks) |
| `Tab` / `Shift+Tab` | Next / previous control |
| `Enter` | EXPORT (asks before replacing files that are there) |
| `Esc` / CANCEL / the close cross | Close without writing (an open list closes first) |

### MAKE LEGAL dialog (Image → Make Legal for <System>…)
Opens by itself when the `[SYSTEM]` chip turns the rules on for a picture that breaks them, and after Import Image into such a picture.
| Keys / mouse | Action |
|------|--------|
| Click CURRENT LAYER · EACH LAYER | Only the current layer · every visible pixel layer, bottom to top (the AFTER pane updates) |
| Click DITHER NONE · ORDERED | A colour the palette lacks becomes its nearest · is dithered 4×4 first |
| `Enter` / OK | Change the layers (one undo) |
| `Esc` / CANCEL / the close cross | Leave the picture as it is |

### Reference image
| Keys | Action |
|------|--------|
| `Ctrl+R` | Toggle reference image on/off (loads one if none) |
| `Ctrl+Shift+Wheel` | Adjust reference-image opacity (5–100%); over a vector object's stroke: its width |

**Reposition mode** (View → Reposition Reference): `Drag` move · `Wheel` scale · `Arrows` nudge 1px · `Enter` confirm · `Esc` cancel.

> `.draw` files are PNG images with an embedded `drAw` chunk preserving layers, blend
> modes, palette, tool state, reference image, and more. Standard image saves flatten
> visible layers. Full menu list: File menu (New from Template, Open Aseprite/PSD, Import
> ANSI, Export As, Export ANSI/Layer/Brush, Extract From/To Grid).

---

## Edit · History · Clipboard

| Keys | Action |
|------|--------|
| `Ctrl+Z` / `Ctrl+Y` | Undo / Redo (`Ctrl+Shift+Z` also redoes); hold to keep stepping through the history |
| `Ctrl+C` | Copy selection |
| `Ctrl+Shift+C` | Copy merged (all visible layers) |
| `Ctrl+X` | Cut selection (copy + clear with BG) |
| `Ctrl+V` | Paste on a new layer, where it was copied from; a selection elsewhere: its top left |
| `Ctrl+Shift+V` | Paste from OS clipboard on a new layer: its top left on the selection's, without a selection in the middle of what is in view |
| `Ctrl+Alt+V` | Paste in Place: floats on the current layer where it was copied from (in the lightbox, the same spot in the current frame) |
| `Ctrl+E` | Clear/erase selection (BG color, or transparent for wand selections) |
| `Ctrl+Alt+C` | Copy to new layer |
| `Ctrl+Alt+X` | Cut to new layer |
| `Delete` | Clear (selection, or whole layer if none) |
| `Backspace` | Fill with foreground color |
| `Shift+Backspace` | Fill with background color |

**History palette** (View → Panels → History): `Click` a row = go to that state (undo / redo until there) · `R-Click` Step Backward / Step Forward / Only This Layer / Clear History · `Wheel` scroll (`Shift` 10 rows) · UNDO / REDO / CLEAR buttons · THIS LAYER = only the current layer's steps. Edit → Clear History... removes every undo step (asks).

**Actions palette** (View → Panels → Actions): `Click` select · `Double-click` a name = rename in the row (`Enter` keeps, `Esc` does not) · `L-Drag` a name = put the step / action somewhere else (a line shows where; off the panel = nowhere) · ▲ / ▼ beside PLAY = one place up / down · its triangle = fold · on box = play / skip · dialog box (steps) · `R-Click` Play / Record / Stop / New Set / New Action / Insert Stop / Assign Key / Clear Key / Batch / Rename / Duplicate / Delete / Reload (an action's key: its own bind, shown at the row's right and in Customize Controls; 20 action keys, actions 2740-2759) · `Wheel` scroll (`Shift` 10 rows) · STOP / REC / PLAY / NEW SET / NEW ACTION / RENAME / DELETE buttons. Also in the command palette as *Actions: Record*, *Stop Recording*, *Play Selection*, *New Set*, *New Action*, *Delete Selection*, *Insert Stop...*.

**TEXTMODE panel** (View → Panels → TEXTMODE; shows while a TEXTMODE layer is current or edited, or the Text tool is in TEXTMODE - the Text bar then keeps only TEXTMODE + KIND): colors, F-keys and FIND at the top (`Enter` keeps what is found, `Esc` shows everything), tabs DRAW / BLOCK / FILL / PAGE / (i) (a marked block goes to BLOCK) · HELP (DRAW) = every TEXTMODE key on a sheet that stays open, with its own Scale · SAVED BLOCKS: `Click` a bin = its block as a stamp (`Click` the canvas stamps it, `Esc` ends) · CREATE: FROM BLOCK keeps the marked block, FROM FILE a text-art file · `R-Click` a bin: move / delete (UNDO DELETE) · SET picks one of the kind's sets, IMPORT / EXPORT share `.tmbk` files · STAMP OWN COLORS / CURRENT COLORS (`Alt+C`) · TAKE: REC TAKE records the layer's edits with their timing, EXPORT TAKE... / TO FRAMES... / DELETE · number box: type, `Wheel` a step · palette chip: `Click` FG, `R-Click` BG · F-key chip types its character · `Wheel` scroll (`Shift` a page) · docks in a column or along the top / bottom (its tab in columns), floats and resizes, Scale from its handle menu, its [x] or the View item turns it off.

**Walkthrough** (View → WALKTHROUGH): `Ctrl+Alt+W` = RECORD..., again = stop · `Ctrl+Alt+B` = a speech bubble here (while it records) · `Click` PAUSE / BUBBLE / STOP at the right of the status bar while it records · in the player `Space` plays, `Left` / `Right` one picture back / on, `Home` / `End`, `Delete` removes the picked bubble / pause / cut, `Ctrl+Z` takes the last change back

**Canvas recording** (time-lapse, Edit → Record Canvas): `Click` the REC badge in the status bar = pause / resume · `R-Click` it = the viewer. **View → Canvas Recording...**: `Space` play / pause · `←` / `→` step a frame · `Home` / `End` first / last frame · `I` / `O` = the exported part begins / ends here (or drag the two markers over the bar; `M-Click` them = all of it) · drag the bar to scrub · the FPS field: `Click` it and type a rate (1–240; `Enter` or a click elsewhere takes it, `Esc` keeps the old one), `Wheel` ±1, `Shift+Wheel` ±10, `M-Click` = 10 · EXPORT APNG / GIF / PNGS / VIDEO at 1–8x (`Esc` stops a video) · OPEN AFTER EXPORT opens the file in your system's app for it (a PNG sequence: the first file; kept in DRAW.cfg) · LOOP [n] TIMES | FOREVER: tick LOOP and an exported APNG / GIF loops forever or plays n times (unticked: once); the count field types like FPS (1–999, `M-Click` = 3) and PLAY loops the same way, holding the last frame 2 s; kept in DRAW.cfg · START HERE drops the frames before the one shown (asks) · `Esc` closes. Edit → RESTART CANVAS RECORDING HERE... starts the recording over from the picture now (asks). Batch: `DRAW pic.draw --export-recording out.apng|out.gif|out.png|out.mp4|out.webm [--recording-range A-B] [--recording-fps N] [--recording-scale 1|2|4|8] [--option CANVAS_RECORDING_LOOP=TRUE]`.

**Paste workflow:** select (`M`/`W`) → `Ctrl+C`/`Ctrl+X` → `Ctrl+V` (a new layer, same spot, Move in hand) → drag to reposition. `Ctrl+Z` removes the layer. To paste into the current layer: `Ctrl+Alt+V`, drag (`Alt+drag` stamps copies), `Enter` apply / `Esc` cancel.

---

## View · UI · Zoom · Pan

### UI toggles
| Keys | Action |
|------|--------|
| `Tab` | Toggle toolbar |
| `Ctrl+L` | Toggle layer panel |
| `F4` | Toggle preview window |
| `F5` | Toggle edit bar |
| `Shift+F5` | Toggle advanced bar |
| — | Toggle PANELS bar: a button per View panel, lit while it shows (View → Panels / command palette) |
| — | Toggle I/O bar: New, Open, Import, Save, Export (View → Panels / command palette) |
| `Ctrl+Shift+F5` | Reload theme (hot-reload colors + icons) |
| `Ctrl+M` | Toggle Character Map panel |
| `Ctrl+Shift+M` | Toggle Advanced Color Picker panel |
| — | Toggle 3D Color Space panel (View → Panels / command palette) |
| `F10` | Toggle status bar |
| `F11` | Toggle ALL UI: hides every panel and window (menu bar, toolbox, layers, bars, status / color strip, Preview, Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control, Animation, Swatches, Browser, Customize Toolbars); F11 again puts back exactly what was showing. Works the same inside a workspace |
| `Shift+F11` | Inside a workspace that hides things: show what it hid / hide it again |
| `Ctrl+Shift+W` | Workspace switcher (command palette filtered to `Workspace:`) |
| *(a workspace's `HOTKEY=`)* | Switch to that workspace; pressed again, back to the one you came from (set in Configure Workspaces > Options; the built-in TEXTMODE workspace has `Ctrl+Shift+F12`, the others none) |
| `L-Drag` a docked panel's inner edge | Resize it: toolbox columns (1–8), edit / advanced / PANELS / I/O bar columns (1–4), layers width (60–400 px). Saved to the active workspace, or `DRAW.cfg` in Default. **View → Workspace → Save Current Layout As…** saves the whole arrangement as a workspace |
| `Alt+Enter` | Toggle fullscreen (also **View → Fullscreen** / command palette; live, no restart, persists across launches) |
| `Ctrl+F11` | Toggle menu bar |
| `Ctrl+Shift+Up` | Hide/show menu bar (alt binding) |
| `Ctrl+Shift+Down` | Hide/show status bar + color strip |
| `Ctrl+Shift+Left` | Hide/show left-side UI (edit bar, layers) |
| `Ctrl+Shift+L` | Lock / unlock the workspace (View → Workspace → Lock Workspace): panels and floating windows can't be dragged, re-docked or resized — for drawing with a shaky tablet pen |
| `Ctrl+Shift+Right` | Hide/show right-side UI (toolbar, organizer, drawer) |
| `#` | Toggle canvas border |
| `Shift` (hold) | Show crosshair while held |
| `Ctrl+Alt+Shift+G` | Toggle grayscale preview |
| `Ctrl+Alt+O` | Toggle CRT effect overlay |

### Zoom & pan
| Keys / Mouse | Action |
|--------------|--------|
| `Ctrl+0` | Reset zoom to 100% and center |
| `Ctrl+Alt+0` | ACTUAL PIXELS: one picture pixel = one screen pixel |
| Click **PX 15:32** in the status bar | TRUE PIXEL SHAPE on / off: the machine's pixel shape (only there when its pixels are not square) |
| `Ctrl+=` | Zoom in (1→2→3→5→7.5→10→15→20→25→50→100→200→300…800%; below 25% only for canvases big enough to stay 100px+ on screen) |
| `Ctrl+-` | Zoom out |
| `Wheel` | Zoom in/out at cursor: 25, 50, 75, 100, 200%... both ways (not while drawing a stroke with Pen Control's MOUSE tab on WHEEL: then it turns the stroke's pressure) |
| `Hold Z + 1…9` | Zoom preset 100 / 200 / 300 / 400 / 500 / 600 / 700 / 800 / 1600% |
| `Hold Z + 0` | Zoom 3200% |
| `Shift+Wheel` | Vertical pan (wheel up shows what is above) |
| `Shift+Arrows` (no selection, not the Move tool) | Pan viewport |
| `M-Click + Drag` | Pan canvas |
| `Space + L-Drag` | Pan canvas |
| `Dbl M-Click` | Reset zoom & pan |

**Zoom snap levels:** 25, 50, 100, 200, 300, 400, 500, 600, 700, 800%.
**Display Scale (window size):** Settings (`Ctrl+,`) → Display → UI Scale (`0`=auto, `1`–`8`), or the command palette (`?`): Display Scale Up / Down / Reset.

---

## Tools

Press a letter to select a tool. `Shift+letter` picks the filled/variant form.

| Key | Tool | Notes |
|-----|------|-------|
| `B` | Brush | Freehand painting (drag) |
| `D` | Dot | Single-pixel stamp (click) |
| `L` | Line | Straight lines |
| `R` / `Shift+R` | Rectangle / Filled | Outline / filled |
| `C` / `Shift+C` | Ellipse / Filled | Outline / filled |
| `P` / `Shift+P` | Polygon / Filled | Outline / filled |
| `Q` | Bezier | Cubic curves (drop anchors, drag handles) |
| `F` | Fill | Flood fill (`Shift` samples merged canvas; hold `W` / `G` / `F` + click fills on all layers) |
| `K` | Spray | Spray paint |
| `E` / `Hold E` | Eraser / temp Eraser | Tap = permanent; hold + click = while held; hold with no click = permanent too. With Dot or Spray, Hold E keeps the tool and erases its way (one dot per click, the spray pattern). `Shift`+drag with the Eraser erases every visible, unlocked layer the stroke crosses |
| `I` | Picker | Eyedropper with loupe |
| `M` | Marquee | Rectangular selection |
| `W` | Magic Wand | Contiguous same-color select |
| `V` | Move | Move/transform selection |
| `A` | Direct Select | Nodes of vector objects (see [Vector Layers](#vector-layers--slices--warp)) |
| `Alt+G` | Gradient | Vector + TEXTMODE layers |
| `Alt+T` | Transparency | A fade over vector objects or a picture layer |
| `Alt+W` | Warp | Push, twirl, pinch, bloat, mesh (on a marked TEXTMODE block: its drop shadow) |
| `Alt+K` | Slice | Named boxes, each exported as a picture |
| `Z` | Zoom | Click in / `Alt`+click out / drag region |
| `T` / `Shift+T` / `Ctrl+T` | Text (VGA / Tiny5 / custom font) | |
| Text tool on a vector layer | `Click` = a text object: type, `Ctrl+Enter` OK, `Esc` cancel. `Double-click` it (Move, Direct Select) = change its words | |
| `?` | Command Palette | |

> **MyPaint Brush** (Tools > MyPaint Brush - no letter yet): MyPaint's natural-media brushes, picked from **View > Panels > MyPaint Brushes**. Right-click its toolbox button: show / hide them. With the tool, `[` / `]` change the brush size as for any brush: the MyPaint brush is DRAW's brush size (1-101 px, its diameter; MYPAINT_SIZE_FROM_BRUSH). The command *MyPaint Brush: Size From Brush Size (on / off)* gives each brush its own radius again, then `[` / `]` step that (MYPAINT_SIZE, about 22% a step); L-Click paints FG, R-Click BG; one undo step per stroke. The palette: click a brush, `<` / `>` or the wheel over its top rows for the group, the wheel over the grid scrolls, LOAD / SAVE `.myb` (saved into MY BRUSHES). See manual chapter 9.

> **Smart Shapes** and **3D Text** are on the toolbar's Smart Shapes flyout (long-press / right-click): Polygon, Pie/Donut, Rounded Rect, Tab, Pill, Pac-Man, 3D Dice, Bevel Rect, Arrow, 3D Text.

> **Tool Options** (View > Panels > Tool Options; manual Ch. 02): the current tool's settings in a row above the canvas - every tool you stay in has some (the text tool's are the Text Bar, in the same place). Sliders: `L-Drag` / `L-Click` the track, `Wheel` (`Shift` ×10), `Double-Click` the value to type, `M-Click` or `Double-Click` the track to reset. `Wheel` off a slider scrolls a bar too short for its lines. Values set there stick for the next stroke / shape; keys while dragging change only that shape. Eraser **ALL LAYERS** makes smart erase the default (`Shift` then erases one layer); smart shapes **OUTLINE / FILLED** sets what a left-drag draws (R-Drag draws the other).

**Left vs right button:** L-Click draws with FG, R-Click draws with BG (Brush, Dot, Line, Rect, Ellipse, Fill, Spray). Exceptions: Picker R-Click picks BG; Polygon R-Click closes shape; Brush/Dot `Shift`+R-Click draws a connecting line from the last point.

---

## Drawing Modifiers

### Shape constraints (while dragging)
| Tool | Modifier | Effect |
|------|----------|--------|
| Line / Rect / Ellipse | `Shift` | Constrain to H/V |
| Brush / Spray | `Shift` | Constrain to H/V axis |
| Line / Polygon | `Ctrl+Shift` | Angle-snap + bypass grid snap |
| Gradient drag (TEXTMODE GRADIENT, Fill STYLE GRADIENT / BANDS) | `Shift` / `Ctrl+Shift` | Constrain to H/V / angle-snap |
| Rectangle | `Shift` | Perfect square |
| Rectangle | `Ctrl` | Draw from center |
| Ellipse | `Shift` | Perfect circle |
| Ellipse | `Ctrl` | Draw from center |
| Rectangle / Ellipse select | `Ctrl` | Select from center (with `Shift` = add, `Alt` = subtract) |

### Subdivisions (while dragging a Rect / Ellipse / Line)
| Key | Rectangle | Ellipse | Line |
|-----|-----------|---------|------|
| `→` / `←` | +/− column divider | +/− spoke | +/− radial spoke |
| `↓` / `↑` | +/− row divider | +/− concentric ring | — |

*(Rect up to 32/axis; Ellipse up to 16 spokes/rings; Line up to 16 spokes. Counts reset each drag. Hold an arrow to repeat it - every shape's arrow modifiers, Smart Shapes too.)*

### Angle snapping
`Ctrl+Shift` (hold while dragging/clicking) snaps to angle increments **and** bypasses grid snap. Increment set by `ANGLE_SNAP_DEGREES` in `DRAW.cfg` (default 45° → 8 directions; also 30/15/90°). Applies to Line, gradient drags, Polygon, Polygon-Filled, and Brush/Dot `Shift`+R-Click connecting lines.

### Line end caps (while dragging Line)
`s` cycle start cap · `e` cycle end cap (none → arrow → diamond → circle → square → …).

### Smart Shapes (while dragging)
`↑`/`↓` primary parameter · `←`/`→` secondary parameter · `Shift` constrain aspect · `Space` reposition without resizing · `Wheel` adjust primary.
**3D Dice/Text lighting:** `W`/`S` tilt · `A`/`D` (or `Q`/`E`) orbit · `=`/`-` push light · `Hold L + 0–9` intensity preset. **Dice type:** `4`/`6`/`8`/`0`/`1`/`2`/`3` = D4/D6/D8/D10/D12/D20/D30; L-drag wireframe (FG), R-drag solid (BG faces + FG wireframe).

---

## Selection · Marquee · Magic Wand

### Selection tools
| Key | Tool |
|-----|------|
| `M` | Rectangle marquee |
| `W` | Magic wand (contiguous same-color) |
| — | Freehand / Polygon / Ellipse select (toolbar or command palette) |

### Marquee mouse
`L-Drag` create · `Shift+Drag` add (union) · `Alt+Drag` subtract · `Shift+Alt+Drag` intersect · drag corner/edge handle resize · drag inside move · `Click` away (no drag) deselects · hold `Space` while making any selection (rectangle, ellipse, freehand, polygon) to slide it without resizing; let go to carry on.

### Magic wand mouse
`L-Click` select contiguous · `Shift+Click` add · `Alt+Click` subtract · `Shift+Alt+Click` intersect · `Hold E + Click` flood-erase to transparent · `Hold F + Click` flood-fill FG · `Hold W + Click` select from merged canvas.

### Selection keyboard
| Keys | Action |
|------|--------|
| `Ctrl+A` | Select all |
| `Ctrl+Shift+I` | Invert selection |
| `Ctrl+H` | Hide/show marching ants (selection stays active) |
| `Ctrl+H` (pointer on the Theme Edit inspector) | Hide/show the inspector's outlines of the selected / hovered part |
| `Ctrl+C` / `Ctrl+V` (pointer on the Theme Edit inspector) | Copy the selected row's value / paste it into the selected property |
| ``Ctrl+Alt+` `` (Theme Edit mode, `--theme-edit`) | Inspect mode on / off: hover any part of DRAW to preview it in the inspector, click to select it |
| `Hold M + =` / `Hold M + -` | Expand / contract selection 1px |
| `Hold M + Shift+=` / `Hold M + Shift+-` | Expand / contract selection (large step) |
| `Ctrl+D` / `Esc` | Deselect (from any tool) |
| `Ctrl+Alt+D` | Reselect: the last selection that went away, whole; again: the one before it |
| `Arrows` | Move selection box 1px |
| `Shift+Arrows` | Move selection box 10px |
| `Ctrl+Arrows` | Move content 1px (lifts/floats, Photoshop-style) |
| `Ctrl+Shift+Arrows` | Move content N px (`NUDGE_N`) |
| `Ctrl+Alt+Arrows` | Clone content 1px (keeps original) |
| `Ctrl+Alt+Shift+Arrows` | Clone content N px |

**As a clipping mask:** an active selection clips all drawing tools to inside it. Grid snap (`;`) applies to marquee drags; `Ctrl+Shift` angle-snaps + bypasses grid for the start. Stroke Selection lives in Edit menu / command palette.

---

## Layers · Groups · Symbols

### Layer keyboard
| Keys | Action |
|------|--------|
| `Ctrl+L` | Toggle layer panel |
| `Ctrl+Shift+N` | New layer *(Ctrl+N is New Image)* |
| `Ctrl+Shift+D` | Duplicate the selected layers |
| `Ctrl+Shift+R` | Rename layer |
| `Ctrl+Shift+Delete` | Delete layer |
| `Ctrl+PgUp` / `Ctrl+PgDn` | Move layer up / down |
| `Ctrl+Shift+]` / `Ctrl+Shift+[` | Arrange to top / bottom |
| `Ctrl+Alt+E` | Merge down |
| `Ctrl+Alt+Shift+E` | Merge all visible |
| `Ctrl+G` | New empty group |
| `Ctrl+Shift+G` | Group from selection (2+ layers) |
| `Ctrl+Shift+U` | Ungroup |
| `Ctrl+Alt+Shift+C` | Copy Layer to clipboard (for another DRAW window) |
| `Ctrl+Alt+Shift+V` | Paste Layer as new layer |

### Layer panel mouse
`L-Drag` a layer, or all the selected ones, to a new place · `Alt` held in the drag: copies land there and the layers stay (yellow line, **+** and how many) · `Alt+L-Click` a row: its color, like elsewhere on the panels

**Several layers selected:** the eye, the lock, the blend mode and the opacity of one of them change all of them. Equal opacities take the same value; different ones move together and keep their distance.

`L-Click` select · `Ctrl/Shift+L-Click` add/remove from multi-selection · `L-Click fx` its live effects · `Shift+L-Click fx` them on / off · `R-Click` the layer menu · `Ctrl+L-Click thumbnail` selection from that layer · `Ctrl+Shift+L-Click thumbnail` add its pixels to the selection (already in: take them out) · `R-Click thumbnail` thumbnail size (Tiny / Small / Medium / Hide) and what it shows (Content / Canvas) · `Shift+R-Click` cycle blend mode · `Alt+L-Click eye` solo · `Click eye` toggle visibility · `Drag across eyes` swipe show/hide · `Click lock` opacity lock · `Click/Drag opacity bar` adjust · `Drag row` reorder · `Wheel` scroll list · `Wheel on opacity bar` adjust · `Esc` cancel drag · `Click triangle` collapse/expand group.

**Layer bar** (under the title; right-click it: top / bottom / hide): `Click blend` the blend list · `Wheel on blend` next / previous mode, stops at the ends · `M-Click blend` NORMAL · `Click eye` hide the visible layers / show them again · `Click lock` lock all but the current layer / unlock all · `Click/Drag/Wheel opacity` the opacity of the current layer, or of all the selected ones · `1`…`0` with the pointer on the opacity slider: the layer's opacity 10–100 % (elsewhere: the paint opacity).

**Live effects list** (LAYER PROPERTIES, pointer over it): `L-Click name` its settings · `Drag the grip` the order · `Wheel on MIX / BLEND` adjust · `R-Click` up / down / copy / delete · `Alt+Up` / `Alt+Down` move the picked one · `Del` take it off

> 19 blend modes (Shift+R-Click a row to cycle). Groups have their own opacity/blend
> (Pass-Through default) and can nest. Symbol layers link a parent to children (Layer
> menu: Convert to Symbol, Add Instance, Sync, Rasterize, Detach, Select Parent).

---

## Vector Layers · Slices · Warp

The manual's [Ch. 25](docs/MANUAL/25-vector-layers.md) has the whole story. On a vector layer:

### Move tool (`V`, the black arrow)
| Input | Action |
|-------|--------|
| `L-Click` / `Shift+L-Click` / `Alt+L-Click` | Select an object / add or remove it / the one underneath |
| `L-Drag` on nothing | Box select (it may start outside the canvas) |
| `L-Drag` an object · with `Alt` | Move · leave a copy |
| `L-Drag` a handle | Scale; `L-Click` the selection again: rotate (corners) and skew (sides) |
| `L-Drag` the yellow ring | Move the origin, what the handles go round (`Ctrl+Shift`: no snapping; back to the center resets it) |
| `Dbl-Click` a group / `Esc` | Work inside it / leave it |
| `Arrows` · `Del` · `H` / `Home` · `End` | Nudge · delete · flip horizontal · flip vertical |
| `Hold Ctrl` | Direct Select while held |
| `R-Click` | The object's menu |
| With objects selected: `Ctrl+G` / `Ctrl+Shift+G` | Group / ungroup |
| `Ctrl+PgUp` / `Ctrl+PgDn` · `Ctrl+Shift+]` / `Ctrl+Shift+[` | One up / down · to the front / back |
| `Ctrl+Shift+D` · `Ctrl+Shift+C` / `Ctrl+Shift+V` | Duplicate · copy / paste style |

### Text on a RIP layer (`T`)
| Input | Action |
|-------|--------|
| `L-Click` · `R-Click` | Type here in the FG · the BG color |
| `Enter` · `Esc` | Write it and go on below · write it, done |
| `Arrows` · `Ctrl+Z` | Move it · drop it |

### RIP Button and RIP Region (RIP workspace, or the Layer menu)
| Input | Action |
|-------|--------|
| `L-Drag` | A button / a region that can be clicked, as the RIP panel is set |
| `L-Click` one | Select it: the panel changes that one. `Esc`: none, the panel is about the next one again |

### RIP Select (RIP workspace, or the Layer menu)
| Input | Action |
|-------|--------|
| `L-Click` · `Shift+L-Click` · `L-Drag` from an empty place | Select a button, a region or anything drawn · add or take out · all the frame touches |
| `Alt+L-Click` | The thing below, again and again |
| `L-Drag` it · `L-Drag` a handle | Move the selected things · resize a button or region |
| `Double-Click` | Type what it sends, or the text itself |
| `Arrows` · `Ctrl+D` · `Del` | Move by one pixel · duplicate · delete |
| `Ctrl+A` · `Esc` | Select everything · nothing |

### 3D layers (while one is the current layer; the 3D workspace has their buttons)
| Input | Action |
|-------|--------|
| `L-Click` · `L-Drag` a thing | Select (nothing: the camera) · move it over the ground |
| `L-Drag` a handle | Along X, Y or Z only |
| `V` | A drag moves again (after Rotate, Scale or Orbit Camera) |
| `G` / `R` / `S` | Move / turn / scale with the pointer |
| … then `X` `Y` `Z` · `Shift+X` … · digits · `Enter`, `L-Click` · `Esc`, `R-Click` | That axis · the other two · an exact number · keep · put back |
| … `Hold Shift` · `Hold Ctrl` | Turn in steps of 15° · snap on / off |
| `M-Drag` · `Shift+M-Drag` · `Wheel` | Turn · shift the camera · nearer / further |
| `Del` | Delete the selected thing |

### Teletext layers (TELETEXT workspace, or the command palette)

| Input | Action |
| ----- | ------ |
| `L-Click` / `L-Drag` | Sixel Pencil: sixels in the FG color |
| `R-Click` / `R-Drag` | Sixel Pencil: sixels in the BG color |
| `L-Click` | Place Code: the panel's code into the cell; again takes it out |
| `R-Click` | Place Code: take up the code that is there |
| `T`, click, type | Text on the character grid; Enter = next line, Esc = done |

### Direct Select (`A`, the white arrow)
| Input | Action |
|-------|--------|
| `L-Drag` a node, handle or curve | Move it / bend the curve |
| `R-Click` its toolbox button | FILL AND STROKE: show / hide |
| `Alt+L-Click` / `Alt+L-Drag` a node | Make it a corner / pull its handles out |
| `Alt+L-Click` · `Alt+Shift+L-Click` a piece of a smart shape (pill segment, pie slice, bevel) | Pick that piece · one more, or one less |
| `Ins` / `Del`, `Backspace` | Insert / delete a node (the curve is refitted) |
| `Shift+C` / `Shift+S` / `Shift+Y` / `Shift+A` | Node type: cusp / smooth / symmetric / auto |
| `Shift+L` / `Shift+U` | Segment to line / curve |
| `Shift+B` / `Shift+J` | Break the path / join its ends |
| `Shift+K` | Next corner type (round, chamfer, inverted, sharp) |
| Corner ring: `L-Drag` · `Alt+L-Click` · `Dbl-Click` | Radius · next type · type the radius |
| `H` | Show / hide handles |
| `Arrows` · `Shift+Arrows` | Nudge nodes; on a smart shape change its numbers, by 1 · by 5 (`Ctrl+Arrows` move it) |
| `Hold Ctrl` | The black arrow while held |

### Drawing and colours
| Input | Action |
|-------|--------|
| `L` / `R` button | FG = stroke, BG = fill / swapped |
| Fill `F`: `L-Click` · `R-Click` · `Shift+L-Click` | Fill with BG · with FG · colour the stroke with FG |
| Fill `F` with a gradient (`F2`) / pattern (`F3`) bin or a custom brush: `L-Click` · `L-Drag` · `R-Click` · `Shift` | Lay it · along / moved by the drag · turned round / FG and BG swapped · on the stroke |
| … its handles: `L-Drag` · another bin · `Enter` / `Esc` | Move, stretch, size, turn (`Shift`: steps) · swap the paint · done |
| Picker `I`: `L-Click` · `Shift+L-Click` | Take stroke and fill · the stroke only |
| Brush: `L-Click` · `Shift+L-Click` · `Esc` | A dot · a line from the last stroke's end · take the stroke back |
| Magic Wand `W`: `L-Click` | Every object like it (what counts: Tool Options) |

### Marquees and lassos
| Input | Action |
|-------|--------|
| `L-Drag` inside the selection, `Ctrl+Arrows`, `Del`, Cut, Copy | Cut the objects along the selection |
| `R-Drag` inside the selection | The same with the other CUT EDGES setting |

### Any tool on a vector layer
| Input | Action |
|-------|--------|
| `Ctrl+Shift+Wheel` over a stroke or an outline | Stroke width, a pixel a tick, from NONE up (all selected objects when it is one of them) |

### Gradient tool (`Alt+G`, vector + TEXTMODE layers) and Transparency tool (`Alt+T`, vector + picture layers)
| Input | Action |
|-------|--------|
| `L-Drag` · `Shift` · `Ctrl+Shift` | Lay it · level or upright · angle snap |
| `L-Drag` a stop · off the line, or `Del` | Move it · remove it |
| `Dbl-Click` the line | Add a stop |
| Gradient stop: `L-Click` · `R-Click` · `Alt+L-Click` | Give it FG · BG · pick its colour |
| Transparency stop: `Wheel` · `Dbl-Click` / `R-Click` | Opacity in 5% steps · type it |
| `L-Drag` / `Dbl-Click` a midpoint | Move it / back to the middle |
| `Shift+L-Drag` a radial's middle | Move its focus |
| Transparency on a vector object: start on the fill · on the stroke | Fades that side (mark at the cursor's top right; AUTO in Tool Options, BOTH / FILL / STROKE there hold it) |

### Warp tool (`Alt+W`)
| Input | Action |
|-------|--------|
| `L-Drag` · with `Shift` | Warp · twirl the other way, pinch / bloat swapped, a mesh point along one axis |
| `[` / `]` | Brush size |

### Retouch tools (Clone, Heal, Dodge, Burn, Sharpen, Blur, Pixelate, Scramble)
| Input | Action |
|-------|--------|
| `L-Drag` · `R-Drag` | The tool · its opposite (Dodge / Burn, Sharpen / Blur) |
| `Alt+L-Click` | Clone: the place to copy from |
| Clone: `Home` / `End` · `>` / `<` · `PgUp` / `PgDn` · `/` | Its source: flip H / V · turn · scale by two · 100% |
| `Shift+L-Click` | A straight line from the last stroke's end |
| `[` / `]` · `Ctrl+Wheel` | Brush size |
| `Alt+Wheel` | Feather |
| `Esc` while dragging | Take the stroke back |
| Heal, MODE: OUTLINE: `L-Drag` · `L-Click` | Draw round the thing · its corners |
| ... `Enter` · `R-Click` · `Dbl-Click` · click the first point | Close the outline and heal all inside |
| ... `Backspace` · `Ctrl+Z` · `Esc` | Take the last piece back · the same · drop the outline |

### Slice tool (`Alt+K`, any layer)
| Input | Action |
|-------|--------|
| `L-Drag` on empty canvas · `Shift` · `Alt` | New slice · square · no grid snap |
| `L-Click` · `Shift+L-Click` · `Ctrl+A` | Pick · add · all |
| `L-Drag` a slice / handle · `Arrows` · `Shift+Arrows` | Move / resize · nudge · nudge further |
| `Dbl-Click` · `R-Click` · `Del` | Rename · menu · delete |
| `R-Click` a slice | Its menu: rename, divide into columns / rows / a grid, a folder for each group, export |
| `R-Click` its toolbox button | SLICES panel: show / hide (with another tool: take the Slice tool and show it) |
| SLICES panel | Select in the list; name, X, Y, W, H, format, scale, folder, export folder |

### Guides + rulers (View → Guides + Rulers)

| Input | Action |
|---|---|
| `L-Drag` from a ruler | New guide |
| `L-Drag` a guide (Move, Direct Select; `Ctrl` with the Slice tool) | Move it; onto a ruler or off the canvas: delete it |
| `Alt` · `Esc` in the drag | No snapping · take it back |
| `R-Click` a ruler | The guides menu |
| `Ctrl+Shift` while drawing | Past the guides (and the grid) |

### Animation
With the Move tool, `L-Drag` a keyed object on any frame sets a position key there (VECT → ANIMATE).

---

## Color · Palette · Palette-Ops

### Color keyboard
| Keys | Action |
|------|--------|
| `X` | Swap FG/BG (including transparency state) |
| `Shift+Delete` | Set BG to transparent (then `X` = FG transparent; or click the status bar's X chip). A transparent color erases in every tool, and the live preview shows the checkerboard where it will erase |
| `M-Click` the status bar's X chip | The transparency grid's colors back to default (after a palette chip was dropped on it) |
| `Ctrl+Alt+R` | Load a random palette |
| `F1` / `F2` / `F3` | Drawer Brush / Gradient / Pattern mode |
| `Shift+Tab` | Color cycling on/off (Palette → Cycle Colors; `[CYC]` in the status bar) |

### Palette strip mouse
`L-Click swatch` set FG · `R-Click swatch` set BG (the FG/BG frames only mark a swatch that *is* the current color) · `R-Click blank strip area` (no color: the empty chip places, the gap left of the chips) → size menu: Max Rows (1–8) / Max Columns (16–256) / Chip Height / Chip Width (4–32) / Edge (Bottom / Top / Left / Right: where the strip docks; on a side it is a column, its rows turned into columns, the dropdown above the chips), each a submenu - hover a row, click a value; applies at once, kept per workspace (`Esc` / a click elsewhere closes) · `Wheel` scroll · `Shift+Wheel` fast scroll (32) · `Click ◄/►` (a side strip: ▲/▼) scroll · `Click palette name` switch-palette dropdown · letter keys (in picker) jump to palette · `L-Drag swatch` onto the apron (around the canvas) → the apron color (saved in the config); on a picture with a system (the menu bar's `[SYSTEM]` chip) → its border color. Onto a see-through part of the canvas → the transparency grid's squares it lands on (light or dark); with the grid off → the one color see-through parts show.

### Status-bar swatches
`Click FG swatch` / `Click BG swatch` → open color picker.

### Palette-Ops mode (toggle via organizer button)
A swatch *is* its pixels: changing a swatch recolors every pixel of that color.

`L-Click swatch` select it (yellow frame) and make it FG. While selected, **any** color change edits the swatch and its pixels live: the Color Mixer, Advanced Color Picker, 3D Color Space, picker or hex input. Each edit is one `Ctrl+Z`. The matching pixels are also wand-selected after 0.5s.

`L-Click selected swatch` / `L-Click blank strip area` deselect (the blank area also clears marks) · `Shift+L-Click swatch` ramp between the selected swatch and this one (Gradient Blend space; pixels follow) · `Dbl L-Click` change color in a dialog · `Drag` move swatch (a **marked** swatch moves all marked ones) · `R-Click` / `R-Drag` mark/unmark · `M-Click` delete color (remap to nearest; on a marked swatch, all marked) · `M-Drag` delete range · `Shift+M-Click` insert current FG color · `Esc` / `R-Click` organizer button exit. Undo/redo and opening the color panels keep Palette-Ops on.

**Color cycling ranges** (Palette-Ops + `Ctrl`; see manual ch. 3 *Color Cycling*): `Ctrl+L-Drag` across swatches new cycle range (white preview band) · `Ctrl+L-Click` range swatch direction Forward → Reverse → Ping-pong · `Ctrl+R-Click` pause/resume range · `Ctrl+M-Click` delete range · `Ctrl+Wheel` speed (table, wheel up = faster) · `Ctrl+Shift+Wheel` fine speed (5%). Hovering a range swatch shows it in the status bar (`CYC 2: 32-47 REV 8.0/s`). Range bands on the swatches: solid = forward, dash-dot = reverse, dashed = ping-pong, dim = paused, red checker = duplicate color (can't cycle).

---

## Grid · Symmetry · Smart Guides

### Grid
| Keys | Action |
|------|--------|
| `'` | Toggle grid |
| `Shift+'` | Toggle pixel grid (400%+) |
| `;` | Toggle snap-to-grid |
| `:` (Shift+;) | Toggle the character grid |
| `Ctrl+'` | Cycle geometry (Square → Diagonal → Isometric → Hex) |
| `.` / `,` | Grid size +1 / −1 (uniform, 2–50px) |
| `/` | Toggle alignment (Corner ↔ Center) |
| `Ctrl+Shift+/` | Set grid size from brush; enable center align + snap |
| `Hold G + →/←` | Grid **width** +1 / −1 |
| `Hold G + ↓/↑` | Grid **height** +1 / −1 |
| `Hold G + R` | Reset grid offset (0,0) |
| `Hold G + Shift+R` | Reset grid size to theme default |
| `Hold G + Ctrl+R` | Reset offset + size |
| `R-Click` the organizer's grid button | **Visual grid adjust** (Deluxe Paint style): the grid shows, `L-Drag` one cell on the canvas → its size is the grid's width / height, its corner the grid's origin (live while dragging; the release keeps it). `Esc` puts the grid back |
| `M-Click` the organizer's grid button | Reset grid size (width and height) to the default, as `G + Shift+R` |
| `Ctrl+Shift` (hold) | Temporarily bypass grid snap |
| `Ctrl+Alt+Shift+Wheel` | Grid, pixel grid, character grid **and** transparency checks opacity together (up = stronger, down = fainter; the checks fade toward one flat tone). This session only |
| `Ctrl+Alt+Shift+M-Click` | Those three back to their configured opacity |

*Cell Fill (View → Grid Cell Fill): Fill tool fills grid cells per geometry.*

*TEXTMODE Fill: on a TEXTMODE layer the Fill tool fills cells. Tool Options STOP AT CHARACTER / COLOR / BOTH (`FILL_TEXTMODE_STOP`) and FILL WITH CHARACTER / COLOR / COLOR: FG / COLOR: BG / BOTH (`FILL_TEXTMODE_PUT`); COLOR floods the pixels you see and recolours the cells it reaches, keeping their characters; COLOR: FG / COLOR: BG put the FG / BG swatch into the FG / BG of every cell reached; the layer's alpha lock on = always COLOR.*

*Fill STYLE: on a TEXTMODE layer SOLID / GRADIENT / PATTERN (`FILL_TEXTMODE_STYLE`), on a picture layer SOLID / BANDS (`FILL_BANDS`, `FILL_BANDS_N`). GRADIENT and BANDS: `L-Drag` from the start to the end · `L-Click` lays it across the area · the right button starts from the BG · BANDS: `Esc` during the drag cancels.*

*TEXTMODE PAINT WITH / SELECT BY: the other drawing tools get PAINT WITH CHARACTER / COLOR / COLOR: FG / COLOR: BG / BOTH (`PAINT_TEXTMODE_PUT`; alpha lock on = COLOR unless COLOR: FG / BG), the Magic Wand SELECT BY CHARACTER / COLOR / BOTH (`WAND_TEXTMODE_BY`), whole cells.*

### Symmetry
| Keys | Action |
|------|--------|
| `F7` | Cycle mode (Off → Vertical → Cross → Asterisk) |
| `F8` | Fill-Adjustment mode (if custom brush/paint mode) — otherwise turn symmetry off |
| `Ctrl+L-Click` | Reposition symmetry center |

*Status: `SYM:0/1/2/3`. Works with all drawing tools.*

### Fill Adjustment mode (F8 with custom brush/paint mode)
`Drag` reposition tile origin · `Wheel` scale uniform · corner handle scale XY · arm handles scale X/Y · rotation handle rotate (hold `Ctrl` = 15° steps) · `Enter`/L-Click-outside apply · `Esc`/R-Click cancel.

The fill's own **dither** (the gradient itself is not changed): `D` tap → next dither (OFF → Ordered 2×2 / 4×4 / 8×8 / 16×16 → Random → Blue Noise → Clustered Dot → Halftone → Spiral → Interleaved Gradient → Floyd–Steinberg → Jarvis-Judice-Ninke → Stucki → Burkes → Sierra → Sierra Lite → Atkinson → False Floyd–Steinberg → Fan → Stevenson-Arce → Two-Row Sierra → Shiau-Fan → OFF) · `D`+`Wheel` → amount ±5% (`Shift` ±1%) · `D`+`Drag` → move the dither pattern · `D`+`Shift`+`1`–`9` → save a fill preset (dither, amount, offset, rotation, scale, origin) · `D`+`1`–`9` → recall it. Any gradient takes it, whether or not its slot has a dither of its own: a pixel dither between its stop colors (a gradient without stops is read as 5 stops along its strip) - and its opacity stops dither too: a fade to transparent is pixels there or not, never see-through ones, and the amount is how wide the dithered band between two stops is (100% = the whole span, 0% = a hard edge). The error diffusions (Floyd–Steinberg onward) pick between the same two stops but carry each pixel's miss on to the pixels after it instead of using a fixed pattern (the amount means the same; `D`+`Drag` does nothing for them). A pattern / brush fill is thinned instead (amount = how much of it stays; an error diffusion spreads the kept pixels evenly). Remembered in DRAW.cfg (`FILL_DITHER`, `FILL_PRESETS`) for the next fill and the next run. While a fill is adjusted, `D` is not the Dot tool and the digits under `D` are not opacity.

### Smart Guides
View → Smart Guides (visibility) · Edit → Snap Smart Guides (snap).

### Snapping buttons
The bottom of the edit bar: ALL SNAPPING, then grid · guides · smart guides · slices · character grid · objects · angles · pixels (also in Edit). ALL off stops them all and keeps their switches.

| Keys | Action |
|------|--------|
| Let go on the mark | SNAP TO OBJECTS: take the point (keep moving = leave it) |
| `Ctrl+Shift` (hold) | Past objects and guides; with SNAP ANGLES on, a free line |
| `Ctrl` (hold, turning) | With SNAP ANGLES on, a free turn |

*Reach: Settings → GRID → REACH (`SNAP_REACH`, 8 screen pixels).*

---

## Text · Character Map · Fonts

### Text editing
| Keys | Action |
|------|--------|
| `T` / `Shift+T` / `Ctrl+T` | Text: VGA / Tiny5 / custom font |
| Type | Enter text |
| `Enter` | New line |
| `Backspace` / `Delete` | Delete before / after cursor |
| `Esc` | Apply/finish (commit text layer) |
| `←`/`→` `↑`/`↓` | Move cursor char / line |
| `Home` / `End` | Start / end of line |
| `Ctrl+←`/`→` | Move by word |
| `Ctrl+Home` / `Ctrl+End` | Start / end of text |
| `Shift+…` (arrows/Home/End) | Extend selection |
| `Ctrl+Shift+←`/`→` | Select word |
| `Ctrl+A` | Select all text |
| `Dbl/Triple/Quad-Click` | Select word / line / all |
| `Ctrl+Z` / `Ctrl+Y` | Text-local undo / redo (within edit session, 128 states) |

### Per-character formatting (while editing)
`Ctrl+B` bold · `Ctrl+I` italic · `Ctrl+U` underline · `Ctrl+Shift+X` strikethrough ·
`Ctrl+Shift+.` / `Ctrl+Shift+,` size +/− · `Alt+→` / `Alt+←` kerning +/− · `Ctrl+Alt+↑` / `Ctrl+Alt+↓` baseline raise/lower.
Outside an active edit, `Alt+U` picks up the style at the cursor and `Alt+V` pastes it.

### Character Map (`Ctrl+M`)
`L-Click cell` select glyph · `Wheel` scroll · `Shift+Wheel` scroll sideways · `Ctrl+Wheel` zoom (50%–400%; with the Text bar's AA on, a TrueType font is drawn at the zoomed size, smoothed) · docked, drag its column's edge: the cells flow into the width (Settings > TEXTMODE > CHARACTER MAP > Cells per Row is only where it starts) · floating, it resizes like a window: down to a few cells with scrollbars under and right of the grid (drag their thumbs), and no bigger than its whole grid · `L-Click [x] PAGES` (bottom bar) stacks the font's pages to fill the panel, or one page with ◄ ► · hover a cell: code / codepoint / font metrics on the status bar · CHAR button toggles Character Mode · `Alt+U` pick FG+BG from glyph under cursor. In Character Mode: arrows move a *virtual cursor*; F1–F12 insert ANSI block chars (░▒▓█▀▄▌▐■·); DOT/RECT tools fill cells with the glyph.

On a **PETSCII** TEXTMODE layer the map is Petmate's: `L-Click swatch` FG · `R-Click swatch` BG (BG: ONE = the screen colour) · `L-Click character` type it (Text tool) and paint it with the drawing tools · `R-Click character` paint it only · `L-Click CHARSET` upper case + graphics ⇄ lower + upper case (the whole layer, undoable) · `L-Click BRUSH` character brush ⇄ half blocks. On any TEXTMODE layer a character picked in the map is what the drawing tools paint (each cell the stroke crosses); *TEXTMODE: Character brush on / off* (command palette) goes back to half blocks.

### TEXTMODE ART (while editing a TEXTMODE layer)
Turn on `[TEXTMODE]` on the Text bar, then click the canvas to make a cell-grid layer (ASCII / ANSI / PETSCII), or click an existing one to edit it. Typing **overwrites** the cell at the cursor, using DRAW's FG / BG (or, in INSERT mode, pushes the rest of the row right). On a PETSCII layer, letters become screen codes. With a TheDraw font picked, each letter stamps its block of cells. Colour numbers are VGA order (0 black 1 blue 2 green 3 cyan 4 red 5 magenta 6 brown 7 grey, +8 bright); PETSCII uses the C=64's own (0 black 1 white 2 red 3 cyan 4 purple 5 green 6 blue 7 yellow, 8-15 orange … light grey).

| Keys | Action |
|------|--------|
| `←`/`→`/`↑`/`↓` | Move the cursor anywhere on the grid; with a block marked or floating, move it |
| `Home` / `End` / `PgUp` / `PgDn` | Onto the row's first / last character, pressed again the left / right edge / a page up / down |
| `Shift+`arrows · `Alt+B` · `Drag` | Mark a block (`Alt+B` starts, then ends it) |
| `L-Click` | Cursor to that cell (a click on another TEXTMODE layer edits that one) |
| `Enter` / `Tab` / `Backspace` | Next row (a TheDraw letter's height) / next 8-column tab stop / clear the cell to the left, in INSERT mode closing the row up (a TheDraw letter just typed: the whole letter, what it covered comes back) |
| `←` / `→` (TheDraw font) | Over a typed TheDraw letter: its start / end |
| `Delete` | Delete the cell at the cursor, the rest of the row moving left (with a marked block: clear the block) |
| `Insert` | INSERT / OVERTYPE: in INSERT, typing pushes the rest of the row right. The status bar shows `INS` / `OVR` beside the cursor's `COL:` / `ROW:` |
| `Alt+↑` / `Alt+↓` | Insert / delete a row at the cursor (held: repeats) |
| `Alt+→` / `Alt+←` | Insert / delete a column at the cursor |
| `Ctrl+0`…`7` / `Alt+0`…`7` | FG / BG colour n; press again for n + 8 (PETSCII: in the C=64's order, or EGA's with `TEXTMODE_PETSCII_ORDER=EGA`) |
| `Ctrl+↑`/`↓` · `Ctrl+←`/`→` | Previous / next FG · previous / next BG |
| `Alt+U` | Pick the FG / BG of the cell under the cursor |
| `Alt+X` | Flip the block / float left-right; with nothing marked, swap FG / BG (DRAW's EXIT is off while editing) |
| `Alt+Y` / `Alt+R` | Flip the block / float top-bottom / rotate it 90° (CP437 shapes turn with it; on PETSCII the font's own mirrored / turned glyphs, reversed ones included) |
| `F1`…`F12` | Type the current F-key set's character |
| `Alt+F1`…`F12` · `Ctrl+F1`…`F12` | Pick F-key set 1–12 (Ctrl for when the desktop keeps an Alt+F-key: KDE's Alt+F2 / F3 / F4). With Settings > TEXTMODE > ALTERNATE FKEYS ticked it is `Ctrl+Alt+Shift+F1`…`F12` instead. The Text bar's `[FKEYS...]` edits the twelve sets. A character-map click makes its row the set |
| `Ctrl+A` · `Esc` | Mark the whole grid · put a float down / deselect / finish editing |
| `Ctrl+C` / `Ctrl+X` / `Ctrl+V` | Copy / cut the block; paste at the cursor as a float |
| `Ctrl+Alt+V` · `Alt+S` | Paste as a stamp · float a copy of the block as a stamp |
| `Space` (stamp) · `T` / `O` / `U` | Stamp a copy here · float blend: transparent / over / under |
| `Alt+C` | Stamp colours: MULTI-COLOR (the block's own) / SINGLE COLOR (DRAW's FG / BG) |
| `Alt+W` · `Alt+D` | Text UI kit: a drop shadow round the block (dark grey on black, the characters under it kept: 2 columns right, a row below) · dim the block itself. The panel's BLOCK section also has FRAME: SINGLE / DOUBLE / ... round the block; the `UI KIT` block set has windows, buttons, check boxes, fields and scroll bars |
| Mouse (stamp) | The stamp follows the pointer · `L-Click` stamps it there · `L-Drag` stamps at every cell it passes (one undo step per press) · `Enter` / `Esc` done |
| `Alt+F` | Fill the block with the character and FG / BG |
| `Alt+G` | GRADIENT on / off: then `L-Drag` lays a gradient in characters over the marked block, else the grid · `L-Click` lays it across · `Esc` cancels the drag, else turns it off |
| `Alt+E` | Erase the block (null cells - black; PETSCII in FREE mode: spaces in your FG / BG) |
| `Ctrl+Z` / `Ctrl+Y` | Undo / redo within the editing session (afterwards the whole session is one undo step) |
| **A block marked or floating** | The block keys work **without Alt**: `B` block · `E` erase · `F` fill · `R` rotate · `S` stamp · `W` shadow · `D` dim · `G` gradient · `X` / `Y` flip · `U` pick (a float: `T` / `O` / `U` blend) · `Backspace` erases a marked block. No other key types a character (the status bar says which keys work); `Enter` / `Esc` / a click end the block, then typing works again |

`Ctrl+S` / `Ctrl+Shift+S` work while typing: File > Save / Save As (a text-art document saves back as text art). Bar: `[IMPORT]` .ans .asc .nfo .diz .bin .xb .tnd .seq · `[EXPORT]` .ans .asc .bin (with SAUCE), PETSCII .seq, a QB64 .bas that redraws the screen · `[EDITOR...]` opens the layer in an external editor (Moebius, PabloDraw ...: exported to the last `[EXPORT]` file, else a cache file; none set up yet: pick the program; several: pick from the list; right-click: the editors + ADD EDITOR..., right-click an editor: EDIT EDITOR... / DELETE; DRAW.cfg `TEXTMODE_EDITORS`) · `[EDIT SAUCE]` title / author / group / date / font / comments + iCE, 8 / 9 px, aspect · `CANVAS` 80X25 / 80X50 / 40X25 (each brings its font: _FONT 16 / _FONT 8, PETSCII its own) · `[CANVAS...]` any COLUMNS X ROWS (e.g. 160X100 for an XBIN, up to 400 x 2000), resized from the top left - cells past a new edge go, new ones are blank, the font is kept · `FONT` _FONT 16 / _FONT 8 / PETSCII, or any bitmap font from the font list · `[ICE COLOR]` · `[9PX]` · PETSCII `BG:` FREE (any BG per cell - illegal on a C=64) / ONE (one screen colour, $D021: picking a BG sets it) / ECM (4 screen colours $D021-$D024, 64 characters); the cells keep their own BG, so back to FREE loses nothing · `[SCREEN...]` (ONE / ECM) sets the screen colours.

### Fonts
Middle-click the Text toolbar icon → load TTF/OTF. **TheDraw (TDF)** fonts: `[TDF]` text-bar button / Tools → TheDraw Font / palette `tdf`. Its window: type to find · `↑/↓` `PgUp/PgDn` go through the list while you type · `F2` favorite · `Enter` or a double-click uses it · `Esc` cancel. **CBF** (color bitmap) fonts chosen from the font dropdown. The bar's lists (font, size, style, TEXTMODE's): `↑/↓` · `Enter` · `Esc` · a letter · `→` into a font folder, `←` back.

---

## Brush · Custom Brush · Spray

### Brush
| Keys | Action |
|------|--------|
| `[` / `]` | Brush size − / + (fine, ±1) |
| Pen pressure | With a drawing tablet, pressure sets Brush / Eraser size and (optionally) opacity, and the mix brush's paint. **View → Panels → Pen Control** panel, PRESSURE tab: live meter, per-target lightest-touch sliders, curve |
| Stroke smoothing | **View → Panels → Pen Control**, SMOOTHING tab: Smooth Position (String / Average / EMA / Inertia, Amount, Catch Up, guide line + ring) steadies Brush / Eraser strokes, mouse or pen; Smooth Pressure (Fixed / Hold / Average / EMA). SPEED tab: pressure gain from pen speed (Slow / Fast / Speed / Smooth) with a speed→gain graph. Command palette: *Pen Control: Toggle Smoothing / Next Smoothing Mode / More / Less Smoothing / Toggle Pressure Smoothing / Toggle Speed Scaling* (bindable) |
| Mouse pressure | **View → Panels → Pen Control**, MOUSE tab: a made-up pressure for mouse strokes - OFF / FIXED (Level) / SPEED (slow = heavy; Light, Fast, Smooth, Fast = Heavy) / WHEEL - plus Taper In / Out (px). `Wheel` **while drawing** in WHEEL mode: up = harder, down = lighter (Step %; `Shift+Wheel` ×4). Command palette: *Pen Control: Next Mouse Expression Mode* (bindable) |
| `Ctrl+Wheel` | Brush size presets (1/3/5/7) |
| `` ` `` | Toggle brush preview / cursor visibility |
| `\` | Toggle brush shape / cursor shape |
| `F6` | Toggle pixel-perfect mode |

### Custom brush
| Keys | Action |
|------|--------|
| `Ctrl+B` | Capture selection as custom brush / clear when brush active |
| `F9` | Toggle recolor mode (paint brush in FG) |
| `Shift+O` | Apply 1px outline in BG (disables recolor) |
| `F12` | Export custom brush as PNG |
| `Home` / `End` | Flip custom brush H / V |
| `PgUp` / `PgDn` | Scale custom brush up / down |
| `/` | Reset custom brush scale |

### Spray (`K`)
L-Click spray FG · R-Click spray BG · `Shift` constrain axis · brush size sets nozzle + radius (2× per level). Works with symmetry, selection clipping, and custom brushes.

---

## Transform · Move

### Universal transforms (current layer / selection / float — no tool needed)
| Keys | Action |
|------|--------|
| `H` / `Home` | Flip horizontal |
| `Ctrl+Shift+H` / `End` | Flip vertical |
| `>` / `<` | Rotate 90° CW / CCW |
| `PgUp` / `PgDn` | Scale 2× / scale 50% |
| `Ctrl+Home` / `Ctrl+End` | Scale 2× horizontal / vertical (per-axis pixel-double) |

> When a **custom brush** is active, `Home`/`End`/`PgUp`/`PgDn`/`>`/`<`/`/` transform the
> *brush* instead (see [Custom Brush](#brush--custom-brush--spray)). With **CLONE** in hand they
> transform its source.

### Move tool (`V`)
`Arrows` move 1px · `Shift+Arrows` 10px · `Ctrl+Arrows` scale 1px · `Ctrl+Shift+Arrows` scale 10px · `Alt` (hold) clone mode · `Shift+Click` select topmost layer at cursor & begin move · `V` again (a float is up) flip it vertically · `Enter` apply · `Esc` cancel.

### Edit → Transform overlay (Scale / Rotate / Shear / Distort / Perspective)
`Drag handle` apply mode · `Enter` apply & restore previous tool · `Esc` cancel. `Shift`: Scale=lock aspect · Rotate=snap 15° · Perspective=mirror opposite corner. `Ctrl` while dragging: the angle snap (Settings → Snap Degrees, or Pixel Art Angles - as `Ctrl+Shift` lines). Rotate turns by those angles. In Perspective, Distort and Shear the corner slides along one edge and the other edge lands on the angle: up / down for a wall, sideways for a floor. `Ctrl+Shift` in Perspective and Distort moves both corners of that side, mirrored. Until `Enter` or `Esc`, undo, redo and other edits are refused. With Anti-Aliasing on, the result is resampled smoothly (bicubic) once you let go of a handle; off, it stays pixel-exact.

---

## Image · Adjustments · Effects · CRT · AA

- **Image menu:** Resize Canvas, Resize Image with Content (scales pixels too), Crop, Flip Canvas H/V, and adjustments (Brightness/Contrast, Hue/Saturation, Levels, Color Balance, Blur, Sharpen, Invert, Desaturate, Posterize, Pixelate). All adjustment dialogs: sliders + `Wheel` on slider fine-tune · `OK`/`Enter` apply · `Cancel`/`Esc` revert.
- **Effects menu** (Shape / Texture / Render engines): each dialog has a split ORIG/ADJ loupe, wheel-sliders, an angle dial, seed, MIX slider, Reset. Effects can clip to selection or run selection-as-shape.
- **Last-effect shortcuts:** `Ctrl+F` re-apply last effect · `Ctrl+Alt+F` recall last effect (re-open its dialog) · `Ctrl+Shift+F` blend/fade last effect (blend modes + isolate-to-new-layer).
- **CRT effect:** `Ctrl+Alt+O` toggle · View → CRT Effect Settings…
- **Anti-Aliasing** (off by default): the AA button in the toolbox or Edit → Anti-Aliasing (status shows **AA**). It sets every anti-aliasing setting at once: the drawing tools, new vectors and text, Warp, CLONE and the wand. `Right-click` the button: ANTI-ALIASING and PALETTE ONLY (in-between colors come from the palette; config `AA_PALETTE_ONLY`). The bars' Pixel-Perfect button (once a shared PP / AA Edge-Mode button) is Pixel-Perfect only; turning either on turns the other off. A toggle command on the toolbox (Toggle Anti-Aliasing, Pixel Perfect, ...) looks pushed while it is on. Config `ANTIALIAS`.
- **Crop tool:** starts with no box: `Click+Drag` region · `Click` away clears the box · handles resize (drag outward past an edge to *grow* the canvas) · `Arrows` nudge · `Ctrl+Arrows` resize · `Enter` apply · `Esc` cancel · `Double-click` the Crop button trims the canvas to the artwork (visible layers) · **Image > Crop** boxes the whole image, zooming out first so its edges show · every crop undoes with `Ctrl+Z`.

---

## Panels · Docking

### Docking
Panels move by dragging their title / handle into the dock tree (left, right, stacks, tabs, floating). The old `Ctrl+Shift+Click` side swap and View → Layout menu were removed in favor of docking.

**Arranging panels** — the *handle* is a panel's title strip, the layers header, or the thin grip that appears when you hover the top edge of the toolbox, organizer, drawer or a bar (the text tool's bar too).

**The text tool's bar** is a panel like the others: a top row of its own by default (where it always was), shown only with the Text tool or while a text layer is edited. Drag its grip to dock it left / right (its controls wrap into as many lines as the column's width needs), in another top / bottom row (in a bottom row its font / size / style lists open upward), or to float it; `R-Click` its grip for its Scale (`TEXT_BAR_SCALE`, also Settings → Panels).

| Mouse | Action |
|------|--------|
| `L-Drag` a handle | Move the panel: drop on a screen edge / between columns = new column · top or bottom third of a panel = stack above/below · middle = add as a tab · anywhere else = float |
| `L-Drag` the line between two stacked panels | Move height between them |
| `L-Click` a tab | Show that panel |
| `L-Drag` a tab strip past its tabs | Move the whole tab group |
| `L-Drag` a handle to the top / bottom edge of the canvas area | Dock it in a new row along the top / bottom (any panel) · in a row: left / right third of a panel = beside it, middle = tab, a row's outer / inner edge = a new row before / after |
| `L-Drag` a row's inner edge (canvas side) | Make the top / bottom row taller or shorter |
| `L-Drag` a panel's right edge in a row | Make it wider / narrower along the row (never narrower than fits the row's height; saved as `@px`) · `Dbl-Click` the edge: its own width again |
| `Ctrl+Wheel` in the BROWSER panel, OPEN and SAVE | Bigger / smaller icons: over LIST, DETAILS or PICTURES, and over the places at the left |
| `Ctrl+Wheel` over the Drawer's bins in a row | Zoom the bins: rows of bins in the row's height (1–6, `DRAWER_ROW_BIN_ROWS`) |
| `Ctrl+Wheel` over the Advanced Color Picker | Ring thickness: down = thinner ring and a bigger triangle, up = thicker (30–100 %, `ADV_COLOR_PICKER_RING`; also Settings → Panels) |
| `Alt` held over any panel or window | The loupe magnifies what's under the pointer (docked panels and color windows included) · `Alt+L-Click` / `Alt+R-Click` pick it as FG / BG · keep the button down and drag to keep picking |
| `R-Click` the color strip's scroll buttons | The strip's menu (as on its empty places) |
| `L-Click` the chevron / `Dbl-Click` a title strip | Collapse the slot to its title / expand it |
| `L-Click` a collapsed title | Open it (on the tab you clicked) |
| `R-Click` a handle | Move to Left / Right Edge · Dock Along the Top / Bottom · Collapse to Title / Expand · Float / Dock Back · Reset Arrangement · Close · Customize Buttons… (toolbox / bars) · Scale: Auto / 1x–6x, every panel alike (Animation, Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control, Swatches: the panel's own size; Auto = the UI Scale; also Settings → Panels → Panel Scale, whose **Set All** sets every panel at once - command palette: *Panel Scale Settings*) |
| `L-Click` a panel's [x] | Close it (floating panels: right end of the title / grip; tabbed / collapsed slots: end of the title strip, closes the showing tab; red on hover). The handle menu's **Close** does the same for every panel but the text bar. View → Panels → Organizer / Drawer bring those two back |
| `R-Click` the Pen Control panel (below its title) | Pen Control Presets: your presets (ticked = current), Save Preset… · Rename Preset… · Delete Preset… · Open Presets Folder |
| `L-Drag` a floating window's title bar onto a dock target | Dock it (Preview, Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control, Swatches, Browser) |
| `Dbl-Click` a floating panel's title | Dock it back where it was |
| `L-Drag` a floating panel's right / bottom edge or corner | Resize it (a floating bar adds icon columns as it widens). Floating bars have a slim grip strip instead of a title |
| `R-Click` (while dragging) | Cancel the move |

Arrangements save to the active workspace (or `DRAW.cfg` in Default); a workspace keeps them in `[DOCK]` / `[FLOAT]`.

### Customize Toolbars (View → Customize Toolbars…)
Edits the toolbox, edit bar, advanced bar, PANELS bar and I/O bar: any tool or command, in any order, on any of them. Changes save into the active workspace (Default switches to Current).

| Input | Action |
| --- | --- |
| `L-Click` a tab | Edit that panel (Toolbox / Edit Bar / Advanced Bar / PANELS / I/O) |
| Type in **FIND** | Look for a command: `Enter` adds the marked one, `Up` / `Down` mark another, `Esc` empties the field, then leaves it |
| `Dbl-Click` a row on the left / **ADD** | Add it after the selected button |
| **REMOVE** / `Delete` | Remove the selected button |
| **UP / DOWN** | Move the selected button |
| **+ DIVIDER** / **+ GAP** | Insert a divider (new row) / an empty cell |
| **UNDO** · **RESET** · **COLUMNS** | Take back the last change (again: have it back) · the panel's default buttons · its columns |
| **DIVIDER − / +** · **SHOW DIVIDERS** · **SHOW GAPS** | This panel's divider space (0–16 px; AUTO = the theme's) · a line in each divider · a dotted outline round each gap (each toolbar its own, saved in the workspace; with them on, a bar docked in a top / bottom row breaks at its dividers and keeps its gaps) |
| `L-Drag` a row in the right list / onto Available | Reorder it / remove it |
| `L-Drag` an Available row onto the right list or a panel | Add it there |
| `Wheel` over a list | Scroll it |
| **While the window is open:** `L-Click` a toolbox / bar button | Select it (nothing runs) |
| **While the window is open:** `L-Drag` a toolbox / bar button | Move it (same panel or another); drop it off every panel to remove it |

### Palette Picker (click a color in the status bar, or the command palette)

| Input | Action |
| --- | --- |
| Type | Find a color by part of its name or hex value |
| `Arrows` · `Home` / `End` | Move the frame (with FIND in use, to the next match) |
| `Enter` / `L-Click` | Take the color |
| `Esc` | Leave the color as it is |

### Preview window (`F4`)
Follow / Floating-Image modes (View → Preview Window). `Alt+Click` pick FG (CP enabled) · `Alt+R-Click` pick BG · `Wheel` zoom preview · drag title move · drag handle resize. The title shows the zoom (`PREVIEW 50%`). `R-Click` the picture → ZOOM 25-800% / FIT, SMOOTH (AA) (zoomed out: the pixels averaged, not dropped; at an in-between zoom like 132%: even pixel widths), FOLLOW POINTER, TRANSPARENCY CHECKS / BLACK / WHITE / COLOR… (saved: `PREVIEW_AA`, `PREVIEW_FILL`, `PREVIEW_FILL_COLOR`). File → New sets it up per document (PREVIEW: show, docked / floating, zoom, fill, smooth, FP); [TEXTMODE] on turns FP off and fits the picture. **View box** (a navigator): a red box shows the part of the canvas the canvas view shows (none when the whole canvas is in view); `L-Drag` the box moves the canvas view. `R-Click` → VIEW BOX turns it off (`PREVIEW_VIEW_BOX`); its colour is the theme's `PREVIEW_VIEW_OUTLINE` (alpha 0 = none).

### Sliders and value boxes (everywhere)
One way to set a number in every panel, bar and Settings tab that has a slider or a value box (Pen Control, Tool Options, Layers opacity, Organizer, the lightbox / X-sheet boxes, MyPaint Brush Settings, Brush Palette, Settings):

| Mouse | On a slider | On its value box |
|------|------|------|
| `Wheel` | ±1 a notch | ±1 a notch |
| `Shift+Wheel` | ±10 a notch | ±10 a notch |
| `M-Click` | Reset to the default | Reset to the default |
| `Dbl-Click` | Reset to the default | Type a value (`Enter` sets, `Esc` cancels) |
| `L-Click` / `L-Drag` | Set it where you click / drag | — |

Not yet on: the text bar (its wheel steps its dropdowns), the Color Mixer and 3D Color Space (middle-drag spins the solid), the Advanced Color Picker's quantize bar, the animation widget bar, the Resize and image-adjust dialogs.

### MyPaint Brush Settings (View → Panels → MyPaint Brush Settings)
A dock panel like Pen Control for the MyPaint brush in use: **SIZE** (the brush size; on top of the brush's own radius when Size From Brush Size is off), **OPAQUE**, **SHARP** (hardness), **GAIN** (pressure gain), **PIGMENT** (spectral paint mixing), **SMOOTH** (slow tracking), **PRESSURE** (what the mouse paints with; a pen uses its own) and **TWIST** (barrel rotation, for brushes that read it). OPAQUE…SMOOTH change the loaded brush until another is picked; **RESET** puts every setting back to the brush as made, **SAVE** writes the brush with them as a `.myb` in My Brushes. A sample stroke shows the brush as set. A yellow name = changed: `Dbl L-Click` it for the brush's own value. `Click` a number to type, `Enter` when done. **SHOW IT ALONG THE BOTTOM** / **IN A COLUMN** moves it.

### Brush Palette (View → Panels → Brush Palette, or right-click the toolbox's Brush)
A dock panel of brush tips: the shape chips (**round**, **square**, **slant /**, **slant \\**), **SIZE** and **SOFT** sliders (SOFT 0 = hard edge, 100 = feathered from the centre), and a thumbnail per size — `L-Click` a thumbnail to use that size, `Wheel` over the grid scrolls it, `Wheel` over a chip cycles the shape. It fits any dock shape: one column (narrow float), two, a tall column or a wide bottom row. Slants paint a slanted stroke (a calligraphy nib) and the pointer shows their outline; `.draw` files keep the shape.

### Drawer panel
`F1/F2/F3` Brush/Gradient/Pattern mode · `L-Click slot` select · `Shift+L-Click` store current · `R-Click` context menu (with **Show** filters for the kinds of bin, a scrolling column of the mode's sets to jump to, and in Pattern mode **Edit Pattern…** / **New Pattern…**: the pattern as a page of its own, FG / BG are its inks, `Ctrl+Enter` Done) · `M-Click` cycle mode · `Shift+M-Click` clear slot · `Shift+R-Click` import into slot · `L/R-Click mini palette` set FG/BG (when it's on: Settings → Panels → Drawer) · `Wheel` over the bins switches `.dset` sets · `Shift+Wheel` over the bins scrolls them when a narrow drawer can't show every row · `Ctrl+Wheel` over the bins zooms them (up = fewer, bigger bins; down = more, smaller; R-Click → Bin Size: Auto resets).

### Color Mixer / Advanced Color Picker / Image Browser
View → Panels → Color Mixer (RGB/HSV sliders, hex). **View → Panels → Advanced Color Picker** (`Ctrl+Shift+M`, or middle-click the Color Mixer toolbox button): Krita-style hue ring + SV triangle, shade selector rows, and a color-history strip. `L-Click`/drag the wheel/triangle/shades/history → set FG (`X` swaps FG/BG). Drag the small ring markers to resize the hue-neighbors range. `R-Click` the history strip → Create Palette / Clear History. All options in Settings → Panels → Advanced Color Picker. **View → Panels → 3D Color Space**: the sRGB gamut as a 3D solid in OKLab / CIELAB / XYZ / RGB — `L-Click`/drag the solid → set FG · `R-Drag`/`M-Drag` (or `L-Drag` off the solid) spin · `Wheel` zoom · SOLID/CLOUD · SLICE + slider cut at a lightness. **Palette → Generate OKLCh Ramp from FG** makes an even dark→light palette (Settings → Panels → Color Blending + Ramps). **Palette → Generate Golden Ratio Colors from FG** makes a 4-color palette: the FG, an accent 137.5° round the hue wheel, a soft tint and a deep shade. **Brush → Mix Colors (Pigment)** makes the brush pick up and smear the colors it crosses, mixing like wet paint (blue through yellow = green; Smudge / Smudge Length / Smudge Radius in Settings); **Palette → Generate Pigment Mix FG > BG** makes a paint-mixed FG→BG palette. View → Panels → Browser: `Click` select · `Ctrl+Click` multi-select · `Dbl-Click` load · drag file → canvas/drawer/layer-panel · `Wheel` scroll · `Back` / `Forward` mouse buttons (pointer on it) back / forward through the folders visited · `Dbl-Click title` maximize. `Click` the path field and type a folder (`Enter` goes, `Esc` leaves) · `Click` the search box and type to filter the list (`BackSpace` deletes, `Enter` keeps the filter, `Esc` clears it) — while either has the caret, keys go to it, not to DRAW's shortcuts. Drag the splitter beside the folder list down to an icon and one letter. Docked in a left / right column, the preview sits under the folder list (drag the bar between them to size it) and the column's inner edge drags anywhere along the Browser. Its preview pane shows `.draw` files and plays animations (an animated GIF / APNG, a PNG or `.draw` with frames — at their own delays, fps and holds): `Click` the play / pause box · `Click` / `Drag` the seek track to jump / scrub (the Open dialog's preview too). **Floating windows** (Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control, Swatches, Image Browser, Preview, Customize Toolbars): drag a title bar to move. `Click` any floating window or floating panel to bring it to the front. With View → Snap Panel Edges on (default), edges snap to other floating windows and to the surrounding chrome and windows don't overlap; hold one still against a snap ~1.5 s to drop it on top. Off, they move freely.

### Swatches panel (View → Panels → Swatches)
A grid of swatches from a swatch set, beside the palette strip (which stays the document palette). `L-Click` a swatch → select it + FG · `Shift+L-Click` → select the range · `Ctrl+L-Click` → toggle it in the selection · `L-Drag` a selected swatch → move the selection there (a bar marks the drop; locked swatches stay) · `Ctrl+L-Drag` → copy it there · `L-Drag` selected swatches onto the palette strip → insert them after the chip under the pointer (past the last chip = at the end; colors the strip has are skipped; `Ctrl+Z` over the canvas undoes) · `Dbl L-Click` a swatch → edit its color (dialog) · one swatch selected: the Color Mixer / Advanced Color Picker / 3D Color Space change it live (gear → Color Panels Edit the Selected) · `L-Drag` from an empty place → box select (`Ctrl+L-Drag` adds; dragging past the grid scrolls) · `Ctrl+A` / `Ctrl+D` or `Esc` with the pointer on the panel → select all / none · `Ins` → add the FG after the selection · `Shift+Ins` → overwrite the selected swatches with the FG in place (nothing moves; an empty cell becomes a color; locked swatches stay) — edit menu ☐ Ins Overwrites swaps the two · `Del` → delete the selected swatches (locked stay) · `L` → lock / unlock the selected (over the canvas `L` stays the Line tool) · `F` → Find FG: select the FG's swatch, else the nearest (OKLab), and scroll to it (over the canvas `F` stays the Fill tool) · `Ctrl+Z` / `Ctrl+Y` → undo / redo swatch edits (the first edit of a set that isn't yours saves a copy in My Swatches; every edit saves) · `R-Click` → BG · `Wheel` scroll · drag the scroll bar · `L-Drag` the corner grip (floating) → resize. `Click` ☰ or `Shift+R-Click` the grid → the edit menu (Steps, Sort Hue / Light / Sat / Luma / Rev, Add FG Color, Overwrite with FG, Ins Overwrites, Delete, Lock / Unlock, Duplicate, Edit Color…, Rename…, Find FG Color, Insert Empty Cell, Insert Row Break, Remove Duplicates, Ramp First > Last, Insert Ramp FG > BG, Insert OKLCh Ramp from FG, Selected (All) to Strip: Replace / Add, Load…, Save As…, New Set from Strip, New Set from Image (Selection), Lospec…, Select All / None, Undo / Redo; Shift+R-Click on an unselected swatch selects it alone) · `Click` the set name → the set list (Document Palette, My Swatches, the shipped swatch sets, every palette) · recent colors row (gear): `L-Click` → FG, `R-Click` → BG · `Click` the gear → View (GRID / LIST: swatch + hex + name rows), Columns (SET / FIT / 8–32), Cell, Gap, Stretch to width, Square cells, Cell borders, Recent colors row, Clear Recent Colors, Black filler = empty cells, Load Swatches…, Open My Swatches Folder · `Esc` closes either list. Load Swatches… reads `.aco` `.ase` `.gpl` `.act` `.pal` `.hex` `.txt` `.png` and saves a `.gpl` copy in My Swatches (the original is never written); Save As… writes `.gpl` `.aco` `.ase` `.act` `.pal` `.hex` `.txt` `.png`. Actions: 2600 toggle · 2601 Load Swatches… · 2602 Open My Swatches Folder · 2603 Save Swatches As… · 2604 Swatches to Palette Strip (Replace) · 2605 Add Swatches to Palette Strip · 2606 New Swatch Set from Palette Strip · 2607 New Swatch Set from Image / Selection · 2608 Swatches from Lospec… · 2609 Clear Recent Colors (Swatches).

---

## Animation

A sheet with frames (a `.draw` or PNG carrying the frame layout, or a picture you add a
frame to) is a **sprite sheet**: frame N is the Nth cell in reading order and every
tool works on the sheet as usual. The numpad keys need a numpad; with Num Lock on or
off they are frame keys, not digits, only while the sheet has frames (on a plain
picture only `Num +` is). The `Alt` keys are for keyboards without a numpad.

**File → New Animation...** starts one from scratch: type the frame size and how many frames -
`32x32 8`, add `@12` for 12 FPS - and you get a new document whose canvas is a sheet of that
many blank frames, as square as it fits. On a plain picture the ANIM menu greys out everything
that needs frames; only the ways in stay: Animation Panel, Add Frame, Add Blank Frame, Detect
Frames, Create Frames from Grid, Import PNG Sequence. The frame settings (Frame Grid, Preview
Shows Frame, Onion Skin Tint, Clip Strokes...) show unchecked there and come back once there are frames.

| Key | Action |
|-----|--------|
| `Num 1` / `Alt+Home` | First frame |
| `Num 4` / `Alt+,` | Previous frame (wraps to the last) |
| `Num 5` / `Alt+.` | Next frame (wraps to the first) |
| `Num 9` / `Alt+End` | Last frame |
| `Num Enter` / `Alt+/` | Play / stop (FPS, holds, loop mode); drawing is blocked while playing |
| `Num +` | Add a frame: a copy of the last one (on a plain picture: the picture becomes frame 1, frame 2 goes beside it) |
| `Shift+Num +` | Add a blank frame |
| `Num 0` | Lightbox on / off (below) |
| `Num *` | Lightbox panes: 3 → 5 → 7 |
| `Num 8` | X-sheet on / off: the lightbox's top band shows frames × layers (opens the lightbox from sheet view) |
| `Num /` | Onion skin on / off (in the lightbox) |
| `Num .` | Full-screen Preview: the frames playing over the whole window. Inside: `Space` / `Num Enter` play · pause, `←` / `→` step, `Home` / `End` first / last, click / drag the seek bar to scrub, `Wheel` zoom, double `M-Click` 100%, `M-Drag` pan, `Esc` / `Num .` close on the frame shown, `M` the modem preview, `H` hide / show the bar (nothing but the picture) |
| `Num .` (no frames, a plain picture) | The picture full screen (also View > PICTURE FULL SCREEN): `H` hide / show the bar, `Wheel` zoom, `M-Drag` pan, `Esc` / `Num .` close |
| `Num .` (no frames) | Modem Preview: text art, RIP and teletext layers or a 640 x 350 picture coming in at a modem's speed. Inside: `Space` play · pause, `←` / `→` one command, `Home` / `End`, `↑` / `↓` speed, `Z` compression, `L` loop, `W` whole, `C` code, `E` stop here and edit, `X` export, `M` back to the frames, `Wheel` zoom, `M-Drag` pan, `Esc` / `Num .` close |
| `Ctrl+Z` / `Ctrl+Y` | Every frame operation, frame size / gutter / margin and FPS / hold change is one undo step |

Main-row digits keep setting opacity; `Alt+Home` / `Alt+End` no longer flip.

**ANIM menu** (since the personas work it fits on one screen: the everyday items on top, the
rest in flyouts):

- **Top level:** Animation Panel · First / Previous / Next / Last Frame · Play · AnimPaint ·
  Soundtrack... (a WAV / OGG / MP3 / FLAC / MIDI that plays with the frames; see Soundtrack
  below) · Remove Soundtrack · Full-Screen Preview.
- **Frames ›** Add Frame · Add Blank Frame · Insert Frame Before / After · Duplicate Frame ·
  Delete Frame | Move Frame Earlier / Later · Reverse Frames | Copy Frames · Cut Frames ·
  Paste Frames as New · Paste Frames Over · Replace FG Color with BG in Frames.
- **Set Up ›** Frame Grid · Detect Frames (a sprite sheet without frames: finds the frame grid
  from the gaps between the sprites - frame size, gutter, margin - and slices it there) ·
  Create Frames from Grid · Import PNG Sequence... (pick any file of name_0001.png,
  name_0002.png ...: they all come in as frames, a repeated file as a held frame) |
  Reference Layer (the current layer: shown, left out of every export; `[R]` in the layers
  panel) · Layer Same on Every Frame (the current layer's drawing on every frame - draw in any
  frame and it lands on all of them; `[=]`) · Link Cells (the current layer: with frames
  selected, their cells all show the first selected frame's drawing; with one frame, it links
  to the frame before. Paint any linked cell and the others change with it; linked cells are
  hatched in sheet view and the X-sheet) · Unlink Cells (the selected frames' cells keep their
  pixels and stop following) · Hold for N Frames... (the current layer's drawing at the current
  frame shows for N frames - the cells it covers take that drawing, cells it lets go are blank)
  · Release Hold (that layer's drawing back to just its first frame; the rest go blank) | Tag Frames... (name the selected frames; see Tags below) ·
  Delete Tag · Frame Note... (the current frame's note; see Frame notes below) · Clear Frame
  Note.
- **View ›** Lightbox · Lightbox Panes 1 / 3 / 5 / 7 · X-Sheet · Big Frame + X-Sheet | Onion
  Skin · Onion Skin Red / Blue Tint · Preview Shows Frame | Clip Strokes to the Frame in the
  Lightbox · Clip Strokes to the Frame in Sheet View.
- **AnimBrush ›**, **Move Brush ›** - see AnimBrush and Move Brush below.
- **Clip Layer ›**, **Clip Lanes ›**, **Clip Sounds ›** - see Clip layers below (greyed with
  one frame).
- **Export ›** Animated GIF... (frames in loop order, holds, transparency, colour cycling) ·
  Animated PNG (APNG)... (exact delays, every alpha level) · PNG Sequence... (one PNG per tick
  at the FPS) · Sprite Sheet + Frame Data... (the sheet PNG + Aseprite-style JSON + a QB64 .bi
  of the frame rects) | BAS Player (DATA)... (a QB64 program that plays the frames, colour
  cycling along) · BAS Player + Sheet PNG... (the same, the frames cut out of a PNG beside
  it) | Export Scale 1× / 2× / 4×.

A marquee or wand selection inside the current frame moves with it to the next frame (same
place in the cell). (Also View → Frame Grid
and View → Panels → Animation Panel; every item is in the command palette.)

### Animation panel (View / ANIM → Animation Panel)
| Control | Action |
|---------|--------|
| `\|<` `<` `PLAY` `>` `>\|` | First / previous / play-stop / next / last frame |
| `ADD` `DUP` `INS` `DEL` | Add (a copy of the last; `Shift+click` = blank), duplicate, insert a blank after, delete the current frame |
| `-` / `+` on a row | Step frame W / H, gutter, margin, FPS, the current frame's hold. `Shift+click` = 10 at a time; hold the button to repeat (one undo step) |
| A row's number | Wheel = +/- 1 (`Shift` = 10) · drag up / down = step it · click = type it · middle click = back to its default (gutter / margin 0, FPS 15, hold 1, onion 1 / 1 / 40 %). Works on the onion BEFORE / AFTER / OPACITY rows too |
| `RE-SLICE` / `RESIZE` | What a frame size change does to a drawn sheet: the grid moves over the pixels, or the frames resize and each drawing stays in its frame (the canvas refits). Asked on the first change, then remembered for the document |
| `FWD` `REV` `PING` `ONCE` | Loop mode: forward, backward, ping-pong, play once |
| SCALE `1X` `2X` `4X` | The export scale (the lit one is current; same as ANIM → Export → Export Scale) |
| EXPORT `GIF` `APNG` `BAS` | Export an animated GIF / animated PNG / BAS player (ANIM → Export ...) |
| `LANES` (status row, when the current layer can have lanes) | The **LANES page**: every lane of the current layer (pixel, group or clip) with its value on this frame - in place of the frame rows; click again for them |
| LANES page `<KEY` `<` `>` `KEY>` | The previous / next frame with a key on any lane · the previous / next frame |
| LANES page: a lane's name / key button | Pick it (EASE and MOD follow; the bar left of it is the lane's colour) / add or remove the key on this frame (the button shows the key's ease shape) |
| LANES page: a lane's value | Click = type · drag up / down = scrub (`Shift` ×10) · wheel = ±1 (`Shift` ±10) · `M-Click` = its default. Each keys this frame, one undo step |
| LANES page `EASE` / `MOD` | The next ease for the picked lane's key here / the next modulator (`Shift`: back); AMOUNT / PERIOD: click to type |

The panel docks and floats like the other windows (drag its title bar; F11 hides it).

### Lightbox (ANIM → View → Lightbox, `Num 0`)
The **Animate** workspace (`Ctrl+Shift+W`, `anim`) opens it with onion skin, the frame grid and the Animation panel; leaving it puts your own view back.

The work area shows the frames instead of the sheet: a **strip** of frames along the top
(the current one outlined; it scrolls to keep it in view), the **transport bar**, and 1 / 3 / 5 / 7
**panes** (`Num *`) with the current frame in the middle and the frames before / after it
round it. **One pane** is the big frame: the current frame alone fills the area, zoomed and
panned like any pane (`Ctrl+wheel`, the Zoom tool) - for a large picture, or compositing in one
spot the way Deluxe Paint animates. **ANIM → View → Big Frame + X-Sheet** switches straight to one pane
with the X-sheet above it (again = back to 3 panes). You can draw in any pane: the one your stroke goes into (under the pointer) has a
thick magenta ring with a dashed edge (theme `ANIM_FRAME_DRAWING`). The frame keys, Play and frame operations work as in sheet view. A floating window
parked on the work area's left or right edge over the strip (a Color Mixer, say) moves the
lightbox over beside it.

| Transport bar | Action |
|---------------|--------|
| `\|<` `<` `PLAY` `>` `>\|` | First / previous / play-stop / next / last frame |
| `FWD` / `REV` / `PING` / `ONCE` | Click for a menu of the loop modes |
| time | Where the current frame comes up / the whole animation |
| `- FPS +` | Click `-` / `+` to step the FPS (`Shift+click` = 10), or wheel over it; each change undoes on its own |
| seek bar | Click or drag along it to scrub frames |
| `n/total` | Click and type: `5` goes to frame 5, `5/20` makes 20 frames and goes to 5, `/20` only sets the total. `Enter` applies, `Esc` cancels. A smaller total that would drop drawn frames asks first (`Enter` = drop, `Esc` = keep); always undoable |
| `+` | Add a frame (a copy of the last; `Shift+click` = blank) |

**Draw in any pane** with any tool: it paints that frame. A stroke stays inside its frame
(ANIM → View → Clip Strokes to the Frame in the Lightbox, on by default; turn it off to run over the
edge). ANIM → View → Clip Strokes to the Frame in Sheet View does the same on the sheet (off by
default). Zooming and panning stay with the sheet view.

| Strip | Action |
|-------|--------|
| Click a frame | Make it current (and the only one selected) |
| `Ctrl+click` | Add / remove a frame from the selection |
| `Shift+click` | Select the frames from the last one clicked to this one (`Ctrl+Shift` adds them) |
| Drag | Move the selected frames (or the frame dragged) to where you drop them - one undo step |
| Wheel | Scroll the strip (a tray: a row at a time); a frame change brings the current frame back into view |
| `Ctrl+Wheel` | Bigger / smaller cells (Settings → Panels → Lightbox Strip → Cell Size) |
| `R-Click` | The strip's menu: **Tray** (across, then down) or **Row** (across only), Fit Cells, Bigger / Smaller Cells |
| Drag the strip's bottom edge | Make the strip taller or shorter (the panes get the rest); the frames grow with it |
| Double-click the strip's bottom edge | Fit the cells again, and grow the strip until every frame shows (a row: every frame across) |

The strip is a **tray** by default, like an ice cube tray: it lays the frames across, then down
in rows, with the biggest cells that still show every frame. Cells shrink no smaller than
**Min Cell** (32 px; Settings → Panels → Lightbox Strip); past that, the strip scrolls a row at
a time. **Row** puts the frames in one row as tall as the strip, as before. While dragging frames
in a tray, move above or below the strip to scroll it a row.

With two or more frames selected, Play (`Num Enter`) plays just those (first to last).

**X-sheet** (`Num 8`, ANIM → View → X-Sheet, or the transport bar's `X-SHEET`): the strip becomes a
grid of frames across and layers down, top layer first as in the Layers panel. Each column is
one tick at the FPS, so a frame held 3 spans three columns; the header numbers the frames and
the bottom row gives each one's hold. A cell shows that layer's drawing in that frame, with a
line along the rest of its hold; a blank cell has nothing drawn. The current frame's column is
tinted, the current layer's row highlighted; hidden layers are dim, `R` marks a reference
layer, `=` a layer the same on every frame. Cells show what's drawn in them zoomed in, as the
Layers panel thumbnails do (Settings → Panels → Thumbnail Shows / Min Crop). A name too long
for its column ends in `~`; hover it for the whole name.

| X-sheet | Action |
|---------|--------|
| Click a cell | That frame and that layer become current (`Ctrl` / `Shift` select frames as in the strip) |
| Click a frame number or a hold | That frame (`Ctrl` / `Shift` as in the strip) |
| Click a layer name | That layer |
| `Ctrl` / `Shift` + click a layer name | Add it to / take it out of the layer selection - the Layers panel's own (shaded on both); `Ctrl` on a group adds it and every layer in it. `Ctrl+Shift+G` groups the selection, `Ctrl+Shift+U` ungroups the current group |
| Drag a layer name up / down | Its place in the stack, as in the Layers panel: a bar marks the gap, a frame round a group's row = into it. The row's top edge = above the group; beside one of its layers = in the group there. One undo step |
| Wheel | Scroll the frames; `Shift+Wheel` (or the wheel over the names) scrolls the layers when they don't all fit |
| Drag along the hold row | Change that frame's hold, one tick per column dragged (at least 1) |
| Drag a cell | Move its drawing to the cell you drop it on - another frame, another layer, or both; the drawing there is replaced. Hold `Ctrl` as you let go to copy it instead |
| Drag a frame number | Move the selected frames (or that one) to where you drop them, as in the strip |
| `Shift` + drag a cell (same row) | Link the cell you drop it on to the dragged cell's drawing (hatched; painting either changes both) |
| Drag a cell's **right end** | That layer's hold: the drawing shows for as many frames as you drag across (the cells it covers take it; this layer only - the HOLD row times every layer). Drag a held cell's end back to shorten it: the frames it lets go are blank. One undo step. A held drawing is one cell with a hold line |
| `R-Click` a cell | Hold for N Frames... · Release Hold · Link Cells · Unlink Cells · Layer Menu... |
| Drag the name column's right edge | Widen / narrow the layer names (double-click it: automatic) |
| Drag the X-sheet's bottom edge | More X-sheet, less panes or the other way (double-click it: automatic) |
| Drag the slider in the header's `LAYER` cell | Zoom the time line: left = every frame fits across, right = the default (a thumbnail per tick). Double-click it for the default. Shown only when the frames don't all fit |
| `Ctrl+Wheel` over the grid | Zoom the time line in / out around the frame under the pointer |
| `Ctrl+Shift+Wheel` | Layer rows' size: Text → Tiny → Small → Medium (thumbnails as in the Layers panel) |
| `R-Click` the header (frame numbers) | Zoom to Fit All Frames, Default Size, Zoom In / Out, Layer Rows: Text / Tiny / Small / Medium, Lane Thumbnails: Off / Keyframes / Every Frame (a laned layer's row: a thumbnail through the lanes at each key / each frame they change it) |
| `<` / `>` on the TAGS row | Go to the previous / next tag (selects its frames) |
| `R-Click` the TAGS row | Every tag listed at the top (with its frames): pick one to go to it; then Tag / Rename / Delete Tag and the frame notes |

Each drag is one undo step. Dragging past the left or right edge scrolls the grid.

The X-sheet is drawn to time: a frame is as wide as its hold, so a long animation with long holds
(60 frames held 24 ticks each) shows only a few frames at the default size. Zoom out with the
header's slider or `Ctrl+Wheel` to see them all; zoomed far out, a drawn cell shows as a bar
instead of a thumbnail. Settings → Panels → Lightbox Strip / X-Sheet → X-Sheet Rows sets the
size of the layer rows and the SOUND rows. In Text and Tiny rows a sound clip's name sits over its
waveform. In Small and Medium rows the name is on the first line, with a taller waveform under it.

**Opening an animated GIF** gives you its frames on a sheet: each frame as a browser shows it, the delays as the FPS and holds, looping as the GIF does. With Save .draw Beside Images off, Ctrl+S writes it back as an animated GIF.

**Opening a sprite sheet PNG with its frame data beside it** (`name.json` from Aseprite's Export Sprite Sheet, TexturePacker or DRAW's own Export Sprite Sheet) gives you its frames: a regular grid is sliced where it is, a packed atlas (trimmed or rotated sprites) is laid out again on a grid; durations become the FPS and holds, tags become tags. Without a .json, ANIM → Set Up → Detect Frames finds the grid.

**Opening an Aseprite file with two or more frames** does the same: every layer keeps its own cels, one per frame cell; the frame durations become the FPS and holds, Aseprite's tags become tags, and linked cels become linked cells. A tag over all the frames sets the loop (reverse or ping-pong).

**Tags** name a run of frames - "walk", "jump". Select the frames (strip or X-sheet), then
ANIM → Set Up → Tag Frames... and type a name (a name you already used moves that tag). Once a document
has tags, the X-sheet shows a TAGS row under HOLD: click a tag to select its frames, then Play
plays just that tag, and Export Animated GIF / APNG / PNG Sequence / BAS Player write just its
frames. The sprite sheet export keeps every frame and lists the tags in its JSON and .bi. With a
tag selected, Tag Frames... renames it; ANIM → Set Up → Delete Tag removes it. Tags move with their
frames when you add, delete or move frames, and are saved with the document.

**Frame notes** are a line of text per frame - "foot down", "ka-" - like the action column of a
paper X-sheet. ANIM → Set Up → Frame Note... writes the current frame's note; once any frame has one, the
X-sheet shows a NOTES row (each note runs from its frame to the next note). Click a note to go to
its frame (the full note shows on the status bar); double-click anywhere on the row to write or
change that frame's note. ANIM → Set Up → Clear Frame Note removes the selected frames' notes. Notes move
with their frames and are saved with the document.

**Soundtrack**: ANIM → Soundtrack... picks a sound (WAV, OGG, MP3, FLAC, MIDI ...) that plays with
the frames. Each frame starts at its place in the sound (the frames before it, their holds, at
the FPS), so playing from any frame plays the sound from there, and the loop back to frame 1
starts it again. Stepping frames while stopped plays just that frame's bit of the sound (a
scrub), as do the full-screen preview's steps. The X-sheet shows a SOUND row with the waveform
under the frames it plays over (24-bit WAVs too: DRAW reads those itself); click it to go to a frame and hear it. The soundtrack is saved
with the document (by its path; a sound moved along with the document is found beside it), and
Export BAS Player copies it beside the program as NAME-sound.EXT and plays it in step. ANIM →
Remove Soundtrack takes it off (one undo step). The volume is `ANIM_SOUND_VOLUME` in DRAW.cfg
(0-100).

**Sound clips and tracks**: the soundtrack can be several sounds on up to 4 tracks (SOUND 1-4
rows on the X-sheet), mixed as they play. ANIM → Soundtrack... with sound already there adds the
picked files on a new track from the current frame; pick several files at once and they go one
after another. On a SOUND row: click a clip to pick it (outlined; the rows now have the keys) and
drag it to move it - it snaps to frame starts (Shift = anywhere), and dragging it onto another
SOUND row puts it on that track. **Ctrl+C / Ctrl+X / Delete** copy / cut / delete the picked
clip, or, with several frames selected (Shift+click), just that span of the track's sound - the
sound after it stays where it is. **Ctrl+V** pastes at the current frame, over what is there.
**Esc** or a click elsewhere gives the keys back. Right-click a SOUND row for Add Sound Here... ·
Add Sound on a New Track... · Copy / Cut / Paste Here / Delete · Split Here · Remove Soundtrack.
Every change is one undo step. Hover a clip for its file and times. Export BAS Player writes the
mix beside the program as NAME-sound.wav (a single sound that plays from frame 1 to its end is
still copied as it is).

**Dropping sound files, empty tracks**: every animation's X-sheet has a SOUND row; an empty one
says "drop a sound file here, or right-click" and is silence (nothing is played, saved or
exported). Drop a sound file (wav, ogg, mp3, flac, mid, mod, xm, it, s3m) from your file manager
onto a SOUND row and it goes on that track from the frame under the pointer; dropped anywhere
else it goes on a new track from the current frame. Right-click a SOUND row → **Add Empty Track**
for another silent row to drop or paste onto (up to 4), **Remove Track** to take one away with its
clips (the tracks under it move up). Each drop / removal is one undo step.

**COPY / PASTE / CUT** (the transport bar, or the ANIM menu): COPY puts the selected frames
(or the current one) on the clipboard; PASTE inserts them as new frames after the selection;
`Shift`+PASTE pastes over the frames from the first selected one (adding frames past the end);
CUT copies then deletes them. Each is one undo step, the pasted frames end up selected, and
another DRAW window can paste them too. Elsewhere in the lightbox a click only works the
transport bar.

**Onion skin** (`Num /`, ANIM → View → Onion Skin, on by default): the current pane shows the frames
before it (red) and after it (blue) faintly over its picture, so you can draw the in-between.
Only what differs from the current frame shows - a solid background stays clear. Set how many
frames each side (BEFORE / AFTER, 0-5) and how strong (OPACITY) in the Animation panel; ANIM →
Onion Skin Red / Blue Tint shows them in their own colours instead. Hidden while playing.

**Apply to the selected frames** (in the lightbox): with frames selected in the strip (or just
the current one), Flip (`Home` / `End`), Rotate (`>` / `<`, square frames), the IMAGE / EFFECTS
adjustments and Remap to Palette change only those frames, each frame flipped / turned in its own
cell. The Move tool dragged in a pane moves the drawing of every selected frame. ANIM → Frames → Replace
FG Color with BG in Frames swaps a colour in them (sheet view too). Each is one undo step.

**The current frame is the canvas** (in the lightbox): Layer → Align / Distribute line the
drawing up with its frame's edges (each selected frame on its own); with several layers selected
they line up with each other inside the frame. Smart guides snap to the frame's edges and centre
and to the other layers' drawing in that frame - also while the Move tool drags in a pane. The
Transform tool takes only the current frame's drawing and keeps the result inside that frame. Select
All (`Ctrl+A`) selects the current frame, and Invert Selection stays inside it. Copy / Cut / Copy
Merged with nothing selected take only the current frame; Paste floats on the current layer, at the
same spot in the current frame (and stays inside it). Symmetry mirrors about the centre of the frame you draw in. A dropped or imported image is
sized against the frame and placed in it; what spills past the frame's edges is cut off. Scale
2x / -50% (`PgUp` / `PgDn`) and 2x H / 2x V (`Ctrl+Home` / `Ctrl+End`) with nothing selected scale
each selected frame about its own centre (cut off at its edges). Fill, global fill and the Magic Wand stop
at the edges of the frame you click in. Select From Current Layer / Selected Layers take only the
current frame's pixels; a marquee stops at the edges of the frame the drag began in; a moved
selection or paste is cut off at the frame's edges when it lands (with clip to frame on). New
Text Layer starts at the frame's centre, and text wraps at the frame's right edge. Centred
effects (Twirl, Pinch / Bulge, Kaleidoscope, Lens Flare, Backlight, Ripples, Grid, Lightning,
the typed blurs) work on each selected frame as its own picture, centred on it; their preview
shows the current frame. A fill with a drawer gradient, and drawer image paint, span the frame
painted in. Edit → Paste in Place puts what was copied in one frame at the same spot in the
current frame. The Pixel Analyzer looks at the current frame; AI New Layer defaults to the
frame's size and place; a new reference image fits the frame. Crop Canvas is refused (it would cut
every frame) - change the frame size with RESIZE in the Animation panel.

### AnimBrush (ANIM → AnimBrush)

An AnimBrush is a custom brush with one picture (a **cel**) per frame - pick up a walk cycle
and paint with it.

| Trigger | Action |
|---------|--------|
| ANIM → AnimBrush → **Pick Up** | Select an area inside a frame first. Takes that same spot from each frame's cell on the **current layer** (gutters and margins skipped) and makes the cels; the tool becomes the Brush. Frames: the ones selected in the strip / X-sheet (a clicked tag selects its span - the brush is then named after the tag), else every frame |
| Hold `B` + make a selection (any selection tool) | Picks it up as you finish the selection: an AnimBrush when the picture has 2+ frames (as Pick Up), else a plain brush (as `Ctrl+B`); the tool becomes the Brush. A tap of `B` with a selection tool still switches to the Brush (on release). The key follows the Brush tool's binding |
| ANIM → AnimBrush → **Pick Up Merged** | The same from every visible layer |
| ANIM → AnimBrush → **Load…** | An AnimBrush from an animated GIF / APNG, a PNG or .draw with frames, or a strip (a row / column of squares); cels cropped to what is drawn. Dropping such a file on a Drawer bin puts it in that bin |
| `Ctrl+B` (with an AnimBrush) | Drops it, cels and all. `Ctrl+B` over a selection is always a plain one-picture brush |
| `Alt+]` / `Alt+[` | Next / previous cel |
| `Alt+\` | Back to cel 1 (following the frame: the current frame gets cel 1) |
| ANIM → AnimBrush → **Step: Cel Follows Frame** (default) | A stamp on frame f uses that frame's cel: stamp the same spot on each frame and it plays. The frame you picked up from gets cel 1 |
| ANIM → AnimBrush → **Step: Next Cel Each Click** | Each press uses the next cel (Deluxe Paint). A picture without frames always steps this way |
| ANIM → AnimBrush → **Step: Every Frame at Once** | One press stamps every frame with its own cel, each cut at its cell's edge - one undo step |
| ANIM → AnimBrush → **Order: Forward / Reverse / Ping-Pong / Once** | How the cels run (Once holds the last cel) |
| `>` / `<`, `Ctrl+Home` / `Ctrl+End`, `Shift+O` (with an AnimBrush) | Rotate 90° / Scale 2x / Outline change **every** cel; Flip (`Home` / `End`), Scale (`PgUp` / `PgDn`) and Recolor (`F9`) apply to whichever cel a stamp uses |
| `E` Eraser (with an AnimBrush) | Erases each frame's own cel shape; with Every Frame at Once, the whole animation in one press |
| `Shift`+click a Drawer bin (with an AnimBrush) | Stores every cel; the bin shows a film-strip badge with the cel count and plays while hovered (the Preview's Quick Look too). Click the bin: the AnimBrush comes back. Saved in .dset and .draw |

Which frames: the frames selected in the strip (two or more, Ctrl+click), else from the frame
the selection is in to the last. The selection's shape (ellipse, lasso, magic wand) is kept in
every cel, and the BG color is clear, as with `Ctrl+B`. Between presses the brush under the
pointer is the cel the next stamp uses; the status bar reads e.g. `ANIMBRUSH 3/8 FOLLOWS FRAME`
(that cel / how many, the step mode, the order when it is not forward). Pattern / Gradient Mode put the AnimBrush away with
the custom brush and Color Mode brings it back with its cels.

### Move Brush (ANIM → Move Brush)

Stamps the brush once per frame along a path you drag - a ball that rolls across the frames, a
bird that flies through them. Works with a plain brush or an AnimBrush.

| Shortcut / Menu | Action |
| --- | --- |
| ANIM → Move Brush → **Start** | Turns the mode on (needs frames and a brush; Start again cancels). The status bar reads `MOVE BRUSH` |
| Drag on the canvas (in the mode) | Sets the path, from the press to the release, in the frame you drag in (a lightbox pane works too). A ghost of every stamp shows along it, with a dot for each frame. Drag again to redo it. No tool draws while the mode is on |
| `Enter` / ANIM → Move Brush → **Apply** | Stamps the brush once in each frame of the range, each in its own cell at the same spot relative to the cell: the first frame at the start of the path, the last at its end. One undo step |
| `Esc` / ANIM → Move Brush → **Cancel** | Leaves the mode; nothing is stamped |
| ANIM → Move Brush → **Ease: None / In / Out / In-Out** | How the stamps are spaced: evenly, slow then fast, fast then slow, slow at both ends |
| ANIM → Move Brush → **Next Cel Every Frame / 2 / 3 / 4** | An AnimBrush moves on one cel each frame, or every 2, 3 or 4 frames (in its order) |
| ANIM → Move Brush → **Apply as Clip** | Instead of stamping: a clip layer that plays the brush over the move's frames, the move in its keyframe lanes (straight path = two keys with the ease, drawn = a key per frame; size / opacity / tint / turn Z too). One undo step |

Which frames: the frames selected in the strip (two or more, Ctrl+click), else from the frame
the path is in for FRAMES frames (through the last by default). Every command is in the command
palette too ("Move Brush: ...").

**The move's settings** (DPaint's Move requester). While the mode is on, the Animation panel
(it opens if it is shut, and shuts again after) shows the move instead of the frame rows. Each
number is a box: drag it up / down, wheel over it (`Shift` = 10 steps), click it to type a
number, middle-click it for its default.

| Row | What it does over the move (from the first frame to the last, with the ease) |
| --- | --- |
| **PATH** LINE / DRAWN / LIVE | A straight drag; the shape you drag (the stamps spaced along it); a live stroke (AnimPaint, below) |
| **FRAMES** from / count | The first frame and how many (`*` = through the last). The strip's selection sets them |
| **MOVE XYZ** | X / Y: where the straight path ends, from its start (typing one with no path puts the path in the middle of the frame, so a move needs no drag). Z: away (+) or toward you (-) with perspective - it shrinks and heads for the middle of the frame |
| **TURN XYZ** | Degrees: X and Y tilt the brush in 3D (foreshortened; the back shows mirrored), Z spins it flat. 360 = once round |
| **SIZE %** start / end | Grows or shrinks it (100 = as it is) |
| **OPACITY** start / end | Fades it in or out |
| **TINT %** start / end | Toward the FG colour (100 = all FG) |
| **CEL EVERY** | An AnimBrush's next cel every N frames |
| NONE / IN / OUT / BOTH | The ease, for all of the above |
| PLAY / RESET / STAMP / ESC | Play the ghost one step at a time / no Z, turn, size, opacity or tint / `Enter` / `Esc` |

### AnimPaint (ANIM → AnimPaint)

Paint across the frames in real time: press, drag, let go, and each frame gets the brush where
the pointer was at that frame's time (the animation's FPS and each frame's hold), starting at the
frame you press in. It is Move Brush with the LIVE path, so the size / turn / opacity / tint
settings apply too. The stroke is stamped when you let go (one undo step) and AnimPaint stays on
for the next one; `Esc` (or the menu item again) stops it.

### Clip layers (ANIM → Clip Layer / Clip Lanes / Clip Sounds)

A clip layer keeps the AnimBrush and plays it across the frames, so its timing and place can
change at any time (stamps are just pixels). Every change is one undo step.

| Keys / item | Action |
|-------------|--------|
| ANIM → Clip Layer → **Place AnimBrush as Clip**, then `L-Click` a frame | A new layer above the current one (`[C]` at the right of its row): cel 1 in the frame you click, where you click, to the last frame. Opens the Animation panel on the clip rows |
| `Esc` / `R-Click` before the click | Cancel placing |
| ANIM → Clip Layer → **Mode: Loop / Ping-Pong / Once / Hold / Reverse** | Round and round / back and forth / once, then nothing / once, then stays on the last cel / backwards |
| ANIM → Clip Layer → **Flip X / Flip Y**, `Image → Flip Horizontal / Vertical` | Mirror every cel |
| ANIM → Clip Layer → **Bake Clip to Pixels** (or the layer's right-click menu, or BAKE) | A normal layer with the pixels it shows; `Ctrl+Z` brings the clip back |
| `V` + `L-Drag` in a lightbox pane | Move the clip (every frame) |
| `Arrows` with the Move tool (lightbox) | Nudge the clip 1 px |
| ANIM → Clip Layer → **Make Clip from Selected Frames** | The selection (in the selected frames, or all) becomes a clip; the pixels are cut, so the frames look the same |
| Drop an animated GIF / APNG on the canvas | A clip from the frame under the pointer |
| ANIM → Clip Layer → **Update Clip from Bin / from AnimBrush** | New cels from the Drawer bin it came from / the current AnimBrush (every clip on the same source) |
| ANIM → Clip Layer → **Edit Clip Cels** | A layer "Cels of …" with cel k on frame k; paint, then **Apply Cel Edits** (every clip on the source, one undo step) or **Discard Cel Edits** |
| ANIM → Clip Layer → **Clip Sources...** / **Remove Unused Clip Sources** | List every source and its layers / clear the unused ones |
| ANIM → Clip Sounds → **Sound on This Cel... / When the Clip Starts... / Each Time the Clip Starts Over...** | Add a sound to the clip's source; **Remove the Clip's Sounds** clears them |
| `L-Drag` an end / the middle of a clip's X-sheet bar | Change IN / OUT, or slide the clip |
| `L-Drag` a diamond on a clip's X-sheet **LANES** row | Move every lane's key on that frame to another frame (one undo step) |
| `Click` the ▸ before a layer's X-sheet name (a clip, a pixel layer or a group; dim = no lanes yet) | Open its **lane rows**: one per lane in use (X, Y, SCALE X, ROTATE, OPACITY ...), each plotting the value along the frames with its eases (LINEAR straight, EASE IN / OUT / IN-OUT curved, HOLD a step; with a modulator the line is keys + wave, the bare keys faint under it, a wave icon right of each key it starts from, envelope phases as dots), the value now at the right of the name; then **+ LANE**. ▾ closes them (on a clip, the LANES row again). On a pixel layer / group the lanes are non-destructive (the pixels never change; the canvas, lightbox, playback and every export show each frame through them, clipped to the frame); a group's lanes move every layer in it. Field guide: `docs/XSHEET-HOLDS-AND-LANES.md` |
| `L-Drag` a key on a lane row | Along the row = its frame, up / down = its value (`Shift`: only the way you moved most); the canvas follows; one undo step |
| `Dbl-Click` a lane row | Between keys: a key at the value the curve has there · on a key: type its value |
| `L-Drag` empty space on the lane rows (crosshair) | A box over frames × lane rows (across layers): the keys inside selected · `Click` empty lane space / `Esc` clears it (no undo step) |
| `L-Drag` inside the key box (move pointer) | Move the selected keys in time, every lane at once (keys landed on are replaced; clamped to the layer's frames) · `Alt` while dragging = a copy · one undo step |
| `Ctrl+C` / `Ctrl+X` / `Delete` with a key box | Copy (a key baked at each edge: "what you see") / cut / delete its keys - one undo step (ANIM → Copy / Cut / Delete Keys) |
| `Ctrl+V` after copying keys | Paste them at the current frame: from one layer into the **current** layer's lanes of the same kind (X → X), from several each back to its own layer; the pasted stretch selected (ANIM → Paste Keys). A picture copy makes `Ctrl+V` paste pixels again |
| `R-Click` a **NOISE** key | Also **From This Key: Frozen Grain** (checked: the grain holds to the next key; else a new grain every frame) |
| `R-Click` the **BLEND** row | The blend modes (the one on this frame checked): pick one to key it here, held to the next key · Delete Key · Remove Lane |
| `R-Click` a lane row | On a key: Value... · Hold / Linear / Ease In / Ease Out / Ease In-Out (from this key to the next) · Delete Key. Elsewhere: Add Key Here · Key Here at Value... Then the modulator (No Modulator / LFO Sine / Triangle / Square / Saw / Noise; with one on, Modulator Amount... / Modulator Period... / Modulator Envelope... (A D S R), Add Frequency Lane / Add Amplitude Lane (a ~FREQ / ~AMP row: the period / amount keyed over time; its own menu is Remove Lane), and on a key From This Key: Modulator On / One Cycle (One-Shot) / Restart the Wave), Tint Color = FG Color (TINT), Edit in Animation Panel (clips), Remove Lane |
| `Click` **+ LANE** | Add a lane (a key at the current frame at its value now); VOLUME / PAN only when the clip has sounds; TINT on a pixel layer / group starts toward the FG colour; BLEND on a pixel layer starts at its own mode; the effect lanes (BLUR / PIXELATE / INVERT / NOISE) are listed after a divider |
| Hover the lanes arrow, a key, or a cell's right end | A tip: what it is (the key's lane, value, frame and ease; the held run) and what dragging does |
| Move tool (`V`) drag / arrow keys on a clip with X / Y keys | Key X / Y on the current frame (without X / Y keys: move the whole clip) |
| `Click` the record dot (X-sheet row after the lock; Layers panel left of the opacity bar, animations only) | **Arm** the layer for recording (red) / disarm. Purple = not armed but keyed; a faint ring = neither. Also the layer's right-click menu (Layers panel / X-sheet cell) **ARM FOR RECORDING**, ANIM → Set Up → **Arm Layer for Recording / Disarm All Layers** |
| On an **armed** layer: Move drag / arrow nudges · Transform Scale / Rotate commit · `Home` / `End` flip · opacity bar / slider / wheel / `1`-`0` / X-sheet opacity box | Key X / Y · X / Y / SCALE / ROTATE · a negated SCALE X / Y · OPACITY on the current frame - the pixels never change; one undo step per gesture; the changed lane shows a purple dot and its curve moves live |
| **Transform widget** (armed layer, the current lightbox pane): drag a corner / an edge middle / the knob / the crosshair / inside | Scale W + H (`Shift` uniform) / W or H / rotate (`Shift` 15°; `Ctrl` the angle snap: Snap Degrees or Pixel Art Angles) / move the pivot / move. Past the other side = flip. Tip: value on hover, old → new while dragging; one undo step |
| Widget bar: OPACITY / TINT slider, its number | Drag / click to type |
| Widget bar: TINT chip | `Shift+Click` = tint colour = FG now · `Click` = the tint follows the FG colour (Color Mixer opens; red ring; click again to stop) |
| `Ctrl+Alt+Shift+Wheel` / `Ctrl+Alt+Shift+M-Click` over the widget | Fade it / back to its default opacity (Settings → Animation); elsewhere the grid fade as before |
| `Ctrl+Alt+Shift+Wheel` / `Ctrl+Alt+Shift+M-Click` over the X-sheet | Its contrast: grid, guides, dotted lines and faint marks stronger / softer · back to the theme as is (saved; Settings → Animation → X-Sheet Contrast) |
| Lane keys' shapes | ◆ linear · `[>` ease in · `<]` ease out · ● ease in-out · ■ hold |
| ANIM → Set Up → **Animation Settings...** (Edit → Settings → ANIMATION) | X-sheet default zoom Show All Frames · X-sheet contrast · transform widget opacity · lane line thickness (1-4 px) · each lane's colour |
| ANIM → Clip Lanes → **Clear This Lane / Clear All Lanes / Copy Lanes / Paste Lanes / Tint Toward the Foreground Colour** | Lane housekeeping; the tint colour is what the TINT lane goes toward |

Animation panel, while a clip layer is current (in place of the frame rows; the
`|< < PLAY > >|` row stays): **LOOP PING ONCE HOLD REV** chips; **IN / OUT** (OUT `END` = to the
last frame), **CEL / EVERY** (the first cel, a new cel every N frames), **X / Y** (in the cell)
boxes - drag, wheel, click to type, `M-Click` = default; **FLIP X / FLIP Y / BAKE**. Painting,
Cut, Paste, Clear, Scale, Rotate, Transform, Effects and Merge Down onto a clip layer are refused
(status bar). Frame ops leave it in place and move its IN / OUT with the frames. Below them:
**SOURCE** `<` `>` (previous / next source) **RENAME LAYERS** (select the layers on it);
**SOUND** `CEL START LOOP` (add a sound) and the sound list `<` `>` `X` (step / remove).
Bake asks whether to keep the clip's sounds (`Enter` Yes / `Esc` No). Then the keyframe lanes:
**LANE** `<` `>` (X, Y, SCALE X / Y, ROTATE, OPACITY, TINT, PIVOT X / Y, VOLUME, PAN) and its
value box - changing it keys the current frame; **KEYS** `KEY` `DEL` and the ease chip
(LINEAR IN OUT IN-OUT HOLD); **MOD** chip (OFF SINE TRI SQUARE SAW NOISE) with AMOUNT,
PERIOD, PHASE / SEED. Actions 2620-2658; Move Brush → Apply as Clip 2594.

---

## Audio · Music

| Keys | Action |
|------|--------|
| `}` | Next track |
| `{` | Previous track |
| `*` | Play a random track |

Everything else is in the **Audio** menu: Sound FX toggle/volume/mute, Music toggle/volume/mute, Seasonal Music + the SEASONS playlist, Random Track (per format), Explore Music, Audio Settings..., Now Playing. A click on the holiday emoji left of **Audio** in the menu bar turns seasonal music on / off. MIDI plays via OPL3 FM or a custom `.sf2` (Settings → Audio → MIDI Soundfont).

---

## Drag & Drop · Image Import

**Where you drop decides what happens.** Each target's result is a setting: **Settings → General → Drag + Drop** (`[DRAG_DROP]` in `DRAW.cfg`).

| Drop target | Default result | Other choices |
|-------------|----------------|---------------|
| Canvas | **Floating selection on the current layer**: the Move tool holds it; drag it into place, `Enter` commits (one undo step), `Esc` cancels | New layer from file · Open file in current window · Open file in new window |
| Layer panel | **New layer from file** | Floating selection on the current layer |
| Brush bin (drawer) | **Append to free bin**: the bin under the pointer if it is empty, else the first free one (a new page if all are full) | Import to dropped bin: replaces the brush in the bin under the pointer |
| Menu bar | **Open file in new window** | Open file in current window |

`Shift` while dropping centres a placed picture on the canvas (else top-left). A picture larger than the canvas floats as it is, or (new layer) opens the interactive **Image Import** flow. Whatever the setting: a sound goes to the X-sheet, a `.drawlayer` becomes a new layer, and a project (`.draw`, Aseprite, ILBM, ANSI) opens in this window instead of being placed. Opening in the current window asks to save unsaved changes first.

**Image Import controls:** `Drag` placement marquee · `Shift+corner` constrained resize · `Wheel` zoom · `Arrows` move box 1px · `Shift+Arrows` 10px · `Ctrl+Arrows` resize · `Alt+Arrows` pan crop · `R-Drag` pan crop · `>`/`<` rotate · `Home`/`End` flip · `Enter` apply · `Esc` cancel.

---

## Menu Bar · Command Palette

### Menu bar
`Alt` (tap) open/close · `Ctrl+F11` toggle · `←`/`→` navigate menus (`→` also goes into a second menu, `←` / `Esc` come back) · `↑`/`↓` items · `A`-`Z` `0`-`9` the next row that starts with it · `Enter` execute · `Esc` close. The same keys work in every right-click menu, the palette list, the Swatches menus and the Color Picker's. Each item shows its hotkey. A box is on or off, and clicking it leaves the menu open; a round mark is the one in use. A second menu (`▶`: the menu bar's, a layer's, the palette strip's size menu, the Text bar's font folders) has an invisible half row above its first item and below its last: slipping onto it keeps the flyout open but selects nothing, and a click there does nothing.

### Command Palette (`?`)
Type to filter (subsequence/fuzzy) · `↑`/`↓` navigate · `Enter` execute · `Esc` close · `Backspace` delete char. **Smart case:** a lowercase query is case-insensitive; an ALL-CAPS query is a case-sensitive acronym match (e.g. `TDF` → the one TheDraw command).

---

## Mouse Reference

### Canvas (general)
| Trigger | Action |
|---------|--------|
| `L-Click`/`Drag` | Draw/select with FG (tool-dependent) |
| `R-Click` | Draw with BG (Brush/Dot/Line/Rect/Ellipse/Fill/Spray) |
| `M-Click + Drag` | Pan |
| `Dbl M-Click` | Reset zoom & pan |
| `Wheel` | Zoom |
| `Space + L-Drag` | Pan |
| `Ctrl+L-Click` | Set symmetry center |

### Rebindable mouse controls (Customize Controls)
Open **Customize Controls** (command palette → "customize controls") and look under
the **MOUSE** category. These rows can be reassigned with **SET** → press the button, then **OK**
(the defaults above are what ships):

| Row | Default | Notes |
|-----|---------|-------|
| Paint with foreground color | `Left Button` | swap with BG to paint FG on the right |
| Paint with background color | `Right Button` | |
| Pan the canvas (drag) | `Middle Button` | whole pan drag follows the rebind |
| Undo (mouse back button) | `Button 4 (Back)` | any button → any action. Over the Browser (and in Open / Save dialogs): back through the folders visited |
| Redo (mouse forward button) | `Button 5 (Fwd)` | over the Browser / file dialogs: forward |
| Canvas: Wheel tilt right - brush size increase | `Wheel Tilt Right` | horizontal wheel tilt (see below) |
| Canvas: Wheel tilt left - brush size decrease | `Wheel Tilt Left` | |

Extra buttons (back/forward and beyond, up to 8) are sampled from your device and can
drive **any** action. Overrides persist in `DRAW.bindings` separately from keyboard
overrides, so an action can keep both a key and a mouse trigger. **RESET ALL** restores
every default.

**Horizontal wheel tilt** (mice with a tilt wheel): tilting the wheel left/right adjusts
brush size by default, and is fully rebindable — **SET** on a tilt row, then *tilt the
wheel* to capture the direction. DRAW reads the tilt from `_WHEEL(4)` on a typical mouse;
if yours differs, set `MOUSE_TILT_WHEEL` (see `--options-list`) to the right wheel index
(`0` disables tilt). *(Vertical-wheel zoom / brush-size and Alt-pick / Ctrl-symmetry
rebinding are not yet exposed.)*

### Per-tool (canvas)
| Tool | Mouse |
|------|-------|
| Zoom | L-Click in · **R-Click out** · `Alt`+L-Click out (if your WM doesn't grab Alt+click) · L-Drag zoom-to-region |
| Picker | L/R-Click pick FG/BG · `Alt`+L/R-Click temporary pick (returns tool on Alt release) |
| Dot | `Shift`+R-Click line from last point |
| Marquee | drag handles resize · drag inside move · `Shift`/`Alt`/`Shift+Alt`+Drag add/subtract/intersect |
| Move | drag handles scale · drag inside move · `Shift`+Click pick topmost layer |
| Bezier | Click corner anchor · Click+Drag smooth anchor · `Backspace` remove last · `Enter` commit · `Esc` cancel · `H` handles |

*(Layer panel, palette, drawer, preview, browser, toolbar mouse: see their sections above.)*

### Toolbar button extras
Text: L=VGA, R=Tiny5, M=load custom font. Open: L=open project, R=import image. Pan: M/Dbl-Click resets zoom+pan. Dot: Dbl-L-Click clears custom brush.

---

## Hold-Key Chords

Hold a **non-modifier** key, then click/press/drag. Easy to miss:

| Hold | + Action | Effect |
|------|----------|--------|
| `F` | L/R-Click | Global fill (contiguous) with FG / BG across all visible layers |
| `Shift+F` | L/R-Click | Replace-all global fill (FG / BG) |
| `W` or `G` (Fill tool) | L/R-Click | The same global fill (`Shift` = replace-all); a `W` tap with the Fill tool still picks the Magic Wand, on release |
| `E` | Click | Flood-erase contiguous pixels to transparent |
| `E` | (as a tool) | Hold to erase, release to restore previous tool |
| `W` | Click | Magic-wand from merged canvas |
| `G` | Arrow | Resize grid width/height independently |
| `L` | 0–9 | Smart-Shape 3D light intensity preset |
| `R` | Click | Picker samples the reference image |
| `Space` | Drag | Pan (any tool); or reposition a shape / Smart Shape / selection while making it |

---

## Workspaces · Capture · Annotate

| Keys | Action |
|------|--------|
| `Ctrl+Shift+W` | Workspace switcher (type `ann` + `Enter`) |
| `Shift+F11` (in a workspace) | Show what the workspace hid / hide it again (`F11` hides / restores all UI, as everywhere) |
| `Ctrl+Shift+P` | Capture Screen |
| Region picker: `Drag` / `Enter` / dbl-click / `Space` / `Esc` / `Arrows` | Box / use it / use it / whole screen / cancel / nudge (`Shift` = 10) |

**Annotate workspace keys** (only while Annotate is active; also Tools → Annotate):

| Keys | Action |
|------|--------|
| `R` / `Shift+R` | Rectangle / filled |
| `O` | Ellipse |
| `L` | Line |
| `A` | Arrow (line with a sticky arrowhead) |
| `T` | Text |
| `H` | Highlighter (yellow brush on a "Highlight" layer at 45% opacity) |
| `X` | Redact — drag a box, pixelated on release |
| `N` / `Shift+N` | Numbered callout (click) / restart at 1 |
| `C` / `V` | Crop / Move |
| `Ctrl+C` | Copy the selection or the whole picture |
| `Ctrl+S` | Quick save PNG (no dialog) |
| `Ctrl+Enter` | Done — save, copy, back to the previous document + workspace (a cold `DRAW --capture` launch closes DRAW instead) |

A workspace's `[KEYS]` can remap any of these; menus and the command palette show the active workspace's keys.

### Workflow buttons (a panel of their own)

A panel of labelled buttons, one per workspace - by default docked above the
toolbox, at its width. Default: **SPRITE · ANIMATE · SCENE · ANNOTATE**. It
docks, floats and scales like any panel; one button wide, each button shows
only its workspace's first letter (its tooltip names the workspace and its hotkey).

| Input | Action |
|-------|--------|
| `L-Click` a button | Switch to that workspace (the button lights) |
| `L-Click` the lit button | Back to Default |
| `R-Click` a button | Pick its workspace · Add a Button · Move Left / Right · Remove This Button · Hide Workflow Buttons · Float / Dock Back · Scale |
| `R-Click` between the buttons (or its handle) | The panel's menu: move to an edge, float, collapse, Scale |
| View → Workflow Buttons | Show / hide the panel |
| Command palette: Workflow Button 1–8 | Press button N (actions 2661–2668; 2660 = show / hide) |

The list is global (`WORKFLOW_BUTTONS` in DRAW.cfg, `WORKFLOW_BAR` shows it); a button's label
is the workspace's `SHORT=` name. **Sprite** = one sprite: Preview + Animation panel + Drawer,
frame grid, Preview Shows Frame, Brush, no EFFECTS / AUDIO menus. **Scene** = a scene: Big
Frame + X-sheet, Animation panel + Drawer, Move tool, every menu.

---

## Command Line

```bash
./DRAW.run project.draw            # open a project
./DRAW.run image.png               # load an image (import flow if larger than canvas)
./DRAW.run --config DRAW.linux.cfg # specific config (-c)
./DRAW.run --config-upgrade        # reconcile cfg with new defaults
./DRAW.run --reset-defaults        # restore factory cfg
./DRAW.run --options-list          # print every config option + default, then exit
./DRAW.run --option KEY=VALUE      # override any config key for this run (repeatable; never saved)
./DRAW.run --workspace annotate    # start in a workspace for this run
./DRAW.run --workspaces            # list workspaces, then exit
./DRAW.run logo.svg --export x.png # open vector art (.svg .rip), write .svg .pdf .eps .rip too
./DRAW.run --export-slices DIR     # every slice of the document, in its own format
./DRAW.run --thumbnail IN OUT.png  # one small picture, no window (--size N, default 256)
./DRAW.run --capture               # capture the screen (hands off to a running DRAW)
```

Config priority: `--config` > OS-specific (`DRAW.macOS/linux/windows.cfg`) > `DRAW.cfg`.

---

## Pixel Art Analyzer

In the Pixel Art Analyzer's window (Image → Pixel Art Analyzer):

| Keys | Action |
|------|--------|
| `↑` / `↓`, `PgUp` / `PgDn`, `Home` / `End` | Go through what it found |
| `Enter`, double-click a row | GO THERE: close, the canvas at that place |
| `1`–`8` | A kind on / off (jaggies / islands / banding / fat pixels / dithering / contrast / values / noise) |
| `0` / `9` | All kinds / none |
| `[` / `]` | How sure it must be, − / + |
| `Space` | The marks on / off |
| `G` | The picture in grey |
| Wheel, drag on the picture | Zoom, move |
| `Esc` | Close |

------|--------|
| `Esc` | Close |
| `Space` | Toggle overlay |
| `G` | Toggle grayscale |
| `1`–`8` | Toggle individual detectors (jaggies / islands / banding / fat-pixels / dithering / contrast / value / noise) |
| `0` / `9` | All detectors on / off |
| `[` / `]` | Confidence threshold − / + |
| `A` | Re-analyze |
| `Ctrl+=` / `Ctrl+-` / `Ctrl+0` | Zoom in / out / reset |

---

## Appendix: internal behaviors

These are behaviors rather than user shortcuts, kept out of the tables above:

- **Auto-hide:** UI panels hide while a tool is actively dragged over them; `Tab`/`F10`/`F11` manual toggles stay hidden until manually shown.
- **Drag thresholds:** zoom-to-region needs an 8px drag; layer-panel drag shows a blue drop indicator; browser drag-to-canvas starts image import.
- **Toolbar clicks** change the tool but do not draw on the canvas.
- **macOS:** `Ctrl+Click` → right-click (DRAW compensates for symmetry center); ⌘ not detected by QB64-PE (see `MAC-USERS-README.md`).

---

## Generated binding index

> **Auto-generated** from the live input registry by `DRAW --dump-shortcuts`
> (regenerate with `DEV/tools/gen-shortcuts.sh`). Everything between the `BINDINGS` markers
> is machine-written — to change it, edit the registry (`INPUT/INPUT.BM` → `INPUTS_register_all`),
> not this file. The curated sections above stay hand-authored (the "augment" model).
>
> **Dispatch:** `central` = fired by the input dispatcher; `queried` = read live by its owner
> (TEXTMODE's keys: `TM_hot%`) - both rebind in Customize Controls; `legacy` = a hard-wired
> handler still owns the key (shown for reference).

<!-- BINDINGS:START -->
<!-- GENERATED by `DRAW --dump-shortcuts` from the input registry (420 bindings).
     Do not hand-edit between the BINDINGS markers in SHORTCUTS.md; edit the registry (INPUTS_register_all) instead. -->

### Global / Application

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `A` | Direct Select tool | central |
| `Alt+K` | Slice tool | central |
| `Alt+W` | Warp tool | central |
| `Alt+T` | Transparency tool | central |
| `Alt+G` | Gradient tool | central |
| `Shift+C` | Node: cusp | central |
| `Shift+S` | Node: smooth | central |
| `Shift+Y` | Node: symmetric | central |
| `Shift+A` | Node: auto | central |
| `Shift+B` | Node: break path | central |
| `Shift+J` | Node: join ends | central |
| `Shift+L` | Segment to line | central |
| `Shift+U` | Segment to curve | central |
| `Shift+K` | Next corner type | central |
| `Insert` | Node: insert | central |
| `Backspace` | Node: delete | central |
| `H` | Node handles shown / hidden | central |
| `Ctrl+F11` | Toggle menubar | central |
| `Alt+,` | Previous frame (Alt+,) | central |
| `Alt+[` | AnimBrush previous cel (Alt+[) | central |
| `Alt+]` | AnimBrush next cel (Alt+]) | central |
| `Alt+\` | AnimBrush first cel (Alt+\) | central |
| `Alt+.` | Next frame (Alt+.) | central |
| `Alt+Home` | First frame (Alt+Home) | central |
| `Alt+End` | Last frame (Alt+End) | central |
| `Alt+/` | Play / stop (Alt+/) | central |
| `Ctrl+Shift+L` | Lock Workspace | central |
| `Ctrl+Alt+K` | Cancel AI generation | central |
| `Ctrl+,` | Settings dialog | legacy |
| `F12` | F12 dev debug dump | central |
| `Ctrl+Alt+O` | Toggle CRT Effect | legacy |
| `(unbound)` | Actions: key 1 (no action) | central |
| `(unbound)` | Actions: key 2 (no action) | central |
| `(unbound)` | Actions: key 3 (no action) | central |
| `(unbound)` | Actions: key 4 (no action) | central |
| `(unbound)` | Actions: key 5 (no action) | central |
| `(unbound)` | Actions: key 6 (no action) | central |
| `(unbound)` | Actions: key 7 (no action) | central |
| `(unbound)` | Actions: key 8 (no action) | central |
| `(unbound)` | Actions: key 9 (no action) | central |
| `(unbound)` | Actions: key 10 (no action) | central |
| `(unbound)` | Actions: key 11 (no action) | central |
| `(unbound)` | Actions: key 12 (no action) | central |
| `(unbound)` | Actions: key 13 (no action) | central |
| `(unbound)` | Actions: key 14 (no action) | central |
| `(unbound)` | Actions: key 15 (no action) | central |
| `(unbound)` | Actions: key 16 (no action) | central |
| `(unbound)` | Actions: key 17 (no action) | central |
| `(unbound)` | Actions: key 18 (no action) | central |
| `(unbound)` | Actions: key 19 (no action) | central |
| `(unbound)` | Actions: key 20 (no action) | central |

### File

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `Ctrl+Q` | Quit | central |
| `Ctrl+Shift+P` | Capture screen | central |
| `Ctrl+N` | New canvas | central |
| `Ctrl+O` | Open Image | central |
| `Ctrl+S` | Save Image | central |
| `Ctrl+Shift+S` | Save As | central |
| `Ctrl+Alt+S` | Export Selection | central |
| `Ctrl+Alt+Shift+S` | Flatten & Save | central |
| `Ctrl+Shift+Q` | Export QB64 Project | central |
| `Alt+Shift+E` | Export... | central |
| `Ctrl+Shift+E` | Export Again | central |
| `Alt+O` | Open Project | legacy |
| `Alt+X` | Exit | legacy |

### Edit / History / Clipboard

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `H` | Flip horizontal | central |
| `Ctrl+Shift+H` | Flip vertical | central |
| `Home` | Flip horizontal (Home) | central |
| `End` | Flip vertical (End) | central |
| `PgUp` | Scale 2x (PgUp) | central |
| `PgDn` | Scale -50% (PgDn) | central |
| `Delete` | DEL - Clear selection | central |
| `Backspace` | Backspace - Fill with FG | central |
| `Shift+Backspace` | Shift+Backspace - Fill with BG | central |
| `Ctrl+Home` | Scale 2x horizontal | central |
| `Ctrl+End` | Scale 2x vertical | central |
| `Ctrl+D` | Deselect | central |
| `Ctrl+Alt+D` | Reselect | central |
| `Ctrl+A` | Select All | central |
| `Ctrl+Shift+I` | Invert Selection | central |
| `Ctrl+H` | Hide Selection | central |
| `Ctrl+C` | Copy | central |
| `Ctrl+Shift+C` | Copy Merged | central |
| `Ctrl+Alt+C` | Copy to New Layer | central |
| `Ctrl+X` | Cut | central |
| `Ctrl+Alt+X` | Cut to New Layer | central |
| `Ctrl+V` | Paste | central |
| `Ctrl+Shift+V` | Paste from OS Clipboard | central |
| `Ctrl+Alt+V` | Paste in Place | central |
| `Ctrl+E` | Clear Selection | central |
| `Ctrl+Z` | Undo | central |
| `Ctrl+Y` | Redo | central |
| `Ctrl+Shift+Z` | Redo (Ctrl+Shift+Z) | central |

### View / Zoom / Pan

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `1` | Z+1 zoom 100% | central |
| `2` | Z+2 zoom 200% | central |
| `3` | Z+3 zoom 300% | central |
| `4` | Z+4 zoom 400% | central |
| `5` | Z+5 zoom 500% | central |
| `6` | Z+6 zoom 600% | central |
| `7` | Z+7 zoom 700% | central |
| `8` | Z+8 zoom 800% | central |
| `9` | Z+9 zoom 1600% | central |
| `0` | Z+0 zoom 3200% | central |
| `F4` | F4 - Toggle preview window | central |
| `F5` | F5 - Toggle edit bar | central |
| `Shift+F5` | Shift+F5 - Toggle adv bar | central |
| `Ctrl+Shift+F5` | Ctrl+Shift+F5 - Reload theme | central |
| `F10` | F10 - toggle status bar | central |
| `F11` | F11 - toggle all UI | central |
| `Shift+F11` | Workspace: show what it hid | central |
| `Tab` | Tab - toggle toolbar | central |
| `Ctrl+L` | Toggle Layer Panel | central |
| `Ctrl+Shift+W` | Workspace switcher | central |
| `Ctrl+0` | Reset Zoom | central |
| `Ctrl+Alt+0` | Actual Pixels | central |
| `Ctrl+=` | Zoom In | central |
| `Ctrl+-` | Zoom Out | central |

### Tools

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `B` | Brush tool | central |
| `D` | Dot tool | central |
| `F` | Fill tool | central |
| `L` | Line tool | central |
| `P` | Polygon tool | central |
| `Shift+P` | Polygon filled tool | central |
| `R` | Rectangle tool | central |
| `Shift+R` | Rectangle filled tool | central |
| `C` | Ellipse tool | central |
| `Shift+C` | Ellipse filled tool | central |
| `E` | Eraser tool | central |
| `M` | Marquee tool | central |
| `W` | Magic wand tool | central |
| `V` | Move tool | central |
| `T` | Text tool | central |
| `Shift+T` | Text tool (Tiny5 font) | central |
| `Z` | Zoom tool | central |
| `I` | Picker tool | central |
| `S` | Smart shapes tool | central |
| `Q` | Bezier tool | central |
| `K` | Spray tool | central |
| `O` | Bevel-rect outer style | central |
| `Ctrl+P` | Command palette | central |
| `Ctrl+T` | Text Tool (Custom Font) | central |

### Selection

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `=` | M+= expand selection 1px | central |
| `-` | M+- contract selection 1px | central |
| `Shift++` | M++ expand selection large | central |
| `Shift+_` | M+_ contract selection large | central |

### Layers / Groups

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `Ctrl+Shift+N` | New Layer | central |
| `Ctrl+Shift+Delete` | Delete Layer | central |
| `Ctrl+Shift+D` | Duplicate Layer | central |
| `Ctrl+Shift+R` | Rename Layer | central |
| `Ctrl+Shift+[` | Layer to bottom | central |
| `Ctrl+Shift+]` | Layer to top | central |
| `Ctrl+PgUp` | Layer move up | central |
| `Ctrl+PgDn` | Layer move down | central |
| `Ctrl+Alt+E` | Merge layer down | central |
| `Ctrl+Alt+Shift+E` | Merge all visible | central |
| `Ctrl+G` | New Group | central |
| `Ctrl+Shift+G` | Group from Sel. | central |
| `Ctrl+Shift+U` | Ungroup | central |
| `Ctrl+Alt+Shift+C` | Copy Layer | central |
| `Ctrl+Alt+Shift+V` | Paste Layer | central |
| `Ctrl+Alt+N` | New Window | central |

### Color / Palette

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `F1` | F1 - Drawer brush mode | central |
| `F2` | F2 - Drawer gradient mode | central |
| `F3` | F3 - Drawer pattern mode | central |
| `Shift+Tab` | Shift+Tab - toggle color cycling | central |
| `Shift+Delete` | Set BG transparent | central |
| `1` | Opacity 10% | central |
| `2` | Opacity 20% | central |
| `3` | Opacity 30% | central |
| `4` | Opacity 40% | central |
| `5` | Opacity 50% | central |
| `6` | Opacity 60% | central |
| `7` | Opacity 70% | central |
| `8` | Opacity 80% | central |
| `9` | Opacity 90% | central |
| `0` | Opacity 100% | central |
| `X` | Swap FG/BG | central |

### Grid / Symmetry

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `R` | G+R reset grid offset | central |
| `Shift+R` | G+Shift+R reset grid size | central |
| `Ctrl+R` | G+Ctrl+R reset grid all | central |
| `O` | G+O grid offset pick mode | central |
| `Right` | G+Right grid width + | central |
| `Left` | G+Left grid width - | central |
| `Down` | G+Down grid height + | central |
| `Up` | G+Up grid height - | central |
| `Ctrl+Shift+/` | Match grid to brush size | central |
| `F7` | F7 - Symmetry cycle | central |
| `F8` | F8 - Fill Adjust toggle | central |
| `'` | ' Toggle grid visibility | central |
| `"` | Shift+apostrophe Toggle pixel grid | central |
| `Ctrl+'` | Ctrl+' Cycle grid mode | central |
| `;` | ; Toggle snap-to-grid | central |
| `/` | / Toggle grid alignment mode | central |
| `.` | . Increase grid size (uniform) | central |
| `,` | , Decrease grid size (uniform) | central |

### Brush / Custom Brush

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `Home` | Flip custom brush H (Home) | central |
| `End` | Flip custom brush V (End) | central |
| `PgUp` | Scale custom brush up (PgUp) | central |
| `PgDn` | Scale custom brush down (PgDn) | central |
| `F6` | F6 - Pixel perfect toggle | central |
| `\` | \ Toggle brush shape | central |
| `|` | | (Shift+\) Toggle brush shape | central |
| `Ctrl+B` | Capture/Clear Custom Brush | central |
| `[` | Brush size - | central |
| `]` | Brush size + | central |
| `F12` | Export custom brush PNG (F12) | central |

### Image / Adjustments / Effects

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `Ctrl+F` | Redo Last Effect (Ctrl+F) | central |
| `Ctrl+Alt+F` | Recall Last Effect (Ctrl+Alt+F) | central |
| `Ctrl+Shift+F` | Blend Last Effect (Ctrl+Shift+F) | central |

### Panels

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `Ctrl+R` | Toggle reference image | central |
| `Ctrl+Alt+R` | Random palette | central |
| `Ctrl+Alt+Shift+G` | Grayscale preview | central |
| `:` | : (Shift+;) Toggle char grid | central |
| `Ctrl+M` | Toggle Character Map | central |
| `Ctrl+Shift+M` | Toggle Advanced Color Picker | central |

### Audio

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `{` | Prev music track | central |
| `}` | Next music track | central |
| `*` | Random music track | central |

### Mouse

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `L-Click` | Canvas: tool stroke begin (LMB down) | legacy |
| `L-Drag` | Canvas: tool drag begin | legacy |
| `L-Drag` | Canvas: tool drag continue | legacy |
| `L-Drag` | Canvas: tool drag end | legacy |
| `L-Click` | Canvas: tool stroke end (LMB up) | legacy |
| `L-Click` | Canvas: tap (single click no motion) | legacy |
| `R-Click` | Canvas: BG paint begin (RMB down) | legacy |
| `R-Drag` | Canvas: BG drag begin | legacy |
| `R-Click` | Canvas: BG end (RMB up) | legacy |
| `M-Click` | Canvas: pan begin (MMB down) | legacy |
| `M-Drag` | Canvas: pan drag | legacy |
| `M-Click` | Canvas: pan end (MMB up) | legacy |
| `Wheel Up` | Canvas: Wheel up - zoom in | legacy |
| `Wheel Down` | Canvas: Wheel down - zoom out | legacy |
| `Ctrl+Wheel Up` | Canvas: Ctrl+Wheel up - brush size increase | legacy |
| `Ctrl+Wheel Down` | Canvas: Ctrl+Wheel down - brush size decrease | legacy |
| `Wheel Tilt Right` | Canvas: Wheel tilt right - brush size increase | legacy |
| `Wheel Tilt Left` | Canvas: Wheel tilt left - brush size decrease | legacy |
| `(unassigned wheel/tilt)` | Canvas: Pan up (assign a wheel/tilt) | legacy |
| `(unassigned wheel/tilt)` | Canvas: Pan down (assign a wheel/tilt) | legacy |
| `(unassigned wheel/tilt)` | Canvas: Pan left (assign a wheel/tilt) | legacy |
| `(unassigned wheel/tilt)` | Canvas: Pan right (assign a wheel/tilt) | legacy |
| `Back Button` | Undo (mouse back button) | central |
| `Fwd Button` | Redo (mouse forward button) | central |
| `L-Click` | Paint with foreground color | legacy |
| `R-Click` | Paint with background color | legacy |
| `M-Click` | Pan the canvas (drag) | legacy |
| `L-Click` | Toolbar: click (select tool) | legacy |
| `Dbl L-Click` | Toolbar: double-click (subtool flyout) | legacy |
| `R-Click` | Toolbar: right-click (context menu) | legacy |
| `Hover enter` | Toolbar: hover enter (tooltip start) | legacy |
| `Hover leave` | Toolbar: hover leave (tooltip clear) | legacy |
| `Move` | Toolbar: cursor move (sub-button tracking) | legacy |
| `L-Click` | Menubar: click (open menu) | legacy |
| `Hover enter` | Menubar: hover (switch open menu) | legacy |
| `L-Click` | Layer panel: click (select layer) | legacy |
| `Dbl L-Click` | Layer panel: double-click (rename) | legacy |
| `R-Click` | Layer panel: right-click (context menu) | legacy |
| `L-Drag` | Layer panel: drag begin (reorder) | legacy |
| `L-Drag` | Layer panel: drag continue (reorder) | legacy |
| `L-Drag` | Layer panel: drag end (reorder) | legacy |
| `Wheel Up` | Layer panel: wheel up (scroll list) | legacy |
| `Wheel Down` | Layer panel: wheel down (scroll list) | legacy |
| `Move` | Layer panel: cursor move (row tracking) | legacy |
| `L-Click` | Palette: left-click (set FG color) | legacy |
| `R-Click` | Palette: right-click (set BG color) | legacy |
| `Dbl L-Click` | Palette: double-click (edit color) | legacy |
| `Hover enter` | Palette: hover enter | legacy |
| `Hover leave` | Palette: hover leave | legacy |
| `Wheel Up` | Palette: wheel up (next palette) | legacy |
| `Wheel Down` | Palette: wheel down (prev palette) | legacy |
| `L-Click` | Edit bar: click (invoke action) | legacy |
| `Hover enter` | Edit bar: hover (tooltip) | legacy |
| `L-Click` | Adv bar: click (invoke action) | legacy |
| `Hover enter` | Adv bar: hover (tooltip) | legacy |
| `L-Click` | PANELS bar: click (show / hide a panel) | legacy |
| `Hover enter` | PANELS bar: hover (tooltip) | legacy |
| `Wheel Up` | PANELS bar: wheel up (scroll) | legacy |
| `Wheel Down` | PANELS bar: wheel down (scroll) | legacy |
| `L-Click` | I/O bar: click (new / open / import / save / exp | legacy |
| `Hover enter` | I/O bar: hover (tooltip) | legacy |
| `Wheel Up` | I/O bar: wheel up (scroll) | legacy |
| `Wheel Down` | I/O bar: wheel down (scroll) | legacy |
| `L-Click` | Status bar: click (e.g. toggle indicator) | legacy |
| `L-Click` | Drawer: click (select bin) | legacy |
| `Dbl L-Click` | Drawer: double-click | legacy |
| `R-Click` | Drawer: right-click (context) | legacy |
| `L-Drag` | Drawer: drag begin | legacy |
| `Wheel Up` | Drawer: wheel up (page) | legacy |
| `Wheel Down` | Drawer: wheel down (page) | legacy |
| `L-Click` | Organizer: click | legacy |
| `Wheel Up` | Organizer: wheel up (cycle state) | legacy |
| `Wheel Down` | Organizer: wheel down (cycle state) | legacy |
| `L-Click` | Workflow buttons: click (switch workspace) | legacy |
| `R-Click` | Workflow buttons: right-click (button / panel me | legacy |
| `L-Click` | Preview: click (button) | legacy |
| `L-Drag` | Preview: drag begin (move/resize) | legacy |
| `L-Drag` | Preview: drag continue | legacy |
| `L-Drag` | Preview: drag end | legacy |
| `Wheel Up` | Preview: wheel up | legacy |
| `Wheel Down` | Preview: wheel down | legacy |
| `L-Click` | Color mixer: click | legacy |
| `L-Drag` | Color mixer: drag begin | legacy |
| `L-Click` | Browser: click | legacy |
| `Dbl L-Click` | Browser: double-click (open) | legacy |
| `L-Drag` | Browser: drag begin (move/resize) | legacy |
| `L-Click` | Charmap: click (select char) | legacy |
| `Dbl L-Click` | Charmap: double-click (insert) | legacy |
| `Wheel Up` | Charmap: wheel up (page) | legacy |
| `Wheel Down` | Charmap: wheel down (page) | legacy |
| `L-Click` | Subtool flyout: click (select sub-tool) | legacy |
| `Move` | Subtool flyout: cursor track | legacy |
| `L-Click` | Text bar: click (button or dropdown) | legacy |
| `L-Click` | Selection bar: click (chip, toggle, slider, butt | legacy |
| `L-Click` | MyPaint brushes: click (pick a brush, group, loa | legacy |
| `Wheel Up` | MyPaint brushes: wheel up (scroll / group) | legacy |
| `Wheel Down` | MyPaint brushes: wheel down (scroll / group) | legacy |
| `L-Click` | MyPaint brush settings: click (slider, RESET, SA | legacy |
| `Wheel Up` | MyPaint brush settings: wheel up (the slider +1, | legacy |
| `Wheel Down` | MyPaint brush settings: wheel down (the slider - | legacy |
| `L-Click` | Brush palette: click (shape, size, slider) | legacy |
| `Wheel Up` | Brush palette: wheel up (slider / shape / scroll | legacy |
| `Wheel Down` | Brush palette: wheel down (slider / shape / scro | legacy |
| `L-Click` | History: click (go to a state, UNDO / REDO / CLE | legacy |
| `R-Click` | History: right-click (step backward / forward, c | legacy |
| `Wheel Up` | History: wheel up (scroll a row, Shift 10) | legacy |
| `Wheel Down` | History: wheel down (scroll a row, Shift 10) | legacy |
| `L-Click` | Actions: click (select, on / dialog boxes, fold, | legacy |
| `R-Click` | Actions: right-click (play, record, new, rename, | legacy |
| `Wheel Up` | Actions: wheel up (scroll a row, Shift 10) | legacy |
| `Wheel Down` | Actions: wheel down (scroll a row, Shift 10) | legacy |
| `L-Click` | TEXTMODE panel: click (a button, a tab, a color   | legacy |
| `R-Click` | TEXTMODE panel: right-click (a colour as BG) | legacy |
| `Wheel Up` | TEXTMODE panel: wheel up (scroll, Shift a page) | legacy |
| `Wheel Down` | TEXTMODE panel: wheel down (scroll, Shift a page | legacy |
| `L-Click` | Layer Properties: click (the code layer's form: | legacy |
| `Wheel Up` | Layer Properties: wheel up (scroll the form / tu | legacy |
| `Wheel Down` | Layer Properties: wheel down (scroll the form / | legacy |
| `L-Click` | DRAW STRING panel: click (place the caret; twice | legacy |
| `Wheel Up` | DRAW STRING panel: wheel up (scroll the string) | legacy |
| `Wheel Down` | DRAW STRING panel: wheel down (scroll the string | legacy |
| `L-Click` | INSPECTOR panel: click (a tab, a row, a button)  | legacy |
| `Wheel Up` | INSPECTOR panel: wheel up (Alt: rows sideways)   | legacy |
| `Wheel Down` | INSPECTOR panel: wheel down (Alt: rows sideways) | legacy |

### TEXTMODE (while editing a TEXTMODE layer)

| Trigger | Action | Dispatch |
|---------|--------|----------|
| `Alt+Up` | TEXTMODE: Insert a row | queried |
| `Alt+Down` | TEXTMODE: Delete the row | queried |
| `Alt+Right` | TEXTMODE: Insert a column | queried |
| `Alt+Left` | TEXTMODE: Delete the column | queried |
| `Ctrl+Up` | TEXTMODE: Previous FG colour | queried |
| `Ctrl+Down` | TEXTMODE: Next FG colour | queried |
| `Ctrl+Left` | TEXTMODE: Previous BG colour | queried |
| `Ctrl+Right` | TEXTMODE: Next BG colour | queried |
| `Alt+0` | TEXTMODE: BG colour 0 (again: 8) | queried |
| `Alt+1` | TEXTMODE: BG colour 1 (again: 9) | queried |
| `Alt+2` | TEXTMODE: BG colour 2 (again: 10) | queried |
| `Alt+3` | TEXTMODE: BG colour 3 (again: 11) | queried |
| `Alt+4` | TEXTMODE: BG colour 4 (again: 12) | queried |
| `Alt+5` | TEXTMODE: BG colour 5 (again: 13) | queried |
| `Alt+6` | TEXTMODE: BG colour 6 (again: 14) | queried |
| `Alt+7` | TEXTMODE: BG colour 7 (again: 15) | queried |
| `Ctrl+0` | TEXTMODE: FG colour 0 (again: 8) | queried |
| `Ctrl+1` | TEXTMODE: FG colour 1 (again: 9) | queried |
| `Ctrl+2` | TEXTMODE: FG colour 2 (again: 10) | queried |
| `Ctrl+3` | TEXTMODE: FG colour 3 (again: 11) | queried |
| `Ctrl+4` | TEXTMODE: FG colour 4 (again: 12) | queried |
| `Ctrl+5` | TEXTMODE: FG colour 5 (again: 13) | queried |
| `Ctrl+6` | TEXTMODE: FG colour 6 (again: 14) | queried |
| `Ctrl+7` | TEXTMODE: FG colour 7 (again: 15) | queried |
| `Alt+U` | TEXTMODE: Pick up the cell's colours | queried |
| `Alt+X` | TEXTMODE: Flip the block (X), else swap FG / BG | queried |
| `Alt+B` | TEXTMODE: Start / end a block | queried |
| `Ctrl+A` | TEXTMODE: Select all | queried |
| `Ctrl+C` | TEXTMODE: Copy the block | queried |
| `Ctrl+V` | TEXTMODE: Paste | queried |
| `Ctrl+X` | TEXTMODE: Cut the block | queried |
| `Alt+F` | TEXTMODE: Fill the block | queried |
| `Alt+F1` | TEXTMODE: F-key set 1 | queried |
| `Ctrl+F1` | TEXTMODE: F-key set 1 | queried |
| `Alt+F2` | TEXTMODE: F-key set 2 | queried |
| `Ctrl+F2` | TEXTMODE: F-key set 2 | queried |
| `Alt+F3` | TEXTMODE: F-key set 3 | queried |
| `Ctrl+F3` | TEXTMODE: F-key set 3 | queried |
| `Alt+F4` | TEXTMODE: F-key set 4 | queried |
| `Ctrl+F4` | TEXTMODE: F-key set 4 | queried |
| `Alt+F5` | TEXTMODE: F-key set 5 | queried |
| `Ctrl+F5` | TEXTMODE: F-key set 5 | queried |
| `Alt+F6` | TEXTMODE: F-key set 6 | queried |
| `Ctrl+F6` | TEXTMODE: F-key set 6 | queried |
| `Alt+F7` | TEXTMODE: F-key set 7 | queried |
| `Ctrl+F7` | TEXTMODE: F-key set 7 | queried |
| `Alt+F8` | TEXTMODE: F-key set 8 | queried |
| `Ctrl+F8` | TEXTMODE: F-key set 8 | queried |
| `Alt+F9` | TEXTMODE: F-key set 9 | queried |
| `Ctrl+F9` | TEXTMODE: F-key set 9 | queried |
| `Alt+F10` | TEXTMODE: F-key set 10 | queried |
| `Ctrl+F10` | TEXTMODE: F-key set 10 | queried |
| `Alt+F11` | TEXTMODE: F-key set 11 | queried |
| `Ctrl+F11` | TEXTMODE: F-key set 11 | queried |
| `Alt+F12` | TEXTMODE: F-key set 12 | queried |
| `Ctrl+F12` | TEXTMODE: F-key set 12 | queried |
| `Ctrl+Alt+V` | TEXTMODE: Paste as stamp | queried |
| `Alt+S` | TEXTMODE: Stamp the block | queried |
| `Alt+Y` | TEXTMODE: Flip the block (Y) | queried |
| `Alt+R` | TEXTMODE: Rotate the block | queried |
| `Alt+E` | TEXTMODE: Erase the block | queried |
| `Ctrl+S` | TEXTMODE: Save | queried |
| `Ctrl+Shift+S` | TEXTMODE: Save as | queried |
| `Ctrl+Alt+S` | TEXTMODE: Export selection | queried |
| `Ctrl+Z` | TEXTMODE: Undo (the editing's own) | queried |
| `Ctrl+Y` | TEXTMODE: Redo (the editing's own) | queried |
| `F1` | TEXTMODE: Type the F-key set's F1 | queried |
| `F2` | TEXTMODE: Type the F-key set's F2 | queried |
| `F3` | TEXTMODE: Type the F-key set's F3 | queried |
| `F4` | TEXTMODE: Type the F-key set's F4 | queried |
| `F5` | TEXTMODE: Type the F-key set's F5 | queried |
| `F6` | TEXTMODE: Type the F-key set's F6 | queried |
| `F7` | TEXTMODE: Type the F-key set's F7 | queried |
| `F8` | TEXTMODE: Type the F-key set's F8 | queried |
| `F9` | TEXTMODE: Type the F-key set's F9 | queried |
| `F10` | TEXTMODE: Type the F-key set's F10 | queried |
| `F11` | TEXTMODE: Type the F-key set's F11 | queried |
| `F12` | TEXTMODE: Type the F-key set's F12 | queried |
| `Alt+C` | TEXTMODE: Stamp colours: multi-color / single co | queried |
| `Alt+W` | TEXTMODE: Drop shadow of the block | queried |
| `Alt+D` | TEXTMODE: Dim the block (its colours, not its ch | queried |
| `Alt+G` | TEXTMODE: Gradient: drag on the grid | queried |


<!-- BINDINGS:END -->

---

<!-- Reconciled against source extraction (agents over KEYBOARD.BM / MOUSE.BM / INPUTS_register_all /
     CMD_init / MENUBAR). Registry coverage + gap audit: PLANS/SHORTCUTS-INVENTORY.md.
     A handful of UNCERTAIN keycode/collision items are listed there for manual confirm in Phase 1.
     The "Generated binding index" section below is spliced by DEV/tools/gen-shortcuts.sh from --dump-shortcuts. -->
