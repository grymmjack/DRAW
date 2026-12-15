'' LENS FLARE - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > RENDER > LENS FLARE):
'' a bright light at FLARE X / FLARE Y (% of the picture) as a camera lens sees it - a
'' glowing core, fine rays, and ghosts (rings, discs, hexagons) along the line through
'' the middle. LENS picks the look; RAYS and GHOSTS how strong they are; LIGHT its colour.
'' SCREEN / ADD brighten the picture; where it is see-through the flare is laid over it.

'$DRAW:EFFECT
'$UX:INPUT LENS SELECT 50MM|35MM|105MM|ZOOM|ANAMORPHIC|STARBURST 50MM "LENS"
'$UX:INPUT FX RANGE 0 100 30 1 "FLARE X (%)"
'$UX:INPUT FY RANGE 0 100 30 1 "FLARE Y (%)"
'$UX:INPUT BRIGHT RANGE 10 200 100 1 "BRIGHTNESS"
'$UX:INPUT SIZE RANGE 10 300 100 1 "SIZE"
'$UX:INPUT RAYS RANGE 0 100 50 1 "RAYS"
'$UX:INPUT GHOSTS RANGE 0 100 60 1 "GHOSTS"
'$UX:INPUT TINT SELECT NATURAL|WARM|COOL|FG|CUSTOM NATURAL "LIGHT"
'$UX:INPUT C1 COLOR #FFC080 "COLOUR (CUSTOM)"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT MODE SELECT SCREEN|ADD|OVER|REPLACE|BEHIND|INSIDE SCREEN "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

REDIM SHARED LF_R(0) AS SINGLE, LF_G(0) AS SINGLE, LF_B(0) AS SINGLE ' the light, per channel
DIM lens$, fx!, fy!, bright!, u!, rays!, ghosts!, tint$, mode$, amt!, cmode%
DIM tr!, tg!, tb!, x&, y&, i&, k%, n%, dx!, dy!, d!, th!, rc!, rg!, v!, rv!, sw!, sl!, nsp%
DIM ccx!, ccy!, ax!, ay!, gt!, gr!, gi!, gs%, gc~&, ringR!, ringW!, streak!, ana%, a!, c~&, s~&
DIM nghost%, src~&, q!, p!, mx!, lr!, lg!, lb!, dstA!, rayLen!, ch%, rr!
DIM tbl(0 TO 1439) AS SINGLE, sa!(1 TO 8), gtint(0 TO 5) AS _UNSIGNED LONG
REDIM LF_R(0 TO W& * H& - 1) AS SINGLE, LF_G(0 TO W& * H& - 1) AS SINGLE, LF_B(0 TO W& * H& - 1) AS SINGLE
lens$ = UCASE$(FX_In$("LENS", "50MM"))
fx! = FX_Num!("FX", 30) / 100 * W&: fy! = FX_Num!("FY", 30) / 100 * H&
bright! = FX_Num!("BRIGHT", 100) / 100
u! = _MIN(W&, H&) * FX_Num!("SIZE", 100) / 100
rays! = FX_Num!("RAYS", 50) / 100
ghosts! = FX_Num!("GHOSTS", 60) / 100
tint$ = UCASE$(FX_In$("TINT", "NATURAL"))
mode$ = UCASE$(FX_In$("MODE", "SCREEN"))
amt! = FX_Num!("AMOUNT", 100) / 100
cmode% = (mode$ <> "REPLACE" _ANDALSO mode$ <> "OVER" _ANDALSO mode$ <> "BEHIND" _ANDALSO mode$ <> "INSIDE")
FX_SetSeed FX_Num!("SEED", 1)

' the light's colour, and the ghosts' tints
tr! = 1: tg! = 0.94: tb! = 0.84
gtint(0) = FX_Hex~&("#40FF78"): gtint(1) = FX_Hex~&("#A060FF"): gtint(2) = FX_Hex~&("#FF9420")
gtint(3) = FX_Hex~&("#3098FF"): gtint(4) = FX_Hex~&("#FF4088"): gtint(5) = FX_Hex~&("#C8FF40")
SELECT CASE tint$
    CASE "WARM": tr! = 1: tg! = 0.78: tb! = 0.5: LF_Tint gtint(), FX_Hex~&("#FFA040")
    CASE "COOL": tr! = 0.7: tg! = 0.88: tb! = 1: LF_Tint gtint(), FX_Hex~&("#60A8FF")
    CASE "FG", "CUSTOM"
        IF tint$ = "FG" THEN c~& = FX_FG~& ELSE c~& = FX_Color~&("C1", "#FFC080")
        mx! = _MAX(1, _MAX(_RED32(c~&), _MAX(_GREEN32(c~&), _BLUE32(c~&))))
        tr! = 0.35 + 0.65 * _RED32(c~&) / mx!: tg! = 0.35 + 0.65 * _GREEN32(c~&) / mx!: tb! = 0.35 + 0.65 * _BLUE32(c~&) / mx!
        LF_Tint gtint(), c~&
END SELECT

