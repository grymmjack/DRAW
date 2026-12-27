# Chapter 26 — ✨ Shaders and Live Effects

> 🎯 **Goal:** Put a shadow, a glow or an old-television look on a layer without changing its
> pixels, and use small graphics programs (shaders) as layers.

Both need a graphics card driver with OpenGL 2.1, which nearly every computer has.

## Contents

- [Live effects](#live-effects)
- [The effects that come with DRAW](#the-effects-that-come-with-draw)
- [Styles](#styles)
- [Shader layers](#shader-layers)
- [Writing a shader](#writing-a-shader)
- [From the command line](#from-the-command-line)
- [Good to know](#good-to-know)

## Live effects

A **live effect** changes how a layer looks. The pixels underneath stay as they are: keep painting, or keep typing on a text layer, and the effect follows.

1. Pick a layer, or a group.
2. **Effects → ADD LIVE EFFECT...** The LAYER PROPERTIES panel shows the layer's effects.
3. Choose one from **ADD**. Its settings appear below.

A layer with effects has an **fx** badge in the layer panel. Click it to open the effects, `Shift`+click it to turn them all off or on.

| Control | |
|---|---|
| The list | A lane for every effect, the last one at the top. Click a name to see that effect's own settings below |
| The box | An eye: the effect shows. Empty: it is off for now |
| **MIX** (the slider) | How much of it, in percent. The mouse wheel works over it |
| **BLEND** (the dropdown) | How it goes over the picture it was made from. The wheel works here too |
| The three lines on the left | Drag them to change the order. A stroke and then a shadow gives the stroke a shadow too |
| Right-click a lane | **UP**, **DOWN**, **COPY**, **DELETE** |
| **APPLY** | Make the effects the layer's own pixels (one undo) |
| **TO NEW LAYER** | A new layer with what shows. The old one stays, hidden |
| **SAVE STYLE...** | Keep all of them for other layers |
| **COPY ALL** / **PASTE ALL** | Take them to another layer |

With the pointer over the list, `Alt+Up` / `Alt+Down` move the picked effect and `Del` takes it off. Each of these is one undo.

Effects on a **group** work on the group as one picture, so a shadow falls from the whole group.

Merging a layer applies its effects first.

[Code effects](23-code-layers.md) can be used the same way. They are in the ADD list, and **SETTINGS...** opens their window.

## The effects that come with DRAW

| | |
|---|---|
| **STYLE** | DROP SHADOW, INNER SHADOW, LONG SHADOW, OUTER GLOW, INNER GLOW, STROKE, BEVEL, COLOR OVERLAY, GRADIENT OVERLAY, GLASS, REFLECTION |
| **FILTER** | BLUR, SHARPEN, PIXELATE, POSTERIZE, SNAP TO PALETTE, HUE SATURATION, GRADIENT MAP, INVERT, HALFTONE, EDGES, EMBOSS, GRAIN, VIGNETTE, WAVE, SWIRL, RIPPLE, KALEIDOSCOPE, MIRROR, DISPLACE, MASK, DISSOLVE, CHROMATIC, GLITCH, HOLOGRAM, CRT, OLD SCREEN |

**SNAP TO PALETTE** as the last effect keeps soft shadows and glows inside the document's colors.

## Styles

A **style** is a saved set of effects. DRAW has NEON SIGN, STICKER, GAME TITLE, OLD TELEVISION and PALETTE GLOW. Yours are in the ADD list under SAVED STYLES.

## Shader layers

**Layer → NEW SHADER LAYER** makes a layer that a shader draws: PLASMA, CLOUDS, STARFIELD, FIRE, RASTER BARS, TUNNEL, WATER, SYNTH GRID and others. Pick which one in LAYER PROPERTIES and change its settings there.

- A setting that is a place (a center, a light) has a cross on the canvas. Drag it.
- **LIVE** runs the shader while you work. In a document with frames each frame has its own time instead, so an export moves.
- Settings can have keys on the X-sheet, like those of a [code layer](23-code-layers.md).
- A filter used as a shader layer changes everything under it.

**Layer → RASTERIZE CODE LAYER** makes it ordinary pixels.

## Writing a shader

Put a `.frag` file in the shaders folder (command palette: **Shader: Open the Shaders Folder**), or open one with `Ctrl+O`. **EDIT SOURCE** on a shader layer opens it in your text editor. DRAW draws it again on every save. A mistake is shown with its line, and the last good picture stays.

```glsl
uniform vec3  INK;   //$INPUT value=#FFD040 label="INK"
uniform float SIZE;  //$INPUT min=2 max=64 value=16 step=1 label="SIZE" title="How wide a square is"
uniform vec2  AT;    //$INPUT value=0.5,0.5 label="CENTER"

void main() {
    vec2 p = floor((vUv - AT) * uResolution / SIZE);
    gl_FragColor = vec4(INK, mod(p.x + p.y, 2.0));
}
```

`//$INPUT` after a `uniform` makes a control:

| Type | Control |
|---|---|
| `float`, `int` | a slider: `min=` `max=` `step=` `value=` |
| `int` with `choices="ONE,TWO"` | a list (0, 1 ...) |
| `bool` | a checkbox |
| `vec3`, `vec4` | a color: `value=#RRGGBB` |
| `vec2` | a point on the canvas, 0 to 1 across and up |
| `sampler2D` | another layer. For `MAP`, `uniform int MAPSet;` is 1 when one is picked |

What DRAW gives every shader:

| Name | |
|---|---|
| `vUv` | this pixel's place, 0 to 1; `y` goes up |
| `uResolution` | the size in pixels |
| `uTime`, `uFrame` | seconds, and the frame (from 0) |
| `uLayer` | an effect: the picture so far. A shader layer: what is under it |
| `uCanvas` | everything under the layer |
| `uPalette`, `uPaletteSize` | the document's palette, one pixel a color |
| `uMouse` | the pointer: x, y, left and right button |

Shaders from ShaderToy that use one pass (`mainImage`, `iTime`, `iResolution`, `iChannel0`) run as they are. Check their license before you share them.

To read any shader or effect without opening it, use **View > INSPECTOR** ([chapter 17](17-history.md)). Its DOCUMENTATION button lists what DRAW gives a shader, with a link to the GLSL reference.

## From the command line

```bash
DRAW art.png --effect STROKE --effect-set COLOR=#FFFFFF --effect "DROP SHADOW" --export out.png
DRAW --new vga --shader PLASMA --shader-set TIME=2.5 --export plasma.png
```

`--effect` takes an effect, a style, a code effect or a `.frag` file, as often as you like. `--effect-set` changes the last one: `MIX=`, `BLEND=` or one of its settings.

## Good to know

- Effects are part of the picture in every export and in Save As.
- On a computer without a usable graphics driver a `.draw` file shows the effects as they were saved, and the panel says **SHOWN AS SAVED**.
- An older DRAW shows the layer without its effects.
- An effect can go past the layer's edge, but not past the canvas.

---

See also: [Chapter 4 — Layers](04-layers.md) · [Chapter 23 — Code Layers](23-code-layers.md) · [Shortcuts](../../SHORTCUTS.md)

➡️ Next: [Chapter 27 — EXPORT and the Machine Formats](27-export-machine-formats.md)
