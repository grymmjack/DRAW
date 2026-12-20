'' BRUSHED METAL - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > BRUSHED
'' METAL): metal with fine streaks from the brush. METAL picks it (FG: the foreground
'' colour as metal); BRUSHING the way it was brushed - LINEAR, CIRCULAR (spun round the
'' middle), RADIAL, or SWIRLS (rows of overlapping spun circles, "engine turned"). GRAIN
'' and STREAK LENGTH shape the streaks; SHEEN the bands of light; SCRATCHES adds wear.

'$DRAW:EFFECT
'$UX:INPUT METAL SELECT STEEL|ALUMINIUM|TITANIUM|CHROME|GUNMETAL|GOLD|BRASS|COPPER|BRONZE|FG STEEL "METAL"
'$UX:INPUT KIND SELECT LINEAR|CIRCULAR|RADIAL|SWIRLS LINEAR "BRUSHING"
'$UX:INPUT BRIGHT RANGE 0 100 55 1 "BRIGHTNESS"
'$UX:INPUT GRAIN RANGE 0 100 50 1 "GRAIN"
'$UX:INPUT STREAK RANGE 1 100 40 1 "STREAK LENGTH"
'$UX:INPUT SHEEN RANGE 0 100 50 1 "SHEEN"
'$UX:INPUT SCRATCH RANGE 0 100 10 1 "SCRATCHES"
'$UX:INPUT SWIRL RANGE 8 200 40 1 "SWIRL SIZE"
'$UX:INPUT ANGLE RANGE 0 359 0 1 "ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT MODE SELECT REPLACE|INSIDE|OVER|BEHIND|MULTIPLY|SCREEN|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED BM_GX(0 TO 1023) AS SINGLE, BM_GY(0 TO 1023) AS SINGLE ' gradients (BM_Perlin)
DIM bright!, grain!, slen!, sheen!, scr!, swirl!, ang!, ca!, sa!, kind%, mode$, amt!, ramp$
DIM x&, y&, i&, k&, dx!, dy!, u!, v!, r!, th!, al!, ac!, n!, sh!, t!, w!, n2!, bestK&
DIM cx&, cy&, gx&, gy&, ox!, oy!, rr!, ordr&, best&, la!, sx!, sy!, ex!, ey!, sw!, sv!
DIM x0&, x1&, y0&, y1&, ddx!, ddy!, l2!, q!, d!
DIM lut(0 TO 255) AS _UNSIGNED LONG
REDIM vm(0 TO W& * H& - 1) AS SINGLE
bright! = FX_Num!("BRIGHT", 55) / 100
grain! = FX_Num!("GRAIN", 50) / 100
slen! = _MAX(1, FX_Num!("STREAK", 40))
sheen! = FX_Num!("SHEEN", 50) / 100
scr! = FX_Num!("SCRATCH", 10) / 100
swirl! = _MAX(4, FX_Num!("SWIRL", 40))
ang! = FX_Num!("ANGLE", 0) * _PI / 180
FX_SetSeed FX_Num!("SEED", 1)
BM_Init
SELECT CASE UCASE$(FX_In$("KIND", "LINEAR"))
    CASE "CIRCULAR": kind% = 1
    CASE "RADIAL": kind% = 2
    CASE "SWIRLS": kind% = 3
    CASE ELSE: kind% = 0
END SELECT
SELECT CASE UCASE$(FX_In$("METAL", "STEEL")) ' shadow .. highlight
    CASE "ALUMINIUM": ramp$ = "#4A4E54 #8C9198 #C4C8CE #E6E8EC #FFFFFF"
    CASE "TITANIUM": ramp$ = "#3A3C42 #6C6E78 #9EA0AA #C8C8D0 #ECECF2"
    CASE "CHROME": ramp$ = "#14161A #50565E #A6AEB8 #E4E8EE #FFFFFF"
    CASE "GUNMETAL": ramp$ = "#16181C #2C3036 #484E56 #6A717A #9098A2"
    CASE "GOLD": ramp$ = "#4A3208 #8A621A #C89A3A #EAC870 #FFF0B8"
    CASE "BRASS": ramp$ = "#3E3010 #7A6428 #B09848 #D6C278 #F4E6B0"
    CASE "COPPER": ramp$ = "#3A160A #7A3618 #B4623A #DC9068 #F8C8A8"
    CASE "BRONZE": ramp$ = "#2A1A0C #5A3C1C #8A6234 #B48A54 #D8B488"
    CASE "FG": ramp$ = BM_HexOf$(FX_Shade~&(FX_FG~&, 0.25)) + " " + BM_HexOf$(FX_Shade~&(FX_FG~&, 0.6)) + " " + BM_HexOf$(FX_FG~&) + " " + BM_HexOf$(FX_Light~&(FX_FG~&, 0.5)) + " #FFFFFF"
    CASE ELSE: ramp$ = "#30343A #6A7078 #A4AAB2 #D0D4DA #F4F6F8" ' steel
