'' LEARN 06 - PIXELS: drawing every pixel, slow and fast.
''
'' PSET is fine for a few thousand pixels. For a whole picture, write the image's
'' memory directly with _MEM: one _MEMPUT per pixel, no colour mixing, no clipping
'' checks. The picture is the same either way: METHOD picks which, and the time in
'' the corner says how long it took. (The pattern's own maths costs too: CHECKER is
'' the cheapest, so it shows the difference best. Try a big canvas.)
''
''     DIM m AS _MEM: m = _MEMIMAGE(OUTPUT_IMAGE&)
''     o = m.OFFSET + (y * width + x) * 4          ' 4 bytes a pixel
''     _MEMPUT m, o, _RGBA32(r, g, b, a) AS _UNSIGNED LONG
''     ...
''     _MEMFREE m                                   ' always, when done
''
'' A layer that re-runs on every slider move should be quick: this is how.
'' Next: 07-TEXT.

'$UX:INPUT SECTION "PATTERN"
'$UX:INPUT PATTERN SELECT XOR|SINES|RINGS|NOISE|CHECKER SINES "PATTERN"
'$UX:INPUT SCALE   RANGE 1 64 12 1 "SCALE"
'$UX:INPUT PHASE   RANGE 0 360 0 5 "PHASE"
'$UX:INPUT SECTION "COLOR"
'$UX:INPUT DARK    COLOR #100828 "DARK"
'$UX:INPUT LIGHT   COLOR #40F0C0 "LIGHT"
'$UX:INPUT LEVELS  RANGE 0 16 0 1 "LEVELS (0 = SMOOTH)"
'$UX:INPUT SECTION "SPEED"
'$UX:INPUT METHOD  RADIO MEM|PSET MEM "METHOD"
'$UX:INPUT TIMING  CHECK TRUE "SHOW THE TIME"

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 320 200
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM useMem%, x&, y&, t0#, t1#, m AS _MEM, o AS _OFFSET, t$

' (Value! and Shade~& below read the rest of the form themselves, once)
useMem% = (UCASE$(DRAW_IN$("METHOD", "MEM")) = "MEM")

t0# = TIMER(.001)
IF useMem% THEN
    m = _MEMIMAGE(OUTPUT_IMAGE&)
    FOR y& = 0 TO DO_CH& - 1
        o = m.OFFSET + y& * DO_CW& * 4 ' the row's first pixel
        FOR x& = 0 TO DO_CW& - 1
            _MEMPUT m, o, Shade~&(Value!(x&, y&)) AS _UNSIGNED LONG
            o = o + 4
        NEXT x&
    NEXT y&
    _MEMFREE m
ELSE
    FOR y& = 0 TO DO_CH& - 1
        FOR x& = 0 TO DO_CW& - 1
            PSET (x&, y&), Shade~&(Value!(x&, y&))
        NEXT x&
    NEXT y&
END IF
t1# = TIMER(.001)

IF DRAW_NUM#("TIMING", -1) THEN
    IF t1# < t0# THEN t1# = t1# + 86400 ' (past midnight)
    t$ = _IIF(useMem%, "_MEM", "PSET") + STR$(CLNG((t1# - t0#) * 1000)) + " MS," + STR$(DO_CW& * DO_CH&) + " PIXELS"
    _FONT 8
    COLOR _RGB32(255, 255, 255), _RGBA32(0, 0, 0, 190)
    _PRINTSTRING (2, DO_CH& - 10), " " + t$ + " "
END IF

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' The pattern at a pixel: 0 to 1. It reads the form on its first call only (STATIC
' keeps the values between calls): DRAW_IN$ once a pixel would be slow.
FUNCTION Value! (x&, y&)
    STATIC pat$, s!, p!, w&, h&, ready%
    DIM v!
    IF ready% = 0 THEN ' read the form once, not once a pixel
        pat$ = UCASE$(DRAW_IN$("PATTERN", "SINES")): s! = DRAW_NUM#("SCALE", 12)
        p! = DRAW_NUM#("PHASE", 0) * 3.14159 / 180
        w& = VAL(COMMAND$(2)): IF w& < 1 THEN w& = 320
        h& = VAL(COMMAND$(3)): IF h& < 1 THEN h& = 200
        ready% = -1
    END IF
    SELECT CASE pat$
        CASE "XOR" ' the classic: the bits of x and y XORed
            v! = ((INT(x& * 8 / s!) XOR INT(y& * 8 / s!)) AND 31) / 31
        CASE "RINGS"
            v! = .5 + .5 * SIN(SQR((x& - w& / 2) ^ 2 + (y& - h& / 2) ^ 2) / s! * 2 + p!)
        CASE "NOISE" ' value noise: a random value per corner of an s x s cell, blended
            v! = SmoothNoise!(x& / s!, y& / s!)
        CASE "CHECKER"
            v! = ((INT(x& / s!) + INT(y& / s!)) AND 1)
        CASE ELSE ' SINES
            v! = .5 + .25 * SIN(x& / s! + p!) + .25 * SIN(y& / s! * 1.3 + p! * 2)
    END SELECT
    Value! = v!
END FUNCTION

' Value noise at (fx, fy): the four corners' random values, blended smoothly.
FUNCTION SmoothNoise! (fx!, fy!)
    DIM ix&, iy&, tx!, ty!, a!, b!, c!, d!
    ix& = INT(fx!): iy& = INT(fy!)
    tx! = fx! - ix&: ty! = fy! - iy&
    tx! = tx! * tx! * (3 - 2 * tx!): ty! = ty! * ty! * (3 - 2 * ty!) ' smoothstep
    a! = Hash!(ix&, iy&): b! = Hash!(ix& + 1, iy&)
    c! = Hash!(ix&, iy& + 1): d! = Hash!(ix& + 1, iy& + 1)
    SmoothNoise! = (a! + (b! - a!) * tx!) + ((c! + (d! - c!) * tx!) - (a! + (b! - a!) * tx!)) * ty!
END FUNCTION

' A random-looking 0..1 for a whole-number point: the same point, the same value,
' every run (no RND: nothing to seed). 32-bit maths in an _INTEGER64, masked.
FUNCTION Hash! (ix&, iy&)
    DIM n AS _INTEGER64
    n = (ix& * 374761393&& + iy& * 668265263&&) AND &HFFFFFFFF&&
    n = ((n XOR (n \ 8192)) * 1274126177&&) AND &HFFFFFFFF&&
    n = n XOR (n \ 65536)
    Hash! = (n AND 65535) / 65535
END FUNCTION

' 0..1 as a colour between DARK and LIGHT, in LEVELS steps (0 = smooth).
FUNCTION Shade~& (v!)
    STATIC d~&, l~&, lv%, ready%
    DIM t!
    IF ready% = 0 THEN
        d~& = HexColor~&(DRAW_IN$("DARK", "#100828")): l~& = HexColor~&(DRAW_IN$("LIGHT", "#40F0C0"))
        lv% = DRAW_NUM#("LEVELS", 0): ready% = -1
    END IF
    t! = v!: IF t! < 0 THEN t! = 0 ELSE IF t! > 1 THEN t! = 1
    IF lv% > 1 THEN t! = INT(t! * lv% * .9999) / (lv% - 1)
    Shade~& = _RGB32(_RED32(d~&) + (_RED32(l~&) - _RED32(d~&)) * t!, _GREEN32(d~&) + (_GREEN32(l~&) - _GREEN32(d~&)) * t!, _BLUE32(d~&) + (_BLUE32(l~&) - _BLUE32(d~&)) * t!)
END FUNCTION

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
