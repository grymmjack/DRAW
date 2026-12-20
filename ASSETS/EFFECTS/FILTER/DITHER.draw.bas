'' DITHER - a DRAW effect (EFFECTS > CODE EFFECT...): the picture in a small fixed
'' palette. NEAREST takes the closest colour; BAYER mixes neighbours in an ordered
'' pattern; FLOYD and ATKINSON spread each pixel's error to the pixels after it (ATKINSON
'' spreads less: lighter, crisper, the early Macintosh look). STRENGTH scales the mixing.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:EFFECT
'$UX:INPUT PALETTE SELECT MONO|GAMEBOY|CGA|EGA|C64|SEPIA GAMEBOY "PALETTE"
'$UX:INPUT METHOD SELECT NEAREST|BAYER|FLOYD|ATKINSON FLOYD "METHOD"
'$UX:INPUT STRENGTH RANGE 0 100 100 5 "STRENGTH"
'$UX:INPUT SERPENTINE CHECK TRUE "SERPENTINE"
$CONSOLE:ONLY
DIM SHARED OUTPUT$, IN_FILE$, SRC&, W&, H&
ON ERROR GOTO EffectFailed ' an error ends the run with its message (DRAW shows it)
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
IN_FILE$ = ENVIRON$("DRAW_INPUT") ' the picture to work on (the layer, or the selection's box of it)
IF LEN(IN_FILE$) THEN SRC& = _LOADIMAGE(IN_FILE$, 32)
IF SRC& >= -1 THEN SRC& = TestPicture&(160, 100) ' run by hand: a test picture
W& = _WIDTH(SRC&): H& = _HEIGHT(SRC&)
REDIM SHARED PX(0 TO W& * H& - 1) AS _UNSIGNED LONG ' its pixels, &HAARRGGBB
GetPixels SRC&, PX()
'

DIM SHARED PAL(0 TO 15) AS _UNSIGNED LONG, PALN AS LONG
DIM method$, strength AS SINGLE, serp AS INTEGER, x AS LONG, y AS LONG, i AS LONG, k AS LONG, dx AS LONG, x0 AS LONG, x1 AS LONG
DIM c AS _UNSIGNED LONG, r AS SINGLE, g AS SINGLE, b AS SINGLE, er AS SINGLE, eg AS SINGLE, eb AS SINGLE, t AS SINGLE, p AS _UNSIGNED LONG
LoadPalette UCASE$(DrawIn$("PALETTE", "GAMEBOY"))
method$ = UCASE$(DrawIn$("METHOD", "FLOYD"))
strength = VAL(DrawIn$("STRENGTH", "100")) / 100
serp = (VAL(DrawIn$("SERPENTINE", "-1")) <> 0)
REDIM SHARED ERRR(0 TO W& * H& - 1) AS SINGLE, ERRG(0 TO W& * H& - 1) AS SINGLE, ERRB(0 TO W& * H& - 1) AS SINGLE
FOR y = 0 TO H& - 1
    dx = 1: x0 = 0: x1 = W& - 1
    IF serp _ANDALSO (y AND 1) = 1 THEN dx = -1: x0 = W& - 1: x1 = 0
    FOR x = x0 TO x1 STEP dx
        i = y * W& + x: c = PX(i)
        IF _ALPHA32(c) > 0 THEN
            r = _RED32(c) + ERRR(i): g = _GREEN32(c) + ERRG(i): b = _BLUE32(c) + ERRB(i)
            IF method$ = "BAYER" THEN
                t = (Bayer!(x, y, 4) - 0.5) * 64 * strength
                r = r + t: g = g + t: b = b + t
            END IF
            r = Clamp255&(r): g = Clamp255&(g): b = Clamp255&(b) ' (an error the palette cannot take back does not pile up)
            k = Nearest&(r, g, b): p = PAL(k)
            PX(i) = _RGBA32(_RED32(p), _GREEN32(p), _BLUE32(p), _ALPHA32(c))
            IF method$ = "FLOYD" _ORELSE method$ = "ATKINSON" THEN
                er = (r - _RED32(p)) * strength: eg = (g - _GREEN32(p)) * strength: eb = (b - _BLUE32(p)) * strength
                IF method$ = "FLOYD" THEN
                    Spread x + dx, y, er, eg, eb, 7 / 16
                    Spread x - dx, y + 1, er, eg, eb, 3 / 16
                    Spread x, y + 1, er, eg, eb, 5 / 16
                    Spread x + dx, y + 1, er, eg, eb, 1 / 16
                ELSE
                    Spread x + dx, y, er, eg, eb, 1 / 8
                    Spread x + 2 * dx, y, er, eg, eb, 1 / 8
                    Spread x - dx, y + 1, er, eg, eb, 1 / 8
                    Spread x, y + 1, er, eg, eb, 1 / 8
                    Spread x + dx, y + 1, er, eg, eb, 1 / 8
                    Spread x, y + 2, er, eg, eb, 1 / 8
                END IF
            END IF
        END IF
    NEXT x
NEXT y

'
PutPixels SRC&, PX()
_SAVEIMAGE OUTPUT$, SRC&, "PNG"
SYSTEM 0
EffectFailed:
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'

'' Part f of an error onto pixel (x, y), when it is in the picture.
SUB Spread (x AS LONG, y AS LONG, er AS SINGLE, eg AS SINGLE, eb AS SINGLE, f AS SINGLE)
    DIM i AS LONG
    IF x < 0 _ORELSE y < 0 _ORELSE x >= W& _ORELSE y >= H& THEN EXIT SUB
    i = y * W& + x
    ERRR(i) = ERRR(i) + er * f: ERRG(i) = ERRG(i) + eg * f: ERRB(i) = ERRB(i) + eb * f