END SELECT
FOR k& = 0 TO 255: lut(k&) = FX_Ramp~&(k& / 255, ramp$): NEXT k&
mode$ = FX_In$("MODE", "REPLACE")
amt! = FX_Num!("AMOUNT", 100) / 100
ca! = COS(ang!): sa! = SIN(ang!)
sw! = swirl! * 0.78 ' a swirl's radius (they overlap: no gaps)

FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        dx! = x& - W& / 2 + 0.5: dy! = y& - H& / 2 + 0.5
        u! = dx! * ca! + dy! * sa!: v! = -dx! * sa! + dy! * ca!
        SELECT CASE kind%
            CASE 0 ' linear: along u
                al! = u!: ac! = v!
                sh! = 0.5 + 0.5 * COS((u! / _MAX(W&, H&)) * 5.2 + 0.6) * (0.75 + 0.25 * COS(v! / _MAX(W&, H&) * 3))
            CASE 1, 2 ' round the middle / out from it
                r! = SQR(u! * u! + v! * v!): th! = _ATAN2(v!, u!)
                IF kind% = 1 THEN al! = th! * 160: ac! = r! ELSE al! = r!: ac! = th! * 160
                sh! = ABS(SIN(th! - 0.785)) ^ 2.5
                IF kind% = 2 THEN sh! = 0.5 + 0.5 * COS(r! / _MAX(W&, H&) * 9)
            CASE ELSE ' swirls: the last-drawn circle that holds the pixel is on top
                gx& = INT((u! + 10000) / swirl!): gy& = INT((v! + 10000) / swirl!)
                best& = -1: bestK& = 0
                FOR cy& = gy& - 1 TO gy& + 1
                    FOR cx& = gx& - 1 TO gx& + 1
                        ox! = (cx& + 0.5) * swirl! - 10000: oy! = (cy& + 0.5) * swirl! - 10000
                        rr! = SQR((u! - ox!) ^ 2 + (v! - oy!) ^ 2)
                        ordr& = cy& * 4096 + cx&
                        IF rr! < sw! _ANDALSO ordr& > best& THEN best& = ordr&: ddx! = u! - ox!: ddy! = v! - oy!: r! = rr!: bestK& = cx& * 31 + cy& * 17
                    NEXT cx&
                NEXT cy&
                th! = _ATAN2(ddy!, ddx!)
                al! = th! * 60 + bestK& * 50: ac! = r! + bestK& * 13
                sh! = ABS(SIN(th! - 0.785)) ^ 1.3
                sh! = sh! * (0.75 + 0.25 * FX_Smooth!(sw!, sw! * 0.85, r!)) ' the rim of the circle above
        END SELECT
        ' the streaks: slow along the brushing, quick across it, at three sizes
        n! = (BM_Perlin!(al! / slen!, ac! * 0.45) - 0.5) * 1.0
        n! = n! + (BM_Perlin!(al! / (slen! * 0.4) + 17, ac! * 1.3) - 0.5) * 0.7
        n! = n! + (BM_Perlin!(al! / (slen! * 3) + 31, ac! * 0.12) - 0.5) * 0.6
        IF kind% = 1 THEN ' the round seam: blend with the noise a turn on
            IF th! < -2.6 THEN
                w! = FX_Smooth!(-2.6, -_PI, th!): t! = al! + 2 * _PI * 160
                n2! = (BM_Perlin!(t! / slen!, ac! * 0.45) - 0.5) * 1.0 + (BM_Perlin!(t! / (slen! * 0.4) + 17, ac! * 1.3) - 0.5) * 0.7 + (BM_Perlin!(t! / (slen! * 3) + 31, ac! * 0.12) - 0.5) * 0.6
                n! = n! * (1 - w! * 0.5) + n2! * w! * 0.5
            ELSEIF th! > 2.6 THEN
                w! = FX_Smooth!(2.6, _PI, th!): t! = al! - 2 * _PI * 160
                n2! = (BM_Perlin!(t! / slen!, ac! * 0.45) - 0.5) * 1.0 + (BM_Perlin!(t! / (slen! * 0.4) + 17, ac! * 1.3) - 0.5) * 0.7 + (BM_Perlin!(t! / (slen! * 3) + 31, ac! * 0.12) - 0.5) * 0.6
                n! = n! * (1 - w! * 0.5) + n2! * w! * 0.5
            END IF
        END IF
        vm(i&) = 0.2 + bright! * 0.55 + (sh! - 0.5) * sheen! * 0.6 + n! * grain! * 0.45 + (FX_Hash!(x&, y&, 5) - 0.5) * grain! * 0.06
    NEXT x&
