# itch.io, https://grymmjack.itch.io/draw

The page still describes DRAW 1.1.0, and its three downloads are links to that version.

## 1. Edit game > Details

- **Title:** DRAW - pixel art, text art and animation
- **Short description:** Free art editor for pixel art, ANSI and animation. Exports your art as BASIC source code.
- **Classification:** Tool. **Release status:** Released. **Pricing:** as it is (name your own price)
- **Tags** (up to ten): pixel-art, sprites, animation, drawing, retro, ascii, ansi, open-source, commodore-64, sprite-editor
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

**Title:** DRAW 3.5.0: four years of "it doesn't work yet"

Text: `itch-devlog.html`. Dashboard > DRAW > Devlog > new post, click `<>` (HTML), paste, save. Its pictures come from GitHub.
If itch leaves them out, upload them by hand from docs/releases/3.5.0: fireworks.gif, style-map.png, text-art-four.png, export-c64.png, 3d.png.
Attach the three 3.5.0 downloads to the post.
