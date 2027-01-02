# Ch. 07  📝 Text System

<!-- films: playlist 6 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLcygtvRrin_A" title="DRAW in detail 6: Text and text art"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 6: Text and text art](https://www.youtube.com/playlist?list=PLcygtvRrin_A)
<!-- /films -->

> **What you'll learn:** How DRAW's text tool works, the bundled and custom font support, rich per-character formatting, persistent text layers, and the unique **Character Mode** for ANSI-style art.

---

## Text Tool Basics — Fonts & Entry

<!-- films: 20 -->
<a href="https://youtu.be/oyZAVpeWR1E" title="Write on your picture"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Write on your picture](https://youtu.be/oyZAVpeWR1E)
<!-- /films -->

> 🎯 **Goal:** Add text to your pixel art.

Press `T` to grab the Text tool, then click on the canvas to drop a text caret. Type to enter characters; `Enter` starts a new line; `Escape` commits the text and exits text-entry mode.

### Bundled fonts

<!-- films: 6.02 -->
<a href="https://youtu.be/WI6L8H7y0-w" title="The font collection"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[The font collection](https://youtu.be/WI6L8H7y0-w)
<!-- /films -->

| Keys | Font |
| --- | --- |
| `T` | The one in the Text bar's font list. |
| `Shift+T` | **Tiny5**, letters 5 pixels high: for labels in a small picture. A size that is no multiple of 8 becomes 8. A right-click on the Text button does the same. |
| `Ctrl+T` | A font file of your own, the one you used last. |

**A font file of your own:** middle-click the Text button in the toolbox and pick a `.ttf` or `.otf` file. It stays in the font list, also after a restart. A file with the name of a font that is there already is listed as `NAME (2)`. Fonts in DRAW's data folder under `FONTS` are always in the list.

**Teletext** and **Teletext Double** (in COMPUTERS) are the letters of DRAW's teletext pages for ordinary text layers. Use **Teletext** at size 20 and **Teletext Double** at 40, or a multiple, for clean pixels. They have the accented letters of all seven teletext languages, and the page graphics: open the Character Map for those.

### Bitmap fonts

DRAW ships with **620 color bitmap fonts** in the DPaint-style `.bmp` spritesheet format. Their pixels are preserved verbatim — no antialiasing, no recoloring — at a fixed native height per font. PSF, BDF, and Fontaption formats are also supported.

### TheDraw fonts

**TheDraw** fonts are letters made of text blocks, from the BBS days. DRAW comes with 3757 of them. **[TDF]** on the Text bar (or **Tools → TheDraw Font**) opens them:

- **FIND** takes part of a name, `Up` / `Down` go through the list meanwhile. **FAVORITES**, **COLOR**, **BLOCK** and **OUTLINE** show only those; `F2` marks a favorite, **RANDOM** picks one for you.
- **WORDS** is what the picture says. **SPACING**, **OUTLINE** (19 styles, for outline fonts), **SCALE** and **SMOOTH** change how the font is used.
- A **preset** is a font with these settings: type a name and **SAVE**, click it to take it back.
- **USE THIS FONT**, `Enter` or a double-click. **CANCEL** leaves the font and the settings as they were.

<div align="center">
  <img src="images/ch07-thedraw-fonts.png" alt="Chapter 7 - THEDRAW FONTS" style="max-width: 5.5in; width: 82%; height: auto;" />
</div>

### The Text Property Bar

When the text tool is active (or a text layer is being edited), a property bar appears with the font dropdown, size, and the standard formatting toggles (bold, italic, underline, strikethrough). With any other tool it is hidden, and the space it took goes back to the canvas.

Its lists take the keys too: `Up` / `Down` start at what is in use, `Enter` uses the row, `Esc` closes, and a letter goes to the next row that starts with it. In the font list `Right` goes into a folder and `Left` comes back. The old machines' own fonts are rows of the list itself: **QB64 8x8 / 8x14 / 8x16**, **PETSCII** (unshifted, shifted and PET) **ATASCII 8x8** and the **ATARI ST**'s 8x8 and 8x16. The folder **ATARI** has all six sizes of the ST, named by their points: 08PT (6x6), 09PT (8x8), 10PT (8x16), and the same with every dot doubled, 16PT, 18PT and 20PT.

The bar is a dock panel like the others. By default it is a row of its own along the top, under the menu bar. Drag the small grip on its top edge to move it:

- **To the left or right edge** — it joins that column and its controls wrap into as many lines as the column's width needs (the bar is exactly as tall as its lines).
- **To the bottom edge** — a row along the bottom; the font, size and style lists then open **upward**, toward the canvas.
- **Onto the canvas** — it floats as a window as tall as its lines.

Right-click the grip for the same choices from a menu, and for **Scale** (Auto or 1×–8×) to draw the bar bigger than the rest of the screen; Settings → Panels → **Text Bar** sets the same thing (`TEXT_BAR_SCALE` in DRAW.cfg, 0 = Auto). Where it sits is saved with the dock arrangement and in workspaces.

<div align="center">
  <img src="images/ch07-text-bar.png" alt="Chapter 7 - Text Property Bar" style="max-width: 3.0in; width: 50%; height: auto;" />
</div>

<div class="page-break"></div>

## Rich Text — Per-Character Formatting

<!-- films: 6.01 -->
<a href="https://youtu.be/6iEDtTukOnU" title="Letters with style"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Letters with style](https://youtu.be/6iEDtTukOnU)
<!-- /films -->

> 🎯 **Goal:** Apply advanced text formatting.

While editing a text layer, every character can carry its own properties. Selection works exactly like a desktop word processor:

| Action | Result |
| --- | --- |
| `Shift`+Arrow | Select characters one at a time. |
| Double-click | Select word. |
| Triple-click | Select line. |
| Quad-click | Select all. |
| `Ctrl+A` | Select all. |

Per-character properties:

- **Bold / Italic / Underline / Strikethrough**
- **Outline** — color + size.
- **Shadow** — color + X/Y offset (1–10px).
- **Per-character FG and BG colors**.
- **Letter spacing** and **line height**.

### Auto-wrap mode and style presets

Auto-wrap reflows the text inside the bounding box. Style presets let you save the entire formatting state of a selection as a named preset and apply it elsewhere with one click — Save / Load / Update / Delete buttons live in the property bar.

### Text-local undo

While in text-entry mode, **`Ctrl+Z` and `Ctrl+Y` operate on a separate 128-state text-local history**. This means typo experiments don't pollute your global history. Sound feedback on each keystroke is configurable in audio settings.

### Style Auto-Sync

As you move the text cursor, the formatting toolbar now updates live to reflect the style of the character at the cursor. This makes it effortless to inspect and modify mixed-style text — the toolbar always shows the current character's formatting.

<div class="page-break"></div>

## Text Layers & Character Mode

> 🎯 **Goal:** Master persistent text and ANSI-style art.

### Text layers

Once you commit a text-tool entry, it becomes a **text layer** — fully persisted in `.draw` files and re-editable forever. A `.draw` remembers each text layer's fonts by name, so it opens with the right fonts on a machine with a different font set; a font that machine does not have shows as QB64 8x16. Click it again with the text tool to resume editing. From the Layer menu you can:

- Rasterize a single text layer (bake it into pixels).
- Rasterize all text layers (one-shot flatten of every text layer).
- Insert a new empty text layer ready for typing.

### Character Mode

<!-- films: 6.03 -->
<a href="https://youtu.be/b1aQ1A_fSbI" title="The Character Map"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[The Character Map](https://youtu.be/b1aQ1A_fSbI)
<!-- /films -->

Character Mode is for **ANSI / DOS / text-mode art**. Once enabled, the canvas is treated as a grid of cells with a virtual cursor:

> NOTE: DRAW is NOT a full fledged text mode art program, but this is a neat way to make GUI elements!

- Free grid navigation with arrow keys.
- `F1`–`F12` insert ANSI block characters (`░ ▒ ▓ █ ▀ ▄ ▌ ▐`).
- "Font stickiness" — the chosen font follows the cursor as you navigate.
- The DOT and RECT drawing tools fill cells with the current glyph instead of pixels.
- `Alt+U` picks both the FG and BG colors from the character under the cursor.
- A character grid overlay snaps cursor positions cleanly.

<div class="page-break"></div>

### Character Map panel

Open with `Ctrl+M` for a 16×16 grid of all 256 glyphs in the active font.

- Click a glyph to type it with the Text tool in **Character Mode**. With any other tool it becomes the custom brush.
- Dock the panel left or right.
- Toggle Unicode / CP437 mapping from the **View menu → Charmap Unicode/CP437 Toggle** (or the command palette).
- `Wheel` scrolls; `Ctrl+Wheel` zooms the cells (50%–400%).
- **[x] PAGES** in the bottom bar shows the font's pages one under another, filling the panel (scroll with the wheel). Unchecked, the ◄ ► arrows step one page at a time.
- Hovering a glyph shows it on the status bar: its code (decimal, hex and the character), its Unicode codepoint (for a C=64 font, the PETSCII screen code too), and the font's size, `_FONTHEIGHT`, `_FONTWIDTH`, advance and the glyph's ink box. A bitmap font shows its cell size instead.
- A C=64 TrueType font (*C64 Pro … STYLE*) keeps its PETSCII pages in Unicode's private area: U+EE00 (unshifted) and U+EF00 (shifted) in the C64 Pro DRAW ships, U+E000 / U+E100 in later releases of the font. The map draws those pages from DRAW's PETSCII bitmap fonts so each glyph shows whole. QB64-PE clips a TrueType glyph to the font's line box, and these fonts draw their top row above it.

<div align="center">
  <img src="images/ch07-charmap.png" alt="Chapter 7 - the Character Map" style="max-width: 3.0in; width: 45%; height: auto;" />
</div>

> 🎨 **Try it — DOS-style title card**
> 1. Enable Character Mode.
> 2. Pick the VGA font.
> 3. Use `F1`–`F4` to lay block shading along the borders.
> 4. Switch FG/BG colors per cell with `Alt+U` to match an existing color set.

<div class="page-break"></div>

## TEXTMODE ART — Cell-Grid Text Layers

<!-- films: 6.04 6.05 -->
<a href="https://youtu.be/xQVex1QMkbA" title="ANSI art, your first screen"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[ANSI art, your first screen](https://youtu.be/xQVex1QMkbA) · <a href="https://youtu.be/cM0p6lCjD7Y" title="Blocks, stamps and windows"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Blocks, stamps and windows](https://youtu.be/cM0p6lCjD7Y)
<!-- /films -->

> 🎯 **Goal:** Draw ANSI, ASCII and PETSCII art the way a text-mode editor does, then hand it to a BBS, a C=64 or a QB64 program.

Character Mode treats the canvas *like* a grid of cells. A **TEXTMODE layer** really is one: every cell holds a character, a foreground colour and a background colour from the layer's own 16-colour palette. That gives you a cursor that goes anywhere, typing that overwrites, row and column inserts, rectangular blocks, and exports that come out cell for cell.

### Starting one

1. Pick the Text tool (`T`) and click **`[TEXTMODE]`** on the Text bar. The rest of the TEXTMODE controls appear.
2. Choose the kind: **ASCII**, **ANSI** (16 colours), **PETSCII** (C=64 / PET, 40 × 25 of 8 × 8), **UNICODE**, **VT-52** (Atari ST) or **ATASCII** (Atari 400 / 800).
3. Choose **CANVAS** (80X25, 80X50, 40X25). Each canvas brings its font: 80X25 gets _FONT 16, 80X50 gets _FONT 8, and PETSCII uses its own font. **FONT** (_FONT 16, _FONT 8, PETSCII) changes the font afterwards. Any fixed-cell (bitmap) font picked from the Text bar's font list works as well. The font list and the TEXTMODE font always match, so the Character Map shows the characters you are typing: opening a file, converting a picture, undoing or moving to another TEXTMODE layer sets the font list too. TrueType fonts can't draw cells, so picking one puts the list back to the TEXTMODE font, and the mouse wheel on the font list skips them while TEXTMODE is on.
4. Click the canvas. A TEXTMODE layer is made at the top left, and the canvas is sized to the grid. DRAW asks first if that would cut pixels off your picture layers.

Click a TEXTMODE layer later to edit it again. `Esc` finishes; the whole editing session is then one undo step.

The text systems in **File → New → SYSTEMS** (ANSI 80X25 / 80X50, C=64 and PET PETSCII, ATARI ST VT-52, ATARI ATASCII) skip these steps: the new picture is a background layer with a TEXTMODE layer over it, already being edited, so you can start typing.

### More than one TEXTMODE layer

**Layer → NEW LAYER OF KIND → NEW TEXTMODE LAYER** (or **`[+ LAYER]`** on the Text bar, or **Layer → NEW TEXT LAYER** while TEXTMODE is on) adds an empty TEXTMODE layer above the current layer. It is on the same grid as the TEXTMODE layer you have: the same kind, size, font, 9PX, iCE colours, palette and SAUCE. The layer under it shows through every empty cell.

A click on the grid types on the **current** layer (the one picked in the Layers panel) when it is a TEXTMODE layer; otherwise it types on the topmost TEXTMODE layer under the pointer.

A cell can only hold one character, one foreground and one background, and the canvas never shows more than that. A character with no background on an upper layer takes **one** background colour from the layers under it: the colour of the lower half of the cell there (the same rule Icy Draw uses). So a shade (`F1`-`F3`) drawn over a half block shows a single colour through its holes, not both halves. Half blocks (`▀ ▄`) on different layers combine half by half, as one cell can.

Without iCE colours, a background can only be one of the 8 dark colours. A cell asking for a bright background is shown, and saved, as the same picture made legally where there is a way: a blank becomes a full block, a half block swaps for the other half, a shade swaps for its opposite (light and dark); anything else shows its background dimmed, as a real screen would. What the canvas shows is what the file gets.

### Editing

- **Typing overwrites** the cell at the cursor with DRAW's FG / BG colours. The cursor steps right.
- **Arrows** move anywhere. `Enter` goes to the next row and `Tab` to the next 8-column stop. `Alt+↑ / ↓` inserts or deletes a row, and `Alt+→ / ←` a column, at the cursor.
- **Colours** follow VGA order: `Ctrl+0`–`7` sets the FG, `Alt+0`–`7` the BG; press again for the bright version (+8). `Ctrl+arrows` step through them, and `Alt+U` picks the colours of the cell under the cursor. On a PETSCII layer they follow the C=64's own order (0 black, 1 white, 2 red …) — or, with **PETSCII colors: EGA** (Settings > TEXTMODE, ORDER on the TEXTMODE panel's DRAW tab, or the command palette's *TEXTMODE: PETSCII Color Order*), the order an ANSI artist knows: 0 black, 1 blue, 2 green, 3 cyan, 4 red, 5 purple, 6 orange (the nearest to EGA's dark-orange brown), 7 light grey, 8 dark grey, 9 light blue, 10 light green, 11 grey (the C=64 has no light cyan), 12 light red, 13 brown, 14 yellow, 15 white. The Character Map and the TEXTMODE panel show the swatches in that order too. Only the arrangement changes: the cells and files keep the C=64's colours.
- **F-keys** type the current character set, one of twelve. `Alt+F1`–`F12` picks set 1–12, as in Icy Draw. `Ctrl+F1`–`F12` does the same, for when your desktop keeps an Alt+F-key for itself (KDE uses Alt+F2, F3 and F4). If your desktop takes those too, tick **Settings → TEXTMODE → ALTERNATE FKEYS**: then `Ctrl+Alt+Shift+F1`–`F12` picks the set instead. Clicking a glyph in the Character Map types it *and* makes its row the F-key set. The Character Map frames the characters on the F-keys in magenta, and the character you picked in orange (two pixels thick), so you can find it. On any TEXTMODE layer the Character Map draws the character under the pointer (or the one you picked) big at its bottom, in your FG / BG. A PETSCII layer has twelve sets of its own (its characters are screen codes, not DOS ones): they are laid out like the ANSI sets, key for key, with the nearest PETSCII character: sets 1–4 are the box pieces (all single-line — the C=64 has no double lines), set 6 the shades and blocks, and the rest the closest shapes to ANSI's crosses, faces, arrows, quotes, maths, Greek and accented letters.
- **The TEXTMODE panel** has the kind of layer, FIND, the colours and the F-keys at the top, always. Below them are five tabs: **DRAW** (typing, what is shown, UNICODE's characters), **BLOCK** (what to do with a marked block, frames, saved blocks), **FILL** (gradients and patterns), **PAGE** (size, font, files, take) and **(i)** (what the layer uses). Mark a block and the BLOCK tab comes up by itself. Click a colour for the text, right-click it for the background.
- **Every TEXTMODE key can be moved:** **Edit → Customize Controls** lists them under **TEXTMODE**. The right-click menu shows the keys as they are now.
- **`[FKEYS...]`** on the Text bar opens **F-KEY CHARACTER SETS**, where you change what the keys type:
  - **SET** has a button for each of the twelve sets (PgUp / PgDn steps through them).
  - Click a key, F1 to F12 (or move with Left / Right), then click a character in the grid to put it on that key. The next key is picked after, so you can click a row of characters in turn. **CODE** shows the character's number; type another to change it. **EMPTY THE KEY** (`Del`) makes it type a space.
  - **DEFAULTS** brings back the shipped characters (PabloDraw's and Icy Draw's sets): **THIS SET** or **ALL 12 SETS**. **RESET** does all twelve too.
  - **OK** keeps the sets (saved in DRAW.cfg as `TEXTMODE_FKEYS`) and makes the set shown the one F1–F12 type. **CANCEL** or Esc leaves everything as it was.
- **Blocks:** `Alt+B`, `Shift+arrows` or a mouse drag marks a rectangle. Then:
  - copy / cut / paste with `Ctrl+C / X / V`, erase it (`Alt+E`, or `E` / `Backspace` while it is marked), or fill it with `Alt+F`. Erasing empties the cells; on a PETSCII layer in **FREE** BG mode it leaves spaces in your FG / BG instead, so the cells take the colours you are using;
  - flip it with `Alt+X` / `Alt+Y` or rotate it with `Alt+R` (box drawing and half blocks turn with it; on a PETSCII layer every character becomes the one that looks like it flipped, reversed characters included — a checker becomes its reversed twin, a triangle its reversed one; where the C=64 has no such character, such as a right-half checker, the character stays);
  - lift a copy as a **stamp** with `Alt+S`, press `Space` to stamp it wherever you like, and choose with `T` / `O` / `U` whether it is laid transparent, over or under.
- **TheDraw fonts:** pick a TDF font and each letter you type stamps its block of coloured cells, then moves past it. ANSI and ASCII only: PETSCII has no TheDraw fonts.
- **Saved blocks:** **SAVED BLOCKS** on the TEXTMODE panel's **BLOCK** tab keeps blocks to use again: boxes, frames, shading, your own logos. Click a bin and its block becomes a stamp (click or drag to stamp it, `Enter` done, `Esc` cancels). **CREATE: FROM BLOCK** keeps the block you marked (or the one you lifted) in a new bin; **FROM FILE** adds a whole text-art file. Right-click a bin to move it or delete it (and **UNDO DELETE**). Bins come in sets: pick one in the **SET** list, **NEW** starts one. Each kind has its own sets, so an ANSI page shows ANSI blocks and a PETSCII page PETSCII ones; a **STARTER** set comes with each kind. Sets are files in DRAW's data folder, `TEXTMODE-BLOCKS/<ANSI|ASCII|PETSCII>/`. **EXPORT** writes the set shown to a `.tmbk` file to share or keep; **IMPORT** brings one in among the sets of its own kind (a PETSCII set imported while you edit an ANSI page waits for the next PETSCII page), renamed `NAME 2` when you already have a set of that name.
- **Stamp colours:** a stamp is laid in the block's own colours (**OWN COLORS**, the default) or all in DRAW's FG / BG (**CURRENT COLORS**), like a brush in one colour. Switch with **STAMP** on the BLOCK tab, the canvas right-click menu, or `Alt+C`. With CURRENT COLORS, change the FG / BG while stamping and the stamp takes the new colours; a transparent BG keeps each cell's own background.
- **Text UI kit:** mark a block, then **SHADOW** (`Alt+W`) gives it a drop shadow - two columns to the right and a row below, dark grey on black, the characters under it kept, as DOS programs drew them. **DIM** (`Alt+D`) dims the block itself, and **FRAME** puts a frame round it: pick a border style (single, double, ...), then **DRAW FRAME**. The **UI KIT** set of SAVED BLOCKS has ready-made windows in each style, buttons, check boxes, option buttons, fields and scroll bars. A kit window's shadow lands on whatever is under it when you stamp it.
- **FIND:** the box at the top of the TEXTMODE panel. Type `rot` and only ROTATE is left, whichever tab it is on. Click what you found, or the name over it to go there. `Enter` goes back to your text with the found buttons still there, `Esc` or **X** shows everything again.
- **HELP** on the DRAW tab shows every TEXTMODE key on one sheet: typing, colours, blocks, stamps (`R` rotate, `X` / `Y` flip, `S` stamp ...) and the page. It stays open while you draw, until you close it. It opens over the canvas, just large enough that no part has to scroll, at any scale. Drag its title to move it and a corner to size it (from then on it opens where you left it), and drag the canvas with the middle mouse button to make room for both. Made tall or wide enough it shows everything at once, below each other or side by side; smaller, it has a tab for each part. Right-click its title for its own **Scale**: 1x is small enough to keep beside your art. The keys are the ones you have set in Customize Controls.
- **Tooltips name the keys:** resting the pointer on a TEXTMODE panel button shows what it does and the key that does the same, as you have it bound in Customize Controls.

The full key list is in [`SHORTCUTS.md`](../../SHORTCUTS.md) under *TEXTMODE ART*.

### What a layer uses

The **(i)** tab of the TEXTMODE panel counts what is in the current TEXTMODE layer, or only in the block you marked (**COUNT IN**).

- **SHOW:** the CHARACTERS, the COLORS (FG is the cells with text of that color, BG the cells with it behind) or the PAIRS (which text color is on which background). **SORT** puts the most used first, or goes by code.
- **Point at a row** and its cells light up on the canvas while the rest goes dark. A click keeps them lit, another lets go. Pointing at the art marks its row in the list.
- With a row clicked: **MAKE BRUSH** (or FG, or both colors of a pair), **SELECT CELLS**, and **REPLACE WITH...**, which puts another character or color in all of its cells. That is one undo step.
- **EXPORT LIST...** writes the list as text to read or as CSV for a spreadsheet, with the characters' names if you like.

### PETSCII

<!-- films: 6.07 -->
<a href="https://youtu.be/svmD2ysU6ZU" title="Commodore 64 screens with PETSCII"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Commodore 64 screens with PETSCII](https://youtu.be/svmD2ysU6ZU)
<!-- /films -->

A PETSCII layer is 40 × 25 cells of 8 × 8 with the C=64's palette, in the C=64's colour numbers (0 black, 1 white, 2 red, 3 cyan, 4 purple, 5 green, 6 blue, 7 yellow, 8–15 orange … light grey). Letters you type become PETSCII screen codes. The reversed characters (128–255) are in the Character Map and on the F-keys. Start from the **PET PETSCII** system preset (File → New → SYSTEMS): a PETSCII layer made there uses the PET's font and its green-on-black instead.

On a PETSCII layer the **Character Map** looks like Petmate's: the layer's colours on top (click = FG, right-click = BG, which in BG: ONE mode is the screen colour), then all 256 characters in the FG on the BG. The footer shows the code under the pointer (`C:$A0/160`), **CHARSET** (click to switch the whole layer between upper case + graphics and lower + upper case, as the C=64 does) and **BRUSH**. Under the footer the character under the pointer (or the one you picked) is drawn big, to see its pixels.

**Painting with a character.** Pick a character in the Character Map and the drawing tools paint it: drag the brush over the layer and every cell you cross gets that character in the colour you paint with (the eraser empties cells). Lines, rectangles, ellipses and fills do the same. Clicking a character while typing also types it; right-click picks it without typing. Click **BRUSH** in the footer (or run *TEXTMODE: Character brush on / off* from the command palette) to go back to half blocks.

**Big letters.** **BIG LETTERS** on the TEXTMODE panel's DRAW tab makes the letters you type 4 cells wide and 4 high, out of PETSCII's quarter blocks, so the file still works on a C=64. **LETTERS** picks any 8 × 8 bitmap font. **COLORS**: **FG** makes the whole letter one color, **FG + BG** gives the top half FG and the bottom half BG. `Backspace` takes back a whole letter, `Enter` starts the next line of big ones.

### VT-52: text of the Atari ST

The BBSes of the Atari ST sent VT-52: the ST's own text screen, with colors. Start from **File → New → SYSTEMS → ATARI ST VT-52**, from the command line with `DRAW --textmode vt52`, or pick **VT-52** as the KIND. It has the ST's own letters: 8 × 8, and 8 × 16 on the HIGH screen.

**SCREEN** on the TEXTMODE panel's DRAW tab is the ST's resolution:

| SCREEN | Characters | Colors |
| --- | --- | --- |
| **LOW** | 40 × 25 | 16 |
| **MEDIUM** | 80 × 25 | 4: white, red, green, black |
| **HIGH** | 80 × 25, twice as high | 2, for the monochrome monitor |

- Any color can be behind a letter, also the bright ones. There is no blinking.
- The ST has no blocks, shades or box lines. A full block becomes a space on that color, a shade or a half block the color it has most of, and lines become `-`, `|` and `+`. So you draw with colored spaces: pick the full block and paint.
- Accents, Greek and the other letters the ST shares with DOS go out as the ST's own codes. A few it has alone (the Hebrew letters, for one) are shown by the nearest letter.
- DRAW shows its own 8 × 8 and 8 × 16 letters. The ST's font belongs to Atari.
- **Files:** `.vt52` opens and saves; a `.txt` with VT-52 codes in it is recognized. A file that clears its screen and draws again is an animation: DRAW asks whether you want a frame for each screen or one page, and frames export as one `.vt52` again. A file does not say whether it was made for MEDIUM or HIGH; DRAW opens it as MEDIUM, and **SCREEN** changes it.

### ATASCII: text of the Atari 400 and 800

The 8-bit Ataris have their own 128 characters, with lines, triangles, quarter blocks, card suits and a ball, and each one inverse. Start from **File → New → SYSTEMS → ATARI ATASCII**, with `DRAW --textmode atascii`, or pick **ATASCII** as the KIND: 40 × 24 characters in the Atari's letters.

The machine has one screen color, and its letters are a lighter or darker shade of the same hue. **COLORS** on the DRAW tab sets them: click a block of color or type its number. **HUE** is 0 (gray) to 15, **SCREEN** and **LETTERS** are how bright each is, 0 to 7. The color window picks any of the 128 too, and the other color follows its hue. They are the whole screen's: this machine has no color for each character, only its inverse. The palette strip shows just these two.

- To draw inverse, take the letters' color as BG and the screen's as FG, or pick one of the lower 128 in the Character Map.
- The twelve F-key sets have the Atari's own characters while you work on such a layer.
- **Files:** `.ata` (and `.atascii`) opens and saves. The file holds the characters, not the colors; a `.draw` keeps both.

Changing **KIND** on a layer with something on it keeps the picture as well as the new kind can show it, and one Ctrl+Z goes back. To make one from a picture use [CONVERT TO → ATASCII](#converting-a-picture-to-text-art).

**SYSTEMS → ATARI ST VT-52** and **ATARI ATASCII** in the EXPORT window save them; MODEM PREVIEW shows them arrive at a modem's speed.

### UNICODE layers: art for terminals of today

<!-- films: 6.08 -->
<a href="https://youtu.be/FGtl0Y1P1Rc" title="Unicode art for your terminal"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Unicode art for your terminal](https://youtu.be/FGtl0Y1P1Rc)
<!-- /films -->

The **KIND** UNICODE has two things the others lack: any color (each layer up to 256 of them, each any RGB), and thousands of characters more. Old systems cannot show it; a terminal of today can.

**DRAW BY** on the TEXTMODE panel's DRAW tab says which parts of a cell the drawing tools paint:

| DRAW BY | Parts of a cell | Who can show it |
| --- | --- | --- |
| **HALF** | 1 × 2 | every terminal |
| **QUAD** | 2 × 2 | every terminal |
| **SEXTANT** | 2 × 3 | Unicode 13 (2020): many |
| **OCTANT** | 2 × 4 | Unicode 16 (2024): few yet |
| **BRAILLE** | 2 × 4 dots, one color a cell | every terminal |

A cell still has only two colors. Where a third comes in, the nearest of the two gives way.

**PAGE** has the characters, in 32 pages of 256: `<` and `>` turn them, `U+...` finds one by its number or pasted. Click the page's name, or right-click `<` or `>`, for a list of all the pages. `-` and `+` (or `Ctrl+Wheel` over the characters) make them smaller and bigger; when they no longer all fit, the wheel moves through them. While you type on the page (Text tool, cursor blinking), a click types it at the cursor and makes it the brush; otherwise a click, and always a right-click, only makes it the brush. A small dot is a character the page lacks. The glyphs come from GNU Unifont, drawn at the layer's cell size, wherever the layer's own font has none.

**Symbols two cells wide.** Unifont draws many symbols (✂, ❄, Ⓐ, arrows, emoji) twice as wide as a letter. They take two cells and keep their whole drawing:

- Typing one moves the cursor two cells. In the last column there is no room, so nothing is typed.
- Type or paint over either half, or erase it, and the whole symbol goes. `Backspace` and `Delete` take both cells.
- A marked block never cuts one in half, and flipping a block keeps it whole.
- The brush puts them side by side, and **Fill** lays them in even pairs.
- The second cell is simply a blank one. A symbol with something right of it has no room and is drawn squashed into its own cell. Older art of yours opens up wherever there is a blank cell.

In a saved text file a symbol that takes one column in a terminal, like ✂, has a space after it, so the columns line up. An emoji takes two columns by itself and is saved as it is.

Save it with **Export As** as `.utf8ans` (24-bit colors) or `.txt`, or as a picture. An `.ans` keeps the colors and gets the nearest DOS characters; the other text formats get the nearest of the 16 colors too. The status bar says how many characters became `?`. Changing KIND back to ANSI does the same to the layer; `Ctrl+Z` brings it back. UTF-8 art with characters DOS never had opens as a UNICODE layer by itself.

### Fill on a TEXTMODE layer

On a TEXTMODE layer the **Fill** tool (F) fills cells, not pixels. Its Tool Options bar gets two more rows:

- **STOP AT** — what stops the fill: **CHARACTER** (cells with another character), **COLOR** (cells in other colours) or **BOTH** (either).
- **FILL WITH** — what the cells it reaches get:
  - **BOTH**: the brush character in the colour you paint with (no character brush: a full block; with no character brush, a click on half blocks fills half blocks);
  - **CHARACTER**: the brush character, and each cell keeps its colours;
  - **COLOR**: the colour, and each cell keeps its character. This one follows what you *see*: it floods the pixels of the colour you click, and they join wherever they touch, edge to edge — across cells and through the gaps inside characters. Every cell it reaches takes your **FG** colour as its FG and your **BG** colour as its background, like PAINT WITH COLOR (not the background on a PETSCII layer in BG ONE or ECM mode, where the screen colour is the background; a transparent BG clears it; an empty cell becomes a blank). Erasing (a transparent fill colour) clears only the backgrounds it reaches. With STOP AT CHARACTER or BOTH the flood also stays in cells of the clicked character (blanks and half blocks count as one).
  - **COLOR: FG**: the same flood, but every cell it reaches takes the **FG** colour as its FG — letter or background clicked — and keeps its character and BG. Empty cells stay empty.
  - **COLOR: BG**: the same flood, and every cell it reaches takes the **BG** colour (the BG swatch) as its background; characters and FG stay. An empty cell becomes a blank in the BG colour; a transparent BG clears the backgrounds. Not on a PETSCII layer in BG ONE or ECM mode, where the screen colour is the background.

With the layer's **alpha lock** on, the fill always fills with COLOR (or COLOR: FG / COLOR: BG when one is picked), and leaves what is clear clear. CONTIGUOUS off fills every match on the layer; a selection limits the fill to the cells it covers. The Drawer's gradient and pattern paint modes are plain colour on a TEXTMODE layer; use the fill's own **STYLE** instead. One Ctrl+Z takes a fill back.

**STYLE** picks what the fill lays:

- **SOLID** — the character and colour above.
- **GRADIENT** — the TEXTMODE gradient (next section) over the cells the fill reaches. Press where it starts and drag to where it ends; a click lays it across the whole area. The right button starts from the BG colour.
- **PATTERN** — the TEXTMODE pattern, tiled over the cells the fill reaches.

### Gradients in characters

<!-- films: 6.06 -->
<a href="https://youtu.be/IeL0-BivRkI" title="Shade like an ANSI artist"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Shade like an ANSI artist](https://youtu.be/IeL0-BivRkI)
<!-- /films -->

ANSI artists shade by hand: a space, ░, ▒, ▓ and █ step one colour into the next. **GRADIENT** on the TEXTMODE panel's **FILL** tab does that for you, with no dither unless you ask for it.

1. Edit a TEXTMODE layer. Mark a block to work in part of it, or leave everything unmarked for the whole grid.
2. Tick **GRADIENT ON** (`Alt+G`, or `G` while a block is marked).
3. Drag on the grid with the **Text** tool from where the FG colour should be to where the BG should be. The gradient follows the pointer; letting go keeps it. A click, or **ACROSS**, lays it over the whole region. `Esc` cancels a drag, and pressed again turns GRADIENT off.

Hold `Shift` while you drag to keep the gradient level or upright, or `Ctrl+Shift` to snap it to the angles lines snap to (the ANGLE SNAP setting).

**With a drawing tool** GRADIENT ON fills what you draw: a filled rectangle, an ellipse, a smart shape, a thick line or a brush stroke becomes cells of the gradient when you let go. LINEAR runs the way you dragged, level or upright. A polygon and a curve get it from left to right. The **Fill** tool lays it over the area you click.

One `Ctrl+Z` takes a gradient back. A selection limits it, as it limits everything else you draw.

- **SHAPE:** LINEAR, RADIAL, CONICAL or DIAMOND. Radials are round even though the cells are not square.
- **BOUNDS:** CLAMP keeps the end colours past the ends, REPEAT starts again, MIRROR runs back. **REVERSE** swaps the ends.
- **CURVE:** NONE, GAMMA, ease IN / OUT / IN-OUT, or USER: a box you draw the curve in (right-click it for a straight line).
- **DITHER:** what happens where two shades meet. NONE gives clean edges. STAGGER, 2X2 and 4X4 mix the two in a regular order; USER uses a pattern of your own, 4 by 4 squares: click a square to change it. The squares say *when* a cell goes to the next shade: a dark one first, a white one last. **EDGE** keeps the mixing within 1 to 4 cells of where two shades meet; ALL mixes everywhere.
- **COLORS:** CURRENT (FG to BG), or DRAWER for the gradient picked in the Drawer (each of its colours becomes the nearest one the layer has). A gradient you kept brings SAVED colours.
- **MEASURED:** places each step by how much ink its character really has, instead of evenly.

Every cell is one the layer can show: without iCE colours a bright background becomes the opposite character with the colours swapped, and PETSCII's ONE and ECM modes keep their backgrounds.

**DOES** chooses what the gradient changes:

- **FILL** writes characters and colours.
- **RECOLOR** keeps characters and lays only the colours. The characters are the pattern's, if you have set one, or those already drawn. Use a gradient with three or more colours: with two, every cell gets the same pair.
- **SHADE** keeps the colours and moves the shading already there up or down the ramp. **AMOUNT** is how many steps at the gradient's end; minus goes toward empty. Characters that are not in the ramp stay as they are.

**Bins.** The section keeps **ramps** (one list each for ANSI, ASCII and PETSCII), **gradients** and **matrices**. They are under **SAVED**, the matrices with DITHER: USER. Click a bin to use it. Right-click it to rename, move or delete it, or to undo the last delete. To add your own, mark a block, then:

- **+ RAMP** keeps the characters of its first row, from empty to full.
- **+ MATRIX** keeps its ink as thresholds; paint it with the shade characters.

**+ GRADIENT** keeps the gradient as it is set now, with its colours.

### Patterns in characters

**PATTERN**, at the bottom of the FILL tab, tiles one block over an area. Pick the block with **+ MARKED**, or right-click a block bin and choose **USE AS PATTERN**, then press **TILE** (the marked block, or the whole grid).

- **STARTS AT:** CANVAS keeps every area you tile lined up with the others; REGION starts at the area's own corner. MOVE X and MOVE Y shift it by cells.
- **STAGGER:** BRICK shifts every other row by half a tile, HALF-DROP every other column.
- **MIRROR:** X and Y flip every other tile.
- **SEE-THROUGH** lets the block's empty cells show what is under them.

### PAINT WITH and SELECT BY

The other drawing tools (brush, dot, line, rectangle, ellipse, polygon, spray, the shapes, MyPaint) get a **PAINT WITH** row on a TEXTMODE layer, the same five choices:

- **BOTH** (the default): the brush character in the colour you paint with — or half blocks when no character brush is picked.
- **CHARACTER**: the brush character (no character brush: a full block), and each cell keeps its colours. Erasing empties a cell's character and leaves its colours.
- **COLOR**: only the colours — the character never changes. Every cell you paint takes your **FG** and **BG** colours (on a PETSCII layer in BG ONE or ECM mode only the FG: the screen colour is the background). An empty cell becomes a blank; the eraser (or a transparent BG) clears the background.
- **COLOR: FG**: every cell you paint takes the **FG** colour as its FG; its character and BG stay. Empty cells are left alone.
- **COLOR: BG**: every cell you paint takes the **BG** colour (the BG swatch) as its background; its character and FG stay. An empty cell becomes a blank in the BG colour; the eraser (or a transparent BG) clears the background. Not on a PETSCII layer in BG ONE or ECM mode.

Cells have no soft edges, so **ANTI-ALIASING** is off on a TEXTMODE layer and its button is not shown; your setting is back on any other layer. The eraser makes cells clear. A VT-52 or ATASCII page has no clear cells, so there it leaves the screen's color.

With the layer's **alpha lock** on, painting is always COLOR (or COLOR: FG / COLOR: BG when one is picked), and nothing clear is filled or cleared.

The **Magic Wand** gets **SELECT BY** on a TEXTMODE layer: it selects whole cells that match the cell you click — by **CHARACTER**, by **COLOR** (FG and BG) or by **BOTH**. CONTIGUOUS off, or holding **W** while you click, takes every matching cell on the layer; the selection modes add and take away as usual.

### Files

- **File → Open** opens `.ans .xb .xbin .bin .tnd .asc .nfo .diz .txt` (and C=64 `.seq` / `.petmate`) as a new document with one TEXTMODE layer (see *Opening text art* in File I/O).
- **File → Save** (Ctrl+S, also while typing) writes it back as text art in the file's own format (`.ans .asc .bin .xb .txt .nfo .diz`), and **Save As** lists a TEXTMODE file type (see *Saving text art* in File I/O).
- **File → Import Image** on a TEXTMODE layer brings the file in as a **stamp** on it, the same as **PASTE AS STAMP** (click / drag / Space stamps, Enter done, Esc cancels): a text-art file (`.ans .xb .bin .asc .seq .txt ...`) brings its cells, in the layer's font and nearest colours; a picture opens the **CONVERT** dialog set to the layer — its kind, font and colours fixed, FIT = the picture at the font's size (smaller when it is bigger than the layer) — and **STAMP** puts the cells up.
- **File → EXPORT PART → Export Selection** (Ctrl+Alt+S, also while typing) writes just the selected cells — the TEXTMODE block, or the cells under a marquee — as text art (`.ans .asc .bin .xb .txt ...`, the SAUCE sized to the selection), or as a picture of them if you give an image name.
- **`[IMPORT]`** opens text art as a new editable TEXTMODE layer:
  - ANSI `.ans`, ASCII `.asc .nfo .diz`, Binary Text `.bin`;
  - XBIN `.xb .xbin`, TundraDraw `.tnd`, ArtWorx `.adf`, iCEDraw `.idf`, PCBoard `.pcb` (its `@X` colour codes), and `.ice .cia .lit` (ANSI by another name);
  - a C=64 `.seq`;
  - Atari `.vt52` and `.ata`.

  The file's SAUCE record (title, author, group, date, comments, iCE, 9-pixel letters, font) is kept with the layer, and it sets the layer up: iCE colours, 9-pixel cells (for an IBM font) and the font. SAUCE's *IBM VGA* gives QB64 8x16, *IBM VGA50* / *EGA43* 8x8, *IBM EGA* 8x14, and the Amiga fonts (Topaz, P0T-NOoDLE, MicroKnight, mO'sOul) and C64 PETSCII their own. A file that carries its own font and palette (XBIN, ArtWorx, iCEDraw) brings them with it: the font is saved into your fonts (the *ANSI Imports* folder of DRAW's data folder, `DRAW --dir-data`) and becomes the layer's font, and the palette becomes the layer's. A 512-character XBIN font keeps its first 256 characters.
- **`[EXPORT]`** writes the layer as:
  - **ANSI** `.ans`, **ASCII** `.asc` or **Binary Text** `.bin`, each with SAUCE;
  - a PETSCII **`.seq`** a C=64 can print;
  - **`.vt52`** for an Atari ST, **`.ata`** for an Atari 400 / 800;
  - a **QB64 `.bas`** program that draws the screen again when you run it with QB64-PE.

  **What you see is what you save.** With more than one TEXTMODE layer, `[EXPORT]` (and Save / Save As to a text-art name, Export Selection, `[EDITOR...]`) writes every *visible* TEXTMODE layer stacked as the canvas shows it: an empty cell shows the layer below, a letter with no background takes the background under it, stacked half-blocks combine half by half. There are no blend modes, so a cell is either there or not. Hidden layers are left out, and so are pixel layers and TEXTMODE layers on another grid (another font size, kind or place); the status line says how many. The palette, font and SAUCE come from the current layer. To write only the current layer, untick **Settings → TEXTMODE → Export All Visible Layers**.
- **`[EDIT SAUCE]`** edits the title, author, group, date, font, comments, iCE colours, 8 / 9-pixel letter spacing and legacy aspect. The comments are one text box: `Enter` makes a new line, `Ctrl+Enter` is OK, and lines longer than 64 characters go on in the next one. The counters show how much still fits, and the record as a viewer shows it is at the right. A date that does not exist, or more than 255 comment lines, says so, and OK waits. `AUTO` as the font writes the one that fits the cells. The legacy aspect flag is kept and written out for other viewers (it asks them to stretch the picture as an old CRT did); DRAW shows the cells square either way.
- **Change a color after you have drawn:** double-click one of the colors in the TEXTMODE panel. Every cell holds the *number* of its color, so a new color under that number changes all of them at once; the canvas shows each color as you try it, **CANCEL** puts the old one back, and `Ctrl+Z` undoes it. **STANDARD COLORS** (on the DRAW tab once something is changed) brings back the 16 the layer started with. A `.draw` and an `.xb` keep your colors; an `.ans` writes the changed ones as 256 or 24-bit colors; `.bin` and `.seq` only hold the numbers.
- **Remap the whole layer:** **PALETTE → REMAP TO PALETTE...** gives each of the layer's colors its nearest in another palette, or the one you drag onto it. All 16 are listed, the ones nothing uses with a 0. The cells stay cells, so a TEXTMODE layer gets solid colors, never a dither.
- **Any color on an ANSI layer:** pick a color outside the 16, from the palette strip or the color picker, and it is used exactly as it is. The layer becomes 256 color or 24-bit color by itself (the status line says so, and the INSPECTOR's COLORS row shows which), up to 256 different colors. EXPORT writes them into the .ans; .bin, .xb and the C=64 formats hold 16 colors, so those get the nearest ones. Use only the 16 and the file is plain ANSI as before.
- **`[BLINK]`** (ANSI and UNICODE layers): while it is down, what you type, paint, fill and recolor blinks, in any color. The canvas shows it blinking; **VIEW → BLINKING** makes it stand still. `.ans`, `.utf8ans`, `.xb` and `.bin` files keep it, and a `.gif` of the picture really blinks; a `.png` shows the letters. Plain ASCII files and PETSCII have no blinking.
- **`[ICE COLOR]`** gives you 16 background colours instead of blink. In a file both are the same bit, so pressing it turns what blinks into bright backgrounds, and pressing it again makes them blink; nothing is lost. A text art file that doesn't say which one it means opens blinking, as DOS would show it: if it was drawn with iCE colors, press ICE COLOR once. Blinking letters beside bright backgrounds are fine in an `.ans`; a `.bin` or `.xb` can only hold one of the two and keeps the backgrounds.
- **`[9PX]`** shows 9-pixel-wide cells as a VGA does. ICE COLOR and 9PX both work on the TEXTMODE layer in front of you (the one you are editing, the selected layer, or else the topmost), so you can turn them on and off after you have drawn. The characters stay as they are; the canvas grows or shrinks to fit the wider or narrower cells, and the strip it gains is black when the picture under the text has a ground (a see-through canvas stays see-through). Turning 9PX off again trims that black away without asking.
- **`[EDITOR...]`** opens the layer in another text-art editor (Moebius, PabloDraw, Petmate ...). DRAW saves the layer first: to the file `[EXPORT]` last wrote, or else to a file in DRAW's cache. Then it starts the editor on that file.
  - The first click asks for the program. With one editor, a click opens the layer in it; with several, a click lists them.
  - A right-click lists the editors plus **ADD EDITOR...**; right-click an editor in that list to **EDIT** or **DELETE** it.
  - **Settings → TEXTMODE → TEXTMODE EDITORS** has two rows for each editor, set up the way a desktop menu entry is:
    - **NAME** and **PATH**: a program, or a command on your PATH.
    - **ARGS**: command-line arguments. `%f` or `%U` marks where the file goes; without one, the file goes last. Example: `--no-sandbox %U` for Petmate.
    - **ENV**: environment variables as `NAME=VALUE` pairs, space apart; put a value with spaces in `"`. They are set for that editor only. Example: `GDK_DPI_SCALE=2.0` for Moebius on a HiDPI screen.

TEXTMODE layers are saved in `.draw` files like any other layer.

### Animated ANSI (ANSIMATION)

<!-- films: 6.10 -->
<a href="https://youtu.be/LLBpCcxRk10" title="ANSI that moves"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[ANSI that moves](https://youtu.be/LLBpCcxRk10)
<!-- /films -->

An animation drawn on TEXTMODE layers can be exported as one animated ANSI file, as BBS ansimations were: a viewer plays it by printing it.

1. Make the canvas a sprite sheet of frames (**ANIM → Set Up → Create Frames from Grid**, or **File → New Animation**). Each frame must be a whole number of cells, at most **80 × 50**.
2. `Num +` adds a frame: every TEXTMODE layer gets a copy of its characters there, and typing, cursor keys, `Home` / `End`, and row and column commands stay inside the frame you are in. **CANVAS** and **FONT** on the Text bar set the size of a frame, for every frame at once; `Ctrl+Z` takes it back in one step.
3. Draw the frames on TEXTMODE layers (ANSI or ASCII; PETSCII is not supported). Each frame is what you see: every visible TEXTMODE layer, stacked as in **What you see is what you save** above. Frame holds from the X-sheet are kept.
4. **ANIM → EXPORT → ANSIMATION (TEXTMODE)...** (or the command palette: *Export ANSIMATION*). The window plays the frames at the left (**PLAY** / **PAUSE**, and a slider to go anywhere), and has:
   - **FRAMES**: **ALL**, or **TAG**: just the frames of the tag selected on the X-sheet (it starts on TAG when one is selected).
   - **FORMAT**
     - **.ANS**: a single ANSI stream. Frame 1 is drawn on a cleared screen; after that, each frame writes only the cells that changed, moving the cursor the shortest way.
     - **.CAST**: an asciinema recording with real timings, for a modern terminal (`asciinema play`) or a web page.
     - **.BAS**: a QB64 program that plays the animation in a text screen. Run it with QB64-PE.
   - **BAUD** (.ANS only): an ANSI file has no clock. The modem was the clock, so DRAW pads each frame to its hold time at this speed. **NONE** writes only the changes, which play as fast as the viewer prints. If a frame changes more than fits in its hold at that speed, the summary lists it as running long.
   - **PLAYER**: **HIDE THE CURSOR** hides the cursor while the animation plays, in terminals that support it (not in .BAS).
   - **PLAYER** for .BAS: **LOOP** plays the animation until you press Esc; when off, it plays once.
   - The summary shows the frames, the size in bytes and the play time, worked out for the options you have picked.
5. **EXPORT** asks where to save. Enter exports and Esc cancels. **RESET** puts every option back to its default.

Frames taller than 25 rows play on an 80 × 50 screen. The screen's bottom-right cell is never written (writing it would scroll an ANSI screen), and the summary says when a frame changes it.

**Save As** a text file (`.ans`, `.xb`, ...) from a page with frames asks which it should hold: **THIS FRAME**, or all of them **SIDE BY SIDE**. Save as `.draw` to keep the frames.

From the command line: `DRAW art.draw --export-ansim out.ans` (or `.cast` / `.bas`). Add `--tag NAME` for just that tag's frames. It uses the saved options; change them for one run with `--option ANSIMATION_BAUD=0` and the like.

**Transitions between frames:** the window's **BETWEEN** row puts a transition between each frame and the next: **EXPLODE**, **WIPE**, **DISSOLVE**, **SLIDE** or **FADE**, toward a direction (wipes and slides), in 2 to 40 **STEPS** of one tick each. Only the cells that change take part.

**ANIM → TRANSITION TO FRAMES (TEXTMODE)...** animates a window coming up the way DOS programs put up their dialogs. Draw the screen on one TEXTMODE layer and the window (a frame, a shadow) on a layer above it, pick the window's layer, and choose a **STYLE** (EXPLODE grows it from the middle, frame and shadow included; closing, it implodes), a direction, the **STEPS**, and whether to **SHOW** it opening, closing, or both with a **HOLD** between. The window plays it as you choose. The frames come in as a new document, ready for the X-sheet and EXPORT → ANSIMATION.

**ANIM → SET UP → IMPORT ANSIMATION...** goes the other way: it opens an animated `.ans` (one of DRAW's, or one from a BBS) as a new document of frames on one TEXTMODE layer, with the X-sheet holds from its timing.

You do not have to know which files those are: when you open an `.ans` that draws over its own screen, DRAW says so and asks. **FRAMES** goes to the window below, **ONE PAGE** opens the screen it ends with as a normal TEXTMODE layer (`Num .` still plays the whole file).

A file taller than 50 rows comes in as a 25-row screen that scrolls down with the art, as a terminal's did.

The frames play at the left, with all of them in a strip under it: click one to look at it.

- **CUT AT ITS PAUSES** makes a frame at each pause (`ESC[s` `ESC[u` padding, or a clear after something was drawn). That is how DRAW and other ansimation tools write them. It starts on this when the file has pauses.
- **EVERY TICK** makes a frame each tick, as the file looked arriving over a modem at that **BAUD**. Use it for a file with no pauses.
- **BAUD** and **FPS** turn bytes into time. A screen that stays the same for several ticks becomes one frame with a longer hold. The summary shows the frames and the play time before you import. A sheet holds only so many frames (50 at 80 × 25); for a long file cut every tick, a lower FPS fits more of it. Cut at its pauses, a file with more pauses than that has its shortest ones joined, so all of it comes in.

**ANIM → TAKE (TEXTMODE) → RECORD TAKE** (or **REC TAKE** on the Text bar) records a TEXTMODE layer as you draw on it: every change, with its time - letters as you type them, a block, an erase, an undo. A **TAKE** badge on the status bar shows the count (a red dot while recording); click it to stop, and again to go on with the same take. The take is saved with the layer in a `.draw` file, so you can stop, save, come back another day and go on with it. **DELETE TAKE** throws the take away. A take holds up to 12 MB (hours of typing; `TAKE_MAX_KB` in DRAW.cfg sets less); when it is full, recording stops and the status line says so.

**EXPORT TAKE...** plays the take back as an animated ANSI - each change a frame, at the time you made it - and writes it as `.ans`, `.cast` or `.bas`, like the frames export above:

- **TIMING**: **AS RECORDED**; **PAUSES CAPPED** (the default: a pause over the **LONGEST**, 2 seconds unless you type another, is shortened to it - so a coffee break does not become a long blank stretch); or **EVEN** (a change **EVERY** so many seconds).
- **SPEED** plays it faster or slower; **FPS** is the clock (changes in one tick show as one frame).
- **To trim it**, drag the yellow ends of the strip under the picture. The strip is your take, with a line for every change. What was drawn before the start is the first screen.

From the command line: `DRAW art.draw --export-take art.ans` (or `.cast` / `.bas`), with the saved options; `--option TAKE_TIMING=EVEN` and the like change them for one run.

**TAKE TO FRAMES...** turns the take into frames you can retime and touch up: a frame wherever you stopped for a moment (**CUT AT ITS PAUSES**, a stop longer than **PAUSE OVER**) or every so many changes (**EVERY N CHANGES**), plus the screen you started from. The strip in the window shows them before you make them. They come in as a new document - one TEXTMODE layer with the frames on a sheet, at the **FPS** you pick - ready for the X-sheet and ANIM → EXPORT → ANSIMATION. Save first if you want to keep the take: it stays with the document it was recorded in. A take is for playing your drawing back as an animated `.ans`, the way the old BBS art was watched arriving.

### Converting a picture to text art

<!-- films: 6.09 -->
<a href="https://youtu.be/ZVDSA2VNQGg" title="A picture becomes text art"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[A picture becomes text art](https://youtu.be/ZVDSA2VNQGg)
<!-- /films -->

Any picture layer (an image, an AI layer, a pasted photo) can become text art: right-click it in the Layers panel and pick **ANSI...**, **ASCII...**, **PETSCII...**, **UNICODE...**, **VT-52 (ATARI ST)...** or **ATASCII (ATARI 8-BIT)...** under **TURN IT INTO** (also **Layer → CONVERT TO**, the bottom of the **Image** menu, or the command palette; they are greyed on a layer that is already TEXTMODE). It is the other way from **RASTERIZE TEXT**: the picture stays, and a new TEXTMODE layer is made above it, ready to edit. One Ctrl+Z takes it away again.

The window has the options in one column on the left (it scrolls) and a live preview on the right, redrawn after every change. It grows with DRAW's window.

Every number is a **slider with a number box beside it**: drag the slider, roll the **wheel** over it for one step (**Shift+wheel** for ten), or type in the box (sums such as `80*2` work). **Middle-click** it, or **double-click its name**, for its default. **RESET** at the bottom left puts everything back.

- **ANSI / ASCII / PETSCII / UNICODE / VT-52 / ATASCII** (or Tab) picks the kind:
  - **ANSI** matches each cell with a foreground, a background and a shade (░ ▒ ▓ █) or a half block (▀ ▄ ▌ ▐), in the 16 DOS colours. Every character's real shape is tried against the cell, and colours are compared the way the eye sees them, so dark browns stay brown rather than turning grey;
  - **ASCII** picks each cell's character by how much ink it has, so bright parts of the picture get dense characters and dark parts sparse ones. The picture's own range of light and dark is stretched to fit, so the subject stands out from a dull background;
  - **PETSCII** picks one screen colour for the whole picture, then the best C=64 character and colour for each 8 × 8 cell;
  - **UNICODE** cuts each cell into up to eight pieces and gives it two colors of its own, any colors. It is the sharpest of them all, and makes a UNICODE layer for the terminals of today;
  - **VT-52** draws with the Atari ST's letters and signs in the colors of its **LOW**, **MEDIUM** or **HIGH** screen;
  - **ATASCII** draws with the Atari 400 / 800's characters, in two shades of one hue.
- **COLUMNS** sets how fine the text is. **FIT** (the start) gives as many columns as fit the canvas at the font's size, so the text covers the picture exactly. With more columns the rows follow the picture's shape, and the canvas grows to fit (DRAW asks first).
- **ROWS** sets the rows yourself. With ROWS alone the columns follow the picture's shape; with COLUMNS and ROWS both set, you get exactly that grid. **MAINTAIN ASPECT** (on at the start) then keeps the picture's shape: it is centered in the grid as big as it fits, and the cells around it are see-through. Untick it to stretch the picture over the whole grid. The size buttons under them (**40X25**, **50X15**, **60X20**, **80X25**, **80X50**, **132X50**, **160X80**; PETSCII has **40X25**, a C=64 screen; VT-52 and ATASCII start at one screen of theirs) set both at once, as kaleidotron's *Fit to chars* does. **FIT** puts both back. With **AUTO HEIGHT** ticked (the start), FIT keeps the columns you chose and only the rows follow the picture's shape (80X25 then FIT gives 80 columns, as many rows as the picture needs); press FIT again for the canvas fit.
- **FONT** is 8 × 16 or 8 × 8 for ANSI / ASCII, and upper case or lower case for PETSCII.
- Further down the column are three tabs: **ADJUST**, **BLOCKS** (ANSI, PETSCII and UNICODE) and **CHARACTERS**. The **RESET** beside them puts the tab you are looking at back.
- **ADJUST** changes the picture before it is matched, as kaleidotron's adjustments do (they are the same maths): **BRIGHTNESS**, **CONTRAST**, **GAMMA**, **SHADOWS**, **HIGHLIGHTS**, **POSTERIZE**, **HUE**, **SATURATION**, **VIBRANCE**, **BLUR**, **SHARPEN** and **INVERT**. **BLUR** softens the picture first of all, by a radius in pixels of the text art, so a preset does the same to a big picture and a small one: it takes noise and fine texture out, and the characters come out calmer. **BOX** is the plain mean of the pixels around each one, flat and blocky; **GAUSSIAN** counts the near ones most, smooth. All of them start at "as it is" (0, or 1 for gamma); **RESET** puts them all back. Muted or dark pictures (a lot of AI art) come out grey as they are: raise **SATURATION** or **VIBRANCE** to reach the 16 colours.
- **BLOCKS** (ANSI, kaleidotron's F1–F8 rows) has a row for each block the converter draws with: the **LIGHT**, **MEDIUM** and **DARK** shades, the small **SQUARE** (■), and under **HALF BLOCKS** the **UPPER**, **LOWER**, **LEFT** and **RIGHT** halves. Untick one and it is never used. The small **SQUARE** starts off in every preset (it is not a block ANSI artists draw with); tick it to mix it in. Each has a slider for **how often** it is used: 50% is as the matcher sees it, higher picks it more, lower less. The shade and HALF BLOCKS boxes are the same options as the ones on the left. The **lock** at the right of a row keeps that block as it is (on or off, and its slider) when a preset loads, so you can step through presets with your block choices kept; **UNLOCK ALL** at the top lets presets set them all again. Locks are not saved in presets and last until DRAW closes.
- **BLOCKS** on **PETSCII** and **UNICODE** has a row for each character you picked under **CHARACTERS**. Untick one to leave it out. Its slider says how much of the picture it gets: 0% none, 50% the cells where it fits best by itself, 100% every cell, and an even climb between. Two characters turned up high share the cells between them. The **lock** keeps a character as it is while you step through presets, **RESET** puts every one back to 50%, and presets keep the sliders. With all of PETSCII's 256 characters in, or more than 128 of UNICODE's, there are no rows: press **CHARACTERS**, then **NONE**, and click the few you want.
- **CHARACTERS** shows all 256 characters of the font: click one to leave it out (it dims) or put it back, or drag across several. **ALL**, **NONE** and **INVERT** work on the whole set, and the count shows how many are in. This works for every kind, so you can, for example, convert to PETSCII with only a handful of graphics characters. Presets keep the choice.
- **The preview** shows the whole result (**FIT**) or the cells as they will be drawn at **50%**, **100%** or **200%**. Drag it, or roll the wheel, to move around; **Shift+wheel** moves sideways, **Ctrl+wheel** zooms, and the scrollbars at its edges can be dragged or clicked. **SMOOTH** shows the smaller views averaged; untick it to see every other pixel, as a small screen would. **YELLOW LINE** shows the source picture (with the adjustments made) left of a yellow line and the text right of it, one pan and zoom for both: drag the line across the picture, middle-click it for the middle. **BOTH** puts the two side by side, **TEXT** and **SOURCE** show one of them. **9PX** (ANSI and ASCII) makes the cells 9 pixels wide, as on a VGA screen: the line-drawing characters join across the gap, FIT counts 9-pixel columns, and the new layer is made with 9PX on. The two lines at the bottom right say how many cells there are, and how big the text is in pixels: width × height and the area.
- **PRESET** keeps settings by name, separately for each kind. Pick one from the list to load it, or step through them with **<** and **>** on either side of it or the wheel over it; a **\*** after its name means something has changed since. **DEFAULT** puts everything back, and **LAST USED** brings back what you last pressed CONVERT with. **SAVE** writes the settings over the preset (DRAW asks first), **SAVE AS...** saves them under a new name (and asks before replacing one), and **DELETE** removes the preset (asked first). DRAW comes with some: Rick's own kaleidotron text-art presets (*80x25 RAD*, *DARK LEGIONS ANSI*, *PETSCII VAMPIRE*, *ASCII Newschool* and the rest) and a few of DRAW's (*DRAW Default*, *Blocks Only*, *Whole Font*, *80 Columns*, *C=64 Screen*...). A shipped preset you delete stays deleted. Each kind remembers its own preset and settings: an ASCII preset never shows up when you open CONVERT TO ANSI. The presets are files in DRAW's data folder, `CONVERT-PRESETS/ANSI`, `ASCII` and `PETSCII`.
- **ANSI:**
  - **DITHER:** from 0 to 1, how much of each cell's left-over colour is carried to the next cells. Higher gives smoother blends and more texture.
  - **SMOOTH:** higher means fewer shades that mix two different colours.
  - **DETAIL:** higher makes the characters follow edges pixel for pixel: sharper, with fewer shades.
  - **ALL GLYPHS:** at 0% (the start) only blocks and shades are used. Higher lets the rest of the font (letters, lines) in where they fit an edge better. The letters you pick under **CHARACTERS** count only then.
  - Checkboxes for the shade characters, **HALF BLOCKS**, **ICE COLOURS** (bright backgrounds), and **INVERT (SWAP FG / BG)**, which swaps every cell's foreground and background (kaleidotron's *Invert*).
- **PETSCII:** **ALL GLYPHS** runs from 0% (block characters only, the chunky look) to 100% (the whole set), and the screen colour is picked for you unless you set it. **PALETTE** picks the C=64 colours it is matched in, and the new layer gets them: **COLODORE** (DRAW's own), **PEPTO**, **PETMATE** or **VICE**.
- **UNICODE:**
  - **DRAW WITH** says what a cell is made of: **HALF** (two halves, every terminal has them), **QUADRANT** (four pieces), **SEXTANT** (six), **OCTANT** (eight, the start and the sharpest, but only the newest fonts have it), **BRAILLE** (eight dots in one color on black) or **LETTERS** (the character with its ink where the picture is light).
  - **COLORS** is **24-BIT** at the start: any color, and the best ones when there are more than a layer has room for (256). **256** keeps to the colors older terminals have, **PALETTE** to the ones in the palette strip.
  - The **CHARACTERS** tab shows what the way you draw with can use: its blocks or dots, or for LETTERS the characters of one page (**<** and **>**, or **SHOW** beside a page). Click to leave one out or put it back. A click on a page that is not in use takes only that character.
  - For LETTERS, the list under the grid says which pages are in use, as in the TEXTMODE panel: Latin and box drawing at the start. Symbols two cells wide are used too, over two cells, where they fit the picture better.
  - **BEHIND LETTERS** is what LETTERS stand on. **COLOR** (the start) is the color of the cell's dark parts, so the picture shows between the letters. **BLACK** makes bright places out of the characters with the most ink.
  - Save the layer as `.utf8ans` (with colors) or `.txt`.
- **VT-52:** **SCREEN** is LOW (40 columns, 16 colors), MEDIUM (80 columns, 4 colors) or HIGH (80 columns, black and white). **SHAPES** says what makes the picture: **LETTERS** (the start), or **COLORS ONLY**, where every cell is a plain block of color. The ST has no block characters and DRAW uses none, so the file is right on a real one. MEDIUM's pixels are twice as high as wide on an ST; **MAINTAIN ASPECT** goes by the pixels you see in DRAW.
- **ATASCII:** **HUE**, **SCREEN** and **LETTERS** are the machine's colors, as on the TEXTMODE panel. **STANDARD COLORS** is the blue an Atari starts with, **HUE FROM THE PICTURE** takes the one there is most of. The picture is matched by light and dark, so another hue changes no character; letters darker than the screen turn it round.
- **ASCII:**
  - **DITHER** works as for ANSI (0 at the start). **DETAIL** higher makes the characters follow edges by their shape; lower picks them by how much ink they have, and at 0 by ink alone.
  - **COLOUR** gives each character the picture's colour there, brightened, and **INVERT** gives inverse video.
  - By default only the printable characters are used. **CHARACTERS 128-255**, **BLOCKS AND SHADES**, **BOX DRAWING** and **CONTROL CHARACTERS** add more characters, and so more tones. They and the **CHARACTERS** grid are one list: a switch puts its characters in or takes them out, and what you pick in the grid is what is used.
  - **USE ONLY** (click the box and type them) converts with just the characters you give, for example ` .:-=+*#%@`; a space is always in. The grid shows them while the box is filled. **CLEAR** goes back to what was picked before; a click in the grid keeps these characters and changes them from there.

See-through parts of the picture become empty cells, so whatever is under them still shows.

The PETSCII converter is a port of the one in kaleidotron. The ANSI and ASCII converters are DRAW's own: they match each character's real shape.

> 🎨 **Try it — a BBS welcome screen**
> 1. Text tool → `[TEXTMODE]` → ANSI, 80X25 → click the canvas.
> 2. `Alt+1` (blue background), then `Alt+B` at the top left, arrow across and down, `Alt+B`, `Alt+F` to fill a banner.
> 3. Pick a TheDraw font and type your board's name into it.
> 4. `[EDIT SAUCE]` → your handle and group → OK, then `[EXPORT]` → `welcome.ans`.

---

➡️ Next: [Chapter 8 — Grid, Symmetry & Drawing Aids](08-grid-symmetry.md)
