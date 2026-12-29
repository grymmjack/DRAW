# Ch. 16  ⌨️ Keyboard Shortcuts & Command Palette

> **What you'll learn:** How to find any command instantly via the Command Palette, and the most important shortcuts grouped by activity.

---

## Command Palette — 200+ Commands at Your Fingertips

> 🎯 **Goal:** Access any command instantly.

Press `?` to open the **Command Palette**. Start typing — DRAW does fuzzy-matching across command names so you can type `flip` to find both *Flip Horizontal* and *Flip Canvas Vertical*. Each match shows its hotkey on the right; arrow keys to highlight, Enter to run.

Use `Help → Cheat Sheet` for **Quick Reference Mode**, which lists every command in the application without filtering — handy for learning what's available.

Every command in the Palette has a category:

- Tools
- File
- Edit
- View
- Color
- Brush
- Layer
- Canvas
- Assist
- Grid
- Symmetry
- Select
- Help
- Other (image, audio and the rest)

<div class="page-break"></div>

## Keyboard Shortcuts Cheat Sheet

> 🎯 **Goal:** Memorize the essential shortcuts.

The full, authoritative list is in [`SHORTCUTS.md`](../../SHORTCUTS.md) at the repository root — generated directly from the input registry, so it never drifts from the app, and it covers **both keyboard and mouse**. Below are the essentials — what you'll use thousands of times a session.

### Tool selection (single key)

| Key | Tool |
| :---: | --- |
| `B` | Brush |
| `D` | Dot |
| `L` | Line |
| `R` | Rectangle (`Shift+R` filled) |
| `C` | Ellipse (`Shift+C` filled) |
| `P` | Polygon (`Shift+P` filled) |
| `F` | Fill |
| `K` | Spray |
| `I` | Picker |
| `E` | Eraser |
| `M` | Marquee |
| `W` | Wand |
| `V` | Move |
| `Z` | Zoom |
| `T` | Text |
| `Q` | Bezier |
| `S` | Smart Shapes, twice quickly for the next one (Polygon, Pie/Donut, Rounded Rect, Tab, Pill, Pac-Man, 3D Dice, Bevel Rect, Arrow, 3D Text) |

<div class="page-break"></div>

### Essential combos

| Combo | Action |
| --- | --- |
| `Ctrl+S` / `Ctrl+O` / `Ctrl+N` | Save / Open / New |
| `Ctrl+Z` / `Ctrl+Y` | Undo / Redo |
| `Ctrl+C` / `Ctrl+X` / `Ctrl+V` | Copy / Cut / Paste |
| `Ctrl+A` / `Ctrl+D` / `Ctrl+E` | Select All / Deselect / Clear |
| `Ctrl+Alt+D` | Reselect |
| `Ctrl+L` | Toggle Layer Panel |
| `[` / `]` | Brush Size − / + |
| `\` | Brush Shape (circle ↔ square) |
| `X` | Swap FG / BG |
| `0`–`9` | Paint Opacity 100% / 10–90% |
| `'` `;` `.` `,` | Grid: toggle / snap / size+ / size− |
| `/` | Toggle grid alignment (Corner ↔ Center) |
| `G+Arrow` | Adjust grid width/height independently |
| `}` / `{` | Music: next / previous track |
| `F4`–`F9`, `F11` | Panel and mode toggles |
| `Tab` | Toggle Toolbar |
| `?` | Command Palette |

### Smart Shapes & 3D Tool Modifiers

| Key | Function |
|-----|----------|
| `Up/Down/Left/Right` | Adjust shape parameters (segments, bevel, mouth, Z depth, etc.) |
| `Mouse Wheel` | Tilt (dice, 3D text), bevel size, arrow head |
| `Shift` | Constrain aspect ratio |
| `Left-click drag` | Wireframe mode (FG color) |
| `Right-click drag` | Solid mode (BG color fill, FG color wireframe) |
| `4`/`6`/`8`/`0`/`1`/`2`/`3` | Switch dice type (D4/D6/D8/D10/D12/D20/D30) |
| `W`/`A`/`S`/`D`/`Q`/`E` | Orbit light |
| `=`/`-` | Change light elevation |
| `L`+`0..9` | Light intensity presets |

