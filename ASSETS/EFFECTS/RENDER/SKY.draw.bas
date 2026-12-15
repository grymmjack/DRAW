'' SKY - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > RENDER > SKY): a sky from
'' the zenith down to a glowing horizon at the bottom of the picture. SKY picks the time
'' (or SPACE: a nebula, stars and a ringed planet); CLOUDS how much of it is cloud and
'' CLOUD SIZE how big, lit from the sun; SUN X / SUN Y (% of the picture) put the sun
'' (the moon at NIGHT, a planet in SPACE). STARS shows in the dark skies.

'$DRAW:EFFECT
'$UX:INPUT TIME SELECT DAY|MORNING|SUNSET|DUSK|NIGHT|SPACE|OVERCAST|ALIEN DAY "SKY"
'$UX:INPUT CLOUDS RANGE 0 100 40 1 "CLOUDS"
'$UX:INPUT CSIZE RANGE 20 600 160 1 "CLOUD SIZE"
'$UX:INPUT SUN CHECK TRUE "SUN / MOON / PLANET"
'$UX:INPUT SUNX RANGE 0 100 72 1 "SUN X (%)"
'$UX:INPUT SUNY RANGE 0 100 30 1 "SUN Y (%)"
'$UX:INPUT SUNSIZE RANGE 1 40 6 1 "SUN SIZE"
'$UX:INPUT STARS RANGE 0 100 50 1 "STARS"
'$UX:INPUT HAZE RANGE 0 100 50 1 "HORIZON GLOW"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT MODE SELECT REPLACE|BEHIND|OVER|INSIDE|MULTIPLY|SCREEN|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED SK_GX(0 TO 1023) AS SINGLE, SK_GY(0 TO 1023) AS SINGLE ' gradients (SK_Perlin)
DIM tm$, cov!, cs!, sunOn%, sx!, sy!, sr!, stars!, haze!, mode$, amt!, body%, space%, horzGlow!
DIM zen~&, mid~&, hor~&, sunC~&, glowC~&, litC~&, shdC~&, starK!, sunDim!
DIM x&, y&, i&, k%, t!, c~&, dx!, dy!, d!, g!, dist!, px!, pz!, f!, amp!, n!, tot!
DIM thr!, ox!, oy!, l!, occ!, lit!, rim!, a!, b!, mx!, my!, mz!, neb$, ex!, ey!, rr!
DIM ringA!, onPlanet%, s~&, tilt!, pr$, ce!, se!
DIM rowC(0 TO H& - 1) AS _UNSIGNED LONG, lutN(0 TO 255) AS _UNSIGNED LONG, lutP(0 TO 255) AS _UNSIGNED LONG
REDIM sb(0 TO W& * H& - 1) AS _UNSIGNED LONG, dm(0 TO W& * H& - 1) AS SINGLE
tm$ = UCASE$(FX_In$("TIME", "DAY"))
cov! = FX_Num!("CLOUDS", 40) / 100
cs! = _MAX(10, FX_Num!("CSIZE", 160))
sunOn% = FX_On%("SUN", -1)
sx! = FX_Num!("SUNX", 72) / 100 * W&: sy! = FX_Num!("SUNY", 30) / 100 * H&
sr! = _MAX(1, FX_Num!("SUNSIZE", 6) / 100 * _MIN(W&, H&) * 0.5)
stars! = FX_Num!("STARS", 50) / 100
haze! = FX_Num!("HAZE", 50) / 100
mode$ = FX_In$("MODE", "REPLACE")
amt! = FX_Num!("AMOUNT", 100) / 100
FX_SetSeed FX_Num!("SEED", 1)
SK_Init
sunDim! = 1: horzGlow! = 0
SELECT CASE tm$ ' the sky (zenith, middle, horizon), the sun and its glow, the clouds lit and in shadow
    CASE "MORNING"
        zen~& = FX_Hex~&("#3C6AB0"): mid~& = FX_Hex~&("#9CB0D0"): hor~& = FX_Hex~&("#F6D2A8")
        sunC~& = FX_Hex~&("#FFF8E0"): glowC~& = FX_Hex~&("#FFE4A8"): litC~& = FX_Hex~&("#FFF2E4"): shdC~& = FX_Hex~&("#8A92AE"): horzGlow! = 0.6
    CASE "SUNSET"
        zen~& = FX_Hex~&("#22265E"): mid~& = FX_Hex~&("#B44860"): hor~& = FX_Hex~&("#FFA448")
        sunC~& = FX_Hex~&("#FFF2B0"): glowC~& = FX_Hex~&("#FF9838"): litC~& = FX_Hex~&("#FFB476"): shdC~& = FX_Hex~&("#4E2C52"): horzGlow! = 1
    CASE "DUSK"
        zen~& = FX_Hex~&("#080C28"): mid~& = FX_Hex~&("#34285E"): hor~& = FX_Hex~&("#C8645C")
        sunC~& = FX_Hex~&("#FFD0A0"): glowC~& = FX_Hex~&("#E07050"): litC~& = FX_Hex~&("#D27A70"): shdC~& = FX_Hex~&("#221A38"): starK! = 0.45: horzGlow! = 0.8
    CASE "NIGHT"
        zen~& = FX_Hex~&("#02040C"): mid~& = FX_Hex~&("#08122C"): hor~& = FX_Hex~&("#1A2A4C")
        sunC~& = FX_Hex~&("#F2F0E6"): glowC~& = FX_Hex~&("#3A4C78"): litC~& = FX_Hex~&("#4C5874"): shdC~& = FX_Hex~&("#0C1018"): starK! = 1: body% = 1: sunDim! = 0.45
    CASE "SPACE"
        zen~& = FX_Hex~&("#000002"): mid~& = FX_Hex~&("#020208"): hor~& = FX_Hex~&("#04040C")
        sunC~& = FX_Hex~&("#FFFFFF"): glowC~& = FX_Hex~&("#203050"): starK! = 1.4: body% = 2: space% = -1: sunDim! = 0.2
    CASE "OVERCAST"
        zen~& = FX_Hex~&("#7C848E"): mid~& = FX_Hex~&("#A2A8B0"): hor~& = FX_Hex~&("#CACED2")
        sunC~& = FX_Hex~&("#F4F4F0"): glowC~& = FX_Hex~&("#E4E6E8"): litC~& = FX_Hex~&("#E6E8EC"): shdC~& = FX_Hex~&("#848A94"): sunDim! = 0.35
        cov! = 0.55 + cov! * 0.45
    CASE "ALIEN"
        zen~& = FX_Hex~&("#160830"): mid~& = FX_Hex~&("#6A2A88"): hor~& = FX_Hex~&("#F2B464")
        sunC~& = FX_Hex~&("#C8FFF0"): glowC~& = FX_Hex~&("#50E0C0"): litC~& = FX_Hex~&("#F4C4E4"): shdC~& = FX_Hex~&("#4A2868"): starK! = 0.3: horzGlow! = 0.6
    CASE ELSE ' day
        zen~& = FX_Hex~&("#2862BE"): mid~& = FX_Hex~&("#5C96DA"): hor~& = FX_Hex~&("#C0DAF0")
        sunC~& = FX_Hex~&("#FFFFF4"): glowC~& = FX_Hex~&("#FFF4D4"): litC~& = FX_Hex~&("#FFFFFF"): shdC~& = FX_Hex~&("#A2AEC4")
