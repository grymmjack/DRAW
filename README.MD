DRAW by Rick Christy <grymmjack@gmail.com>
==========================================

![DRAW](DEV/DRAW-logo-hd.png)

DRAW is an art editor written in QB64PE that can export images as sourcecode

Current release: v3.0.0

![DRAW GUI from v2.5.0](./GUI.png)

## New in 3.0.0

Text art: TEXTMODE layers for ANSI, ASCII and PETSCII in the Text tool, a TEXTMODE panel with block bins, ANSIMATION export / import with RECORD TAKE, and a converter that turns any picture into text art. Plus a NEW IMAGE dialog, Export Layers, and dialogs that fit the window. A walkthrough with screenshots, and everything new since 2.0.0: [docs/VERSION-3.0.0.html](docs/VERSION-3.0.0.html).

- **TEXTMODE ART** (Text tool): a TEXTMODE layer is a grid of character cells, each a character with a foreground and background colour.
  - **ANSI** (EGA colours, 9-pixel VGA cells, iCE colours), **ASCII**, and **PETSCII** (C=64 and PET palettes, screen-code typing, FREE / ONE / ECM backgrounds). Canvas presets 80x25, 80x50 and 40x25, or any size.
  - Type with a free cursor, insert or overtype. `Ctrl` / `Alt` + `0`-`7` set FG / BG (again for bright), `Ctrl`+arrows step through colours, `F1`-`F12` type the current character set ([FKEYS...] edits the sets).
  - Blocks: `Alt+B`, `Shift`+arrows or the mouse; copy, cut, paste, fill, erase, rotate, flip, paste as stamp. Insert / delete rows and columns.
  - Brushes, shapes, fill, gradients and MyPaint draw half-block characters on a TEXTMODE layer; TheDraw fonts stamp whole letters.
  - Opens `.ans .asc .nfo .diz .txt .bin`, XBIN, TundraDraw, ArtWorx, iCEDraw, PCBoard, C=64 `.seq` and Petmate `.petmate` as documents, with Browser thumbnails. Save writes the file's own format; EDIT SAUCE edits its SAUCE record; Export Selection writes the marked cells; PETSCII exports a QB64 `.bas` that redraws the screen.
  - [EDITOR...] hands the layer to an outside editor (Moebius, PabloDraw, Petmate...), with per-editor arguments (`%f` / `%U`) and environment variables.
  - Every TEXTMODE key is rebindable. Settings > TEXTMODE > ALTERNATE FKEYS moves the set keys to `Ctrl+Alt+Shift+Fn` for desktops that keep `Alt+Fn` (KDE's KWin).
- **TEXTMODE panel** (View > Panels > TEXTMODE): every TEXTMODE control in one dock panel, in collapsible sections (GRID / COLORS / KEYS / BLOCK / BLOCKS / TAKE / FILE). Each tooltip names the control's current key, so rebinds show.
  - **Block bins** (BLOCKS): sets of cell blocks per kind, with starter sets. Click a bin and stamp its block; + ADD keeps the marked block, + FILE... adds a text-art file; IMPORT SET... / EXPORT SET... share `.tmbk` files.
  - **Stamp colours** (`Alt+C`): MULTI-COLOR stamps the block's own colours, SINGLE COLOR stamps it in DRAW's FG / BG, like a brush.
- **ANSIMATION** (ANIM menu): EXPORT > ANSIMATION writes TEXTMODE frames as one animated `.ans` (with a baud rate), an asciinema `.cast`, or a QB64 `.bas` player; IMPORT ANSIMATION brings an animated `.ans` in as frames.
- **RECORD TAKE** (ANIM > TAKE, or the panel's TAKE section): records a layer's edits with their timing, kept in the `.draw`. EXPORT TAKE plays it back as an ANSIMATION (`--export-take` on the command line); TAKE TO FRAMES makes frames to retime and touch up.
- **Start in TEXTMODE**: `--textmode [ansi|ascii|petscii|pet]` opens a new text-art page (or a file) in the built-in TEXTMODE workspace; `--new PRESET` and `--new-set KEY=VALUE` start any new document with no dialog.
- **Workspace hotkeys**: a workspace's `HOTKEY=` switches to it and, pressed again, back (TEXTMODE: `Ctrl+Shift+F12`). Every dialog has a title-bar [x]; unknown command-line flags are named on the console.
- **CONVERT TO ANSI / ASCII / PETSCII** (Image or Layer menu): a picture becomes a TEXTMODE layer. OKLab shape matching for ANSI / ASCII, kaleidotron's matcher for PETSCII; live preview with zoom, pan and a B|A split; brightness, contrast, gamma, posterize, hue, saturation, sharpen; which blocks and characters to use; 62 shipped presets including Rick's kaleidotron set.
- **NEW IMAGE dialog** (File > New, `Ctrl+N`): COMMON sizes, SYSTEMS (a picture of each machine; sets its resolution, palette and wide pixels), QB `SCREEN` modes, and your own presets. It sets frames, layers, the grid, colours, the starting tool and brush, the Text tool, a workspace, a reference image and CRT too. New zooms to fit. Its own scale, `SCALE_RATIO_NEW_IMAGE` (default 0.5).
- **File > EXPORT LAYERS...**: every layer as its own trimmed file named after the layer, group folders, layers as seen (blend modes), sprite sheets with JSON / CSV / BAS data, presets, and `--export-layers` on the command line.
- **Drag + Drop settings** (Settings > General): what a dropped file does on each target.
- **Palette > Generate Golden Ratio Colors from FG.**
- **Interactive keyboard cheatsheet** on GitHub Pages (`docs/cheatsheet.html`).
- **Dialogs fit the window**: a dialog too big for the window shrinks to fit, and re-fits when the window is resized or maximized while it is open (it used to leave black bands). Message and input boxes too.
- Lower idle CPU and smoother rendering (native canvas upscale; cursor and idle frame rates default to 60). The Preview window has a draggable view box.
- **Fixes**:
  - Save / Save As / Export Selection refuse a format DRAW cannot write, in the dialog.
  - A `.draw` name typed in the first `Ctrl+S` dialog saves the project.
  - A font-list rescan keeps text layers on their fonts; text layers keep fonts by name.
  - Customize Controls no longer binds a bare Shift / Ctrl / Alt / Super.
  - The Windows package copes with `[ ]` in file names.
  - Opening a `.draw` no longer darkens semi-transparent pixels; a big picture with undo history saves in seconds on Windows (it could take minutes).
  - Typed text no longer sits on a black box when the BG colour is transparent.
  - The command palette lists the best matches first.
  - [macOS] Shift+wheel works in dialogs; the input box draws at the right size on Retina.
  - A click or a key tap inside one slow frame is no longer lost.
  - Files you cannot write (read-only drives, root-owned files) open.
  - Brushes, text, gradients and flips no longer darken soft (semi-transparent) pixels.
- `DRAW_DATA_DIR=<folder>` (environment) moves DRAW's data folder on any OS.
- **Heads-up**: projects saved by 3.0.0 use `.draw` format v32. DRAW 2.10.0 and older can't open them.

## New in 2.10.0

A live theme editor, History and Actions palettes, canvas time-lapse recording, two new icon bars and a tidier View menu.

- **Theme Edit mode** (`--theme-edit`, ``Ctrl+Alt+` ``): edit a theme live with a devtools-style inspector.
  - ELEMENTS tree and PROPERTIES: hover any part of DRAW to preview it, click to select it, and see the theme keys it is drawn with (COMPUTED).
  - Colour picker and eyedropper on colour rows, `Ctrl+C` / `Ctrl+V` values, wheel edits, middle-click to revert, image EDIT with file watching, SAVE with backups.
  - Modal dialogs are editable too (DIALOGS). Panels, bars and dialogs have their own sets of theme keys.
- **History palette** (View > Panels > History): a row per undo step; click one to go back or forward to it. UNDO / REDO / CLEAR, Edit > Clear History.
- **Actions palette** (View > Panels > Actions): Photoshop-style macros. Record Edit / Layer / Canvas / Select / Image / Color commands, and every Image / Effects dialog keeps its values in the step. Play is one undo step. `--action` runs one from the command line, over a folder with `--batch-in`.
- **Canvas recording** (time-lapse): every change becomes a frame, kept inside the PNG. A REC badge in the status bar pauses it. **View > Canvas Recording...** plays it back and exports APNG, GIF or a PNG sequence (1-8x). `--export-recording` does it from the command line. Settings > General turns it off or caps its size.
- **PANELS bar and I/O bar**: two more icon bars like the edit and advanced bars. PANELS has a button for every panel, lit while it shows; I/O has New, Open, Import, Save and Export. Off by default (View > Panels).
- **View > Panels**: every panel's show / hide moved into one submenu, so the View menu no longer scrolls.
- **Customize Toolbars**: a DIVIDER size, SHOW DIVIDERS (a line) and SHOW GAPS (an outline) for each toolbar, saved in the workspace. A bar docked in a top or bottom row breaks at its dividers when they are shown.
- **Picker loupe shows opacity**: an A: line and the percentage beside the hex, in the loupe and the Preview window.
- **Antialias on keeps scaling smooth**: Scale 2x / -50%, Scale H / V, Resize Image with Content, Move tool resizes and placed imports resample instead of stretching pixels.
- **Panel Scale: Set All** sets every panel at once.
- **AI**: a USE SEED box in the generate dialog. AI buttons are dimmed and explain themselves while AI is off.
- **Default 2 is now Default**: DRAW starts in it, it is titled **DEFAULT** everywhere, and **Leave Workspace** goes back to it. `WORKSPACE_HOME=default` in `DRAW.cfg` brings the plain Default back as home. Stock workspaces got real descriptions, and Kitchen Sink / Animate their new layouts.
- **Toolbox art** in DEFAULT and DARK for Capture Screen, New from AI, Toggle Anti-Aliasing and MyPaint. The bars' Pixel-Perfect button is PP only again (the toolbox has its own AA toggle). Stained Glass BORDER goes down to 0.
- **Fixes**:
  - The picker reads see-through pixels in their own colour (white at 50% was picked as dark grey) and reads moved (promoted) layers in the right place.
  - Modal dialogs move, and light their title, only with the pointer over the title bar itself.
  - An AI prompt with an apostrophe no longer breaks the generate command (Linux / macOS).
  - Workspaces no longer force the animation view open; `--option` beats the startup workspace.
  - Fit and region zoom centre correctly between dock rows; showing or hiding a docked column re-centres the canvas.
  - Customize Toolbars: dragging from AVAILABLE onto a panel adds the button again.
  - [macOS] keypad digits drive the frame keys, and `Shift+Wheel` pans.
  - AI command buttons keep their art when AI is off.

## New in 2.9.0

Tool Options: every tool's settings on one bar. Plus MyPaint brushes, soft selections, X-sheet holds and keyframe lanes, Pen Control stabilization and a large antialiasing overhaul.

- **Tool Options** (View > Tool Options; was the Selection Bar): the current tool's settings in a row above the canvas.
  - **Painting tools** (brush, dot, eraser, spray, line, rectangle, ellipse, polygon, Bezier): SIZE, SHAPE + SOFT, OPACITY, PIXEL PERFECT / AA, SYMMETRY. Then each tool's own: brush MIX + TILE, eraser ALL LAYERS, spray SPREAD / DENSITY / FLOW, line caps / SPOKES / angle SNAP, rectangle DIVIDE, ellipse SLICES / RINGS, polygon FINISH / CANCEL, Bezier HANDLES / COMMIT / CANCEL.
  - **Smart shapes**: KIND chips, OUTLINE / FILLED, and every option of every kind. **Fill**: SAMPLE, TOLERANCE, CONTIGUOUS, GRID CELL, ADJUST, BLEND. **Picker**, **MyPaint**, **Move**, **Crop**, **Zoom** / pan and the transform overlay have theirs. **Text**: the Text Bar is the text tool's options.
  - Values set on the bar stick for the next stroke or shape. Dock it top, bottom, left or right, or float it, with its own Scale.
- **MyPaint brushes** (libmypaint, CC0 brush sets): a MyPaint palette with brush thumbnails and groups, and a MyPaint Brush Settings panel (size, opaque, sharp, gain, pigment, smooth, pressure, twist). By default it uses DRAW's brush size.
- **Soft selections**: feather and antialias on every selection. Move, paste, transform and clear respect the soft edge, with no grey rims or dark halos when soft pixels are layered.
- **X-sheet holds and keyframe lanes**:
  - **Holds.** Stretch a cell's right end to hold that layer's drawing while the others animate.
  - **Lanes** on every layer, group and clip: X, Y, SCALE, ROTATE, OPACITY, TINT, PIVOT, BLUR (every Image > Blur kind), VOLUME and PAN. Each lane has eases and modulators.
  - Field guide `docs/XSHEET-HOLDS-AND-LANES.md`, examples in `SAMPLES/XSHEET/`.
- **Pen Control** (was Pen Pressure):
  - Lazy Nezumi-style smoothing: Pulled String / Moving Average / EMA / Inertia, catch up, guides.
  - Pressure processing and speed scaling.
  - **Mouse expression**: a made-up pressure for the mouse, from FIXED / SPEED / WHEEL, with taper in / out.
  - Presets (right-click the panel; eleven examples ship), a tooltip on every control, and a dedicated Settings tab.
- **Antialiasing**:
  - Strokes follow every pointer event and the sub-pixel position. Overlapping soft dabs no longer darken.
  - Thick lines and curves are drawn with exact coverage, and rounded shapes are truly round.
  - Transforms resample bicubically. Zoomed below 100% the canvas is area-averaged, so thin lines stay visible.
- **Brush Palette** panel (shapes, SIZE / SOFT, thumbnails); brushes go up to 101 px. Spray with Antialias on works like an airbrush.
- **One way to set a number everywhere**: on every slider and value box, `Wheel` ±1, `Shift+Wheel` ±10, middle-click or double-click to reset, double-click a value to type.
- **Panels**:
  - Half-step Scales from 1.5x to 7.5x, resampled bicubically.
  - An `[x]` close box on every dock panel, including Layers. UI text is UPPERCASE throughout.
  - Dock rows, and new stock workspaces: Tablet, GrafX2, GrafX2 Tall, Only Menu, VH.
- **Toolbars**:
  - **View > Workspace > Same Buttons in Every Workspace**, with a per-workspace opt-out.
  - Command buttons that pick a tool, and toggles, look pushed while on.
  - Command icons for the DEFAULT and DARK themes.
- **Fixes**:
  - Symmetry mirrors on the canvas again (its center was off the canvas on promoted layers), and `F8` clears symmetry outside Fill Adjust.
  - Full-Screen Preview no longer loses quick clicks.
  - A crashed instance's `[2]` slot is freed at once.
  - Lane values print cleanly.
  - MyPaint builds on macOS and Windows.

## New in 2.8.0

Animation arrives: draw frame-by-frame on the canvas, with a lightbox, an X-sheet, onion skin, animated brushes, clip layers and a soundtrack. Plus an editable Swatches panel, keymap presets, real error-diffusion dithers and a large round of fixes.

- **Animation.** The canvas is the sprite sheet: frame N is its Nth cell, and every tool works on it as usual. **File → New Animation...** (`32x32 8 @12`) or the templates in `ANIMATION/` start one; any picture can gain frames (`Num +`), or be sliced from a grid or sprite sheet.
  - **Frame keys** on the numpad (`Num 1/4/5/9`, `Num Enter` plays) or `Alt+Home / , / . / End / /` without one. The dockable **Animation panel** holds the frame size, FPS, holds, loop mode and frame operations, each one undo step.
  - **Lightbox** (`Num 0`): 3 / 5 / 7 panes around the current frame - draw in any of them - with a frame strip to select, reorder, copy and paste frames (between DRAW windows too), a transport bar and onion skin.
  - **X-sheet**: every layer's cells over time - edit, link cells, hold, name tags, frame notes, zoom the timeline, per-row eye / lock / opacity.
  - **AnimBrush**: pick up a brush from every frame (or load an animated GIF / APNG / strip); it steps through its cels as you paint. Kept in Drawer bins and `.draw` files.
  - **Move Brush**: drag a path, and the brush is stamped once per frame along it with easing - in 2D or 3D with typed values. **AnimPaint** paints across frames.
  - **Clip layers**: an animated brush that keeps playing on its own layer, with **keyframe lanes** and modulators for position, scale, rotation, opacity, tint, pivot, volume and pan, shared clip sources and sounds on clips.
  - **Soundtrack**: a SOUND row on the X-sheet - drop sound files on it, up to 4 tracks, move / cut / copy / split clips, waveforms.
  - **Import**: animated GIF, APNG, Aseprite (layers, tags, linked cels), PNG sequences, sprite sheets. **Export**: animated GIF (adaptive colors past 256), APNG, PNG sequence, sprite sheet + frame data, and a self-contained QB64 `.bas` player. A batch CLI does the same.
  - **Examples**: `SAMPLES/ANIMSCENES/` (nine scenes with sound) and `SAMPLES/ANIMPROJECTS/` (four clip-and-lane projects).
- **Workspaces.** New **Animate**, **Sprite** and **Scene** workspaces, and workflow buttons in a dock panel of their own. A workspace keeps every panel's state - scale, zoom, size, floating place - and recalls it exactly. `F11` hides every panel and puts back exactly what showed.
- **Swatches panel**: your swatch sets as a dockable grid. Select, drag, copy, lock, rename, sort, insert ramps (FG → BG, OKLCh), undo; list view, recent colors, Find FG. Loads and saves `.aco .ase .gpl .act .pal .hex .txt .png`, and trades colors with the palette strip, the image and Lospec.
- **Keymap presets** for Photoshop, GIMP, Krita, Aseprite, Illustrator, MS Paint, Pro Motion, Procreate and Deluxe Paint, each following that app's own defaults.
- **Layers**: thumbnails (Off / Tiny / Small / Medium, content or canvas), a layer bar (blend, show / hide all, lock others, opacity), selections from thumbnails (`Ctrl+click`).
- **Drawer**: 96 bins per mode (files stay readable by older DRAWs), bins fill the width, `Ctrl+Wheel` zooms them; the mini palette is optional.
- **Panels** set their own Scale (right-click the title bar), in real screen pixels, and follow a display scale change without a restart.
- **Dithering.** Floyd-Steinberg, Jarvis-Judice-Ninke, Stucki, Burkes, Sierra, Sierra Lite, Atkinson, False Floyd-Steinberg, Fan, Stevenson-Arce, Two-Row Sierra and Shiau-Fan are real now in **Posterize** and **Palette → Remap to Palette...** (some silently ran Floyd-Steinberg, Remap ignored them all). The 16x16 ordered dither is a true Bayer matrix.
- **Fill Adjust** (F8): `D` dithers the fill - every ordered and error-diffusion dither, `D`+wheel amount, `D`+drag offset, presets `D`+`1`-`9`, remembered. A gradient's fade to transparent dithers too. `Enter` / `Esc` always end it; the hints sit around the box; `Ctrl` snaps rotation.
- **Tools**: Crop - drag the box, double-click trims to the art. Marquee - hold `Space` to slide any selection shape. Move - `Alt` clones leave no float, `Shift+arrows` nudge 10 px. Eraser - `Shift` erases every layer the stroke crosses. Picker - `R` samples the reference. Fill - `Shift+click` uses the canvas as shown; hold `W` or `G` to fill all layers. Hold `E` with Dot or Spray erases their way. Held `Ctrl+Z` / `Ctrl+Y` and shape arrows repeat.
- **Fixes**: a transparent FG shows the erase in every tool while drawing; gradient images read along the way they run (the Gradient Editor no longer makes 8 stops of one color); a fill on a lower layer no longer vanishes under a selected layer above; Export Selection with nothing selected; "Memory has been freed" when adding sounds; saving before opening a recent file writes a real `.draw`; GIF export over 256 colors.
- **Interim builds** show "(sha branch)" after the version in the title bar, About box and `--version`.

## New in 2.7.1

Fixes, plus a Quantize Steps slider in the Advanced Color Picker.

- **The Linux download runs on current distros again.** The 2.7.0 Linux package was built on a newer system than most people have and stopped at start with "GLIBC_2.43 not found" on Debian 13, Ubuntu 24.04 and others. It is built on Ubuntu 24.04 now.
- **Advanced Color Picker: Quantize Steps slider** under the wheel (left end = off, up to 32 steps; Settings → Panels → Show Quantize Slider hides it). A gear at the picker's top right opens Settings at the picker's section. Dragging in the picker keeps tracking when the mouse leaves the panel.
- **Color Mixer.** The top rows of the color square and hue bar pick colors instead of dragging the window. The FG end of the FG/BG strip follows the color you pick. The hex box takes Delete, BackSpace, arrows and Home / End, shows a BackSpace at once, and blocks DRAW's shortcuts while you type; Enter applies a valid color, and Esc, Tab or a click anywhere else leaves the box and shows the current color. Clicking into the box selects its text, so typing replaces it.
- **Typed text stays inside its box** (Color Mixer hex, Controls FIND) instead of running over the label beside it.
- **Aseprite:** an animated `.aseprite` file opens as its first frame, with part-transparent pixels exact. It opened with every frame painted on top of each other, and those pixels came out darker.
- **Docking.** One border line between every column, the canvas and the Browser band (some had two lines, some none). With the Browser docked in its band, the canvas scrollbars stop at the band's edge, the Browser's X closes it instead of starting a resize, and clicking any window's close box no longer draws on the canvas under it.
- **The Smart Shapes flyout stays on top** of the floating windows while you hold the button.

## New in 2.7.0

Floating panels and windows now behave like windows on your desktop, plus a round of docking fixes.

- **Floating windows stack.** Click any floating panel or window (toolbox, layers, organizer, drawer, bars, character map, Preview, Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control, Browser, Customize Toolbars) and it comes to the front. The one in front is drawn whole - grip, border and contents - and only it takes clicks where they overlap.
- **Snap Panel Edges** (View → Snap Panel Edges, on by default) makes a dragged floating panel snap to the other floating panels' edges and keeps them from overlapping. Hold a panel still against a snap for about 1.5 seconds and it lets go, so you can drop it on top of another panel. Turn it off to move panels freely.
- **Panels size to their contents.** A floating drawer stops growing at its widest bin grid and once every bin row shows. A column holding only the organizer or the drawer stops widening once everything in it shows. A floating toolbox's window snaps to its button grid. No more black areas beside or under them.
- **The toolbox follows the layers' width.** Docked under the layers, a wider column lays the toolbox's buttons out in more columns and fewer rows, leaving the height to the layers.
- **Columns keep their own widths.** A column without the toolbox (the organizer or drawer docked apart, the character map, a docked window) gets its own resize edge, and dragging the toolbox no longer resizes it.
- **Browser panes always fit.** The places, file list and preview panes never overlap or vanish when you resize the Browser or toggle its preview, and your pane widths are kept. Mouse-wheel scrolling over the Browser redraws at once.
- **Fixes.** Layer rows are clickable when the layers sit below another panel, and dropping a dragged layer on the panel below no longer deletes it. The docked Preview drags by its whole title bar. Floating layers resize narrower than their docked width. Hidden or collapsed panels no longer show tooltips. The character map's last row and the edit / advanced bars' top icons no longer get stuck out of view. Group child rows' opacity bars are clickable, and nested collapsed groups no longer shift rows.

## New in 2.6.1

Two fixes: QB64 code export with fills, and the Annotate arrow.

- **Exported QB64 programs keep the shapes a fill goes around.** Draw a few shapes in different colors, fill the background around them, and export with File → Export QB64 Project: the program showed the fill color over every shape except the last one drawn. The export now writes a `FloodFill` helper that fills exactly like DRAW's Fill tool, and a layer with fills is drawn on its own image so its fills don't reach the layers below. A fill the helper can't repeat exactly (inside a selection, with opacity lock, with symmetry) is exported as its pixels.
- **The Annotate arrow keeps its head on every line.** From the second arrow on, lines were drawn without a head.
- **Annotate toolbar buttons are told apart.** The Annotate commands showed five identical "ANT" tiles. They now read AR, HG, RD, NM and RST.

## New in 2.6.0

A layout release: every panel and window can now be moved, stacked, tabbed, floated and docked, the toolbars can be customized, and layouts are saved as workspaces. It also adds palette color cycling, a built-in screenshot tool, and zooming out far enough to see very large images.

- **Docking.** Drag a panel by its handle (its title strip, the layers header, or the thin grip on the toolbox, organizer, drawer and bars) and drop it.
  - Drop on an edge or between columns for a new column, on the top or bottom third of a panel to stack, or on its middle to make tabs. Anywhere else floats it. A blue preview and a label show where it will land.
  - Drag the line between two stacked panels to share the height. Collapse a panel to its title with the chevron or a double-click.
  - The Preview, Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control and Browser windows dock too. Any panel can also dock in rows along the top or bottom of the canvas area (side by side, rows stacked; between the side docks or full width - a setting).
  - Right-click a handle for Move to Left / Right Edge, Collapse / Expand, Float / Dock Back and Reset Arrangement.
  - Drag a side panel's inner edge to resize it. The toolbox, edit bar and advanced bar can have 1 to 4 columns.
  - On small windows, the lowest panels collapse and the outermost columns hide to keep the canvas usable.
- **Lock Layout** (View → Lock Layout, `Ctrl+Shift+L`) freezes the arrangement, so a shaky pen can't drag a panel or window by accident. Clicks, tabs and buttons still work.
- **Workspaces** are named layouts you switch into and back out of (View → Workspace, `Ctrl+Shift+W`, or the status-bar badge). Leaving one restores your own setup exactly.
  - Built in: **Default**, **Simple**, **Annotate**, **Animate**, **Sprite**, **Scene**, **Photoshop**, **DPaint**, **Kitchen Sink**, **Max Art**, **Panel Floats**, **GJ**, **Default 2**, **GRAFX2**, **GRAFX2 Tall**, **Tablet**, **VH** and **Only Menu**.
  - A workspace sets which panels show and where, the toolbox and bar buttons, the menus, a single-key overlay, config options for the session, and the starting tool, color and zoom.
  - Changing the layout in Default puts it in a **CURRENT** workspace, so Default stays stock. When you quit, DRAW offers to keep it under a name.
  - **Configure Workspaces…** edits them. `F11` inside a workspace shows what it hid.
- **Customize Toolbars** (View → Customize Toolbars…) puts any tool or command on the toolbox, edit bar or advanced bar, in any order. Drag buttons on the real panels while it's open. Changes are saved into a workspace.
- **Palette color cycling**, DeluxePaint and GrafX2 style.
  - `Shift+Tab` (or Palette → Cycle Colors) turns cycling on and off. Up to 16 ranges, each forward, reverse or ping-pong, with its own speed.
  - In Palette Ops, Ctrl gestures on the palette strip make and change ranges. A help card shows the gestures while you hover.
  - Only the display cycles; your layers are never changed. Ranges are part of undo and are saved in `.draw` files.
  - **File → Color Cycling** exports a runnable QB64 program, a GrafX2 GIF, an animated GIF, or a DeluxePaint LBM. It also opens GrafX2 GIFs and DeluxePaint LBM/IFF files with their ranges.
  - Example scenes are in `SAMPLES/COLOR CYCLING/`.
- **Capture Screen** (`Ctrl+Shift+P`, File menu, or `DRAW --capture`) grabs the screen, lets you pick a region, and opens it in the Annotate workspace. Annotate adds arrow, highlighter, redact and numbered-callout tools; `Ctrl+Enter` saves, copies and returns you to what you were doing. Bind `DRAW --capture` to a desktop shortcut.
- **Save keeps the file you opened.** `Ctrl+S` on an opened PNG saves into that PNG, with the layers kept inside it. For GIF, BMP, JPG and other flat formats, Settings → General → Saving chooses between a companion `.draw` (the default) and overwriting the image flattened. **File → Flatten & Save** (`Ctrl+Alt+Shift+S`) and **File → Export Again** (`Ctrl+Shift+E`, repeats your last export) are new.
- **Zoom out below 25%** for very large images: 20, 15, 10, 7.5, 5, 3, 2 and 1%. Large images open fitted to the window. Small canvases keep the 25% floor.
- **Rectangle and ellipse selections draw from the center** while you hold `Ctrl`, like the shape tools.
- **Command line:** `--workspace NAME`, `--workspaces`, `--capture`, `--cycle`, `--export`, `--export-anim`, `--cfg`, `--dirs` and `--dir-NAME`. `--help` is colored in a terminal.
- **Fixes:**
  - On a layer that was moved, pasted or transformed, selections, Delete / Cut / Copy, fills, Stroke Selection, custom brush stamps and the Line tool now land where you drew instead of shifted up and left.
  - The arrow cursor no longer turns upside down after hovering a window's resize corner.
  - The mouse wheel over the Advanced Color Picker no longer zooms the canvas.
  - The color picker's loupe no longer shows up underneath the Browser and other windows.
  - Windows stay visible while a menu is open, and menus draw above them.
  - Floating windows move back into view when docking changes the space around them.
  - Open, Save, Save As and Export keep your current tool, and DRAW's cursor comes back after every dialog.
  - Opening a file dialog from a menu no longer clicks inside the dialog.
  - Lospec's DOWNLOAD fetches the palette you chose, not the last one the pointer crossed.
  - Settings → Directories has OPEN buttons for each folder.
  - Starting DRAW with no working display exits cleanly instead of showing a "Failed to initialize window" alert.
  - [Windows] Window and desktop sizes are correct on scaled displays (needs QB64-PE with PR #786 to build).
- **Heads-up:**
  - Projects saved by 2.6.0 use `.draw` format v30. DRAW 2.5.x and older can't open them.
  - **Export Selection** moved from `Ctrl+Alt+Shift+S` to `Ctrl+Alt+S`. `Ctrl+Alt+Shift+S` is now Flatten & Save.
  - `Ctrl+S` on an opened PNG now saves into that PNG (layers kept inside it) instead of writing a separate `.draw`.
  - Panel changes made in Default go into the CURRENT workspace; Default itself always stays the stock layout.

## New in 2.5.1

A quick fix for laggy menus.

- **Menus are snappy again with an image on the clipboard.** If the clipboard held an image, such as a screenshot, every hover update while a menu was open copied and decoded that image. The highlight and the hover sound trailed the pointer by about 100ms. DRAW now checks the clipboard once, when a menu opens, which brings each hover update back to about 1ms. A small periodic stutter while menus were closed is gone too.

## New in 2.5.0

A color release: 3D color spaces, paint that mixes like real pigment, pen tablet pressure, and a reworked Color Ops mode where palette swatches are their pixels. The floating panels also got one shared look.

- **3D Color Space** (View → 3D Color Space) shows the whole sRGB gamut as a solid you can spin, zoom, slice and pick from. Choose OKLab, CIELAB, XYZ or the RGB cube. Readouts give the color in hex, OKLab, OKLCh, CIELAB and XYZ.
- **Perceptual and paint-like gradients.** *Gradient Blend* (Settings) can be OKLab (perceptual, the new default), linear light, or Pigment. Pigment mixes like paint: blue into yellow gives green. sRGB is still there and works exactly as before.
- **Brush → Mix Colors (Pigment)** picks up and smears the colors it crosses, mixing them like wet paint. Adjust it with *Smudge*, *Smudge Length* and *Smudge Radius*.
- **New palette generators**: **Palette → Generate OKLCh Ramp from FG** builds an even dark-to-light ramp, and **Generate Pigment Mix FG > BG** builds a paint-mixed ramp. Both are saved as palettes.
- **Pen tablet pressure** works on Windows, macOS and Linux. It can control brush and eraser **size**, **opacity**, and **how much paint the mix brush lays down**, each with a lightest-touch setting, plus a pressure curve.
  - A **tip threshold** keeps a pen that grazes the tablet from leaving stray dots.
  - The ends of each stroke are cleaned up, so there's no blob where the pen lands and no flick where it lifts.
  - A mouse is never affected.
- **Pen Control panel** (View → Pen Control): a live pressure meter and a response graph, plus every pen setting. The same settings are also in Settings → General → Pen Tablet.
- **Color Ops: a swatch is its pixels.**
  - Click a swatch to select it. Any color panel then edits it live, the Color Mixer, Advanced Color Picker, 3D Color Space, the picker or hex input, and every pixel of that color updates with it. Each edit is one undo step.
  - **Shift+click** another swatch to blend a ramp between the two.
  - **Right-drag** to mark several swatches, then drag one to move them all.
  - **Middle-drag** across swatches to delete a range. **Shift+middle-click** inserts the current foreground color.
  - Reordering and inserting can now be undone, and undo no longer drops you out of Color Ops.
- **The palette strip only frames a swatch that is your current color**, so picking a color that isn't in the palette no longer leaves the last swatch looking selected.
- **One look for every floating panel.** The 3D Color Space, Pen Control, Advanced Color Picker and Preview windows now use the Color Mixer's font, title bar, close button, buttons and sliders. The color and pen panels share one width.
- **Floating panels snap and never overlap.** Drag a panel and its edges snap to the other floating panels and to the toolbars and bars around the canvas, and it won't slide over another panel. Saved overlapping layouts are pulled apart on startup.
- **Faster menus on 4K screens.** While a menu is open, only the part of the screen that changed is redrawn. At 4× display scale this cut the menu's redraw time from about 25ms to under 1ms per frame.
- **`--palette FILE.gpl`** loads a GIMP palette at startup.
- **Fixes:**
  - Undo and redo no longer darken translucent pixels.
  - Strokes below 100% opacity are no longer stored too dark.
  - The Advanced Color Picker's hue ring has no stray pixels at its edges.
  - Palette recolors now work on moved layers.
  - A rare crash while loading sounds at startup is gone.
  - The drawer's FG/BG markers stay visible on light swatches.

## New in 2.4.0

A big font release — **620 bundled Color Bitmap Fonts** (up from 44), a reorganized font dropdown — plus grid-snapping, ellipse, and code-export fixes.

- **~580 new Color Bitmap Fonts**, pixel-exact from the original game data or source sheets and sorted into their own dropdown groups:
  - **COLOR_BITMAP/GAMES** (87) — DOOM / DOOM II, Doom 64, Heretic, Hexen, Strife (+ Veteran Edition), Quake, Quake 2, Duke Nukem 3D, Blood, Shadow Warrior, Redneck Rampage, PowerSlave Exhumed, Dark Forces, Outlaws and Daggerfall — HUD/message fonts, big menu fonts, and status-bar digit sets in each game's own palette, plus the remasters' native pixel fonts (`-EX`).
  - **COLOR_BITMAP/DEMOS** (394) — Amiga demoscene scroller fonts from [ianhan/BitmapFonts](https://github.com/ianhan/BitmapFonts), with logos/credits cleaned out and split sheets merged.
  - **COLOR_BITMAP/DPAINT** (16) — the Deluxe Paint IV/V and *Deluxe Paint Colour Fonts* Amiga ColorFonts (ChiselScript, MyraGold, LenaEmbossed, CoinedMetal, …) decoded with their own colour tables.
  - **COLOR_BITMAP/MONO** (103) — single-colour fonts (Daggerfall, Outlaws, the Build engine and KEX console fonts, DPaint's UI font, …).
  - **COLOR_BITMAP/APPLE2** (20) — the Apple ][ family, now grouped together.
- **Sectioned font dropdown** — DRAW's own fonts on top, then a divider, your font folders, a second divider, and your installed system fonts at the bottom. Folder groups are sorted A–Z (case-insensitive), so related groups sit together.
- **Font previews everywhere in the dropdown** — hovering a loose (non-folder) font pops out a preview card beside the list, like the folder flyouts.
- **FAVORITES pop-out** — your favorite fonts get their own group with previews at the top of the dropdown (they also stay in their usual place).
- **Character Map fits the screen** — the panel is capped at a quarter of the screen width and big fonts are drawn scaled down to fit, so a large colour font can no longer push the rest of the UI off screen. Large colour fonts now show in the map instead of an empty grid, and draw much faster.
- **Mouse wheel follows the pointer** in the font dropdown — it scrolls the list you're over (main list or the open folder flyout).
- **Dotfile fonts are hidden** — any font file or folder whose name starts with `.` is skipped in bundled, user and system font folders.
- **Transform honors snap-to-grid** — with snap-to-grid on, dragging a Transform handle (Scale / Distort / Perspective / Shear) now snaps to grid points in every grid mode (square, diagonal, isometric, hex). Rotate is left angular (still 15° with **Shift**).
- **Grid offset is honored when drawing** — snapping and cell-fill now line up with the rendered grid lines when the grid has an offset (square mode), instead of disagreeing by exactly the offset. Marquee drag-snap and single-cell fill are fixed the same way.
- **Grid & Guides dialog polish** — the dialog now opens seeded from the *live* grid (so it reflects changes made via shortcuts, `G+O` offset pick, or crop-shift), and gains a **Reset to Defaults** button plus a square-size preset row (**8 · 10 · 16 · 32 · 48 · 64**) with the active size highlighted.
- **Advanced Color Picker auto-hides** while you draw over it (matching the color mixer), and restores on release.
- **Ellipse & circle edges are clean** — the lone 1px "tick" at the top/bottom/left/right of hard-edged ellipses is gone, odd-span ellipses now match their drag box exactly, and anti-aliased ellipses no longer leave a half-alpha bump outside the box.
- **Pixel-exact ellipse export** — BAS and QB64 source exports now emit a pixel-exact ellipse rasterizer instead of `CIRCLE`, so exported programs match the canvas exactly (AA ellipses and ellipses with spokes/rings export as raster pixels).

## New in 2.3.3

A polish-and-fix patch focused on fullscreen and cross-platform display handling.

- **Native fullscreen** — press **`Alt+Enter`**, use **View → Fullscreen**, or search *Toggle Fullscreen* in the command palette. It toggles live (no restart), remembers the state across launches, and enters antialiased so fullscreen text isn't jagged on high-DPI displays. (The old Settings checkbox is gone.)
- **Hide/Show All (`F11`) now includes the Advanced Color Picker** — it was previously left visible when everything else hid.
- **[Linux] Opt-in display-scale detection** — set `LINUX_HIDPI_SCALE=TRUE` and DRAW folds the desktop's display scale (`QT_SCALE_FACTOR` / `GDK_SCALE` / `Xft.dpi`, etc.) into its sizing math so the UI comes out right on KDE and other fractionally-scaled X11 desktops. Default off; Wayland needs no correction and gets none.
- **[Windows] The stray console window is hidden** on normal launches (kept in developer mode).
- **Tooltips wrap to their container** and the Open-dialog tooltip now renders at the dialog's scale.

## New in 2.1.1

A polish-and-fix patch — more beta-tester field reports (thanks TempodiBasic) plus a QA-harness deep dive and Image Browser improvements.

- **Filled shapes no longer vanish after a move** — drawing a filled rectangle, ellipse, or polygon on a layer that had been moved (which promotes it to an apron-extended buffer) now lands correctly on the canvas instead of the invisible off-canvas apron border.
- **Click outside a floating selection to drop it** — after copy/paste or a move, clicking outside the floating selection now finalises it once and deselects (Photoshop/GIMP/Krita style); it no longer stays "live" and re-stamps on the next drag. **Select All** and **Deselect** now appear in the **Edit** menu too (they were hotkey-only — `Ctrl+A` / `Ctrl+D` or `Esc`).
- **Readable filenames in the Open dialog** — the Name column scales with the UI font, so long filenames are no longer clipped to a few characters at higher display scales.
- **Image Browser — Settings → Browser tab** — configure the browser's geometry (auto-save or fixed size/position), starting directory, and appearance defaults (view mode, thumbnail size, show-hidden, preview pane, sort order), plus add/remove **Places** bookmarks; appearance changes apply to the live browser immediately. Browser window geometry now round-trips reliably across close/reopen, including at display scales above 1×.
- **Browser fixes** — the toolbox no longer re-opens the last image (or drops a transparent canvas) from stale dialog state, and Controls presets now reflect in the CURRENT KEY column when loaded.

## New in 2.1.0

**Customizable shortcuts** — DRAW's keyboard *and* mouse controls are now fully rebindable, backed by a registry-driven input system.

- **Customize Controls dialog** (Edit → Customize Controls) — search any command in the FIND box, click **SET…** to capture a new key, mouse button, wheel direction, or mouse tilt, and rebind it live. Conflicts warn-and-steal; a **RESET ALL** button restores factory defaults instantly; rows changed from default are flagged with a marker.
- **Keymap presets** — one click loads a shipped keymap: Aseprite, Photoshop, GIMP, Krita, Illustrator, Procreate, MS Paint, Pro Motion, or DeluxePaint.
- **Export your keymap** to **Markdown, HTML, or PDF** straight from the dialog, reflecting your live overrides.
- **Mouse wheel is bindable** — the vertical wheel (zoom by default), the mouse's horizontal **tilt**, the extra thumb buttons (Back/Forward → Undo/Redo by default), and the pan-drag button can all be reassigned. New **Pan Up/Down/Left/Right** actions can be bound to the wheel or tilt for scroll-to-pan.
- **Right-click zooms out** with the Zoom tool (left-click still zooms in).
- **SHORTCUTS.md** is now generated directly from the input registry, so the reference can never drift from the app. (The old `CHEATSHEET.md` now redirects here.)
- Bindings persist across sessions in `DRAW.bindings`; override any of them from the CLI with `--load-preset`.

## New in 2.0.3

A focused bug-fix patch for the **Magic Wand → Copy → Paste → Move → Flip** workflow,
from a beta tester's field report.

- **Paste lands where you can see it** — a pasted selection now always appears centred on the canvas as a floating selection, instead of jumping to the mouse/menu position (which could drop it off-canvas).
- **Move repositions, it doesn't stamp** — dragging a pasted selection now moves the single instance; it no longer leaves a destructive trail of copies on every drag. Stamping still works on demand with **Alt+drag**.
- **Paste keeps transparency** — a pasted selection's transparent pixels show the image underneath instead of punching a hole in it.
- **Flip after move is clean** — flipping a pasted-then-moved selection shows only the flipped result, with no ghosted/doubled fusion.
- **Magic Wand works after a paste/move** — re-selecting a same-colour area with the Wand after a paste/move/deselect cycle now grabs the correct contiguous shape instead of a jagged, wrong region.
- **Paste is undoable** — a single `Ctrl+Z` removes a pasted selection.

## New in 2.0.2

An effects-cluster polish pass — the whole EFFECTS pipeline got the fit-and-finish it
was missing, plus a batch of text, cursor, and drawing fixes from field testing.

- **Effects remember their settings** — every effect keeps three parameter sets: **Defaults** (RESET restores them), **Last Set** (restored when you reopen the dialog), and **Last Applied** (**Redo Last Effect / `Ctrl+F`** re-applies it silently, **Recall / `Ctrl+Alt+F`** reopens it pre-filled).
- **Inside / Outside masking** — Wind, Wave Ripple, and Extrude expose `[x] Inside` `[x] Outside` toggles so an effect can clip to the silhouette, spill only outside it, or cover the whole layer; the dialog preview now matches the applied result.
- **Synthwave Render Grid** — Grid → Perspective is now a true 1980s vapor-synth floor grid (a wide projected plane converging to a vanishing point) with **ZOOM / ELEVATION / ROTATION** camera sliders, instead of the old truncated horizon box.
- **Effect fixes** — Backlight now applies (not just previews); Wind spills the shape's colour past its edge; Crystallize/Add Noise previews are anchored correctly at every zoom; running an effect on a **text layer auto-rasterizes it first** (a single `Ctrl+Z` restores the editable text).
- **Angle dials** — double-click any effect angle dial to type an exact value instead of only dragging.
- **Selection controls moved** — "Clip to Selection" and "Selection as Shape" now live in the **Effects** menu (clearly labelled), and shape/texture effects honour an active selection.
- **Text tool** — per-character selection follows a raised/lowered baseline; underline and strikethrough scale with font size; a font change undoes cleanly and stays in sync when you re-edit.
- **Cursor & marquee** — resize-corner cursors flip correctly on the right-side corners; hold **`Space`** while dragging out a marquee to reposition it without resizing.
- **Apron drawing** — a stroke started on the apron (the area just outside the canvas) now begins cleanly at the canvas edge instead of being dropped.

## New in 2.0.1

A stability patch — a deep bug-hunt closed 40+ defects across undo/redo, layer
groups, transform/move, export, importers, and input handling.

- **Crash fix** — dragging an off-canvas magic-wand selection no longer crashes (Critical Error #300 "Memory region out of range"); crash notices are now non-blocking instead of a modal you had to dismiss.
- **Transform Selection** — warp just the selection mask (Photoshop-style) from **Select → Transform…**, a flyout with all five modes (Scale, Rotate, Shear, Distort, Perspective); Distort now honors inward (concave) drags.
- **Undo/redo correctness** — layer group membership survives undo intact; a visibility/opacity change after an undo no longer strands a stale redo; palette edits undo cleanly with no phantom states.
- **No data loss** — mask-aware transform keeps pixels outside the selection; Merge Down/Visible preserves text-layer content; off-canvas transform/move results grow an apron instead of clipping.
- **Export & AI** — group-aware flatten (hidden-group children included), Export Selection honors apron + hidden groups, ANSI selection export honors non-rectangular masks, QB64 code export copies fonts natively on Windows; AI generate/batch can't write to the wrong layer if layers change mid-generation.

## New in 2.0.0

- **Massive Effects system** — a full Photoshop / Alien-Skin "Eye Candy"-style **EFFECTS** menu: SHAPE effects (Fire, Smoke, Snow, Water Drops, Electrify, Glass, Drip, Icicles, Motion Trail, Corona, Backlight, Cutout, Bevel, Chrome), TEXTURE engines (Wood, Marble, Brick, Weave, Reptile, Stone Wall, Diamond Plate, Lightning, Brushed Metal, Ripples, Fur, Rust), and RENDER engines (Sky, Grid, Terrain, Clouds, Lens Flare, Kaleidoscope) — every dialog with a live split preview, wheel sliders, an angle **dial**, **seed**, **MIX** (blend-with-original), and **Reset-to-Default**; effects can be **clipped to a selection** or run **selection-as-shape**.
- **Anti-Aliasing mode** (default OFF, per-document) — soft, coverage-blended edges for Brush/Dot, Line, Ellipse, Poly-line, Bezier, Poly-fill, all Smart Shapes, and a soft **coverage-subtract Eraser**; toggle from Edit → Anti-Aliasing or the shared Edit Bar **Edge-Mode** button (Pixel-Perfect ⟷ AA). AA off is byte-for-byte identical to before.
- **Kits** — export/install asset **kits** (ZIP bundles of fonts, palettes, brushes, and themes) with a manifest, per-type item picker, and headless export/install flags.
- **Multiple instances** — run isolated DRAW windows with a shared clipboard and **Copy/Paste/Send Layer** between them; background music plays only in the primary window.
- **Target-aware drag-and-drop** — drop an image on the canvas (stamp), the layer panel (new layer), the brush bin (custom brush), or the menu bar (open in a new window).
- **OS hardware cursor** — icon cursors via `_MOUSECURSOR` for render-free canvas moves (toggle in Settings).
- **Live theming** — a DARK theme, instant theme switching with no restart (`Ctrl+Shift+F5` to reload), and a `/create-draw-theme` workflow.
- **User-installable fonts** — TDF / bitmap / Color Bitmap fonts with preview strips in the pickers.
- **Config & CLI** — `--option KEY=VALUE` overrides and a `--options-list` registry; OS-enforced min/max window size (HiDPI-aware).

## Features

### Drawing Tools
- **Brush** - Continuous freehand painting with adjustable size (1-50px) and shape (circle/square)
- **Dot** - Single-pixel stamp tool (click to place, no drag painting)
- **Line** - Draw straight lines with brush size/shape, real-time thick preview, angle snapping; while dragging press `Right`/`Left` to add/remove radial spokes from the midpoint (up to 16)
- **Rectangle** - Draw outlined or filled rectangles with brush size/shape; filled mode supports custom brush tiled fill and drawer paint modes with interactive Fill Adjustment (`F8`); while dragging press `Right`/`Left` to add/remove column dividers and `Down`/`Up` for row dividers (up to 32 per axis, creating an interior grid)
- **Ellipse** - Draw outlined or filled ellipses/circles with brush size/shape; filled mode supports custom brush tiled fill and drawer paint modes with interactive Fill Adjustment (`F8`); while dragging press `Right`/`Left` to add/remove radial spokes and `Down`/`Up` for concentric inner rings (up to 16 each)
- **Polygon** - Draw outlined or filled multi-point polygons with brush size/shape, angle snapping; filled mode supports custom brush tiled fill and drawer paint modes with interactive Fill Adjustment (`F8`)
- **Bezier** (`Q`) - Draw cubic bezier curves: click to drop corner anchors, click+drag to drop smooth anchors with shaped handles; `H` toggles handle visualisation while editing, `Backspace` removes the last anchor, `Enter` commits, `Escape` cancels
- **Smart Shapes** - Parametric shape group accessed via the toolbar Smart Shapes flyout (long-press the toolbar button to choose a sub-tool). Live drag-time arrow-key tweaks for every parameter. Sub-tools: **Polygon** (n-gon / star with adjustable point depth), **Pie / Donut** (with hole percentage and segment count), **Rounded Rect**, **Tab**, **Pill**, **Pac-Man** (mouth-angle), **3D Dice** (D4/D6/D8/D10/D12/D20 with wireframe or solid mode — left-click for wireframe in FG colour, right-click for solid mode that fills faces with **BG colour** and overlays the wireframe in **FG colour**), **Bevel Rect**, **Arrow** (adjustable stem), and **3D Text** (extruded text with live shading)
- **Expanded Smart Shapes** — New sub-tools, live drag-time arrow-key tweaks for every parameter, 3D Dice (D4/D6/D8/D10/D12/D20), and 3D Text (extruded, shaded, font-selectable) with improved snapping and tooltips.

**Hold SPACE while dragging any shape tool (Line, Rectangle, Ellipse, Polygon, Smart Shapes)** to temporarily reposition the in-progress shape with the mouse, instead of resizing it. Release SPACE to resume resizing from the new anchor. Grid snap is honored. (Photoshop-style move-during-drag.)

- **Spray** - Spray paint with brush-shaped nozzle tips, radius doubles per brush size level, custom brush stamp support, SHIFT axis constraint, circle preview
- **Picker** - Color sampling/eyedropper with a cursor-adjacent loupe overlay that shows RGB and hex values; hold ALT with any tool for temporary picker; ALT+left picks FG, ALT+right picks BG
- **Marquee** - Selection tools: Rectangle, Freehand, Polygon, Ellipse — each with a distinct crosshair cursor; **Ctrl+Arrow** lifts and nudges content within the selection (Photoshop-style), Ctrl+Alt+Arrow clones content; drag **any full edge** of an existing selection to resize from that side (not just corner handles); **Ctrl+H** hides/shows the marching ants selection overlay without deselecting
- **Magic Wand** - Select contiguous same-color pixels with dedicated crosshair cursor; **Hold `F`+click to flood fill** contiguous pixels with FG color; **Hold `E`+click to flood erase** to transparent; **Hold `W`+click to select from merged** (all visible layers)
- **Move** - Transform and position selected content with arrow keys, undo support, and ALT+drag clone stamping
- **Transform** - Universal flip H/V, rotate 90° CW/CCW, scale ±50% — works on layers, selections, or floating moves from any tool; **Edit → TRANSFORM...** opens an interactive on-canvas bounding-box overlay with five modes: Scale (Shift=lock aspect), Rotate (Shift=15° snap), Shear, Distort, and Perspective (Shift=wall projection); overlay frame and handle colours are fully themeable; previous tool is restored on apply/cancel
- **Pan** - Dedicated canvas panning tool (hand)
- **Zoom** - Click to zoom in, Alt+click to zoom out, drag to zoom region
- **Clipboard** - Copy/Cut/Paste selections (Ctrl+C/X/V), Merged copy (Ctrl+Shift+C), Clear selection (Ctrl+E); mask-aware operations for magic wand and non-rectangular selections
- **Text** - Text entry tool with text layers, font properties bar (VGA/Tiny5/custom TTF/OTF/bitmap/**color bitmap fonts**), rich per-character formatting (bold/italic/underline/strikethrough/outline/shadow), per-character FG/BG colors, cursor navigation, selection (including double/triple/quad-click for word/line/all), clipboard, auto-wrap, and sound feedback; **text-local undo/redo** (Ctrl+Z/Y within text mode, up to 128 states); **style presets** (save/load/update/delete named text styles); **style auto-sync** — toolbar formatting controls update live to reflect the style of the character at the cursor as you navigate; text layers persist in DRW files with full undo/redo support; click existing text layers to re-edit; **Character Mode** for ANSI/ASCII art with PabloDraw-style virtual cursor navigation, F1-F12 block character shortcuts, and font stickiness; **Color Bitmap Fonts (CBF)** — DPaint-style `.bmp` spritesheet fonts that preserve original pixel colors (620 bundled fonts in category groups — GAMES, DEMOS, DPAINT, MONO and a 20-font **APPLE ][** family with NTSC artifact colour and CRT scanline variants)
- **Character Map** - Dockable 16×16 glyph panel (`Ctrl+M`) showing all 256 font characters with hover/select/flash states; supports bitmap font rendering (Fontaption, PSF, BDF formats); click glyphs to insert or stamp as custom brush; Alt+U picks FG/BG colors from character under cursor; character grid overlay with snap-to-grid for precise text art alignment
- **Eraser** - Dedicated eraser tool that paints transparent; shares brush size preview and custom brush support. **Smart Erase** (hold `Shift` while erasing) erases on every visible non-opacity-locked layer simultaneously
- **Stroke Selection** - Apply a configurable stroke (inside/outside/center, adjustable width) around the active selection boundary via Edit → Stroke Selection
- **Custom Brush** - Capture selection as reusable brush with flip/scale transforms, non-rectangular shapes via alpha channel, dynamic outline expansion
- **Reference Image** - Load a high-res image behind the canvas at adjustable opacity for tracing (`Ctrl+R` toggle, `Ctrl+Shift+Wheel` opacity, reposition via View menu); state persisted in `.draw` project files
- **Image Import** - Load images with interactive placement, rotation (90° CW/CCW), horizontal/vertical flip, zoom, pan, and resize — with live preview of all transformations
- **Aseprite Import** - Open `.ase` / `.aseprite` sprite files (File → Open Aseprite)
- **PSD Import** - Open Adobe Photoshop `.psd` files (File → Open PSD)
- **ANSI Import** - Open the ANSI-art family (File → Import ANSI): text ANSI (`.ans`/`.asc`/`.nfo`/`.diz`) with 16-color, iCE, 256-color and 24-bit truecolor SGR (UTF-8 block art auto-detected → CP437), plus the binary formats **BIN**, **XBIN** (`.xb`/`.xbin`, custom palette/embedded font/RLE), and **TundraDraw** (`.tnd`, 24-bit). Import options dialog: 8/9-dot cell width, DOS aspect, 1–8× scale; optionally install an XBIN's embedded font (→ user bitmap fonts) and custom palette (→ user `.GPL`)
- **Crop** - Interactive canvas crop using marquee selection with dark overlay, resize handles, and size label; drag handles **inward** to trim the canvas, drag **outward past a canvas edge** to grow/expand the canvas in that direction (new pixels are transparent); also supports canvas resize dialog
- **Canvas Resize** - Resize canvas to arbitrary dimensions via dialog (Canvas menu), preserving layer content at origin
- **Resize Image with Content** - Resize canvas *and* scale all layer pixel data simultaneously via **Image → Resize Image with Content...** (WxH prompt); uses nearest-neighbor scaling to preserve crisp pixel art; undo supported
- **New from Template** - Start fresh from bundled `.draw`/image templates or a remembered template folder (`ANIMATION/` has 16x16 to 320x200 starters with blank frames set up)
- **Animation examples** - `SAMPLES/ANIMSCENES/` has nine scenes with sound built with AnimBrushes and the Move Brush (each brush also as an animated GIF); `SAMPLES/ANIMPROJECTS/` has four full projects (reef, neon, carnival, farm) built with clip layers, keyframe lanes and modulators, shared clip sources, sounds on clips, tags, frame notes, holds and reference layers
- **QB64 Export** - Generate QB64 source output from artwork/history, with improved raster fallback for operations that cannot be reproduced parametrically; supports per-layer blend modes; vector vs imported-image layer classification; transparent layers skipped; `Ctrl+Shift+Q` re-exports to the last project path without prompting
- **Angle Snap** - Two modes: degree-based (configurable 15°/30°/45°/90° increments) and pixel-art (11 integer-ratio angles for clean pixel lines). Hold Ctrl+Shift to snap + bypass grid. Applies to Line, Polygon, and Brush/Dot connecting lines
- **Image Adjustments** - Non-destructive per-layer adjustments via the Image menu: Brightness/Contrast, Hue/Saturation, Levels, Color Balance, Blur, Sharpen, Invert, Desaturate, Posterize, Pixelate — all with **live preview** and **mouse wheel slider** support; Posterize also supports multiple dithering algorithms; alpha channel preserved throughout
- **Effects (Photoshop / Alien-Skin "Eye Candy" style)** - A large **EFFECTS** menu organized into flyout submenu categories, each with a **split ORIG/ADJ live preview loupe** and **mouse-wheel sliders**, applied per-layer (multi-layer aware) with unified undo:
  - **ADJUST →** Gamma, Sepia, Threshold, Colorize, Gradient Map, Solarize, Duotone/Tritone
  - **STYLIZE →** Glow, Film Grain, Vignette, Outline/Stroke, Edge Detect (Sobel), Grow/Shrink (dilate/erode), Chromatic Aberration, Emboss, Wind
  - **LAYER FX →** Drop Shadow, Perspective (long) Shadow, Bevel, Outer Glow, Inner Glow, Chrome/Metallic
  - **DISTORT →** Wave/Ripple, Twirl, Pinch/Bulge (spherize), Kaleidoscope (auto mandala)
  - **PIXELATE →** Crystallize, Stained Glass, Mosaic/Tessellate, Extrude, Pointillize
  - **NOISE →** Add Noise, Median/Despeckle, Dust & Scratches
  - **RENDER →** Clouds, Difference Clouds, Lens Flare, Terrain, Grid (perspective), Sky (day/night/space)
  - **SHAPE →** (Eye Candy Shape, 20 effects) Backlight, Corona, Cutout, Bevel, Chrome, Extrude, Outer/Inner Glow, Drop/Perspective Shadow, Motion Trail, Rust, Snow, Fire, Smoke, Icicles, Drip, Glass, Electrify, Water Drops
  - **TEXTURE →** (Eye Candy Texture, 15 effects) Wood, Marble, Brick Wall, Brushed Metal, Weave, Clouds, Swirl, Water Drops, Ripples, Animal Fur, Texture Noise, Stone Wall, Reptile Skin, Diamond Plate, Lightning
- **Flip Canvas** - Flip the entire canvas horizontally or vertically across all layers (Image menu)
- **Extract Images** - Extract individual sprites or components from sprite sheets or multi-layer artwork as separate PNG files (File → Extract Images); supports transparent/FG color/BG color background modes, connected-component flood fill for single-layer sheets, per-layer or merged extraction for multi-layer files, configurable output naming and dimensions; extraction settings persisted in `.draw` project files
- **Extract From Grid** - Extract sprites from a grid layout into separate PNG files (File → Extract From Grid...); or extract each grid cell as a separate layer (File → Extract To Layers From Grid...)
- **Export As** - Export artwork to multiple image formats via File → Export As: PNG (native with alpha), PNG (plain), GIF, JPEG, TGA, BMP, HDR, ICO, QOI
- **ANSI Export** - Export as half-block ANSI (`.ans`) via File → Export ANSI, with a live source-vs-render preview: choose the **source** (flattened document / current layer / marquee selection), **color mode** (16 / iCE / 256 / RGB, auto-detected), **cell mapping** (per-pixel for max detail, or 1:1 8px to round-trip terminal art), and **font** (VGA 8×16 / VGA50 8×8); a byte-exact **SAUCE** record is written
- **Pixel Art Analyzer** - Interactive analysis dialog (Tools menu) that evaluates artwork for common pixel art issues: orphan pixels, jagged lines, banding, pillow shading, and doubles; includes a precompute engine for fast analysis

### Grid System
- Adjustable grid overlay (2–256px spacing, independently configurable width and height)
- Toggle grid visibility with `'` (apostrophe)
- Pixel grid for precise work at 400%+ zoom (`Shift+'`)
- Snap-to-grid mode with `;` (semicolon)
- **4 grid geometry modes**: Square, Diagonal (45°), Isometric (2:1 pixel art, 26.565°), Hexagonal — cycle with `Ctrl+'`
- **Ctrl+Shift bypasses grid snap** for freehand placement when snap-to-grid is enabled
- Grid alignment modes: Corner (snap to intersections) or Center (snap to cell centers) — toggle with `/` (slash) or via View menu
- **Grid cell fill mode**: Fill tool fills individual grid cells (squares, diamonds, triangles, or hexagons) instead of flood fill — toggle via View menu
- Dynamic uniform grid sizing with `.` (increase) and `,` (decrease)
- **Independent axis sizing**: hold `G` and press Arrow keys — `G+Right`/`G+Left` adjusts grid width, `G+Down`/`G+Up` adjusts grid height. Useful for non-square grids (e.g., 16×8 isometric cells)
- Both grids can be shown simultaneously at high zoom
- Configurable grid/pixel grid/crosshair color, opacity, and angle via DRAW.cfg
- Crosshair assistant lines with configurable outline stroke (color, opacity, width) for improved visibility against any background
- Configurable transparency checkerboard colors and size
- **Smart Guides** - Alignment guide lines that appear when moving layers to snap to canvas edges, centers, and other layer edges; toggle enable with `Ctrl+Shift+;` and snap with `Ctrl+;`; fully themeable guide colors and opacity
- Status bar indicator shows grid size, mode, and snap state

### Color System
- **Dynamic Palette System** - Load palettes from .GPL files (GIMP Palette format)
- **Palette Strip** - Shows current palette colors with scroll arrows for large palettes
- **Palette Dropdown** - Click palette name to switch between available palettes
- **Palette Color Chips** - Every row in the palette dropdown previews that palette's actual colors as chips beside its name (up to 64, with `...and N more` for larger palettes); parsing is cached and budgeted per frame so opening the menu over a large Lospec collection never stalls. Toggle via **Palette → Show Color Chips in Menu** (`PALETTE_MENU_SHOW_CHIPS`)
- **Palette Workflows** - Load downloadable palettes from Lospec, create palettes from images, remap artwork to the active palette, and optionally include downloaded/user-created palettes in the picker
- **Palette Ops Mode** - Toggle via the organizer button to manage the palette directly on the strip, where a swatch *is* its pixels. Click a swatch to select it: any color panel then edits it live and recolors its pixels, with one undo step per edit. Shift+click ramps between two swatches. Right-drag marks swatches, and dragging a marked one moves them all. Middle-click or middle-drag deletes (pixels remap to the nearest neighbor), and Shift+middle inserts the foreground color. Double-click opens a color dialog. Clicking a blank area of the strip deselects
- **[DOCUMENT] Palette** - Auto-created when palette ops modifies colors; embedded in DRW files; switch back via palette dropdown
- **Palette Import/Export** - Import and export palettes as GIMP Palette (.gpl) files via the Palette menu; load one at startup with `--palette FILE.gpl`
- **Color spaces** - Gradients blend in sRGB, OKLab (perceptual, default), linear light, or Pigment (Kubelka–Munk paint mixing) via *Gradient Blend*; **Generate OKLCh Ramp from FG** and **Generate Pigment Mix FG > BG** build palettes
- **Left-click swatch** - Select foreground color
- **Right-click swatch** - Select background color
- **Mouse wheel on strip** - Scroll through palette colors
- **SHIFT + wheel** - Fast scroll (32 colors at a time)
- Custom color picker with true RGB support
- Click status bar FG/BG swatches to open color picker
- Keyboard shortcuts 0-9, !, @, #, $, %, ^, & for quick color access

- **Palette color cycling** - DeluxePaint / GrafX2-style cycling ranges (`Shift+Tab`), edited with Ctrl gestures on the palette strip in Palette Ops; exports a runnable QB64 program, GrafX2 GIF, animated GIF or DeluxePaint LBM, and opens GrafX2 GIFs and LBM/IFF files with their ranges

### Canvas & View
- Configurable canvas size (up to 4096x4096)
- Clear layer/selection: `Delete` (Edit > Clear); Fill with FG: `Backspace`; Fill with BG: `Shift+Backspace`
- Zoom from 1% to 3200% (mouse wheel or Ctrl +/-); below 25% only for canvases large enough to need it
- Pan with middle mouse button or spacebar + drag
- Scrollbars for canvases larger than the viewport
- Keyboard panning with arrow keys
- Reset view with Ctrl+0 or double-click middle mouse
- **Preview Window** - Floating preview with two modes: Follow (magnifier) and Floating Image (load a reference image); Bin Quick Look previews drawer slot contents on hover; Color Picking with Alt+Click; Recent Preview Images submenu; independent zoom/pan, move/resize controls, and persistent state (`F4`)
- **Pattern Tile Mode** - 3×3 tiled canvas preview for seamless work on canvases up to 512×512 (View menu / Advanced Bar)
- **Grayscale Preview** - Toggle a grayscale view of the canvas to check values and contrast without modifying the artwork (`Ctrl+Alt+Shift+G`)
- **CRT Effect** - Full-screen retro-monitor overlay (`Ctrl+Alt+O`) with configurable scanlines, vertical scanlines, phosphor/shadow mask, vignette, and color tint; rendered on top of the canvas without altering artwork; tune via View → CRT Effect Settings…
- Toggle UI elements (toolbar, status bar, menu bar, layer panel, preview window, edit bar)

### Brush System
- Size adjustment: `[` decrease, `]` increase (1-50px)
- Shape toggle: `\` or `|` (circle/square)
- Preview mode: `` ` `` or `~` (shows outline + color preview)
- Pixel perfect mode: `F6` (removes L-corners for cleaner strokes)
- 4 brush size presets via the organizer widget and command palette
- **Mix Colors (Pigment)** - The brush picks up and smears the colors it crosses, mixing like wet paint (*Smudge* / *Smudge Length* / *Smudge Radius*)
- **Pen tablet pressure** (Windows / macOS / Linux) - Size, opacity and mix-paint by pressure, each with a lightest-touch setting, a pressure curve, and a tip threshold against grazes; a mouse is never affected
- **Stroke smoothing** (Lazy Nezumi-style) - Pulled String, Moving Average, Exponential MA or Inertia smoothing for Brush / Eraser strokes (mouse or pen), with Catch Up and a guide line; pen pressure smoothing (Fixed / Hold / Average / EMA) and speed scaling (pressure gain from pen speed, with a speed→gain graph)
- Visual cursor feedback with current color

### Layer System
- Up to 256 layer slots (default 64, set via `NUM_LAYERS` in Settings → General → Maximum Layers) with per-layer opacity, visibility, and blend mode
- **19 blend modes**: Normal, Multiply, Screen, Overlay, Add, Subtract, Difference, Darken, Lighten, Color Dodge, Color Burn, Hard Light, Soft Light, Exclusion, Vivid Light, Linear Light, Pin Light, Color, Luminosity; plus **Pass Through** for layer groups
- Solo layer (Alt+click eye icon) and visibility swipe (drag across eye icons)
- Drag-and-drop layer reordering with visual feedback
- Opacity lock prevents drawing on transparent pixels (enforced by all drawing tools including shape tools)
- **Groups are not paintable, and say so** — a group holds no pixels of its own, so drawing tools do nothing on one. Group rows carry a pencil-with-a-slash badge (hover for why), and the cursor changes over the canvas: tools with distinctive art keep it and gain a small X badge, the rest show a large X. Two options in **Settings → Panels → Layer Panel** — *Warn Drawing on Group* (default on) explains it, and *Auto-Add Layer to Group* instead creates a layer at the top of the group and draws on it
- **Layer Groups** — Organize layers into collapsible groups (`Ctrl+G` new group, `Ctrl+Shift+G` group from selection, `Ctrl+Shift+U` ungroup); groups have independent opacity and blend mode; **Pass Through** blend mode lets children blend directly into the canvas; supports arbitrary nesting, drag-and-drop into groups, merge group, and context menu operations
- **Symbol Layers** — Reusable linked layer instances; edit a symbol parent and all children update automatically; supports explicit sync, independent child scaling, rasterization to normal layers, and detach-from-parent; state persisted in DRW files
- Select from current layer: Ctrl+Click a layer row to create a selection mask from its non-transparent pixels
- Merge down, merge visible, **merge selected** (composites all multi-selected layers into one), duplicate layers
- **Multi-layer select**: Ctrl+Click or Shift+Click layer rows to add/remove layers from the selection; Edit menu operations (clear, fill FG/BG, flip H/V, scale ±50%, rotate CW/CCW) apply to all selected layers simultaneously
- **Select → From Current Layer**: creates a marquee selection mask from all non-transparent pixels on the current layer
- **Select → From Selected Layers**: creates a union selection mask from all non-transparent pixels across every selected layer (requires 2+ selected)
- **Recent Files** - File menu tracks up to 10 recently opened projects with submenu navigation and `Alt+1`–`Alt+0` keyboard shortcuts
- DRW project format: PNG with embedded `drAw` chunk — preserves layers, blend modes, opacity, palette, tool states, grid state, reference image configuration, and extract images settings while remaining viewable in any image viewer
- **Layer Apron** — Optional virtual canvas extension that lets layers hold pixels outside the visible canvas bounds; enables Move tool to drag content fluidly beyond the edge without clipping; configurable as a percentage of canvas size in Settings → General; toggled per-project via `APRON_ENABLED` / `APRON_SIZE_PERCENT` in config; DRW save culls apron pixels automatically; crop and resize auto-flatten aprons before operating

### AI Image Generation
- **Off by default and completely invisible until enabled** — no AI menu, command, layer marker or status text appears anywhere while `AI_ENABLED` is off. Turn it on in **Settings → General → Enable AI Features**
- **DRAW never talks to a model.** It runs an external command-line generator you configure yourself (e.g. [pixelmon](https://github.com/grymmjack/pixelmon)), so you choose the engine, the models and where they run
- **Generate dialog** — tool, style and prompt-preset pickers, a full multi-line prompt editor with word wrap and clipboard, size with `[IMAGE SIZE]` (and `[IMAGE xN]` when the display is scaled), 3×3 position presets plus editable X/Y, seed with `[RANDOM]`, and `SURPRISE ME` for a random style and prompt
- **Selection-aware** — with a selection active, the generation uses its size and top-left corner, and the result is scaled to fit inside it with aspect ratio preserved (upscaling is integer-only, so pixel art is never resampled into mush)
- **Batch generation** — set **Count** above 1 to produce up to 20 variations at once into a layer group; every item shares identical settings and differs only by seed
- **AI layers** — marked `[AI]` in the layer panel, with the prompt, engine, style and seed on hover; the prompt and seed are saved in the `.draw` file so a layer can be regenerated, or reproduced exactly, after reloading
- **Asynchronous** — generation runs in the background with an animated status-bar spinner; DRAW stays fully usable and `Ctrl+Alt+K` aborts the run (and the rest of a batch), terminating the generator process
- **Argument macros** — tool arguments are templates expanded by `DRAW_InfoParser$`: canvas, selection, layer, brush and grid dimensions, palette name and colour count, FG/BG colours, active tool, pointer position, fonts, and steering images. Every value is whitespace-trimmed, an UPPERCASE macro name yields an UPPERCASE value (`{PAL}` → `ANSI32`), and `sc*` variants give the same value multiplied by the screen scale. A live **[?] macro reference** in the tool and style editors lists every macro with its current value
- **Steering / hinting** — `{limg}`, `{dimg}` and `{bimg}` export the current layer, the flattened document and the custom brush as PNGs for generators that accept reference images
- **Style and prompt editors** — styles wrap a prompt with a prefix/suffix, can add their own CLI flags, may be scoped to one tool, and can lock a seed; prompt presets are saved starting points
- **`ai.log`** in the config directory records every run: the full command line, exit code, the tool's own output, and the imported result or the reason it failed

### Sound System
- **21 categorized sound slots** covering menus, tools, selections, fill, clipboard, layers, text, sliders, drag-drop, point placement, and organizer interactions
- All sounds loaded from `ASSETS/THEMES/DEFAULT/SOUNDS/` — fully replaceable per theme via `THEME.CFG`
- Per-operation sound triggers: SND_POINT on every click/vertex, SND_DRAG_DROP on shape commit, SND_SELECTION looped during selection drags, SND_SLIDER on opacity wheel/release, SND_ORGANIZER on organizer widget click/wheel
- `SOUND_loop` / `SOUND_stop` for collision-free per-frame looping sounds (selection drag)
- SFX enable/disable, volume (0–100%), and mute configurable independently in `DRAW.cfg`

### Music System
- **Background music** — plays random tracker files (`.mod`, `.xm`, `.it`, `.s3m`, `.rad`) from `ASSETS/THEMES/DEFAULT/MUSIC/`
- **MIDI playback** — also plays `.mid`, `.midi`, and `.rmi` files natively via QB64-PE's built-in OPL3 FM emulator
- **SF2 SoundFont support** — configure an optional SoundFont2 (`.sf2`) file in **Settings → Audio → MIDI Soundfont**; applied before every MIDI/RMI track load; clear to revert to built-in FM synthesis
- **Auto-shuffle** — picks a new random track when the current one ends; avoids repeating the last track
- **Dedicated AUDIO root menu** (rightmost in the menu bar) — separate controls for SFX and music: toggle, volume up/down (±10%), mute toggle, **Random Track** submenu (`.MOD`, `.IT`, `.XM`, `.RAD`, `.MID`, `.RMI`), **Explore Music Folder**, and live **NOW PLAYING** status showing the track name and format tag (e.g. `NOW: jester - stardust [MOD]`)
- Music volume and mute are independent of SFX volume and mute
- All audio state persisted in `DRAW.cfg` (`SOUNDS_ENABLED`, `SOUNDS_VOLUME`, `SOUNDS_MUTED`, `MUSIC_ENABLED`, `MUSIC_VOLUME`, `MUSIC_MUTED`, `MIDI_SF2_FILE`)

### User Interface
- **Color Mixer** - Floating panel for live color mixing with RGB and HSV channel controls and hex input (View → Color Mixer)
- **Advanced Color Picker** - Krita-style floating picker (View → Advanced Color Picker, `Ctrl+Shift+M`, or middle-click the Color Mixer button): hue **ring** + saturation/value **triangle**; a configurable **shade selector** (Basic / +Warm-Cool / Full line-sets with Value, Saturation, Hue, Hue-Neighbors, Warm, Cool, Rich-Shadow, Fine-Hue rows; linear or exponential spread curve; per-row labels); **draggable hue-neighbor** range markers on the ring; **quantize-to-steps** for limited palettes; **custom selector background**; and a **color-history** strip with right-click **Create Palette** (loads into the palette bar) / **Clear History**. Every option lives in Settings → Panels → Advanced Color Picker. Built as a reusable QB64_GJ_LIB widget
- **3D Color Space** - Floating panel (View → 3D Color Space) showing the sRGB gamut as a 3D solid in OKLab / CIELAB / XYZ / RGB: spin, zoom, slice and click to pick; hex / OKLab / OKLCh / CIELAB / XYZ readouts
- **Pen Control panel** - Floating / dockable panel (View → Pen Control) with PRESSURE, SMOOTHING and SPEED tabs: a live pressure meter and response graph, the smoothing modes, and the speed→gain graph with your last stroke's average and top speed
- **Floating panels** - The color panels, Pen Control, Image Browser and Preview share one look and snap edge to edge (and to the surrounding chrome); click one to bring it to the front, like a desktop window
- **Image Browser** - Floating, resizable file browser panel (View → Browser) for navigating and loading image files; supports multi-select, drag-and-drop files directly onto the canvas, drawer slots, or layer panel; panel size and position persisted in config
- **Drawer panel** - A 30-slot drawer beneath the organizer for brush, gradient, and pattern sets (including 1-bit patterns with opaque background support); `F1`/`F2`/`F3` switch modes, left-click selects, `Shift+Left Click` stores, right-click opens a context menu (including Load Images to batch-import images into slots), middle-click cycles modes, `Shift+Middle Click` clears a slot, `Shift+Right Click` imports into a slot, and drag-and-drop to reorder bins
- **Character map panel** - Dockable left/right 16×16 glyph grid with dynamic cell count (4-16 per row), mouse wheel scrolling, configurable theme colors, and bitmap font rendering
- **Preview window** - A floating preview panel with two modes: **Follow** (canvas magnifier following the pointer) and **Floating Image** (display a loaded reference image); supports **Bin Quick Look** (hover drawer slots to preview brush/pattern/gradient), **Color Picking** (Alt+Click to sample colors from preview), and **Recent Preview Images** (up to 10 recently loaded images); pan/zoom, minimize/close buttons, and work-area clamping
- **Edit bar** - A dockable vertical strip of edit-action icons on the left or right side of the workspace (`F5`); includes Smart Guides toggle, Pixel Perfect toggle, and Flip Canvas H/V buttons; **mouse wheel scrolls** the bar when it overflows the screen height
- **Advanced bar** - A dockable vertical strip of quick-access toggle buttons for char map, char grid, char snap, preview, edit bar, tile preview, grid cell fill, grid show, fill adjust, brush edges, angle snap, grayscale preview, reference image controls, distribute layers, crosshair, smart guides, and more (`Shift+F5`); **mouse wheel scrolls** the bar when it overflows the screen height
- **Docking** - Every side panel (toolbox, organizer, drawer, layers, edit bar, advanced bar, character map) and every floating window (Preview, Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control, Browser) can be moved to its own column, stacked, tabbed, collapsed, floated and docked back by dragging its handle; drag dividers and inner edges to resize. `Ctrl+Shift+Click` and View → Layout still swap a panel's side
- **Lock Layout** - View → Lock Layout (`Ctrl+Shift+L`) freezes the panel arrangement so nothing can be dragged by accident
- **Snap Panel Edges** - View → Snap Panel Edges: floating panels snap together and don't overlap (off: move freely); hold one still against a snap ~1.5 s to drop it on top of another
- **Workspaces** - Named layouts (Default - the one DRAW starts in -, Simple, Annotate, Animate, Sprite, Scene, Photoshop, DPaint, Kitchen Sink, Max Art, Panel Floats, GJ, GRAFX2, GRAFX2 Tall, Tablet, VH, Only Menu, and your own) covering panels, toolbar buttons, menus, keys and options; switch with `Ctrl+Shift+W` or View → Workspace, edit with Configure Workspaces…
- **Customize Toolbars** - Put any tool or command on the toolbox, edit bar or advanced bar, in any order (View → Customize Toolbars…)
- **Screen Capture & Annotate** - `Ctrl+Shift+P` or `DRAW --capture` grabs a screen region into the Annotate workspace (arrow, highlighter, redact, numbered callouts, quick save)
- **System cursors** - Automatically uses OS native cursors for UI areas (arrow in toolbar/panels), canvas work (crosshair for drawing tools, I-beam for text, resize arrows for handles) and move tool (move pointer); falls back to custom PNG cursors for tools that need them (brush, fill, picker loupe, spray, marquee); configurable via `SYSTEM_CURSORS` in `DRAW.cfg`
- Themeable PNG icon toolbar (28 buttons in **4×7 grid**)
- PNG cursors with theme-configurable hotspots and alpha transparency
- **Fully themeable layer panel** — all colors, header height, and button bar height configurable via `ASSETS/THEMES/DEFAULT/THEME.CFG` (no recompile needed)
- **Menu bar** with File, Edit, View, Select, Tools, Brush, Layer, Palette, Image, Help, and Audio menus (plus AI when enabled) and full keyboard navigation
- Submenus auto-position within menu bar bounds (no toolbar/panel overlap)
- Auto-hiding toolbar and status bar during active drawing
- Manual UI toggle with Tab, F10, F11 — toggling panels does not shift the canvas
- Status bar shows: tool, coordinates, zoom, grid state, colors
- Smooth zoom and pan
- Help button opens searchable command palette
- **Tooltips** - Hover hints for toolbar buttons, organizer widgets, and drawer mini palette; toggleable via Help menu → Show Tooltips
- **Settings Dialog** - GIMP-style tabbed settings interface for configuring application preferences
- **About Screen** - Animated splash screen with version info and clickable GitHub link (can be disabled via Settings / the `SPLASH_ENABLED` config key)
- **Custom GUI Dialogs** - Built-in color picker, message box, and file dialogs (QB64_GJ_LIB based)
- **Crash Reports** - Unexpected runtime errors are trapped instead of dropping you into a modal dialog, and a report is written to `<Desktop>/DRAW-log/DRAW-crash-logs/`. Each report captures the error and its source location, OS/CPU/RAM/GPU details, window and canvas state, resolved paths, document state, and the last 32 commands you triggered — so a bug report can be a single attached file. One file per session; toggle via **Help → Capture Crash Logs**, open the folder via **Help → Crash Logs Folder...**

## Quick Start

### Essential Controls

**Tools:** 

* `B` (Brush)
* `D` (Dot/Stamp
* `F` (Fill)
* `I` (Picker)
* `K` (Spray)
* `L` (Line)
* `R` (Rectangle)
* `C` (Ellipse)
* `E` (Eraser)
* `Z` (Zoom)

**Drawing:** 

* Left-click draws with FG color
* Right-click draws with BG color (all drawing tools)

**Colors:** 

* Left-click palette swatch for FG
* Right-click for BG
* Hold `ALT` for temporary eyedropper
* `Ctrl+D` (reset defaults)
* `Shift+Delete` (BG transparent)

**Palette:** 

* Click palette name dropdown to switch palettes
* `SHIFT`+wheel for fast scroll

**Grid:**

* `'` (toggle)
* `Shift+'` (pixel grid)
* `;` (snap)
* `Ctrl+'` (cycle mode)
* `.`(bigger)
* `,` (smaller) 

**Brush Size:**

* `[` (smaller)
* `]`(bigger)
* `F6` (pixel perfect)

**Panels:** 

* `F4` (preview)
* `F5` (edit bar)
* `Tab/F10/F11` (UI) 

**Canvas:**  

* `Delete` (Edit > Clear)
* `Backspace` (fill with FG)
* `Shift+Backspace` (fill with BG) 

**View:** 

* Mouse wheel (zoom)
* Middle click (pan)
* `Ctrl+0` (reset) 

**Clipboard:** 

* `Ctrl+C` (copy)
* `Ctrl+X` (cut)
* `Ctrl+V` (paste — floats centred on the canvas)
* `Ctrl+E` (clear)

**Files:** 

* `Ctrl+N` (new)
* `Alt+O` (open .draw)
* `Ctrl+S` (save)
* `Ctrl+Shift+S` (save as)
* `Ctrl+Shift+Q` (QB64 re-export)
* `Alt+X` (exit) 

**Reference:** 

* `Ctrl+R` (toggle)
* `Ctrl+Shift`+Wheel (opacity)

**Undo/Redo:** 

* `Ctrl+Z` (undo)
* `Ctrl+Y` (redo)

See [SHORTCUTS.md](SHORTCUTS.md) for the complete, registry-generated controls reference (keyboard **and** mouse) — all rebindable via **Edit → Customize Controls**.

**Interactive cheatsheet:** <https://grymmjack.github.io/DRAW/cheatsheet.html> — the default bindings on a full keyboard (hold Shift / Ctrl / Alt to switch layers, hover a key for everything it does), plus the mouse and a searchable list.

## Command Line

DRAW can be launched with a file argument to automatically load an image or project:

```bash
# Load a DRAW project file
./DRAW.run myproject.draw

# Load an image file (PNG, BMP, JPG, GIF)
./DRAW.run image.png

# File paths with spaces need quotes
./DRAW.run "path/to/my image.png"
```

Supported formats:
- **.draw** - DRAW project files (preserves layers, blend modes, palette, tool states)
- **.png, .bmp, .jpg, .jpeg, .gif** - Image files (loads into current layer)

### Command Line Options

| Argument | Description |
|----------|-------------|
| `--help` / `-h` / `/?` / `-?` / `/h` / `/help` | Show command-line usage and exit (no graphics mode) |
| `--version` / `-v` | Show version and exit |
| `--config <file>` / `-c <file>` | Load a specific config file instead of the default |
| `--config-upgrade` | Reconcile existing config with latest defaults (adds missing keys) |
| `--reset-defaults` | Restore factory settings (overwrites config with built-in defaults) |
| `--canvas-size WxH` | Set initial canvas size (e.g. `--canvas-size 1920x1080`) |
| `--palette FILE.gpl` | Load a GIMP `.gpl` palette into the palette strip at startup, keeping its `Name:` (e.g. `DRAW art.png --palette art.gpl`) |
| `--portable` | Use portable (local-directory) config paths instead of OS-native dirs |
| `--perf` | Enable per-stage performance logging to `DRAW-perf.log` |
| `--no-color` | Plain console output (colors are also off when `NO_COLOR` is set or output is piped; `FORCE_COLOR=1` forces them) |
| `--cfg` | Print the path of the config file DRAW is using, then exit (`vim $(DRAW --cfg)`) |
| `--dirs` | Print every DRAW directory, labeled, then exit |
| `--dir-NAME` | Print one directory as a bare absolute path, then exit (`cd $(DRAW --dir-data)`). NAME: `cfg` `data` `cache` `crash-logs` `templates` `brushes` `patterns` `gradients` `palettes` `fonts` `theme` `theme-images` `theme-sounds` `theme-music` `theme-cursors` `theme-fonts` `workspaces` |
| `--option KEY=VALUE` | Override any config option for this run only (repeatable, never saved) |
| `--options-list` | List every config option with its default, then exit |
| `--workspace NAME` | Start in a workspace for this run (e.g. `--workspace annotate shot.png`) |
| `--textmode [ansi\|ascii\|petscii\|pet]` | Start on a new text-art page (ANSI 80x25 / ASCII / C=64 / PET) in the TEXTMODE workspace; with a file, open it there |
| `--new [PRESET]` · `--new-set KEY=VALUE` | Start with a new document from a NEW IMAGE preset (a SYSTEMS / QB one by name, your saved one, or a `.nip` file), no dialog; `--new-set` changes any `.nip` key (repeatable) |
| `--workspaces` | List the workspaces, then exit |
| `--capture` | Grab the screen into a new document in the Annotate workspace (hands off to a running DRAW; bind it to a desktop shortcut) |
| `--cycle LO-HI[:SPS[:fwd\|rev\|ping]]` | Add a color cycling range (repeatable) |
| `--export PATH` | Export by extension, then exit: `.draw`, `.bas` (color cycling program), `.gif` (with cycling ranges), `.lbm`, `.bbm` |
| `--export-anim PATH.gif` | Write an animated GIF of the color cycle, then exit |
| `--export-qb64 PATH` | Export a QB64 project, then exit |
```bash
# Use a specific config file
./DRAW.run --config DRAW.macOS.cfg

# Short form
./DRAW.run -c DRAW.linux.cfg

# Upgrade an existing config with new default settings
./DRAW.run --config-upgrade

# Upgrade a specific config file
./DRAW.run -c DRAW.macOS.cfg --config-upgrade

# Combine with a project file
./DRAW.run -c DRAW.macOS.cfg myproject.draw
```

### OS-Specific Configuration

DRAW automatically detects the operating system and looks for a platform-specific config file before falling back to `DRAW.cfg`:

| OS | Config File | Fallback |
|----|-------------|----------|
| macOS | `DRAW.macOS.cfg` | `DRAW.cfg` |
| Linux | `DRAW.linux.cfg` | `DRAW.cfg` |
| Windows | `DRAW.windows.cfg` | `DRAW.cfg` |

**Priority order:** `--config` argument > OS-specific config > `DRAW.cfg`

This allows you to maintain separate configurations per platform (e.g., different display scales, toolbar sizes) while sharing the same project directory across platforms.

### Auto-Detection

On first launch (or when no config file exists), DRAW auto-detects optimal settings:

- **UI Scale (master)** — A single `UI_SCALE` setting drives the whole UI together (`0` = auto-detect, `1`–`8` = explicit). When set, it derives the display scale and toolbar scale from one knob; per-widget ratios live in `DRAW.cfg` as `SCALE_RATIO_*`. Adjustable live in **Settings → Display**.
- **Display scale** — Targets 90% of desktop, picks highest integer scale up to 4x where the viewport fits (manual override via `DISPLAY_SCALE` supports up to 8x)
- **Toolbar scale** — Calculated from viewport height (>=800px=4x, >=600px=3x, >=400px=2x, else 1x)
- **Windows HiDPI** — DRAW is DPI-aware on Windows (`HIDPI_AWARE` config key, default on) so auto-detect reads the true panel resolution instead of the DPI-virtualized desktop
- **Screen dimensions** — Viewport = 90% of desktop ÷ scale, rounded to even pixels
- All auto-detected values are saved to the config file for consistent subsequent launches

## Building

```bash
qb64pe -w -x -o DRAW.run DRAW.BAS
```

## Installation

Install scripts are in the `INSTALL/` directory. Each platform has an installer that registers `.draw` file associations, installs app icons, and creates launcher entries.

### Linux

```bash
chmod +x INSTALL/install-linux.sh
INSTALL/install-linux.sh
```

Installs a `.desktop` launcher, registers the `application/x-draw-project` MIME type for `.draw` files, and installs icons into the hicolor theme. To uninstall:

```bash
INSTALL/install-linux.sh --uninstall
```

### Windows

Right-click `INSTALL\install-windows.cmd` and select **Run as administrator** (or run from an elevated command prompt). Registers the `.draw` file association in the registry with the DRAW icon and adds a Start Menu shortcut. To uninstall:

```cmd
INSTALL\install-windows.cmd /uninstall
```

### macOS

Download `DRAW-osx-x64.tar.gz` from [Releases](https://github.com/grymmjack/DRAW/releases/latest), then run the install script (or double-click it in Finder):

```bash
chmod +x INSTALL/install-mac.command
INSTALL/install-mac.command
```

This downloads the latest release archive from GitHub and extracts it to `~/Applications/DRAW/`. To uninstall:

```bash
INSTALL/install-mac.command --uninstall
```

> **macOS users:** See [INSTALL/MAC-USERS-README.md](INSTALL/MAC-USERS-README.md) for platform-specific notes on quarantine, **FreeGLUT mouse "Button Emulation"** (why Option+left-click may not pick the foreground colour — and the one-time setting that fixes it), Ctrl+Click behavior, and Parallels compatibility.

## License

See LICENSE file for details.

