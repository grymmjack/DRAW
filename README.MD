DRAW by Rick Christy <grymmjack@gmail.com>
==========================================

![DRAW](DEV/DRAW-logo-hd.png)

DRAW is an art editor written in [QB64-PE](https://github.com/QB64-Phoenix-Edition/QB64pe) that can export
images as source code. It is made for pixel art, text art and animation, and runs on Windows, Linux and macOS.
It is free and open source (MIT).

Inspired by Dazzle Draw, Deluxe Paint, Grafx2, Inkscape, The GIMP, and yes... Photoshop.

[**Download**](https://github.com/grymmjack/DRAW/releases/latest) ·
[**Manual**](docs/MANUAL.md) ·
[**Video manual**](docs/MANUAL/29-video-manual.md) ·
[**Shortcuts**](SHORTCUTS.md) ·
[**Interactive cheatsheet**](https://grymmjack.github.io/DRAW/cheatsheet.html) ·
[**What changed**](CHANGELOG.md)

![DRAW 3.5.0 in the Scene workspace: the X-sheet with its sound tracks above a carnival scene, with the Animation, Preview and Layers panels](docs/releases/3.5.0/animation.png)

The last release is **3.5.1**: 3.5.0 ([everything that is new in it](CHANGELOG.md#350)) with two-finger panning and pinch to zoom on a Mac, and fixes for small laptop screens ([the list](CHANGELOG.md#351)).

## New in 3.5.0

| | |
|---|---|
| <a href="docs/releases/3.5.0/style-map.png"><img src="docs/releases/3.5.0/style-map.png" alt="The STYLE MAP in the theme SYNTHWAVE: DRAW as a picture, its parts by name, and the colors of the part you clicked" width="420"></a> | **Make it yours.** The STYLE MAP shows DRAW as a picture: click any part and give it a color. Ten new themes, looks you can save and share, and a picture for every button of your own toolbars. [Ch. 12](docs/MANUAL/12-settings.md#your-own-colors-and-looks-the-style-map) |
| <a href="docs/releases/3.5.0/vector.png"><img src="docs/releases/3.5.0/vector.png" alt="A sunset made of vector shapes, in a walkthrough with a speech bubble" width="420"></a> | **Vector layers.** Shapes and text that stay editable, with nodes, strokes, gradients and patterns, as hard pixels or smooth. SVG and PDF, in and out. [Ch. 25](docs/MANUAL/25-vector-layers.md)<br><br>**Walkthroughs.** This picture is a moment of one: DRAW records its own window, with keys, speech bubbles and zooms, and saves it as a video. [Ch. 17](docs/MANUAL/17-history.md#walkthroughs-recording-the-whole-window) |
| <a href="docs/releases/3.5.0/code-layer.png"><img src="docs/releases/3.5.0/code-layer.png" alt="Fireworks over a pixel art castle, drawn by a code layer with its settings beside it" width="420"></a> | **Layers made of code.** A QB64-PE program draws the layer, and its settings are sliders in a panel. Shaders and live effects work the same way, and every setting can change over the frames. [Ch. 23](docs/MANUAL/23-code-layers.md), [Ch. 26](docs/MANUAL/26-shaders-live-effects.md) |
| <a href="docs/releases/3.5.0/3d.png"><img src="docs/releases/3.5.0/3d.png" alt="A 3D spaceship on a 3D layer, with handles and a light" width="420"></a> | **3D layers.** Move, turn and light a model, and it comes out as pixel art, from eight sides if you like. [Ch. 25](docs/MANUAL/25-vector-layers.md#3d-layers) |
| <a href="docs/releases/3.5.0/export-c64.png"><img src="docs/releases/3.5.0/export-c64.png" alt="The EXPORT window: a picture for the C=64, before and after" width="420"></a> | **Real files for 36 old systems.** EXPORT shows what the machine will show and marks the color clashes first. DRAW opens those files too. [Ch. 27](docs/MANUAL/27-export-machine-formats.md) |
| <a href="docs/releases/3.5.0/textmode.png"><img src="docs/releases/3.5.0/textmode.png" alt="ANSI art in the TEXTMODE workspace" width="420"></a> | **More text art.** UNICODE layers in 24-bit color, teletext, RIPscrip and sixel beside ANSI, ASCII and PETSCII, and a modem preview that plays them at the speed of an old modem. [Ch. 7](docs/MANUAL/07-text.md) |

Also new: eight retouch tools, a new window for every effect with before and after, guides, slices, sharp zoom, and
close to 100 fixes.

## Watch it

Short films of DRAW at work, on YouTube, from the first start to the finer tricks. [All of them, film by film](docs/MANUAL/29-video-manual.md).

<!-- films: grid -->
<table>
<tr>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLBg0Wa1dzw5A"><img src="docs/MANUAL/images/playlist-all.jpg" alt="Playlist" width="200"><br>Claude's own DRAW Video Manual</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLBYvy-MhhJy0"><img src="docs/MANUAL/images/playlist-1.jpg" alt="Playlist" width="200"><br>DRAW Basics</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLLKJWRBbI6b0"><img src="docs/MANUAL/images/playlist-2.jpg" alt="Playlist" width="200"><br>DRAW in detail 2: Drawing</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLJ0r4EPxWRj8"><img src="docs/MANUAL/images/playlist-3.jpg" alt="Playlist" width="200"><br>DRAW in detail 3: Color and effects</a></td>
</tr>
<tr>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLMPCWAELh23Y"><img src="docs/MANUAL/images/playlist-4.jpg" alt="Playlist" width="200"><br>DRAW in detail 4: Layers and selections</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLRGqrXK0_sLA"><img src="docs/MANUAL/images/playlist-5.jpg" alt="Playlist" width="200"><br>DRAW in detail 5: Brushes</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLcygtvRrin_A"><img src="docs/MANUAL/images/playlist-6.jpg" alt="Playlist" width="200"><br>DRAW in detail 6: Text and text art</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLK6EDveUF2NE"><img src="docs/MANUAL/images/playlist-7.jpg" alt="Playlist" width="200"><br>DRAW in detail 7: Animation</a></td>
</tr>
<tr>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLWO1T0_wAWb8"><img src="docs/MANUAL/images/playlist-8.jpg" alt="Playlist" width="200"><br>DRAW in detail 8: Vector</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLXrYICT3E7UM"><img src="docs/MANUAL/images/playlist-9.jpg" alt="Playlist" width="200"><br>DRAW in detail 9: Code, shaders and 3D</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLAn40ETx9rKA"><img src="docs/MANUAL/images/playlist-10.jpg" alt="Playlist" width="200"><br>DRAW in detail 10: Files and old computers</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLHDy5DMRFJAI"><img src="docs/MANUAL/images/playlist-11.jpg" alt="Playlist" width="200"><br>DRAW in detail 11: Make DRAW yours</a></td>
</tr>
<tr>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLE_0KQurPwxQ"><img src="docs/MANUAL/images/playlist-12.jpg" alt="Playlist" width="200"><br>DRAW in detail 12: Style DRAW</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLGpyg563mt7g"><img src="docs/MANUAL/images/playlist-13.jpg" alt="Playlist" width="200"><br>DRAW in detail 13: Make your own theme</a></td>
<td width="25%" align="center" valign="top"><a href="https://www.youtube.com/playlist?list=PLWoV6m7eQpro"><img src="docs/MANUAL/images/playlist-14.jpg" alt="Playlist" width="200"><br>DRAW in detail 14: UX for your own programs</a></td>
</tr>
</table>
<!-- /films -->

## What it does

The red buttons play the films about it.

| | |
|---|---|
| **Draw** | Brush, dot, line, rectangle, ellipse, polygon, bezier, spray, fill, eraser, and ten smart shapes from stars to 3D dice and 3D text. Pixel perfect lines, anti-aliasing when you want it, stroke smoothing and tablet pressure. Eight retouch tools, with clone and heal. [Ch. 2](docs/MANUAL/02-drawing-fundamentals.md) <!-- films: icon 2 --><a href="https://www.youtube.com/playlist?list=PLLKJWRBbI6b0" title="DRAW in detail 2: Drawing"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Color** | 67 palettes built in and more from Lospec, swatches (`.aco` `.gpl` `.act` `.ase` ...), palette operations, pigment mixing, a 3D color space, and color cycling. [Ch. 3](docs/MANUAL/03-color-palette.md) <!-- films: icon 3 --><a href="https://www.youtube.com/playlist?list=PLJ0r4EPxWRj8" title="DRAW in detail 3: Color and effects"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Layers** | Up to 256, with 19 blend modes, groups and symbols. [Ch. 4](docs/MANUAL/04-layers.md) <!-- films: icon 4 --><a href="https://www.youtube.com/playlist?list=PLMPCWAELh23Y" title="DRAW in detail 4: Layers and selections"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Select, transform, adjust** | Rectangle, freehand, polygon and ellipse selections, a magic wand; scale, rotate, shear, distort, perspective; adjustments and effects with a preview. [Ch. 5](docs/MANUAL/05-selection-clipboard.md), [Ch. 6](docs/MANUAL/06-transforms-adjustments.md) <!-- films: icon 4 --><a href="https://www.youtube.com/playlist?list=PLMPCWAELh23Y" title="DRAW in detail 4: Layers and selections"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Text and text art** | Text layers that stay editable, with TrueType, bitmap, color bitmap and TheDraw fonts. TEXTMODE layers for ANSI, ASCII, PETSCII, Unicode and teletext, and a converter that turns a picture into text art. [Ch. 7](docs/MANUAL/07-text.md) <!-- films: icon 6 --><a href="https://www.youtube.com/playlist?list=PLcygtvRrin_A" title="DRAW in detail 6: Text and text art"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Brushes** | Any selection is a brush. A drawer with 96 bins each for brushes, gradients and patterns. 196 MyPaint brushes. [Ch. 9](docs/MANUAL/09-brushes-drawer.md) <!-- films: icon 5 --><a href="https://www.youtube.com/playlist?list=PLRGqrXK0_sLA" title="DRAW in detail 5: Brushes"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Animate** | Frames on a sprite sheet, onion skin, brushes that are animated themselves, an X-sheet with keyframe lanes, tags and sound. GIF, APNG, PNG sequence, sprite sheet + JSON, or a QB64 program. [Ch. 28](docs/MANUAL/28-animation.md) <!-- films: icon 7 --><a href="https://www.youtube.com/playlist?list=PLK6EDveUF2NE" title="DRAW in detail 7: Animation"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Vector, RIP, teletext, 3D** | Objects that stay editable, with SVG and PDF; RIPscrip and teletext pages; 3D models as a layer. [Ch. 25](docs/MANUAL/25-vector-layers.md) <!-- films: icon 8 --><a href="https://www.youtube.com/playlist?list=PLWO1T0_wAWb8" title="DRAW in detail 8: Vector"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Layers made of code** | A layer drawn by a QB64-PE program you write, by a DRAW string, or by a shader. Live effects leave the pixels alone. [Ch. 23](docs/MANUAL/23-code-layers.md), [Ch. 26](docs/MANUAL/26-shaders-live-effects.md) <!-- films: icon 9 --><a href="https://www.youtube.com/playlist?list=PLXrYICT3E7UM" title="DRAW in detail 9: Code, shaders and 3D"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Old machines** | Set-ups for old computers and consoles, their color rules checked while you draw, and export to their own files, disks and ROMs: Apple ][, C=64, Spectrum, Atari ST, MSX, NES, Game Boy and many more. [Ch. 27](docs/MANUAL/27-export-machine-formats.md) <!-- films: icon 10 --><a href="https://www.youtube.com/playlist?list=PLAn40ETx9rKA" title="DRAW in detail 10: Files and old computers"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Aids** | Four kinds of grid, symmetry up to 8 ways, snapping, smart guides, tile mode, reference image, a pixel art analyzer. [Ch. 8](docs/MANUAL/08-grid-symmetry.md), [Ch. 11](docs/MANUAL/11-canvas-view.md), [Ch. 14](docs/MANUAL/14-analyzer.md) <!-- films: icon 2 --><a href="https://www.youtube.com/playlist?list=PLLKJWRBbI6b0" title="DRAW in detail 2: Drawing"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Your own way** | Workspaces (Deluxe Paint, Grafx2 and Photoshop layouts among them), panels you can dock or float, your own toolbars and keys. Twelve themes, and the STYLE MAP to color any part yourself. Screen capture with annotate tools. [Ch. 12](docs/MANUAL/12-settings.md), [Ch. 22](docs/MANUAL/22-workspaces-capture.md) <!-- films: icon 11 12 --><a href="https://www.youtube.com/playlist?list=PLHDy5DMRFJAI" title="DRAW in detail 11: Make DRAW yours"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a> <a href="https://www.youtube.com/playlist?list=PLE_0KQurPwxQ" title="DRAW in detail 12: Style DRAW"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **History** | An undo history you can step through, actions you record and play back, and recordings of how a picture was made, as a video too. Walkthroughs record the whole window, with speech bubbles and zooms. [Ch. 17](docs/MANUAL/17-history.md) <!-- films: film 09 11.10 11.11 --><a href="https://youtu.be/C8JqdZ_7TWg" title="Undo and the history"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a> <a href="https://youtu.be/NQjJIHIC2OM" title="Your drawing as code"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a> <a href="https://youtu.be/OE8hIXghJss" title="Time-lapse of your picture"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **Music** | It plays tracker modules and MIDI while you draw. [Ch. 13](docs/MANUAL/13-audio.md) <!-- films: film 11.08 --><a href="https://youtu.be/bzyglW9KMn0" title="Music and sounds"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |
| **AI, if you want it** | Off by default. It runs an image generator you set up yourself. [Ch. 21](docs/MANUAL/21-ai-generation.md) <!-- films: film 11.15 --><a href="https://youtu.be/YP9safNkHm4" title="AI pictures, only if you want"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a><!-- /films --> |

## Files

DRAW's own `.draw` file is a PNG with the layers inside, so any picture viewer shows it. It also opens Aseprite,
Photoshop (`.psd`), Deluxe Paint (`.lbm`), GIF, text art, RIP, teletext, sixel, QuickBASIC `BSAVE` files, the files
of the old machines, and the usual pictures.

The export to QB64 writes a program that draws your picture, or plays your animation. Everything it reads and
writes: [Ch. 10](docs/MANUAL/10-file-io.md).

## Install

<!-- films: 02 -->
<a href="https://youtu.be/AfhSJIxxXZ0" title="Get DRAW and start it"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Get DRAW and start it](https://youtu.be/AfhSJIxxXZ0)
<!-- /films -->

Download the archive for your system from
[Releases](https://github.com/grymmjack/DRAW/releases/latest) and unpack it. Nothing else to install.
Keep the folder together: DRAW needs the `ASSETS` folder beside it.

| System | Archive | Start it |
|---|---|---|
| Windows | `DRAW-win-x64.zip` | `DRAW.exe`. If SmartScreen stops it: **More info**, **Run anyway** |
| Linux (glibc 2.39 or newer: Ubuntu 24.04, Debian 13, Mint 22) | `DRAW-lnx-x64.tar.gz` | `./DRAW` |
| macOS (Apple Silicon) | `DRAW-osx-x64.tar.gz` | See [the notes for Mac users](INSTALL/MAC-USERS-README.md) first |

Saving a video of a recording works by itself as `.mp4` on Windows and macOS. For `.webm`, and for any video on
Linux, install [ffmpeg](https://ffmpeg.org).

These scripts are optional:

- **Windows**: `INSTALL\install-windows.cmd` opens `.draw` files with DRAW and adds a Start Menu entry.
  It does not need administrator rights. `/uninstall` takes it away.
- **Linux**: `INSTALL/install-linux.sh` does the same with a desktop entry and icons. `--uninstall` takes it away.
- **macOS**: `INSTALL/install-mac.command` downloads the last release into `~/Applications/DRAW/`.
  `--uninstall` takes it away.

## First steps

<!-- films: 03 04 24 -->
<a href="https://youtu.be/aUo_pAuONa4" title="A tour of the window"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[A tour of the window](https://youtu.be/aUo_pAuONa4) · <a href="https://youtu.be/c7o8owWmRuo" title="Brush, Dot and Freehand"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Brush, Dot and Freehand](https://youtu.be/c7o8owWmRuo) · <a href="https://youtu.be/UrGVeuaHuDw" title="Find any command"><img src="docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Find any command](https://youtu.be/UrGVeuaHuDw)
<!-- /films -->

| Key | |
|---|---|
| `?` | Find any command by name. It shows the key too |
| `B` `D` `L` `R` `C` `F` `E` `T` | Brush, dot, line, rectangle, ellipse, fill, eraser, text |
| Left / right button | Draw with the foreground / background color |
| `X` | Swap the two colors |
| `[` `]` | Brush size |
| `Alt`+click | Pick a color, while you hold a drawing tool |
| Wheel · `Space`+drag | Zoom · pan |
| `Ctrl+Z` / `Ctrl+Y` | Undo / redo |
| `Ctrl+N` · `Ctrl+O` · `Alt+O` | New · open an image · open a project |
| `Ctrl+S` · `Alt+Shift+E` | Save · export |
| `F11` | Hide everything but the picture |

All of them: [SHORTCUTS.md](SHORTCUTS.md). Change them in **EDIT > CUSTOMIZE CONTROLS**.

## Command line

```bash
DRAW picture.draw                       # open a file
DRAW --new c64-petscii                  # a new picture for an old machine, no dialog
DRAW --workspace annotate shot.png      # start in a workspace
DRAW --capture                          # grab the screen and annotate it
DRAW art.draw --export art.gif          # convert and exit, without a window
DRAW --option TOOLTIPS_DISABLED=TRUE    # change a setting for this run only
DRAW --help                             # everything else
DRAW --options-list                     # every setting, its default and what it does
```

The program is `DRAW` in the Linux and macOS archives, `DRAW.exe` on Windows, and `DRAW.run` when you build it on
Linux or macOS.

The settings are a text file, `DRAW.cfg`, in your own config folder: `DRAW --cfg` prints where, `DRAW --dirs` prints
every folder it uses. `--config FILE` uses another one, `--portable` keeps everything beside the program, and
`--reset-defaults` starts over.

## Build it

You need QB64-PE 4.8.0 or newer (releases are built with 4.8.1).

```bash
git clone --recursive https://github.com/grymmjack/DRAW.git
cd DRAW
make QB64PE=/path/to/qb64pe     # makes DRAW.run, or DRAW.exe on Windows
```

Without `QB64PE=`, `make` looks in `~/git/qb64pe`. `make run` builds and starts it. `--recursive` matters: a
library DRAW needs is a submodule.

How the code is laid out, for contributors (and their AI assistants): [CLAUDE.md](CLAUDE.md) and
[.claude/instructions/](.claude/instructions/).

## Help

- [The manual](docs/MANUAL.md), the [video manual](docs/MANUAL/29-video-manual.md), and [samples](SAMPLES/) to open and take apart
- Something is broken or missing: [open an issue](https://github.com/grymmjack/DRAW/issues). After an error DRAW
  writes a report; **HELP > CRASH LOGS FOLDER** opens it.

## License

MIT, see [LICENSE](LICENSE). Pictures, brushes and fonts by others keep the terms written beside them.
