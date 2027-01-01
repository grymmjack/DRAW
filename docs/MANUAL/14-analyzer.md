# Ch. 14  🔍 Pixel Art Analyzer

<!-- films: playlist 2 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLLKJWRBbI6b0" title="DRAW in detail 2: Drawing"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW in detail 2: Drawing](https://www.youtube.com/playlist?list=PLLKJWRBbI6b0)
<!-- /films -->

> **What you'll learn:** How DRAW's built-in Pixel Art Analyzer finds eight common pixel-art mistakes, and how to go to each one and fix it.

---

## Pixel Art Analyzer — Find & Fix Common Issues

<!-- films: 2.18 -->
<a href="https://youtu.be/Du7LC3rE7XI" title="Pixel art analyzer"><img src="images/youtube.png" alt="Video" height="14"></a>&nbsp;[Pixel art analyzer](https://youtu.be/Du7LC3rE7XI)
<!-- /films -->

> 🎯 **Goal:** Improve pixel art quality with automated analysis.

**Help → Pixel Art Analyzer** looks at the whole picture (in the lightbox: the frame you are on) and opens a window: the picture with every place it found marked in a color, and a list.

| Kind | What it finds |
| --- | --- |
| **JAGGIES** | Steps of uneven length on a slope or a curve. |
| **ISLANDS** | One or two pixels that touch nothing of their color. |
| **BANDING** | Shades that follow the outline in stripes. |
| **FAT PIXELS** | Lines twice as wide as they should be. |
| **DITHERING** | Too much of a checker pattern. |
| **CONTRAST** | Too little between light and dark. |
| **VALUES** | Too few tones, no highlights or no shadows. |
| **NOISE** | Many single pixels close together. Off until you tick it. |

### How it works

- **Click a row**, or go through the list with `Up` / `Down`: the picture zooms to the place, and under the list is why it matters and what to do. The wheel zooms the picture, a drag moves it.
- **GO THERE** (`Enter`, or a double-click on the row) closes the window with the place in the middle of the canvas, ready to fix.
- **The ticks** (keys `1` to `8`) hide or show a kind. **SHOW ALL** is `0`, none is `9`.
- **SURE** (`[` and `]`) leaves out what it is less sure of.
- **THE MARKS** (`Space`) hides the colors. **GREY PICTURE** (`G`) shows only light and dark, to judge the values.

It is a second pair of eyes, not a judge: an island can be a highlight you put there.

<div class="page-break"></div>

> 🎨 **Try it — before/after cleanup**
> 1. Open a sprite that you know is rough.
> 2. Run `Help → Pixel Art Analyzer`.
> 3. Press `9`, then `2`: only the islands. Go to the first, fix it, open the analyzer again.
> 4. Then the jaggies (`1`), fat pixels (`4`) and banding (`3`).
> 5. Save before-and-after copies for your portfolio.

<div align="center">
  <img src="images/ch14-pixel-art-analyzer.png" alt="Pixel Art Analyzer" style="max-width: 8.0in; width: 95%; height: auto;" />
</div>

---

➡️ Next: [Chapter 15 — Reference Image & Import](15-reference-import.md)
