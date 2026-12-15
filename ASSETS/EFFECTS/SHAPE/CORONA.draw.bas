'' CORONA - a DRAW effect (EFFECTS > SHAPE > CORONA): a wispy halo of light around what is
'' drawn, like the sun's corona round an eclipse. WISP LENGTH is how far it reaches, WISPS how
'' much of it breaks into streamers (0: a smooth glow), WISP SIZE how wide they are, TWIST
'' curls them; GAP lifts the ring off the edge, DARKEN SHAPE makes the shape the eclipse's
'' black moon. A picture with nothing see-through: its bright parts get the corona, over it.

'$DRAW:EFFECT
'$UX:INPUT LENGTH RANGE 4 300 60 1 "WISP LENGTH"
'$UX:INPUT WISPS RANGE 0 100 70 1 "WISPS"
'$UX:INPUT WSIZE RANGE 2 100 14 1 "WISP SIZE"
'$UX:INPUT TWIST RANGE -100 100 25 1 "TWIST"
'$UX:INPUT GLOW RANGE 0 100 50 1 "INNER GLOW"
'$UX:INPUT GAP RANGE 0 60 0 1 "GAP"
'$UX:INPUT BRIGHT RANGE 0 200 100 1 "BRIGHTNESS"
'$UX:INPUT DARK RANGE 0 100 0 1 "DARKEN SHAPE"
'$UX:INPUT COLORS SELECT SOLAR|ECLIPSE|PLASMA|TOXIC|FROST|FIRE|FG/BG|CUSTOM SOLAR "COLOURS"
'$UX:INPUT C1 COLOR #FFB040 "CORONA (CUSTOM)"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "OPACITY"
'$INCLUDE:'../FX-KIT.BI'

DIM rlen!, wisps!, wsz!, twist!, glow!, gap!, bright!, dark!, amt!, cols$, ramp$, c1~&
DIM x&, y&, i&, n&, k&, d!, nx!, ny!, wv!, wl!, inten!, g!, c~&, behind%, acc!, lo!, hi!
rlen! = _MAX(2, FX_Num!("LENGTH", 60))
wisps! = FX_Num!("WISPS", 70) / 100
wsz! = _MAX(1, FX_Num!("WSIZE", 14))
twist! = FX_Num!("TWIST", 25) / 100
glow! = FX_Num!("GLOW", 50) / 100
gap! = FX_Num!("GAP", 0)
bright! = FX_Num!("BRIGHT", 100) / 100
dark! = FX_Num!("DARK", 0) / 100
amt! = FX_Num!("AMOUNT", 100) / 100
FX_SetSeed FX_Num!("SEED", 1)
c1~& = FX_Color~&("C1", "#FFB040")
cols$ = UCASE$(FX_In$("COLORS", "SOLAR"))
SELECT CASE cols$
    CASE "ECLIPSE": ramp$ = "#203060 #6080C0 #C0D8FF #FFFFFF"
    CASE "PLASMA": ramp$ = "#400080 #C020C0 #FF70D0 #FFE8FF"
    CASE "TOXIC": ramp$ = "#104000 #40C000 #B0FF40 #F8FFD0"
    CASE "FROST": ramp$ = "#003060 #2090E0 #90E8FF #FFFFFF"
    CASE "FIRE": ramp$ = "#600000 #E02000 #FF9000 #FFF080"
    CASE "FG/BG": ramp$ = CO_Hex$(FX_BG~&) + " " + CO_Hex$(FX_FG~&) + " " + CO_Hex$(FX_Light~&(FX_FG~&, 0.7))
    CASE "CUSTOM": ramp$ = CO_Hex$(FX_Shade~&(c1~&, 0.45)) + " " + CO_Hex$(c1~&) + " " + CO_Hex$(FX_Light~&(c1~&, 0.6)) + " #FFFFFF"
    CASE ELSE: ramp$ = "#802000 #FF6010 #FFC050 #FFFBE0"
