# Changelog

What changed in each DRAW release, newest first. A walkthrough of a major release, with
screenshots: [3.0.0](docs/VERSION-3.0.0.html) · [2.0.0](docs/VERSION-2.0.0.html) ·
[1.0.0](docs/VERSION-1.0.0.html). Downloads: [Releases](https://github.com/grymmjack/DRAW/releases).

## Unreleased

- **BLINKING TEXT** on ANSI and UNICODE layers: a BLINK button beside ICE COLOR, on the canvas (VIEW > BLINKING), in `.ans`, `.utf8ans`, `.xb`, `.bin` and as a GIF that blinks. ICE COLOR turns blinking into bright backgrounds and back (manual Ch. 7).
- Changed: a text art file without SAUCE, or one that says no iCE colors, opens blinking as DOS shows it. ICE COLOR makes it bright backgrounds.
- Fixed: a blinking file opened and saved again had lost its blinking.
- **IGS LAYERS**: opens `.ig` files, the Atari ST's BBS graphics (Instant Graphics and Sound), as a layer that keeps every byte. PLAY shows and sounds it as a caller had it, step by step or at a modem's speed, and so does MODEM PREVIEW; the INSPECTOR says what each command does, sounds by name (SOUND 8 - LONG BELL). The palette is the picture's own colors, and while it plays the ones of that moment. A file that waits for its caller waits for you: press a key, type a line or click a zone. `--igs` on the command line. `--export OUT.wav` is its sound (manual Ch. 25).
- **DRAWING ON IGS LAYERS**: DRAW's tools write Instant Graphics: lines, boxes, curves, fills with the ST's patterns, text in all six sizes, turned and styled. Put things in anywhere in the file, pick and move what is there with the Move tool, add pauses, sounds, loops and copies of a part of the screen, let a box move over the picture, wait for a key or a click and make zones to click on. File > NEW > SYSTEMS > ATARI ST IGS starts one.
- **MUSIC AND SOUNDS FOR IGS**: the IGS X-SHEET (`Num 8` on an IGS layer) shows the file in time. Put the ST's twenty sounds where you want them, and write tunes on a piano roll with three voices and twenty instruments, or paste a `PLAY` string.
- **ANY PICTURE AS IGS**: File > EXPORT IGS PICTURE writes what you see as Instant Graphics commands that draw it again pixel for pixel, and Layer > NEW LAYER OF KIND > IGS LAYER FROM THE PICTURE makes a layer of it to go on with. It can be drawn unseen and appear at once.
- **AN IGS FILE AS A VIDEO**: the IGS panel's EXPORT writes it as it plays, as an `.mp4` with its sound or as an animated GIF.
- **VT-52 AND ATASCII**: two more kinds of text art, the Atari ST's (LOW, MEDIUM and HIGH screens) and the Atari 400 / 800's (its own characters, any hue). `.vt52` and `.ata` open, save and play in MODEM PREVIEW; two SYSTEMS in File > NEW; CONVERT TO makes both from a picture; `--textmode vt52` / `atascii` (manual Ch. 7).
- **THE ATARI ST'S OWN LETTERS**: its three system fonts (6x6, 8x8, 8x16) and their doubled sizes, in the font list's ATARI folder; VT-52 and IGS use them. Gathered and shared by Josh Renaud of [Break Into Chat](https://breakintochat.com).
- **Files of old machines open in their machine's shape**: a 640 x 200 Atari ST picture as tall as on its monitor, no switch to find. `.ig`, `.rip`, `.vt52`, ATASCII, PETSCII, teletext and the machine picture formats; a click on the status bar's PX box shows square pixels, and a `.draw` opens as it was saved (manual Ch. 11).
- **The drawing tools on text layers**: ANTI-ALIASING is off there by itself, as a cell has no soft edges (lines lost pieces, the spray stayed pixels), and back on your other layers. A polygon's sides are cells as you place them. Erasing on a VT-52 or ATASCII page leaves the screen's color, not a hole.
- **GRADIENT ON** works with the drawing tools: a filled rectangle, an ellipse, a thick line gets the TEXTMODE gradient, and the tool stays. A gradient keeps to the selection.
- ATASCII's HUE, SCREEN and LETTERS are blocks of color to click, with their numbers beside them.
- Fixed: the Fill tool on a VT-52 page stopped after two rows, the preview of a line had gaps in it, and an empty page changed to VT-52 kept the color of its old kind.
- The palette strip of a VT-52 or ATASCII layer is the colors it has: two on ATASCII, following HUE, SCREEN and LETTERS.
- Fixed: a marquee snapped to the grid was one pixel too large, so a stroke got out of it by a cell. On a character grid it takes whole characters now.
- Fixed: grid lines came out unevenly thick or spaced with TRUE PIXEL SHAPE and at odd zooms.
- The font list shows the PETSCII, ATASCII and Atari ST fonts beside QB64's, not only inside their folders.
- Fixed: a `.psf` font of version 2 showed the wrong characters.
- HELP > CREDITS names the people behind the Atari work: Larry G. Mears, Steve Turnbull, Kevin Moody, Anthony Rau and Josh Renaud.
- Fixed: ENTER held a moment too long in a number box or FIND of the TEXTMODE panel also moved the text cursor down.
- **SIXEL that fits the caller's screen**: FIT TO in the EXPORT window makes the picture as large as an 80X24, 80X25, 80X50 or 132X24 terminal (or your own size) shows, with a row left free for the prompt; the preview is that screen. `--export-set FIT=80X24` on the command line (manual Ch. 10). Asked for by nolageek on r/bbs.

## 3.5.1

Made for 3.5.0, a few hours too late for it: trackpads on a Mac, small laptop screens, and sixel with a preview. Who downloads
3.5.0 now gets this version.

- **SIXEL** in the EXPORT window: DITHER %, several layers or frames as files of their own, and the picture as the terminal will show it. File > MORE EXPORTS > EXPORT SIXEL opens it there; it asked only for a name (manual Ch. 10).
- **TRACKPAD** [macOS] (manual Ch. 11): two fingers move the canvas, a pinch zooms at the pointer, a double-tap with two fingers fits the picture and the next one goes back. A Force Touch trackpad ticks under your finger when a drag snaps to something. Over panels and in windows two fingers scroll. A mouse wheel works as before, and SETTINGS > GENERAL switches it off, or only the glide after a flick (#172).
- Fixed: while a tooltip was about to appear, or a selection's outline moved, a panel under the pointer could count as canvas.
- Fixed: on a laptop's screen DRAW's window could not be made smaller than 90% of it. Two thirds is the most it asks for now; menus that don't fit are behind `>>` (#172).
- Fixed: a panel with no room in a narrow window still showed an outline and a red X over the menu bar when the pointer was there, and a click hid it for good (#172).
- Fixed: on a screen 900 pixels high, in full screen, the workspaces that come with DRAW had panels made for a large one (#172).
- **THEME EDIT** has its own part of the manual (Ch. 12): start it, the inspector, colors, icons, pointers, saving, giving a theme away.
- Fixed: in a theme with a `COLORS=` line (the ten made of colors), a color saved in THEME EDIT came back as another one after the
  next start. It is now saved with the word `EXACT`, and the line leaves it alone.
- Fixed: a theme without the picture of a toolbox button showed a black square. It takes DEFAULT's now, and so do pointers.
- Fixed: a color of a window's buttons, fields or tabs changed in THEME EDIT did not show in the open window, and some not in one opened later. Both have it at once now.

## 3.5.0

Layers that are not pixels, real files for 36 old systems, lessons recorded as videos, new windows everywhere, and
your own look for all of DRAW.

- **Heads-up**: a project that uses the new kinds of layers (vector, 3D, shader, code, RIP, teletext, UNICODE) needs DRAW 3.5.0.
  Building DRAW yourself needs QB64-PE 4.8.0 or newer.

- **TEN THEMES** (manual Ch. 12): HIGH-CONTRAST, PAPER, PLUM, CANDY, SYNTHWAVE, WORKBENCH, C64, DOS-BLUE, GRAY-95 and GREEN-SCREEN.
- **STYLE MAP** (EDIT, or SETTINGS > APPEARANCE; manual Ch. 12): make DRAW's own look yours. DRAW is shown as a large picture: click a part and give it colors, for that part alone, its whole group or everything. OK, CANCEL and DELETE buttons, sliders, checks and lists have colors of their own, the pictures on the buttons have HUE, SATURATION, BRIGHTNESS and CONTRAST of their own, and a part can take the look of another theme or of one you saved. A pipette takes any color you see. Your artwork is never touched, and the themes look as before until you change something.
- **SLIDERS** (manual Ch. 2): a large tick in the track marks the default, where a middle-click goes, and small ones mark the steps. The STYLE MAP (CONTROLS) has a color for each piece of a slider and says how much of it shows, down to none. All twelve themes have their own.
- Fixed: in the windows for CRT EFFECT, blending an effect, GRADIENT, NEW IMAGE, EXPORT and WALKTHROUGH, and in the panels for shapes and MyPaint brushes, a middle-click on a slider gives the value of a new DRAW, not the lowest or the one it had.
- **STATUS BAR** (manual Ch. 1): each thing has its own place, in words. Click ZOOM, SIZE, GRID, OPACITY or the brush for a list. A narrow window gets the short words.
- **TOOLTIPS**: the name first, its key as a key cap, then the text, which wraps. Keys named in the text are caps too.
- **HELP CARD** over the palette strip: every line in full, in the theme's colors.
- **EDIT PATTERN**'s part of the menu bar has real buttons: DONE stands out, TILE has a box.
- **ABOUT**: GITHUB, CREDITS, COPY VERSION (for a bug report) and OK.
- **MENUS** (manual Ch. 1): the keys stand in one straight column in a quieter color, rows that are gray can be read, and the open menu's name is lit in the accent color. The menu bar's menus and the right-click menus look the same.
- **ADVANCED COLOR PICKER** (manual Ch. 3): each row's name stands beside it, so the part under the wheel is about half as tall. It has a real QUANTIZE slider, MY COLORS and LAST USED, the same ones as the color window.
- **MY COLORS** in the color window and the Color Mixer (manual Ch. 3): 16 places of your own. SAVE and a click, or a right-click, keeps the color there. They and LAST USED are still there after you quit.
- **Crisper icons at 1.5X, 2.5X and the other in-between sizes** (manual Ch. 12): SETTINGS > PANELS > IN-BETWEEN SIZES has SHARP, the new default, SMOOTH, the look until now, and EXACT PIXELS.
- **Three keys for text** (manual Ch. 7): `T` takes the font in the Text bar, `Shift+T` the tiny one, `Ctrl+T` your own font file (a middle-click on the Text button loads it). They all did the same. Your own font files stay in the list after a restart, so a document that uses one looks right.
- **Larger pictures in CUSTOMIZE TOOLBARS** (manual Ch. 22): PICTURES 1X to 8X, for a large screen or tired eyes.
- **SIMULATED VIEW** in CUSTOMIZE TOOLBARS: the lists show just the pictures; tick it to see each button as it looks on the screen now, framed when it is on and dim when it cannot be used.
- Fixed: in a menu or list you walk through with the keys, a tiny movement of the mouse no longer takes the lit row away.
- Fixed: in THEDRAW FONTS a middle-click on SPACING or SCALE gives 0 and 100 % again, not the lowest value.
- Fixed: CUSTOMIZE TOOLBARS lay a few pixels over a Browser docked along the bottom; a row of a menu as tall as the screen that lay over the color strip also picked the color under it.
- **The retouch tools are in the toolbox** of every drawing workspace, two rows at the bottom.
- **New button sets for the bars**: the PANELS bar has LAYER PROPERTIES and its pages, Slices and TEXTMODE, the I/O bar EXPORT and the canvas recording, the advanced bar Hide Selection, CRT, color cycling and full screen. Dividers are wider and have a line. The Default workspace shows the PANELS and I/O bars in a row on top. A workspace you saved keeps its own buttons.
- **Every command has a picture** for the toolbox and the bars (CUSTOMIZE TOOLBARS): about 390 new ones, for the panels, TEXTMODE, vector, 3D, RIP, teletext, shader and code layers, live effects, slices, guides and walkthroughs.
- Fixed: the list in CUSTOMIZE TOOLBARS had rows without a picture after you scrolled past about a hundred commands. On its TOOLBOX tab, and in the toolbox, letters and snapping buttons were squeezed until they could not be read.
- Fixed: `Ctrl+O` did not list teletext pages (`.tti`, `.t42`, `.ep1`) and 3D models (`.obj`, `.glb`, `.gltf`, `.bld`). FILE > OPEN did.
- Fixed: the LOOP button for a clip layer (Animation panel) did nothing; only the menu's MODE: LOOP worked.
- Fixed: in LAYER PROPERTIES, the keyframe diamonds of one tab stayed beside the rows of the next.
- Fixed: a wide symbol (snowflake, scissors) on a UNICODE layer with no color behind it had a black second half over a layer below.
- Fixed: a walkthrough's key strip said "COMMAND 3429" for a click on a button of the TEXTMODE panel. It shows the click only.
- Fixed: Save As wrote `title.petmate` as `title.petmate.ans`. `.petmate`, `.utf8ans` and `.xbin` are in its list now, and in the one of Export Selection.
- Fixed: THEDRAW FONTS: `F2` (favorite) did nothing while the caret was in FIND or WORDS.
- Fixed: a click on the current color did nothing to letters you had just selected. Two letters in a row could not get the same color.
- Fixed: on a small screen (1366 x 768, 1280 x 800) DRAW started with a huge toolbox, no Layers panel and no Edit Bar. The workspaces that come with DRAW now fit their panels to the window.
- **Formatting in a walkthrough's bubbles** (manual Ch. 17): `` `Ctrl+N` `` shows key caps, and there are `**bold**`, `*light*`, `__underlined__`, `==marked==`, `~~struck~~` and `[colors]{red}`, crisp in the pixel looks and smooth in the others. The LOOK tab's PART gives each of them a font, size, colors, shape and lines of its own.
- Fixed: `Shift` while dragging the Line tool keeps the line level or upright, as the manual says. In handwriting and other fonts with long tails, a bubble cut the tails off its last line.
- Fixed: `Shift`+click with the Move tool picked the wrong layer when the one you clicked had been moved or pasted.
- Fixed: *Cut to New Layer* (`Ctrl+Alt+X`) is one step to undo. It was two, and the first `Ctrl+Z` left the hole.
- Fixed: a picture you open (`.png`, `.draw`, Aseprite, PSD) is zoomed to fit between the bars, as a new one is. Its top and bottom used to lie under them, and a new animation's small sheet lay at 100% in the middle.
- Fixed: after a crop or a canvas resize the picture is fitted between the bars. Its foot could lie under the palette strip.
- Fixed: walking through the frames of a code layer could put a key on every frame. A slider with a fine step (BALLDROP's CLOCK) gave its value back slightly off, `-2.9` as `-2.899998`. For the same reason, a preset with such a value was not the chosen one any more.
- Fixed: undoing MERGE ALL VISIBLE, MERGE SELECTED LAYERS and MERGE GROUP brings each layer back as it was: a layer reaching past the canvas came back shifted, one in a group had left it, and steps made before the merge could no longer be undone. The redo of MERGE SELECTED merged every visible layer.
- Fixed: merging a layer that a program draws (code, vector, RIP, teletext, shader, 3D) can be undone completely. `Ctrl+Z` brought it back as plain pixels. MERGE SELECTED LAYERS takes live effects and layers past the canvas along as they look.
- Fixed: a `.draw` with an animated code layer whose program is drawn again on opening (BALLDROP-DEMO) keeps its saved frames until each new one is there. The sheet was empty for a minute.
- Fixed: ANNOTATE's Redact lets go when you click the marquee's button, as it does for `M`. It pixelated the next box you selected.
- Fixed: the arrow keys change a shape while you drag it with `Shift` held, and no longer push the view away at the same time.
- Fixed: a picture opened after a layer was turned, moved or scaled took over the margins of that layer: paint landed beside the pointer, and a PNG with frames ended DRAW ("Memory region out of range"). All openers and NEW clear the layers in one place now.
- Fixed: `Enter` in an open list (EXPORT, SETTINGS, the CODE EFFECT window) takes the row; it was the window's OK. `Esc` closes the list only.
- Fixed: the Fill tool's STYLE BRUSH lays your custom brush in tiles with every click, as its tooltip says. Without ADJUST (`F8`) it filled a flat color.
- Fixed: a custom brush stays in your hand when you resize, scale or crop the canvas.
- A layer's lock is called ALPHA LOCK everywhere. The manual and the theme editor said Opacity Lock.
- **View > PICTURE FULL SCREEN** (manual Ch. 11): your picture alone over the whole window, `Num .` on a plain picture. `H` hides the bar too, also in the full-screen preview of frames, which makes a slide show of them.
- **A walkthrough's SAVE VIDEO has FADES** (manual Ch. 17): out of black at the start, into black at the end, and at your cuts if you like.
- **The manual was checked against the program**: about 100 wrong keys, menu paths and numbers corrected, and animation has a chapter of its own (Ch. 28). The README, the shortcuts card and the notes for samples and developers were checked the same way.
- **Filled polygons follow symmetry**, as lines, rectangles and ellipses do.
- Fixed: a selection put together from several boxes, or drawn with the lasso, did not really move when you dragged it or used the arrow keys: only its outline did. Undo takes such a move back too.
- Fixed: `Backspace` while drawing a curve takes back the last point. `A`, `D`, `L`, `W` and `Q` turn and move the light of a 3D cube or 3D text while you drag it, and no longer change the tool.
- Fixed: COPY STYLE, SET DEFAULT STYLE and the FILL AND STROKE panel took an arrow's head for the arrow: pasted on a line, the line vanished. Now they take its line.
- Fixed: HELP's links to the project page and the ABOUT link did nothing on Windows and macOS. HELP > MANUAL opens the manual on the web when the PDF is not there.
- Fixed: with more than 100 tunes in the music folder, the ones past the 100th never played.
- **The Linux download has its installer** (`INSTALL/install-linux.sh`), and every download has the license.
- Fixed: the command palette had Shift (a square / circle) and Ctrl (from the center) the wrong way round, and the layer menu showed MERGE VISIBLE's key beside MERGE SELECTED.
- Fixed: on a 2560 x 1440 screen, resizing DRAW's window made it taller than the screen, with the palette and the status bar below its edge.
- **Canvas recording: EXPORT VIDEO and a trim** (manual Ch. 17). Two markers over the bar set where the exports begin and end (drag them, or `I` / `O`), for APNG, GIF, PNGS and the new VIDEO (`.mp4`, `.webm`). On the command line: `--export-recording art.mp4 --recording-range 5-40`.
- **A walkthrough becomes a video from the command line**: `DRAW lesson.walk --export-walkthrough lesson.mp4` (manual Ch. 10), also with `--walkthrough-sound music.ogg`.
- **SHOW LIVE's keys on the screen** go away when a walkthrough's recording stops.
- **Saving a `.draw` or a PNG with layers never risks the file you had**: the new one is written beside it and takes its place only when all of it is there. A crash or a full disk half-way leaves the old one as it was, and a full disk no longer closes DRAW: it says SAVE FAILED and your work stays open.
- **Image > Resize Canvas and Resize Image with Content ask on a picture with frames**: every FRAME, or the SHEET ONLY (manual Ch. 11). FRAMES gives each one the new size, lays the sheet out again, and code layers draw every frame at that size, several at a time behind a progress bar.
- **Every value of a code layer can have keys**: + LANE and the diamonds stopped at the first 64.
- Fixed: with a code layer's LAYER PROPERTIES showing, a small window could open without its values (an empty box instead of the size now).
- Fixed: a right-click menu taller than the screen could not be scrolled, and a click on its arrow closed it (the X-sheet's + LANE). The wheel, the arrow keys and the arrows at its ends scroll it now.
- **Anti-aliasing reaches the rest**: a brush or pattern turned or scaled in the fill adjustment (`F8`), live effects, shader layers, patterns on vector objects, and the TERRAIN, STONE WALL and DIAMOND PLATE effects. The toolbox's AA button turns it on, PALETTE ONLY counts, and pictures you made before look as they did (manual Ch. 2 and 26).
- **A `.walk` file opens in the player** from *File > Open*, the browser, dropped on DRAW, or named on the command line, and leaves your picture alone. The installers register the file type.
- **Exports from the command line open no window** (manual Ch. 10): nothing pops up, and they run on a server without a display. Only shaders and live effects still show it for a moment.
- Fixed: on the command line, `--effect` and `--shader` behind `--vector-svg`, `--rip` or `--model` did nothing to that layer (they went to the empty one under it).
- Fixed: in a narrow LAYER PROPERTIES panel, FILL AND STROKE's DRAWER and BRUSH buttons were cut off. BRUSH now goes under DRAWER.
- **VIEW > WALKTHROUGH > RECORD** (`Ctrl+Alt+W`, manual Ch. 17) records the whole DRAW window while you work: menus, panels, pointer, keys and pen. PAUSE and STOP are on the status bar and never in the picture. STOP opens it to be played, with the pointer, keys (also Shift, Ctrl or Alt held by itself), mouse buttons, wheel and pen on top: which, where, how large and in which look you choose afterwards. **SHOW LIVE** puts the keys on your own screen too, for a live stream. **SAVE VIDEO...** makes an MP4, WEBM, GIF or PNG frames of it, with the waiting left out and a sound file under it if you like: by your ffmpeg, or for an MP4 by Windows or macOS itself.
- **Speech bubbles, pauses, cuts and faster parts in a walkthrough** (manual Ch. 17). A bubble types itself out and points at what it is about; drop one while you record (`Ctrl+Alt+B`) and write it later. All of it sits on a time line under the picture, is kept in the recording and can be taken back. The time line zooms with the wheel, what you drag sticks to its neighbors (SNAP), and the arrow keys move it by a frame, ten, or a second.
- **How a walkthrough's bubbles look** (manual Ch. 17): the player's LOOK tab sets font (pixel letters, handwriting, plain, or any font file), size, colors, line, shape (box, round, pill, cloud, note, letters only), tip, shadow, and sharp or smooth edges - for one bubble, all of them, or the boxes for keys and mouse. Seven styles to start from, and your own ones are kept for every recording.
- **A walkthrough's SAVE VIDEO says beforehand about how large the file gets and how long it takes**, and is faster; it shows only a bar while it works, or also the picture it is at, as you like. Times are hours:minutes:seconds. The ring at a click is smooth, and the pointer can have a spot of color round it (LOOK, KEYS + MOUSE). BEEP WHEN IT IS DONE tells you when to come back.
- **A walkthrough moves in on what you draw** (manual Ch. 17), by itself: nearer while you draw, out again afterwards, across from one place to the next, and out where a speech bubble needs the whole picture. The zooms are blocks on the time line: drag them, their ends, or their frame on the picture; `+ ZOOM` makes one. MAKE THEM HERE does it for recordings you have.
- **Middle-click the Organizer's grid button** to put the grid's width and height back to the default.
- **Middle-click the status bar's X chip** to put the transparency grid's colors back to the default, after a palette chip dropped on it changed them.
- **Right-click in the toolbox**: the Slice button shows or hides the SLICES panel, the Direct Select arrow FILL AND STROKE.
- **A retouch tool's ring stays round the pointer** far off the canvas; it used to stop at the margin while the pointer went on. RECORD A WALKTHROUGH fits its window without a scrollbar.
- **The pointer in a walkthrough is DRAW's own**: brush, bucket, hand, selection ... as it was while you worked, not always an arrow. For new recordings.
- **Text objects on vector layers** (manual Ch. 25). Click a vector layer with the Text tool, type, pick font, size and style: the canvas shows it as you go. Double-click the text later to change it. It takes fills, strokes, gradients and turning like any other object, and keeps its look where the font is missing. (The Text tool used to start a separate text layer there.)
- **BIG LETTERS on PETSCII layers and teletext pages** (manual Ch. 7 and 25): what you type is built from the machine's own blocks, in any 8 x 8 bitmap font.
- **Two new fonts, Teletext and Teletext Double**: the letters of DRAW's teletext pages for ordinary text layers, crisp at sizes 20 and 40.
- **The Commander X16 has programs that show the picture** (`.prg`, manual Ch. 27): 16 colors in one file, or 256 with the `.bmx` beside it. Seen in its emulator, dot for dot.
- Fixed: the X16's 16 color `.bmx` was 640 x 480, more than its video memory holds. Now 640 x 400, and 640 x 480 in 4 colors. Some older `.bmx` files opened as noise.
- **TEXTMODE HELP opens over the canvas, just large enough for its keys**, at any scale: no scrolling. Move or size it and it opens there from then on. A note at the top says how to keep it beside your art.
- Fixed: a floating panel's **X** (HISTORY, ACTIONS, LAYERS, TEXTMODE and others) was a few pixels on the edge above the title. Now it is in the title, as large as when the panel is docked.
- Fixed: the boxes, arrows and layer pictures in the menus were a pixel higher than their text. Now they are level with it.
- **View > TRUE PIXEL SHAPE** (manual Ch. 11) shows a document with the pixels of its machine: C=128 pixels twice as tall, NES and C=64 ones a little wide, a VGA page as the monitor had it. Also in the Preview window, the full-screen preview and the lightbox. Click **PX 15:32** in the status bar to switch it. The SYSTEMS tiles of NEW IMAGE turn it on. The picture itself is not changed, and `Shift` then draws circles and squares that are round and square on the screen.
- **EXPORT has CORRECT PIXEL SHAPE** (manual Ch. 27). Many old machines' pixels are not square, so a picture came out too thin on a C=128, or too tall on a VGA screen. Now it is stretched to look there as it does in DRAW. A picture drawn at the screen's own size is not touched.
- **A document knows its machine's pixel shape**: the SYSTEMS and QB tiles of NEW IMAGE set it (**PX SHAPE**), opened machine files have it, the `.draw` keeps it. **MAKE ITS PIXELS SQUARE** exports a PNG that looks right on any screen.
- **Netpbm pictures: `.ppm` `.pgm` `.pbm` `.pnm` `.pam`** (manual Ch. 10) open, save and export, as bytes or as plain text you can read. Made for programs you write yourself: the manual has a reader in a dozen lines of QB64.
- **The Browser and the OPEN window show the old machines' files as pictures**: screens, tapes, cartridges and programs, everything DRAW can open. A folder whose files DRAW can't open says how many there are instead of looking empty.
- **FILM, a live effect that looks like a projected print** (manual Ch. 26): grain in clumps, colored if you like, a faded and tinted print, flicker, jitter, jumps, warp, dust, hairs and scratches. Six looks to start from, SILENT 1910 to 35 MM. It replaces GRAIN; pictures and styles that use GRAIN still work.
- **EFFECTS > STYLIZE > FILM GRAIN has all of it too**, with the same looks as presets, and STAY IN PALETTE for pixel art.
- **A live effect's settings can change over the frames.** Click the diamond beside a setting in LAYER PROPERTIES, go to another frame, move the slider. On the X-sheet each is a row under its layer, and + LANE lists them all. On the command line: `--effect-set MIX@1=0`.
- **HEAL has an OUTLINE mode** (manual Ch. 2): draw a line round the thing, or click its corners, and everything inside is healed. No filling in with a brush.
- **CLONE can flip, turn and scale its source** (manual Ch. 2): FLIP H, FLIP V, 90 CW, 90 CCW, SCALE, RESTORE. COPIES is RELATIVE, ABSOLUTE or STAMP (one press, one whole copy), and MAKE BRUSH turns the source into your custom brush.
- **The custom brush's keys work on CLONE's source**: with CLONE in hand `Home` / `End` flip it, `>` / `<` turn it, `PgUp` / `PgDn` scale it, `/` puts it back to 100%.
- **The marching ants can have your own two colors and be 1, 2 or 3 px wide** (Settings > GRID & GUIDES > SELECTION OUTLINE).
- Fixed: a custom brush painted outside the selection, and over a locked layer's transparent pixels. Now it stays inside like every other tool, also when it erases, sprays or draws lines.
- **`Ctrl` + wheel sizes the tool in hand.** RADIUS with the retouch tools (`Alt` + wheel: FEATHER), and their own size with Warp and MyPaint. With a tool that has no brush it no longer changes your brush.
- **Eight retouch tools** (toolbox, Tools > RETOUCH; manual Ch. 2): **CLONE** (`Alt`-click the source), **HEAL** (rest on a scratch, it turns red; click, it is gone), **DODGE**, **BURN**, **SHARPEN**, **BLUR**, **PIXELATE**, **SCRAMBLE**. The right button does the opposite. The brush shows the result before you press, and PALETTE ONLY keeps pixel art in its colors. HEAL THE SELECTION takes out bigger things. In a toolbox you arranged yourself, add them with View > Customize Toolbars.
- **Zoomed out, the picture is as sharp as your screen allows.** It used to be shrunk at the interface's resolution and enlarged again, so with DISPLAY SCALE 2x or 3x a big picture looked blocky. Zooms between the whole steps are sharp too.
- **View > ACTUAL PIXELS** (`Ctrl+Alt+0`): one pixel of the picture is one pixel of the screen. The status bar says **1:1**, and the wheel stops there on its way.
- **A selection's outline is thin and lies outside the pixels you selected**, so their edges show at any zoom. It was as thick as a pixel of the picture and lay on top of them. The same for the wand, the ellipse, the lasso and the polygon.
- **VIGNETTE has a COLOR** (black at first), and **MOSAIC / TESSELLATE has USE CUSTOM SIZE** with a WIDTH and a HEIGHT, for every shape.
- **The menus show the pictures of the layer kinds**: LAYER > NEW LAYER OF KIND, and TURN IT INTO in a layer's right-click menu, have the same picture beside a row as the Layers panel has on that kind of layer.
- **`Enter` in one of a window's text boxes never closes it any more.** It takes what you typed (a sum becomes its number: `40*2` is 80) and leaves the box; `Enter` again, with no box being typed in, is OK. The same in every window with more than one box: SAVE AS, effects, CONVERT TO. Where there is only one (a layer's name, one value), `Enter` is OK at once. `Ctrl+Enter` is OK right away. Holding `Enter` does one thing only.
- **TEXTMODE pages have real frames** (manual Ch. 7). Adding, copying, moving and deleting frames takes the characters along; typing in a frame stays in it; CANVAS and FONT set the size of every frame. Saving a text file asks whether it is this frame or all of them side by side.
- Fixed: a double `Enter` in a value box could also finish what was going on under it, a Move Brush or a transform, on a slow computer.
- Fixed: an `.ogg` on the X-sheet had no waveform, and was missing where several clips play together.
- Fixed: drawing in frame 2 of a TEXTMODE page made a new layer and cut the canvas back to one page, so the frame went dark and EXPORT ANSIMATION said it was not on the sheet.
- Fixed: CANVAS 80X25 on a page saved 81 columns wide left its frames at 81, or cleared the page.
- Fixed: the CHARACTER MAP showed dots instead of characters when it was zoomed out (`Ctrl+Wheel`). It now stops where they can still be read, and smaller characters keep all their strokes.
- **Right-click the Brush in the toolbox to show or hide the BRUSH PALETTE** (shapes and sizes), whichever tool is in use.
- VIEW > PANELS dims the panels whose kind of layer is not in the document (3D, FILL AND STROKE, RIP, TELETEXT, SHADER, CODE). Resting on one says why and how to get such a layer; MODEM PREVIEW does the same.
- **Scrollbars are brighter** in both themes, so they stand out on gray panes, and light up under the mouse. A theme's `PANEL_SCROLLBAR_THUMB` colors them in every window.
- Fixed: EXPORT forgot which system was picked when a setting changed: a `.bmp` or `.gif` for a PC screen was not resized, and `{system}` in a file name came out as 0.
- **CONVERT TO PETSCII: a slider for each character you picked** (manual Ch. 7). Pick a few under CHARACTERS, and BLOCKS shows each with how much of the picture it gets: 0% none, 100% everywhere. On / off, lock and RESET as for ANSI; presets keep it.
- **CONVERT TO UNICODE has the same sliders**, for LETTERS and for the blocks and dots, and a grid to pick single characters: a page at a time for LETTERS.
- **CREATE PALETTE FROM IMAGE takes the colors that stand for the whole picture**, not the first ones from the top left. DOWNSAMPLE IMAGE (2, 4, 8) and SAMPLE RECT (1 to 16) smooth the picture before the colors are chosen; both are set by its size, and off for pixel art (manual Ch. 3).
- **REMAP TO PALETTE has POSTERIZE FIRST**: LEVELS, with a dither of its own, before the remap and its dither. Colors matched by hand keep their match.
- Fixed: POSTERIZE did nothing more past 16 LEVELS, though its slider goes to 64.
- Fixed: the line in TRACE BITMAP broke into dots at some zooms.
- **The Fill and Transparency tools on a vector layer show AUTO** in Tool Options: the stroke when the pointer is on it, else the fill. It was so before when neither BOTH, FILL nor STROKE was lit, but nothing said it. The mark for it is at the cursor's top right now, clear of the crosshair's x, y.
- **`Ctrl+Shift+Wheel` over a vector object's stroke changes its width**, from NONE up, with any tool: no need for the FILL AND STROKE panel. On an outline without a stroke it starts one in FG. A run of the wheel is one undo step.
- **EXPORT has RESIZE TO FIT SYSTEM** (manual Ch. 27): a picture bigger than the machine's screen is made smaller until all of it fits, its shape kept, instead of only its top left corner going out. On from the start; a picture that fits is not touched. On the command line: `--export-set SHRINK=1`.
- **CONVERT TO has a BLUR**, BOX or GAUSSIAN, for all four kinds (manual Ch. 7): noise and fine texture go before the characters are matched. Presets keep it.
- **The wheel over a blend mode stops at NORMAL and at LUMINOSITY** instead of starting again at the other end; a middle click is NORMAL. Settings > GENERAL has a switch for those who want it to go round.
- LIVE EFFECTS: an effect that shows has an eye in its box, as a layer has; the box of one that is off is empty.
- Fixed: black bars at the right and bottom after a display scale change in a maximized window. The picture always fills the window it is in now, and the window keeps its size.
- CONVERT TO shows how big the text is in pixels, width x height and the area, for every kind.
- **The CODE EFFECT window can be made bigger**: drag its right or bottom edge, or the corner. It opens at that size again. What is under the mouse is explained on a line of its own, no longer cut off.
- **The BROWSER panel stays below the bars at the top**, also when its scale or a bar changes, and opens in the middle the first time. Changing its scale leaves its corner where it was. Fixed: it forgot the place and size a workspace had saved for it until it had been opened once.
- **The BROWSER panel keeps the widths of its panes**, also in a workspace. The lines between the panes show three dots where they can be dragged, in OPEN and SAVE too.
- Fixed: with the wheel, one tick in went to 100% from any zoom between 25% and 100%, however many ticks you had gone out. In and out take the same steps now: 25, 50, 75, 100, 200%...
- Fixed: the text in FIND, the path and other tall text boxes sat too high; it is in the middle now.
- Fixed: ADD NOISE with MONOCHROME showed bands and a repeating pattern, and so did film grain; the noise is random now.
- **The RENDER, SHAPE and TEXTURE effects marked (WIP) are gone from the EFFECTS menu.** Their code effect versions do more and have presets: the RENDER, SHAPE and TEXTURE lists under them in the same menu (manual Ch. 23, needs QB64-PE). BEVEL, CHROME, the glows and the shadows are under LAYER FX, TWIRL under DISTORT. A recorded action skips a step with one of the old ones.
- **Panels and bars have the same buttons, boxes and sliders as the new windows**: HISTORY, ACTIONS, INSPECTOR, CHARACTER MAP, SWATCHES, 3D COLOR SPACE, MYPAINT BRUSHES, BRUSH PALETTE, ANIMATION, DRAW STRING, LAYERS, WORKFLOW BUTTONS, Tool Options, the Text bar, the lightbox's transport bar, MODEM PREVIEW and full screen animation. Every button lights under the mouse, and a theme's colors reach all of them.
- **The command palette**: the mouse moves the highlight, a bar at the right shows where you are in the list, and it says so when nothing is found.
- Command names are shown in full in the command palette and CUSTOMIZE TOOLBARS; 99 of them were cut off.
- **GRADIENT MAP can use the gradient picked in the drawer** (manual Ch. 6): tick USE THE DRAWER'S GRADIENT, and all its colors go over the picture from dark to light.
- **Pictures to try colors on**, in `SAMPLES/COLOR-TEST`: 11 test charts with known values and 10 free photographs and screenshots, one of each type, with their authors and licenses. `DEV/samples/fetch-photos.py` gets 24 more.
- Fixed: in a maximized BROWSER panel with all files in sight, the line beside the preview was hard to find. The whole empty strip there can be dragged now, and the line lights up under the pointer, in OPEN and SAVE too.
- **BROWSER, OPEN and SAVE: `Ctrl+Wheel` makes the icons bigger or smaller** in LIST, DETAILS and the places at the left, each on its own; the sizes are kept. UP is a plain arrow beside back and forward, NEW FOLDER is `+` and a folder, the buttons are all one height, and FIND is always at the top right.
- Fixed: the BROWSER panel showed DRAW's folder twice in its path.
- [macOS] The end of the status bar (REC, the INSPECTOR button) keeps clear of the window's round corner, where a click resized the window.
- Fixed: [Linux] pasting text copied in another program could now and then paste the text copied before it.
- Fixed: in the Text bar's font lists some samples stayed empty and wide ones ran out of the list until the mouse moved, and some were cut off at the bottom.
- Fixed: panning with Space dropped the nodes chosen with Direct Select and the Fill tool's handles, and a space typed in the command palette did the same: CORNER RADIUS... could then round every corner instead of the chosen one.
- Fixed: a click in the HOTKEY QUICK REFERENCE ran the command one row further down.
- New palette **$COLOR:32**: 256 of QB64-PE's named colors, each with its name as `$COLOR:32` defines it, sorted by family and lightness. The names show in the SWATCHES panel's LIST too, also in a picture you open again.
- **EXTRACT IMAGES, CANVAS RECORDING, THEDRAW FONTS, PIXEL ART ANALYZER and the text window are new windows.** EXTRACT IMAGES (manual Ch. 10): the picture with a box round every file it makes, before anything is written. CANVAS RECORDING (Ch. 11): the size is a row of buttons and a typed rate takes the place of the old one. THEDRAW FONTS (Ch. 7): Up and Down go through the list while you type a name, a double-click uses a font. PIXEL ART ANALYZER (Ch. 14): click what it found and the picture goes there; GO THERE takes the canvas. The text window (compile logs, documentation) has FIND.
- **The PALETTE PICKER is a new window** (manual Ch. 3): type a name or part of a hex value to find a color, move with the arrows, see its name and values. ANY COLOR... opens the color window. It is in the command palette too, for the foreground and the background.
- **CUSTOMIZE TOOLBARS is new** (manual Ch. 22): UNDO, a FIND field that marks the first match so `Enter` adds it, and the columns as buttons.
- **After an error DRAW tells you with a notice you can click**: SAVE, SHOW THE REPORT or the x. It stays while the mouse is on it.
- Fixed: a transparent color picked once in the palette picker could make the next color you picked from the status bar transparent.
- THEDRAW FONTS: a font that has only small letters shows its preview.
- EXTRACT IMAGES is in the command palette. Two pieces with the same layer's name no longer write over each other.
- Fixed: in the PIXEL ART ANALYZER a click could pick another row than the one under the mouse when a kind was hidden.
- **All menus are new** (manual Ch. 1, *Menus*): dark like the windows, with fewer rows at once. The rest is in second menus: a layer's BLEND MODE, TURN IT INTO, GROUP; EDIT > SNAPPING and CANVAS RECORDING. A row that is on or off has a box, and clicking it leaves the menu open. DELETE is at the bottom, in red.
- **Keys in every menu**: arrows, `Enter`, `Esc`, and a letter goes to the next row that starts with it. Also in the palette list, where the arrows used to stop working while the pointer was on it.
- A second menu that is taller than the window scrolls: with the wheel, the arrows at its ends or the keys. Its last rows used to be out of reach on a small screen.
- Fixed: `Right` went to the next menu of the bar when the pointer had opened a second menu; it goes into that menu.
- Fixed: with a menu open over the BROWSER, CUSTOMIZE TOOLBARS, COLOR MIXER or PEN panel, the panel lit up and gave hints for what was under the menu.
- The Text bar's lists (font, size, style, and the TEXTMODE ones) take the same keys: arrows, `Enter`, `Esc`, a letter. `Right` goes into a font folder, `Left` comes back.
- A UNICODE layer saved as `.ans` keeps its colors (256 and 24-bit). They used to become the nearest of the 16.
- Fixed: grey rows in second menus looked normal and could be clicked.
- Fixed: in a window, a click followed by a quick move could be missed when DRAW was busy.
- Fixed: NEW IMAGE's FONT: RANDOM could take a font without A to Z, and its LIMITED FONT message came up over the new picture. It takes only fonts you can type with now.
- **OPEN, SAVE and CHOOSE A FOLDER are a new window** (manual Ch. 10, *The file window*): one click picks, a double-click opens. Click any part of the path to go there, type to find a file, and see more of it in the preview. Your places, the usual folders and the last four you used are at the left. Saving has a button for each type and says what that type keeps.
- **Saving over a file asks in the window itself**: the button turns into REPLACE IT and a line says why. It used to write over the file without a word when the ending was added for you.
- **DELETE in the file window asks, and the file goes to the trash.** It used to be gone at once.
- **The BROWSER panel has the parts of the new OPEN window** (manual Ch. 10, *The Browser panel*): your places, a path you can click, FIND, sorting, LIST, DETAILS and PICTURES, and the same right-click menu. Its DELETE asks and uses the trash too. Typing in it no longer reaches DRAW's shortcuts.
- A middle-click on the status bar's FG or BG color opens the color window, not the system's own chooser.
- **The color window is new** (manual Ch. 3, *The color window*): your palette, the last colors you used and the steps from FG to BG are in it, with USE THE NEAREST. The lower sliders are HSL or HSV, SNAP is called LEVELS, and every number box takes a sum.
- **The COLOR MIXER panel has the same parts** (manual Ch. 3): HSL or HSV, LEVELS, boxes that take a sum, PICK, USE THE NEAREST and the last colors used. Right-click a small color to make it the background.
- **Message, question and text boxes are new** (manual Ch. 10, *DRAW asks first*): each button says what it does, such as SAVE, DON'T SAVE, DELETE or KEEP IT. Press its first letter, click it, or use the arrows and `Enter`; `Esc` always leaves things as they are. A message can copy its text.
- **SAVE is there whenever unsaved changes would be lost**: quitting, NEW, opening, importing an animation and the rest. A save you cancel stops there; opening another file used to go on and lose the picture.
- **The message of a stop in an action can have several lines** (manual Ch. 17). RENAME on a stop opens the same box.
- **The TEXTMODE panel is new** (manual Ch. 7): the colors and F-keys stay at the top, everything else is on five tabs, DRAW, BLOCK, FILL, PAGE and (i). Marking a block brings up BLOCK. Lists, pictures for shapes, curves and frames, and boxes to type numbers in replace the rows of chips.
- **TEXTMODE HELP**: HELP on the panel opens every TEXTMODE key on one sheet. It stays open while you draw, has its own scale, and lays itself out to the size you give it. At 1x it fits beside your art.
- **IMPORT ANSI and EXPORT ANSI are new windows** (manual Ch. 10): the art at the left with zoom, buttons for the usual sizes and a box for any other. IMPORT can take just a region, and really draws with the file's own font and colors, or without them. EXPORT opens as wide as your picture, and a line you drag compares the two.
- **EXPORT and IMPORT ANSIMATION, EXPORT TAKE, TAKE TO FRAMES and TRANSITION TO FRAMES play what they make** (manual Ch. 7). FPS, STEPS and times are typed. IMPORT and TAKE TO FRAMES show the frames in a strip; EXPORT TAKE is trimmed by dragging the two ends of the take.
- **GRADIENT EDITOR, F-KEY CHARACTER SETS, KEY FOR AN ACTION and MAKE LEGAL are new windows**. GRADIENT EDITOR (manual Ch. 9): a bar you click and drag colors on, FLIP, SPACE EVENLY, alpha as 0 to 100 %, and the shapes shown in your colors. F-KEY CHARACTER SETS: all twelve sets as buttons, a character's number to type, defaults for one set or all.
- **CONFIGURE WORKSPACES is a new window** (manual Ch. 22): buttons and ticks for everything, a hotkey that says whether it is free, and it asks before changes are lost. **Quitting with a changed layout** has a third button, BACK TO DRAW.
- **LOAD FROM LOSPEC is a new window** (manual Ch. 3): click a palette to see its colors and its maker, tick as many as you like, one DOWNLOAD button. USE IT RIGHT AWAY makes it the palette at once. It is in the command palette too.
- Fixed: downloading a palette without using it, or turning the LOSPEC / CREATED palettes on or off in the list, put the default palette and its FG / BG in place of yours.
- **MYPAINT BRUSH SETTINGS** (manual Ch. 9) shows a stroke painted by the brush as you set it, has a box to type each number, and marks what you changed in yellow. One button moves it along the bottom or back into a column.
- **ANSI layers in any color** (manual Ch. 7): pick a color that is not one of the 16 and it is used as it is. The layer moves to 256 or 24-bit color by itself, an .ans is written that way, and an .ans that has such colors keeps them when it is opened. Stay with the 16 and nothing changes.
- **CRT EFFECT SETTINGS, STROKE SELECTION, RESIZE IMAGE WITH CONTENT and BLEND LAST EFFECT** are new windows that sit beside the picture and show the result on it. CRT: presets (TV, AMBER, GREEN SCREEN and your own), and CANCEL puts everything back. STROKE: any color. RESIZE: percent and KEEP SHAPE. BLEND: hold a button to see the picture before the effect.
- **REMAP TO PALETTE twice in a row** (from the menu, `Ctrl+F` or an action) is safe. The second one freed a picture DRAW no longer owned.
- **EDIT never touches DRAW's own effects** (CODE EFFECT and the INSPECTOR): an effect that came with DRAW is copied to your effects or shaders folder first, and the copy is what you edit. In the INSPECTOR the layer uses your copy from then on. A program effect runs again when you save it, as a shader does.
- **A quick tap of an arrow key always nudges**, also when the computer is busy: with the Move tool, on a selection and in IMPORT IMAGE.
- **The SETTINGS window looks like the other windows**: OK is green and RESET ALL TO DEFAULT stands out, the line between them says what the button under the mouse does, and in a small DRAW window the tabs scroll.
- **A quick tap of `>` or `<` always rotates**, also when the computer is busy. The same for `` ` ``, `/` and `F9` with a brush, and the flip, scale and rotate keys of IMPORT IMAGE.
- **A NEW IMAGE setup with CHARACTERS on** no longer leaves the Character Map open on the next picture.
- **A double-click counts on a busy computer.** When DRAW was slow for a moment, the second click could get lost, and nothing opened.
- **BLUR and PIXELATE keys on the X-sheet take a typed value again.** The value box only let 0 through.
- **A quick tap of a numpad frame key never sets the paint opacity.** On a busy computer it could: numpad 1 went to the first frame and set 10%.
- **RECOLOR and SHADE of a TEXTMODE gradient on a UNICODE layer** keep its characters. They used to turn into other ones.
- **CONVERT TO ANSI and PETSCII** say so when ALL GLYPHS is at 0%, where the letters you pick in the CHARACTERS grid are not used.
- Fixed: STROKE SELECTION showed the small color box of the fourth color on top of the word FG.
- **`Ctrl+Z` after BLEND LAST EFFECT** gives back the whole effect. It used to jump past it, to the picture before the effect.
- **Right-click the MyPaint brush in the toolbox** to show or hide the MyPaint brushes. The tool in use stays.
- **View > PANELS lists the panels of the layer kinds by name**: 3D, FILL AND STROKE (vector), RIP, TELETEXT, SHADER, CODE, LIVE EFFECTS and SLICES, beside TEXTMODE and DRAW STRING. They were all behind LAYER PROPERTIES. With another layer selected, a click goes to the topmost layer of that kind.
- **USED in the TEXTMODE panel** (manual Ch. 7): the characters, colors and color pairs a layer or a marked block uses, counted. Point at a row to light up its cells; paint with it, select its cells, replace it everywhere, or export the list as text or CSV.
- **A `.draw` in a folder you can't write to opens**, and two DRAWs can open the same file at the same moment. DRAW put a scratch file beside the document for that; it is in its own cache folder now.
- **21 more SYSTEMS in NEW IMAGE and EXPORT** (manual Ch. 10), each with its picture, size and palette: Atari TT and Falcon, Archimedes, C=128, TRS-80, Minitel, Timex 2048, SAM Coupé, ZX81, Amstrad Plus, Oric, Thomson, PC-98, X68000, Master System, ColecoVision, AGI, SCI, SCUMM, SIXEL and UTF-8 ANSI. EXPORT dims the machines whose own files DRAW can't write yet. New palettes: THOMSON (16), MINITEL (8).
- **One picture on 36 old machines** in `SAMPLES/SYSTEMS/`: every format of EXPORT, with the command that shows each in an emulator (`README.md` there).
- More files of other programs open: ULAplus Spectrum and Timex screens with their 64 colors, packed IIGS `.shr`, packed CPC `.scr`, Falcon `.pi4`, Oric `.hrs`, more names of the C=64 painters' files, Softel teletext `.ep1`, teletext `.bin` and edit.tf links in a `.txt`.
- A `.pnt` that is not MacPaint and an Oric tape that is a program no longer open as noise. C=64 `.hbm` export: a picture of more than two colors is black and white dots, not two near colors. `--export-set FORMAT=C64-SPR-BAS` with a `.txt` name works.
- **New pictures** for a layer's marks (effects, same on every frame, reference, Pass Through), the INSPECTOR button and the cursor marks of the Fill, Gradient and Transparency tools.
- **The snapping buttons have their own pictures**: nine of a kind, in place of the words.
- **The snapping buttons are on the edit bar of the Default workspace.** They were missing there. Your own copy of that workspace gets them too, unless you changed its edit bar.
- **EDIT opens your text editor** for code layers, effects and shaders when Settings > CODE > OPEN WITH is SYSTEM. It used to open whatever your computer uses for `.bas` files, often the QB64-PE IDE.
- **REMAP TO PALETTE matches colors your way** (manual Ch. 3): the picture's colors are listed with where each one goes. Drag a palette color onto a row, swap two rows, or click a color in the preview; pointing at a row lights up its pixels. **TO** remaps to any palette in the list and switches the strip to it, a preset keeps your matches, and `Ctrl+F` repeats the last remap.
- **CONVERT TO UNICODE...** (manual Ch. 7): a picture becomes a UNICODE text layer, drawn with halves, quadrants, sextants, octants, Braille or letters, in any color, xterm's 256 or your palette. FILE > IMPORT IMAGE onto a UNICODE layer uses it too.
- **UNICODE symbols two cells wide** (✂, ❄, Ⓐ, emoji ...) keep their whole drawing; they used to be squashed into one cell. The pages in the TEXTMODE panel show them whole too. Your older art opens up where the next cell is empty (manual Ch. 7).
- **CONVERT TO UNICODE, LETTERS**: uses the wide symbols, two cells each, and **BEHIND LETTERS** puts the picture's color or black behind them.
- **MAINTAIN ASPECT** in the CONVERT TO windows: a size like 80X50 keeps the picture's shape, centered. It used to be stretched to fill.
- UNICODE layers: half blocks are exactly half a cell (they used the VGA font's 7 and 9 pixels). CONVERT TO: see-through parts of the preview no longer turn dark.
- **Undoing a palette change** gives back the palette's name too, when its colors are that palette's again. It used to say [DOCUMENT].
- **INSPECTOR** (View > INSPECTOR; manual Ch. 17): the QB64 SOURCE CODE panel now shows what any layer is made of, and follows the current layer. Text art as cells and as ANSI codes, a vector layer's SVG and CSS, RIP commands and teletext codes in words, a 3D scene, a shader's or live effect's GLSL, a code layer's files, how an AI layer was made. Click the picture and its code lights up; click the code and its object is selected. Your drawing as QB64 code is its HISTORY tab.
- **MODEM PREVIEW** (`Num .`, View menu; manual Ch. 11): watch text art, RIP and teletext layers, or a sixel picture you opened come in at 300 baud and up. Step through the codes, stop and edit what was just drawn, export the loading as a GIF or PNG frames.
- **UNICODE pages**: `-` and `+` (or `Ctrl+Wheel`) make the characters bigger, on a grid. Click a page's name, or right-click `<` or `>`, for a list of all the pages.
- **Sums in number boxes**: type `16+4`, `320/3` or `(8+2)*4` wherever DRAW takes a number.
- **The small box that asks for a value or a name** says what is wrong while you type, and OK waits until it is right. It used to drop a wrong value without a word. Saving a preset over another one no longer asks a second question: the box tells you before you press OK.
- **EDIT SAUCE** is a new window: one text box for all the comments, counters for what fits, a font list, and the record as a viewer shows it.
- **CUSTOMIZE CONTROLS** is a new window: click a key in its row and press the new one. A taken key asks SWAP, TAKE IT or ANOTHER KEY, FIND takes names and keys, BY KEY tells what a key does. Nothing counts until OK, and CANCEL takes it all back (manual Ch. 16).
- **DRAW KIT** is a new window for Export Kit and Install Kit: pick what goes in from one list; things you already have are decided (OVERWRITE, SKIP, KEEP BOTH) before anything is written. A kit can no longer write outside of DRAW's folders (manual Ch. 10).
- **AI window**: GENERATE, TOOLS, STYLES and PROMPTS are tabs of one window. SHOW COMMAND shows what will run, KEEP THIS ONE saves a prompt, and CANCEL takes back what you changed in the lists (manual Ch. 21).
- **EXPORT LAYERS** is a new window: the files it will write are listed beside the options, with their sizes, and unticking one leaves it out of this export (manual Ch. 10).
- **NEW IMAGE** is a new window: two wide columns of sections that fold, FIND, ONLY SET to see what a preset really sets, and a number beside every slider. It opens twice as fast (manual Ch. 10).
- **CONVERT TO ANSI / ASCII / PETSCII** is a new window: all options in one column, a number box beside every slider, and a yellow line you drag across the preview, source on one side and text on the other. **LAST USED** brings back your last conversion's settings (manual Ch. 7).
- **REMAP TO PALETTE** has the effect windows' preview, before and after a line you drag, and presets. It is also much faster. **CREATE PALETTE FROM IMAGE** shows the palette it will make. **TRACE BITMAP** and **EXPORT ANSIMATION** got the same look, with RESET.
- **PEN CONTROL**: a number beside every slider, to read or to type. Drag the dots of the response graph to set TIP and CURVE, and RESET brings back the defaults of the tab you are on (manual Ch. 2).
- **TEXTMODE panel**: FIND at the top. Type `rot` and only ROTATE is left, whichever section it is in (manual Ch. 7).
- **HISTORY panel**: each step names its layer, and THIS LAYER shows only the steps of the current one (manual Ch. 17).
- **ACTIONS panel**: rename a set, an action or a step right in its row (double-click or RENAME), and see a step's values under its name (manual Ch. 17).
- **ACTIONS panel**: drag steps and actions into order, or use the two arrow buttons beside PLAY (manual Ch. 17).
- **CONVERT TO ASCII** uses exactly the characters you picked: the grid, the switches and USE ONLY are one list. Black stays blank, and one flat shape no longer comes out empty. Four shipped ASCII presets were converted wrongly and are right now; if you saved over one, yours stays and the new one is beside it as KALEIDOTRON (manual Ch. 7).
- **REMAP TO PALETTE** without a dither takes the palette color that looks nearest. It went by raw RGB numbers, which sent a khaki to gray beside a yellow. Picking a color that is not in the palette marks the right one too, also past the first 16.
- **TRACE BITMAP**: the line between before and after is yellow and has a handle.
- **NEW IMAGE**: ANSI, UNICODE and PETSCII start in the TEXTMODE workspace, as TELETEXT and RIPSCRIP do in theirs. A system without a workspace shows yours, not the last preset's. In a shorter window the rows move closer together, so there is no scroll bar.
- **LIVE EFFECTS** and other layer panels: `Esc` or a click elsewhere closes an open list. It used to stay open.
- A middle-click for a default no longer leaves the window scrolling with the mouse.
- A quick double-click in a dialog counts even when DRAW is busy drawing.
- DRAW again tells you when a file you save over is read-only.
- **AI layers** remember the command and the date they were made with, in the `.draw`.
- **EXPORT dialog** (File > EXPORT..., `Alt+Shift+E`; manual Ch. 27): one place for every file DRAW writes, with tabs for common formats, machines, QuickBASIC and text art, the picture before and after, and presets you can share (`.xep`, `--export-preset`). It opens on the machine the picture was made for. The File and Layer menus are regrouped: EXPORT PART, MORE EXPORTS and NEW LAYER OF KIND.
- **Apple and C=64 files**: Apple ][ hi-res, double hi-res and lo-res, IIGS super hi-res and 3200 color, MacPaint; Koala, Art Studio, Advanced Art Studio, Doodle, Amica, SpritePad, and a program that shows the picture. Also straight onto a `.dsk` or `.d64` disk image. DRAW opens the picture formats too.
- **Color clashes before you export**: the places that break a machine's color rules are outlined in the preview, and CLASH LAYER draws them over your picture so you can fix them.
- New SYSTEMS presets in NEW IMAGE: Apple ][ DOUBLE HIRES, APPLE IIGS, C=64 SPRITES.
- **Move tool**: a layer inside a group moves alone. It used to take every layer of the group along; select the group's own row to move them all.
- **EXPORT LAYERS**: `@GROUP@` in the destination sends each layer to its group's folder, such as `ASSETS/THEMES/@GROUP@/IMAGES/TOOLBOX`.
- **3D workspace**: Rotate, Scale, Orbit Camera and Add Light in the toolbox, the 3D panel open. The Move tool (`V`) makes a drag move again.
- **APPLE2GS (16)** palette: the Apple IIGS's standard 320-mode colors. The APPLE IIGS preset starts with it.
- **Vector layers** (Layer > NEW LAYER OF KIND > NEW VECTOR LAYER; manual Ch. 25): the line, shape, Smart Shape, Bezier and Brush tools make objects that stay editable. Pick, move, scale, rotate and skew them with the Move tool, group, align and arrange them, and draw them with soft edges or as hard pixels (View > ANTI-ALIASING).
- **Direct Select** (`A`): move nodes and handles, bend curves, insert and delete nodes with the shape refitted, and round, chamfer or scoop out corners that can go back to sharp.
- **Styles**: the FILL AND STROKE panel (stroke width, ends, joins, dashes, gradient stops), COPY / PASTE STYLE (`Ctrl+Shift+C` / `V`) as CSS, a default style per document, and SELECT SAME with the Magic Wand.
- **Gradient tool** (`Alt+G`): linear, radial and conical gradients with handles, colour stops and midpoints on the canvas, on vector objects and in characters on TEXTMODE layers.
- **Gradient and pattern bins on vectors**: the Fill tool lays the Drawer's gradients, patterns or the custom brush on objects with a click or a drag. Handles then move, stretch, size and turn them, and another bin swaps the paint in place.
- **Transparency for the fill and the stroke on their own**: the Transparency tool fades the side you start on, and the Fill tool colours the side you click. A mark beside the cursor shows which. BOTH / FILL / STROKE in Tool Options hold the tool to one.
- **Paste** (`Ctrl+V`) puts the copy on a new layer, exactly where it was copied from. It used to go into the current layer, in the middle of the canvas. Paste in Place (`Ctrl+Alt+V`) still pastes into the current layer.
- **Duplicate Layer** with several layers selected: the copies stay together and selected, one undo removes them all, and it no longer leaves some out when the layer limit is reached. It tells you instead.
- **Alt while dragging layers** puts copies at the drop line, with a yellow line and a + with the count, and leaves the layers where they are.
- **One change for every selected layer**: eye, lock, blend mode and opacity. Different opacities move together and keep their distance.
- **B | W | T | M under every effect preview**: see the effect on black, on white, on the transparency checks, or merged with the layers below. The choice is remembered.
- **RIP Select** (RIP workspace; manual Ch. 25): click the buttons, regions and drawings of a RIP layer to move, resize, edit, align, copy or delete them. What you draw with RIP Button or RIP Region is selected, ready to type what it sends.
- **Save As** lists `.draw` files too, not only pictures, and a `.draw` document stays one when you type a name without a type.
- **INSPECTOR button** in the status bar, left of the palette's name.
- **INSPECTOR on text art** follows the cursor when you move it with the keyboard, and the `<` on its divider folds the facts away. Rows too long for the panel have a scroll bar under them.
- **PETSCII** cells are always 8 pixels wide: Settings > TEXTMODE's 9PX, meant for ASCII and ANSI, put a line between its blocks.
- **CHAR MAP** opens with a TheDraw font picked too (it did nothing): the font is let go. PETSCII turns TheDraw fonts off, as it has none.
- **NEW IMAGE**: UNICODE and TELETEXT beside ASCII, ANSI and PETSCII, and a UNICODE system. TELETEXT and RIPSCRIP start with a layer of their kind.
- **Character map**: beside a text art layer it shows whole, without a scroll bar, whenever it fits. The big character under it takes the room that is left.
- **Layer names** show 32 characters by default (was 20; Settings > PANELS).
- **256 layers** by default, and vector, 3D, RIP, teletext, shader and code layers may be that many too. They stopped at 64.
- **The caret in text boxes** (RENAME LAYER and others, the file dialog, the color picker's hex field) blinks, and stays on while you type. It used to disappear at random until the next key.
- **Live effects list**: every effect shows its own on / off, MIX and BLEND, and you drag them into order. Right-click one to copy or delete it; `Alt+Up` / `Alt+Down` and `Del` work over the list.
- **Layer rows**: names line up on the left; the layer kind, blend mode, live effects and other marks sit together on the right and never overlap. Blend modes show their picture. Rest the pointer on a mark to read it.
- **Reselect** (Select > RESELECT, `Ctrl+Alt+D`): the last selection comes back whole, whatever made it go away. Press it again for the one before.
- `Esc` also clears a selection made of several parts; it used to need `Ctrl+D`.
- **Dragging several layers**: all the selected ones move and land side by side; drop them on +, the folder or X to duplicate, group or delete them. Deleting several layers is one undo, and undoing a group puts its layers back where they were.
- **Paste from OS Clipboard** (`Ctrl+Shift+V`) puts the picture on a new layer, at the top left of the selection, or in the middle of the part of the canvas you are looking at.
- PDF files: a faded stroke shows in viewers such as GNOME's, which drew it solid.
- **Brushes as paint on vectors**: FILL AND STROKE has BRUSH for the fill and the stroke, each with its own brush, scale and turn. On a stroke the brush can follow the line (ALONG), facing along it or upright, with a gap you set and one on every corner.
- **Fill Adjust**: a custom brush no longer covers the handles while you adjust the fill.
- **Transform by angle**: hold `Ctrl` in Perspective, Distort or Shear and an edge lands on the angles from Settings, `Ctrl+Shift` moves both corners. Undo and other edits wait until you apply or cancel the transform.
- **Origin point**: a ring with the rotate, skew and scale handles that sets what they go round. Drag it anywhere, snap it to the center, a corner or a side, or use the nine ORIGIN buttons in Tool Options. Each object remembers its own. Edit > Transform has it on picture layers too.
- **New effect window** for every image adjustment and effect: a big preview with a before / after line, zoom and pan, numbers you can type, angle dials, presets, MIX and BLEND, and colors of its own. It opens with the values you used last, also after a restart.
- **Pick a point in the preview**: click the picture for the middle of PINCH and KALEIDOSCOPE and the place of LENS FLARE.
- **REMOVE BACKGROUND** keeps to the selection and has MIX, BLEND and presets like the other effects.
- **Half-transparent pixels** no longer get darker from BRIGHTNESS / CONTRAST, HUE / SATURATION and the other color adjustments.
- **Redo last effect** (`Ctrl+F`) applies any effect again without opening its window.
- **Blur, ZOOM and SPIN**: as strong as RADIUS says on every layer. They were weaker on a layer with picture outside the canvas.
- **Effect previews** show half-transparent pixels as they are. They came out too dark in every effect window; the layer itself was right.
- **RESET** works in BRIGHTNESS / CONTRAST, HUE / SATURATION, LEVELS and COLOR BALANCE, PRESERVE BLACKS included. The button did nothing there.
- **ADD LIVE EFFECT** always opens the effects panel. It closed the panel when that layer's effects were already open; a collapsed panel opens too.
- **SNAP SELECTION TO PIXELS** (VECT menu): puts the selected nodes or objects on whole pixels after the fact.
- **Stroke align**: a closed shape's stroke on its outline, outside or inside it.
- **Cutting**: drag part of an object away with any marquee or lasso and it is cut along the selection. The Eraser cuts objects too. VECT > PATH has UNION, SUBTRACT, INTERSECT, EXCLUDE, DIVIDE and OUTLINE STROKE.
- **TRACE BITMAP**: a picture as smooth outlines, as colour shapes, as smoothed pixel art or as its exact pixels, with a before / after preview and presets. TEXT TO OUTLINES and TEXTMODE TO RECTANGLES make shapes from text and text art.
- **Vector animation**: objects belong to the frame they lie in, and frame commands take them along. KEY POSITION, SCALE, ROTATION and OPACITY (VECT > ANIMATE) move one object over all frames from lanes on the X-sheet.
- **SVG, PDF, EPS and RIPscrip**: opens `.svg` as editable shapes and `.rip` as a RIP layer with its own commands; File > EXPORT SVG / PDF / RIPSCRIP, and EPS under MORE EXPORTS. SVG goes through the clipboard both ways. EDIT SVG SOURCE opens the layer in your text editor and redraws it on every save. Export QB64 Project writes a vector layer as a SUB.
- **Transparency tool** (`Alt+T`): fade a picture layer or vector objects along a line, and change or remove the fade later.
- **Warp tool** (`Alt+W`): push, twirl, pinch, bloat, restore, or drag a mesh of points. HARD PIXELS makes no new colours. It bends pixels and vector paths.
- **Slices** (`Alt+K`, TOOLS > SLICES): named boxes of the canvas, each exported as its own picture (File > EXPORT PART > EXPORT SLICES..., `--export-slices DIR`). The SLICES panel lists them, with name, place, size, format and scale. Right-click a slice to DIVIDE it into columns, rows or a grid. A slice can have a folder of its own, a slice in a group can go to a folder named for the group, and the document remembers its export folder, so the next export does not ask.
- **RIP layers** (Layer > NEW LAYER OF KIND > NEW RIP LAYER, `--rip`; manual Ch. 25): a layer that is a RIPscrip recording. Draw with DRAW's tools and each action is written as BBS vector commands, shown as a terminal plays them, with its size and its time over a modem.
- **Text on RIP layers**: click and type in the BGI's stroke fonts or the 8x8 one.
- **RIP compiler**: File > EXPORT RIPSCRIP turns several layers (picture layers too, at 640 x 350) into one RIPscrip file that draws them pixel for pixel, checked by replaying it. COMPILED... in the RIP panel does it for one layer.
- **RIP buttons and regions**: two tools for the places a caller can click, with their label, key, look and what they send, and a RIP workspace that has them in the toolbox.
- **Teletext layers** (Layer > NEW LAYER OF KIND > NEW TELETEXT LAYER, `--teletext`; manual Ch. 25): paint a teletext page with DRAW's tools, and the control codes find their own place. Clashes are framed, with three ways to mend them; codes by hand if you like. Opens and exports `.tti` and `.t42`, edit.tf links, raw codes and flashing GIFs. Level 2.5: its own 8 colors, side panels.
- **3D layers** (Layer > NEW LAYER OF KIND > NEW 3D LAYER, `--model`; manual Ch. 25): bring in `.obj`, `.glb`, `.gltf` or bu1ld0r models, place and light them with G / R / S and a camera, and get pixel art: pixel isometric view, light in bands, the document's palette, dither, outlines. Layers as textures or as thick boards, keys over frames, sprite sheets of 4, 8 or 16 sides.
- **Live effects** (Effects > ADD LIVE EFFECT..., `--effect`; manual Ch. 26): shadows, glows, strokes, bevels, blurs, CRT and more on any layer or group, without touching its pixels. Order them, mix them, blend them, turn them off, APPLY them, or save them as a style. Text stays text and code effects can be in the list too.
- **Shader layers** (Layer > NEW LAYER OF KIND > NEW SHADER LAYER, `--shader`; manual Ch. 26): layers drawn by a GLSL shader, 15 to start with. Settings in LAYER PROPERTIES, places dragged on the canvas, LIVE or a time for each frame. Write your own `.frag`, or open one from ShaderToy; mistakes are shown by line.
- **UNICODE text art**: a fourth KIND of TEXTMODE layer with 24-bit colors, where the tools paint half blocks, quadrants, sextants, octants or Braille dots, and 32 pages of characters to pick from, drawn with GNU Unifont.
- **UTF-8 ANSI** (`.utf8ans`): text art for terminals of today, in and out; EXPORT ANSI has a TEXT row for it.
- **Sixel** pictures (`.six`): open them, File > MORE EXPORTS > EXPORT SIXEL..., `--export art.six`.
- **Guides and rulers** (View > GUIDES + RULERS): drag guides out of the rulers, type them in pixels or per cent, or lay them at equal parts. They are saved in the `.draw`. Selections, shapes, slices and moved things snap to them (Edit > SNAP TO GUIDES), or to the slices' edges (SNAP TO SLICES). SLICES FROM GUIDES cuts the canvas along them.
- **Snapping buttons** at the bottom of the edit bar: one for each kind of snapping, and ALL SNAPPING to stop them together without losing your setup.
- **SNAP TO OBJECTS**: drags land on the nodes, edges, corners and centers of vector objects, and on the box round what is drawn on picture layers. A small mark shows the point: let go to take it, keep moving to leave it. How close you have to be is REACH in Settings > GRID (8 screen pixels), which guides and slices use too.
- **SNAP ANGLES**: lines and turns follow the angles from Settings without a key held.
- The **Bezier tool**'s nodes and handles look like the vector tools' and keep their size at every zoom.
- New toolbox buttons: DIRECT SELECT, SLICE, TRANSPARENCY, WARP. Every built-in workspace but Annotate now has the same toolbox, in the same order. A toolbox you arranged yourself stays as it is; add the buttons in Customize Toolbars.
- **Inkscape** keymap in Customize Controls > LOAD PRESET.
- The Browser and file dialogs show thumbnails of SVG, RIPscrip, PDF, EPS and DeluxePaint files, and the Browser opens PSD, Aseprite and DeluxePaint files. `--thumbnail IN OUT.png` makes one without a window.
- **Shape numbers in the panel**: a Smart Shape's sides, slices, hole, rounding and the rest are sliders in FILL AND STROKE and on the Tool Options bar, live, one undo step each.
- **Pieces of a smart shape**: with Direct Select, `Alt`+click picks one segment of a pill or slice of a pie, `Alt`+`Shift`+click adds or removes one.
- **Brush as a fill**: the custom brush is a STYLE of the Fill tool on picture and vector layers, and FILL AND STROKE has FROM: BRUSH, FLIP X and FLIP Y.
- **FILL ADJUST** has the vector fills' box: drag its corners and sides to size the tiles, its round handle to turn them, `Ctrl` for 15° steps.
- Drop a palette chip on a see-through part of the canvas: the transparency grid's squares take that colour. With the grid off, the one colour see-through parts show does.
- **AUDIO > LOOP TRACK** repeats the playing track forever.
- **Dragging layers**: the panel shows exactly where a layer lands. A line between two rows, indented as the layer will be, or the group's row lit up: into the group. A group can now be dropped next to as well as into, in the panel and on the X-sheet, and a moved group's undo and redo put it back exactly.
- Fixed: a `--export` run given a file DRAW cannot read (an empty `.ans`, `.psd`, `.aseprite` ...) never ended. It says why and ends with exit code 1.
- Fixed: a panel dropped into a dock row with no room for it vanished. The row turns red and the drop is refused.
- Fixed: `Shift`+click on a layer's **fx** badge picked the layer instead of turning its live effects off and on.
- Fixed: 19 effects were missing from the command palette.
- Fixed: in TEXTMODE a quick tap of an F-key or an `Alt` / `Ctrl` key could do nothing on a slow machine.
- Fixed: numpad 8 (the X-sheet) with Num Lock off also moved the picked object by a pixel.
- Fixed on the Mac: with the pointer on half a pixel, drawing and dragging went one pixel to the right.
- Fixed: the Layers panel thumbnail of a text or TEXTMODE layer was empty after opening a file, and did not follow what you typed.
- Fixed: several DRAWs open at once could use each other's LAYER PROPERTIES forms and shaders.
- Fixed: a RIP layer on a plain black background exported as redrawn pictures instead of its own commands.
- Fixed: CUSTOMIZE TOOLBARS was cut off at the bottom in a small window.
- Fixed: ALIGN and DISTRIBUTE put a layer in the wrong place when it, or the one it lines up with, had been moved with the Move tool before.
- Fixed: a right-click on an open main menu went through to the canvas under it.
- Fixed: finishing a polygon with `Enter` left out its fill and its undo step.
- Fixed: `Ctrl+Shift+[` (layer to the bottom) also acted as `Esc`.
- Fixed: `M` or `W` after a polygon selection left it half open.
- Fixed: switching tools with an `Alt` shortcut while moved pixels were still floating laid their soft pixels down twice.
- **TEXTMODE gradients** (TEXTMODE panel > GRADIENT, `Alt+G`, or `G` on a marked block): a gradient laid in characters, the way ANSI artists shade by hand - the shade ramp (space, light, medium, dark, full block; `.:-=+*#%@` on ASCII, the checker on PETSCII) from the FG to the BG, with no dither. Turn GRADIENT on and drag on the grid: it is laid from the press to the pointer, live, over the marked block or else the whole grid; a click (or ACROSS) lays it across. Shapes LINEAR / RADIAL / CONICAL / DIAMOND (radials come out round on 8x16 cells), REPEAT clamp / repeat / mirror, REVERSE, a CURVE (gamma, ease in / out / in-out) and a RULE for where two bands meet (STAGGER, BAYER 2 / 4; EDGE keeps it to the band edges). COLORS FG > BG or the Drawer's picked gradient (its stops as the layer's nearest colours). MEASURED places the steps where each glyph's ink says. Every cell is one the layer can hold: without iCE a bright BG turns into the inverse glyph with the colours swapped (light shade on bright red becomes dark shade in bright red), and PETSCII's ONE / ECM keep to the screen's colours. One undo step a gradient; Esc ends. The Fill tool on a TEXTMODE layer has a STYLE on its Tool Options: GRADIENT floods as a fill would, then lays the gradient from the press to where you let go over the flooded cells only (a click lays it across them; a right click starts from the BG) - one undo step.
- **TEXTMODE gradient bins and modes**: ramps (one list each for ANSI, ASCII and PETSCII), gradients and matrices are kept in bins in the GRADIENT section, with + RAMP, + GRADIENT and + MATRIX to add your own. MODE RECOLOR lays only the colours, over the pattern's characters or those already drawn; MODE SHADE moves the shading already there up or down the ramp. CURVE USER is drawn in a box.
- **TEXTMODE patterns** (TEXTMODE panel > PATTERN): tile a marked block, or a block bin's (right-click > USE AS PATTERN), over the marked area or the grid - anchored to the canvas or the area, with offsets, brick or half-drop stagger, mirrored tiles and see-through cells. The Fill tool's STYLE on a TEXTMODE layer has PATTERN too.
- **BANDS** (Fill tool, STYLE): on a picture layer, a gradient in 2-64 flat bands over what the fill reaches. Press where it starts, drag to where it ends; a click lays it across. Linear, radial, conical or diamond, with clean edges or an ordered dither where two bands meet.
- **Gradient drags snap like lines**: hold `Ctrl+Shift` for the ANGLE SNAP setting, `Shift` for level or upright - TEXTMODE GRADIENT and the Fill tool's GRADIENT and BANDS.
- Fixed: the QB64 SOURCE CODE panel listed a gradient or pattern fill as a one-colour `PAINT`; it lists the pixels now.
- **QB64 SOURCE CODE panel** (View > QB64 SOURCE CODE): what you draw as QB64-PE statements, one row group per undo step, as you draw - `LINE`, `LINE ... B` / `BF`, `CIRCLE`, `PAINT` (with the border colour that stopped the fill), `PSET`, brush strokes as the `LINE`s they followed, text as `_PRINTSTRING` (live as you type), a moved layer as `_PUTIMAGE`, DRAW STRING layers as their `DRAW`, smart shapes as their outline `LINE`s / `CIRCLE` and a `PAINT` for each closed area of their fill, a spray, the eraser or a wide brush as the pixels it changed (`PSET` / `LINE`) under `' SPRAY (x1, y1)-(x2, y2), colour`, everything else a comment with its undo label. The newest step is lit, undo dims the redo steps, a `' LAYER:` row marks each change of layer. COPY puts the code on the clipboard; CLEAR lists only what comes next; SHOW ALL shows everything again; SAVE .BAS writes the whole picture as a QB64-PE program; EXACT makes every step the pixels it changed, so that program draws the picture to the pixel. Point at a row to see its step outlined on the canvas, click it to go to that step, right-click it for a menu (go to the step, copy the line, copy all, clear, show all, exact, save .bas). SAVE .BAS draws each layer on its own image and stacks them as DRAW does; a row cut short on the panel shows whole in its tooltip. Its font is a setting (Settings > CODE > QB64 SOURCE CODE PANEL: QB64's 8x8 / 8x14 / 8x16 or a TTF / OTF file at a size, monospaced or with the font's own spacing), and its SETTINGS button opens Settings right there. Steps fold like code in an editor: the arrow left of a step folds it to its first row or opens it, and a step of more than 20 statements starts folded (Settings > CODE: AUTO-COLLAPSE LONG STEPS, MORE THAN); COPY and SAVE .BAS take every statement either way. Its colours are theme keys (`CODEV_*`), shown in Theme Edit.
- **QuickBASIC formats** (File > QUICKBASIC, and `--export`): pictures as `BSAVE` files for SCREEN 1, 2, 7, 8, 9, 11, 12 and 13, TEXTMODE layers as text pages, sprites and animation frames as `GET` / `PUT` arrays with AND masks (a BSAVE file, or a program with `DATA` lines), palettes as `.PAL` or `DATA`, and PAINT tile strings. Opens the same files, PIXELplus 256's included.
- **Text UI kit** (TEXTMODE): a `UI KIT` block set for each kind - windows in every frame style, buttons, check boxes, option buttons, fields and scroll bars. On a marked block: SHADOW (`Alt+W`) gives it a drop shadow that changes only the colours under it, DIM (`Alt+D`) dims it, FRAME draws a frame round it (TEXTMODE panel, BLOCK).
- **Transitions** (TEXTMODE): EXPLODE / IMPLODE, WIPE, DISSOLVE, SLIDE and FADE. ANIM > TRANSITION TO FRAMES makes a window opening and closing over the screen into frames; EXPORT > ANSIMATION can put one between frames (BETWEEN, `ANSIMATION_FX`).
- **EXPORT SCREEN + WINDOWS** (File > QUICKBASIC, `--export NAME.ui.bas`): the TEXTMODE layers as a QuickBASIC / QB64 program. The lowest is the screen, each layer above it a window that opens and closes with its transition, putting back what it covered.
- New palette **VGA REAL (256)**: the 256 colours a VGA card starts SCREEN 13 with, in order (the older `VGA (256)` rounds 67 of them another way and stays). File > New's SCREEN 13, VGA and SVGA presets use it.
- Swatches open DOS `.pal` files (768 bytes, or 1,024 for `PALETTE USING`).
- Opens the files of QuickBASIC libraries: PIXELplus 256 screen designs, gradient styles and its own font; DirectQB fonts, mouse cursors and datafiles; QuickScreen text screens and libraries (as TEXTMODE layers) and Graphics QuickScreen screen libraries; Future.Library fonts (and any font of 256 characters with no header); Visual Basic for MS-DOS forms saved as text, as TEXTMODE layers.
- **Code layers** (Layer > NEW LAYER OF KIND; manual Ch. 23): a layer drawn by a QB64-PE program. DRAW compiles it, runs it and draws it again whenever you save the source. It can read the other layers, the palette, the frame and your settings, and it is stored in the `.draw`. Samples: BANNER, CITY, GRID, ISLAND, KALEIDO, LIFE, MAZE, PLASMA, SPIRO, TILES, WEAVE and more.
- **LAYER PROPERTIES panel**: a code layer's settings as a form of sliders, colors, lists and points, written in HTML and CSS by the program's author. Changes redraw the layer live, one undo step each, with presets. The UX INSPECTOR (`F12` in CODE EFFECT) shows how a form is put together.
- **CODE EFFECT** (Effects > CODE EFFECT...): effects written the same way, with a preview and presets. `Ctrl+F` repeats the last one.
- **Settings pages** are drawn by the same form library: cleaner rows, a reset for each value, and more room.
- **DRAW string layers** (Layer > NEW DRAW STRING LAYER, `--draw-string`): a layer that holds one QB64 `DRAW` command string and draws it with QB64-PE's own `DRAW` - every command, `VARPTR$` variables included, each with an input in LAYER PROPERTIES; colours from the palette strip or as 32-bit values. Drag it with the Move tool (or nudge it with the arrows) to move where it starts. A string QB64 would refuse is not drawn; the layer says what is wrong and where. Twenty example presets (shapes, fills, scaled and `VARPTR$` strings), and RANDOM keeps the drawing on the canvas.
- **DRAW STRING panel** (View > DRAW STRING): while a DRAW string layer is the current layer, a panel under the canvas edits its string like code. Commands are coloured by kind (moves, prefixes, pen state, paint, `X` calls, numbers, variables), a command QB64 would refuse is underlined in red with what is wrong, and every keystroke redraws the layer. Point at a command to read what it does; a reference card beside the editor lights its row. A byte count is there for DRAW golf. Each burst of typing is one undo step. Type `VARPTR$(name)` straight into the string (`X VARPTR$(PART$)`, `R=VARPTR$(N%)`; no quotes or `+` needed) and its input appears. **Step through** a string with the row of buttons under the editor (or F10 / F11 / F5 while typing): back, next (an `X` substring runs whole), into and out of a substring, start, end, and play at 1-60 commands a second. What is drawn so far is solid, the rest faint, a turtle on the canvas marks the pen, and the command just drawn is lit. A click in the DRAW STRING editor now takes the keyboard from a Layer Properties field (the keys went on to the field), and a variable whose value makes the string wrong is shown there too (`X` given a number says so). Click a line on the canvas to select its command in the DRAW STRING editor; point at (or select) a command and its strokes are outlined on the canvas. Drag a line's end point on the canvas and its command's number is rewritten live (a length, `M`'s point or `M+`'s offsets; one undo step). RECORD (the panel's REC button): draw on the canvas and each stroke is added to the string as DRAW commands - `U D L R E F G H` runs merged, `M+x,y` for other angles, Shift snaps to the eight directions; one undo step a stroke. Layer > COPY DRAW STRING AS QB64 puts statements that draw the layer on the clipboard - your string and its `VARPTR$` variables as you wrote them when that draws the same on a 32-bit screen, else one baked `DRAW` (palette colours as 32-bit values, substrings written in). File > QUICKBASIC > EXPORT DRAW STRINGS AS A PROGRAM (`--export NAME.draw.bas`): one QB64 program that draws every DRAW STRING layer bottom to top - the same pixels as DRAW - and says MADE WITH DRAW when the picture is nothing else. LABELS (the DRAW STRING panel's button): each drawing command's text on the canvas beside its stroke, for screenshots and tutorials. REVEAL (LAYER PROPERTIES, `--draw-string-set REVEAL=EVEN|PER FRAME`, `REVEAL_N`): on a document with frames a DRAW STRING draws a little more each frame - spread evenly, or n drawing commands a frame - so the animation shows it being drawn; DRAW STRING layers drawn frame by frame (keyframed ones too) are drawn again when frames are inserted or deleted. Layer > NEW DRAW STRING FROM SVG (`--draw-string-svg FILE`): an .svg's shapes (paths with arcs and curves, rects, circles, ellipses, lines, polygons; transforms, viewBox) as DRAW moves in their stroke colours, curves within half a pixel. While a DRAW STRING is stepped through, every command (an export, Copy Merged, a merge) sees the whole drawing, not the faded rest, and the stepping goes on after it; a layer drawn frame by frame (keyframed, REVEAL) steps on the frame on show, its strokes, labels, drags and recording in that frame's cell. Layer > LINK DRAW STRING TO A FILE (LAYER PROPERTIES > SOURCE: FILE, WHICH; `--draw-string-set LINK=FILE`): the string read from a .txt or from a .bas (its n-th DRAW, or the one of a name - `DRAW HOUSE$` or a string CONST), again whenever the file changes, so it can be written in another editor. Layer > DRAW STRING INTO TEXTMODE (`--draw-string-textmode`): the picture laid on the TEXTMODE layer under it as half-blocks, through the drawing tools' own translation (PAINT WITH, the character brush, the opacity lock), one undo step. Layer > CONVERT TO DRAW STRING (`--draw-string-trace`): a pixel layer traced as DRAW commands into a DRAW STRING layer that draws exactly its pixels (each colour as strokes of `U E R F D G L H` runs; palette numbers when the palette has every colour). File > QUICKBASIC > IMPORT DRAW STRINGS FROM A PROGRAM (`--draw-string-import FILE`, `--draw-string-import-one FILE`): a program's `DRAW` statements as DRAW STRING layers - all as one, each its own, or one picked - with strings built from literals, variables, `CONST`s, `STR$` / `CHR$` and `VARPTR$` (its variables come along with their values); each starts where the one before left the pen, or at a `PSET` before it. Loading a DRAW STRING preset sets its variables to the preset's values again (an edited value used to stay, kept by a stale copy of it). Two variables in one command - a fill and a border colour - need an `=` each, as QB64 wants: `P=VARPTR$(FILL),=VARPTR$(BORDER)`; leave the second out and the panel says so, and F8 (or a click on its help line) writes it in.
- Docked panels' drag handles show their grip only after the pointer rests on them (Settings > Panels > Docks > **HANDLE DWELL**, 300 ms; 0 = at once, as before): no more flashing as the pointer passes on its way to the menus.
- DRAW STRING panel colours in the theme: the highlight under the pointer (`STRED_HOVER`), selected text (`STRED_SELECT`), the outlined stroke's end points (`STRED_HANDLE`) and the LABELS (`STRED_LABEL_BG` / `_FG`). Theme Edit can pick the panel's editor, reference card and help line, and the strokes and labels on the canvas.
- Fixed: middle-clicking several fields in a form (LAYER PROPERTIES, Settings, CODE EFFECT) left a blinking text cursor in each.
- Fixed: a preset whose keys were not in A-Z order (hand-edited, or written by hand) never showed as the current one on the LAYER PROPERTIES, CODE EFFECT and Pen Control preset bars.
- Fixed: the click that closed a file browser opened from Settings (a double-click on a file) could land on Settings behind it - picking a tab such as PEN CONTROL. A dialog opened over another now leaves the one under it waiting for the button to come up.
- Fixed: command-line exports faded the splash screen in and out; they skip it now, as meant.
- Fixed: `--export` of a file DRAW cannot read never finished - it waited on a Load Error dialog nobody could see. It stops at once now, saying why, exit code 1.
- **Paint out / paint in with AI** (AI menu, and SELECT; AI features on): select a leftover and AI > PAINT OUT SELECTION takes it away and paints what was behind it. PAINT IN SELECTION... asks what you want there instead ("a small pine tree"). The new pixels come in on their own layer above, so nothing you drew changes. Works with [pixelmon](https://github.com/grymmjack/pixelmon)'s FLUX.2 klein engine; another tool can do it with `PAINT_OUT=` / `PAINT_IN=` lines in `DRAW.ai.cfg` and the new `{mask}` macro.
- **HOLD `E` with no click leaves you on the Eraser** (manual Ch. 2). Held and clicked, it is the Eraser only for that long, as before.
- **SAVE PROJECT AS opens in the folder you last saved to**, the same as SAVE AS for a picture. It used to open beside the .draw.
- **macOS**: DRAW compiles again (a name in RIP SELECT was also Apple's).
- **BALLDROP, a New Year's ball drop as a code layer** (`SAMPLES/CODE-LAYERS/BALLDROP.md`): countdown, ball, fireworks with a show script, drones that build any SVG logo, a soundtrack. Key CLOCK and it plays; `BALLDROP-DEMO.draw` is keyed already. It also runs on its own and counts down to the real midnight.
- Fixed: a code layer with a large form lost its last values: DRAW hands over up to 255 now (was 128).
- Fixed: a code layer running on its own with its form: buttons that set a value did nothing.
- Fixed: a `.draw` with a code layer, opened away from its source, stopped at *File DRAW-LAYER.BM not found*: DRAW brings that library itself.
- **The `.draw` samples are in the downloads** (`SAMPLES/`): X-sheet, animation, color cycling, the ball drop demo.

## 3.0.0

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

## 2.10.0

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

## 2.9.0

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

## 2.8.0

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

## 2.7.1

Fixes, plus a Quantize Steps slider in the Advanced Color Picker.

- **The Linux download runs on current distros again.** The 2.7.0 Linux package was built on a newer system than most people have and stopped at start with "GLIBC_2.43 not found" on Debian 13, Ubuntu 24.04 and others. It is built on Ubuntu 24.04 now.
- **Advanced Color Picker: Quantize Steps slider** under the wheel (left end = off, up to 32 steps; Settings → Panels → Show Quantize Slider hides it). A gear at the picker's top right opens Settings at the picker's section. Dragging in the picker keeps tracking when the mouse leaves the panel.
- **Color Mixer.** The top rows of the color square and hue bar pick colors instead of dragging the window. The FG end of the FG/BG strip follows the color you pick. The hex box takes Delete, BackSpace, arrows and Home / End, shows a BackSpace at once, and blocks DRAW's shortcuts while you type; Enter applies a valid color, and Esc, Tab or a click anywhere else leaves the box and shows the current color. Clicking into the box selects its text, so typing replaces it.
- **Typed text stays inside its box** (Color Mixer hex, Controls FIND) instead of running over the label beside it.
- **Aseprite:** an animated `.aseprite` file opens as its first frame, with part-transparent pixels exact. It opened with every frame painted on top of each other, and those pixels came out darker.
- **Docking.** One border line between every column, the canvas and the Browser band (some had two lines, some none). With the Browser docked in its band, the canvas scrollbars stop at the band's edge, the Browser's X closes it instead of starting a resize, and clicking any window's close box no longer draws on the canvas under it.
- **The Smart Shapes flyout stays on top** of the floating windows while you hold the button.

## 2.7.0

Floating panels and windows now behave like windows on your desktop, plus a round of docking fixes.

- **Floating windows stack.** Click any floating panel or window (toolbox, layers, organizer, drawer, bars, character map, Preview, Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control, Browser, Customize Toolbars) and it comes to the front. The one in front is drawn whole - grip, border and contents - and only it takes clicks where they overlap.
- **Snap Panel Edges** (View → Snap Panel Edges, on by default) makes a dragged floating panel snap to the other floating panels' edges and keeps them from overlapping. Hold a panel still against a snap for about 1.5 seconds and it lets go, so you can drop it on top of another panel. Turn it off to move panels freely.
- **Panels size to their contents.** A floating drawer stops growing at its widest bin grid and once every bin row shows. A column holding only the organizer or the drawer stops widening once everything in it shows. A floating toolbox's window snaps to its button grid. No more black areas beside or under them.
- **The toolbox follows the layers' width.** Docked under the layers, a wider column lays the toolbox's buttons out in more columns and fewer rows, leaving the height to the layers.
- **Columns keep their own widths.** A column without the toolbox (the organizer or drawer docked apart, the character map, a docked window) gets its own resize edge, and dragging the toolbox no longer resizes it.
- **Browser panes always fit.** The places, file list and preview panes never overlap or vanish when you resize the Browser or toggle its preview, and your pane widths are kept. Mouse-wheel scrolling over the Browser redraws at once.
- **Fixes.** Layer rows are clickable when the layers sit below another panel, and dropping a dragged layer on the panel below no longer deletes it. The docked Preview drags by its whole title bar. Floating layers resize narrower than their docked width. Hidden or collapsed panels no longer show tooltips. The character map's last row and the edit / advanced bars' top icons no longer get stuck out of view. Group child rows' opacity bars are clickable, and nested collapsed groups no longer shift rows.

## 2.6.1

Two fixes: QB64 code export with fills, and the Annotate arrow.

- **Exported QB64 programs keep the shapes a fill goes around.** Draw a few shapes in different colors, fill the background around them, and export with File → Export QB64 Project: the program showed the fill color over every shape except the last one drawn. The export now writes a `FloodFill` helper that fills exactly like DRAW's Fill tool, and a layer with fills is drawn on its own image so its fills don't reach the layers below. A fill the helper can't repeat exactly (inside a selection, with opacity lock, with symmetry) is exported as its pixels.
- **The Annotate arrow keeps its head on every line.** From the second arrow on, lines were drawn without a head.
- **Annotate toolbar buttons are told apart.** The Annotate commands showed five identical "ANT" tiles. They now read AR, HG, RD, NM and RST.

## 2.6.0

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

## 2.5.1

A quick fix for laggy menus.

- **Menus are snappy again with an image on the clipboard.** If the clipboard held an image, such as a screenshot, every hover update while a menu was open copied and decoded that image. The highlight and the hover sound trailed the pointer by about 100ms. DRAW now checks the clipboard once, when a menu opens, which brings each hover update back to about 1ms. A small periodic stutter while menus were closed is gone too.

## 2.5.0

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

## 2.4.0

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

## 2.3.3

A polish-and-fix patch focused on fullscreen and cross-platform display handling.

- **Native fullscreen** — press **`Alt+Enter`**, use **View → Fullscreen**, or search *Toggle Fullscreen* in the command palette. It toggles live (no restart), remembers the state across launches, and enters antialiased so fullscreen text isn't jagged on high-DPI displays. (The old Settings checkbox is gone.)
- **Hide/Show All (`F11`) now includes the Advanced Color Picker** — it was previously left visible when everything else hid.
- **[Linux] Opt-in display-scale detection** — set `LINUX_HIDPI_SCALE=TRUE` and DRAW folds the desktop's display scale (`QT_SCALE_FACTOR` / `GDK_SCALE` / `Xft.dpi`, etc.) into its sizing math so the UI comes out right on KDE and other fractionally-scaled X11 desktops. Default off; Wayland needs no correction and gets none.
- **[Windows] The stray console window is hidden** on normal launches (kept in developer mode).
- **Tooltips wrap to their container** and the Open-dialog tooltip now renders at the dialog's scale.

## 2.1.1

A polish-and-fix patch — more beta-tester field reports (thanks TempodiBasic) plus a QA-harness deep dive and Image Browser improvements.

- **Filled shapes no longer vanish after a move** — drawing a filled rectangle, ellipse, or polygon on a layer that had been moved (which promotes it to an apron-extended buffer) now lands correctly on the canvas instead of the invisible off-canvas apron border.
- **Click outside a floating selection to drop it** — after copy/paste or a move, clicking outside the floating selection now finalises it once and deselects (Photoshop/GIMP/Krita style); it no longer stays "live" and re-stamps on the next drag. **Select All** and **Deselect** now appear in the **Edit** menu too (they were hotkey-only — `Ctrl+A` / `Ctrl+D` or `Esc`).
- **Readable filenames in the Open dialog** — the Name column scales with the UI font, so long filenames are no longer clipped to a few characters at higher display scales.
- **Image Browser — Settings → Browser tab** — configure the browser's geometry (auto-save or fixed size/position), starting directory, and appearance defaults (view mode, thumbnail size, show-hidden, preview pane, sort order), plus add/remove **Places** bookmarks; appearance changes apply to the live browser immediately. Browser window geometry now round-trips reliably across close/reopen, including at display scales above 1×.
- **Browser fixes** — the toolbox no longer re-opens the last image (or drops a transparent canvas) from stale dialog state, and Controls presets now reflect in the CURRENT KEY column when loaded.

## 2.1.0

**Customizable shortcuts** — DRAW's keyboard *and* mouse controls are now fully rebindable, backed by a registry-driven input system.

- **Customize Controls dialog** (Edit → Customize Controls) — search any command in the FIND box, click **SET…** to capture a new key, mouse button, wheel direction, or mouse tilt, and rebind it live. Conflicts warn-and-steal; a **RESET ALL** button restores factory defaults instantly; rows changed from default are flagged with a marker.
- **Keymap presets** — one click loads a shipped keymap: Aseprite, Photoshop, GIMP, Krita, Illustrator, Procreate, MS Paint, Pro Motion, or DeluxePaint.
- **Export your keymap** to **Markdown, HTML, or PDF** straight from the dialog, reflecting your live overrides.
- **Mouse wheel is bindable** — the vertical wheel (zoom by default), the mouse's horizontal **tilt**, the extra thumb buttons (Back/Forward → Undo/Redo by default), and the pan-drag button can all be reassigned. New **Pan Up/Down/Left/Right** actions can be bound to the wheel or tilt for scroll-to-pan.
- **Right-click zooms out** with the Zoom tool (left-click still zooms in).
- **SHORTCUTS.md** is now generated directly from the input registry, so the reference can never drift from the app. (The old `CHEATSHEET.md` now redirects here.)
- Bindings persist across sessions in `DRAW.bindings`; override any of them from the CLI with `--load-preset`.

## 2.0.3

A focused bug-fix patch for the **Magic Wand → Copy → Paste → Move → Flip** workflow,
from a beta tester's field report.

- **Paste lands where you can see it** — a pasted selection now always appears centred on the canvas as a floating selection, instead of jumping to the mouse/menu position (which could drop it off-canvas).
- **Move repositions, it doesn't stamp** — dragging a pasted selection now moves the single instance; it no longer leaves a destructive trail of copies on every drag. Stamping still works on demand with **Alt+drag**.
- **Paste keeps transparency** — a pasted selection's transparent pixels show the image underneath instead of punching a hole in it.
- **Flip after move is clean** — flipping a pasted-then-moved selection shows only the flipped result, with no ghosted/doubled fusion.
- **Magic Wand works after a paste/move** — re-selecting a same-colour area with the Wand after a paste/move/deselect cycle now grabs the correct contiguous shape instead of a jagged, wrong region.
- **Paste is undoable** — a single `Ctrl+Z` removes a pasted selection.

## 2.0.2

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

## 2.0.1

A stability patch — a deep bug-hunt closed 40+ defects across undo/redo, layer
groups, transform/move, export, importers, and input handling.

- **Crash fix** — dragging an off-canvas magic-wand selection no longer crashes (Critical Error #300 "Memory region out of range"); crash notices are now non-blocking instead of a modal you had to dismiss.
- **Transform Selection** — warp just the selection mask (Photoshop-style) from **Select → Transform…**, a flyout with all five modes (Scale, Rotate, Shear, Distort, Perspective); Distort now honors inward (concave) drags.
- **Undo/redo correctness** — layer group membership survives undo intact; a visibility/opacity change after an undo no longer strands a stale redo; palette edits undo cleanly with no phantom states.
- **No data loss** — mask-aware transform keeps pixels outside the selection; Merge Down/Visible preserves text-layer content; off-canvas transform/move results grow an apron instead of clipping.
- **Export & AI** — group-aware flatten (hidden-group children included), Export Selection honors apron + hidden groups, ANSI selection export honors non-rectangular masks, QB64 code export copies fonts natively on Windows; AI generate/batch can't write to the wrong layer if layers change mid-generation.

## 2.0.0

- **Massive Effects system** — a full Photoshop / Alien-Skin "Eye Candy"-style **EFFECTS** menu: SHAPE effects (Fire, Smoke, Snow, Water Drops, Electrify, Glass, Drip, Icicles, Motion Trail, Corona, Backlight, Cutout, Bevel, Chrome), TEXTURE engines (Wood, Marble, Brick, Weave, Reptile, Stone Wall, Diamond Plate, Lightning, Brushed Metal, Ripples, Fur, Rust), and RENDER engines (Sky, Grid, Terrain, Clouds, Lens Flare, Kaleidoscope) — every dialog with a live split preview, wheel sliders, an angle **dial**, **seed**, **MIX** (blend-with-original), and **Reset-to-Default**; effects can be **clipped to a selection** or run **selection-as-shape**.
- **Anti-Aliasing mode** (default OFF, per-document) — soft, coverage-blended edges for Brush/Dot, Line, Ellipse, Poly-line, Bezier, Poly-fill, all Smart Shapes, and a soft **coverage-subtract Eraser**; toggle from Edit → Anti-Aliasing or the shared Edit Bar **Edge-Mode** button (Pixel-Perfect ⟷ AA). AA off is byte-for-byte identical to before.
- **Kits** — export/install asset **kits** (ZIP bundles of fonts, palettes, brushes, and themes) with a manifest, per-type item picker, and headless export/install flags.
- **Multiple instances** — run isolated DRAW windows with a shared clipboard and **Copy/Paste/Send Layer** between them; background music plays only in the primary window.
- **Target-aware drag-and-drop** — drop an image on the canvas (stamp), the layer panel (new layer), the brush bin (custom brush), or the menu bar (open in a new window).
- **OS hardware cursor** — icon cursors via `_MOUSECURSOR` for render-free canvas moves (toggle in Settings).
- **Live theming** — a DARK theme, instant theme switching with no restart (`Ctrl+Shift+F5` to reload), and a `/create-draw-theme` workflow.
- **User-installable fonts** — TDF / bitmap / Color Bitmap fonts with preview strips in the pickers.
- **Config & CLI** — `--option KEY=VALUE` overrides and a `--options-list` registry; OS-enforced min/max window size (HiDPI-aware).
