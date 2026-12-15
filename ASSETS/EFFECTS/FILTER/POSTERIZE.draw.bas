'' POSTERIZE - a DRAW effect (EFFECTS > CODE EFFECT...): fewer shades. Each channel is
'' cut to LEVELS steps; an ordered (Bayer) DITHER spreads the steps into a pattern, the
'' classic look of a picture brought down to a small palette. Alpha is kept.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:EFFECT
'$UX:INPUT LEVELS RANGE 2 16 4 1 "LEVELS"
'$UX:INPUT DITHER SELECT NONE|BAYER2|BAYER4|BAYER8 BAYER4 "DITHER"
'$UX:INPUT AMOUNT RANGE 0 100 100 5 "DITHER AMOUNT"
'$UX:INPUT GRAY CHECK FALSE "GRAYSCALE"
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

DIM levels AS LONG, dsize AS LONG, amount AS SINGLE, gray AS INTEGER, x AS LONG, y AS LONG, i AS LONG
DIM c AS _UNSIGNED LONG, r AS SINGLE, g AS SINGLE, b AS SINGLE, t AS SINGLE, steps AS SINGLE
levels = VAL(DrawIn$("LEVELS", "4")): IF levels < 2 THEN levels = 2
SELECT CASE UCASE$(DrawIn$("DITHER", "BAYER4"))
    CASE "BAYER2": dsize = 2
    CASE "BAYER4": dsize = 4
    CASE "BAYER8": dsize = 8
    CASE ELSE: dsize = 0
END SELECT
amount = VAL(DrawIn$("AMOUNT", "100")) / 100
gray = (VAL(DrawIn$("GRAY", "0")) <> 0)
steps = levels - 1
FOR y = 0 TO H& - 1
    FOR x = 0 TO W& - 1
        i = y * W& + x: c = PX(i)
        r = _RED32(c): g = _GREEN32(c): b = _BLUE32(c)
        IF gray THEN r = r * 0.299 + g * 0.587 + b * 0.114: g = r: b = r
        t = 0.5
        IF dsize THEN t = 0.5 + (Bayer!(x, y, dsize) - 0.5) * amount
        PX(i) = _RGBA32(Level&(r, steps, t), Level&(g, steps, t), Level&(b, steps, t), _ALPHA32(c))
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

'' v (0-255) on one of steps + 1 levels, rounded at threshold t (0.5 = nearest).
FUNCTION Level& (v AS SINGLE, steps AS SINGLE, t AS SINGLE)
    DIM q AS SINGLE
    q = INT(v / 255 * steps + t)
    IF q < 0 THEN q = 0
    IF q > steps THEN q = steps
    Level& = CLNG(q * 255 / steps)
END FUNCTION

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