END SELECT
DIM lut(0 TO 255) AS _UNSIGNED LONG
FOR k& = 0 TO 255: lut(k&) = FX_Ramp~&(k& / 255, ramp$) OR &HFF000000: NEXT k&

n& = W& * H&
FX_Distances
behind% = FX_HASCLEAR%
IF behind% = 0 THEN
    ' nothing clear: the lightest parts (the top 20 %) are the shape, the corona goes over
    DIM hist(0 TO 255) AS LONG
    FOR i& = 0 TO n& - 1: k& = CLNG(FX_Lum!(FX_ORIG(i&)) * 255): hist(k&) = hist(k&) + 1: NEXT i&
    lo! = -1
    FOR k& = 0 TO 255
        acc! = acc! + hist(k&)
        IF lo! < 0 _ANDALSO acc! >= n& * 0.8 THEN lo! = k&: EXIT FOR
    NEXT k&
    FOR i& = 0 TO n& - 1
        IF FX_Lum!(FX_ORIG(i&)) * 255 > lo! THEN FX_DIN(i&) = 1: FX_DOUT(i&) = 0 ELSE FX_DIN(i&) = 0: FX_DOUT(i&) = 1E+10
    NEXT i&
    FX_Edt FX_DOUT(), 0
END IF
hi! = gap! + rlen! * 1.1

' the streamers: a pattern laid on the edge, carried outward pixel by pixel (nearest
' first), so each one runs straight out - curled by TWIST - and neighbours merge softly
DIM wv1(0 TO n& - 1) AS SINGLE, wv2(0 TO n& - 1) AS SINGLE, done(0 TO n& - 1) AS _BYTE
DIM nb&, b&, m&, qx!, qy!, v1!, v2!
REDIM cnt(0 TO 0) AS LONG, order(0 TO 0) AS LONG
nb& = CLNG(hi! * 2) + 2
REDIM cnt(0 TO nb&) AS LONG
FOR i& = 0 TO n& - 1
    IF FX_DIN(i&) <= 0 _ANDALSO FX_DOUT(i&) <= hi! THEN b& = CLNG(FX_DOUT(i&) * 2): cnt(b&) = cnt(b&) + 1: m& = m& + 1
NEXT i&
REDIM order(0 TO _MAX(0, m& - 1)) AS LONG
FOR b& = 1 TO nb&: cnt(b&) = cnt(b&) + cnt(b& - 1): NEXT b&
FOR i& = n& - 1 TO 0 STEP -1
    IF FX_DIN(i&) <= 0 _ANDALSO FX_DOUT(i&) <= hi! THEN b& = CLNG(FX_DOUT(i&) * 2): cnt(b&) = cnt(b&) - 1: order(cnt(b&)) = i&
NEXT i&
FOR k& = 0 TO m& - 1
    i& = order(k&): x& = i& MOD W&: y& = i& \ W&
    d! = FX_DOUT(i&)
    v1! = -1
    IF d! > 1.5 THEN
        CO_Out i&, x&, y&, nx!, ny!
        qx! = x& - nx! + ny! * twist!: qy! = y& - ny! - nx! * twist!
        CO_Carry wv1(), wv2(), done(), qx!, qy!, v1!, v2!
    END IF
    IF v1! < 0 THEN
        v1! = FX_Clamp!((FX_Fbm!(x& / wsz!, y& / wsz!, 3, 0.55) - 0.3) / 0.45, 0, 1)
        v2! = FX_Perlin!(x& / (wsz! * 0.3), y& / (wsz! * 0.3))
    END IF
    wv1(i&) = v1!: wv2(i&) = v2!: done(i&) = 1
NEXT k&

FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        IF FX_DIN(i&) > 0 THEN
            IF dark! > 0 _ANDALSO behind% THEN PX(i&) = FX_Mix~&(PX(i&), _RGBA32(_RED32(PX(i&)) * 0.06, _GREEN32(PX(i&)) * 0.06, _BLUE32(PX(i&)) * 0.08, _ALPHA32(PX(i&))), dark! * amt!)
            _CONTINUE
        END IF
        d! = FX_DOUT(i&)
        IF d! > hi! THEN _CONTINUE
        d! = d! - gap!
        IF d! < 0 THEN
            ' the gap: dark, a faint lift toward the ring
            inten! = FX_Smooth!(-gap! * 0.6, 0, d!) * 0.25 * glow!
        ELSE
            ' streamers: each its own length and brightness
            wv! = wv1(i&)
            wl! = rlen! * (0.25 + 0.85 * wv!)
            g! = 1 - d! / wl!: IF g! < 0 THEN g! = 0
            inten! = g! * g! * (0.35 + 0.65 * wv!) * wisps!
            ' the smooth glow hugging the edge
            g! = EXP(-d! / (rlen! * 0.18 + 1)) * (0.25 + glow! * 0.95)
            inten! = inten! + g! * (1 - wisps! * 0.5)
            ' fine fibres along the streamers
            IF wisps! > 0 THEN inten! = inten! * (0.8 + 0.4 * wv2(i&))
        END IF
        inten! = 1 - EXP(-inten! * 2.2 * bright!)
        IF inten! <= 0.003 THEN _CONTINUE
        c~& = lut(CLNG(FX_Clamp!(inten!, 0, 1) * 255))
        IF behind% THEN
            PX(i&) = FX_Over~&(FX_Fade~&(c~&, inten! * amt!), PX(i&))
        ELSE
            PX(i&) = FX_Blend~&(PX(i&), FX_Fade~&(c~&, inten!), "SCREEN", amt!)
        END IF
    NEXT x&
NEXT y&
FX_Done

'' Which way is out at pixel i (x, y): the unit vector (nx, ny) away from the shape.
SUB CO_Out (i&, x&, y&, nx!, ny!)
    DIM gx!, gy!, gl!
    IF x& > 0 _ANDALSO x& < W& - 1 THEN gx! = FX_DOUT(i& + 1) - FX_DOUT(i& - 1)
    IF y& > 0 _ANDALSO y& < H& - 1 THEN gy! = FX_DOUT(i& + W&) - FX_DOUT(i& - W&)
    gl! = SQR(gx! * gx! + gy! * gy!)
    IF gl! > 0 THEN nx! = gx! / gl!: ny! = gy! / gl! ELSE nx! = 0: ny! = 0
END SUB

'' The streamers' values at (qx, qy), between pixels, from those already carried out
'' (v1 stays -1 when there are none).
SUB CO_Carry (a() AS SINGLE, b() AS SINGLE, dn() AS _BYTE, qx!, qy!, v1!, v2!)
    DIM x0&, y0&, fx!, fy!, j&, ii&, w!, ws!, s1!, s2!, xx&, yy&
    x0& = INT(qx!): y0& = INT(qy!): fx! = qx! - x0&: fy! = qy! - y0&
    FOR j& = 0 TO 3
        xx& = x0& + (j& AND 1): yy& = y0& + (j& \ 2)
        IF xx& < 0 _ORELSE yy& < 0 _ORELSE xx& >= W& _ORELSE yy& >= H& THEN _CONTINUE
        ii& = yy& * W& + xx&
        IF dn(ii&) = 0 THEN _CONTINUE
        IF j& AND 1 THEN w! = fx! ELSE w! = 1 - fx!
        IF j& \ 2 THEN w! = w! * fy! ELSE w! = w! * (1 - fy!)
        w! = w! + 0.0001
        ws! = ws! + w!: s1! = s1! + a(ii&) * w!: s2! = s2! + b(ii&) * w!
    NEXT j&
    IF ws! > 0 THEN v1! = s1! / ws!: v2! = s2! / ws!
END SUB

'' A colour as "#RRGGBB" (for a ramp).
FUNCTION CO_Hex$ (c~&)
    CO_Hex$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
