# Ch. 03  🎨 Color & Palette Mastery

<!-- films: playlist 3 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLJ0r4EPxWRj8" title="DRAW in detail 3: Color and effects"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 3: Color and effects](https://www.youtube.com/playlist?list=PLJ0r4EPxWRj8)
<!-- /films -->

> **What you'll learn:** How DRAW thinks about color, the FG/BG/swap dance, the Color Picker and live Color Mixer, the 67 bundled palettes, and the palette-ops mode that lets you remap entire compositions in seconds.

---

## Color Basics — FG, BG & Palette Strip

<!-- films: 07 -->
<a href="https://youtu.be/hgZK9vCkBt0" title="Colors and the palette strip"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Colors and the palette strip](https://youtu.be/hgZK9vCkBt0)
<!-- /films -->

> 🎯 **Goal:** Select, swap, and manage colors.

The palette strip (along the bottom of the screen unless you move it) is the fastest way to choose colors. **Left-click a swatch** to set the foreground (FG) color; **right-click a swatch** to set the background (BG) color. The active FG and BG swatches are echoed in the status bar.

| Action | Key / mouse |
| --- | --- |
| Swap FG and BG | `X` |
| Reset to white FG / black BG | *Default Colors* in the command palette (`?`) |
| Set BG to transparent | `Shift+Delete` |
| Transparency grid's colors back to default | Middle-click the **X** chip in the status bar |
| Scroll the palette strip | Mouse wheel over strip |
| Fast-scroll 32 colors at a time | `Shift` + Mouse wheel |
| Strip size: max rows, max columns, chip height, chip width | Right-click a blank part of the strip (no color) |
| Move the strip to the bottom, top, left or right edge | Right-click a blank part of the strip → **Edge** (or *Settings → Palette → Strip Edge*) |
| Temporary FG eyedropper (drawing tools) | `Alt`+Left-click on canvas |
| Temporary BG eyedropper (drawing tools) | `Alt`+Right-click on canvas |

With the Move tool `Alt`+drag copies, and with a selection tool it takes away from the selection.

**The strip on another edge.** Along the **top** the strip sits under the menu bar, with the palette name at its right end, and the docks and canvas start below it. On the **left** or **right** it is the bottom strip turned sideways: a column the height of the window (under the menu bar, down to the status bar), the palette dropdown at the top and the chips filling columns from the top down. Its size settings turn with it: *max rows* becomes the number of chip columns, and the up / down buttons scroll it. The side docks lay out beside it. Where the strip sits is saved in DRAW.cfg (`PALETTE_STRIP_EDGE`) and kept per workspace.

**Paint opacity** — the keys `1` through `9` set strokes to 10–90% opacity, and `0` returns to fully opaque 100%. DRAW uses **per-stroke compositing**, which means a 50% stroke that overlaps itself does not get *more* opaque the way Photoshop's brush would; the stroke is rendered once at the end as a single 50% pass. This makes for predictable, pixel-art-friendly results.

<div class="page-break"></div>

### The Opacity Slider

<!-- films: 2.05 -->
<a href="https://youtu.be/ADzL9m5pWSU" title="Spray and see-through paint"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Spray and see-through paint](https://youtu.be/ADzL9m5pWSU)
<!-- /films -->
Use the opacity slider in the organizer of the toolbox to set whatever opacity level you wish from 1% to 100%.

<div align="center">
  <img src="images/ch03-opacity-slider.png" alt="Chapter 3 - Opacity Slider" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

| Action | Key / mouse |
| --- | --- |
| Set Opacity from 10% to 100% | `1-9` for 10% to 90%, or `0` for 100% opacity |
| Mouse Wheel Up | Increase opacity by 1% |
| Mouse Wheel Down | Decrease opacity by 1% | 
| `Shift` + Mousewheel | Increase or decrease opacity by 10% |

> Opacity slider will be outlined in a bright color if you set opacity to `<=` the percentage according to `DRAW.cfg` setting: `OPACITY_WARN_THRESHOLD`

<div class="page-break"></div>

## Color Picker, Color Mixer & Custom RGB

<!-- films: 3.01 -->
<a href="https://youtu.be/3I6mwmZoWuI" title="Any color you want"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Any color you want](https://youtu.be/3I6mwmZoWuI)
<!-- /films -->

> 🎯 **Goal:** Use the full RGB color picker and the live Color Mixer.

Click the FG or BG swatch in the status bar to pick a color of the palette (*the palette picker*); right-click or middle-click it to open *the color window* (below). The Picker tool (`I`) on the canvas pairs an eyedropper with a **loupe overlay** that magnifies the area under the cursor and prints the RGB, alpha (**A:** 0–255), position and hex values for the pixel you'd sample. Under the box the hex comes with the pixel's opacity in percent (`#FDFDFD 50%`), so a see-through pixel shows as one: the loupe reads the picture you see, every visible layer merged, and a see-through pixel keeps the colour it was painted in. The Preview window's loupe shows the same.

The **Color Mixer panel** (`View → Panels → Color Mixer`) is *the color window* below as a panel. It stays open while you draw, floating or docked, and what you pick in it is the foreground color at once.

- It has the square and hue bar, WAS and NOW, the sliders, LEVELS, HEX, COPY, PICK, USE THE NEAREST, MY COLORS, LAST USED and FG TO BG. **MORE** folds everything under WAS and NOW away.
- **MY COLORS**: a click takes the color as the foreground, a right-click saves yours there (*MY COLORS*, below).
- **LAST USED** and **FG TO BG**: a click takes the color as the foreground, a right-click as the background.
- Click a box and type: the old text is replaced. `Enter` leaves the box, `Esc` leaves it and brings the color back.

### The color window

Wherever DRAW asks for one color (the FG and BG swatches, a palette color, the grid's color, a theme color ...) this window opens.

- **The square and the hue bar** at the left: drag in them. Under them, **WAS** is the color you came with (click it to go back) and **NOW** is what you have.
- **Sliders:** R, G and B, then H, S and L, or H, S and V: the button above them switches. The wheel moves one step. The boxes take a number or a sum, such as `255/3`.
- **LEVELS:** how many steps red, green and blue each have. 4 gives the 64 colors of the EGA, 6 the web's 216.
- **HEX:** type 3 or 6 signs, or paste with `Ctrl+V`. COPY copies it. **PICK** takes any color you click in DRAW's window.
- **PALETTE:** the colors of your palette. **USE THE NEAREST** goes to the closest one. **MY COLORS**, **LAST USED** and **FG TO BG** are below it.
- **MY COLORS:** 16 places for colors you want to keep, grays until you use them. Press **SAVE** and click a place, or right-click the place: the color you have now goes there and stays, with every theme and after you quit DRAW. A click takes it back out. **LAST USED** is remembered after you quit, too.

Right-click the window anywhere else for its **Scale** (Auto or 1× to 8×, shared with the Color Mixer).

A double-click on any of the small colors takes it and closes the window. `Enter` is USE IT (in a box it first takes what you typed), `Esc` leaves the color as it was.

### 3D Color Space — OKLab, CIELAB, XYZ & RGB

<!-- films: 3.05 -->
<a href="https://youtu.be/b26nJ0oWSQs" title="Colors in 3D"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Colors in 3D](https://youtu.be/b26nJ0oWSQs)
<!-- /films -->

`View → Panels → 3D Color Space` opens a floating panel that shows every color your screen can display (the sRGB gamut) as a 3D solid. Different color spaces arrange those same colors differently:

- **OKLAB** (default): a perceptual space (Björn Ottosson, 2020). Equal distances look like equal differences to your eye. It looks like a tilted droplet with black at the bottom and white at the top.
- **LAB**: CIELAB (1976), the classic perceptual space.
- **XYZ**: the CIE 1931 space that all the others are defined from.
- **RGB**: the familiar RGB cube, standing on its black-white diagonal.

How to use it:

- **Left-click or left-drag on the solid** to pick the color under the cursor. It becomes your FG color, and what you see is exactly what you get.
- **Right-drag or middle-drag**, or left-drag on empty space, to spin the view. The **wheel** zooms.
- **SOLID / CLOUD** switches between the gamut's surface and a grid of color dots through the whole volume.
- **SLICE** cuts the solid at a lightness you set with the slider. The cut face shows every color at that lightness, so interior colors become pickable.
- The readout below the view shows the hovered (or current) color in hex/RGB, OKLab, OKLCh, CIELAB and XYZ.

The panel auto-hides while you draw over it and is included in `F11` (hide/show all UI). The space, view, slice, rotation and zoom are remembered in `DRAW.cfg`.

### Perceptual Gradients & OKLCh Ramps

<!-- films: 3.02 -->
<a href="https://youtu.be/8_3jC_Nfvtc" title="Ramps and color schemes"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Ramps and color schemes](https://youtu.be/8_3jC_Nfvtc)
<!-- /films -->

Gradient fills blend in **OKLab** by default (`Settings → Panels → Color Blending + Ramps → Gradient Blend`). Plain RGB blends sag in the middle: red→green passes through a muddy olive. OKLab passes through a clean yellow-orange instead. Choose *sRGB (classic)* for the old behavior, *Linear light* for physically mixed light, or *Pigment (paint)* to blend like mixed paint (see below).

`Palette → Generate OKLCh Ramp from FG` turns the FG color into a new palette: an evenly spaced dark-to-light ramp of the same hue. It's saved under your *Created* palettes as `Ramp RRGGBB` and selected straight away. The same Settings section controls the number of colors, the darkest and lightest lightness, a hue shift at the ends (warmer lights and cooler darks), and how much color the ends keep.

### Golden Ratio Colors

`Palette → Generate Golden Ratio Colors from FG` builds a four-color scheme from the FG, every step a golden ratio number (hue, saturation and brightness as a color picker shows them):

| Color | How |
|---|---|
| **Main** | the FG |
| **Accent** | the hue turned back 137.5° (the golden angle, 360 − 360 ÷ 1.618), same saturation and brightness |
| **Complementary** | a soft tint of the main color: saturation × 0.382, brightness 38.2% of the way to full |
| **Contrast** | a deep shade of the main color: brightness × 0.382 |

For example, teal `#00B2A9` gives `#B27500`, `#80CFCB` and `#004441`. It's saved under your *Created* palettes as `Golden RRGGBB` and selected straight away.

### Pigment Mixing — Mix Brush & Mix Palettes

<!-- films: 3.06 -->
<a href="https://youtu.be/NOkEhZWsrRs" title="Mix paint like paint"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Mix paint like paint](https://youtu.be/NOkEhZWsrRs)
<!-- /films -->

Light mixes additively, so on a screen blue + yellow makes gray. Paint mixes *subtractively*: each pigment absorbs part of the spectrum, so blue + yellow paint makes green. DRAW models paint with **Kubelka–Munk** pigment mixing, using a port of [Spectral.js](https://github.com/rvanwijnen/spectral.js).

- **`Brush → Mix Colors (Pigment)`** turns on the mix brush. The brush picks up the colors it crosses and smears them along, mixing them with your paint like wet paint (a smudge model after MyPaint's).
  - Blue dragged through yellow paints green, and through red a deep brown.
  - The brush stays wet: carry it off the paint and it keeps laying down the mixed color for a while.
  - **Smudge** (default 50%) is how much of each dab is the picked-up color. 0% means plain paint; 100% is a pure smudge tool that only pushes existing paint around.
  - **Smudge Length** (default 50%) is how long the brush holds a color. Low values follow the canvas closely; high values drag colors far; 100% keeps the first color picked up.
  - **Smudge Radius** (default 100%) is how big an area under the brush is sampled.
  - The brush samples the layer as it was when you started the stroke.
  - All three are in `Settings → Panels → Color Blending + Ramps`.
  - The eraser and custom brushes don't mix.
  - Pixel-perfect mode and undo work as usual.
- **`Palette → Generate Pigment Mix FG > BG`** makes a palette that mixes the FG color into the BG color like paint. It's saved under *Created* palettes as `Mix RRGGBB-RRGGBB`. The number of colors comes from the *Ramp Colors* setting. The BG can't be transparent.
- The *Pigment (paint)* gradient blend (above) applies the same mixing to gradient fills.

> DRAW's various color widgets and doo-dads
> ![Color Widgets](images/ch03-color-widgets.png)
> 1. Color Mixer — `View → Panels → Color Mixer`
> 2. Mini Palette — Always visible as part of Tool Box
> 3. Color Strip — Can be hidden, shows (4) Palette
> 4. Palette Picker — Choose a palette for editing
> 5. Active Foreground (FG) and Background (BG) colors

<div class="page-break"></div>

## Palette Management — 67 Built-in Palettes

<!-- films: 18 -->
<a href="https://youtu.be/R8NolR0gNJ0" title="Choose a palette"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Choose a palette](https://youtu.be/R8NolR0gNJ0)
<!-- /films -->

> 🎯 **Goal:** Switch, browse, and manage palettes.

DRAW ships with **67 palettes** in [GIMP's `.gpl` format](https://docs.gimp.org/en/gimp-concepts-palettes.html). They live under `ASSETS/PALETTES/` and include classics — **NES**, **PICO-8**, **Commodore 64**, **Game Boy**, **Endesga 32/64**, **DawnBringer 16/32**, **PICO-8 Secret**, **Shovel Knight NES**, **CGA**, **EGA**, **VGA**, **Amiga**, **MSX** — plus many more.

**$COLOR:32** is for QB64-PE programmers: 256 of the color names QB64-PE knows, sorted by family (grays, browns, reds, oranges and yellows, greens, blues, purples) and dark to light in each. Every color in the file carries its name exactly as QB64-PE spells it, so with `$COLOR:32` at the top of your program you can write `LINE (0, 0)-(99, 99), CornflowerBlue, BF`. QB64-PE has 14 more names than a palette has places. They are nearly the same as a color that is there, and are listed with their values at the top of `ASSETS/PALETTES/$COLOR-32 (256).GPL`.

**VGA REAL (256)** holds the 256 colors a VGA card starts SCREEN 13 with, in order; the older **VGA (256)** rounds some of them another way. **APPLE2GS (16)** is the Apple IIGS's standard 320-mode set.

Click the palette name above the strip to open the dropdown. The round mark shows the palette in use. `↑` `↓` move through the list, **a letter** goes to the next palette that starts with it, `Enter` loads the lit one and `Esc` closes the list.

Palette workflows DRAW supports natively:

- **Download from Lospec** — DRAW can fetch palettes from [Lospec's online database](https://lospec.com/palette-list) directly (**PALETTE → Load from Lospec...**). Type a name and press `Enter`. Click a palette to see its colors and who made it, or tick several. **DOWNLOAD** takes the ticked ones, or else the one you clicked. With **USE IT RIGHT AWAY** ticked it becomes the palette at once.
- **Create palette from existing image** (PALETTE menu, *Create Palette from Image...* in the command palette) — the colors you see in the picture, as a new palette. The window shows the palette it will make. **MAX COLORS** is how many you get at most: the ones that stand for the whole picture best, so a small bright area gets its color too. **DOWNSAMPLE IMAGE** makes the picture 2, 4 or 8 times smaller first, and **SAMPLE RECT** then cuts it into squares of 1 to 16 pixels and takes one color, the average, from each: noise and stray pixels go. Both are set for you by the size of the picture, and stay off for pixel art with few colors, whose own colors are taken as they are.
- **Import / Export `.gpl`** — interchange with GIMP, Aseprite, Krita.
- **Remap existing artwork** (*Remap to Palette...*) — recolor a finished piece into another palette. It remaps every visible layer, and one undo takes it back.

**Matching colors by hand in REMAP TO PALETTE.** Each color goes to the palette color that looks nearest to the eye. When you want something else, say so:

1. **TO** picks the palette. It starts with the one you have; pick another one and the palette strip changes to it at OK.
2. **PICTURE / GOES TO** lists the picture's colors, the most used first. Point at a row and the preview lights up the pixels of that color. A picture with a great many colors lists the 64 most used; the rest go to the nearest color.
3. Drag a color from **PALETTE** onto a row, or click a row and then a color. Drag one row onto another to swap where they go. A row you set has a yellow dot; right-click it to go back to the nearest color.
4. You can also click a color in the preview to find its row.
5. **UNDO** (or `Ctrl+Z`) takes back the last match, **ALL TO NEAREST** all of them.

**POSTERIZE FIRST** cuts the picture down to a few steps of red, green and blue before it goes to the palette. It has the controls of the *Posterize* effect: **LEVELS**, and a **LEVEL DITHER** with its **LEVEL STRENGTH**, which mixes the steps. Colors you matched by hand keep their match.

With a **DITHER** (and its **STRENGTH**), the colors you matched stay solid and the others dither. A **PRESET** keeps your matches along with the palette, and `Ctrl+F` does the last remap again.

### The palette picker

Click the foreground or background color in the status bar, or run *Palette Picker: Foreground...* or *Background...* from the command palette. The whole palette opens as a grid, with the color you have now in a frame.

<div align="center">
  <img src="images/ch03-palette-picker.png" alt="Chapter 3 - Palette Picker" style="max-width: 4.5in; width: 60%; height: auto;" />
</div>

- **Click a color** to take it. The line under the grid says its number, name, hex value and RGB.
- **Just type** to find one: part of a name (`blue`) or of a hex value (`6495`). What does not match shrinks to a dot.
- **Arrows**, `Home` and `End` move the frame, `Enter` takes the color in it, `Esc` leaves things as they are.
- **TRANSPARENT** is no color, for erasing. **ANY COLOR...** opens the color window for one that is not in the palette.

How big the colors are and how many stand in a row is set in Settings > PALETTE.

<div class="page-break"></div>

## Swatches Panel — Your Swatch Sets, Laid Out Your Way

<!-- films: 3.04 -->
<a href="https://youtu.be/Yl3Hgt7M_7o" title="Swatches"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Swatches](https://youtu.be/Yl3Hgt7M_7o)
<!-- /films -->

> 🎯 **Goal:** Keep your own swatch sets — ramps, gaps and all — one click away, beside the palette strip.

**View → Panels → Swatches** opens a panel with a grid of color swatches. It does not replace the palette strip: the strip stays the document's palette, and the Swatches panel shows any swatch set you like next to it.

- **Left-click** a swatch → it becomes the **FG** color. **Right-click** → **BG**.
- The FG swatch gets a double frame and the BG swatch a single one, so you can see where you are in the set.
- Hover a swatch to see its hex value and name on the panel's bottom line.
- **Wheel** scrolls the grid; drag the thin scroll bar on the right for big sets.

**Choosing a set.** Click the set's name at the top of the panel. The list shows:

- **Document Palette** — the palette the strip shows, 16 to a row.
- **My Swatches** — sets you loaded (see below).
- **Swatches** — the sets that ship with DRAW.
- **Palettes** — the 67 built-in palettes, and your own saved ones under **My Palettes**.

**Loading your own swatches.** Gear → **Load Swatches…** (or ☰ → **Load…**) opens Photoshop **`.aco`** swatch files, Adobe **`.ase`** swatch exchange files (Illustrator, InDesign, Photoshop), GIMP / Aseprite / Inkscape / Krita **`.gpl`** palettes, Photoshop **`.act`** color tables, JASC / RIFF **`.pal`**, Lospec **`.hex`**, Paint.NET **`.txt`** and **`.png`** images. DRAW never changes your original: it saves a `.gpl` copy in **My Swatches** (Gear → **Open My Swatches Folder** shows where) and uses that.

- An **`.ase`** file's groups each start a new row, and the first swatch of a group carries the group's name. CMYK, Lab and gray swatches come in as their RGB colors.
- A **`.png`** gives one swatch per distinct color, in reading order (left to right, top to bottom); transparent pixels are skipped. The number of colors on its first row sets the columns, so a palette strip or a grid of color cells comes back laid out the same way. An image with more than 1024 colors is refused.

**Saving a set in another format.** ☰ → **Save As…** writes the set as `.gpl` (the default, and the only one that keeps empty cells, row breaks and locks), `.aco`, `.ase`, `.act`, `.pal`, `.hex`, `.txt`, or a **`.png`** of the grid as you see it (one cell per swatch, row breaks start a new row, empty cells are transparent). Type a name without an extension and you get a `.gpl`. The panel keeps showing the set you were on.

**Laid out the way you made it.** A `.gpl` remembers its column count. A Photoshop `.aco` does not, so DRAW works it out from the ramps. Many Photoshop swatch sets pad their rows with black to line the ramps up; with **Black filler = empty cells** on (the default), that padding becomes empty cells and only the first black stays as a color.

**The gear** (the cog at the top right) changes the layout:

| Option | What it does |
| --- | --- |
| **View** | **GRID** = swatches side by side · **LIST** = one row per swatch: the color, its hex and its name. A row break shows as a divider. Everything else works the same; in a list a drag drops above or below a row |
| **Columns** | **SET** = the set's own column count · **FIT** = as many as fit · or a fixed 8 / 12 / 16 / 24 / 32 |
| **Cell** | swatch size, 6 – 24 px |
| **Gap** | space between swatches, 0 – 3 px |
| **Stretch to width** | swatches grow (or shrink) to fill the panel's width |
| **Square cells** | keep swatches square when stretching |
| **Cell borders** | a thin border around every swatch |
| **Recent colors row** | a row above the swatches with the FG colors you used last, newest at the left (each once). **Click** one = FG, **right-click** = BG. DRAW remembers them between sessions |

### Swatches and the palette strip

The **palette strip** is the document's own palette; a swatch set is a separate collection you keep across documents. To move colors between them:

- **Drag** selected swatches **onto the strip**: they are inserted after the chip under the pointer (drop past the last chip to add them at the end). The panel's bottom line reads **ADD n TO THE STRIP** while you are over it. The swatches stay in the set.
- ☰ → **Selected to Strip: Replace / Add** does the same from the menu.
- ☰ → **New Set from Strip** goes the other way.

Each change to the strip is one undo step: **`Ctrl+Z`** with the pointer over the canvas takes it back.

### Selecting swatches

The edits below act on the **selected** swatches. A selected swatch gets a thin frame inside it, in a color that stands out against it.

| Do this | To |
| --- | --- |
| **Click** a swatch | select it alone (it also becomes the FG) |
| **`Shift`+click** | select the range from the last clicked swatch (row breaks are skipped) |
| **`Ctrl`+click** | add it to the selection, or take it out |
| **Drag a box** from an empty place in the grid | select every swatch it touches; drag below or above the grid and it scrolls |
| **`Ctrl`+drag** (or `Shift`) a box | add to the selection |
| **Click an empty place** | select nothing |
| **`Ctrl+A`** with the pointer on the panel | select every swatch (over the canvas, `Ctrl+A` still selects the canvas) |
| **`Esc`** with the pointer on the panel | select nothing |

Right-click still sets the BG and leaves the selection alone. Switching to another set clears the selection. With more than one swatch selected, the panel's bottom line counts them.

### Editing swatches — your copy, saved as you go

DRAW never changes a swatch set it did not make. The first time you edit a shipped set, one of the palettes, the Document Palette set or a file you pointed DRAW at, it saves a copy of it in **My Swatches** under the set's name (`Name (1)` if that name is taken) and edits the copy from then on. The status bar says so. After that, every edit is saved straight away, so there is no Save step.

**The edit menu.** Click the **☰** button (left of the gear), or **`Shift`+right-click** in the grid to open it at the pointer. Shift+right-clicking a swatch that isn't selected selects it alone first; on a selected swatch, or an empty place, the selection stays. The menu's top line counts the selected swatches.

| Menu item | Key (pointer on the panel) | What it does |
| --- | --- | --- |
| **Add FG Color** | **`Ins`** | adds the FG color after the last selected swatch (nothing selected: at the end) and selects it |
| **Delete** | **`Del`** | deletes the selected swatches; locked swatches stay |
| **Lock / Unlock** | **`L`** | locks the selected swatches (a small corner mark); if they are all locked already, unlocks them |
| **Duplicate** | | copies the selected swatches right after the last one; the copies become the selection |
| **Edit Color…** | double-click the swatch | opens the color dialog for it |
| **Rename…** | | names the swatch (the name shows when you hover it, and is saved in the `.gpl`) |
| **Insert Empty Cell** | | an empty cell before the first selected swatch (nothing selected: at the end) |
| **Insert Row Break** | | the swatches from the first selected one start a new row |
| **Remove Duplicates** | | keeps the first of each color; a locked swatch is never removed |
| **Ramp First > Last** | | the colors between the first and last selected swatch blend from one to the other (in the *Gradient Blend* space, like the palette strip's Shift+click ramp); empty cells are skipped, locked swatches keep their color |
| **Insert Ramp FG > BG** | | inserts **Steps** swatches from the FG to the BG after the selection (nothing selected: at the end) |
| **Insert OKLCh Ramp from FG** | | inserts an even dark-to-light ramp of the FG, using the *Generate OKLCh Ramp* settings (Settings → Panels → Color Blending + Ramps) |
| **Steps** chips | | how many swatches an inserted ramp has (the same setting as Palette → Generate OKLCh Ramp) |
| **Sort** chips: Hue · Light · Sat · Luma · Rev | | sort the selection (two or more selected), else the whole set, by hue, OKLab lightness, chroma or luminance — or reverse it. Only colors move: empty cells, row breaks and locked swatches stay put |
| **Selected to Strip: Replace** | | the selected swatches become the palette strip, in order (nothing selected: **All to Strip** — the whole set). The FG and BG keep their colors |
| **Selected to Strip: Add** | | adds them to the end of the strip; colors the strip already has are skipped, and it holds 256 at most |
| **Load…** / **Save As…** | | open a swatch file as a new set · save this set in another format (see above) |
| **New Set from Strip** | | a new set in My Swatches with the strip's colors |
| **New Set from Image** / **from Selection** | | a new set with every color the image uses (all visible layers, as you see them), in reading order — only the selection's colors when there is a selection. More than 1024 colors is refused: select a smaller area |
| **Lospec…** | | opens the Lospec browser (Palette → Load from Lospec); each palette you download also becomes a set |
| **Find FG Color** | **`F`** | selects the swatch that is the FG color and scrolls to it — or, when the set doesn't have it, the nearest one (by how close they look, OKLab). The FG stays as it is |
| **Select All / Select None** | **`Ctrl+A`** / **`Ctrl+D`** or **`Esc`** | |
| **Undo / Redo** | **`Ctrl+Z`** / **`Ctrl+Y`** | the last swatch edit |

**Changing a swatch's color.** Double-click a swatch for the color dialog. Or keep one swatch selected and use the **Color Mixer**, **Advanced Color Picker** or **3D Color Space**: the swatch follows them live, and each drag is one undo step. The panel's bottom line reads `COLOR PANELS EDIT #RRGGBB` while that is on. Only those panels change it — picking a color from the palette strip, the canvas or another swatch just sets the FG. Turn it off with gear → **Color panels edit the selected**.

**Drag to rearrange.** Drag a selected swatch and every selected swatch goes with it; scattered ones land side by side. A bright bar shows where they will land: the left half of a swatch drops them before it, the right half after it, and past the end of a row drops them at the end of that row. Hold **`Ctrl`** when you let go to **copy** them instead (the copies become the selection). Drag below or above the grid and it scrolls. Let go off the panel, or right where they already are, and nothing changes. A plain click on a selected swatch still selects it alone — it just happens when you let go, so a drag can start first.

A locked swatch stays where it is: it survives Delete and Remove Duplicates, and a drag moves the swatches around it (a locked one in the selection stays put). Each set keeps its own undo steps while DRAW is running. With the pointer anywhere else these keys keep their usual jobs — `L` is still the Line tool, `F` the Fill tool, `Del`, `Ins`, `Ctrl+Z`, `Ctrl+Y`, `Ctrl+A` and `Ctrl+D` still work on the canvas.

**Docking.** Like the Preview and the color pickers, the Swatches panel floats in its own window (drag the corner grip to resize it) or docks: drag its title bar onto a dock target. Docked, it takes the slot's size and scrolls. Right-click its title bar → **Scale** to give it its own size.

<div class="page-break"></div>

## Palette Ops — Edit Colors Directly

<!-- films: 3.03 -->
<a href="https://youtu.be/C9_hq40Ahnw" title="Palette Ops"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Palette Ops](https://youtu.be/C9_hq40Ahnw)
<!-- /films -->

> 🎯 **Goal:** Modify palette colors and remap on canvas.

**Palette Ops mode** is one of DRAW's signature features. Toggle it from the Organizer panel. Once it's on, the palette strip becomes editable, and the canvas follows every change you make to the palette.

A swatch works like an entry in an indexed palette: its pixels belong to it. Change the swatch and every pixel of that color on the canvas changes with it.

| Gesture on the palette strip | Effect |
| --- | --- |
| Left-click a swatch | **Select** it (yellow frame). It becomes the foreground color. While it's selected, **any** color change edits the swatch and its pixels live: the Color Mixer, Advanced Color Picker, 3D Color Space, picker tool or hex input. One `Ctrl`+`Z` undoes the whole edit. Half a second after the click, the matching pixels are also wand-selected. |
| Left-click the selected swatch | Deselect it. |
| Left-click an empty part of the strip | Deselect the swatch and clear every marker. |
| `Shift`+Left-click another swatch | **Ramp**: the swatches between the selected one and this one become a smooth blend between the two colors, and their pixels follow. The blend uses the *Gradient Blend* setting. |
| Double-click a swatch | Open the color picker for that swatch. |
| Drag a swatch | Move it to a new position. Dragging a **marked** swatch moves *all* marked swatches together. |
| Right-click, or right-drag across swatches | Mark or unmark them. A drag gives every swatch it passes the same state as the first one. |
| Middle-click a swatch | Delete it and remap its pixels to the nearest remaining color. On a **marked** swatch, this deletes every marked swatch. |
| Middle-drag across swatches | Delete the whole range. It's outlined in red until you release. |
| `Shift`+Middle-click a swatch | Insert the **current foreground color** after it, so you can build a palette straight from the color panels. |

> 💡 **Help card.** In Palette Ops, hover the palette strip for a moment and a **help card** pops up just above the strip, with every gesture in this table drawn as a mouse diagram plus its modifier keys. While color cycling is on, it shows the cycling gestures instead, along with the hovered swatch's range. You can turn the card off or move it to another edge of the canvas area (bottom, top, left or right) in **Settings → General → Help Card**.

Undo and redo, and opening the color panels or the Preview, keep Palette Ops on. Other commands, switching tools, `Esc`, and right-clicking the Organizer button turn it off.

When you enter Palette Ops, the visible layers first take the nearest colors of the current palette (one undo step). With your first color change, DRAW automatically creates a **`[DOCUMENT]` palette** that holds the changed colors. This means experimentation is safe — you can hop back to the original palette at any time without losing your remapping.

> 🎨 **Try it — colorway exploration**
> 1. Open a finished sprite.
> 2. Toggle Palette Ops.
> 3. Click a swatch, then drag in the Color Mixer to shift its hue. The sprite updates as you drag.
> 4. Compare colorways. When one feels right, exit Palette Ops to bake it in.

<div class="page-break"></div>

## Color Cycling — Animate the Palette

<!-- films: 3.07 -->
<a href="https://youtu.be/mMNvDTLaIT0" title="Color cycling"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Color cycling](https://youtu.be/mMNvDTLaIT0)
<!-- /films -->

> 🎯 **Goal:** Make art move by rotating palette colors, the way DeluxePaint and GrafX2 do, without redrawing a pixel.

Color cycling turns a run of palette swatches into a loop. While it runs, the colors in that run rotate one step at a time, so every pixel painted with them appears to move. Waterfalls flow, fire rises, chase lights run, and a spiral turns. The pixels never change, only the colors they show. That is why one still picture can carry a whole animation.

<div align="center">
  <img src="images/ch03-color-cycling.png" alt="Chapter 3 - Color cycling: range bands on the palette strip and the CYC status readout" style="max-width: 6.0in; width: 90%; height: auto;" />
</div>

### Turn it on and off

Press **`Shift`+`Tab`**, or choose **Palette → Cycle Colors**. The status bar shows **`[CYC]`** while cycling runs. The canvas, the Preview window and the palette strip animate together. Press `Shift`+`Tab` again to see the true colors.

Cycling is a **view**: it never changes your layers. Saving, exporting a PNG and flattening all use the real colors. The cycle ranges themselves are saved in the `.draw` file.

### Make a cycle range

A **range** is a run of neighboring swatches, such as chips 16–31. You can have up to 16 ranges, and they can't overlap. A new range replaces any range it overlaps. There are two ways to make one, both in **Palette Ops** mode:

1. **Mark and convert.** Right-click or right-drag the swatches to mark them, then choose **Palette → Color Cycling → Range From Marked Chips**. The range runs from the first marked swatch to the last.
2. **`Ctrl`+drag.** Hold `Ctrl` and left-drag across the swatches. A white band previews the span, and the range is created when you release.

Each range shows as a **band along the bottom of its swatches**:

| Band | Meaning |
| --- | --- |
| Solid | **Forward**: colors move toward higher swatch numbers. |
| Dash-dot | **Reverse**: colors move toward lower swatch numbers. |
| Dashed | **Ping-pong**: colors move forward to the end of the range, then back. |
| Dimmed | The range is **paused** and holds its current step. |
| Red checker | This swatch's color also appears **on an earlier swatch**, so its pixels belong to that swatch and can't cycle (see below). |

Hover any swatch in a range and the status bar reads it out, for example `CYC 2: 32-47 REV 8.0/s`. In Palette Ops with cycling on, the help card above the strip shows the same readout, the gestures below, and this band legend.

### Ranges in Palette Ops (`Ctrl` gestures)

| Gesture on a swatch inside a range | Effect |
| --- | --- |
| `Ctrl`+Left-drag across swatches | Create a new range over the span. |
| `Ctrl`+Left-click | Change direction: Forward → Reverse → Ping-pong. |
| `Ctrl`+Right-click | Pause or resume the range. |
| `Ctrl`+Middle-click | Delete the range. |
| `Ctrl`+Wheel | Change speed through a table from 0.5 to 60 steps/s. Wheel up is faster. |
| `Ctrl`+`Shift`+Wheel | Fine speed control, 5% per notch. |

The same commands are in **Palette → Color Cycling**: *Delete Range*, *Clear All Ranges*, *Change Direction*, *Pause / Resume Range*, *Faster*, *Slower*, *Restart All* and *Check Duplicate Colors*. A menu command acts on the range under the hovered swatch, then the selected swatch, then the foreground color. Every range edit can be undone with `Ctrl`+`Z`. A burst of wheel steps counts as a single undo step.

### What cycles, and what doesn't

- **A pixel cycles when its color exactly matches a swatch inside a range.** This is the Palette Ops rule: a swatch *is* its pixels.
- **Duplicate colors.** When two swatches share a color, the **first** one owns the pixels. A duplicate inside a range gets the red checker band and its pixels don't move. Use **Check Duplicate Colors** to list them, then give each one a slightly different color in Palette Ops.
- **Opacity and blend modes.** A pixel drawn at partial opacity, or changed by a blend mode, no longer matches a palette color exactly, so it doesn't cycle. Paint cycling areas at 100% opacity on Normal layers.
- **Editing the palette.** Ranges follow Palette Ops edits. Deleting a swatch shrinks the range around it, inserting a swatch inside a range grows it, and moving swatches drags the range along when its colors stay together.

> 🎨 **Try it: a waterfall in a minute**
> 1. Pick eight blues that run light → dark → light, and put them next to each other in the palette.
> 2. Paint a waterfall with vertical streaks that step through those blues from top to bottom.
> 3. Turn on Palette Ops, `Ctrl`+drag across the eight blues, and press `Shift`+`Tab`. The water falls.
> 4. `Ctrl`+Wheel over the range to set the speed. Hold `Shift` as well for fine control.
>
> Or open one of the finished scenes in **`SAMPLES/COLOR CYCLING/`**: waterfall, fire, tunnel, marquee, ocean-sunset, pinwheel, candles, hanukkah, halloween, skull, snake, christmas, new-year, valentine and st-patricks.

To share cycling art as a runnable QB64 program, a GrafX2 GIF, an animated GIF or a DeluxePaint LBM, see [Chapter 10 — Color Cycling Formats](10-file-io.md#color-cycling-formats--share-the-motion).

---

➡️ Next: [Chapter 4 — Layer System Deep Dive](04-layers.md)
