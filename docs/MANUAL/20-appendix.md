# Ch. 20  📋 Appendix: Quick Reference

> **What you'll learn:** Where the canonical cheat sheet lives, plus a one-page summary of the most-used keyboard shortcuts, the 67 bundled palettes, and all 19 blend modes.

---

## Canonical reference

The complete, always-up-to-date list of keyboard **and mouse** shortcuts lives in [`SHORTCUTS.md`](../../SHORTCUTS.md) at the repository root — generated directly from the input registry. The summary below is curated for quick visual scanning — when in doubt, the canonical file wins. All of these are rebindable via **Edit → Customize Controls** (see Chapter 16).

## Keyboard shortcut summary

### Tool keys

| Key | Tool | Key | Tool |
| :---: | --- | :---: | --- |
| `B` | Brush | `M` | Marquee |
| `D` | Dot | `W` | Magic Wand |
| `L` | Line | `V` | Move |
| `R` | Rect (`Shift+R` filled) | `Z` | Zoom |
| `C` | Ellipse (`Shift+C` filled) | `T` | Text |
| `P` | Polygon (`Shift+P` filled) | `I` | Picker |
| `F` | Fill | `E` | Eraser |
| `K` | Spray | | |

### Modifier vocabulary

| Modifier | Default meaning |
| --- | --- |
| `Shift` | Constrain / perfect aspect (square / circle) / add to selection / fast-scroll / Smart Erase. |
| `Ctrl` | Draw from center / command keystrokes. |
| `Alt` | Subtract from selection / temporary picker / clone (with Move). |
| `Ctrl+Shift` | Angle snap / bypass grid snap. |

<div class="page-break"></div>

### Panel toggles

| Key | Panel |
| --- | --- |
| `Tab` | Toolbar |
| `F4` | Preview Window |
| `F5` | Edit Bar |
| `Shift+F5` | Advanced Bar |
| `Ctrl+L` | Layer Panel |
| `Ctrl+M` | Character Map |
| `F10` | Status Bar |
| `F11` | All UI |
| `Ctrl+F11` | Menu Bar only |

### Canvas / view

| Action | Shortcut |
| --- | --- |
| Zoom in / out | `Ctrl+=` / `Ctrl+-`, Mouse Wheel (Zoom tool: right-click zooms out) |
| Brush size − / + | `[` / `]`, `Ctrl`+Wheel, wheel tilt left/right |
| Reset zoom | `Ctrl+0` |
| Actual pixels | `Ctrl+Alt+0` |
| Reset pan + zoom | Double-middle-click |
| Pan | Middle-drag, `Space`+drag (or bind the wheel/tilt to Pan in Customize Controls) |
| Pattern tile | View menu / Advanced Bar |
| Grayscale preview | `Ctrl+Alt+Shift+G` |
| Reference image | `Ctrl+R` |
| Canvas border | `#` |

### Color

| Action | Shortcut |
| --- | --- |
| Swap FG / BG | `X` |
| Reset FG / BG | *Palette menu → Default Colors* |
| BG = transparent | `Shift+Delete` |
| Paint opacity | `0`–`9` |
| Temp picker FG / BG | `Alt`+L-click / R-click |

<div class="page-break"></div>

### Brush

| Action | Shortcut |
| --- | --- |
| Size − / + | `[` / `]` |
| Shape | `\` |
| Preview footprint (on / off) | `` ` `` |
| Pixel Perfect | `F6` |
| Recolor mode | `F9` |
| Outline mode | `Shift+O` |

### Selection / clipboard

| Action | Shortcut |
| --- | --- |
| Select All / Deselect | `Ctrl+A` / `Ctrl+D` |
| Reselect | `Ctrl+Alt+D` |
| Invert | `Ctrl+Shift+I` |
| Copy / Cut / Paste | `Ctrl+C` / `X` / `V` |
| Paste in Place | `Ctrl+Alt+V` |
| Copy Merged | `Ctrl+Shift+C` |
| Copy / Cut to New Layer | `Ctrl+Alt+C` / `X` |

### Layers

| Action | Shortcut |
| --- | --- |
| New / Duplicate / Delete | `Ctrl+Shift+N` / `D` / `Delete` |
| Group / Ungroup | `Ctrl+G` / `Ctrl+Shift+U` |
| Group selected | `Ctrl+Shift+G` |
| Move up / down | `Ctrl+PgUp` / `Ctrl+PgDn` |
| Move to top / bottom | `Ctrl+Shift+]` / `Ctrl+Shift+[` |
| Merge Down / Visible | `Ctrl+Alt+E` / `Ctrl+Alt+Shift+E` |

### History / Edit

| Action | Shortcut |
| --- | --- |
| Undo / Redo | `Ctrl+Z` / `Ctrl+Y` |
| History palette (show / hide) | View > Panels > History |
| Clear History | Edit > Clear History... |
| Actions palette (show / hide) | View > Panels > Actions |
| Record / Stop / Play an action | Actions palette REC / STOP / PLAY (or the command palette: *Actions: ...*) |
| Clear (selection or layer) | `Delete` or `Ctrl+E` |
| Fill FG / BG | `Backspace` / `Shift+Backspace` |