' the lens: core, rays, streaks, a ring, how many ghosts
rc! = u! * 0.035: rg! = u! * 0.2: nghost% = 7: rayLen! = 0.55: ringR! = 0: ringW! = 0
SELECT CASE lens$
    CASE "35MM": rc! = u! * 0.04: nghost% = 9: rayLen! = 0.7: nsp% = 0
    CASE "105MM": rc! = u! * 0.05: rg! = u! * 0.3: nghost% = 4: rayLen! = 0.4: ringR! = u! * 0.42: ringW! = u! * 0.025
    CASE "ZOOM": nghost% = 12: ringR! = u! * 0.3: ringW! = u! * 0.012: rayLen! = 0.45
    CASE "ANAMORPHIC": ana% = -1: nghost% = 6: rayLen! = 0.3
    CASE "STARBURST": nsp% = 6: nghost% = 4: rayLen! = 0.6
        FOR k% = 1 TO 3: sa!(k%) = (k% - 1) * _PI / 3 + FX_Rnd! * 0.2: NEXT k%
END SELECT
IF nsp% = 0 _ANDALSO lens$ = "35MM" THEN ' two soft streaks
    nsp% = 4: sa!(1) = FX_Rnd! * _PI: sa!(2) = sa!(1) + _PI / 2
END IF
' the rays: a table round the light of thin random spikes
FOR k% = 1 TO 90
    th! = FX_Rnd! * 1440: sw! = 0.6 + FX_Rnd! * 3.5: v! = FX_Rnd! ^ 2
    FOR n% = -12 TO 12
        q! = th! + n%: p! = EXP(-(n% * n%) / (sw! * sw!)) * v!
        tbl((CLNG(q!) + 1440) MOD 1440) = tbl((CLNG(q!) + 1440) MOD 1440) + p!
    NEXT n%
NEXT k%

' 1. the core, its glow, rays, streaks and the ring - everywhere
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        dx! = x& + 0.5 - fx!: dy! = y& + 0.5 - fy!: d! = SQR(dx! * dx! + dy! * dy!)
        v! = 1.7 * EXP(-(d! / rc!) ^ 2) + 0.55 * (rg! / (d! + rg!)) ^ 2.2 + 0.08 * EXP(-d! / (u! * 0.9))
        IF rays! > 0 THEN
            th! = (_ATAN2(dy!, dx!) / (2 * _PI) + 1) * 1440
            k% = INT(th!) MOD 1440: q! = th! - INT(th!)
            rv! = tbl(k%) * (1 - q!) + tbl((k% + 1) MOD 1440) * q!
            v! = v! + rays! * 0.55 * rv! * EXP(-d! / (u! * rayLen!)) * (rc! * 4 / (d! + rc! * 4))
        END IF
        FOR k% = 1 TO nsp% \ 2 ' streaks: lines of light through it
            ax! = COS(sa!(k%)): ay! = SIN(sa!(k%))
            sl! = ABS(dx! * ax! + dy! * ay!): p! = ABS(-dx! * ay! + dy! * ax!)
            IF nsp% = 6 THEN
                v! = v! + 0.9 * EXP(-(p! / (u! * 0.004 + 0.6)) ^ 2) * EXP(-sl! / (u! * 0.3)) + 0.25 * EXP(-(p! / (u! * 0.02)) ^ 2) * EXP(-sl! / (u! * 0.12))
            ELSE
                v! = v! + 0.35 * EXP(-(p! / (u! * 0.008 + 0.6)) ^ 2) * EXP(-sl! / (u! * 0.2))
            END IF
        NEXT k%
        lr! = v! * tr!: lg! = v! * tg!: lb! = v! * tb!
        IF ana% THEN ' anamorphic: a long blue streak across, a thin bright line in it
            streak! = EXP(-(dy! / (u! * 0.012 + 0.7)) ^ 2) * EXP(-ABS(dx!) / (W& * 0.45)) * 0.9 + EXP(-(dy! / (u! * 0.05)) ^ 2) * EXP(-ABS(dx!) / (W& * 0.25)) * 0.25
            lr! = lr! + streak! * 0.35: lg! = lg! + streak! * 0.6: lb! = lb! + streak!
        END IF
        IF ringR! > 0 THEN ' a halo ring, the colours split at its edge
            FOR ch% = 0 TO 2
                rr! = ringR! * (1 + (ch% - 1) * 0.035)
                p! = EXP(-((d! - rr!) / ringW!) ^ 2) * 0.16 * ghosts!
                IF ch% = 0 THEN lr! = lr! + p! ELSE IF ch% = 1 THEN lg! = lg! + p! ELSE lb! = lb! + p!
            NEXT ch%
        END IF
        LF_R(i&) = lr!: LF_G(i&) = lg!: LF_B(i&) = lb!
    NEXT x&
NEXT y&