END SUB

'' The palette entry closest to (r, g, b) - "redmean" weighted, closer to the eye than plain RGB.
FUNCTION Nearest& (r AS SINGLE, g AS SINGLE, b AS SINGLE)
    DIM k AS LONG, best AS LONG, d AS SINGLE, bd AS SINGLE, rm AS SINGLE, dr AS SINGLE, dg AS SINGLE, db AS SINGLE
    bd = 1E+30
    FOR k = 0 TO PALN - 1
        rm = (r + _RED32(PAL(k))) / 2
        dr = r - _RED32(PAL(k)): dg = g - _GREEN32(PAL(k)): db = b - _BLUE32(PAL(k))
        d = (2 + rm / 256) * dr * dr + 4 * dg * dg + (2 + (255 - rm) / 256) * db * db
        IF d < bd THEN bd = d: best = k
    NEXT k
    Nearest& = best
END FUNCTION

SUB LoadPalette (nm$)
    DIM s$, i AS LONG
    SELECT CASE nm$
        CASE "MONO": s$ = "000000 FFFFFF"
        CASE "CGA": s$ = "000000 55FFFF FF55FF FFFFFF"
        CASE "EGA": s$ = "000000 0000AA 00AA00 00AAAA AA0000 AA00AA AA5500 AAAAAA 555555 5555FF 55FF55 55FFFF FF5555 FF55FF FFFF55 FFFFFF"
        CASE "C64": s$ = "000000 FFFFFF 68372B 70A4B2 6F3D86 588D43 352879 B8C76F 6F4F25 433900 9A6759 444444 6C6C6C 9AD284 6C5EB5 959595"
        CASE "SEPIA": s$ = "2B1D0E 6B4A2B A88458 E6D2A8"
        CASE ELSE: s$ = "0F380F 306230 8BAC0F 9BBC0F" ' GAMEBOY
    END SELECT
    PALN = 0
    FOR i = 1 TO LEN(s$) STEP 7
        PAL(PALN) = _RGB32(VAL("&H" + MID$(s$, i, 2)), VAL("&H" + MID$(s$, i + 2, 2)), VAL("&H" + MID$(s$, i + 4, 2)))
        PALN = PALN + 1
    NEXT i
END SUB

'' The Bayer threshold at (x, y) for a size x size matrix, 0..1 (size 2, 4 or 8).
FUNCTION Bayer! (x AS LONG, y AS LONG, size AS LONG)
    DIM v AS LONG, bit AS LONG, xi AS LONG, yi AS LONG, s AS LONG
    xi = x MOD size: yi = y MOD size
    s = size
    bit = 0: v = 0
    DO WHILE s > 1 ' interleave the bits of x XOR y and y (the classic recursive matrix)
        v = v * 4 + 2 * ((xi XOR yi) AND 1) + (yi AND 1)
        xi = xi \ 2: yi = yi \ 2: s = s \ 2: bit = bit + 1
    LOOP
    v = BitRev&(v, bit * 2)
    Bayer! = (v + 0.5) / (size * size)
END FUNCTION

FUNCTION BitRev& (v AS LONG, bits AS LONG)
    DIM r AS LONG, i AS LONG, t AS LONG
    t = v
    FOR i = 1 TO bits
        r = r * 2 + (t AND 1): t = t \ 2
    NEXT i
    BitRev& = r
END FUNCTION

FUNCTION Clamp255& (v AS SINGLE)
    IF v < 0 THEN v = 0
    IF v > 255 THEN v = 255
    Clamp255& = CLNG(v)
END FUNCTION

'' The input nm$ DRAW gives (DRAW_<NAME>), else dflt$ (the program run by hand).
FUNCTION DrawIn$ (nm$, dflt$)
    DIM v$
    v$ = ENVIRON$("DRAW_" + nm$)
    IF LEN(v$) = 0 THEN v$ = dflt$
    DrawIn$ = v$
END FUNCTION

SUB GetPixels (img&, p() AS _UNSIGNED LONG)
    DIM m AS _MEM, a AS _MEM
    m = _MEMIMAGE(img&): a = _MEM(p())
    _MEMCOPY m, m.OFFSET, m.SIZE TO a, a.OFFSET
    _MEMFREE m: _MEMFREE a
END SUB

SUB PutPixels (img&, p() AS _UNSIGNED LONG)
    DIM m AS _MEM, a AS _MEM
    m = _MEMIMAGE(img&): a = _MEM(p())
    _MEMCOPY a, a.OFFSET, m.SIZE TO m, m.OFFSET
    _MEMFREE m: _MEMFREE a
END SUB

'' A picture to work on when there is none (the program run by hand).
FUNCTION TestPicture& (w&, h&)
    DIM img&, x&, y&, d&
    img& = _NEWIMAGE(w&, h&, 32)
    d& = _DEST: _DEST img&
    CLS , _RGBA32(0, 0, 0, 0)
    FOR y& = 0 TO h& - 1 STEP 10: FOR x& = 0 TO w& - 1 STEP 10
        IF ((x& + y&) \ 10) MOD 2 THEN LINE (x&, y&)-STEP(9, 9), _RGB32(x& * 255 \ w&, y& * 255 \ h&, 160), BF
    NEXT x&: NEXT y&
    CIRCLE (w& \ 2, h& \ 2), h& \ 3, _RGB32(255, 255, 255)
    PAINT (w& \ 2, h& \ 2), _RGB32(255, 220, 64), _RGB32(255, 255, 255)
    _DEST d&
    TestPicture& = img&
END FUNCTION
