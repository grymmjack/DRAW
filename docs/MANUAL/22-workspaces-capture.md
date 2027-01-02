# Chapter 22 — 🧰 Workspaces & Screenshot Annotation

<!-- films: playlist 11 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLHDy5DMRFJAI" title="DRAW in detail 11: Make DRAW yours"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 11: Make DRAW yours](https://www.youtube.com/playlist?list=PLHDy5DMRFJAI)
<!-- /films -->

> 🎯 **Goal:** Make DRAW fit the job in front of you. A workspace switches the
> whole UI to a preset (fewer panels, a smaller toolbox, other keys), and
> **Capture Screen** turns DRAW into a screenshot annotator.

---

## Workspaces

<!-- films: 11.04 -->
<a href="https://youtu.be/smEzHzlQm_8" title="Workspaces"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Workspaces](https://youtu.be/smEzHzlQm_8)
<!-- /films -->

A **workspace** is a named layout preset. It decides:
- which panels show and where they dock;
- which toolbox buttons exist, in what order, and how many per row;
- which menus and menu items appear;
- which edit bar, advanced bar and organizer buttons show;
- single-key shortcuts that only work while it is active;
- a few starting options.

A workspace is an **overlay** on your own setup. Switching to one notes how
everything is now, and leaving it puts every panel, dock and option back
exactly as it was. Nothing a workspace changes is written to `DRAW.cfg`. DRAW
only remembers *which* workspace you were in, so it reopens there.

### Built-in workspaces

The workspaces that come with DRAW fit their panels to your window: up to 900 pixels of height every panel has its automatic size, below 1200 the toolbox is smaller than on a big screen. A size you set yourself (right-click a panel, **Scale**) stays as you set it.

| Workspace | What it is |
| --- | --- |
| **Default** | The stock layout DRAW starts in (file `default-2.workspace`, once called Default 2): the workflow buttons, a 4-column toolbox (with MyPaint, Capture Screen, New from AI and Anti-Aliasing buttons; every built-in workspace but Annotate has these buttons, in this order; below them the eight retouch tools), organizer and Drawer on the left with the edit bar beside them; Layers and the advanced bar on the right; Tool Options and the Text Bar on top. **Leave Workspace** comes back here. |
| *(plain Default)* | The no-overlay base every workspace builds on (`BASED_ON=default`), not listed. `WORKSPACE_HOME=default` in `DRAW.cfg` lists it as **Default** again and makes it home (the workspace above is then **Default 2**). Moving or resizing panels in it starts a workspace of your own (see below). |
| **Simple** | Everyday drawing: the toolbox in 2 columns, File / Edit / View / Help menus, no advanced bar or power panels. |
| **Animate** | Frame-by-frame animation: the lightbox (strip, transport bar, the frames before and after side by side) with onion skin and the frame grid, and the Animation panel; the character map, 3D color space and browser are put away. On a picture without frames, `Num +` makes frames and the lightbox opens on them. |
| **Sprite** | One sprite or a short loop: the Preview (showing the current frame), the Animation panel, the Drawer and Swatches; the frame grid on, no lightbox or onion skin; the Brush; no EFFECTS / AUDIO menus. |
| **Scene** | A scene of clips and layers: Big Frame + X-sheet (the lightbox as one large pane, the X-sheet under it), the Animation panel, the Drawer and the layers; onion skin off; the Move tool; every menu. |
| **TEXTMODE** | Text art: the TEXTMODE panel, the character map, Layers and the Preview, with the Text Bar on top. |
| **RIP** | RIPscrip pictures for a BBS: RIP Button, RIP Region and RIP Select in the toolbox, the RIP panel open. |
| **Teletext** | Teletext pages: Sixel Pencil, Show Codes and Place Code in the toolbox, the TELETEXT panel open. |
| **3D** | 3D layers: Rotate, Scale, Orbit Camera and Add Light in the toolbox, the 3D panel open. |
| **Annotate** | Screenshot markup: a 1-column annotation toolbox docked left, a trimmed edit bar, the palette strip, single-key annotation tools, Rect in red, zoomed to fit. Capture Screen lands here. |
| **Photoshop** | Toolbox, organizer and Drawer on the left with the edit bar; Preview, Swatches and Layers stacked on the right; an 8-row color strip. |
| **DPaint** | The other way round: toolbox, organizer and Swatches on the right; the workflow buttons, Preview and Layers on the left, the Drawer in a narrow column; an 8-row color strip. |
| **Kitchen Sink** | Nearly every panel at once: Color Mixer, Advanced Color Picker, Pen Control, Animation, Swatches and Preview docked, the Browser in a row along the bottom. |
| **Max Art** | The Kitchen Sink arrangement with only the drawing panels showing (toolbox, organizer, Drawer, Layers, both bars), for the most canvas; an 8-row color strip. |
| **Panel Floats** | Every panel floating: no docks at all. |
| **GJ** | Toolbox and edit bar on the left, everything else docked on the right in tabbed stacks: color panels (Mixer, Advanced Picker, 3D Color Space), Pen / Animation, Swatches, Drawer, Preview, Layers. |
| **GRAFX2** | A left column of Color Mixer, Advanced Color Picker and the Browser (thumbnails), the 3D Color Space beside it; Animation, Layers and Preview on the right; the edit / advanced bars and workflow buttons along the bottom over a row of toolbox, organizer, Swatches and Drawer, Pen Control under them; the lightbox in 3 panes with the X-sheet. |
| **GRAFX2 Tall** | GRAFX2 with taller rows: Animation, Pen Control and the two color pickers (tabbed) on the left with a Browser column and the 3D Color Space; Layers on the right; a tall bottom row of toolbox, organizer, Swatches (VGA), Drawer and Preview; one big lightbox pane with a tall X-sheet. Layout locked. |
| **Tablet** | Big targets for a pen: the color strip at the top with the toolbox and organizer in a row under it; workflow buttons, Swatches, Advanced Color Picker and Preview on the left; Animation and Layers on the right; Pen Control, the Drawer and the Browser in rows along the bottom. |
| **VH** | Organizer, toolbox and Swatches in a row along the top; a left column of workflow buttons, Animation, Pen Control, Drawer and 3D Color Space, the advanced bar and a Browser column; Layers and the edit bar on the right; Preview, Advanced Color Picker and Color Mixer in a row along the bottom. Layout locked. |
| **Only Menu** | The Tablet arrangement (an earlier save of it) with the Scene / DPaint / Photoshop workflow buttons. |

### Switching

| How | |
| --- | --- |
| **View → Workspace ▸** | Every workspace, with a check on the active one, plus Switcher, Configure, Open Folder and Reload |
| **`Ctrl+Shift+W`** | The workspace switcher: the command palette filtered to `Workspace:`. Type a few letters (`ann`) and press `Enter`. |
| **Command palette** (`Ctrl+P` / `?`) | Type `Workspace:` |
| **`[WS: name]` badge** | At the right end of the status bar; click it to open the switcher |
| `DRAW --workspace annotate shot.png` | Start in a workspace **for this run only** (not remembered) |
| `DRAW --textmode petscii` | A new text-art page (`ansi`, `ascii`, `petscii`, `pet`, `vt52`, `atascii`, `unicode` or `teletext`) in the **TEXTMODE** workspace (TEXTMODE panel, character map, layers, Preview; `Ctrl+Shift+F12` switches to it and back) |
| `DRAW --workspaces` | List the workspaces (the remembered one is starred) and exit |
| **Workflow buttons** | The labelled buttons above the toolbox (below) |

DRAW starts in the workspace you were last in, **except TEXTMODE**: DRAW opens on a picture, so after a session that ended in TEXTMODE it starts in the last workspace you used before it (or home). If the file DRAW opens at startup has a TEXTMODE layer (an `.ans`, a text-art `.draw` …), it goes back to TEXTMODE.

Opening a file that lands on a TEXTMODE layer (File > Open, Open Recent, a drop, the command line) switches to the TEXTMODE workspace too, the one `Ctrl+Shift+F12` gives (or your own, if you used one based on it last). Press `Ctrl+Shift+F12` to go back to where you were. To keep the workspace as it is, set `WORKSPACE_TEXTMODE_ON_OPEN=0` in DRAW.cfg.

**There is always a way back.** Whatever a workspace hides:
- `Ctrl+Shift+W` and the command palette still work.
- **`Shift+F11`** shows everything the workspace hid, and a second `Shift+F11` hides it again. **`F11`** hides all UI here as everywhere, and a second `F11` brings back exactly the workspace's layout.
- Hidden commands keep their keys. Hiding means "not shown", not "disabled".

Things you toggle while in a workspace (opening the Color Mixer, say) last for
that session. To make them part of the workspace, save the layout (below).

### Workflow buttons

![Workflow buttons](images/ch22-workflow-buttons.png)

The workflow buttons are a panel of their own, docked above the toolbox at its
width. It has one button per workspace - in the Default workspace **DEFAULT**,
**ANIMATE**, **TABLET**, **DPAINT**, **PHOTOSHOP** and **VH**. Click one to switch to that workspace; it lights
while you are in it. Click the lit one again to go back to Default.

Like any panel you can drag it by its handle to another column or edge, float
it, or give it its own **Scale**. The buttons fill the width they get: as many
labelled columns as fit, and in a column one button wide each button shows
only its workspace's first letter - rest the pointer on a button and its tooltip names the workspace, its hotkey and what it is for. It hides with the toolbox (Tab).

Right-click a button to change the buttons:
- pick the workspace it opens (every workspace is listed, yours too);
- **Move Left / Move Right**;
- **Add a Button** (after this one; it takes the first workspace not already on a button);
- **Remove This Button**;
- **Hide Workflow Buttons**. **View → Workflow Buttons** brings them back;
- **Float** / **Dock Back** and **Scale**, as on the panel's own menu
  (right-click between the buttons).

The command palette has **Workflow Button 1** to **8** (type `workflow button 2`).
Each workspace has its own buttons: they are saved in its file as
`WORKFLOW_BUTTONS=default-2,animate,tablet` (and `WORKFLOW_BAR=1` or `0`);
the same keys in `DRAW.cfg` are for the plain Default. A button's label is the workspace's `SHORT=` name, or
its name when it has none.

### Arranging and saving a layout

Panels dock on the **left and right** edges of the window. The menu bar always
stays on top, and the status bar and color strip always stay at the bottom.

**Drag a docked panel's inner edge** (the edge facing the canvas) to resize it.
The pointer turns into a ↔ arrow over the edge. The panel snaps as you drag:

| Panel | Dragging changes |
| --- | --- |
| **Toolbox** | Button columns (1 to 8) |
| **Edit bar**, **advanced bar** | Icon columns (1 to 4) |
| **Layers** | Width in pixels (60 to 400) |

When you let go, the new size is saved:
- **In a workspace:** into that workspace. A built-in gets your own copy, which **RESET** in the configurator removes.
  That goes for **Default** too: it is a workspace like the others (see [Getting the stock layout back](#getting-the-stock-layout-back)).

Everything in the toolbox column follows its width:
- **Toolbox buttons:** more columns are added when the buttons don't fit the window height. A 1-column toolbox of 28 tools in a short window becomes 2 columns.
- **Organizer:** its four widget stacks fit into 1 to 4 columns.
- **Drawer:** as many bin columns as fit. In a narrow toolbox, the mini palette moves under the bins, and **`Shift`+wheel** over the bins scrolls them.
- **Empty space:** when a workspace hides the organizer and drawer, the column under the buttons is drawn as panel, not as a black gap.

### Moving, stacking, tabbing and floating panels

<!-- films: 11.03 -->
<a href="https://youtu.be/MQ4XKkwvIu0" title="Move and dock the panels"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Move and dock the panels](https://youtu.be/MQ4XKkwvIu0)
<!-- /films -->

Every panel can be arranged by hand, the way Photoshop, GIMP or Krita allow:
the toolbox, organizer, drawer, layers, edit bar, advanced bar, PANELS bar, I/O
bar and character map, and the Preview, Color Mixer, Advanced Color Picker, 3D Color Space, Pen
Pressure and Browser windows.

**The handle** is what you grab:
- a panel with a title strip (a tab, a collapsed slot, a docked window): the strip;
- the layers panel: its header;
- a floating edit bar, advanced bar, PANELS bar or I/O bar: the slim grip strip on top (they are too narrow for a title);
- the toolbox, organizer, drawer and bars, which have no title: hover the panel's
  **top edge** and a thin grip appears.

| Do this | And |
| --- | --- |
| **Drag a handle** | A blue preview shows where the panel will land, with a label: *new column*, *stack here*, *add as a tab* or *float here* |
| …drop on a **screen edge**, or between two columns | It gets a column of its own there |
| …drop on the **top or bottom third** of a panel | It stacks above or below that panel in the same column |
| …drop on the **middle** of a panel | It becomes a **tab** next to it |
| …drop anywhere else | It **floats** in its own window |
| **Drag the line between two stacked panels** | Moves height between them (the pointer turns into ↕) |
| **Click a tab** | Shows that panel |
| **Drag a tab strip past its tabs** | Moves the whole group (every tab) |
| **Click the chevron**, or **double-click a title** | Collapses the slot to its title strip; its height goes to the others |
| **Click a collapsed title** | Opens it again (click one of its tabs to open on that tab) |
| **Double-click a floating panel's title** | Docks it back where it was (the panels of the dock; Swatches and other plain floating windows stay) |
| **Drag a floating panel's right or bottom edge, or its corner** | Resizes it; a bar adds icon columns as it gets wider |
| **Right-click a handle** | Move to Left Edge / Move to Right Edge, Dock Along the Top / Bottom, Collapse to Title / Expand, Float / Dock Back, Reset Arrangement, and Scale (Auto or 1×–8×) on the Animation, Color Mixer, color picker, 3D Color Space, Pen Control, Swatches and Text Bar panels; **Close** on every panel but the Text Bar |
| **Click a panel's [x]** | Closes it: a floating panel has one at the right end of its title bar or grip, a tabbed or collapsed slot at the end of its title strip (it closes the tab showing). It turns red under the pointer, like the Color Mixer's. **View → Panels** brings any panel back (Organizer and Drawer are there for that too) |

**Top and bottom docks.** Any panel can also dock in a **row** along the top
of the canvas area (under the menu bar) or along the bottom (above the color
strip): the toolbox, edit bar, advanced bar, PANELS and I/O bars, organizer,
drawer, layers, Swatches, Browser, Preview and the other windows. A row is a column turned
sideways: its panels sit side by side, the toolbox and bars reflow to the
row's height (the bars lay their buttons out sideways in one even grid -
unless the bar's **SHOW DIVIDERS** / **SHOW GAPS** is on, see Customize
Toolbars), the
organizer keeps to the row's height too (when its widget stacks are too tall,
their bottom widgets move into a little grid to the right; in a row one button
high it lies flat, with Opacity and Brush Size turned on their side), and the
drawer's bins run across it. The **Advanced Color Picker** and the **Color
Mixer** lie sideways in a row: the wheel or color field shrinks to the row's
height, with the quantize slider still under the wheel; the gear and a small
triangle that opens VARIATIONS sit just right of the wheel, and the shade rows
fill even columns beyond it (the Color Mixer's MORE is a small triangle in its
title bar). A row beside the toolbox stays as tall as the toolbox. Opening
VARIATIONS or MORE makes the panel wider; short of room, the mixer leaves out
the rows that don't fit. `Ctrl`+wheel over the picker makes its ring thinner
(and the triangle inside bigger) or thicker — also Settings → Panels → **Ring
Thickness %**. The **Character Map** in a row widens its grid into the room
the row gives it, as many whole cells a line as fit. **Fit to window**
(double-click the Hand) fits the canvas between the rows.

Panels in a row can be tiny: hold `Alt` over any panel or window to see the
loupe magnify what's under the pointer, `Alt`+click to pick that color as FG
(right-click: BG), and keep the button down to drag-pick.

| Do this | And |
| --- | --- |
| **Right-click a handle → Dock Along the Top / Dock Along the Bottom** | The panel joins the innermost row on that side (or starts one) |
| **Drag a handle to the top or bottom edge of the canvas area** | A new row there (*new row along the top / bottom*) |
| …drop on the **left or right third** of a panel in a row | It goes **beside** that panel |
| …drop on the **middle** of a panel in a row | It becomes a tab next to it |
| …drop on a row's **outer or inner edge** | A new row before / after that one: rows stack |
| **Drag a row's inner edge** (the canvas side) | Makes the row taller or shorter; the canvas re-centres in the room left |
| **Drag a panel's right edge** in a row | Makes that panel wider or narrower along the row (never narrower than fits the row's height); saved with the arrangement |
| **Double-click a panel's right edge** in a row | Back to its own width |
| **`Ctrl`+wheel** over the Drawer's bins in a row | Zooms the bins: more, smaller rows of bins in the row's height, or fewer, bigger ones |

