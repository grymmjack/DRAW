'' TERRAIN - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > RENDER > TERRAIN): a map
'' of land and sea seen from above, lit like a relief map. STYLE picks the world's colours
'' (HEIGHT MAP: the heights in grey, to use elsewhere); SEA LEVEL floods it, MOUNTAINS
'' raises ridges, ISLAND keeps the sea round the edges, RELIEF and LIGHT FROM shade the
'' slopes, CONTOUR LINES draws lines of equal height. SEED makes another world.

'$DRAW:EFFECT
'$UX:INPUT STYLE SELECT EARTH|ATLAS|DESERT|ARCTIC|VOLCANIC|ALIEN|HEIGHT MAP|FG/BG EARTH "STYLE"
'$UX:INPUT SCALE RANGE 16 800 220 1 "SIZE"
'$UX:INPUT DETAIL RANGE 1 8 6 1 "DETAIL"
'$UX:INPUT ROUGH RANGE 20 80 50 1 "ROUGHNESS"
'$UX:INPUT MOUNT RANGE 0 100 45 1 "MOUNTAINS"
'$UX:INPUT SEA RANGE 0 100 45 1 "SEA LEVEL"
'$UX:INPUT ISLAND CHECK FALSE "ISLAND (SEA ROUND THE EDGES)"
'$UX:INPUT RELIEF RANGE 0 100 60 1 "RELIEF"
'$UX:INPUT LIGHT RANGE 0 359 315 1 "LIGHT FROM"
'$UX:INPUT CONTOURS RANGE 0 40 0 1 "CONTOUR LINES"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT MODE SELECT REPLACE|OVER|BEHIND|INSIDE|MULTIPLY|SCREEN|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED TR_GX(0 TO 1023) AS SINGLE, TR_GY(0 TO 1023) AS SINGLE ' gradients (TR_Perlin)
DIM sc!, oct%, gain!, mount!, sea!, island%, relief!, lang!, ncont%, style$, mode$, amt!
DIM land$, water$, x&, y&, i&, k%, f!, amp!, tot!, fb!, rg!, p!, hh!, ex!, ey!, e!
DIM gx!, gy!, nl!, lx!, ly!, lz!, sh!, t!, c~&, slope!, rock~&, snow~&, d!, cf!, cl!, gm!, flat%
DIM wt!, aa%, cov!, wc~&
DIM lutL(0 TO 255) AS _UNSIGNED LONG, lutW(0 TO 255) AS _UNSIGNED LONG
REDIM hm(0 TO W& * H& - 1) AS SINGLE
sc! = _MAX(4, FX_Num!("SCALE", 220))
oct% = FX_Num!("DETAIL", 6)
gain! = FX_Num!("ROUGH", 50) / 100
mount! = FX_Num!("MOUNT", 45) / 100
sea! = 0.18 + FX_Num!("SEA", 45) / 100 * 0.64
island% = FX_On%("ISLAND", 0)
relief! = FX_Num!("RELIEF", 60) / 100
lang! = FX_Num!("LIGHT", 315) * _PI / 180
ncont% = FX_Num!("CONTOURS", 0)
aa% = FX_On%("ANTIALIAS", 0) ' (not said: an older picture, as it was)
FX_SetSeed FX_Num!("SEED", 1)
TR_Init
style$ = UCASE$(FX_In$("STYLE", "EARTH"))
rock~& = FX_Hex~&("#7C7064"): snow~& = FX_Hex~&("#F4F6FA")
SELECT CASE style$ ' land: shore .. peaks; water: shallow .. deep
    CASE "ATLAS": land$ = "#78B464 #A8D088 #E4E0A0 #E0BC7C #C08850 #9A6440 #F4F0EC": water$ = "#C4E4F4 #8CC0E4 #5890C8 #34609C": rock~& = FX_Hex~&("#B08A64")
    CASE "DESERT": land$ = "#EAD29C #DEB878 #CC9C5C #B07A44 #8E5C34 #6E4428": water$ = "#3CB0A8 #208088 #105060": rock~& = FX_Hex~&("#9A6A44"): snow~& = FX_Hex~&("#E2C496")
    CASE "ARCTIC": land$ = "#C8D4DC #DCE6EE #EEF4F8 #FFFFFF": water$ = "#2A5878 #183C5C #0C2440": rock~& = FX_Hex~&("#6C7880")
    CASE "VOLCANIC": land$ = "#3A2C26 #2C221E #4A3A32 #5E4A3E #2A2220": water$ = "#FFF0A0 #FFB030 #F06010 #A01C04": rock~& = FX_Hex~&("#1C1614"): snow~& = FX_Hex~&("#8A8480")
    CASE "ALIEN": land$ = "#4AA890 #78C878 #C8E070 #E8B0E8 #B080F0": water$ = "#F070B0 #C03890 #601868": rock~& = FX_Hex~&("#6A5088"): snow~& = FX_Hex~&("#F8E0FF")
    CASE "HEIGHT MAP": land$ = "#000000 #FFFFFF": water$ = "#000000": flat% = -1
    CASE "FG/BG": land$ = TR_HexOf$(FX_FG~&) + " " + TR_HexOf$(FX_Light~&(FX_FG~&, 0.6)): water$ = TR_HexOf$(FX_Light~&(FX_BG~&, 0.25)) + " " + TR_HexOf$(FX_BG~&): rock~& = FX_Shade~&(FX_FG~&, 0.7): snow~& = FX_Light~&(FX_FG~&, 0.85)
    CASE ELSE: land$ = "#D8CC94 #6AA850 #3E8238 #2E6A2E #6E7A44 #8A7A66": water$ = "#48B0D0 #2478B0 #124C8C #0A2C60" ' earth
