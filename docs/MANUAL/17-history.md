# Ch. 17  ↩️ Undo, Redo & History

<!-- films: playlist 11 1 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLHDy5DMRFJAI" title="DRAW in detail 11: Make DRAW yours"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 11: Make DRAW yours](https://www.youtube.com/playlist?list=PLHDy5DMRFJAI) · <a href="https://www.youtube.com/playlist?list=PLBYvy-MhhJy0" title="DRAW Basics"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW Basics](https://www.youtube.com/playlist?list=PLBYvy-MhhJy0)
<!-- /films -->

> **What you'll learn:** How DRAW's unified history system works, why text-local undo is separate, and why you can experiment fearlessly.

---

## History System — Fearless Experimentation

<!-- films: 09 -->
<a href="https://youtu.be/C8JqdZ_7TWg" title="Undo and the history"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Undo and the history](https://youtu.be/C8JqdZ_7TWg)
<!-- /films -->

> 🎯 **Goal:** Understand the unified undo/redo system.

DRAW has **one timeline** for everything you do — drawing, transforms, layer ops, palette ops, even the import overlay. Press `Ctrl+Z` to step backward and `Ctrl+Y` to step forward.

### How history is recorded

History records **on mouse release**, automatically. There is no manual save-state command, and there is a guard against double-recording on the same frame. Each entry carries a human-readable label — *"Brush"*, *"Merge Down"*, *"Scale 2x"* — shown in the History palette and used for comments in QB64PE Project Export.

### The History palette

**View > Panels > History** shows the whole timeline as a list, one row per undo step:

- The top row is the document as it was opened or created. Below it, one row per step, named after what it did (*BRUSH*, *MERGE DOWN*, *SCALE 2X* ...). Several changes made as one step (a multi-layer flip, an effect on a text layer) are one row.
- The **current state** is highlighted, with a marker at its left. The rows after it are dimmed — they are the steps `Ctrl+Y` would bring back.
- **Click any row** to go straight to that state: DRAW undoes (or redoes) step by step until it gets there. Make a new change while back in history and the dimmed rows go, exactly as with `Ctrl+Z`.
- At the right of each row is the **layer** the step was on.
- **THIS LAYER** shows only the steps of the current layer, and follows you when you pick another one. Click it again for the whole list. It only hides rows: going back to a step still undoes the other layers' steps that came after it.
- **UNDO / REDO / CLEAR** buttons sit under the list. CLEAR (also **Edit > Clear History...**) removes every undo step after asking; the picture stays as it is.
- **Right-click** the list: Step Backward, Step Forward, Only This Layer, Clear History.
- The wheel scrolls the list (`Shift` + wheel: 10 rows); the list follows the current state as you work.

It is a dock panel like the others: dock it in any column or row, tab it, float it, resize it, close it with its **[x]**, and give it its own **Scale** from its handle's right-click menu. Workspaces remember whether it shows and its scale (`HISTORY_PANEL`, `HISTORY_PANEL_SCALE`).

### The Actions palette — record and replay

<!-- films: 11.09 -->
<a href="https://youtu.be/EX2qGWplBDE" title="Actions, record and replay"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Actions, record and replay](https://youtu.be/EX2qGWplBDE)
<!-- /films -->

**View > Panels > Actions** records what you do and plays it back, like Photoshop's Actions:

- **Sets** hold **actions**, and actions hold **steps**. Each set is a file in DRAW's data folder (`ACTIONS/<set name>.dact`) and is saved as you change it. The first time, DRAW writes a starter set, *Default Actions*: Mirror Both Ways, Rotate 180 and Gray Negative.
- **NEW ACTION** asks for a name and starts recording into it. Do what the action should do, then press **STOP**. Commands that change the picture are recorded as steps: Edit, Layer, Canvas, Select, Image and Color commands, from the menus, the command palette or their keys. Undo / redo, View and File commands, picking tools, and the palettes' own buttons are not recorded.
- **Drawing is recorded too.** While recording, a **brush stroke**, a **line**, a **rectangle**, an **ellipse** or a **fill** becomes a step: where you drew it on the canvas, the color it drew with and the brush size (an ellipse also keeps its slices and rings). Play draws it again in the same place, on the layer that is current then. Symmetry, a selection, the drawer's paint mode and the Tool Options bar apply as they are when you play. A brush stroke plays back as the path you drew, without your pen's pressure, smoothing or the pixel-perfect pass. Other tools (spray, eraser, polygons, smart shapes, text, MyPaint) are not recorded yet.
- **REC** records more steps into the selected action. If a step is selected, new steps go in after it.
- **PLAY** plays the selection: a whole set, one action, or an action starting from the selected step. A play is **one undo step** (the History palette shows it as *ACTION: name*), so a single `Ctrl+Z` takes all of it back. A step whose command DRAW no longer has is skipped, and the status bar says how many were.
- Each row has an **on** box. Turn it off and play skips that step, action or set. A step also has a **dialog** box. A step keeps the values its dialog was OK'd with and plays them back without showing the dialog. Turn the dialog box on and play shows the dialog instead, filled in with those values. The values are the dim line under the step's name; hover the step to see all of them. A dialog you cancel while recording records no step. Every **Image** and **Effects** dialog keeps its values (all but Remove Background, which always opens), and so do **Remap to Palette** and **Resize Image with Content**. Resize keeps the size you typed, or, if you only used ×2 / ÷2, those presses, so the action scales whatever image it is played on.
- Click a set's or action's triangle to fold it. Double-click a set, an action or a step (or press **RENAME**) and type its new name in the row. `Enter` or a click elsewhere keeps it, `Esc` does not. A step still does what it did, whatever you call it.
- **Order:** drag a step or an action by its name, and a line shows where it lands. An action takes its steps along. The two small arrow buttons beside **PLAY** (and **Move Up** / **Move Down** in the right-click menu) move the selected row one place; past the end of its action a step goes on into the next one.
- **Assign Key...** (right-click an action) gives the action a key of its own. **KEY FOR AN ACTION** opens: press the key, with Ctrl, Shift or Alt if you like, then OK. From then on the key plays the action. The key shows at the right of the action's row. It is an ordinary key binding, kept with your other keys and listed in **Customize Controls** under the action's name. If the key already does something else, the window names it: **TAKE IT** takes the key from that command, **ANOTHER KEY** lets you press a different one. **CLEAR** takes the action's key away. **Clear Key** lets it go; deleting the action does too. Up to 20 actions can have keys.
- **Batch...** (right-click an action) plays it on every image in a folder. Type the folder, then the folder to save the results in (it is made if missing, and each result keeps its image's name), then pick **PNG** (flattened) or **DRAW**. The document you have open is put back afterwards, with its unsaved changes, its view and its canvas recording; only its undo history is lost. Stops don't wait during a batch, and a step whose **dialog** box is on shows its dialog for every image. From the command line: `DRAW --action "Set/Action" --batch-in DIR --batch-out OUT` (File I/O chapter).
- **Insert Stop...** (right-click, or the command palette's *Actions: Insert Stop...*) puts a **stop** in an action. Pick an action and it goes at the end, pick a step and it goes after that step, and while recording it goes where the next step would. Play pauses there and shows your message with **CONTINUE** and **STOP**. The message can have several lines: `Enter` starts a new one, `Ctrl+Enter` is OK. **RENAME** or a double-click on the stop changes it later. STOP ends the play: what already ran stays, and it is still one undo step. Use a stop to remind yourself to check something, or to end an action early while you try it out. Its row reads *STOP: message*; double-click it to change the message.
- **NEW SET** / **RENAME** / **DELETE** buttons; right-click for Play, Record / Stop Recording, New Set, New Action, Assign Key / Clear Key, Batch, Insert Stop, Rename, Duplicate, Delete and Reload Action Sets. Deleting a set deletes its file. Deleting an action that has steps asks first.

Both palettes show a title strip when docked (HISTORY / ACTIONS, with a fold triangle and **[x]**). The Actions palette docks, floats, scales and closes like the History palette; workspaces remember `ACTIONS_PANEL` and `ACTIONS_PANEL_SCALE`.

### The INSPECTOR — what a layer is made of

<!-- films: 11.10 -->
<a href="https://youtu.be/NQjJIHIC2OM" title="Your drawing as code"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Your drawing as code](https://youtu.be/NQjJIHIC2OM)
<!-- /films -->

**View > PANELS > INSPECTOR** shows what the current layer is made of, and follows you from layer to layer. It docks in the bottom row under the canvas (beside the DRAW STRING panel) and is off until you turn it on. The **INSPECTOR button in the status bar**, left of the palette's name, turns it on and off too. The `<` on the divider folds the facts away, `>` brings them back. On the left are the facts: size, colors, what is selected. On the right is the source, colored as code.

| Layer | Its tabs | Click |
|---|---|---|
| TEXTMODE | **CELLS**: every cell as its character and two color digits. **ANSI CODES** (or PETSCII, UTF-8, ASCII TEXT): what the file will hold, `^` for the escape byte | A cell, or select a block: its codes light up |
| Vector | **SVG**: the whole layer. **CSS STYLE**: each object's look as a CSS rule | A row selects its object. ONLY SELECTED lists just those |
| IGS | **COMMANDS**: each command, and what it does in words. Click one to see the picture after it | The picture: the command that drew there lights up |
| RIP | **COMMANDS**: each command, and what it does in words | The picture: the last command that drew there lights up |
| Teletext | **CODES**: every row with its control codes in words. **.TTI FILE** | A cell of the page |
| 3D | **SCENE**: the lights and objects, with faces, files and the camera in the facts | A row selects the object |
| Shader | **GLSL**: the source. DOCUMENTATION explains DRAW's shaders | An arrow folds a function |
| Code | **FILES**: the program, what it includes, its form | [EDIT] opens that file |
| DRAW STRING | **STRING** | |
| AI | **PROMPT** and **COMMAND**: how it was made, and when. Your home folder is written as `~`. Layers made before this say NOT RECORDED | |
| Clip | **CELS**: which cel each frame shows, with the brush and its size and colors in the facts | A row goes to that frame |

- A layer with live effects also has **LIVE EFFECTS**: every effect's own source and settings.
- Every layer has **HISTORY**, described next.
- The inspector never changes the layer. **EDIT** opens the source in your text editor (Settings > CODE), and DRAW draws it again when you save. An effect or shader that came with DRAW is copied to your own folder first, and the layer uses the copy.
- **COPY** takes everything on the tab, folded parts too. When rows are too long for the panel, a scroll bar under them moves them sideways; so does `Alt` + wheel.
- Right-click for the tabs and the buttons as a menu. **FACTS** hides the left side, for more room.
- **[INSPECT]** in the TEXTMODE panel opens it on the file's codes. The command palette has *Inspect This Layer*.

### The HISTORY tab — your drawing as code

The INSPECTOR's **HISTORY** tab shows what you draw as QB64-PE statements, one row group per undo step, as you draw it.

```
' LAYER: Background
LINE (40, 30)-(120, 90), _RGB32(255, 85, 85), BF
CIRCLE (200, 60), 30, _RGB32(85, 85, 255)
PAINT (200, 60), _RGB32(85, 255, 85), _RGB32(85, 85, 255)
PSET (12, 140), _RGB32(255, 255, 255)
```

- **What becomes code**: lines (`LINE`), boxes (`LINE ... B` / `BF`), ellipses and circles (`CIRCLE` with its aspect; a filled one adds a `PAINT` inside), flood fills (`PAINT (x, y), colour, border` - the border is the colour that stopped the fill; a whole-layer fill is `CLS , colour`), polygons and closed shapes (`LINE` segments, plus a `PAINT` when filled), curves (`LINE` segments), smart shapes (a comment naming the shape, its outline as `LINE` and `LINE -(x, y)` rows - a round part as the short lines DRAW drew it with, a whole circle or ellipse as `CIRCLE` - and, when filled, a `PAINT` for each closed area: one per pie slice or pill segment; a 3D cube or 3D text, or a shape drawn with symmetry, in a selection, with a paint mode or a see-through colour, is listed as its pixels), brush and dot strokes (a 1-pixel stroke is the line it followed: `LINE (x1, y1)-(x2, y2)` then `LINE -(x, y)` for each turn, points in a straight line merged, a single dab a `PSET`; a wide, custom, spray, symmetric or translucent stroke - and the eraser - is listed as the pixels it changed under a comment naming it, `' SPRAY (x1, y1)-(x2, y2), colour`: a run of one colour a `LINE`, a single pixel a `PSET`; past 2,000 statements only a comment saying how many pixels and where), text (`_PRINTMODE _KEEPBACKGROUND`, `COLOR` and a `_PRINTSTRING` a line, under the text layer's `' NEW LAYER` row and updated as you type - DRAW's font is not loaded, so `_FONT` yours first), a whole layer moved with the Move tool (`' MOVE BY (dx, dy)`, then the picture moved: `_COPYIMAGE`, `CLS`, `_PUTIMAGE`), and DRAW STRING layers (one `DRAW` with its start and its variables' values written in; when you change the string later, the earlier `DRAW` becomes a comment - *DRAWN AGAIN BELOW* - so only the current one draws). Anything else is a comment with its undo label: `' FLIP H`, `' NEW LAYER`.
- **It follows the history.** The newest step is lit (blue with yellow text) and scrolled into view. Undo dims the steps after the undo point (they are redo); redo lights them again; a new step after an undo replaces them, as in the History palette. A `' LAYER: name` row marks where the work moves to another layer; rows on other layers than the current one are dimmed.
- **COPY** puts the rows on the clipboard (not the dimmed redo rows), ready to paste into a program with a 32-bit screen (`SCREEN _NEWIMAGE(w, h, 32)`). **CLEAR** starts the listing from here (it deletes nothing; the count on the panel says *SINCE CLEAR*). **SHOW ALL** shows everything again.
- **SAVE .BAS** writes the whole history (not only what came after CLEAR, not the redo steps) as a QB64-PE program you can compile and run: a 32-bit screen the size of the canvas, the statements, `SLEEP`. When you drew on more than one layer, each layer is drawn on an image of its own (`LAYER1&`, `LAYER2&` ...) and the images are put on the screen bottom to top at the end, as DRAW stacks them - layer opacity and blend modes are not written.
- **EXACT** (the button says *EXACT: ON* / *OFF*; `CODE_VIEW_EXACT` in DRAW.cfg) writes every drawing step as the pixels it changed - a run of one colour a `LINE`, a single pixel a `PSET`, after a `_DONTBLEND` - so the program draws your picture to the pixel. With EXACT off you get QB64's own `LINE`, `CIRCLE`, `PAINT`..., which read like code: lines, boxes, fills, dots and 1-pixel strokes come out the same, but `CIRCLE` does not draw an ellipse exactly as DRAW does. Text and DRAW STRING layers stay `_PRINTSTRING` and `DRAW` either way. COPY gives you the rows as they are, on one screen in the order you drew them; SAVE .BAS keeps the layers apart (above).
- **Folding.** A step of two or more rows has an arrow left of its first row: click it to fold the step to that row (then `+n`, the rows it hides) or open it again. A step of more than 20 statements - a spray, the eraser - starts folded; Settings > CODE > INSPECTOR > **AUTO-COLLAPSE LONG STEPS** turns that off, and **MORE THAN** sets the number. A step you fold or open by its arrow stays that way. COPY and SAVE .BAS always take every statement, folded or not.
- **Rows and the canvas.** Point at a row and DRAW outlines on the canvas what that step drew (a shape's own box, else the pixels it changed). Click a row to go back - or forward - to that step, as clicking a row of the History palette does. Right-click a row for a menu: *Go to This Step*, *Copy This Line*, *Copy All*, *Clear*, *Show All*, *Exact* (a check when on) and *Save .BAS...*. The outline's colour is the theme key `CODEV_OUTLINE`.
- Coordinates are canvas pixels and colours `_RGB32(r, g, b)` (`_RGBA32` when not opaque) - also when a palette is loaded: the picture is 32-bit, the palette only colours to pick from. A row too long for the panel ends in `..`; point at it and its tooltip shows the whole statement. The listing is built from the undo history, so it goes back as far as the history does.
- **SETTINGS** (the last button, and *Settings...* in the right-click menu) opens Settings > CODE at its **INSPECTOR** section: the list's **FONT** - QB64's own 8X8 (the default), 8X14 or 8X16, or **FILE**: any TTF / OTF font file at a size, drawn monospaced so the code still lines up - untick **MONOSPACED** for a proportional font, which otherwise shows gaps between its letters. The rows grow with the font.
- The panel docks, floats, scales and closes like the other panels; workspaces remember `CODE_VIEW_PANEL` and `CODE_VIEW_PANEL_SCALE`, and Settings > PANELS has its scale. `INSPECTOR_FACTS` in DRAW.cfg turns the facts off. Its colours are theme keys (`CODEV_BG`, `CODEV_KEYWORD`, `CODEV_NEW_BG` ...), and Theme Edit shows them on the panel.

### Canvas recording — a time-lapse of your work

<!-- films: 11.11 -->
<a href="https://youtu.be/OE8hIXghJss" title="Time-lapse of your picture"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Time-lapse of your picture](https://youtu.be/OE8hIXghJss)
<!-- /films -->

DRAW records how a picture comes together, so you can play it back as a time-lapse:

- **It is on by default** and costs little: a frame is added only when a change is committed (a step, an undo, a redo), and only the part of the picture that changed is kept. Text you type counts too: while a text or TEXTMODE layer is being edited, each typing pause, undo or redo is a frame, so ANSI art records as you type it, not only when you finish editing.
- **The REC badge** at the right of the status bar shows it: a red dot and *REC* while recording, *REC PAUSED* (grey) when paused, *REC OFF* when it is turned off. **Click** it to pause or resume recording for this document; **right-click** it to open the viewer. While paused, nothing is recorded; when you resume, everything that changed meanwhile becomes one frame.
- **The recording is saved inside the `.draw`** (and inside a PNG saved with Ctrl+S), so it travels with the file. Older DRAWs open the file and simply ignore it. **Save As** asks whether to keep the recording in the new file; answer *No* to share a copy without it (later saves of that document leave it out too).
- **View > Canvas Recording...** plays it: PLAY / PAUSE, step to the first or last frame, drag the bar to scrub, set the speed in the **FPS** field (1 - 240 frames a second: click it and type a number, then `Enter` or click elsewhere - `Esc` keeps the old one; the mouse wheel over it steps by 1, `Shift`+wheel by 10, a middle-click puts back 10; the viewer keeps it until DRAW closes). `Space` plays, `←` / `→` step, `Home` / `End` jump, `Esc` closes. **EXPORT APNG...** writes an animated PNG (each frame shown for the chosen speed, the last held two seconds); **EXPORT GIF...** writes an animated GIF the same way (GIF timing is in hundredths of a second, so it tops out at 50 frames a second; a picture with more than 256 colours gets the 256 that fit it best); **EXPORT PNGS...** writes every frame as `name_0001.png ...`; **EXPORT VIDEO...** writes a video (below). **1X | 2X | 4X | 8X** is how big the files are (pixel-sharp). Tick **OPEN AFTER EXPORT** and each export opens in the app your system uses for that kind of file (a PNG sequence opens its first file); DRAW remembers the box (it is also in Settings > General > Canvas Recording). The **LOOP** row sets how an exported APNG or GIF plays: unticked it plays once; tick **LOOP** and choose **FOREVER**, or **TIMES** with the number of times it plays (click the number and type 1 - 999, or use the wheel). PLAY in the viewer follows it too, holding the last frame two seconds before it starts again. DRAW remembers the row, and Settings > General > Canvas Recording has it as Loop Exports, Loop Forever and Loop Times.
- **Only a part of it (trim)**: the two markers over the bar say where the exports begin and end. Drag them, or press `I` (in) and `O` (out) at the frame shown. All four exports write only that part, PLAY keeps to it, and `Home` / `End` go to its ends. **Middle-click** the markers' strip to take the whole recording again. Nothing is deleted: the recording itself stays complete.
- **EXPORT VIDEO...** writes an `.mp4`, or a `.webm` where [ffmpeg](https://ffmpeg.org) is installed, at the FPS and size chosen above, with the last frame held two seconds. Transparent parts show as a checkerboard, because a video has no transparency. While it works the button reads **STOP** (`Esc` does the same) and leaves no half-made file. On Windows and macOS an `.mp4` needs nothing else; on Linux DRAW needs ffmpeg for video.
- **From the command line**, without opening a window you have to touch: `DRAW art.draw --export-recording art-timelapse.apng` (or `.gif`, `.mp4`, `.webm`, or `.png` for a numbered sequence `art-timelapse_0001.png ...`); `--recording-range 5-40` takes only frames 5 to 40 (`5-` = from 5 to the end); `--recording-fps N` sets the speed (default 10) and `--recording-scale 1|2|4|8` the size. DRAW prints `wrote PATH` or `FAILED PATH: why` and exits; a file with no recording fails with *the document has no canvas recording*.
- **Edit > Canvas Recording > Restart Here...** starts the recording over: frame 1 becomes the picture as it is now and every frame before it is dropped (it asks first). Use it to build up the pieces of a picture with the recording on, then start the time-lapse once they are assembled. In the viewer, **START HERE** does the same afterwards: scrub to a frame, click it, and the frames before that one are dropped.
- **Edit > Canvas Recording > Delete...** removes the document's recording (it asks first); recording then starts again from the picture as it is. **Edit > Canvas Recording > Pause** is the same as clicking the badge.
- **If you don't want any record**, turn off **Edit > Canvas Recording > Record Canvas** (or Settings > General > Canvas Recording > *Record Canvas*): nothing more is recorded or written. *Recording Limit (MB)* caps a document's recording (default 64 MB); above it the oldest frames are merged in pairs, so the start and the end are always there.

<div align="center">
  <img src="images/ch17-canvas-recording.png" alt="Chapter 17 - CANVAS RECORDING" style="max-width: 5.0in; width: 75%; height: auto;" />
</div>

### Multi-layer awareness

When an operation affects multiple layers (a multi-layer select-and-flip, a Smart Erase across visible layers, a group merge, etc.), DRAW records a single composite history step. Smart Erase additionally tracks per-layer erasure so undo / redo behaves intuitively per layer.

### Text-local undo

The text tool has its own 128-state local history while you are editing a text layer. `Ctrl+Z` and `Ctrl+Y` operate on that local history during text entry — typo experiments don't pollute the global timeline. As soon as you commit (`Esc`), the entire edit becomes a single global history entry.

### Try things

The single biggest productivity unlock in DRAW is: **try things**. Symmetry, palette ops, blend modes, custom-brush fills, and transform overlays are all undoable. There is no "save first" anxiety — `Ctrl+Z` always works.

> 💡 **Tip:** When you make a destructive-looking change (palette ops, image adjustments), don't try to remember the parameters. Just `Ctrl+Z` and `Ctrl+Y` to flip-flop and visually compare.

---

## Walkthroughs: recording the whole window

<!-- films: 11.12 -->
<a href="https://youtu.be/NAA3LWrc5vE" title="Record a walkthrough"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Record a walkthrough](https://youtu.be/NAA3LWrc5vE)
<!-- /films -->

Canvas recording keeps your *picture* as it grows. A walkthrough keeps *how you did it*: the
whole DRAW window with its menus and panels, where the pointer was, what you pressed and how
hard you pressed the pen.

1. **View > WALKTHROUGH > RECORD...** (`Ctrl+Alt+W`), choose, press RECORD.
2. Work. **REC**, the time, **PAUSE** and **STOP** are at the right end of the status bar. They are not in the recording.
3. **STOP** (or `Ctrl+Alt+W` again). The recording opens and plays.

| Row | What it does |
|-----|--------------|
| RECORD | WHOLE WINDOW, or CANVAS ONLY: what is between the panels |
| FRAMES / S | the most pictures a second. Nothing is kept while nothing changes |
| COUNT DOWN | time to get ready. `Esc` stops it |
| SHOW LIVE | your keys (and pen, and mouse buttons) on your own screen too, for a live stream. They go when the recording stops; the next one shows them again. **View > WALKTHROUGH > KEYS ON THE SCREEN** turns them on or off for now, also without recording |
| FILE WINDOWS | HOLD THE PICTURE: while OPEN or SAVE is up nothing is recorded, so your folders and file names stay yours |
| TYPED TEXT | SHORTCUTS ONLY: letters you type into a text or a window are not kept as keys. What you see on the canvas is |

Want to say something at this point? `Ctrl+Alt+B`, or **BUBBLE** beside PAUSE, drops a speech
bubble where the pointer is. You write its words afterwards, in the player.

The files (`.walk`) are in the folder **View > WALKTHROUGH > SHOW THE FOLDER** opens. Only the
parts of the window that change are kept, so they stay small. If DRAW or the computer stops in
the middle, the recording is there up to its last second.

### Playing one

**View > WALKTHROUGH > OPEN...** plays a recording. So does any other way to open a file: *File > Open*,
the browser, dropping the `.walk` on DRAW, or `DRAW my.walk` on a command line. Your picture stays as it is. `Space` plays and pauses, `Left` / `Right` go one
picture back or on, `Home` / `End` to its ends, and the bar can be dragged. Pull the window's corner
to make it larger.

The pointer looks as it did while you worked: the brush, the bucket, the hand ... (older recordings show an arrow).
What you did is drawn on top of the picture, not into it, so you can change it whenever you like:

| Row | What it does |
|-----|--------------|
| SHOW | POINTER with a ring at each click, KEYS with the command they ran (also `Ctrl`, `Shift` or `Alt` held by itself, and the tool you pick in the toolbox), mouse BUTTONS and wheel, PEN pressure (when one was used) |
| PLACE | which corner of the canvas they are in. Where a bubble stands there, they move beside it |

How they look is on the LOOK tab beside it: see *How it looks* below.

### Bubbles, pauses and cuts

<!-- films: 11.13 -->
<a href="https://youtu.be/e2bOnIB_REc" title="Edit a walkthrough and save it"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Edit a walkthrough and save it](https://youtu.be/e2bOnIB_REc)
<!-- /films -->

Under the picture is the time line: your keys, the mouse, and what you add. Click in it to go
there. The pictures themselves are never changed, so everything can be taken back (`Ctrl+Z`), also
another day: it is kept in the recording.

| Button | What it does |
|--------|--------------|
| + BUBBLE | a speech bubble here. Type its words; drag it on the picture, and its yellow point to what it is about |
| + PAUSE | the picture stands still here. LASTS says how long |
| CUT | takes the marked part out. A thin red line shows where; pick it and REMOVE brings the part back. This is also how to trim the start or the end |
| FASTER | plays the marked part 2, 4, 8 or 16 times as fast |
| REMOVE | the picked one goes (`Delete`) |

**Marking a part:** drag in the TIME row. A click there takes the mark away. Drag a bubble or a
pause along its row to move it, or its right end to make it last longer.

**Zooming in:** turn the wheel over the time line and it grows where the mouse is; `Shift`+wheel, or the
bar under the rows, moves along. `+`, `-` and `0` (all of it), or the buttons under it, do the same.

**SNAP:** what you drag sticks to its neighbors when it comes near, and a yellow line shows where. SAME ROW looks only
at its own row, ALL ROWS also at keys, clicks, cuts and the marked part, OFF at nothing.

| Key, with a bubble or pause picked | Moves it by |
|-----|--------------|
| `Left` / `Right` | 1 frame |
| `Shift` + `Left` / `Right` | 10 frames |
| `Ctrl` + `Shift` + `Left` / `Right` | one second's frames |

A zoom moves with them, too. With nothing picked the same keys move the play line.

| Row of a bubble | What it does |
|-----|--------------|
| STAYS | how long it shows, its typing included |
| TYPES | letter by letter: SLOW, NORMAL or FAST, or AT ONCE |
| HOLD | does the picture wait? NO: it goes on. TYPING: it waits until the words are there. ALWAYS: as long as the bubble shows |

A bubble without words shows only in the player, not in a video.

**Formatting:** marks in the words, as in Markdown, make parts of them stand out. They are not typed out and not
counted, and each look of a bubble has its own way to show them.

| You type | It shows |
|-----|--------------|
| `` `Ctrl+N` `` | a key cap for each key. Also good for `` `Click` `` |
| `**words**` | bold |
| `*words*` | light: white, or black on a light bubble |
| `__words__` | underlined |
| `==words==` | marked, as with a highlighter |
| `~~words~~` | struck out |
| `[words]{red}` | in a color: red, gold, green, blue, pink, gray, white, or any one as `[words]{#FF8800}` |

How each of them looks is up to you: see *PART* under *How it looks*. They can stand one in the other: `[**both**]{green}`. A mark without its partner is an ordinary letter, and so is one
after a `\`.

### Zooms: nearer where you draw

DRAW's window is large and what you draw is small. So the picture moves in while you draw, and out again
afterwards. **New recordings do this by themselves**: every stroke gets a zoom, and so do three clicks or more in one
place. Strokes soon after one another and near each other share one, and the picture stands still round all of
them. What you do in a window, a menu or a panel never moves it. The bubbles, the pointer and the boxes for keys keep their size.

They are blocks in the **ZOOM** row of the time line. Where two of them touch, the picture glides from one place to
the other (a pan). Press one and the **ZOOM** tab opens, with **ALL OF IT**: the whole picture, and a frame round what the video shows.

| To | Do this |
|-----|--------------|
| look at another place | drag the frame |
| go nearer, or less near | drag a corner of the frame, or ITS ZOOM |
| begin or end it at another time | drag the block, its start or its end; the arrow keys move it, too |
| make one | **+ ZOOM**: here, round the pointer. Inside a zoom the picture goes on from there to a new place |
| take one away | **REMOVE** (`Delete`) |

A zoom you changed is yours: it stays as it is, and none is made by itself where you moved or removed one.

| Row of the ZOOM tab | What it does |
|-----|--------------|
| VIEW | THE VIDEO, or ALL OF IT with the frame |
| BY ITSELF | do new recordings get zooms? |
| HERE | MAKE THEM HERE, for a recording that has none (all those you made before there were zooms), or TAKE THEM AWAY: your own stay |
| NEAR | how near at most. A wide drawing is shown less near, so all of it is in view |
| GLIDE | how long the way in, out or across takes |
| STAYS | how long it stays near when the drawing is done |
| TOGETHER | strokes not further apart than this share one zoom |
| A BUBBLE | OUT IF NEEDED: all of the picture where the bubble, or what it points at, is not in view. OUT: for every bubble. STAY: a bubble changes nothing |

The settings are for this recording and the next new ones. `Ctrl+Z` takes a change back, RESET brings DRAW's own.

### How it looks

The **LOOK** tab at the right of the player sets the font, colors and shape of the bubbles, and of the boxes for
keys, mouse and pen. **FOR** says whose look it is: THIS BUBBLE (the picked one; with none picked, the next new
one), ALL BUBBLES (only what you change goes to each of them) or KEYS + MOUSE.

| Row | What it does |
|-----|--------------|
| STYLE | everything at once: DRAW, PAPER, C=64, COMIC (a cloud with dots, for a thought), NOTE (a sticky note), CAPTION, NO BOX (only letters with a line round them) |
| SAVE AS A STYLE... | keeps this look under a name, for every recording. It then has a button of its own under OWN; DELETE... takes it away again, bubbles that have it keep it |
| PART | what the rows below are about: the BUBBLE, or one kind of formatting in its words. See below |
| FONT | pixel letters: DRAW, 8 X 8, VGA, C=64. Normal ones: HAND, PLAIN, or FILE... for any .ttf or .otf font |
| LETTERS | how large, in pixels of a picture 1080 high: a video looks the same at 720P and at 4K |
| ALIGN | the lines of the words: LEFT, CENTER or RIGHT |
| TEXT, FILL, LINE | their colors. The square opens the color window with your palette, the small ones are quick picks |
| SOLID | how much of the picture shows through the fill |
| WIDTH | how thick the line is; 0 = no line |
| SHAPE | BOX, ROUND, PILL, CLOUD, NOTE or NONE |
| TIP | how it points: a WEDGE, a LINE, DOTS, or NONE |
| SHADOW | NONE, HARD or SOFT |
| EDGES | SHARP is made of dots like DRAW's own window, SMOOTH is anti-aliased. A pixel font starts sharp, a normal one smooth |
| POINTER | with KEYS + MOUSE: PLAIN, or a SPOT of color round the arrow so it is easy to find, with its own color, SOLID and SIZE |

**PART: the formatting in the words.** KEYS, BOLD, LIGHT, UNDERLINE, MARKED and STRUCK have the same rows. TYPE IT shows
how you write it. By itself each looks right for the bubble it is in, dark or light, pixel letters or smooth; a style
you save keeps what you changed.

| Row | What it does |
|-----|--------------|
| FONT, SIZE, WEIGHT | another font (SAME = that of the other words), 50 to 200 % as large, NORMAL or BOLD |
| TEXT, FILL, LINE | the colors of the letters, of what is behind them and of the line round that. SAME = as the other words, NONE = nothing |
| WIDTH | how thick the line is; of a key cap, how high its edge |
| SHAPE | what is behind the words: BOX, ROUND, PILL or KEY CAP |
| LINES | a line UNDER the letters or THROUGH them |

**COLORS** says what `{red}`, `{gold}` and the other names stand for. RESET sets only the part that is shown back.

A new bubble looks like the last one you changed. The ring at a click and the bar for the pen's pressure take the
line color of KEYS + MOUSE. `Ctrl+Z` takes a change to a bubble back; RESET sets the look that is shown back to DRAW's own.

### Saving a video

**SAVE VIDEO...** in the player makes a file to share. What you chose to show on top is in it.

| Row | What it does |
|-----|--------------|
| FORMAT | **MP4** plays everywhere. **WEBM** is smaller yet, for web pages. **GIF** shows where no video does: 256 colors, 15 frames a second, a large file. **PNG FRAMES** makes a new folder with a file for every picture, for a video editor |
| SIZE | **SHARP**: every dot of DRAW's becomes 2 x 2 pixels, so small letters stay crisp, and the file is often the smallest. 720P or 1080P: it is made to fit, never enlarged; small letters get a little soft. AS RECORDED keeps every pixel of the window |
| QUALITY | SMALL, GOOD or BEST (MP4 and WEBM) |
| STILL TIME | where nothing happens for more than two seconds: KEEP it, SHORTEN it to one second, or CUT OUT. A bubble or a pause is never shortened |
| FADES | **START + END**: the video comes out of black and goes into black, half a second each. **AT CUTS TOO**: also where you cut a part out |
| PART | ALL, or only the MARKED PART of the time line |
| SOUND | NONE, or a SOUND FILE under it: music, or a voice you recorded (`.wav`, `.mp3`, `.ogg`, `.flac`; MP4 and WEBM). It starts with the video and fades out where the video ends |

Under IT BECOMES stands about how large the file will be and how long it takes: DRAW tries it with short bits from ten
places of the recording, a few seconds after each change.

While it works a bar shows how far it is, how much is written and how long is left. **SHOW THE PICTURE WHILE IT IS MADE** puts the picture it is at into the window; off, it is done sooner. You can switch it while it works. **BEEP WHEN IT IS DONE** plays three notes at the end, so you can do something else meanwhile. **STOP** ends it and leaves nothing behind. The
recording stays as it is, so you can save it again in another way.

DRAW uses [ffmpeg](https://ffmpeg.org) when it is on your computer. Without it, Windows and macOS make the MP4
with their own encoder; WEBM and GIF, and every video on Linux, need ffmpeg. DRAW looks for it in
your PATH and the usual folders; `WALK_FFMPEG=` in the config names another one.

---

➡️ Next: [Chapter 18 — Real-World Pixel Art Workflows](18-workflows.md)