END SELECT
starK! = starK! * stars!
FOR y& = 0 TO H& - 1 ' the sky's colour, row by row
    t! = y& / _MAX(1, H& - 1)
    IF t! < 0.55 THEN c~& = FX_Mix~&(zen~&, mid~&, (t! / 0.55) ^ 1.2) ELSE c~& = FX_Mix~&(mid~&, hor~&, ((t! - 0.55) / 0.45) ^ 0.9)
    rowC(y&) = c~&
NEXT y&
IF space% THEN ' a nebula's colours, by the seed
    SELECT CASE INT(FX_Rnd! * 4)
        CASE 0: neb$ = "#00000000 #3A1060A0 #A03C9CD0 #FF90C0F0"
        CASE 1: neb$ = "#00000000 #0C3A5AA0 #1C8CA0D0 #A0F0E0F0"
        CASE 2: neb$ = "#00000000 #4A140CA0 #C0501CD0 #FFC070F0"
        CASE ELSE: neb$ = "#00000000 #1A2470A0 #6040B0D0 #E0A0F0F0"
    END SELECT
    FOR k% = 0 TO 255: lutN(k%) = FX_Ramp~&(k% / 255, neb$): NEXT k%
    SELECT CASE INT(FX_Rnd! * 3) ' the planet's bands
        CASE 0: pr$ = "#6A3C20 #C08A54 #E8C898 #A0683C #D8A870"
        CASE 1: pr$ = "#1C3C6A #4C80B8 #A0C8E8 #2C5C90 #78A8D8"
        CASE ELSE: pr$ = "#5A4A3A #9A8A70 #D0C4A8 #7A6A54 #B8AA90"
    END SELECT
    FOR k% = 0 TO 255: lutP(k%) = FX_Ramp~&(k% / 255, pr$): NEXT k%