END SELECT
FOR k% = 0 TO 255: lutL(k%) = FX_Ramp~&(k% / 255, land$): lutW(k%) = FX_Ramp~&(k% / 255, water$): NEXT k%
mode$ = FX_In$("MODE", "REPLACE")
amt! = FX_Num!("AMOUNT", 100) / 100

' the heights: rolling fractal noise, and ridged noise from the same octaves for mountains
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        f! = 1 / sc!: amp! = 1: tot! = 0: fb! = 0: rg! = 0: wt! = 1
        FOR k% = 1 TO _MAX(1, oct%)
            p! = TR_Perlin!(x& * f! + k% * 17.1, y& * f! + k% * 31.7) - 0.5
            fb! = fb! + p! * amp! * wt!
            e! = 1 - ABS(p!) * 2.4: IF e! < 0 THEN e! = 0
            rg! = rg! + e! * e! * e! * amp! * wt!
            tot! = tot! + amp!: f! = f! * 2: amp! = amp! * gain!
            ' the fine detail grows with the height: smooth lowlands, rugged highlands
            IF k% = 2 THEN wt! = 0.3 + 0.9 * FX_Smooth!(sea! - 0.08, sea! + 0.3, 0.5 + fb! / tot! * 1.7)
        NEXT k%
        hh! = 0.5 + fb! / tot! * 1.7
        hh! = hh! + mount! * (rg! / tot! - 0.3) * 1.1 * FX_Smooth!(sea! - 0.02, sea! + 0.3, hh!)
        IF island% THEN
            ex! = (x& - W& / 2) / (W& / 2): ey! = (y& - H& / 2) / (H& / 2)
            hh! = hh! + 0.1 - 0.7 * FX_Smooth!(0.35, 1.05, SQR(ex! * ex! + ey! * ey!))
        END IF
        hm(y& * W& + x&) = hh!
    NEXT x&
NEXT y&

