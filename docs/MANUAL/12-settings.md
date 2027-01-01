# Ch. 12  ⚙️ UI Customization & Settings

<!-- films: playlist 11 12 13 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLHDy5DMRFJAI" title="DRAW in detail 11: Make DRAW yours"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 11: Make DRAW yours](https://www.youtube.com/playlist?list=PLHDy5DMRFJAI) · <a href="https://www.youtube.com/playlist?list=PLE_0KQurPwxQ" title="DRAW in detail 12: Style DRAW"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 12: Style DRAW](https://www.youtube.com/playlist?list=PLE_0KQurPwxQ) · <a href="https://www.youtube.com/playlist?list=PLGpyg563mt7g" title="DRAW in detail 13: Make your own theme"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 13: Make your own theme](https://www.youtube.com/playlist?list=PLGpyg563mt7g)
<!-- /films -->

> **What you'll learn:** How to configure DRAW to your taste — the fourteen-tab settings dialog, theming, panel docking, and the various ways `DRAW.cfg` works under the hood.

---

## Settings Dialog — All 14 Tabs Explained

<!-- films: 11.01 -->
<a href="https://youtu.be/plSx0x_wapQ" title="Settings that matter first"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Settings that matter first](https://youtu.be/plSx0x_wapQ)
<!-- /films -->

> 🎯 **Goal:** Configure DRAW to your preferences.

Open the settings dialog with `Ctrl+,` (comma) or `Edit → Settings`. The dialog has fourteen tabs covering every persistent option.

Every tab is drawn from a web page in `ASSETS/UI` (`settings-general.html`, `settings-grid.html`, ... `settings-code.html`). You can open one in a web browser to see or restyle it; each control's name is the `DRAW.cfg` key it sets. Over any slider, number box or dropdown the mouse wheel steps it (hold `Shift` for ten steps), and a middle-click puts it back to DRAW's default - a colour, a row of choices (such as the grid's square sizes) and a check box too. Each slider's value sits in a number box beside it: click it, erase and type as in any text box - the number is put in range (an FPS of 10 becomes the minimum 15, 200 the maximum 120) when you press `Enter` or leave the box, never while you type. Anywhere else the wheel scrolls the tab, and a click on the background takes the cursor out of a field. A tab always opens at its top. `Enter` is **OK** and `Esc` is **Cancel**. While you are typing in a field, `Enter` puts its value in and leaves the field (a second `Enter` is **OK**), `Esc` only leaves the field, and `Tab` moves to the next one.

| Tab | What it controls |
| --- | --- |
| **General** | **Display** (UI Scale, 0 = auto), **Performance** (FPS limits: drawing, idle, cursor, dialogs), **Startup Defaults** (splash, NEW IMAGE on startup, **Enable AI Features**, multiple instances, maximum layers, brush size, nudge distance), **Canvas** (default size, apron size %), **Cursors & Tooltips** (tooltips and the **Help Card**: on/off, the edge it docks to, hover delay; **Tooltip Delay** and **Help Card Delay** are 0–5000 ms, 0 = instant), **Screen Capture** (backend, your own capture command - `{file}` stands for the file it should write -, delay), **Saving** (a `.draw` beside saved images), **Drag + Drop** (what a file dropped from the desktop does on the canvas, the brush bins, the layer panel and the menu bar; see *Drag and drop* in Ch. 10), **Canvas Recording**, **BAS Export** and the **Opacity Slider**. |
| **Grid & Guides** | **Pixel Grid** (size, geometry, alignment, snap, opacity), **Selection Outline** (the marching ants' two colors and width), **Crosshair** (its look) and **Angle Snapping** (the snap step in degrees). |
| **Palette** | Default palette, recent-palettes list size, Lospec UI visibility; the **Palette Strip**'s size and **Strip Edge** (Bottom / Top / Left / Right — on a side the strip is a column, its rows turned into columns, the palette dropdown above the chips; also the strip's right-click menu → Edge). |
| **Panels** | Default visibility for Toolbox, Layers, Edit Bar, Advanced Bar, PANELS Bar, I/O Bar, Preview, Character Map, Drawer, Color Mixer; Layers panel options, including **Thumbnails** (Off / Tiny / Small / Medium), **Thumbnail Shows** (Content / Canvas), **Min Crop (px)** and **Layer Bar** (Off / Top / Bottom); the animation **Lightbox Strip**: **Strip Layout** (Tray / Row), **Min Cell (px)** and **Cell Size (px)**, and **X-Sheet Rows** (Text / Tiny / Small / Medium: the layer rows and the SOUND rows, whose waveform grows with them). |
| **Audio** | SFX and music enable/disable, master volume, mute. |
| **Fonts & Text** | The Text tool's default size; which font sources the pickers list (OS, DRAW's own, yours); the **Character Grid** (cell width / height - 0 is off - its opacity and colour - versions up to 3.0.0 ignored the colour); **Font Previews** (on / off, size, the strip's largest width and height, colours, and the sample text - `{Font}`, `{FONT}`, `{font}` put in the font's name, `{NumGlyphs}` its character count; the + buttons add a snippet). The preset buttons under SIZE, MAX WIDTH and MAX HEIGHT set those numbers in one click. |
| **Appearance** | **Theme**, and the **STYLE MAP** button for colors of your own (see *Your own colors and looks* below); the scrollbars, the picker's loupe and the color of a new layer; **Show Checks** (the transparency checkerboard on / off - off shows one flat tone; a palette chip dropped on a see-through part of the canvas recolors the squares it lands on, or that flat tone; middle-click the status bar's **X** chip to put them all back) and **Check Strength** (0-255: how far the two check colors stand apart). The NEW IMAGE dialog's OVERLAYS can set these too. A colour field takes `#RRGGBB`, or `#RRGGBBAA` for a see-through one (the default layer background is `#00000000`, clear). The wheel steps a slider, number or the theme list; a middle-click puts a slider, number or colour back to DRAW's default (the theme's, for the loupe). |
| **Directories** | DRAW's own folders (config, data, cache - read-only, and whether they are the OS's places or portable); the folders Save and Open dialogs start in and the templates folder; the last folders used for open, save, import, exports, extract and palettes; the drawer sets (`.dset`) DRAW starts with. Type a path, or pick one with **...**; **OPEN** shows that folder in your file manager. |
| **Browser** | The image browser's size and place (or let it remember them), the folder it opens in, how it shows files at first (view, thumbnail size, hidden files, preview pane, sort), and its **Places** - folder shortcuts: choose a folder under ADD FOLDER and press **ADD**, **X** takes one off. **RESET TO DEFAULTS** puts this tab's values back and keeps the places. |
| **Animation** | The X-sheet's default zoom (**Default Zoom: Show All Frames** - every frame across, or a thumbnail a tick), the X-sheet's **Contrast** (its grid, guides and dotted lines stronger or softer; also `Ctrl+Alt+Shift+wheel` over the X-sheet, `Ctrl+Alt+Shift+middle-click` resets), the transform widget's **Opacity %** (what it starts at and what `Ctrl+Alt+Shift+middle-click` over it restores), the lane curves' **Line Thickness** (1-4 px), **Lane Thumbnails** (Off / Keyframes / Every Frame: thumbnails drawn through the lanes on a laned layer's main X-sheet row), and **Keyframe Lane Colors** - one colour per lane (X, Y, SCALE X / Y, ROTATE, OPACITY, TINT, PIVOT X / Y, VOLUME, PAN) for its curve on the X-sheet and its swatch on the Animation panel's LANES page; **Default Colors** puts them back. Also **ANIM → Set Up → Animation Settings…**. Click a lane's swatch for the colour picker, or click its `#RRGGBB` field and type one (`Esc` leaves the field; `Esc` again closes Settings). |
| **Pen Control** | Everything for a drawing tablet and stroke smoothing, the same settings as the **Pen Control** panel (View → Panels → Pen Control). **Pen Tablet**: Pen Pressure on or off; pressure sets brush size, mix paint and opacity, each with its lightest-touch value; the tip threshold and the pressure curve. **Position Smoothing**: Smooth Position on or off, the mode (Pulled String / Moving Average / EMA / Inertia), Amount, Catch Up, the guide line and cursor and their colour. **Pressure Processing**: Smooth Pressure on or off, the mode (Fixed / Hold / Average / EMA) and Amount. **Speed Scaling**: Scale Pressure by Speed on or off, the gain at rest and at speed (×100), Fast Speed in screen px/s and Speed Smoothing. See *Pen Tablets & Pressure* and *Stroke Smoothing* in Ch. 2. |
| **Textmode** | TEXTMODE art (see *TEXTMODE ART* in Ch. 7): the **Author** and **Group** written into a file's SAUCE record; **Textmode Editors** (outside programs a page can be opened in, each with a name, path, arguments and environment; **ADD** picks one, **X** removes it); **Textmode Defaults** (show the Character Map and use its pages, show and snap to the character grid, the 9 px ANSI cell, the PETSCII background and colours); **Default Colors** (the foreground and background a new page starts with); **Textmode Export** (all visible layers or one); **Textmode Keys** (the alternate F-key chord); the **Character Map** panel (visible at startup, cells per row, cell size and padding, tab width, font size range). |
| **CODE** | Code layers (layers drawn by QB64-PE programs): when they redraw (**Refresh** Manual / Auto / Every, **Time Limit**), when their source is kept inside the `.draw` (**Embed Source**), the **QB64-PE Compiler** (its path, environment and arguments), **Run Arguments**, the **Text Editor** EDIT SOURCE opens (**Open With** System / VS Code / QB64PE IDE, or any editor with its environment and arguments), and **Vars**: every value DRAW hands a program. See [Ch. 23 — Code Layers](23-code-layers.md). |
| **VECTOR** | Vector layers: soft edges or hard pixels, snapping to pixels, how much the Brush smooths, what marquees do (cut or select), cut edges, how far a selection reaches, the style of new objects, DRAW data in SVG files. See [Ch. 25](25-vector-layers.md). |

### Enable AI Features

AI image generation is **off by default**, and while it is off DRAW surfaces
nothing about it — no AI menu, no commands, no layer markers, no status text.
Some people want nothing to do with generative tooling, and a disabled-but-
visible feature is still in the way.

Tick **Enable AI Features** in the General tab to turn it on. That checkbox is
the only place AI is mentioned while disabled. See
[Ch. 21 — AI Image Generation](21-ai-generation.md).

### User fonts

Drop your own fonts into DRAW's **user data directory** and they show up in the
font pickers — no reinstall, no config editing. The base folder is
`<data>/FONTS/` (Linux `~/.local/share/DRAW/FONTS/`, with the platform data-dir
equivalent on macOS/Windows). Where each type goes:

| Font type | Extensions | Where to put it |
| --- | --- | --- |
| **TTF / OTF** | `.ttf` `.otf` | `FONTS/` root **or** any subfolder |
| **Bitmap** | `.fxx`/F16/F14/F08, `.psf`, `.bdf`, `.pcf`, `.fon` | a **subfolder** of `FONTS/` |
| **Color bitmap (CBF)** | DPaint-style `.bmp` spritesheets | a **subfolder** of `FONTS/` |
| **TheDraw** | `.TDF` | `FONTS/THEDRAW/` — plain `.TDF` files, no `.TDX` index needed |

A subfolder's name becomes its group label in the font dropdown. Each source has
a checkbox in the **Fonts** settings tab — **User TTF/OTF Fonts**, **User Bitmap
Fonts**, **User TDF Fonts** — mirrored by `FONTS_INCLUDE_USER`,
`FONTS_INCLUDE_USER_BITMAP`, and `FONTS_INCLUDE_USER_TDF` in `DRAW.cfg`. Toggles
take effect on the next launch.

### `DRAW.cfg`

`DRAW.cfg` is a plain-text key/value file that lives in your system's config folder: `~/.config/DRAW/` on Linux, `~/Library/Application Support/DRAW/` on macOS, `%APPDATA%\DRAW\` on Windows. (Only a portable DRAW keeps it next to the executable.) You can hand-edit it any time. There are also **OS-specific** variants — `DRAW.linux.cfg`, `DRAW.macOS.cfg`, `DRAW.windows.cfg` — that override the base file when present.

CLI flags:

- `--config /path/to/your.cfg` — use a non-default config file.
- `--config-upgrade` — reconcile your existing config with any new defaults introduced by an upgrade. Recommended after each release.
- `--option KEY=VALUE` — override any config key from the command line (repeatable; beats the `.cfg`). E.g. `--option FONTS_INCLUDE_USER_TDF=TRUE`.
- `--options-list` — print every config key with its default and description, then exit.
- `--cfg` — print the path of the config file DRAW is actually using (after `--config`, OS-specific files and `--portable` are taken into account), then exit. Handy as `vim $(DRAW --cfg)`.
- `--dirs` — list every DRAW folder: config, data, cache, crash logs, templates, brush/pattern/gradient sets, palettes, fonts, and the current theme's images, sounds, music, cursors and fonts.
- `--dir-NAME` — print one of those folders as a bare path, e.g. `cd $(DRAW --dir-theme-sounds)` or `ls $(DRAW --dir-crash-logs)`. Names: `cfg data cache crash-logs templates brushes patterns gradients palettes fonts theme theme-images theme-sounds theme-music theme-cursors theme-fonts`.

`DRAW --help` is colored in a terminal (plain when piped, with `--no-color`, or when `NO_COLOR` is set). If `ASSETS/DRAW.ans` exists, the ANSI-art logo in it is printed above the help.

<div class="page-break"></div>

## Theming — Icons, Colors & Sounds

<!-- films: 11.02 -->
<a href="https://youtu.be/UROfFEkzvVk" title="Themes and sizes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Themes and sizes](https://youtu.be/UROfFEkzvVk)
<!-- /films -->

> 🎯 **Goal:** Customize DRAW's look and feel.

A **theme** is a folder under `ASSETS/THEMES/` that contains:

- A `THEME.CFG` file with all UI colors.
- A directory of icon PNGs (replaceable per theme — see `ASSETS/THEMES/DEFAULT/IMAGES/`).
- A `SOUNDS/` folder of WAV/OGG files (per-theme SFX).
- A `MUSIC/` folder of tracker tunes that play on startup or via the Audio menu.
- A `FONTS/` folder of bitmap and vector fonts.
- A `splash.png` for the launch animation.

Anything you can theme — UI palette, transform-overlay frame, smart-guide colors, layer panel highlights — lives in `THEME.CFG`. **No recompile is required**; DRAW reloads themes at runtime.

### The themes DRAW comes with

<!-- films: 12.01 12.09 -->
<a href="https://youtu.be/AZD2ZfavL2A" title="A new look with one click"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A new look with one click](https://youtu.be/AZD2ZfavL2A) · <a href="https://youtu.be/YRDDbLmLeuU" title="A theme to give away"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A theme to give away](https://youtu.be/YRDDbLmLeuU)
<!-- /films -->

Choose one in **SETTINGS → APPEARANCE**, or see each one tried on DRAW in the **STYLE MAP** (LOOKS, THE THEME). Start from any of them and change what you like.

| Theme | What it is |
|---|---|
| **DEFAULT**, **DARK** | DRAW's own two |
| **HIGH-CONTRAST** | white and yellow on black, the easiest to read in the dark |
| **PAPER** | dark ink on warm paper, easy to read by day |
| **PLUM** | deep purple with hot pink |
| **CANDY** | pink, mint and lilac |
| **SYNTHWAVE** | neon at night: violet, magenta, cyan |
| **WORKBENCH** | a 1985 desktop: blue, white, orange |
| **C64** | the two blues of 1982 |
| **DOS-BLUE** | text mode file managers and BBS nights |
| **GRAY-95** | the gray desktop of 1995 |
| **GREEN-SCREEN** | a phosphor terminal |

The ten below DARK are made of colors only: a small `THEME.CFG` with `BASE=DARK` and one line of `COLORS=`. Copy such a folder under a new name, change the line, start DRAW again, and you have a theme of your own to give away. They show the buttons' pictures tinted; the picture files are not changed.

### Your own colors and looks: the STYLE MAP

<!-- films: 12.02 12.03 12.10 -->
<a href="https://youtu.be/Yg0e7ZZu4F8" title="Click a part, give it a color"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Click a part, give it a color](https://youtu.be/Yg0e7ZZu4F8) · <a href="https://youtu.be/2Od8pnxQ0hI" title="One part, a group, all of it"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[One part, a group, all of it](https://youtu.be/2Od8pnxQ0hI) · <a href="https://youtu.be/3Zag14ThiiE" title="DRAW in your own colors"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in your own colors](https://youtu.be/3Zag14ThiiE)
<!-- /films -->

**EDIT → STYLE MAP...** (also a button under THEME in **SETTINGS → APPEARANCE**) shows DRAW itself as a large picture. Click any part of it to style that part. It changes DRAW only, never your artwork or its palette, and the picture shows a change at once.

**What you style.** Click a part in the picture, or its name in the list below it: tools, bars, panels, the area around the canvas, menus and windows. The wheel zooms in. Then choose how far a change goes:

- **THIS PART**: only the EDIT BAR, for example.
- **ALL BARS** (or ALL TOOLS, PANELS, MENUS, WINDOWS): every part of that group.
- **EVERYTHING**: all of DRAW.

A part's own color wins over its group's, and a group's over EVERYTHING's. Sliders add up: the part's first, then its group's, then EVERYTHING's on top. A `*` beside a name means it has something of its own. Beside each color you read whose it is (OWN COLOR, AS ALL BARS, THE THEME'S), and **X** lets your color go again.

