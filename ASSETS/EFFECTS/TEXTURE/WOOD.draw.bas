'' WOOD - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > WOOD): wood grain.
'' WOOD picks the timber; CUT is how the board was sawn - FLAT (flat sawn) shows the arches
'' ("cathedrals"), QUARTER (quarter sawn) straight stripes, END GRAIN the log's rings. RING SPACING,
'' WAVINESS, FIBRE and KNOTS shape the figure; PLANK WIDTH lays it as boards (a floor, or
'' with END GRAIN a butcher block). MODE INSIDE paints it only where the layer is drawn.

'$DRAW:EFFECT
'$UX:INPUT SPECIES SELECT OAK|PINE|WALNUT|CHERRY|MAHOGANY|MAPLE|TEAK|EBONY|WEATHERED|FG/BG OAK "WOOD"
'$UX:INPUT CUT SELECT FLAT|QUARTER|END GRAIN FLAT "CUT"
'$UX:INPUT RINGS RANGE 2 80 10 1 "RING SPACING"
'$UX:INPUT WAVE RANGE 0 100 35 1 "WAVINESS"
'$UX:INPUT FIBRE RANGE 0 100 50 1 "FIBRE"
'$UX:INPUT KNOTS RANGE 0 12 1 1 "KNOTS"
'$UX:INPUT CONTRAST RANGE 0 200 100 5 "CONTRAST"
'$UX:INPUT PLANK RANGE 0 400 0 1 "PLANK WIDTH (0 = ONE BOARD)"
'$UX:INPUT ANGLE RANGE 0 359 0 1 "ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT MODE SELECT REPLACE|INSIDE|OVER|BEHIND|MULTIPLY|SCREEN|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED WD_GX(0 TO 1023) AS SINGLE, WD_GY(0 TO 1023) AS SINGLE ' gradients (WD_Perlin)
DIM sp!, wave!, fib!, nk%, plankW!, plankL!, ang!, ca!, sa!, cut%, mode$, amt!, con!
DIM ramp$, x&, y&, i&, k%, u!, v!, dx!, dy!, lu!, lv!, row&, col&, vin!, uin!, ds!
DIM tone!, seam!, pc!, d0!, dd!, wv!, r!, rc!, t!, lw!, tv!, fb!, pore!, kn!, e!, dk!, c~&
DIM cu!, cv!, dkb!, ut!, uo!
DIM lut(0 TO 255) AS _UNSIGNED LONG
sp! = _MAX(2, FX_Num!("RINGS", 10))
wave! = FX_Num!("WAVE", 35) / 100
fib! = FX_Num!("FIBRE", 50) / 100
nk% = FX_Num!("KNOTS", 1)
con! = FX_Num!("CONTRAST", 100) / 100
plankW! = FX_Num!("PLANK", 0)
ang! = FX_Num!("ANGLE", 0) * _PI / 180
FX_SetSeed FX_Num!("SEED", 1)
WD_Init
SELECT CASE UCASE$(FX_In$("CUT", "FLAT"))
    CASE "QUARTER": cut% = 1
    CASE "END GRAIN": cut% = 2
    CASE ELSE: cut% = 0
END SELECT
SELECT CASE UCASE$(FX_In$("SPECIES", "OAK")) ' late wood (dark) .. early wood (light)
    CASE "PINE": ramp$ = "#7A3E16 #B0682C #D9A260 #EFCB8E #F6DDAE"
    CASE "WALNUT": ramp$ = "#1E120A #3A2416 #5A3C26 #765236 #8A6444"
    CASE "CHERRY": ramp$ = "#4A1C0E #7A3418 #A0522E #BC6E44 #CC8458"
    CASE "MAHOGANY": ramp$ = "#2C0C08 #4C1A10 #6C2A1A #843A26 #944832"
    CASE "MAPLE": ramp$ = "#9C7448 #C49E70 #DEC29A #ECDABA #F4E8D0"
    CASE "TEAK": ramp$ = "#4A2C12 #74481E #9A6A34 #B4844A #C29660"
    CASE "EBONY": ramp$ = "#060504 #120E0C #201A16 #2E2620 #3A3028"
    CASE "WEATHERED": ramp$ = "#3C3934 #625E57 #8C877E #B0AAA0 #C8C2B8"
    CASE "FG/BG": ramp$ = WD_HexOf$(FX_BG~&) + " " + WD_HexOf$(FX_FG~&)
    CASE ELSE: ramp$ = "#4A2E16 #7A5430 #A47C4C #C49C68 #D6B482" ' oak
END SELECT
FOR k% = 0 TO 255: lut(k%) = FX_Ramp~&(k% / 255, ramp$): NEXT k%
mode$ = FX_In$("MODE", "REPLACE")
amt! = FX_Num!("AMOUNT", 100) / 100

