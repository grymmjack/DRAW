# Shaders in DRAW

<!-- films: 9.07 -->
<a href="https://youtu.be/e7fGZaIeqNc" title="Shader layers, backgrounds that move"><img src="../../docs/MANUAL/images/youtube.png" alt="Video" height="14"></a>&nbsp;[Shader layers, backgrounds that move](https://youtu.be/e7fGZaIeqNc)
<!-- /films -->

A shader is a small GLSL program that the graphics card runs once for every pixel. DRAW uses fragment
shaders (GLSL 1.20) in two places:

    a shader layer    LAYER > NEW LAYER OF KIND > NEW SHADER LAYER: the shader draws the layer
    a live effect     EFFECTS > LIVE EFFECTS...: the shader changes a layer's picture

The full GLSL language, function by function:

    https://registry.khronos.org/OpenGL-Refpages/gl4/index.php    (each page lists its versions: 1.20)
    https://registry.khronos.org/OpenGL/specs/gl/GLSLangSpec.1.20.pdf

## A whole shader

    uniform vec3  INK;   //$INPUT value=#FFD040 label="INK"
    uniform float SIZE;  //$INPUT min=2 max=64 value=16 step=1 label="SIZE" title="How wide a square is"
    uniform vec2  AT;    //$INPUT value=0.5,0.5 label="CENTER"

    void main() {
        vec2 p = floor((vUv - AT) * uResolution / SIZE);
        gl_FragColor = vec4(INK, mod(p.x + p.y, 2.0));
    }

`gl_FragColor` is this pixel's color: red, green, blue and how solid it is, each 0.0 to 1.0.

## Settings: //$INPUT

`//$INPUT` behind a `uniform` makes a control in LAYER PROPERTIES:

    float, int                 a slider: min= max= step= value=
    int with choices="A,B"     a list (0, 1 ...)
    bool                       a checkbox
    vec3, vec4                 a color: value=#RRGGBB
    vec2                       a point on the canvas, 0 to 1 across and up
    sampler2D                  another layer. For MAP, "uniform int MAPSet;" is 1 when one is picked

`label=` is its name, `title=` its tooltip.

The AA checkbox (soft edges) is DRAW's own: it draws the shader at sixteen places in each pixel. A line
`//$ANTIALIAS OFF` in the file takes the checkbox away (blurs, pixel effects). `//$ANTIALIAS OWN` keeps it, and
the shader makes the soft edges itself: `DRAW_AA` is 1 while the box is on.

## What DRAW gives every shader

    vUv                        this pixel's place, 0 to 1. y goes up
    uResolution                the size in pixels
    uTime, uFrame              seconds, and the frame (from 0)
    uLayer                     an effect: the picture so far. A shader layer: what is under it
    uCanvas                    everything under the layer
    uPalette, uPaletteSize     the document's palette, one pixel a color
    uMouse                     the pointer: x, y, left and right button

    texture2D(uLayer, vUv)                          the picture's color here
    texture2D(uLayer, vUv + vec2(1.0, 0.0) / uResolution)      ... one pixel to the right

## Functions used most

    mix(a, b, t)               from a to b by t (0 to 1)
    clamp(x, lo, hi)           x kept between lo and hi
    step(edge, x)              0 below edge, 1 from it on
    smoothstep(a, b, x)        0 to 1 between a and b, softly
    fract(x), floor(x)         the part after the point, the part before it
    mod(x, n)                  x over and over from 0 to n
    length(v), distance(a, b)  how long, how far
    sin, cos, atan(y, x)       angles, in radians
    dot(a, b)                  two directions or colors multiplied and added up

## Your own

Put a .frag file in the SHADERS folder of DRAW's data folder (command palette: Shader: Open the Shaders
Folder), or open one with Ctrl+O. EDIT opens it in your text editor, and DRAW draws it again on every
save. A mistake is shown with its line, and the last good picture stays.

One-pass shaders from ShaderToy (mainImage, iTime, iResolution, iChannel0) run as they are. Check their
license before you share them.

## These files

GENERATE is for shader layers, FILTER and STYLE are live effects. All of them were written for DRAW and
are under its license (MIT, (c) 2026 grymmjack).