<!-- films: 12.05 -->
<a href="https://youtu.be/JMF8Yf15iEU" title="Buttons, lists and windows"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Buttons, lists and windows](https://youtu.be/JMF8Yf15iEU)
<!-- /films -->

**SAMPLE** shows what is not on the screen at the moment, such as menus, questions and effect windows: each kind of button, field, slider and list. Click a piece of it, an OK button for example, to get to its color.

The four pages at the right:

<!-- films: 12.04 12.06 12.07 12.08 -->
<a href="https://youtu.be/4rN9A80qzmg" title="Turn all colors at once"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Turn all colors at once](https://youtu.be/4rN9A80qzmg) · <a href="https://youtu.be/0rWj_wGF4ZE" title="Sliders and their ticks"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Sliders and their ticks](https://youtu.be/0rWj_wGF4ZE) · <a href="https://youtu.be/3STyQf6jOLs" title="The pictures on the buttons"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[The pictures on the buttons](https://youtu.be/3STyQf6jOLs) · <a href="https://youtu.be/N2ZnZ3kxWjQ" title="Borrow a look, keep a look"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Borrow a look, keep a look](https://youtu.be/N2ZnZ3kxWjQ)
<!-- /films -->

1. **COLORS**: ACCENT, BACKGROUND, BUTTON, FIELD, LINE, TEXT, QUIET TEXT, SELECTED. Below them are HUE, SATURATION, BRIGHTNESS, CONTRAST, SHADE (buttons lighter at the top) and INVERT for all of them at once. The colors you chose are kept as you chose them.
2. **CONTROLS**: OK, CANCEL, DELETE, warning and special buttons, pressed buttons, sliders, checks, fields, lists, headings and more, each with a color of its own. **SLIDERS** has one for each piece: knob, track, outline, fill, small ticks and the default's large tick. **HOW MUCH OF IT SHOWS** below them goes from 100 % down to 0, which takes a piece away: TICKS 0 leaves only the large ones, DEFAULT TICK 0 takes those away too.
3. **PICTURES**: HUE, SATURATION, BRIGHTNESS and CONTRAST for the pictures on the buttons, and AS DRAWN or TINTED (in your BUTTON and TEXT colors). The sliders of COLORS never touch the pictures. Only the screen changes, the picture files stay as they are.
4. **LOOKS**: a part or a group as another theme has it. **SAVE AS MY LOOK** keeps what you made under a name, for any other part. **COPY LOOK** and **PASTE LOOK** carry it over once. At EVERYTHING you choose the theme itself.

The **pipette** beside a color takes the next color you click, anywhere in the window. A click on the color itself opens the color window (Chapter 3), and the map shows each color while you try it.

**UNDO** (Ctrl+Z) goes back step by step, **HOLD: BEFORE** shows how it was while you hold it down. **RESET THIS** clears what is named at the top, **RESET ALL** every change to this theme. **OK** keeps it, **CANCEL** puts back what was there when you opened the map.

Text stays readable: when a background and its text come too close, DRAW moves the text. Each theme remembers its own changes (`THEME_COLORS` and `THEME_LOOKS` in `DRAW.cfg`); the theme's files are not touched.

![The STYLE MAP: DRAW as a picture, its parts by name below it, and the colors of the part you clicked](images/ch12-style-map.png)

![Every piece of a slider has a color of its own: knob, fill, small ticks and the large tick of the default (theme CANDY)](images/ch12-sliders.png)

### Make your own theme: THEME EDIT

<!-- films: 13.01 -->
<a href="https://youtu.be/EalI2iVCsRU" title="A theme of your own"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A theme of your own](https://youtu.be/EalI2iVCsRU)
<!-- /films -->

The STYLE MAP changes colors. **THEME EDIT** changes everything a theme is made of: each color, size and distance, the icons, the pointers, the fonts, the picture DRAW starts with. You work on a copy, and every change shows in DRAW at once.

Start DRAW from a terminal, in its folder (`DRAW.exe` on Windows, `./DRAW` on Linux and a Mac):

```
DRAW --theme-edit --theme-name CAMPFIRE --theme-edit-base DEFAULT
```

| Option | What it does |
|---|---|
| `--theme-edit` | Start with the theme editor |
| `--theme-name NAME` | The theme you edit. One that does not exist yet is made |
| `--theme-edit-base NAME` | The theme a new one starts from, as a copy |
| `--theme-edit-start-inspector` | Open the inspector at once |
| `--theme-edit-autosave-mins N` | Save by itself every N minutes (1 to 60) |
| `--theme-edit-keep-num-backups N` | Keep the last N versions of the file (1 to 10; without it, none) |

Your theme is a folder, `ASSETS/THEMES/CAMPFIRE`: `THEME.CFG` (all colors and sizes, with comments), `IMAGES`, `CURSORS`, `FONTS`, `SOUNDS`, `MUSIC` and `splash.png`. The theme it was copied from is never touched. To leave, start DRAW without these options.

### THEME EDIT: the inspector

<!-- films: 13.02 -->
<a href="https://youtu.be/q5aEd-a1qsU" title="Look inside DRAW"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Look inside DRAW](https://youtu.be/q5aEd-a1qsU)
<!-- /films -->

``Ctrl+Alt+` `` (the key left of the 1) turns the **inspector** on and off.

- **INSPECT** is lit: point at any part of DRAW. It gets a frame, and the inspector names it. A click picks it.
- **ELEMENTS** is the tree of all parts on the screen. Point at a row to see where that part is, click the row to pick it, click its arrow to open the branch. `Ctrl+H` hides the frames.
- Below it are the pictures and the values of the picked part. **COMPUTED** lists only the values that draw it. The last line explains the row under the pointer.
- The letters in the title dock the panel **L**eft, **R**ight, at the **T**op or **B**ottom, or let it **F**loat. The number is its size.

### THEME EDIT: change a value

<!-- films: 13.03 -->
<a href="https://youtu.be/NxpqLZn0m8o" title="Change it while you watch"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Change it while you watch](https://youtu.be/NxpqLZn0m8o)
<!-- /films -->

| You do | What happens |
|---|---|
| Click a value, then turn the wheel | One step up or down. With `Shift`, ten |
| Double-click a value | Type it, then `Enter`. A color also takes `#RRGGBB` |
| Middle-click a value | Back to what it was when you started |
| Click a color's square | The color window |
| `Shift+click` the square | Takes the drawing color |
| Right-click the square | Makes it the drawing color |
| Click the pipette at the end of the row | Takes a color from anywhere on the screen |
| `Ctrl+C`, `Ctrl+V` | Copies the row's value to another row |

**FILTER** finds a value by a part of its name, **ALL** lists every value of the theme. Amber means changed, a star means not saved yet.

### THEME EDIT: a whole family of colors

<!-- films: 13.04 -->
<a href="https://youtu.be/_EfrjJWzVkY" title="Warm colors"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Warm colors](https://youtu.be/_EfrjJWzVkY)
<!-- /films -->

Most colors of DRAW come from a few. Write them as one line above the first `[SECTION]` of `THEME.CFG`, and DRAW works out the others:

```
COLORS=BACKGROUND=241A2C,BUTTON=5A3A2C,FIELD=17101C,LINE=7E5540,TEXT=FFF4DC,ACCENT=FFB43C,SELECTED=8C3A1E,MENU_BAR=3A2430,ICONS=1
```

`ICONS=1` gives the gray icons the colors of BUTTON and TEXT; an icon with colors of its own keeps them. Save the file, and DRAW reads it again by itself. You can also find the colors with the mouse, in the STYLE MAP of a DRAW started as always: it keeps them in `DRAW.cfg`, at `THEME_COLORS`, after the theme's name and a colon.

A color you set in the inspector of such a theme is saved with the word `EXACT` after it, and the line leaves it alone. Take the word away, and the line moves it with the others.

### THEME EDIT: icons and pointers

<!-- films: 13.05 13.06 13.07 -->
<a href="https://youtu.be/vGGHBBwa-Os" title="Draw your first icon"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Draw your first icon](https://youtu.be/vGGHBBwa-Os) · <a href="https://youtu.be/IZ8KXvdESgQ" title="Eight icons, one style"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Eight icons, one style](https://youtu.be/IZ8KXvdESgQ) · <a href="https://youtu.be/UofacXp2Mwo" title="Pointers and the first picture"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Pointers and the first picture](https://youtu.be/UofacXp2Mwo)
<!-- /films -->

**EDIT** at the end of a picture's row opens the file in a second DRAW. Save it there, and the first DRAW shows it at once. A toolbox icon has 11 x 11 pixels. An icon your theme does not have is the one of DEFAULT.

- **IMAGES** lists all pictures of the picked part, the ones on the screen first. Point at a file to see where it is used.
- A pointer is a file in `CURSORS`. The place that clicks is its **hotspot**, two values beside it: `left`, `center`, `right`, `top`, `bottom`, or a number.
- `splash.png` (91 x 146) is the picture DRAW starts with. The values under `SPLASH` place the version number on it.

### THEME EDIT: windows

<!-- films: 13.08 -->
<a href="https://youtu.be/SPn8mxA0CiQ" title="Windows, too"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Windows, too](https://youtu.be/SPn8mxA0CiQ)
<!-- /films -->

**DIALOGS** in the inspector opens a window to edit, such as SETTINGS or NEW IMAGE. You can pick the window, its title bar and its close box. What is inside it can't be picked: press **ALL** and find those colors with **FILTER**. Buttons, fields and sliders are the same in windows and in panels, so their names begin with PANEL: write `panel_button`, `panel_field` or `panel_slider`. The tabs, lines, labels and the colored buttons (OK, CANCEL, RESET) begin with DIALOG, such as `dialog_tab` or `dialog_button_primary`. The open window changes at once, and every other window uses the same colors, also questions, OPEN and SAVE.

### THEME EDIT: save and go back

<!-- films: 13.09 -->
<a href="https://youtu.be/39ZPEZRaMoI" title="Save, and go back in time"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Save, and go back in time](https://youtu.be/39ZPEZRaMoI)
<!-- /films -->

**SAVE** writes the changed values into `THEME.CFG` and leaves your comments alone. DRAW doesn't ask about unsaved values when you close it, so save, or start it with `--theme-edit-autosave-mins 5`. **DIR** opens the theme's folder, **CFG** the file.

With `--theme-edit-keep-num-backups 10`, each save first puts the file as it was into the folder `.history` of your theme, with the date and time in its name. To go back, copy one of them over `THEME.CFG`: DRAW reads it again while it runs.

### THEME EDIT: give your theme away

<!-- films: 13.10 -->
<a href="https://youtu.be/SBqc1r6yDxE" title="Give your theme away"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Give your theme away](https://youtu.be/SBqc1r6yDxE)
<!-- /films -->

Zip the theme's folder without `.history`. Whoever gets it unpacks it into `ASSETS/THEMES`, starts DRAW again and chooses it in **SETTINGS → APPEARANCE**. Values that a newer DRAW adds come from DEFAULT, so an older theme goes on working.

### Display & Toolbar scale

- **Display Scale** — 1× through 8×. Suits HiDPI monitors.
- **Toolbar Scale** — 1× through 4×, `TOOLBAR_SCALE` in `DRAW.cfg` (0 = automatic). It has no control in Settings; there, use **Panel Scale**.
- **Panel Scale** — the Animation, Color Mixer, Advanced Color Picker, 3D Color Space, Pen Control, Swatches, Preview and Browser panels, and the docked Toolbox, Organizer, Drawer, Layers, Edit Bar, Advanced Bar, PANELS Bar, I/O Bar, Character Map, Workflow Buttons, the text tool's bar, the Selection Bar, the MyPaint Brushes and MyPaint Brush Settings, Brushes, History and Actions, each have their own size: **Auto** (the default) follows the UI Scale, or fix one at 1× through 8× — that many screen pixels for each of the panel's pixels, so 1× is as small and sharp as your screen draws. Every panel also takes half steps (1.5×, 2.5× … 7.5×); **In-Between Sizes** says how those look (the artwork in the Preview window and its loupe always keep hard pixels). Right-click the panel's title bar (a docked panel's handle) → **Scale**, or Settings → Panels → Panel Scale. **Set All** at the top of Panel Scale sets every panel at once (Auto, or 1×–8× in half steps). A panel whose Auto is bigger or smaller than the UI Scale — the Toolbox, Organizer and Drawer follow the toolbar ratios, the Preview and Browser their own — keeps that proportion: with the UI Scale at 2 and the Toolbox's Auto at 4, Set All 2 gives the Toolbox 4 and the rest 2 (half steps, 1×–8×). The box shows the value the panels match, or **Mixed** while they differ. The command palette's **Panel Scale Settings** opens Settings right at this section.
- **In-Between Sizes** — how a panel looks at a half step (1.5×, 2.5× …): **Sharp** (the default; crisp and even), **Smooth** (softer) or **Exact Pixels** (hard, but some pixels are wider than others). Whole sizes are always exact. `PANEL_HALF_FILTER` in `DRAW.cfg`: `SHARP`, `SMOOTH` or `NEAREST`.
- **Top/Bottom Docks** — how wide the rows docked along the top and bottom of the canvas area are: **Between Side Docks** (the default; they fill the space between the left and right columns) or **Full Width** (they span the window, and the side columns sit between them). Saved with the arrangement and in workspaces.
- **Handle Dwell (ms)** — how long the pointer has to rest on a docked panel's drag handle before its grip or outline shows (default 300; 0 shows it at once). Passing over the handles on the way to the menus no longer flashes them. The handle drags whether its grip shows yet or not. `PANEL_HANDLE_DWELL` in `DRAW.cfg`.