' the knots: where (in the board's own u / v), how big
DIM ku!(0 TO 12), kv!(0 TO 12), kr!(0 TO 12)
FOR k% = 1 TO nk%
    ku!(k%) = (FX_Rnd! - 0.5) * W& * 0.9: kv!(k%) = (FX_Rnd! - 0.5) * H& * 0.9
    kr!(k%) = sp! * (0.6 + FX_Rnd! * 0.9) + 3
NEXT k%

ca! = COS(ang!): sa! = SIN(ang!)
IF plankW! > 0 THEN plankL! = plankW! * 6 ELSE plankL! = 1
d0! = sp! * 7: pc! = (FX_Rnd! - 0.5) * _MIN(W&, H&) * 0.4: uo! = (FX_Rnd! - 0.5) * W&: cu! = (FX_Rnd! - 0.5) * sp! * 4: cv! = (FX_Rnd! - 0.5) * sp! * 4
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        dx! = x& - W& / 2: dy! = y& - H& / 2
        u! = dx! * ca! + dy! * sa!: v! = -dx! * sa! + dy! * ca! ' u along the grain
        tone! = 1: seam! = 0: lu! = u!: lv! = v!: ut! = u! + uo!
        IF plankW! > 0 THEN ' boards: each its own piece of the log, joints between
            row& = INT(v! / plankW!): vin! = v! - row& * plankW!
            lu! = u! + FX_Hash!(row&, 7, 4) * plankL!
            col& = INT(lu! / plankL!): uin! = lu! - col& * plankL!
            ds! = _MIN(_MIN(vin!, plankW! - vin!), _MIN(uin!, plankL! - uin!))
            seam! = 0.75 * (1 - FX_Clamp!(ds! - 0.4, 0, 1)) + 0.25 * (1 - FX_Clamp!(ds! / 3, 0, 1))
            tone! = 0.86 + 0.28 * FX_Hash!(col&, row&, 5)
            lu! = uin! + FX_Hash!(col&, row&, 6) * 5000
            lv! = vin! - plankW! / 2
            pc! = (FX_Hash!(col&, row&, 8) - 0.5) * plankW! * 0.7
            d0! = sp! * (3 + 8 * FX_Hash!(col&, row&, 9))
            cu! = (FX_Hash!(col&, row&, 10) - 0.5) * plankW! * 2.5: cv! = (FX_Hash!(col&, row&, 11) - 0.5) * plankW! * 2.5
            ut! = uin! - plankL! / 2
            IF cut% = 2 THEN lu! = ut!
        END IF
        ' waviness: the grain lines bend (slow along the grain, quicker across it)
        IF cut% = 2 THEN
            wv! = (WD_Perlin!(lu! / (sp! * 6), lv! / (sp! * 6)) - 0.5) * 1.4 + (WD_Perlin!(lu! / (sp! * 2.5) + 9, lv! / (sp! * 2.5)) - 0.5) * 0.5
        ELSE
            wv! = (WD_Perlin!(lu! / (sp! * 14), lv! / (sp! * 4)) - 0.5) * 1.4 + (WD_Perlin!(lu! / (sp! * 5) + 9, lv! / (sp! * 1.6)) - 0.5) * 0.45
        END IF
        wv! = wv! * wave! * sp! * 2.2
        SELECT CASE cut%
            CASE 0 ' flat sawn: the face cuts the rings at a depth that drifts along the board
                dd! = d0! + ut! * 0.1 + sp! * 0.6 * (WD_Perlin!(lu! / (sp! * 22), 3.7) - 0.5) * 2
                r! = SQR((lv! - pc! + wv!) * (lv! - pc! + wv!) + dd! * dd!)
            CASE 1 ' quarter sawn: through the pith - straight
                r! = lv! - pc! + wv! + 10000
            CASE ELSE ' end grain: across the log
                r! = SQR((lu! - cu!) * (lu! - cu!) + (lv! - cv!) * (lv! - cv!)) + wv!
        END SELECT
        ' knots: the rings swell around them; the knot is darker, with rings of its own
        kn! = 0
        FOR k% = 1 TO nk% * -(cut% < 2)
            e! = ((u! - ku!(k%)) / (kr!(k%) * 2.4)) ^ 2 + ((v! - kv!(k%)) / kr!(k%)) ^ 2
            IF e! < 12 THEN
                r! = r! + kr!(k%) * 1.6 * EXP(-e!)
                dk! = SQR((u! - ku!(k%)) ^ 2 + (v! - kv!(k%)) ^ 2) / (kr!(k%) * 0.55)
                IF dk! < 1.3 _ANDALSO 1 - FX_Smooth!(0.75, 1.3, dk!) > kn! THEN kn! = 1 - FX_Smooth!(0.75, 1.3, dk!): dkb! = dk!
            END IF
        NEXT k%
        ' the rings: uneven widths, light early wood fading into a narrow dark late wood
        rc! = r! / sp!
        rc! = rc! + (WD_Perlin!(rc! * 0.29, 11.3) - 0.5) * 0.7
        t! = rc! - INT(rc!)
        lw! = (0.3 * t! + 0.7 * FX_Smooth!(0.5, 0.94, t!)) * (1 - FX_Smooth!(0.965, 1, t!))
        tv! = 1 - lw! * 0.8
        ' fibre and pores along the grain, and a broad streak of colour
        IF cut% = 2 THEN
            fb! = WD_Perlin!(lu! * 0.35, lv! * 0.35) - 0.5
            pore! = FX_Smooth!(0.66, 0.78, WD_Perlin!(lu! * 0.5 + 40, lv! * 0.5))
        ELSE
            fb! = (WD_Perlin!(lu! * 0.02, lv! * 0.55) - 0.5) + (WD_Perlin!(lu! * 0.05 + 30, lv! * 1.3) - 0.5) * 0.6
            pore! = FX_Smooth!(0.68, 0.8, WD_Perlin!(lu! * 0.12 + 40, lv! * 1.1))
        END IF
        tv! = tv! + fb! * fib! * 0.55 - pore! * fib! * 0.3 * (1 - lw!)
        IF cut% = 1 THEN ' quarter sawn: the rays show as pale flecks across the grain
            e! = WD_Perlin!(lu! / (sp! * 1.4) + 90, lv! / (sp! * 3) + lu! / (sp! * 6)) + (WD_Perlin!(lu! / (sp! * 0.5), lv! / sp!) - 0.5) * 0.5
            tv! = tv! + 0.16 * fib! * FX_Smooth!(0.68, 0.76, e!)
        END IF
        tv! = tv! + (WD_Perlin!(lu! / 260 + 70, lv! / 70) - 0.5) * 0.35
        IF kn! > 0 THEN
            t! = dkb! * 3.2: t! = t! - INT(t!)
            tv! = tv! * (1 - kn!) + (0.12 + 0.25 * FX_Smooth!(0.2, 0.8, t!)) * kn!
        END IF
        tv! = FX_Clamp!(0.55 + (tv! - 0.55) * con!, 0, 1)
        c~& = lut(CINT(tv! * 255))
        IF tone! <> 1 _ORELSE seam! > 0 THEN c~& = FX_Shade~&(c~&, tone! * (1 - seam! * 0.75))
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' A colour as "#RRGGBBAA" (for a ramp).
FUNCTION WD_HexOf$ (c~&)
    WD_HexOf$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2) + RIGHT$("0" + HEX$(_ALPHA32(c~&)), 2)
