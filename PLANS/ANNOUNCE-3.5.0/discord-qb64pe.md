# 🏎️ DRAW 3.5.0: your QB64-PE code IS the layer
Write a program, drop it on the canvas, and it's a layer in your picture. Save it in your editor and the layer redraws. This one is complete:
```vb
'$DRAW:LAYER
'$UX:INPUT RAYS RANGE 2 40 12 1 "RAYS"
$CONSOLE:ONLY
DIM w, h, n, x, y
w = VAL(COMMAND$(2)): h = VAL(COMMAND$(3)): n = VAL(ENVIRON$("DRAW_RAYS"))
OUTPUT$ = COMMAND$(1): img& = _NEWIMAGE(w, h, 32): _DEST img&
FOR y = 0 TO h - 1: FOR x = 0 TO w - 1
    IF SIN(_ATAN2(y - h / 2, x - w / 2) * n) > 0 THEN PSET (x, y), _RGB32(255, 200 - y / h * 150, 40)
NEXT: NEXT
_SAVEIMAGE OUTPUT$, img&: SYSTEM 0
```
Save it as `sunburst.draw.bas` and drag it into DRAW. `RAYS` is now a slider, and you can keyframe it. (DRAW compiles it with your own QB64-PE.)

**And the other way, from picture to code**
- 💾 **Export QB64 Project**: each layer becomes a `SUB`, shapes become real `LINE`, `CIRCLE` and `PAINT`
- 👀 **Inspector**: see QB64 statements appear *while* you draw
- ✍️ **DRAW strings**: paint it, get the `DRAW "R26 D10"` string
- 🧙 **Code effects**: your own image filters, in BASIC
- 🕹️ **QuickBASIC**: `BSAVE`, `GET`/`PUT` with masks, palettes, `PAINT` tiles, pop-up text windows

🧰 DRAW's windows are HTML + CSS, drawn from BASIC. Use that in your programs: <https://github.com/grymmjack/QB64_GJ_LIB>
📖 <https://github.com/grymmjack/DRAW/blob/main/docs/MANUAL/23-code-layers.md>
⬇️ <https://github.com/grymmjack/DRAW/releases/tag/v3.5.0>
🎬 Write your own code layer: https://youtu.be/zro9ACZ8Iz8