### When the scale looks wrong

**Changing the UI Scale moves only the menu bar.** The panels have fixed sizes, and a panel set to a number ignores the UI Scale; only **Auto** follows it. In a workspace the panel sizes are kept in the workspace file (its `[PANELS]` section), not in `DRAW.cfg`, so a workspace saved with fixed sizes brings them back each time you switch to it. Fix: Settings → Panels → Panel Scale → **Set All → Auto**, then **OK**. The workspace remembers the change.

**[Linux, KDE Plasma on Wayland] Everything is half size, or Auto picks the wrong scale, once a second screen at a different scale is connected.** This happens with a 4K monitor at 100% plus a laptop panel, a tablet or a streamed screen (Sunshine / Moonlight to an iPad) at 200%. DRAW always runs as an X11 program on Linux, through Xwayland. With **System Settings → Display & Monitor → Legacy applications (X11) → Apply scaling themselves**, KDE doubles the size X11 programs are told the desktop is, to suit the highest scale (here 200%). So the 4K monitor is reported as 7680×4320. DRAW chooses its scale from that size, and KDE then shows the window at half size on the 100% monitor. DRAW's **Auto** scale now copes with this: it reads KDE's scale (`Xft.dpi`), chooses the scale for the size the monitor really shows (3840×2160) and draws everything that many times bigger, as KDE expects of programs that apply scaling themselves, so DRAW is sharp on both screens. A UI Scale you set yourself is used as it is. To have KDE do it instead (or with DRAW 3.0.0 and earlier), choose **Scaled by the system** there: DRAW sees the monitor's real size again and Auto chooses the right scale. Windows moved onto the 200% screen are then enlarged by KDE and look softer there. To check what X11 programs are told: `xrandr --listmonitors` should list the monitor at its real resolution (3840/… x 2160/…), and `xrdb -query | grep Xft.dpi` should say 96. A doubled size or 192 means KDE is doubling it. DRAW's own log (`make run-logged`) shows the size it used in its `SCREEN_detect:` lines.