END IF

' 1. the clouds' density (in perspective: smaller toward the horizon), or the nebula's
thr! = 0.78 - cov! * 0.5
FOR y& = 0 TO H& - 1
    dist! = (H& - y&) / H& * 1.6 + 0.22
    FOR x& = 0 TO W& - 1
        IF space% THEN
            px! = x& / cs!: pz! = y& / cs!
        ELSE
            px! = (x& - W& / 2) / cs! / dist! * 0.9: pz! = H& / cs! / dist! * 0.9
        END IF
        f! = 1: amp! = 1: n! = 0: tot! = 0
        FOR k% = 1 TO 5
            IF space% THEN
                n! = n! + ABS(SK_Perlin!(px! * f! + k% * 7.3, pz! * f! + k% * 3.1) - 0.5) * 2 * amp!
            ELSE
                n! = n! + (SK_Perlin!(px! * f! + k% * 7.3, pz! * f! + k% * 3.1) - 0.5) * amp!
            END IF
            tot! = tot! + amp!: f! = f! * 2.03: amp! = amp! * 0.5
        NEXT k%
        IF space% THEN
            t! = FX_Smooth!(0.3, 0.75, SK_Perlin!(x& / (cs! * 3) + 70, y& / (cs! * 3))) ' where the nebula is
            dm(y& * W& + x&) = FX_Clamp!(_MAX(0, (n! / tot! - 0.2) * 2.6) ^ 1.6 * cov! * 2.2 * t!, 0, 1)
        ELSE
            n! = 0.5 + n! / tot! * 1.7
            IF cov! > 0 THEN dm(y& * W& + x&) = FX_Smooth!(thr!, thr! + 0.2, n!) * FX_Smooth!(0.2, 0.45, dist!)
        END IF
    NEXT x&
NEXT y&

' 2. the sky: its colour, the sun's glow, the horizon, the nebula, the stars
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        c~& = rowC(y&)
        IF space% THEN
            c~& = FX_Over~&(c~&, lutN(CINT(dm(i&) * 255)))
        END IF
        IF sunOn% THEN
            dx! = x& - sx!: dy! = y& - sy!: d! = SQR(dx! * dx! + dy! * dy!)
            g! = (EXP(-d! / (sr! * 5)) * 0.55 + EXP(-d! / (sr! * 1.6)) * 0.45) * sunDim!
            IF horzGlow! > 0 THEN g! = g! + horzGlow! * haze! * 0.5 * EXP(-ABS(dx!) / (W& * 0.45)) * EXP(-(H& - y&) / (H& * 0.3))
            c~& = FX_Mix~&(c~&, glowC~&, FX_Clamp!(g!, 0, 1))
        END IF
        IF space% = 0 THEN c~& = FX_Mix~&(c~&, FX_Light~&(hor~&, 0.3), haze! * 0.6 * EXP(-(H& - y&) / (H& * 0.1)))
        IF starK! > 0 THEN
            t! = FX_Hash!(x&, y&, 7)
            IF t! < 0.0035 * starK! THEN
                b! = FX_Hash!(x&, y&, 8): b! = 0.25 + 0.75 * b! * b!
                b! = b! * (1 - dm(i&) * (1 + space%)) * FX_Smooth!(0.5, 0.15, FX_Lum!(c~&))
                IF b! > 0 THEN c~& = FX_Mix~&(c~&, FX_Mix~&(&HFFFFFFFF~&, &HFFBFD4FF~&, FX_Hash!(x&, y&, 9)), b!)
            END IF
        END IF
        sb(i&) = c~&
    NEXT x&