' colour by height, rock on the steep parts, snow on the peaks; lit from LIGHT FROM
lx! = COS(lang!) * 0.7: ly! = SIN(lang!) * 0.7: lz! = 0.7
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        hh! = hm(i&)
        gx! = (TR_At!(hm(), x& + 1, y&) - TR_At!(hm(), x& - 1, y&)) * sc! * 0.5
        gy! = (TR_At!(hm(), x&, y& + 1) - TR_At!(hm(), x&, y& - 1)) * sc! * 0.5
        gm! = SQR(gx! * gx! + gy! * gy!) / sc! * 2 ' height change over two pixels
        ' how much of the pixel is land: at the shore of a soft picture both
        IF hh! < sea! THEN cov! = 0 ELSE cov! = 1
        IF aa% _ANDALSO gm! > 0 THEN cov! = FX_Clamp!(0.5 + (hh! - sea!) / (gm! * 0.5), 0, 1)
        IF flat% THEN
            c~& = lutL(CINT(FX_Clamp!(hh!, 0, 1) * 255))
        ELSE
            IF cov! < 1 THEN ' water: deeper is darker, flat
                d! = FX_Clamp!((sea! - hh!) / (sea! * 0.55), 0, 1)
                c~& = lutW(CINT(d! * 255))
                c~& = FX_Mix~&(c~&, FX_Light~&(c~&, 0.35), FX_Smooth!(0.06, 0, d!) * 0.6) ' the shallows by the shore
                wc~& = c~&
            END IF
            IF cov! > 0 THEN
                t! = FX_Clamp!((hh! - sea!) / (1 - sea!) * 1.25, 0, 1)
                c~& = lutL(CINT(t! * 255))
                slope! = FX_Smooth!(1.2, 3.5, SQR(gx! * gx! + gy! * gy!) / (1 + relief!))
                c~& = FX_Mix~&(c~&, rock~&, slope! * 0.7 * FX_Smooth!(0.12, 0.35, t!))
                c~& = FX_Mix~&(c~&, snow~&, FX_Smooth!(0.8, 0.9, t! + (1 - slope!) * 0.05) * (1 - slope! * 0.6))
                nl! = SQR(gx! * gx! * relief! * relief! + gy! * gy! * relief! * relief! + 1)
                sh! = (-gx! * relief! * lx! - gy! * relief! * ly! + lz!) / nl!
                sh! = 0.35 + 0.95 * FX_Clamp!(sh!, 0, 1.2)
                c~& = FX_Shade~&(c~&, 1 + (sh! - 1) * _MIN(1, relief! * 1.4))
                IF cov! < 1 THEN c~& = FX_Mix~&(wc~&, c~&, cov!)
            END IF
        END IF
        IF ncont% > 0 _ANDALSO flat% = 0 THEN ' lines of equal height, a pixel wide at any slope
            cf! = hh! * ncont% * 1.4: cl! = ABS(cf! - CINT(cf!)) / _MAX(0.0001, gm! * ncont% * 1.4)
            IF cl! < 1 THEN
                IF hh! < sea! THEN c~& = FX_Mix~&(c~&, FX_Light~&(c~&, 0.3), (1 - cl!) * 0.5) ELSE c~& = FX_Mix~&(c~&, FX_Shade~&(c~&, 0.55), (1 - cl!) * 0.8)
            END IF
            IF ABS(hh! - sea!) < gm! * 0.7 THEN c~& = FX_Shade~&(c~&, 0.6) ' the coast line
        END IF
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' The height map at (x, y), the nearest edge pixel when outside.
FUNCTION TR_At! (m() AS SINGLE, x&, y&)
    DIM xx&, yy&
    xx& = x&: yy& = y&
    IF xx& < 0 THEN xx& = 0 ELSE IF xx& >= W& THEN xx& = W& - 1
    IF yy& < 0 THEN yy& = 0 ELSE IF yy& >= H& THEN yy& = H& - 1
    TR_At! = m(yy& * W& + xx&)
END FUNCTION

'' A colour as "#RRGGBBAA" (for a ramp).
FUNCTION TR_HexOf$ (c~&)
    TR_HexOf$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2) + RIGHT$("0" + HEX$(_ALPHA32(c~&)), 2)
END FUNCTION

'' The gradients of TR_Perlin, from the seeded table (after FX_SetSeed).
SUB TR_Init
    DIM k&
    FOR k& = 0 TO 1023
        TR_GX(k&) = COS(FX_PERM(k&) * 6.2831853 / 1024): TR_GY(k&) = SIN(FX_PERM(k&) * 6.2831853 / 1024)
    NEXT k&
END SUB

'' FX_Perlin's noise (0..1), about three times as fast: the gradients come from a table.
FUNCTION TR_Perlin! (x!, y!)
    DIM x0&, y0&, fx!, fy!, u!, v!, h&, a!, b!, c!, d!, xa&, xb&, ya&, yb&
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    u! = fx! * fx! * fx! * (fx! * (fx! * 6 - 15) + 10)
    v! = fy! * fy! * fy! * (fy! * (fy! * 6 - 15) + 10)
    xa& = x0& AND 1023: xb& = (x0& + 1) AND 1023: ya& = y0& AND 1023: yb& = (y0& + 1) AND 1023
    h& = FX_PERM(FX_PERM(xa&) + ya&): a! = TR_GX(h&) * fx! + TR_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xb&) + ya&): b! = TR_GX(h&) * (fx! - 1) + TR_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xa&) + yb&): c! = TR_GX(h&) * fx! + TR_GY(h&) * (fy! - 1)
    h& = FX_PERM(FX_PERM(xb&) + yb&): d! = TR_GX(h&) * (fx! - 1) + TR_GY(h&) * (fy! - 1)
    a! = a! + (b! - a!) * u!: c! = c! + (d! - c!) * u!
    TR_Perlin! = 0.5 + (a! + (c! - a!) * v!) * 0.7071
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