How wide the rows are is a setting: **Settings → Panels → Docks → Top/Bottom
Docks**: *Between Side Docks* (the default: the rows fill the space between the
left and right columns) or *Full Width* (the rows span the window and the side
columns sit between them). Rows are saved with your arrangement and in
workspaces, like the columns. On a small window the innermost rows hide first
so the canvas keeps some room.

The floating windows (Preview, Color Mixer, Advanced Color Picker, 3D Color
Space, Pen Control, Browser) keep their own title bar. **Drag the title bar
onto a dock target** to dock one; docked, its title bar is the handle, and
dropping it anywhere off the docks floats it again at its old size.

**Overlapping floating windows** stack like windows on your desktop: click any
floating panel or window and it comes to the front, drawn whole over the
others, and only the one in front takes clicks where they overlap.
**View → Snap Panel Edges** (on by default) makes a dragged floating panel snap
to the edges of the others and keeps them from overlapping; hold it still
against a snap for about 1.5 seconds and it lets go, so you can drop it on top
of another one. Turn it off to move floating panels freely.
A floating toolbox or drawer stops growing once its buttons or bins all show,
so no empty space is left beside or under them.

**Lock Workspace** (View → Workspace → Lock Workspace, `Ctrl+Shift+L`) freezes the whole
arrangement, so a shaky pen can't drag, dock or resize a panel by accident.
Clicks, tabs and buttons still work.