NEXT y&
IF starK! > 0 THEN ' a few bright stars, with a soft glow and a glint
    FOR k% = 1 TO CINT(W& * H& / 9000 * starK!)
        ox! = FX_Rnd! * W&: oy! = FX_Rnd! * H&: b! = 0.5 + FX_Rnd! * 0.5
        x& = INT(ox!): y& = INT(oy!)
        IF dm(y& * W& + x&) < 0.3 _ORELSE space% THEN
            IF FX_Lum!(sb(y& * W& + x&)) < 0.45 THEN SK_Star ox!, oy!, b!, sb()
        END IF
    NEXT k%
END IF

' 3. the sun, moon or planet, then the clouds over it all
tilt! = -0.38: ce! = COS(tilt!): se! = SIN(tilt!)
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        c~& = sb(i&)
        IF sunOn% THEN
            dx! = x& + 0.5 - sx!: dy! = y& + 0.5 - sy!: d! = SQR(dx! * dx! + dy! * dy!)
            onPlanet% = 0
            IF body% = 2 THEN ' a ring round the planet: behind it above, in front below
                ex! = dx! * ce! + dy! * se!: ey! = (-dx! * se! + dy! * ce!) / 0.28
                rr! = SQR(ex! * ex! + ey! * ey!) / sr!
                ringA! = 0
                IF rr! > 1.35 _ANDALSO rr! < 2.3 THEN
                    ringA! = (0.45 + 0.4 * SK_Perlin!(rr! * 9, 3.3)) * FX_Smooth!(1.35, 1.45, rr!) * FX_Smooth!(2.3, 2.15, rr!)
                    IF rr! > 1.78 _ANDALSO rr! < 1.86 THEN ringA! = ringA! * 0.2
                END IF
                IF ringA! > 0 _ANDALSO ey! < 0 THEN c~& = FX_Mix~&(c~&, lutP(170), ringA!)
            END IF
            IF d! < sr! + 1 THEN
                a! = FX_Clamp!(sr! - d! + 0.5, 0, 1)
                SELECT CASE body%
                    CASE 0 ' the sun: a bright disc, a touch darker at the rim
                        s~& = FX_Mix~&(sunC~&, glowC~&, (d! / sr!) ^ 4 * 0.35)
                    CASE 1 ' the moon: a lit sphere with darker seas, the dark side faint
                        mx! = dx! / sr!: my! = dy! / sr!: mz! = SQR(_MAX(0, 1 - mx! * mx! - my! * my!))
                        lit! = FX_Clamp!(-mx! * 0.82 - my! * 0.3 + mz! * 0.48, 0, 1)
                        n! = SK_Perlin!(mx! * 2.2 + 50, my! * 2.2) + (SK_Perlin!(mx! * 6 + 60, my! * 6) - 0.5) * 0.4
                        s~& = FX_Shade~&(sunC~&, 0.12 + 0.88 * FX_Smooth!(0, 0.25, lit!) * (1 - 0.22 * FX_Smooth!(0.48, 0.6, n!)))
                    CASE ELSE ' a planet: banded, lit from the top left
                        mx! = dx! / sr!: my! = dy! / sr!: mz! = SQR(_MAX(0, 1 - mx! * mx! - my! * my!))
                        n! = my! * 3.2 + (SK_Perlin!(mx! * 3 + 40, my! * 10) - 0.5) * 0.5
                        s~& = lutP(CINT((n! - INT(n!)) * 255))
                        lit! = FX_Clamp!(-mx! * 0.55 - my! * 0.45 + mz! * 0.7, 0, 1)
                        s~& = FX_Shade~&(s~&, 0.04 + 1.05 * lit!)
                        onPlanet% = -1
                END SELECT
                c~& = FX_Mix~&(c~&, s~&, a!)
            END IF
            IF body% = 2 _ANDALSO ringA! > 0 _ANDALSO ey! >= 0 THEN c~& = FX_Mix~&(c~&, lutP(170), ringA! * (1 - 0.5 * onPlanet%))
        END IF
        IF space% = 0 _ANDALSO dm(i&) > 0 THEN ' the clouds: lit on the side toward the sun
            l! = SQR((sx! - x&) ^ 2 + (sy! - y&) ^ 2) + 0.001
            ox! = (sx! - x&) / l! * _MIN(8, cs! * 0.035 + 1.5): oy! = (sy! - y&) / l! * _MIN(8, cs! * 0.035 + 1.5)
            occ! = 0
            FOR k% = 1 TO 5: occ! = occ! + SK_Dm!(dm(), x& + ox! * k%, y& + oy! * k%) * (1.2 - k% * 0.15): NEXT k%
            occ! = occ! / 3.75
            lit! = FX_Clamp!(1.15 - occ! * 1.2 + (1 - dm(i&)) * 0.15, 0, 1)
            IF sunOn% = 0 THEN lit! = 0.4 + lit! * 0.4
            s~& = FX_Mix~&(shdC~&, litC~&, lit!)
            IF sunOn% THEN ' a silver lining near the sun
                rim! = (1 - dm(i&)) * 2.5 * EXP(-l! / (sr! * 6)) * sunDim!
                s~& = FX_Mix~&(s~&, sunC~&, FX_Clamp!(rim!, 0, 1))
            END IF
            c~& = FX_Mix~&(c~&, s~&, FX_Clamp!(dm(i&) * 1.15, 0, 1))
        END IF
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' The density map at (x, y), 0 outside.
FUNCTION SK_Dm! (m() AS SINGLE, x!, y!)
    DIM xx&, yy&
    xx& = INT(x!): yy& = INT(y!)
    IF xx& < 0 _ORELSE yy& < 0 _ORELSE xx& >= W& _ORELSE yy& >= H& THEN EXIT FUNCTION
    SK_Dm! = m(yy& * W& + xx&)
