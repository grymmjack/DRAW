'' SUNSET - a sky that fades from gold to violet, a banded retro sun and three
'' ranges of hills, each nearer one darker. Change SEED to get other hills.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 320 200
'$DRAW:REFRESH EVERY 2
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

CONST SEED = 1984
DIM x AS LONG, y AS LONG, f AS SINGLE, i AS INTEGER, rng AS INTEGER
DIM sx AS LONG, sy AS LONG, sr AS LONG, band AS LONG
DIM h(0 TO DO_CW&) AS SINGLE, hy AS SINGLE, amp AS SINGLE, ph AS SINGLE
DIM r AS INTEGER, g AS INTEGER, b AS INTEGER

' The form in the LAYER PROPERTIES panel (its values arrive as DRAW_<NAME>; run by
' hand, the defaults below): the sun's height and size, its gaps, how many hills.
'$UX:INPUT SUN RANGE 30 80 62 1 "SUN HEIGHT"
'$UX:INPUT SUNSIZE RANGE 10 40 25 1 "SUN SIZE"
'$UX:INPUT GAPS CHECK TRUE "SUN GAPS"
'$UX:INPUT HILLS RANGE 0 3 3 1 "HILLS"
DIM sunH AS SINGLE, sunS AS SINGLE, gaps AS INTEGER, hills AS INTEGER
sunH = 62: IF LEN(ENVIRON$("DRAW_SUN")) THEN sunH = VAL(ENVIRON$("DRAW_SUN"))
sunS = 25: IF LEN(ENVIRON$("DRAW_SUNSIZE")) THEN sunS = VAL(ENVIRON$("DRAW_SUNSIZE"))
gaps = -1: IF LEN(ENVIRON$("DRAW_GAPS")) THEN gaps = VAL(ENVIRON$("DRAW_GAPS"))
hills = 3: IF LEN(ENVIRON$("DRAW_HILLS")) THEN hills = VAL(ENVIRON$("DRAW_HILLS"))

' sky: gold at the horizon, violet at the top
FOR y = 0 TO DO_CH& - 1
    f = y / DO_CH&
    LINE (0, y)-(DO_CW& - 1, y), _RGB32(70 + 185 * f, 30 + 140 * f ^ 2, 110 - 40 * f)
NEXT y

' the sun, its lower half cut by widening gaps
sx = DO_CW& / 2: sy = DO_CH& * sunH / 100: sr = DO_CH& * sunS / 100
FOR y = sy - sr TO sy + sr
    f = (y - (sy - sr)) / (2 * sr)
    x = SQR(ABS(sr * sr - (y - sy) ^ 2))
    band = (y - sy)
    IF gaps _ANDALSO band > 0 _ANDALSO (band MOD 8) < band \ 10 + 1 THEN _CONTINUE
    LINE (sx - x, y)-(sx + x, y), _RGB32(255, 230 - 120 * f, 90 - 60 * f)
NEXT y

' three ranges of hills: sums of sines, each nearer one lower and darker
RANDOMIZE USING SEED
FOR rng = 1 TO hills
    hy = DO_CH& * (.55 + rng * .1)
    amp = DO_CH& * (.12 - rng * .025)
    FOR x = 0 TO DO_CW&: h(x) = 0: NEXT x
    FOR i = 1 TO 4
        ph = RND * 6.28
        f = (RND * 2 + i) * 6.28 / DO_CW&
        FOR x = 0 TO DO_CW&: h(x) = h(x) + SIN(x * f + ph) / i: NEXT x
    NEXT i
    r = 120 - rng * 35: g = 40 - rng * 10: b = 110 - rng * 25
    FOR x = 0 TO DO_CW& - 1
        LINE (x, hy - h(x) * amp)-(x, DO_CH& - 1), _RGB32(r, g, b)
    NEXT x
NEXT rng

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
