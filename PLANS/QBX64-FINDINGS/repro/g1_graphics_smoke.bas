' Graphics smoke test: one tile per primitive DRAW builds its UI from.
' Every tile should show its colour/text; runs ~6 s then exits.
' Needs g1_icon.png and g1_font.ttf beside it.
OPTION _EXPLICIT
SCREEN _NEWIMAGE(640, 360, 32)
_TITLE "g1_graphics_smoke"

DIM soft AS LONG, icon AS LONG, f AS LONG, t AS DOUBLE, half AS LONG

CLS , _RGB32(48, 48, 48)

' 1. LINE BF straight to the screen
LINE (10, 10)-(110, 60), _RGB32(255, 0, 0), BF
_PRINTSTRING (10, 64), "1 LINE BF"

' 2. software image filled, then _PUTIMAGE 1:1
soft = _NEWIMAGE(100, 50, 32)
_DEST soft: CLS , _RGB32(0, 200, 0): _DEST 0
_PUTIMAGE (130, 10), soft
_PRINTSTRING (130, 64), "2 _PUTIMAGE"

' 3. same image scaled 2x
_PUTIMAGE (250, 10)-(449, 109), soft
_PRINTSTRING (250, 112), "3 scaled"

' 4. PNG from disk
icon = _LOADIMAGE("g1_icon.png", 32)
IF icon < -1 THEN _PUTIMAGE (470, 10)-(533, 73), icon
_PRINTSTRING (470, 76), "4 _LOADIMAGE" + STR$(icon < -1)

' 5. half-transparent blue over the red box (alpha blend)
half = _NEWIMAGE(60, 30, 32)
_DEST half: CLS , _RGBA32(0, 0, 255, 128): _DEST 0
_PUTIMAGE (60, 20), half

' 6. text: default font, TTF via _PRINTSTRING, TTF via _UPRINTSTRING
COLOR _RGB32(255, 255, 0), _RGBA32(0, 0, 0, 0)
_PRINTSTRING (10, 150), "6a _PRINTSTRING default font"
f = _LOADFONT("g1_font.ttf", 16)
IF f > 0 THEN
    _FONT f
    _PRINTSTRING (10, 180), "6b TTF _PRINTSTRING"
    _UPRINTSTRING (10, 210), "6c TTF _UPRINTSTRING"
    _FONT 16
END IF
_PRINTSTRING (10, 240), "font handle:" + STR$(f)

' 7. PSET row
DIM x AS INTEGER
FOR x = 0 TO 199: PSET (10 + x, 280), _RGB32(0, 255, 255): NEXT
_PRINTSTRING (10, 286), "7 PSET"

_DISPLAY
t = TIMER
DO: _LIMIT 30: _DISPLAY: LOOP UNTIL TIMER - t > 6 OR TIMER < t
SYSTEM
