# Ch. 01  🎬 Introduction & Setup

<!-- films: playlist 1 all -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLBYvy-MhhJy0" title="DRAW Basics"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW Basics](https://www.youtube.com/playlist?list=PLBYvy-MhhJy0) · <a href="https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A" title="Claude's own DRAW Video Manual"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Claude's own DRAW Video Manual](https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A)
<!-- /films -->

> **What you'll learn:** What DRAW is, why it exists, how to install or build it on Windows / Linux / macOS, and how to find your way around the interface in five minutes.

---

## What Is DRAW?

<!-- films: 01 -->
<a href="https://youtu.be/mx4uVD6CJc0" title="What is DRAW"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[What is DRAW](https://youtu.be/mx4uVD6CJc0)
<!-- /films -->

> 🎯 **Goal:** Understand what DRAW is and why it exists.

DRAW is an art editor written entirely in [QB64-PE](https://github.com/QB64-Phoenix-Edition/QB64pe) — a modern reimagining of Microsoft's QuickBASIC compiler. That alone would make it a curiosity. What makes it genuinely different is its signature party trick: **DRAW can export your pixel art as runnable QB64 source code**. Open the resulting `.bas` file in any text editor, hit compile, and your sprite is reborn as a self-contained BASIC program that draws itself pixel by pixel.

The project takes its inspiration from the legends of the genre — BR0DERBUND's **DazzleDraw** (on the Apple ][), Electronic Arts' **Deluxe Paint** (DPaint DP2 enhanced for DOS), **Grafx2** by Sunset Design, Cosmigo's **ProMotion**, a little **Inkscape**, a little **GIMP**, and of course Adobe **Photoshop**, as well as the other DP spiritual heirs that followed including **DPaint.js**, etc. If you grew up with Amiga art, DOS demoscene tools, or the modern Aseprite, or LibreSprite, DRAW will feel familiar within seconds.

DRAW is **cross-platform** (Windows, Linux, macOS), **open source** (MIT licensed), and **dependency-free** at runtime — once it's built, you have a single executable plus its `ASSETS/` folder. It ships with **256 layers**, **19 blend modes**, a complete **text system** with rich formatting, **theming**, **audio**, **custom brushes**, and **symmetry drawing**. Its native `.draw` file format is a regular PNG file with a custom embedded chunk, so any image viewer can preview your art even though no other application can re-edit it. You don't need to save your file as .draw.png or .draw, as it recognizes draw files automatically.

<div align="center">
  <img src="images/ch01-hero.png" alt="Chapter 1 - DRAW GUI" style="max-width: 6.5in; width: 95%; height: auto;" />
</div>

<div class="page-break"></div>

## Getting DRAW — Download, Build & Install

<!-- films: 02 -->
<a href="https://youtu.be/AfhSJIxxXZ0" title="Get DRAW and start it"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Get DRAW and start it](https://youtu.be/AfhSJIxxXZ0)
<!-- /films -->

> 🎯 **Goal:** Get DRAW running on your machine.

There are two paths to a working install: **download a pre-built release** (recommended for almost everyone) or **build from source** (recommended if you want to hack on DRAW itself).

### Option A — Pre-built release

Visit the [DRAW Releases page](https://github.com/grymmjack/DRAW/releases) and grab the archive that matches your platform. Each release ships as a self-contained archive (a `.zip` for Windows, a `.tar.gz` for Linux and macOS) containing the `DRAW` executable, the entire `ASSETS/` tree, and the default settings. There are no separate library installs, no runtime dependencies, and no internet connection required for normal operation.

### Option B — Build from source

You will need the QB64-PE compiler (from [github.com/QB64-Phoenix-Edition/QB64pe](https://github.com/QB64-Phoenix-Edition/QB64pe)). You need v4.8.0 or newer. Once it is installed and on your `PATH`:

```bash
git clone --recursive https://github.com/grymmjack/DRAW.git
cd DRAW
make QB64PE="$(command -v qb64pe)"
```

The `Makefile` also has `make clean` and `make run`. To call the compiler yourself, build the interface library first: run `includes/QB64_GJ_LIB/UX/native/build.sh`, then `qb64pe -w -x -o DRAW.run DRAW.BAS`.

### Platform-specific setup

- **Linux** — run `INSTALL/install-linux.sh` once: DRAW gets a place in your menu, and `.draw` files open with it. `--uninstall` takes it away.
- **Windows** — double-click `INSTALL\install-windows.cmd` once: a Start Menu entry, and `.draw` files open with DRAW. It needs no administrator rights; `/uninstall` takes it away.
- **macOS** — run `INSTALL/install-mac.command` once; it downloads the latest release and puts it into `~/Applications/DRAW/`.

### First launch

On first run, DRAW probes your monitor with `_DESKTOPWIDTH`/`_DESKTOPHEIGHT` and chooses a sensible **display scale** (1× through 8×) and **toolbar scale** (1× through 4×). It writes a fresh `DRAW.cfg` into your own settings folder (`~/.config/DRAW/` on Linux; `DRAW --cfg` prints the path on any system). That file is plain text — you can hand-edit it any time, and you can override the defaults entirely with `--config /path/to/your.cfg`.

<div class="page-break"></div>

## Your First 5 Minutes — UI Tour

<!-- films: 03 -->
<a href="https://youtu.be/aUo_pAuONa4" title="A tour of the window"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A tour of the window](https://youtu.be/aUo_pAuONa4)
<!-- /films -->

> 🎯 **Goal:** Navigate the interface confidently.

When DRAW launches you'll see seven regions. From top to bottom and outside in:

| Region | Purpose |
| --- | --- |
| **Menu bar** | 14 menus from File through Audio (15 with AI turned on). |
| **Toolbar** | 40 tool icons on the left, four to a row. |
| **Tool Options** | The settings of the current tool, in a row above the canvas. |
| **Canvas** | The drawing surface, centered. |
| **Layer panel** | Stack of layers on the right. |
| **Palette strip** | The current palette across the bottom. |
| **Status bar** | The tool, your colors, X Y, zoom, size, grid, opacity. Most of it can be clicked. |

A second tier of panels can be shown and hidden. The Organizer, Drawer, Edit Bar and Advanced Bar are there from the start; the others can be summoned on demand:

- **Organizer Widget** — brush presets and toggles.
- **Drawer Panel** — 96 bins each for brushes, patterns and gradients.
- **Edit Bar** (`F5`) — quick edit actions.
- **Advanced Bar** (`Shift+F5`) — 26+ toggles.
- **PANELS Bar** (View → Panels → PANELS Bar) — a button for most of the panels View shows or hides, lit while that panel is showing. The Default workspace has it on top, beside the I/O bar.
- **Panels for one kind of layer** (last group of View → Panels) — **3D**, **FILL AND STROKE** (vector layers), **RIP**, **TELETEXT**, **SHADER**, **CODE**, **LIVE EFFECTS**, **SLICES**, **TEXTMODE**, **IGS X-SHEET** and **DRAW STRING**. The first eight share one panel, LAYER PROPERTIES, which follows the current layer; the check mark is on the one it shows. A click opens that one, and selects the topmost layer of that kind if another layer is current. A click on the checked row closes the panel. A dim row means the document has no layer of that kind: rest the pointer on it to read how to get one.
- **I/O Bar** (View → Panels → I/O Bar) — New, Open, Import, Save and Export in one strip.
- **Preview Window** (`F4`) — magnifier or floating image.
- **Character Map** (`Ctrl+M`) — 16×16 glyph grid for text-mode work.

Panels are dragged by their title into stacks, tabs and floating windows, and the floating windows dock beside them (see [Chapter 22](22-workspaces-capture.md#moving-stacking-tabbing-and-floating-panels)). `F11` toggles *all* UI for distraction-free drawing; `Ctrl+F11` keeps only the menu bar; `Tab` toggles the toolbar alone.

<div class="page-break"></div>


<div align="center">
  <img src="images/ch01-gui-annotated.png" alt="DRAW GUI Annotated" style="max-width: 6.5in; width: 95%; height: auto;" />
</div>

1. Menu Bar
2. Status Bar
3. Palette Strip
4. Layer Panel
5. Tool Box
6. Organizer
7. Drawer Bins
8. Edit Bar
9. Advanced Bar
10. Character Map

The single most important keystroke to remember on day one is `?` — that opens the **Command Palette**, a fuzzy-searchable list of every command in the app. If you can't remember a shortcut, type a few letters and hit Enter.

<div align="center">
  <img src="images/ch01-command-palette.png" alt="Chapter 1 - Command Palette" style="max-width: 3.5in; width: 65%; height: auto;" />
</div>

## Menus

<!-- films: 24 -->
<a href="https://youtu.be/UrGVeuaHuDw" title="Find any command"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Find any command](https://youtu.be/UrGVeuaHuDw)
<!-- /films -->

The menu bar's menus and every right-click menu look and work the same way.

- **An arrow at the right** (`▶`) means more rows beside it. Point at the row and they open; you can move to them straight across.
- **A box** is something that is on or off. Clicking it changes it and **the menu stays open**, so you can set several at once.
- **A round mark** shows which one of a group is in use, such as the blend mode of a layer.
- **Grey rows** are not available right now. **Red rows** delete something, and sit at the bottom.
- The status bar says what the row under the pointer does.

**With the keyboard:** click a menu to open it. `↑` `↓` move, `→` goes into a second menu and `←` comes back, `Enter` picks, `Esc` closes one step. **A letter** goes to the next row that starts with it. The keys work in right-click menus and in the palette list too.

### The status bar

Each thing has its own place, with a line between.

| Part | A click |
|---|---|
| **BRUSH 8** | the brush's size |
| the three colors | see-through, FG, BG (Chapter 3) |
| **X Y** | where the pointer is on the picture (only read) |
| **ZOOM** | a list of zooms, FIT THE WINDOW, ACTUAL PIXELS |
| **SIZE** | RESIZE CANVAS, RESIZE IMAGE WITH CONTENT |
| **GRID** | show it, snap to it, its size and its kind |
| **OPACITY** | how strongly you paint, 10% to 100% |

In a narrow window the words get short: **OP 100%** instead of **OPACITY 100%**.

**HELP → ABOUT** shows DRAW's version. **COPY VERSION** puts it on the clipboard with your system, for a bug report.

![EDIT > SNAPPING open](images/ch01-menus.png)

➡️ Next: [Chapter 2 — Core Drawing Fundamentals](02-drawing-fundamentals.md)