' 2. the ghosts: along the line from the light through the middle (and past it)
ccx! = W& / 2: ccy! = H& / 2
FOR k% = 1 TO nghost% * -(ghosts! > 0)
    gt! = -0.6 + FX_Rnd! * 2.8
    IF k% = 1 THEN gt! = 1.0 + FX_Rnd! * 0.3
    gr! = u! * (0.015 + FX_Rnd! ^ 1.8 * 0.11)
    gi! = ghosts! * (0.12 + FX_Rnd! * 0.26) * (0.03 * u! / gr!) ^ 0.35
    gs% = INT(FX_Rnd! * 3) ' 0 a soft disc, 1 a ring, 2 a hexagon (the iris)
    IF lens$ = "ZOOM" _ANDALSO k% MOD 3 = 0 THEN gs% = 2
    gc~& = gtint(INT(FX_Rnd! * 6))
    LF_Ghost fx! + (ccx! - fx!) * gt!, fy! + (ccy! - fy!) * gt!, gr!, gi!, gs%, gc~&, ana%
NEXT k%

' 3. the light as colour (bright, with its strength as alpha), laid on the picture
FOR i& = 0 TO W& * H& - 1
    lr! = LF_R(i&) * bright!: lg! = LF_G(i&) * bright!: lb! = LF_B(i&) * bright!
    mx! = _MAX(lr!, _MAX(lg!, lb!))
    IF mx! > 0.002 THEN
        a! = FX_Clamp!(mx!, 0, 1)
        src~& = _RGBA32(FX_C255&(lr! / a! * 255), FX_C255&(lg! / a! * 255), FX_C255&(lb! / a! * 255), FX_C255&(a! * 255))
        IF mx! > 1 THEN src~& = FX_Mix~&(src~&, &HFFFFFFFF~&, FX_Clamp!((mx! - 1) * 0.5, 0, 1)) ' burnt to white
    ELSE
        src~& = 0
    END IF
    IF mode$ = "REPLACE" THEN
        s~& = src~&
    ELSE
        s~& = FX_Blend~&(PX(i&), src~&, mode$, 1)
        dstA! = _ALPHA32(PX(i&)) / 255
        IF cmode% _ANDALSO dstA! < 1 THEN s~& = FX_Over~&(s~&, FX_Fade~&(src~&, 1 - dstA!)) ' on the clear part: over it
    END IF
    PX(i&) = FX_Mix~&(PX(i&), s~&, amt!)
NEXT i&
FX_Done

'' The ghosts' tints, all leaning toward c.
SUB LF_Tint (g() AS _UNSIGNED LONG, c~&)
    DIM k%
    FOR k% = 0 TO 5: g(k%) = FX_Mix~&(g(k%), c~&, 0.6): NEXT k%
END SUB

'' A ghost at (x, y), radius r, strength s: shape 0 a soft disc, 1 a ring, 2 a hexagon;
'' squashed tall for an anamorphic lens.
SUB LF_Ghost (gx!, gy!, r!, s!, shape%, c~&, ana%)
    DIM x0&, x1&, y0&, y1&, i&, j&, dx!, dy!, d!, v!, ax!, ay!, sy!, cr!, cg!, cb!
    IF ana% THEN sy! = 0.55 ELSE sy! = 1
    cr! = _RED32(c~&) / 255: cg! = _GREEN32(c~&) / 255: cb! = _BLUE32(c~&) / 255
    x0& = _MAX(0, INT(gx! - r! - 2)): x1& = _MIN(W& - 1, INT(gx! + r! + 2))
    y0& = _MAX(0, INT(gy! - r! / sy! - 2)): y1& = _MIN(H& - 1, INT(gy! + r! / sy! + 2))
    FOR j& = y0& TO y1&
        FOR i& = x0& TO x1&
            dx! = i& + 0.5 - gx!: dy! = (j& + 0.5 - gy!) * sy!
            IF shape% = 2 THEN ' a hexagon's distance from its middle
                ax! = ABS(dx!): ay! = ABS(dy!)
                d! = _MAX(ax! * 0.8660254 + ay! * 0.5, ay!) / 0.8660254 * 0.92
            ELSE
                d! = SQR(dx! * dx! + dy! * dy!)
            END IF
            IF d! < r! + 1 THEN
                v! = FX_Clamp!(r! - d! + 0.8, 0, 1) ' a soft but clean edge
                SELECT CASE shape%
                    CASE 0: v! = v! * (0.35 + 0.65 * (d! / r!) ^ 2) ' brighter toward the rim
                    CASE 1: v! = v! * (0.08 + EXP(-((r! - d!) / (r! * 0.12 + 0.6)) ^ 2))
                    CASE ELSE: v! = v! * (0.55 + 0.45 * d! / r!)
                END SELECT
                v! = v! * s!
                LF_R(j& * W& + i&) = LF_R(j& * W& + i&) + v! * cr!
                LF_G(j& * W& + i&) = LF_G(j& * W& + i&) + v! * cg!
                LF_B(j& * W& + i&) = LF_B(j& * W& + i&) + v! * cb!
            END IF
        NEXT i&
    NEXT j&
END SUB

'$INCLUDE:'../FX-KIT.BM'
