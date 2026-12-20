'' PLASMA - a classic sine plasma. Its colours move on every 2 seconds
'' (REFRESH EVERY 2), so leave it visible and watch it flow.
'' Its '$UX:INPUT lines make a form in the LAYER PROPERTIES panel: change SPEED,
'' WAVE SIZE, BANDS or the COLORS there and the layer redraws with them.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$UX:INPUT SPEED RANGE 0 4 1 0.1 "SPEED"
'$UX:INPUT WAVES RANGE 25 400 100 5 "WAVE SIZE"
'$UX:INPUT BANDS RANGE 1 6 1 1 "BANDS"
'$UX:INPUT COLORS SELECT RAINBOW|FIRE|ICE|MONO RAINBOW "COLORS"
$Console:Only
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = COMMAND$(1) : IF OUTPUT$ = "" Then OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)) : IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)) : IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS, _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM x AS Long, y AS Long, v AS Single, t AS Single, cx AS Single, cy AS SINGLE
DIM sc AS Single, r AS Integer, g AS Integer, b AS Integer, k AS SINGLE
DIM speed AS Single, waves AS Single, bands AS Single, pal$
' the form's values (LAYER PROPERTIES): DRAW_<NAME>; run by hand, the defaults
speed = 1 : IF LEN(ENVIRON$("DRAW_SPEED")) Then speed = Val(Environ$("DRAW_SPEED"))
waves = 100 : IF LEN(ENVIRON$("DRAW_WAVES")) Then waves = Val(Environ$("DRAW_WAVES"))
IF waves < 1 THEN waves = 1
bands = 1 : IF LEN(ENVIRON$("DRAW_BANDS")) Then bands = Val(Environ$("DRAW_BANDS"))
pal$ = UCASE$(ENVIRON$("DRAW_COLORS")): If pal$ = "" Then pal$ = "RAINBOW"

t = TIMER / 2 * speed
cx = DO_CW& / 2 : cy = DO_CH& / 2
sc = 320 / DO_CW& '(the same waves ON ANY canvas size)
IF DO_CH& * 1.6 < DO_CW& THEN sc = 200 / DO_CH&
sc = sc * 100 / waves
FOR y = 0 TO DO_CH&-1
    FOR x = 0 TO DO_CW&-1
        v = SIN(x * sc / 16 + t) + SIN(y * sc / 11 - t *.7) + SIN((x + y) * sc / 23 + t * 1.3)
        v = v + SIN(SQR((x - cx) ^ 2 + (y - cy) ^ 2) * sc / 9 - t)
        v = v * 3.14159 * bands
        k = (SIN(v) + 1) / 2
        SELECT CASE pal$
            CASE "FIRE": r = 255 * Sqr(k): g = 255 * k ^ 1.6: b = 255 * k ^ 5
            CASE "ICE": r = 255 * k ^ 3: g = 255 * k ^ 1.4: b = 255 * Sqr(k)
            CASE "MONO": r = 255 * k: g = r: b = r
            CASE ELSE
                r = 128 + 127 * SIN(v)
                g = 128 + 127 * SIN(v + 2.094)
                b = 128 + 127 * SIN(v + 4.188)
        END SELECT
        PSET (x, y), _RGB32(r, g, b)
    NEXT x
NEXT y

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
