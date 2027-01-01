# itch.io, https://grymmjack.itch.io/draw

The page still describes DRAW 1.1.0, and its three downloads are links to that version.

## 1. Edit game > Details

- **Title:** DRAW - pixel art, text art and animation
- **Short description:** Free art editor for pixel art, ANSI and animation. Exports your art as BASIC source code.
- **Classification:** Tool. **Release status:** Released. **Pricing:** as it is (name your own price)
- **Tags** (up to ten): pixel-art, art-editor, animation, ansi, ascii, retro, sprites, drawing, open-source, commodore-64
- **AI disclosure:** as it is (code and text)
- **Description:** click `<>` (HTML) in the editor, replace everything with `itch-page.html`, save, and read it through once

## 2. Uploads

From https://github.com/grymmjack/DRAW/releases/tag/v3.5.0. About 165 MB each, itch takes 1 GB a file.

| File | Tick | Name shown |
|---|---|---|
| `DRAW-win-x64.zip` | Windows | DRAW 3.5.0 for Windows |
| `DRAW-osx-x64.tar.gz` | macOS | DRAW 3.5.0 for macOS (Apple Silicon) |
| `DRAW-lnx-x64.tar.gz` | Linux | DRAW 3.5.0 for Linux |

Delete the three 1.1.0 links when the new files are up.

Or with butler, itch's upload tool (log in once with `butler login`):

```bash
butler push DRAW-win-x64.zip    grymmjack/draw:windows --userversion 3.5.0
butler push DRAW-osx-x64.tar.gz grymmjack/draw:mac     --userversion 3.5.0
butler push DRAW-lnx-x64.tar.gz grymmjack/draw:linux   --userversion 3.5.0
```

## 3. Pictures (docs/releases/3.5.0)

- **Cover** (630 x 500): `fireworks.gif` moves, `textmode.png` is calmer. itch crops the sides
- **Screenshots**, in this order: `animation.png`, `style-map.png`, `text-art-four.png`, `vector.png`, `3d.png`, `export-c64.png`, `code-layer.png`, `themes.png`
- **Video:** https://youtu.be/AfhSJIxxXZ0 (Get DRAW and start it)

## 4. Devlog post (type: Major update)

**Title:** DRAW 3.5.0: vector and 3D layers, real files for 36 old systems, and a video manual

DRAW has come a long way since 1.1.0, the version you could get here until today.

If you don't know it yet: DRAW is a free, open source editor for pixel art, text art and animation, written in BASIC. Here is some of what is new.

- **Make it yours.** The STYLE MAP shows DRAW as a picture. Click any part and give it a color. There are ten new themes too.
- **Vector layers.** Shapes and text that stay editable, as hard pixels if you want.
- **3D layers.** Load a model, turn it, light it, and get pixel art out. It can make a sheet of eight sides for a game sprite.
- **Layers made of code.** A small BASIC program or a shader draws the layer, and its settings are sliders you can animate.
- **Real files for 36 old systems.** C64, Apple II, Spectrum, NES, Game Boy and more. You see the color clashes before you export.
- **More text art.** Unicode, teletext and RIPscrip beside ANSI, ASCII and PETSCII, and a preview at the speed of an old modem.
- **A video manual.** 154 short films. Claude, an AI, wrote and filmed them by driving the real program.

If you have an older DRAW: unpack the new one into a folder of its own.

Everything new, with pictures: https://github.com/grymmjack/DRAW/releases/tag/v3.5.0
Video manual: https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A

Tell me what you make with it!
