'' PLASMA - a classic sine plasma. Its colours move on every 2 seconds
'' (REFRESH EVERY 2), so leave it visible and watch it flow.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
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

DIM x AS LONG, y AS LONG, v AS SINGLE, t AS SINGLE, cx AS SINGLE, cy AS SINGLE
DIM sc AS SINGLE, r AS INTEGER, g AS INTEGER, b AS INTEGER
t = TIMER / 2
cx = DO_CW& / 2: cy = DO_CH& / 2
sc = 320 / DO_CW& ' (the same waves on any canvas size)
IF DO_CH& * 1.6 < DO_CW& THEN sc = 200 / DO_CH&
FOR y = 0 TO DO_CH& - 1
    FOR x = 0 TO DO_CW& - 1
        v = SIN(x * sc / 16 + t) + SIN(y * sc / 11 - t * .7) + SIN((x + y) * sc / 23 + t * 1.3)
        v = v + SIN(SQR((x - cx) ^ 2 + (y - cy) ^ 2) * sc / 9 - t)
        r = 128 + 127 * SIN(v * 3.14159)
        g = 128 + 127 * SIN(v * 3.14159 + 2.094)
        b = 128 + 127 * SIN(v * 3.14159 + 4.188)
        PSET (x, y), _RGB32(r, g, b)
    NEXT x
NEXT y

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
