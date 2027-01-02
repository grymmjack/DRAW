# Ch. 11  🖥️ Canvas & View Controls

<!-- films: playlist 1 11 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLBYvy-MhhJy0" title="DRAW Basics"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW Basics](https://www.youtube.com/playlist?list=PLBYvy-MhhJy0) · <a href="https://www.youtube.com/playlist?list=PLHDy5DMRFJAI" title="DRAW in detail 11: Make DRAW yours"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 11: Make DRAW yours](https://www.youtube.com/playlist?list=PLHDy5DMRFJAI)
<!-- /films -->

> **What you'll learn:** How to navigate any canvas — zoom, pan, the floating Preview Window, pattern-tile preview, reference images, fill / clear shortcuts, and canvas resize / crop.

---

## Zoom, Pan & Navigation

<!-- films: 08 -->
<a href="https://youtu.be/DfyTClul0bY" title="Zoom and move around"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Zoom and move around](https://youtu.be/DfyTClul0bY)
<!-- /films -->

> 🎯 **Goal:** Navigate canvases of any size efficiently.

### Zoom

| Action | Shortcut |
| --- | --- |
| Zoom in/out at the pointer | Mouse wheel (`Ctrl`+wheel is the brush size) |
| Zoom in / out 1 step | `Ctrl+=` / `Ctrl+-` |
| Reset to 100% | `Ctrl+0` |
| ACTUAL PIXELS (1:1 with the screen) | `Ctrl+Alt+0` |
| Zoom to canonical level | Hold `Z` and press `1-8` for 100%-800%, `9` for 1600%, and `0` for 3200% |
| Zoom tool | `Z` (![zoom](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/zoom.png)) |
| Zoom to dragged region | `Z` then drag |
| Zoom out (Zoom tool) | Right-click (`Alt`+Click too, where your window manager lets it through) |

Above 100%, zoom goes in whole hundreds up to 3200%. Below it, the wheel stops at 75%, 50% and 25%, then at smaller levels down to 1% for big canvases.

**ACTUAL PIXELS** and DISPLAY SCALE: with the interface at 2x, 100% shows each picture pixel as 2 x 2 screen pixels; at 3x as 3 x 3. **View → ACTUAL PIXELS** goes to the zoom where one is one (50% at 2x, 33% at 3x); the status bar then says **1:1**. Zoomed out, the picture is always drawn at your screen's own resolution. With **ANTI-ALIASING** on it is averaged, which is smooth; with it off, single pixels are picked.

### True pixel shape

<!-- films: 10.06 -->
<a href="https://youtu.be/RluSrwDDbeU" title="True pixels and an old screen"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[True pixels and an old screen](https://youtu.be/RluSrwDDbeU)
<!-- /films -->

**View → BLINKING** shows blinking text blinking, and a teletext page's flashing letters too. Off, they stand still; the files keep them either way ([Ch. 7](07-text.md)).

On many old machines a pixel is not square. **View → TRUE PIXEL SHAPE** shows your document the way that machine's screen does: a C=128 80-column picture twice as tall, an NES picture a little wider.

- When a document's pixels are not square, the status bar has a box with their shape, for example **PX 15:32** (15 wide, 32 tall). Click it to switch the view. It is filled while the view is on.
- Only what you see changes. The picture has the same pixels, you still paint one at a time, and saving and exporting are the same. (To export a stretched PNG: **MAKE ITS PIXELS SQUARE**, Ch. 27.)
- The Preview window, the full-screen preview and the lightbox show the same shape.
- While it is on, `Shift` makes circles and squares that are round and square **on the screen**. In pixels they are wider or taller.
- A **SYSTEMS** tile of NEW IMAGE turns it on for the picture it makes (**SHOW**, beside **PX SHAPE**). With the next picture your own setting is back.
- A **file of an old machine** opens in its shape by itself, whatever the switch says: `.ig`, `.rip`, `.vt52`, ATASCII, PETSCII (`.seq`, `.petmate`), teletext, and the picture formats of Ch. 27. There the **PX** box switches that document only.
- A `.draw` opens as you saved it, in its shape or square.
- For every other document DRAW remembers the switch. A document with square pixels looks the same with it on or off, and its menu row is grey.

The shape comes with the machine you pick in NEW IMAGE (**PX SHAPE**, Ch. 10) or with the machine file you open, and the `.draw` keeps it.

### Pan

You can pan **with any tool active**, no need to switch:

- Middle-mouse-drag.
- `Spacebar`+drag.
- **Double-middle-click** — instantly resets pan and zoom to fit the canvas.

Scrollbars appear automatically for canvases larger than the viewport. The canvas border (`#`) outlines the edge of the canvas at any zoom.

### On a Mac's trackpad

Two fingers move the canvas, and a **pinch** zooms at the pointer. When you let go, the zoom settles on the nearest whole step, so that pixels stay even. After a flick the canvas glides on a little. A Magic Mouse does the same when you stroke it. Over a panel, a menu or in a window two fingers scroll. With `Ctrl`, `Shift` or `Alt` held they do what the mouse wheel does with that key. A mouse wheel is not changed.

To have two fingers turn the wheel everywhere, as in DRAW 3.0, switch **SETTINGS > GENERAL > TRACKPAD: TWO FINGERS MOVE THE CANVAS** off. The glide has a switch of its own, just below it.

A **double-tap with two fingers** (one finger on a Magic Mouse) fits the whole picture. Double-tap again and you are back at the zoom and place you had. If the picture fits already, it gets twice as large at the pointer. This is macOS's Smart Zoom: it must be on in System Settings > Trackpad > Scroll & Zoom.

A Force Touch trackpad **ticks** under your finger when something you drag snaps to the grid, a guide or another object, and when a pinch comes to 100%. **TRACKPAD: A TICK WHEN SOMETHING SNAPS** switches it off.

<div class="page-break"></div>

## Preview Window, Tile Mode & View Options

<!-- films: 11.07 -->
<a href="https://youtu.be/6aaLep_kYAg" title="Preview and full screen"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Preview and full screen](https://youtu.be/6aaLep_kYAg)
<!-- /films -->

> 🎯 **Goal:** Use preview and tiling for workflow efficiency.

### Preview Window

`F4` toggles the **Preview Window**, a floating, resizable, repositionable secondary view. It runs in one of three modes:

1. **Follow** — a magnifier that tracks the cursor.
2. **Floating Image** — a static reference display (e.g., the source you're tracing).
3. **Bin Quick Look** — hover any drawer slot to see its content big in the preview. A small brush grows by whole steps (a 7×5 brush shows at 7×5 × 4, say), so pixel art stays crisp; a big one shrinks to fit. Patterns tile the pane. Works on bins you scrolled to as well. Turn it off in **Settings → Panels → Preview → Bin Quick Look**.

Independent zoom and pan inside the preview, plus **`Alt`+Click to color-pick** without switching tools. The preview also remembers up to 10 recent images for quick swaps.

<div align="center">
  <img src="images/ch01-preview-window.png" alt="Preview Window" style="max-width: 5.0in; width: 80%; height: auto;" />
</div>

<div class="page-break"></div>

### Picture full screen

**View > Picture Full Screen** shows your picture alone over the whole window, as large as it fits: for a look at the
finished thing, or to show it to others. On a picture that is nothing for the modem preview (below) `Num .` does the
same. In a document with animation frames the frames play, and `←` `→` step from one to the next: a row of frames is
a slide show.

| | |
|---|---|
| `H` | Hide the bar at the bottom too: nothing but the picture, and no mouse pointer. `H` shows it again |
| `Wheel`, middle drag | Zoom, pan; middle double-click: 100% |
| `Space` | Play / pause the frames |
| `Esc` or `Num .` | Close |

A walkthrough that is being recorded shows a picture without its bar as it is: no pointer and no key boxes over it.

### Modem preview

<!-- films: 6.14 -->
<a href="https://youtu.be/0RdO1-_wXGg" title="Over the modem"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Over the modem](https://youtu.be/0RdO1-_wXGg)
<!-- /films -->

**View > Modem Preview** (`Num .`, the numeric keypad's dot) shows your picture coming in over a
phone line, the way a BBS caller saw it. It plays from the first byte, full screen.

What it sends:

- **Text art**: ANSI, ASCII, PETSCII and UNICODE layers, and teletext pages. Art taller than 25 rows
  scrolls as it did on a terminal; **WHOLE** shows all of it.
- **An ANSI file you opened** plays as it is, byte by byte, as long as you have not changed the page:
  cursor moves, saved cursors, erased lines, cleared screens, 256 and 24-bit colors. That is how to watch
  an ansimation somebody else made. After an edit, what plays is your page as DRAW exports it.
- **RIP layers**: every RIPscrip command as it is drawn. An opened `.rip` is a RIP layer.
- **IGS layers** (Atari ST): every command, with its pauses and its sound. Those keep their own time: a faster modem only shortens
  the waiting for the next command. `S` turns the sound off.
- **Sixel pictures**: a `.six` / `.sixel` file you opened, one color of a six-row band after another.

The menu row is grey for anything else, and `Num .` shows the picture full screen. Turn a picture into one of these first: right-click its layer > CONVERT TO,
Layer > NEW LAYER OF KIND, or File > EXPORT SIXEL and open the file.

| In the preview | |
|---|---|
| `Space` or PLAY | Play / pause |
| `←` `→` or STEP | One command back / on. The code and what it does show under the picture |
| `Home` `End`, click or drag the bar | The beginning, the end, anywhere |
| `↑` `↓` or BAUD | The speed, 300 baud and up. DRAW remembers the last one |
| `Z` COMPRESSION | A modem that compresses sends up to four times as much |
| `L` LOOP, `W` WHOLE | Again and again; the whole of a tall picture |
| `C` CODE | Keep the code on while it plays |
| `E` STOP HERE AND EDIT | Close and go to what was just drawn: a RIP thing is selected, in text art the cursor is there. Nothing is cut |
| `X` EXPORT | The loading as an animated GIF or as PNG frames, at this speed |
| `Wheel`, middle drag | Zoom, pan |
| `Esc` or `Num .` | Close |

In a document with animation frames `Num .` plays the frames, as before; `M` or MODEM PREVIEW in the
View menu shows the modem, and `M` there goes back to the frames.

### Pattern Tile Mode

<!-- films: 2.13 -->
<a href="https://youtu.be/r-eJk_QYNo8" title="A tile without seams"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A tile without seams](https://youtu.be/r-eJk_QYNo8)
<!-- /films -->

**View → Pattern Tile Mode** (or the tile-mode button in the Advanced Bar) toggles a 3×3 tiled preview (up to 512×512 source). Seams in seamless textures jump out instantly because they appear nine times.

<div align="center">
  <img src="images/ch11-tile-mode.png" alt="Chapter 11 - Tile Mode" style="max-width: 5.0in; width: 80%; height: auto;" />
</div>

### Other view options

- **Grayscale Preview** — `Ctrl+Alt+Shift+G`. Inspect value structure without color distraction.
- **Reference Image** — `Ctrl+R`. See [Chapter 15](15-reference-import.md).

- **CRT effect** (`Ctrl+Alt+O` on / off, **View → CRT Effect Settings...**): lines, phosphor, dark corners and a tint over the canvas, never in your exports. The settings show on the canvas while you change them. **PRESET** starts from DEFAULT, TV, AMBER or GREEN SCREEN; **SAVE** keeps your own. **CANCEL** puts every value back.

### Canvas fill & clear

- `Delete` — clear (Edit → Clear). Removes the active selection's pixels (or the whole layer if no selection). No prompt.
- `Backspace` — fill with FG color. Instant, no prompt.
- `Shift+Backspace` — fill with BG color. Instant.

### Canvas crop & resize

<!-- films: 4.11 -->
<a href="https://youtu.be/vnOwNdfIMoE" title="Crop and resize"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Crop and resize](https://youtu.be/vnOwNdfIMoE)
<!-- /films -->

- **Crop tool** (![crop](../../ASSETS/THEMES/DEFAULT/IMAGES/TOOLBOX/crop.png)) — interactive with handles; commit with Enter.
  - Drag handles **inward** to trim the canvas to the selected region.
  - Drag handles **outward past a canvas edge** to **grow** the canvas in that direction — new pixels are transparent on all layers. This is a quick alternative to the canvas resize dialog when you just need to add space on one side.
  - Arrow keys nudge the crop box 1px; `Shift+Arrow` nudges 10px.
- **Image → Resize Canvas...** asks for the new size. The picture stays at the top left; to add room on another side, use the crop handles above.
- **Image → Resize Image with Content** scales the picture itself, every layer, with hard pixels. Type the size in **PIXELS** or **PERCENT** (sums like `320*2` work), or press **X2** and **/2**. **KEEP SHAPE** changes width and height together. The new size shows beside the window, with a yellow frame for the size now.
- **On a picture with frames** both ask first: **FRAMES** or **SHEET ONLY**.
  - **FRAMES**: type the new size of each frame. *Canvas Resize* keeps every drawing at its frame's top left (cut or with room around it), *Resize Image with Content* scales it. The sheet gets as many columns as fit, and code layers draw every frame again at the new size, several at a time behind a progress bar (`Esc` = the rest is drawn in the background). One undo step. Text in TEXTMODE layers keeps its character size, and keys on a vector layer's objects keep their numbers.
  - **SHEET ONLY**: the canvas the frames are on. They keep their size, so there is room for more of them, or fewer.
  - One sheet holds up to 16384 x 16384, and about 67 million pixels: 240 frames of 640 x 400, or 8 of 3840 x 2160. For a larger picture of pixel art, export it enlarged: **ANIM > Export Scale**, 2x or 4x.

---

➡️ Next: [Chapter 12 — UI Customization & Settings](12-settings.md)