NEXT y&

' scratches: fine lines, a little lighter or darker, mostly near the brushing's way
FOR k& = 1 TO CLNG(scr! * scr! * 160)
    la! = (FX_Rnd! * 0.15 + 0.03) * _MAX(W&, H&)
    t! = ang! + (FX_Rnd! - 0.5) * (0.5 + 2.5 * FX_Rnd!)
    sx! = FX_Rnd! * W&: sy! = FX_Rnd! * H&: ex! = sx! + COS(t!) * la!: ey! = sy! + SIN(t!) * la!
    sv! = (FX_Rnd! - 0.35) * 0.3
    x0& = _MAX(0, INT(_MIN(sx!, ex!)) - 1): x1& = _MIN(W& - 1, INT(_MAX(sx!, ex!)) + 1)
    y0& = _MAX(0, INT(_MIN(sy!, ey!)) - 1): y1& = _MIN(H& - 1, INT(_MAX(sy!, ey!)) + 1)
    ddx! = ex! - sx!: ddy! = ey! - sy!: l2! = ddx! * ddx! + ddy! * ddy! + 0.0001
    FOR y& = y0& TO y1&
        FOR x& = x0& TO x1&
            q! = FX_Clamp!(((x& + 0.5 - sx!) * ddx! + (y& + 0.5 - sy!) * ddy!) / l2!, 0, 1)
            d! = SQR((sx! + q! * ddx! - x& - 0.5) ^ 2 + (sy! + q! * ddy! - y& - 0.5) ^ 2)
            IF d! < 1 THEN vm(y& * W& + x&) = vm(y& * W& + x&) + sv! * (1 - d!) * (1 - ABS(q! - 0.5) * 1.4)
        NEXT x&
    NEXT y&
NEXT k&

FOR i& = 0 TO W& * H& - 1
    PX(i&) = FX_Blend~&(PX(i&), lut(CINT(FX_Clamp!(vm(i&), 0, 1) * 255)), mode$, amt!)
NEXT i&
FX_Done

'' A colour as "#RRGGBBAA" (for a ramp).
FUNCTION BM_HexOf$ (c~&)
    BM_HexOf$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2) + RIGHT$("0" + HEX$(_ALPHA32(c~&)), 2)
END FUNCTION

'' The gradients of BM_Perlin, from the seeded table (after FX_SetSeed).
SUB BM_Init
    DIM k&
    FOR k& = 0 TO 1023
        BM_GX(k&) = COS(FX_PERM(k&) * 6.2831853 / 1024): BM_GY(k&) = SIN(FX_PERM(k&) * 6.2831853 / 1024)
    NEXT k&
END SUB

'' FX_Perlin's noise (0..1), about three times as fast: the gradients come from a table.
FUNCTION BM_Perlin! (x!, y!)
    DIM x0&, y0&, fx!, fy!, u!, v!, h&, a!, b!, c!, d!, xa&, xb&, ya&, yb&
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    u! = fx! * fx! * fx! * (fx! * (fx! * 6 - 15) + 10)
    v! = fy! * fy! * fy! * (fy! * (fy! * 6 - 15) + 10)
    xa& = x0& AND 1023: xb& = (x0& + 1) AND 1023: ya& = y0& AND 1023: yb& = (y0& + 1) AND 1023
    h& = FX_PERM(FX_PERM(xa&) + ya&): a! = BM_GX(h&) * fx! + BM_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xb&) + ya&): b! = BM_GX(h&) * (fx! - 1) + BM_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xa&) + yb&): c! = BM_GX(h&) * fx! + BM_GY(h&) * (fy! - 1)
    h& = FX_PERM(FX_PERM(xb&) + yb&): d! = BM_GX(h&) * (fx! - 1) + BM_GY(h&) * (fy! - 1)
    a! = a! + (b! - a!) * u!: c! = c! + (d! - c!) * u!
    BM_Perlin! = 0.5 + (a! + (c! - a!) * v!) * 0.7071
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