<div class="page-break"></div>

## Panel Layout & Docking

<!-- films: 11.03 -->
<a href="https://youtu.be/MQ4XKkwvIu0" title="Move and dock the panels"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Move and dock the panels](https://youtu.be/MQ4XKkwvIu0)
<!-- /films -->

> 🎯 **Goal:** Arrange panels for your workflow.

### Dockable panels

| Panel | Toggle |
| --- | --- |
| Toolbox | `Tab` |
| Layer Panel | `Ctrl+L` |
| Edit Bar | `F5` |
| Advanced Bar | `Shift+F5` |
| Character Map | `Ctrl+M` |
| Preview Window | `F4` |
| Drawer | (Organizer / View menu) |
| Color Mixer | View → Panels → Color Mixer |

Each can be docked **left or right** by dragging its handle to that side.

Beyond left and right, panels can be **stacked** in one column, **tabbed**,
**collapsed** to their title, **floated** in their own window and docked back.
Drag a panel by its handle (its title strip, the layers header, or the thin
grip that appears on a panel's top edge), and right-click a handle for Move to
Left/Right Edge, Dock Along the Top / Bottom, Collapse, Float, Reset Arrangement and
**Scale** (Auto or 1×–8×; see Panel Scale above for the panels that have one). The floating windows
(Preview, Color Mixer, the color pickers, Pen Control, Swatches, Browser) dock by
dragging their title bar onto a dock target. Docked, the Animation, Color
Mixer, color picker, 3D Color Space, Pen Control and Swatches panels fill their slot:
their rows and sliders stretch to the column's width, and in a column with
room to spare their big area — the color field, the wheel and its shade rows,
the 3D view, the response graph — grows taller. Floating, they go back to
their own size. See **[Chapter 22 — Moving,
stacking, tabbing and floating panels](22-workspaces-capture.md#moving-stacking-tabbing-and-floating-panels)**.

### UI master toggles

- `F11` — toggle **all** UI (canvas-only mode); a second `F11` puts back exactly what was showing, in a workspace too.
- `Ctrl+F11` — hide or show the menu bar.
- `F10` — toggle the status bar.

DRAW also supports **auto-hide** while drawing: a panel you draw over hides so it doesn't obscure your work, then returns when you let go of the mouse button.

### Workspaces

<!-- films: 11.04 -->
<a href="https://youtu.be/smEzHzlQm_8" title="Workspaces"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Workspaces](https://youtu.be/smEzHzlQm_8)
<!-- /films -->

A **workspace** is a layout preset that DRAW overlays on your own setup. It can set which panels show, the toolbox, the menus, the bars and extra keys. Leaving it puts everything back, and nothing it changes is saved to `DRAW.cfg`. Switch with **View → Workspace**, **`Ctrl+Shift+W`**, or the `[WS: name]` status badge. Inside a workspace, `F11` shows what it hid. See **[Chapter 22 — Workspaces & Screenshot Annotation](22-workspaces-capture.md)**.

### Cursor system

The cursor system uses your OS-native cursor for UI hovers and a custom-painted cursor for tool-specific feedback (crosshair on dot, brush footprint on brush, etc.). This is automatic and themeable.

---

➡️ Next: [Chapter 13 — Audio: Music & Sound Effects](13-audio.md)