### Bezier Tool

| Key / Action | Function |
|--------------|----------|
| `Q` | Activate Bezier tool |
| Click | Drop corner anchor |
| Click+drag | Drop smooth anchor, shape handle |
| `` ` `` | Show / hide the handles (while a curve is being drawn) |
| `Backspace` | Remove last anchor |
| `Enter` | Commit curve |
| `Escape` | Cancel |

### Line Tool — End Caps

| Key | Function |
|-----|----------|
| `s` | Cycle start cap (while dragging) |
| `e` | Cycle end cap (while dragging) |

## Hold-Key Combos (Non-Modifier)

The following combos require holding a non-modifier key (not Ctrl/Alt/Shift) and clicking, pressing, or dragging another input. These are distinct from standard modifier shortcuts and are easy to miss!

| Hold Key | + Action | Effect |
|----------|----------|--------|
| `F`      | Left Click | Global Fill — flood-fills all visible non-locked layers with FG color (contiguous) |
| `F`      | Right Click | Global Fill — flood-fills all visible non-locked layers with BG color (contiguous) |
| `Shift+F`| Left Click | Replace-all Global Fill — replaces all matching pixels across all visible layers with FG color |
| `Shift+F`| Right Click | Replace-all Global Fill — replaces all matching pixels across all visible layers with BG color |
| `E`      | Click      | Flood Erase — erases contiguous same-color pixels to transparent (no selection step) |
| `W`      | Click      | Magic Wand — select that color everywhere on the layer (`Shift+W`: on all visible layers) |
| `G`      | Arrow Key  | Resize grid width/height independently |
| `L`      | Digit (0-9) | Set Smart Shape 3D light intensity preset |
| `R`      | Click      | Picker — sample from reference image instead of visible layers |

> See also: Tool-specific sections for additional drag-time and context-sensitive combos (e.g., Smart Shapes, Line End Caps, etc.).

For everything else, use the Command Palette or read the chapter where the feature is introduced.

<div class="page-break"></div>

## Customize Controls — Rebind Anything (New in 2.1.0)

> 🎯 **Goal:** Make DRAW's controls match your muscle memory.

Every shortcut in DRAW is now **rebindable** — keyboard *and* mouse. Open **Edit → Customize Controls** (or search "Customize Controls" in the Command Palette).

**Rebinding a control**

1. Type in **FIND**: part of a name, or a key as it is written (`ctrl+z`). **BY KEY** does the reverse: press a key and see what has it. The list at the left keeps to one kind.
2. Click the key in a row, or **SET**. The row waits: press the new key, a **mouse button**, spin the **wheel** or **tilt** it. `Esc` leaves it as it was, **NONE** takes the key away.
3. If the key is taken, the row says by what and asks: **SWAP** (the two change places), **TAKE IT** (the other one has none then) or **ANOTHER KEY**.
4. Nothing counts until **OK**. **CANCEL** takes back everything you did in the window, presets and RESET ALL too.

The **TEXTMODE** section holds the keys used while you edit a TEXTMODE layer (Chapter 7): the block keys, the colour keys, the F-key sets, typing the F-keys' characters, rows and columns, copy / paste / undo inside the grid. They only meet each other: a TEXTMODE key on Ctrl+C does not take Ctrl+C from DRAW's own Copy, because it only holds the key while you edit the text.

Rows you have changed are yellow, and **ONLY CHANGED** lists just those. Double-click a row's name to give it DRAW's own key back; **RESET ALL** does that for all of them.

**Mouse controls you can bind**

| Control | Default | Notes |
|---------|---------|-------|
| Vertical wheel | Zoom in/out (cursor-centered) | Rebindable; can be set to canvas pan or brush size |
| Wheel **tilt** (left/right) | Brush size − / + | Tilt right = bigger; rebind to **Pan Left/Right** for horizontal scroll |
| `Ctrl` + wheel | Brush size | |
| Thumb buttons (Back / Forward) | Undo / Redo | Over the **Browser** (and in the Open / Save dialogs) they go back / forward through the folders you visited instead |
| Right-click (Zoom tool) | Zoom **out** | Left-click zooms in |
| Pan drag button | Middle / Space+drag | Rebindable |

There are also dedicated **Pan Up / Down / Left / Right** actions you can bind to the wheel or tilt for scroll-to-pan.

**Presets & export**

- **Load preset** applies a full keymap in one click: *Aseprite, Photoshop, GIMP, Krita, Illustrator, Procreate, MS Paint, Pro Motion, DeluxePaint*.
- **DeluxePaint** gives the keys their DPaint V jobs: `u` undo / `Shift+U` redo, `d` brush, `s` dotted, `v` line, `e`/`c` ellipse, `r` rectangle (capitals = filled), `b` brush selector (drag a box: it becomes the brush), `,` pick colour, `[` `]` / `{` `}` step the FG / BG colour, `.` one-pixel brush, `x`/`y` flip, `z` rotate, `h`/`H` halve / double the brush, `Tab` colour cycling, `F9` / `F10` menu bar / toolbox, and `1` `2` `4` `5` `6` `7` `8` for frames and playback. The header of `ASSETS/PRESETS/deluxepaint.bindings` lists the DPaint keys DRAW has no tool for.
- **The other presets** follow each app's own default shortcuts:
  - **Photoshop**: `G` fill, `L` lasso, `P` pen (bezier), `U` / `Shift+U` rectangle / ellipse, `C` crop, `D` default colours, `Ctrl+J` layer via copy, `Ctrl+E` merge down, `Ctrl+T` free transform, `Ctrl+[` / `Ctrl+]` move the layer, `Alt+Backspace` / `Ctrl+Backspace` fill with FG / BG, `F7` layers, `Ctrl+K` settings.
  - **GIMP**: `R` / `E` / `F` / `U` rectangle / ellipse / free / fuzzy select, `M` move, `O` picker, `P` / `N` brush, `Shift+B` fill, `Shift+E` eraser, `Ctrl+,` / `Ctrl+.` fill with FG / BG, `1` 100%, `+` / `-` zoom.
  - **Krita**: `P` colour sampler, `T` move, `Ctrl+T` transform, `C` crop, `Ctrl+R` / `J` rectangle / ellipse select, `Insert` new layer, `Ctrl+J` duplicate layer, `Shift+Backspace` / `Backspace` fill with FG / BG, `Tab` canvas only.
  - **Aseprite**: `G` fill, `U` rectangle, `Q` lasso, `Shift+H` / `Shift+V` flip, `Alt+N` new frame, `,` / `.` / `Home` / `End` frames, `Tab` the Animation panel, `F3` onion skin, `[` `]` (and `9` `0`) step the colour, `=` / `-` brush size.
  - **Illustrator**, **MS Paint**, **Pro Motion NG** and **Procreate** map what each has a pixel match for (Procreate's keyboard set is small; Pro Motion's DPaint-style tools, frames and AnimBrush keys are all there).
  - Each file's header (`ASSETS/PRESETS/<name>.bindings`) lists the keys that already match DRAW, the app's keys DRAW has no tool for, and the DRAW keys the preset takes. Where the app leaves a DRAW key unused, the preset keeps it (Photoshop keeps `R` rectangle, `Q` bezier).
- **How a preset takes a key:** a key the preset gives an action is taken from whatever DRAW action had it (that one is left unbound - with DeluxePaint, `Ctrl+Z` no longer undoes and `i` no longer picks). Keys the preset doesn't mention keep their DRAW meaning. Menus, tooltips and the command palette show the keys in force.
- **Export as…** writes your live keymap (including overrides) to **Markdown, HTML, or PDF**.
- Bindings persist across sessions in `DRAW.bindings`; the CLI flag `--load-preset <name>` applies one at launch.

---

➡️ Next: [Chapter 17 — Undo, Redo & History](17-history.md)
