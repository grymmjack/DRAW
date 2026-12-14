'' STARFIELD - a night sky of twinkling stars on a transparent layer: put it
'' over your own sky. REFRESH CACHE (or the layer's code button) re-twinkles.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM n AS LONG, i AS LONG, x AS LONG, y AS LONG, k AS INTEGER, a AS INTEGER
DIM tint AS INTEGER, r AS INTEGER, g AS INTEGER, b AS INTEGER
_DONTBLEND ' (alpha as written: the stars stay see-through on any layer below)
RANDOMIZE TIMER
n = DO_CW& * DO_CH& \ 90 ' (as many stars per pixel on any canvas)
FOR i = 1 TO n
    x = INT(RND * DO_CW&): y = INT(RND * DO_CH&)
    tint = INT(RND * 5)
    r = 255: g = 255: b = 255
    IF tint = 0 THEN r = 170: g = 200 ' blue-white
    IF tint = 1 THEN b = 190 ' warm
    a = 60 + INT(RND * 196)
    PSET (x, y), _RGBA32(r, g, b, a)
    IF RND < .04 THEN ' a bright one: a little cross of light
        FOR k = 1 TO 2
            a = 160 \ k
            PSET (x - k, y), _RGBA32(r, g, b, a): PSET (x + k, y), _RGBA32(r, g, b, a)
            PSET (x, y - k), _RGBA32(r, g, b, a): PSET (x, y + k), _RGBA32(r, g, b, a)
        NEXT k
        PSET (x, y), _RGBA32(255, 255, 255, 255)
    END IF
NEXT i

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