END FUNCTION

'' The gradients of WD_Perlin, from the seeded table (after FX_SetSeed).
SUB WD_Init
    DIM k&
    FOR k& = 0 TO 1023
        WD_GX(k&) = COS(FX_PERM(k&) * 6.2831853 / 1024): WD_GY(k&) = SIN(FX_PERM(k&) * 6.2831853 / 1024)
    NEXT k&
END SUB

'' FX_Perlin's noise (0..1), about three times as fast: the gradients come from a table.
FUNCTION WD_Perlin! (x!, y!)
    DIM x0&, y0&, fx!, fy!, u!, v!, h&, a!, b!, c!, d!, xa&, xb&, ya&, yb&
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    u! = fx! * fx! * fx! * (fx! * (fx! * 6 - 15) + 10)
    v! = fy! * fy! * fy! * (fy! * (fy! * 6 - 15) + 10)
    xa& = x0& AND 1023: xb& = (x0& + 1) AND 1023: ya& = y0& AND 1023: yb& = (y0& + 1) AND 1023
    h& = FX_PERM(FX_PERM(xa&) + ya&): a! = WD_GX(h&) * fx! + WD_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xb&) + ya&): b! = WD_GX(h&) * (fx! - 1) + WD_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xa&) + yb&): c! = WD_GX(h&) * fx! + WD_GY(h&) * (fy! - 1)
    h& = FX_PERM(FX_PERM(xb&) + yb&): d! = WD_GX(h&) * (fx! - 1) + WD_GY(h&) * (fy! - 1)
    a! = a! + (b! - a!) * u!: c! = c! + (d! - c!) * u!
    WD_Perlin! = 0.5 + (a! + (c! - a!) * v!) * 0.7071
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
