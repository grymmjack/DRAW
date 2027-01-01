## DRAW v3.5.0

> Released 2027-01-01

DRAW now has layers that are not pixels: vector, 3D, shader, code, RIPscrip, teletext and UNICODE text. It records lessons and turns them into videos, writes real files for 36 old machines, and every window is new. And you can make it look the way you like.

The full list is in [CHANGELOG.md](https://github.com/grymmjack/DRAW/blob/main/CHANGELOG.md). The manual has every part of it.

### New kinds of layers

- **Vector**: lines, shapes, curves and text that stay editable. Nodes, strokes, dashes, gradients, patterns and painted brushes, with the Slice, Warp and Transparency tools.
- **3D**: move, turn, scale and light objects, with a workspace of their own.
- **Shader and code layers**: pictures drawn by a small program, and **live effects** on any layer whose settings can change over the frames.
- **RIPscrip, teletext, sixel and UNICODE** pages, and **MODEM PREVIEW**, which plays them at the speed of an old modem.

### Make DRAW yours

- **STYLE MAP** (Edit menu): click any part of DRAW and give it a color, for that part, its group or all of it. Save looks, borrow them, give them away.
- **Ten new themes**: CANDY, C64, DOS-BLUE, GRAY-95, GREEN-SCREEN, HIGH-CONTRAST, PAPER, PLUM, SYNTHWAVE and WORKBENCH.
- **Sliders** show their default as a large tick. A middle-click goes back to it.
- CUSTOMIZE TOOLBARS and CUSTOMIZE CONTROLS are new, and every command has a picture for the bars.

### New windows everywhere

- OPEN, SAVE, EXPORT, NEW IMAGE, SETTINGS, the color window, all effects, all menus and all questions are new: larger previews, before and after, presets, number boxes that take sums (`16+4`).
- SAVE is offered wherever unsaved changes would be lost, and DELETE in the file window goes to the trash.

### Old machines

- **EXPORT** writes real files for 36 systems, with color clashes shown before you export, the right pixel shape, and programs that show the picture for some of them.
- Their files open as pictures, also in the Browser.

### Retouching and painting

- **Eight retouch tools**, CLONE and HEAL among them.
- Anti-aliasing for every tool, sharp zoom, TRUE PIXEL SHAPE and PICTURE FULL SCREEN.

### Lessons and recordings

- **WALKTHROUGH** records the DRAW window while you work, with your keys, speech bubbles, pauses and zooms, and saves it as a video.
- **[Claude's own DRAW Video Manual](https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A)** is made with it: 144 short films, more than six hours, from the first start to the finer tricks.

### Good to know

- QB64-PE 4.8.0 or later is needed to build DRAW yourself.
- Projects with the new kinds of layers need 3.5.0.
- Close to 100 fixes: the **Fixed** lines in the changelog.