### Grid / Symmetry

| Action | Shortcut |
| --- | --- |
| Toggle grid | `'` |
| Pixel grid | `Shift+'` |
| Snap to grid | `;` |
| Grid size − / + | `,` / `.` |
| Cycle geometry | `Ctrl+'` |
| Cycle symmetry | `F7` |

### Swatches panel (View → Panels → Swatches; keys with the pointer over the panel)

| Action | Shortcut |
| --- | --- |
| Swatch → FG / BG | L-click / R-click |
| Select a range / toggle one / box select | `Shift`+click / `Ctrl`+click / drag from an empty place |
| Select all / none | `Ctrl+A` / `Ctrl+D` or `Esc` |
| Bring the last selection back | `Ctrl+Alt+D` |
| Move / copy the selection | Drag a selected swatch / `Ctrl`+drag |
| Edit the color | Double-click a swatch |
| Add the FG / delete / lock | `Ins` / `Del` / `L` |
| Find the FG's swatch | `F` |
| Undo / redo swatch edits | `Ctrl+Z` / `Ctrl+Y` |
| The edit menu | ☰ or `Shift`+R-click |

See [Ch. 3 — Color & Palette](03-color-palette.md).

### Animation brushes

| Action | Shortcut |
| --- | --- |
| AnimBrush: pick up / load | *ANIM → AnimBrush → Pick Up / Load…* |
| Previous / next cel | `Alt+[` / `Alt+]` |
| Current frame gets cel 1 | `Alt+\` |
| Drop the AnimBrush | `Ctrl+B` |
| Store in a Drawer bin (every cel) | `Shift`+click the bin |
| Move Brush: start / apply / cancel | *ANIM → Move Brush → Start*, drag the path, `Enter` / `Esc` |

See [Ch. 28 — Animation](28-animation.md); for the Drawer, [Ch. 9 — Custom Brushes & Drawer Panel](09-brushes-drawer.md).

### AI (only when AI features are enabled)

| Action | Shortcut |
| --- | --- |
| Cancel AI generation / batch | `Ctrl+Alt+K` |

See [Ch. 21 — AI Image Generation](21-ai-generation.md).

### Workspaces & capture

| Action | Shortcut |
| --- | --- |
| Workspace switcher | `Ctrl+Shift+W` |
| Show what a workspace hid / hide it again | `Shift+F11` (inside a workspace) |
| Move a panel (new column / stack / tab / float) | Drag its handle (title strip, layers header, top-edge grip). A row that turns red has no room for it |
| Panel menu: Move to Left/Right, Collapse, Float / Dock Back, Scale (floating-panel family), Reset Arrangement, Close | Right-click a handle |
| Close a panel | Click its [x] (floating title / grip, tabbed strip) or its menu's Close |
| Pen Control presets: pick / Save / Rename / Delete / Open Presets Folder | Right-click the Pen Control panel |
| Collapse / expand a slot | Click its chevron, or double-click its title; click a collapsed title to open it |
| Dock a floating window | Drag its title bar onto a dock target |
| Capture Screen | `Ctrl+Shift+P` (or `DRAW --capture`) |
| Annotate: rect / filled / ellipse / line / arrow / text | `R` / `Shift+R` / `O` / `L` / `A` / `T` |
| Annotate: highlighter / redact / numbered callout / restart numbers | `H` / `X` / `N` / `Shift+N` |
| Annotate: copy picture / quick save / done | `Ctrl+C` / `Ctrl+S` / `Ctrl+Enter` |

The Annotate keys work only in the Annotate workspace. See [Ch. 22 — Workspaces & Screenshot Annotation](22-workspaces-capture.md).

---

## All 67 bundled palettes

Located in [`ASSETS/PALETTES/`](../../ASSETS/PALETTES/). The full set includes:

- **Console classics** — NES, PICO-8, Commodore 64, Game Boy (two versions), MSX, Amiga, Atari.
- **Arcade / DOS** — CGA, EGA, VGA.
- **QB64-PE** — $COLOR:32, the named colors.
- **Modern curated** — Endesga 32 / 64, DawnBringer 16 / 32, Pineapple 32, Funky Future.
- **Lospec greatest hits** — and 40+ more available via DRAW's Lospec integration.

## All 19 blend modes

| Family | Modes |
| --- | --- |
| Basic | Normal · Multiply · Screen · Overlay |
| Math | Add (Linear Dodge) · Subtract · Difference |
| Comparison | Darken · Lighten |
| Dodge / Burn | Color Dodge · Color Burn |
| Light | Hard Light · Soft Light · Vivid Light · Linear Light · Pin Light |
| Color | Exclusion · Color · Luminosity |
| Group only | Pass Through |

---

⬅️ Back to: [Cover & TOC](../MANUAL.md)
