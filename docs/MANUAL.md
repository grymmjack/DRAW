<div align="center">

<img src="MANUAL/images/DRAW-logo-hd.png" alt="DRAW logo" width="512" />

# DRAW — User Manual

### An art editor written in QB64-PE — that exports your artwork as QB64 source code.

**Version {{VERSION}}** · Manual revision {{DATE}}

By Rick Christy ([grymmjack](https://github.com/grymmjack)) · [github.com/grymmjack/DRAW](https://github.com/grymmjack/DRAW) · MIT License

---

<img src="../ASSETS/ICONS/icon-1024.png" alt="DRAW icon" width="256" />

---

###### Inspired by Dazzle Draw, Deluxe Paint, Grafx2, Inkscape, The GIMP, and yes... Photoshop

</div>



<div class="page-break"></div>

<div class="toc">

## Table of Contents

1. **[Ch. 01  🎬 Introduction & Setup](MANUAL/01-introduction.md)**  
    What DRAW is, how to install it, and a 5-minute UI tour.
2. **[Ch. 02  🖌️ Core Drawing Fundamentals](MANUAL/02-drawing-fundamentals.md)**  
    Brush, dot, lines, shapes, polygons, fills, spray, eraser, pen pressure and the retouch tools.
3. **[Ch. 03  🎨 Color & Palette Mastery](MANUAL/03-color-palette.md)**  
    FG/BG, color picker, mixer, 67 palettes, the Swatches panel, palette ops, color cycling.
4. **[Ch. 04  📚 Layer System Deep Dive](MANUAL/04-layers.md)**  
    256 layers, opacity, 19 blend modes, groups, symbols.
5. **[Ch. 05  ✂️ Selection & Clipboard](MANUAL/05-selection-clipboard.md)**  
    Marquee, freehand, wand, copy/cut/paste, stroke selection.
6. **[Ch. 06  🔄 Transforms & Image Adjustments](MANUAL/06-transforms-adjustments.md)**  
    Flip, rotate, scale, transform overlay, guides and snapping, color correction, the effects.
7. **[Ch. 07  📝 Text System](MANUAL/07-text.md)**  
    Fonts, rich text, text layers, TEXTMODE art: ANSI, ASCII, PETSCII and UNICODE.
8. **[Ch. 08  📐 Grid, Symmetry & Drawing Aids](MANUAL/08-grid-symmetry.md)**  
    4 grid geometries, 3 symmetry modes, angle snap, crosshair.
9. **[Ch. 09  🪄 Custom Brushes & Drawer Panel](MANUAL/09-brushes-drawer.md)**  
    Capture, transform, recolor, MyPaint brushes, 96-slot drawer, dithering.
10. **[Ch. 10  💾 File I/O & Export](MANUAL/10-file-io.md)**  
    Open/save, the `.draw` format, 9 export formats, color cycling formats (QB64, GIF, LBM), sprite extraction.
11. **[Ch. 11  🖥️ Canvas & View Controls](MANUAL/11-canvas-view.md)**  
    Zoom, pan, true pixel shape, preview window, picture full screen, modem preview, tile mode.
12. **[Ch. 12  ⚙️ UI Customization & Settings](MANUAL/12-settings.md)**  
    Settings dialog, twelve themes, the STYLE MAP for colors and looks of your own, panel docking.
13. **[Ch. 13  🔊 Audio — Music & Sound Effects](MANUAL/13-audio.md)**  
    SFX bank, tracker music, customization.
14. **[Ch. 14  🔍 Pixel Art Analyzer](MANUAL/14-analyzer.md)**  
    Find and fix orphans, jaggies, banding, pillow shading, doubles.
15. **[Ch. 15  🖼️ Reference Image & Import](MANUAL/15-reference-import.md)**  
    Tracing, oversized image import, Aseprite/PSD support.
16. **[Ch. 16  ⌨️ Keyboard Shortcuts & Command Palette](MANUAL/16-shortcuts.md)**  
    Finding any command, the keys you hold, changing keys, other programs' keys.
17. **[Ch. 17  ↩️ Undo, Redo & History](MANUAL/17-history.md)**  
    History, actions, the INSPECTOR, canvas recordings, and walkthroughs saved as videos.
18. **[Ch. 18  🎓 Real-World Pixel Art Workflows](MANUAL/18-workflows.md)**  
    Game sprites, tileable textures, isometric, mandalas, ANSI art.
19. **[Ch. 19  💡 Tips, Tricks & Advanced Techniques](MANUAL/19-tips.md)**  
    11 time-savers, advanced layer techniques.
20. **[Ch. 20  📋 Appendix — Quick Reference](MANUAL/20-appendix.md)**  
    The everyday keys, 67 palettes, 19 blend modes.
21. **[Ch. 21  🤖 AI Image Generation](MANUAL/21-ai-generation.md)**  
    Optional and off by default. External generators, prompts, styles, batches.
22. **[Ch. 22  🧰 Workspaces & Screenshot Annotation](MANUAL/22-workspaces-capture.md)**  
    Layout presets (panels, toolbox, menus, keys), the configurator, Capture Screen and the Annotate tools.
23. **[Ch. 23  🧩 Code Layers](MANUAL/23-code-layers.md)**  
    Layers drawn by QB64-PE programs: writing one, directives, the values DRAW passes, refresh, saving, trust, Settings > CODE.
24. **[Ch. 24  🧾 Code Layer Forms](MANUAL/24-code-layer-forms.md)**  
    A code layer's controls in HTML + CSS: every control and attribute, expressions, buttons, styling, reading values in QB64-PE, presets, a from-scratch tutorial.
25. **[Ch. 25  ✒️ Vector Layers](MANUAL/25-vector-layers.md)**  
    Objects that stay editable: nodes, gradients, cutting, tracing, animation, SVG / PDF; RIP, teletext and 3D layers; the Slice, Transparency and Warp tools.
26. **[Ch. 26  ✨ Shaders and Live Effects](MANUAL/26-shaders-live-effects.md)**  
    Shadows, glows, strokes and filters that leave the layer's pixels alone, styles, and layers drawn by shaders.
27. **[Ch. 27  📤 EXPORT and the Machine Formats](MANUAL/27-export-machine-formats.md)**  
    One dialog for every file DRAW writes; pictures, sprites, disks and ROMs for old computers and consoles, with the color clashes marked.
28. **[Ch. 28  🎞️ Animation](MANUAL/28-animation.md)**  
    Frames, AnimBrush and Move Brush, clips, the X-sheet, keyframe lanes, recording and sound.
29. **[Ch. 29  🎥 The Video Manual](MANUAL/29-video-manual.md)**  
    Short films on YouTube of nearly everything in this manual, by subject.

</div>

<div class="page-break"></div>

## About this Manual

This manual is the companion reference to the DRAW art editor. It walks you from "I just installed DRAW" through real-world pixel-art workflows, advanced layer techniques, and the quirky touches that only DRAW offers — like exporting your artwork as runnable QB64 source code.

You can read it cover-to-cover, jump to any chapter from the [Table of Contents](#table-of-contents), or use it as a quick-reference once you know your way around. The everyday keys are in the [appendix](MANUAL/20-appendix.md), and every key and mouse action is in [`SHORTCUTS.md`](../SHORTCUTS.md).

### Rather watch?

There is a **video manual** too: short films on YouTube. A red button in this manual opens the film about what you are reading; [Chapter 29](MANUAL/29-video-manual.md) lists them all.

<!-- films: playlist all 1 -->
**Watch it:** <a href="https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A" title="Claude's own DRAW Video Manual"><img src="MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Claude's own DRAW Video Manual](https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A) · <a href="https://www.youtube.com/playlist?list=PLBYvy-MhhJy0" title="DRAW Basics"><img src="MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[DRAW Basics](https://www.youtube.com/playlist?list=PLBYvy-MhhJy0)
<!-- /films -->

<!-- films: 01 11.16 -->
<a href="https://youtu.be/mx4uVD6CJc0" title="What is DRAW"><img src="MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[What is DRAW](https://youtu.be/mx4uVD6CJc0) · <a href="https://youtu.be/EikYjd2QImI" title="Where to go from here"><img src="MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Where to go from here](https://youtu.be/EikYjd2QImI)
<!-- /films -->

### Who this is for

- 🎨 **Pixel artists** moving from DPaint / Aseprite / ProMotion who want a free open-source alternative.
- 🎮 **Game developers** who need fast sprite, tile, and palette workflows with deep export options.
- 💻 **QB64-PE / QBasic enthusiasts** who appreciate that the whole editor and its native export format is QB64 code.
- 🆕 **Newcomers to pixel art** who want a guided walkthrough rather than a feature dump.

### Conventions used in this manual

| Convention | Meaning |
| --- | --- |
| `Ctrl+S` | Press the keys together. On macOS too it is `Ctrl`, not `⌘ Cmd`; `Alt` is `⌥ Option`. |
| `B` | Press a single key (no modifier). |
| `[ ]` | Brackets around a key reference (often used for brush size keys). |
| **Click** / **Right-click** / **Middle-click** | Mouse buttons L / R / M. |
| **Drag** | Press and hold the left mouse button while moving. |
| 🎯 *Goal* | What you'll be able to do after the section. |
| 🎨 *Try it* | A short, practical exercise. |
| 💡 *Tip* | Something useful but optional. |
| ⚠️ *Gotcha* | Something that commonly trips people up. |

<div class="page-break"></div>

## Contributing & feedback

DRAW and this manual are open source. If you find a mistake, or want to add a workflow, please open an issue or pull request on the [GitHub repository](https://github.com/grymmjack/DRAW). Thank you for reading — now go make something pixelated.

— *grymmjack*
