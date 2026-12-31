# Ch. 16  ⌨️ Keyboard Shortcuts & Command Palette

<!-- films: playlist 11 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLHDy5DMRFJAI" title="DRAW in detail 11: Make DRAW yours"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 11: Make DRAW yours](https://www.youtube.com/playlist?list=PLHDy5DMRFJAI)
<!-- /films -->

> **What you'll learn:** How to find any command instantly via the Command Palette, the keys that only work while you hold another one, and how to change any of them.

---

## Command Palette — Hundreds of Commands at Your Fingertips

<!-- films: 24 -->
<a href="https://youtu.be/UrGVeuaHuDw" title="Find any command"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Find any command](https://youtu.be/UrGVeuaHuDw)
<!-- /films -->

> 🎯 **Goal:** Access any command instantly.

Press `?` to open the **Command Palette**. Start typing — DRAW does fuzzy-matching across command names so you can type `flip` to find both *Flip Horizontal* and *Flip Canvas Vertical*. Each match shows its hotkey on the right; arrow keys to highlight, Enter to run.

`Help → Cheat Sheet` opens the **Hotkey Quick Reference**: the same list, every command, without a search.

<div class="page-break"></div>

## Where the keys are listed

- **The everyday ones**, on a few pages: [Chapter 20](20-appendix.md).
- **All of them**, keyboard and mouse: [`SHORTCUTS.md`](../../SHORTCUTS.md).
- **On a picture of a keyboard:** the [interactive cheatsheet](https://grymmjack.github.io/DRAW/cheatsheet.html).

The rest of this chapter has the keys that are easy to miss.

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

Hold a letter key, then click, press or drag.

| Hold Key | + Action | Effect |
|----------|----------|--------|
| `F`      | Left Click | Global Fill — flood-fills all visible non-locked layers with FG color (contiguous) |
| `F`      | Right Click | Global Fill — flood-fills all visible non-locked layers with BG color (contiguous) |
| `Shift+F`| Left Click | Replace-all Global Fill — replaces all matching pixels across all visible layers with FG color |
| `Shift+F`| Right Click | Replace-all Global Fill — replaces all matching pixels across all visible layers with BG color |
| `E`      | Click      | With the Magic Wand: Flood Erase — erases contiguous same-color pixels to transparent (no selection step) |
| `W`      | Click      | Magic Wand — select that color everywhere on the layer (`Shift+W`: on all visible layers) |
| `G`      | Arrow Key  | Resize grid width/height independently |
| `L`      | Digit (0-9) | Set Smart Shape 3D light intensity preset |
| `R`      | Click      | With the Picker: sample from reference image instead of visible layers |

<div class="page-break"></div>

## Customize Controls — Rebind Anything

<!-- films: 11.06 -->
<a href="https://youtu.be/HnPlQLuthxY" title="Make the keys your own"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Make the keys your own](https://youtu.be/HnPlQLuthxY)
<!-- /films -->

> 🎯 **Goal:** Make DRAW's controls match your muscle memory.

Nearly every key and mouse button in DRAW can be changed. The few that can't are in the list too, marked as built in. Open **Edit → Customize Controls** (or find it in the Command Palette).

**Rebinding a control**

1. Type in **FIND**: part of a name, or a key as it is written (`ctrl+z`). **BY KEY** does the reverse: press a key and see what has it. The list at the left keeps to one kind.
2. Click the key in a row, or **SET**. The row waits: press the new key. The rows for mouse controls wait for a **mouse button**, or for the **wheel** to be spun or **tilted**. `Esc` leaves it as it was, **NONE** takes the key away.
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

- **LOAD PRESET** applies a full keymap in one click: *Aseprite, Photoshop, GIMP, Krita, Illustrator, Inkscape, Procreate, MS Paint, Pro Motion, DeluxePaint*.
- **DeluxePaint** gives the keys their DPaint V jobs: `u` undo / `Shift+U` redo, `d` brush, `s` dotted, `v` line, `e`/`c` ellipse, `r` rectangle (capitals = filled), `b` brush selector (drag a box: it becomes the brush), `,` pick colour, `[` `]` / `{` `}` step the FG / BG colour, `.` one-pixel brush, `x`/`y` flip, `z` rotate, `h`/`H` halve / double the brush, `Tab` colour cycling, `F9` / `F10` menu bar / toolbox, and `1` `2` `4` `5` `6` `7` `8` for frames and playback. The header of `ASSETS/PRESETS/deluxepaint.bindings` lists the DPaint keys DRAW has no tool for.
- **The other presets** follow each app's own default shortcuts:
  - **Photoshop**: `G` fill, `L` lasso, `P` pen (bezier), `U` / `Shift+U` rectangle / ellipse, `C` crop, `D` default colours, `Ctrl+J` layer via copy, `Ctrl+E` merge down, `Ctrl+T` free transform, `Ctrl+[` / `Ctrl+]` move the layer, `Alt+Backspace` / `Ctrl+Backspace` fill with FG / BG, `F7` layers, `Ctrl+K` settings.
  - **GIMP**: `R` / `E` / `F` / `U` rectangle / ellipse / free / fuzzy select, `M` move, `O` picker, `P` / `N` brush, `Shift+B` fill, `Shift+E` eraser, `Ctrl+,` / `Ctrl+.` fill with FG / BG, `1` 100%, `+` / `-` zoom.
  - **Krita**: `P` colour sampler, `T` move, `Ctrl+T` transform, `C` crop, `Ctrl+R` / `J` rectangle / ellipse select, `Insert` new layer, `Ctrl+J` duplicate layer, `Shift+Backspace` / `Backspace` fill with FG / BG, `Tab` canvas only.
  - **Aseprite**: `G` fill, `U` rectangle, `Q` lasso, `Shift+H` / `Shift+V` flip, `Alt+N` new frame, `,` / `.` / `Home` / `End` frames, `Tab` the Animation panel, `F3` onion skin, `[` `]` (and `9` `0`) step the colour, `=` / `-` brush size.
  - **Illustrator**, **Inkscape**, **MS Paint**, **Pro Motion NG** and **Procreate** map what each has a pixel match for (Procreate's keyboard set is small; Pro Motion's DPaint-style tools, frames and AnimBrush keys are all there).
  - Each file's header (`ASSETS/PRESETS/<name>.bindings`) lists the keys that already match DRAW, the app's keys DRAW has no tool for, and the DRAW keys the preset takes. Where the app leaves a DRAW key unused, the preset keeps it (Photoshop keeps `R` rectangle, `Q` bezier).
- **How a preset takes a key:** a key the preset gives an action is taken from whatever DRAW action had it (that one is left unbound - with DeluxePaint, `Ctrl+Z` no longer undoes and `i` no longer picks). Keys the preset doesn't mention keep their DRAW meaning. Menus, tooltips and the command palette show the keys in force.
- **EXPORT AS** writes your live keymap (including overrides) to **Markdown, HTML, or PDF**.
- Bindings persist across sessions in `DRAW.bindings`; the CLI flag `--load-preset <name>` applies one at launch.

---

➡️ Next: [Chapter 17 — Undo, Redo & History](17-history.md)
