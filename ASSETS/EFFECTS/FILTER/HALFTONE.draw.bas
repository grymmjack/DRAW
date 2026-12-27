'' HALFTONE - a DRAW effect (EFFECTS > CODE EFFECT...): the picture as printed dots.
'' A grid of CELL pixels, turned by ANGLE; each cell's dot is as big as the picture is
'' dark there. INK and PAPER are the colours (or the picture's own colours for the ink,
'' or no paper at all: the dots alone over transparency).

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:EFFECT
'$UX:INPUT CELL RANGE 3 24 6 1 "CELL SIZE"
'$UX:INPUT ANGLE RANGE 0 90 45 1 "ANGLE"
'$UX:INPUT SHAPE SELECT DOT|SQUARE|LINE DOT "SHAPE"
'$UX:INPUT INK COLOR #141420 "INK"
'$UX:INPUT PAPER COLOR #F4EEDC "PAPER"
'$UX:INPUT OWNINK CHECK FALSE "INK IN THE PICTURE COLOURS"
'$UX:INPUT NOPAPER CHECK FALSE "NO PAPER (TRANSPARENT)"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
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

DIM cell AS SINGLE, ang AS SINGLE, shape$, ink AS _UNSIGNED LONG, paper AS _UNSIGNED LONG, ownInk AS INTEGER, noPaper AS INTEGER, hard AS INTEGER
DIM x AS LONG, y AS LONG, i AS LONG, ca AS SINGLE, sa AS SINGLE, u AS SINGLE, v AS SINGLE, cu AS SINGLE, cv AS SINGLE
DIM sx AS LONG, sy AS LONG, c AS _UNSIGNED LONG, lum AS SINGLE, rad AS SINGLE, dist AS SINGLE, cov AS SINGLE, col AS _UNSIGNED LONG
REDIM SHARED ORIG(0 TO W& * H& - 1) AS _UNSIGNED LONG
cell = VAL(DrawIn$("CELL", "6")): IF cell < 2 THEN cell = 2
ang = VAL(DrawIn$("ANGLE", "45")) * _PI / 180
shape$ = UCASE$(DrawIn$("SHAPE", "DOT"))
ink = HexColor~&(DrawIn$("INK", "#141420")): paper = HexColor~&(DrawIn$("PAPER", "#F4EEDC"))
ownInk = (VAL(DrawIn$("OWNINK", "0")) <> 0): noPaper = (VAL(DrawIn$("NOPAPER", "0")) <> 0)
FOR i = 0 TO W& * H& - 1: ORIG(i) = PX(i): NEXT i
hard = (VAL(DrawIn$("ANTIALIAS", "1")) = 0)
ca = COS(ang): sa = SIN(ang)
FOR y = 0 TO H& - 1
    FOR x = 0 TO W& - 1
        ' into the turned grid: the cell's centre, back into the picture to read its shade
        u = (x * ca + y * sa) / cell: v = (-x * sa + y * ca) / cell
        cu = INT(u) + 0.5: cv = INT(v) + 0.5
        sx = CLNG((cu * ca - cv * sa) * cell): sy = CLNG((cu * sa + cv * ca) * cell)
        IF sx < 0 THEN sx = 0
        IF sy < 0 THEN sy = 0
        IF sx > W& - 1 THEN sx = W& - 1
        IF sy > H& - 1 THEN sy = H& - 1
        c = ORIG(sy * W& + sx)
        lum = (_RED32(c) * 0.299 + _GREEN32(c) * 0.587 + _BLUE32(c) * 0.114) / 255
        IF _ALPHA32(c) = 0 THEN lum = 1
        SELECT CASE shape$
            CASE "SQUARE": rad = (1 - lum) ^ 0.5 * 0.5: dist = _MAX(ABS(u - cu), ABS(v - cv))
            CASE "LINE": rad = (1 - lum) * 0.5: dist = ABS(v - cv)
            CASE ELSE: rad = (1 - lum) ^ 0.5 * 0.7071: dist = SQR((u - cu) ^ 2 + (v - cv) ^ 2)
        END SELECT
        cov = (rad - dist) * cell + 0.5 ' (in pixels: a soft edge one pixel wide)
        IF cov < 0 THEN cov = 0
        IF cov > 1 THEN cov = 1
        IF hard THEN cov = -(cov >= 0.5) ' (ANTI-ALIAS off)
        col = ink
        IF ownInk THEN col = _RGB32(_RED32(ORIG(y * W& + x)), _GREEN32(ORIG(y * W& + x)), _BLUE32(ORIG(y * W& + x)))
        i = y * W& + x
        IF noPaper THEN
            PX(i) = _RGBA32(_RED32(col), _GREEN32(col), _BLUE32(col), CLNG(cov * _ALPHA32(ORIG(i))))
        ELSE
            PX(i) = _RGBA32(Mix&(_RED32(paper), _RED32(col), cov), Mix&(_GREEN32(paper), _GREEN32(col), cov), Mix&(_BLUE32(paper), _BLUE32(col), cov), _ALPHA32(ORIG(i)))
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

FUNCTION Mix& (a AS LONG, b AS LONG, t AS SINGLE)
    Mix& = CLNG(a + (b - a) * t)
END FUNCTION

'' "#RRGGBB" as a colour.
FUNCTION HexColor~& (h$)
    DIM s$
    s$ = h$: IF LEFT$(s$, 1) = "#" THEN s$ = MID$(s$, 2)
    HexColor~& = _RGB32(VAL("&H" + MID$(s$, 1, 2)), VAL("&H" + MID$(s$, 3, 2)), VAL("&H" + MID$(s$, 5, 2)))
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