**Small windows:** when a column is too short, its lowest panels collapse to
their titles; when the window is too narrow, the outermost columns hide (the
toolbox's column last) so the canvas keeps some room. Nothing is changed in
your arrangement; widen the window and they come back.

**Reset Arrangement** (right-click any handle) returns to the classic layout,
with each panel docked on its own usual side.

Arrangements save like widths: into the active workspace (a built-in gets your
copy). In a workspace file they are the `[DOCK]` and `[FLOAT]` sections (see
[Workspace files](#workspace-files)).

### Getting the stock layout back

**Default** is a workspace too: move, dock, float or resize a panel in it, or
customize its toolbars, and your own copy of Default keeps the change. To go
back to how DRAW came: **View → Workspace → Configure Workspaces…**, pick
**DEFAULT**, press **AS SHIPPED**.

To keep Default as it is, make a workspace of your own first: **View → Workspace →
Save Current Layout As…**. Your changes then go into that one.

**Current** in the workspace list is for the plain Default
(`WORKSPACE_HOME=default` in `DRAW.cfg`). That one always keeps the stock layout:
a change made in it goes into Current, DRAW switches there, and on exit it offers
to keep Current under a name (`WORKSPACE_SAVE_PROMPT=0` turns the question off,
`STOCK_DEFAULT_LAYOUT=0` lets the plain Default keep your changes itself).
"Current" and "Default" are reserved names.

**A workspace remembers its whole layout.** Inside a workspace, everything you
change about the panels is saved into that workspace straight away, whether
you use the mouse, a key or the command palette:
- which panels show (F11 and Shift+F11 hide and show for the moment only,
  and aren't saved)
- where each panel is docked: the side, the column, the order, the tabs,
  the sizes, the floating panels
- the toolbox and bar columns, and the Layers panel's width
- where each floating window sits and how big it is, also for windows that
  aren't showing
- each panel's Scale and zoom (Ctrl+wheel over the Drawer bins, the Preview,
  the X-sheet, the 3D view, the Browser's thumbnails), its columns or view,
  and the choices in its menus. That includes the color strip's size menu,
  the Swatches panel's set and options, the Pen Control settings, the
  workflow buttons and the lightbox. Each workspace has its own workflow
  buttons, so the bar can change when you switch.

Your own settings (Default) don't change. When you switch back to the workspace,
or restart DRAW in it, the layout comes back exactly as you left it.

**Save what's on screen** from **View → Workspace ▸**:

| Item | Does |
| --- | --- |
| **Save Current Layout As…** | Asks for a name and saves a new workspace exactly as you see it: which panels show, dock sides, columns and widths, the floating panels, and where each floating window (Preview, Color Mixer, pickers, Pen, Animation, Swatches, Browser) sits and how big it is, and every panel's own setup: its Scale, its zoom (Drawer bins, Preview, X-sheet, 3D view, Browser thumbnails), its columns and view, the color strip's rows and chip size, and the choices in each panel's menu. When you're in a workspace, its toolbox buttons, menus and keys come along. DRAW switches to it. |
| **Update Workspace From Layout** | Saves the current layout into the active workspace (a user copy for a built-in) |

The configurator's **Toolbox** and **Bars** tabs also have a **Customize
Toolbars…** button that opens the window on the selected workspace.

Use the configurator only for what you can't arrange by hand: which toolbox
buttons and menus exist, the keys, and the starting options.

### The configurator

**View → Workspace → Configure Workspaces…** (also in the command palette).

- **Left:** every workspace. A check marks the one in use, a dot the one with
  changes you did not save, **YOURS** the ones with a file of your own.
- **NEW** starts an empty one, **DUPLICATE** a copy of the picked one. Both open
  on OPTIONS: type its **NAME**, then SAVE. **DELETE** takes your file away. On a
  built-in you changed it reads **AS SHIPPED** and brings back the original.
- **Tabs:**

  | Tab | Edits |
  | --- | --- |
  | **PANELS** | KEEP / SHOW / HIDE for each panel and bar, KEEP / LEFT / RIGHT for its side, and the layers width (0 = keep yours). *KEEP* means "leave it as I have it". |
  | **TOOLBOX** | Its columns, a tick per button, and **CUSTOMIZE TOOLBARS...** to put them in order ([below](#customizing-toolbars)) |
  | **MENUS** | A tick per menu on the menu bar, and single commands to hide (as the menu writes them, or by number) |
  | **BARS** | Columns and ticks for the edit bar and the advanced bar, and the organizer's buttons |
  | **KEYS** | Keys only this workspace has: a key, and a tool or a command's number |
  | **OPTIONS** | Name, description, hotkey, the tool / color / zoom it starts with, and `DRAW.cfg` values that count only here |
  | **DOCK** | Where the panels are: DEFAULT, or **AS ON SCREEN NOW**, which lists the columns and floating panels so you can edit them |

- **SAVE** writes the file (`Enter` too, when no box is being typed in). **SWITCH TO IT** saves and changes DRAW
  to it. **CLOSE** (or `Esc`), and picking another workspace, ask first when there
  are changes: SAVE, DON'T SAVE or STAY HERE.

Editing a built-in and saving makes **your own copy** in your workspaces
folder. It wins over the built-in until you press AS SHIPPED. The plain Default
is not editable, since it means "no overlay": DUPLICATE it to start one of your own.

### Customizing toolbars

<!-- films: 11.05 -->
<a href="https://youtu.be/jm7v19fmSOU" title="Customize the toolbars"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Customize the toolbars](https://youtu.be/jm7v19fmSOU)
<!-- /films -->

**View → Customize Toolbars…** (also in the command palette, or right-click the
toolbox / edit bar / advanced bar / PANELS bar / I/O bar handle → **Customize
Buttons…**) opens a floating window for changing what the toolbox and the four
bars show, in any order:

<div align="center">
  <img src="images/ch22-customize-toolbars.png" alt="Customize Toolbars" style="max-width: 5.5in; width: 85%; height: auto;" />
</div>

| Part | What it does |
| --- | --- |
| **Tabs** | **TOOLBOX**, **EDIT BAR**, **ADVANCED BAR**, **PANELS**, **I/O**: the panel you are editing |
| **Left list** | Every tool and command not on that panel yet: the toolbox tools, then the commands by category, then menu commands |
| **FIND** | Type part of a name. The first match is marked: `Enter` adds it, `Up` and `Down` mark another, `Esc` empties the field |
| **Right list** | The panel's buttons, in order. Click one to select it |
| **ADD** | Put the marked command after the selected button (or at the end) |
| **REMOVE** | Take the selected button off |
| **UP / DOWN** | Move the selected button |
| **+ DIVIDER** | A divider after the selection: the next button starts a new row |
| **+ GAP** | An empty cell |
| **COLUMNS** | How many buttons stand side by side (toolbox 1-8, bars 1-4) |
| **DIVIDER − / +** | The space a divider takes on this panel, 0-16 px. **AUTO** (the start) is the theme's size on a bar (8 in the themes DRAW comes with); in the toolbox a divider then only starts a new row |
| **SHOW DIVIDERS** | Draw a line in each divider's space (on for the bars, off for the toolbox to begin with). A bar docked in a top or bottom row then also breaks at its dividers: each group gets its own icon columns with a line between them (off, the row bar is one even grid) |
| **SHOW GAPS** | Draw a dotted outline round each empty cell (gap), so you can see where they are. In a top or bottom row a bar's gaps then take a cell too (off, they are left out there) |
| **PICTURES 1X - 8X** | How large the pictures in the two lists are. The buttons on the screen keep their size, and DRAW remembers your choice |
| **SIMULATED VIEW** | Off: the two lists show just the pictures. On: each button looks as it does on the screen now, with a frame round what is on and dim when it cannot be used. It changes only these lists |
| **UNDO** | Take back the last change; press it again to have it back |
| **RESET** | Put the panel's default buttons back |
| **DONE** | Close the window (changes are already saved) |

You can also double-click a command in the left list to add it, press **Delete** to
remove the selected button, and drag rows between the two lists: drag within
the right list to reorder, from left to right to add, or from right to left
to remove.

**Anything can go anywhere.** A tool on a bar works like its toolbox button.
A command in the toolbox runs when clicked. A command without an icon shows
up to three letters of its name in a small outlined tile (**NLY** for New
Layer), and its tooltip gives the full name and shortcut. A theme can give
those commands real icons: put `new-layer.png` (16×16) in the theme's
`IMAGES/COMMANDS/` folder, and optionally an 11×11 version in
`IMAGES/COMMANDS/TOOLBOX/` for toolbox cells.

**Edit the real panels while the window is open.** As long as Customize
Toolbars is showing, the toolbox and bars don't run anything when clicked:

- **Click** a button to select it. The window switches to that panel and the
  button is outlined on the panel and highlighted in the list.
- **Drag** a button to move it. A white line shows where it will land, on the
  same panel or on another one, so you can move it from the toolbox to the edit
  bar.
- **Drop it off every panel**, for example on the canvas, to remove it.
- **Drag a command from the left list** onto a panel to add it right there.

Close the window and the buttons work normally again.

**Changes are saved into a workspace**, never into `DRAW.cfg`:
- Every change is saved at once into the workspace you are in, **Default** too. A
  built-in workspace gets your own copy. The window shows **SAVES TO:** and the workspace name.

**AS SHIPPED** in **Configure Workspaces…** puts a built-in workspace's own
toolbox and bars back.

**The same buttons in every workspace.** View → Workspace → **Same Buttons in
Every Workspace** (also in the command palette) takes the toolbox, edit bar,
advanced bar, PANELS bar and I/O bar buttons on screen now and shows them in every workspace and in
Default. Only which buttons there are and their order are shared. Each
workspace keeps its own columns, scale, size and docking. While it is on,
Customize Toolbars shows **SAVES TO: EVERY WORKSPACE**. Your button changes
are saved into `DRAW.cfg` (`TOOLBOX_BUTTONS`, `EDIT_BAR_ORDER`,
`ADV_BAR_ORDER`, `PANELS_BAR_ORDER`, `IO_BAR_ORDER`) for all workspaces, and a column change still goes into the
workspace. Turn it off and each workspace shows its own buttons again. The
shared lists stay in `DRAW.cfg` for next time, but turning it back on takes
the buttons on screen at that moment.

A workspace built around special buttons can opt out: View → Workspace → **Keep This
Workspace's Own Buttons** (a checkmark; it saves `OWN_BUTTONS=TRUE` into the
workspace's `[TOOLBOX]`). It then shows its own buttons (or the stock ones if
it names none) while every other workspace shows the shared set, and
Customize Toolbars saves into it as usual. Annotate comes opted out, so its
markup tools stay.

### Workspace files

Workspaces are plain `.workspace` text files, INI style:
- **Built-ins:** `ASSETS/WORKSPACES/`.
- **Yours:** the folder `DRAW --dir-workspaces` prints, also reachable from View → Workspace → Open Workspaces Folder. A file of yours with a built-in's name replaces it.
- After editing by hand, use **Reload Workspaces**.
- **HOTKEY=** gives a workspace a key of its own: it switches to that workspace from any other one, and pressed again it goes back to the workspace you came from - one key toggles it on and off. It works while you type in a TEXTMODE layer too. Use Ctrl and / or Alt with a key (`ctrl+shift+f12`, `alt+t`, `ctrl+pagedown`), or an F-key alone (`f9`); a plain or Shift+ letter is refused (it is typing). The key shows beside the workspace in View > Workspace and the command palette. It is the workspace's own: a workspace BASED_ON it does not get it, and when two workspaces name the same key the first in the list keeps it. A key DRAW already uses goes to the workspace. Set it in Configure Workspaces > Options > HOTKEY, which says what the key reads as and what else uses it.

```ini
[WORKSPACE]
NAME=Annotate
DESCRIPTION=Mark up screenshots
SHORT=ANNOTATE           ; the workflow button's label (optional)
HOTKEY=ctrl+shift+f12    ; switch to it from anywhere; pressed again goes back (optional)
BASED_ON=default          ; inherit another workspace, override only what you list

[CHROME]                  ; SHOW | HIDE | KEEP
MENUBAR=SHOW
TOOLBOX=SHOW
TOOLBOX_DOCK=LEFT         ; *_DOCK = LEFT | RIGHT
LAYER_PANEL=HIDE
PALETTE_STRIP=SHOW        ; independent of STATUS_BAR
LAYER_PANEL_WIDTH=180     ; px, 60-400

[TOOLBOX]
COLUMNS=2                 ; 1-8; more are added when the buttons don't fit the height
BUTTONS=move,marquee,rect,|,ellipse,line,text,picker,crop,undo,cmd:701   ; - = empty cell, | = new row,
                          ; bar names and cmd:<action id> put commands in the toolbox
ICON.crop=my-crop.png     ; theme TOOLBOX folder, a path, or your workspaces folder
OWN_BUTTONS=TRUE          ; keep this workspace's own toolbox / edit bar / advanced bar buttons
                          ; even with View > Workspace > Same Buttons in Every Workspace on

[MENUS]
ROOTS=FILE,EDIT,VIEW,IMAGE,HELP
HIDE_ITEMS=209,NEW WINDOW ; action ids or labels

[EDIT_BAR]
ORDER=undo,redo,|,brush,eraser,cmd:701   ; the buttons in this order: bar names, toolbox
                          ; names (tools), cmd:<action id> (any command),
                          ; ws:<workspace id> (switch to a workspace), | divider, - gap
COLUMNS=2                 ; icon columns, 1-4
DIVIDER_SIZE=6            ; px a divider takes, 0-16 (left out: the theme's size; the toolbox: none)
SHOW_DIVIDERS=TRUE        ; a line in each divider's space (left out: yes on a bar, no in the toolbox)
SHOW_GAPS=TRUE            ; a dotted outline round each gap
                          ; (the three work in every toolbar section: [TOOLBOX] too)

[ADVANCED_BAR]
BUTTONS=preview,grayscale ; the older form: only these, in the default order
COLUMNS=1

[PANELS_BAR]              ; the PANELS bar (View > Panels > PANELS Bar); [IO_BAR] the I/O bar
ORDER=cmd:411,cmd:401,|,cmd:2700   ; same names as [EDIT_BAR] ORDER
COLUMNS=1

[ORGANIZER]
WIDGETS=color-mixer,brush-size,grid

[KEYS]                    ; only while this workspace is active
r=rect
R=rect-filled             ; upper case = Shift
ctrl+s=quick-save
ctrl+enter=done

[OPTIONS]                 ; any DRAW.cfg key, this workspace only
ANGLE_SNAP_DEGREES=45

[START]                   ; applied each time you switch to it; leaving
                          ; brings back the tool and color you had before
TOOL=rect
FG=#FF2040
ZOOM=FIT                  ; or a percent, 100 = 1:1

[DOCK]                    ; the arrangement, one line per column, outermost first
LEFT.1=AUTO; toolbox | organizer | drawer
RIGHT.1=WIDTH:180; layers@2 | *preview+colormixer | !browser
                          ; AUTO or WIDTH:px; | stacks, + tabs, * active tab,
                          ; @n height share, ! collapsed to its title

[FLOAT]                   ; floating panels: x,y,w,h in window pixels
pen=640,120,220,300

[WINDOWS]                 ; where the floating windows sit (DRAW.cfg keys);
SWATCHES_X=270            ; leaving the workspace puts yours back
SWATCHES_Y=230
COLOR_MIXER_X=420
COLOR_MIXER_Y=75

[PANELS]                  ; each panel's own setup (DRAW.cfg keys): scales,
EDIT_BAR_SCALE=1          ; zooms, columns, views, menu choices; written by
DRAWER_BIN_COLS=4         ; Save Current Layout and by any change you make
PALETTE_MAX_ROWS=1        ; in the workspace; leaving puts yours back
```

You rarely type `[DOCK]` yourself: arrange the panels by hand and use **Update
Workspace From Layout**. A workspace without `[DOCK]` uses the classic layout,
with each side from the `*_DOCK` keys.

**Names you can use**

| Section | Names |
| --- | --- |
| `[CHROME]` panels | `MENUBAR` `TOOLBOX` `LAYER_PANEL` `EDIT_BAR` `ADVANCED_BAR` `STATUS_BAR` `PALETTE_STRIP` `PREVIEW` `COLOR_MIXER` `CHARMAP` `COLOR_SPACE_3D` `ADV_COLOR_PICKER` `PEN_PANEL` `BROWSER` `ORGANIZER` `DRAWER` |
| `[CHROME]` docks | `TOOLBOX_DOCK` `LAYER_PANEL_DOCK` `EDIT_BAR_DOCK` `ADVANCED_BAR_DOCK` `CHARMAP_DOCK` |
| `[DOCK]` / `[FLOAT]` panels | `toolbox organizer drawer layers editbar advbar charmap preview colormixer advcolorpicker colorspace3d pen browser` |
| Toolbox buttons | `move hand zoom crop marquee marquee-free marquee-poly marquee-ellipse wand picker text eraser dot brush spray fill line polygon polygon-filled save bezier rect rect-filled export-sel smart-shapes ellipse ellipse-filled open` |
| Menu roots | `FILE EDIT VIEW SELECT TOOLS BRUSH LAYER PALETTE IMAGE EFFECTS VECT AI ANIM HELP AUDIO` |
| Edit bar | `undo redo cut copy copy-merged paste paste-in-place cut-to-layer copy-to-layer clear fill-fg fill-bg stroke flip-h flip-v scale-down scale-up rotate-cw rotate-ccw smart-guides smart-guides-snap edge-mode flip-canvas-h flip-canvas-v` |
| Advanced bar | `preview edit-bar char-map char-grid char-grid-snap tile-mode grid-cell-fill grid-brush-size fill-adjust brush-edges angle-snap grayscale ref-on ref-load ref-clear ref-adjust align-left align-center align-right align-top align-middle align-bottom distribute-h distribute-v` |
| Organizer | `color-mixer canvas-ops brush-size pattern-mode palette-ops transform-ops gradient-mode symmetry grid grid-snap color-mode` |
| `[KEYS]` / `[START] TOOL` | Any toolbox name above, plus `arrow highlight redact callout callout-reset quick-save done copy-image capture`, or a numeric action id |

`[KEYS]` takes one key (`a`, `R` = Shift+R, `1`), `ctrl+key`, `alt+key`,
`enter`, `space` or `tab`. Workspace keys win over DRAW's own while the
workspace is active. They never fire while you type text, in a dialog or menu,
or in the middle of a stroke. Menus and the command palette show the
workspace's keys, so **Ellipse Tool** reads `O` in Annotate.

---

## Screenshot capture

<!-- films: 11.14 -->
<a href="https://youtu.be/dDUWxHbkynU" title="Capture and mark up the screen"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Capture and mark up the screen](https://youtu.be/dDUWxHbkynU)
<!-- /films -->

**File → Capture Screen…** (`Ctrl+Shift+P`, also in the command palette), or
`DRAW --capture` from a desktop shortcut.

1. DRAW hides its window, waits a moment, grabs the whole screen and comes back.
2. The **region picker** shows the frozen screen:

   | Do | To |
   | --- | --- |
   | Drag | Draw a box |
   | Drag inside the box | Move it |
   | Drag a handle | Resize it |
   | `Arrows` | Nudge 1 px (`Shift` = 10) |
   | `Enter` / double-click | Use the box (no box = whole screen) |
   | `Space` | Whole screen |
   | `Esc` / right-click | Cancel |

   A loupe and the pixel coordinates follow the pointer, and the box shows its size.
3. The region becomes a **new document** in the **Annotate** workspace. A region over 4096 px asks whether to scale it down or crop it.

The document you were working on is **not** lost. If it has a name or unsaved
changes, it is set aside in DRAW's cache (no "discard changes?" question), and
**Done** (`Ctrl+Enter`) brings it back.

### Annotate tools (keys work in the Annotate workspace)

| Key | Tool |
| --- | --- |
| `R` / `Shift+R` | Rectangle / filled rectangle |
| `O` | Ellipse |
| `L` | Line |
| `A` | **Arrow**: a line with an arrowhead that stays on for every line until you pick another tool. `S` / `E` while dragging change the caps. |
| `T` | Text |
| `H` | **Highlighter**: a yellow brush on a "Highlight" layer at 45% opacity (created the first time), so it shows on light and dark art alike |
| `X` | **Redact**: drag a box; it is pixelated as soon as you let go, in blocks too large to read. One undo step per box. |
| `N` / `Shift+N` | **Numbered callout**: each click places a filled circle with the next number, in the FG color. `Shift+N` restarts at 1. |
| `C` | Crop (to the selection, or interactive) |
| `V` | Move |
| `Ctrl+C` | Copy the selection, or the whole picture, to the clipboard |
| `Ctrl+S` | **Quick save** a PNG to the screenshots folder, no dialog. The first save is named `DRAW-YYYYMMDD-HHMMSS.png`; later saves overwrite it. |
| `Ctrl+Enter` | **Done**: quick save + copy to the clipboard + go back to the document and workspace you had before the capture. When DRAW was started by `DRAW --capture`, Done **closes DRAW** instead (Shottr-style) |

These tools are also under **Tools → Annotate (WIP)** and in the command palette
(`Annotate:`), so they work in any workspace.

### Capture settings (Settings → General → Screen Capture)

| Setting | Key | Default |
| --- | --- | --- |
| Capture With | `CAPTURE_BACKEND` | `AUTO`: Windows built-in; macOS `screencapture`; KDE `spectacle`; GNOME `gnome-screenshot`; sway/Hyprland `grim`; X11 `maim` / `scrot` / `import` |
| Capture Command | `CAPTURE_COMMAND` | For *Custom Command*; `{file}` is the PNG DRAW reads back, e.g. `flameshot full -p {file}` |
| Capture Delay | `CAPTURE_DELAY` | 250 ms after hiding DRAW |
| Hide DRAW While Capturing | `CAPTURE_HIDE_DRAW` | on |
| Capture Workspace | `CAPTURE_WORKSPACE` | `annotate` (empty = stay) |
| — | `CAPTURE_SAVE_DIR` | Quick-save folder (empty = `Pictures/DRAW Screenshots`) |

> 💡 QB64-PE's own screen grab only works on Windows, which is why Linux and
> macOS use a capture tool. If none is installed, DRAW names the tools to
> install in the status bar. Wayland works through XWayland (verified on KDE
> Plasma 6).

### A global capture shortcut

`DRAW --capture` hands the capture to a running DRAW (no second window) or
starts DRAW if it is not running. Started that way, DRAW is **one-shot**:
- No splash screen; it goes straight to the grab.
- `Ctrl+Enter` saves, copies and closes DRAW.
- `Esc` in the region picker closes DRAW too.

So a shortcut gives you capture → mark up → `Ctrl+Enter`, and you're back where
you were. Bind it to a key:

- **KDE Plasma:** System Settings → Keyboard → Shortcuts → **Add New → Command or Script**. Command: `/path/to/DRAW.run --capture`. Then press the shortcut you want, for example `Meta+Shift+S`.
- **GNOME:** Settings → Keyboard → View and Customize Shortcuts → Custom Shortcuts → **+**. Command: `/path/to/DRAW.run --capture`.
- **Windows:** create a shortcut to `DRAW.exe`, add ` --capture` to *Target*, and set *Shortcut key* in its Properties.
- **macOS:** Shortcuts app → new shortcut → **Run Shell Script** `/path/to/DRAW --capture`. Assign a keyboard shortcut in its details.

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| A workspace hid the menu bar and I'm stuck | `Ctrl+Shift+W` → Default, or `Shift+F11` to show everything it hid |
| My panels came back wrong after leaving a workspace | Leaving restores the state from when you *entered*; toggles made inside it are dropped by design |
| Capture says "no screen capture tool found" | Install the tool for your desktop (see the table above) or set a Custom Command |
| The capture includes DRAW's window | Raise the Capture Delay (the window may need longer to fade on your desktop) |
| A workspace key does nothing | It only works in that workspace, not while typing, and not while a mouse button is held |
| How do I leave Annotate after a capture? | `Ctrl+Enter` (Done). Or `Ctrl+Shift+W` → Default to keep the screenshot open. `Esc` belongs to the tools. |

---

➡️ Next: [Chapter 23 — Code Layers](23-code-layers.md)
