'' BLUR - a DRAW effect (EFFECTS > CODE EFFECT...): a soft blur. Box blurs one after
'' another (SMOOTHNESS of them) make a near-Gaussian one; colours are weighted by
'' their alpha, so a sprite's edge fades into its transparency without a dark halo.
'' EDGES: CLAMP repeats the border pixels, WRAP blurs across them (a tile stays a
'' tile), CLEAR treats outside the picture as transparent.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:EFFECT
'$UX:INPUT RADIUS RANGE 1 32 2 1 "RADIUS"
'$UX:INPUT SMOOTH RANGE 1 4 3 1 "SMOOTHNESS"
'$UX:INPUT EDGES SELECT CLAMP|WRAP|CLEAR CLAMP "EDGES"
'$UX:INPUT ALPHA CHECK TRUE "BLUR TRANSPARENCY TOO"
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
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM radius AS LONG, passes AS LONG, edges$, keepAlpha AS INTEGER, i AS LONG, p AS LONG, n AS LONG
DIM a AS SINGLE, c AS _UNSIGNED LONG
radius = VAL(DrawIn$("RADIUS", "2")): IF radius < 1 THEN radius = 1
passes = VAL(DrawIn$("SMOOTH", "3")): IF passes < 1 THEN passes = 1
edges$ = UCASE$(DrawIn$("EDGES", "CLAMP"))
keepAlpha = (VAL(DrawIn$("ALPHA", "-1")) = 0)
n = W& * H&
REDIM SHARED CA(0 TO n - 1) AS SINGLE, CR(0 TO n - 1) AS SINGLE, CG(0 TO n - 1) AS SINGLE, CB(0 TO n - 1) AS SINGLE
REDIM SHARED TA(0 TO n - 1) AS SINGLE, TR(0 TO n - 1) AS SINGLE, TG(0 TO n - 1) AS SINGLE, TB(0 TO n - 1) AS SINGLE
FOR i = 0 TO n - 1 ' premultiplied: a colour counts as much as it is opaque
    c = PX(i): a = _ALPHA32(c)
    CA(i) = a: CR(i) = _RED32(c) * a / 255: CG(i) = _GREEN32(c) * a / 255: CB(i) = _BLUE32(c) * a / 255
NEXT i
FOR p = 1 TO passes
    BoxPass radius, edges$, -1 ' across
    BoxPass radius, edges$, 0 ' down
NEXT p
FOR i = 0 TO n - 1
    a = CA(i)
    IF keepAlpha THEN a = _ALPHA32(PX(i))
    IF CA(i) > 0.001 THEN
        PX(i) = _RGBA32(Clamp255&(CR(i) * 255 / CA(i)), Clamp255&(CG(i) * 255 / CA(i)), Clamp255&(CB(i) * 255 / CA(i)), Clamp255&(a))
    ELSEIF keepAlpha = 0 THEN
        PX(i) = 0 ' (nothing here, blurred or not; with its alpha kept, a clear pixel stays as it was)
    END IF
NEXT i

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
PutPixels SRC&, PX()
_SAVEIMAGE OUTPUT$, SRC&, "PNG"
SYSTEM 0
EffectFailed:
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

'' One box blur along every row (across = -1) or column: each value the mean of the
'' 2 * r + 1 around it, by a running sum.
SUB BoxPass (r AS LONG, edges$, across AS INTEGER)
    DIM lines AS LONG, size AS LONG, ln AS LONG, k AS LONG, j AS LONG, idx AS LONG, outI AS LONG, d AS SINGLE
    DIM sa AS SINGLE, sr AS SINGLE, sg AS SINGLE, sb AS SINGLE
    IF across THEN lines = H&: size = W& ELSE lines = W&: size = H&
    d = 2 * r + 1
    FOR ln = 0 TO lines - 1
        sa = 0: sr = 0: sg = 0: sb = 0
        FOR k = -r TO r
            idx = At&(ln, k, size, edges$, across)
            IF idx >= 0 THEN sa = sa + CA(idx): sr = sr + CR(idx): sg = sg + CG(idx): sb = sb + CB(idx)
        NEXT k
        FOR j = 0 TO size - 1
            outI = At&(ln, j, size, "CLAMP", across)
            TA(outI) = sa / d: TR(outI) = sr / d: TG(outI) = sg / d: TB(outI) = sb / d
            idx = At&(ln, j + r + 1, size, edges$, across)
            IF idx >= 0 THEN sa = sa + CA(idx): sr = sr + CR(idx): sg = sg + CG(idx): sb = sb + CB(idx)
            idx = At&(ln, j - r, size, edges$, across)
            IF idx >= 0 THEN sa = sa - CA(idx): sr = sr - CR(idx): sg = sg - CG(idx): sb = sb - CB(idx)
        NEXT j
    NEXT ln
    FOR j = 0 TO W& * H& - 1
        CA(j) = TA(j): CR(j) = TR(j): CG(j) = TG(j): CB(j) = TB(j)
    NEXT j
END SUB

'' The pixel index of place k along line ln (-1 = outside, EDGES CLEAR).
FUNCTION At& (ln AS LONG, k AS LONG, size AS LONG, edges$, across AS INTEGER)
    DIM q AS LONG
    q = k
    IF q < 0 _ORELSE q >= size THEN
        SELECT CASE edges$
            CASE "WRAP": q = ((q MOD size) + size) MOD size
            CASE "CLEAR": At& = -1: EXIT FUNCTION
            CASE ELSE: IF q < 0 THEN q = 0 ELSE q = size - 1
        END SELECT
    END IF
    IF across THEN At& = ln * W& + q ELSE At& = q * W& + ln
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
