'' RIPPLES - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > RIPPLES): water
'' ripples. DISPLACE bends the picture as if seen through rippling water (SHINE adds the
'' light on the crests); the other modes lay the lit water surface on the picture. KIND:
'' RINGS spread from a point (CENTRE X / Y), RAIN is many drops, WAVES run one way
'' (ANGLE), POND is a choppy surface. SIZE is the distance between crests.

'$DRAW:EFFECT
'$UX:INPUT KIND SELECT RINGS|RAIN|WAVES|POND RINGS "KIND"
'$UX:INPUT SIZE RANGE 3 200 18 1 "SIZE"
'$UX:INPUT STRENGTH RANGE 0 40 6 1 "STRENGTH"
'$UX:INPUT FADE RANGE 0 100 40 1 "FADE"
'$UX:INPUT CX RANGE 0 100 50 1 "CENTRE X (RINGS)"
'$UX:INPUT CY RANGE 0 100 50 1 "CENTRE Y (RINGS)"
'$UX:INPUT DROPS RANGE 1 80 12 1 "DROPS (RAIN)"
'$UX:INPUT ANGLE RANGE 0 359 30 1 "ANGLE (WAVES, POND)"
'$UX:INPUT SHINE RANGE 0 100 35 1 "SHINE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT COLORS SELECT WATER|GRAY|FG/BG|TWO COLOURS WATER "COLOURS (NOT DISPLACE)"
'$UX:INPUT C1 COLOR #E8F8FF "LIGHT (TWO COLOURS)"
'$UX:INPUT C2 COLOR #103060 "DARK (TWO COLOURS)"
'$UX:INPUT MODE SELECT DISPLACE|REPLACE|OVER|INSIDE|OVERLAY|SOFT LIGHT|MULTIPLY|SCREEN DISPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM kind$, lam!, strength!, fade!, ccx!, ccy!, drops&, ang!, shine!, cols$, mode$, amt!
DIM x&, y&, i&, n&, k&, d!, h!, tw!, env!, diag!, ph!, gx!, gy!, nx!, ny!, nz!, l!
DIM dif!, spec!, lit!, c~&, ramp$, wv!, ca!, sa!
DIM dxp&, dxm&, dyp&, dym&

kind$ = UCASE$(FX_In$("KIND", "RINGS"))
lam! = _MAX(3, FX_Num!("SIZE", 18))
strength! = FX_Num!("STRENGTH", 6)
fade! = FX_Num!("FADE", 40) / 100
ccx! = FX_Num!("CX", 50) / 100 * W&: ccy! = FX_Num!("CY", 50) / 100 * H&
drops& = FX_Num!("DROPS", 12)
ang! = FX_Num!("ANGLE", 30) * 3.14159265 / 180
shine! = FX_Num!("SHINE", 35) / 100
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "WATER"))
mode$ = UCASE$(FX_In$("MODE", "DISPLACE"))
amt! = FX_Num!("AMOUNT", 100) / 100
SELECT CASE cols$
    CASE "GRAY": ramp$ = "#202020 #808080 #E0E0E0"
    CASE "FG/BG": ramp$ = RP_Hex$(FX_BG~&) + " " + RP_Hex$(FX_FG~&)
    CASE "TWO COLOURS": ramp$ = FX_In$("C2", "#103060") + " " + FX_In$("C1", "#E8F8FF")
    CASE ELSE: ramp$ = "#0A2848 #1E5A8C #4A94C0 #A8DCF0"
END SELECT
DIM SHARED RP_LUT(0 TO 255) AS _UNSIGNED LONG
FOR k& = 0 TO 255: RP_LUT(k&) = FX_Ramp~&(k& / 255, ramp$): NEXT k&

n& = W& * H&
DIM hm(0 TO n& - 1) AS SINGLE ' the water's height, -1..1
tw! = 6.2831853 / lam!
diag! = SQR(W& * W& + H& * H&)
ph! = FX_Rnd! * 6.2831853