END FUNCTION

'' A bright star at (x, y) into the sky buffer: a soft glow and a small cross.
SUB SK_Star (x!, y!, b!, sb() AS _UNSIGNED LONG)
    DIM i&, j&, d!, a!, r&
    r& = 4
    FOR j& = INT(y!) - r& TO INT(y!) + r&
        FOR i& = INT(x!) - r& TO INT(x!) + r&
            IF i& >= 0 _ANDALSO j& >= 0 _ANDALSO i& < W& _ANDALSO j& < H& THEN
                d! = SQR((i& + 0.5 - x!) ^ 2 + (j& + 0.5 - y!) ^ 2)
                a! = EXP(-d! * d! / 1.2) + 0.5 * EXP(-d! / 1.6) * (-(ABS(i& + 0.5 - x!) < 0.8) - (ABS(j& + 0.5 - y!) < 0.8)) * 0.5
                sb(j& * W& + i&) = FX_Mix~&(sb(j& * W& + i&), &HFFFFFFFF~&, FX_Clamp!(a! * b!, 0, 1))
            END IF
        NEXT i&
    NEXT j&
END SUB

'' The gradients of SK_Perlin, from the seeded table (after FX_SetSeed).
SUB SK_Init
    DIM k&
    FOR k& = 0 TO 1023
        SK_GX(k&) = COS(FX_PERM(k&) * 6.2831853 / 1024): SK_GY(k&) = SIN(FX_PERM(k&) * 6.2831853 / 1024)
    NEXT k&
END SUB

'' FX_Perlin's noise (0..1), about three times as fast: the gradients come from a table.
FUNCTION SK_Perlin! (x!, y!)
    DIM x0&, y0&, fx!, fy!, u!, v!, h&, a!, b!, c!, d!, xa&, xb&, ya&, yb&
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    u! = fx! * fx! * fx! * (fx! * (fx! * 6 - 15) + 10)
    v! = fy! * fy! * fy! * (fy! * (fy! * 6 - 15) + 10)
    xa& = x0& AND 1023: xb& = (x0& + 1) AND 1023: ya& = y0& AND 1023: yb& = (y0& + 1) AND 1023
    h& = FX_PERM(FX_PERM(xa&) + ya&): a! = SK_GX(h&) * fx! + SK_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xb&) + ya&): b! = SK_GX(h&) * (fx! - 1) + SK_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xa&) + yb&): c! = SK_GX(h&) * fx! + SK_GY(h&) * (fy! - 1)
    h& = FX_PERM(FX_PERM(xb&) + yb&): d! = SK_GX(h&) * (fx! - 1) + SK_GY(h&) * (fy! - 1)
    a! = a! + (b! - a!) * u!: c! = c! + (d! - c!) * u!
    SK_Perlin! = 0.5 + (a! + (c! - a!) * v!) * 0.7071
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