SELECT CASE kind$
    CASE "RAIN"
        ' each drop: a ring that has spread r0 from where it fell, strongest at its front
        DIM dX!(1 TO drops&), dY!(1 TO drops&), dR!(1 TO drops&), dA!(1 TO drops&)
        FOR k& = 1 TO drops&
            dX!(k&) = FX_Rnd! * W&: dY!(k&) = FX_Rnd! * H&
            dR!(k&) = lam! * (1 + FX_Rnd! * 7)
            dA!(k&) = (0.5 + FX_Rnd! * 0.5) * (1 - fade! * dR!(k&) / (lam! * 9))
        NEXT k&
        FOR k& = 1 TO drops&
            RP_Drop hm(), dX!(k&), dY!(k&), dR!(k&), dA!(k&), lam!
        NEXT k&
    CASE "WAVES"
        ca! = COS(ang!): sa! = SIN(ang!)
        FOR y& = 0 TO H& - 1
            FOR x& = 0 TO W& - 1
                d! = x& * ca! - y& * sa!
                wv! = (FX_Fbm!(x& / (lam! * 5), y& / (lam! * 5), 3, 0.5) - 0.5) * 5
                h! = SIN(d! * tw! + wv! + ph!) * 0.8 + SIN(d! * tw! * 2.1 + wv! * 1.7) * 0.2
                env! = 1 - fade! * FX_Noise!(x& / (lam! * 6) + 50, y& / (lam! * 6))
                hm(y& * W& + x&) = h! * env!
            NEXT x&
        NEXT y&
    CASE "POND"
        ' several waves from about the same way, warped: a wind-blown surface
        DIM pA!(1 TO 6), pL!(1 TO 6), pP!(1 TO 6), pW!(1 TO 6)
        FOR k& = 1 TO 6
            pA!(k&) = ang! + (FX_Rnd! - 0.5) * 2.2
            pL!(k&) = tw! * (0.6 + FX_Rnd! * 0.9)
            pP!(k&) = FX_Rnd! * 6.2831853
            pW!(k&) = 0.5 + FX_Rnd! * 0.5
        NEXT k&
        FOR y& = 0 TO H& - 1
            FOR x& = 0 TO W& - 1
                h! = 0
                wv! = (FX_Perlin!(x& / (lam! * 3), y& / (lam! * 3)) - 0.5) * 6
                FOR k& = 1 TO 6
                    d! = x& * COS(pA!(k&)) - y& * SIN(pA!(k&))
                    h! = h! + SIN(d! * pL!(k&) + pP!(k&) + wv!) * pW!(k&)
                NEXT k&
                env! = 1 - fade! * FX_Noise!(x& / (lam! * 6) + 50, y& / (lam! * 6))
                hm(y& * W& + x&) = h! / 3 * env!
            NEXT x&
        NEXT y&
    CASE ELSE ' RINGS
        FOR y& = 0 TO H& - 1
            FOR x& = 0 TO W& - 1
                d! = SQR((x& - ccx!) * (x& - ccx!) + (y& - ccy!) * (y& - ccy!))
                env! = EXP(-d! / (diag! * (0.02 + (1 - fade!) * 0.6)))
                env! = env! * FX_Smooth!(0, lam! * 0.75, d!) ' a calm dimple at the centre
                hm(y& * W& + x&) = SIN(d! * tw! - ph!) * env!
            NEXT x&
        NEXT y&
END SELECT

' the surface's slope bends what is seen through it, and catches the light
FOR y& = 0 TO H& - 1
    dym& = _MAX(0, y& - 1) * W&: dyp& = _MIN(H& - 1, y& + 1) * W&
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        dxm& = _MAX(0, x& - 1): dxp& = _MIN(W& - 1, x& + 1)
        gx! = (hm(y& * W& + dxp&) - hm(y& * W& + dxm&)) * 0.5 / tw! ' slope, about -1..1
        gy! = (hm(dyp& + x&) - hm(dym& + x&)) * 0.5 / tw!
        nx! = -gx! * 1.5: ny! = -gy! * 1.5: nz! = 1
        l! = SQR(nx! * nx! + ny! * ny! + nz! * nz!)
        dif! = (-0.55 * nx! - 0.55 * ny! + 0.63 * nz!) / l! ' light from the top left
        spec! = FX_Clamp!((dif! - 0.82) * 6, 0, 1) ' the glint on the crests
        IF mode$ = "DISPLACE" THEN
            c~& = FX_Sample~&(x& + gx! * strength!, y& + gy! * strength!, 0)
            lit! = (dif! - 0.63) * 1.6 * shine! + spec! * shine!
            c~& = FX_Light~&(c~&, FX_Clamp!(lit!, -1, 1))
            PX(i&) = FX_Mix~&(PX(i&), c~&, amt!)
        ELSE
            lit! = FX_Clamp!(0.5 + (dif! - 0.63) * 2.2 + hm(i&) * 0.12, 0, 1)
            c~& = RP_LUT(lit! * 255)
            c~& = FX_Light~&(c~&, spec! * shine!)
            PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
        END IF
    NEXT x&
NEXT y&
FX_Done

'' Add one drop's ring (spread r0 from (x0, y0), strength a) to the height map.
SUB RP_Drop (hm() AS SINGLE, x0!, y0!, r0!, a!, lam!)
    DIM xa&, xb&, ya&, yb&, x&, y&, d!, t!, reach!, tw!
    tw! = 6.2831853 / lam!
    reach! = r0! + lam! * 2.5
    xa& = _MAX(0, INT(x0! - reach!)): xb& = _MIN(W& - 1, INT(x0! + reach!))
    ya& = _MAX(0, INT(y0! - reach!)): yb& = _MIN(H& - 1, INT(y0! + reach!))
    FOR y& = ya& TO yb&
        FOR x& = xa& TO xb&
            d! = SQR((x& - x0!) * (x& - x0!) + (y& - y0!) * (y& - y0!))
            t! = (d! - r0!) / (lam! * 1.3)
            IF ABS(t!) < 2.2 THEN
                ' the front leads; the rings inside it are weaker
                hm(y& * W& + x&) = hm(y& * W& + x&) + SIN((d! - r0!) * tw!) * EXP(-t! * t!) * a! * _MIN(1, d! / lam!)
            END IF
        NEXT x&
    NEXT y&
END SUB

'' A colour as "#RRGGBBAA" (for a ramp).
FUNCTION RP_Hex$ (c~&)
    RP_Hex$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2) + RIGHT$("0" + HEX$(_ALPHA32(c~&)), 2)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
