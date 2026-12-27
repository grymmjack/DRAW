'' WATER DROPS - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > SHAPE > WATER DROPS):
'' beads of water on what is drawn (SHAPE) or all over the picture (EVERYWHERE). Each
'' drop bends what is under it like a lens, has a dark rim, a bright glint toward the
'' light, a glow on its far side and a soft shadow. SIZE / VARIETY / COVERAGE place them,
'' WOBBLE makes them less round, REFRACT how much they bend, COLOURS can tint the water.

'$DRAW:EFFECT
'$UX:INPUT SIZE RANGE 2 100 14 1 "SIZE"
'$UX:INPUT VARIETY RANGE 0 100 65 1 "VARIETY"
'$UX:INPUT COVERAGE RANGE 1 100 45 1 "COVERAGE"
'$UX:INPUT WOBBLE RANGE 0 100 30 1 "WOBBLE"
'$UX:INPUT WHERE SELECT SHAPE|EVERYWHERE SHAPE "WHERE"
'$UX:INPUT REFRACT RANGE 0 100 55 1 "REFRACT"
'$UX:INPUT EDGE RANGE 0 100 55 1 "RIM DARKNESS"
'$UX:INPUT SHINE RANGE 0 100 80 1 "SHINE"
'$UX:INPUT SHADOW RANGE 0 100 45 1 "SHADOW"
'$UX:INPUT COLORS SELECT CLEAR|BLUE|FG|COLOUR CLEAR "COLOURS"
'$UX:INPUT C1 COLOR #3080FF "COLOUR"
'$UX:INPUT ANGLE RANGE 0 359 135 1 "LIGHT ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
'$INCLUDE:'../FX-KIT.BI'

DIM sz!, variety!, cover!, wob!, onShape%, refr!, edge!, shine!, shadow!, cols$, tintC~&, tintA!
DIM ang!, lx!, ly!, i&, n&, k&, tries&, want&, nd&, cx!, cy!, r!, cs!, gw&, gh&, gx&, gy&, ok%
DIM area&, j&, sh!, c~&, oa&
sz! = _MAX(1, FX_Num!("SIZE", 14))
variety! = FX_Num!("VARIETY", 65) / 100
cover! = FX_Num!("COVERAGE", 45) / 100
wob! = FX_Num!("WOBBLE", 30) / 100
onShape% = (UCASE$(FX_In$("WHERE", "SHAPE")) <> "EVERYWHERE")
refr! = FX_Num!("REFRACT", 55) / 100
edge! = FX_Num!("EDGE", 55) / 100
shine! = FX_Num!("SHINE", 80) / 100
shadow! = FX_Num!("SHADOW", 45) / 100
ang! = FX_Num!("ANGLE", 135) * 3.14159265 / 180
lx! = COS(ang!): ly! = -SIN(ang!)
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "CLEAR"))
SELECT CASE cols$
    CASE "BLUE": tintC~& = &HFF3C8CE0~&: tintA! = 0.35
    CASE "FG": tintC~& = FX_FG~&: tintA! = 0.45
    CASE "COLOUR": tintC~& = FX_Color~&("C1", "#3080FF"): tintA! = 0.45
    CASE ELSE: tintC~& = &HFFFFFFFF~&: tintA! = 0
END SELECT

n& = W& * H&
FX_Distances
IF FX_HASCLEAR% = 0 THEN onShape% = 0 ' (all shape: the whole picture)

' place the drops: random spots, big ones rare, none overlapping (a grid finds neighbours)
FOR i& = 0 TO n& - 1
    IF onShape% = 0 _ORELSE _ALPHA32(FX_ORIG(i&)) >= 128 THEN area& = area& + 1
NEXT i&
want& = INT(cover! * cover! * 1.6 * area& / (3.14159 * sz! * sz! * (1 - variety! * 0.55) ^ 2) + 1)
IF want& > 20000 THEN want& = 20000
DIM DX(0 TO want&) AS SINGLE, DY(0 TO want&) AS SINGLE, DR(0 TO want&) AS SINGLE, DP(0 TO want&) AS SINGLE
cs! = sz! * 2 + 2
gw& = INT(W& / cs!) + 1: gh& = INT(H& / cs!) + 1
DIM cellN(0 TO gw& * gh& - 1) AS LONG, cellL(0 TO gw& * gh& - 1, 0 TO 15) AS LONG
tries& = want& * 6
FOR k& = 1 TO tries&
    IF nd& >= want& THEN EXIT FOR
    cx! = FX_Rnd! * W&: cy! = FX_Rnd! * H&
    r! = sz! * (1 - variety! * 0.85 * FX_Rnd! ^ 0.6)
    i& = INT(cy!) * W& + INT(cx!)
    ok% = -1
    IF onShape% THEN ok% = (FX_DIN(i&) >= r! * 0.5 + 1)
    IF ok% THEN ok% = WD_Free%(cx!, cy!, r!, cs!, gw&, gh&, cellN(), cellL(), DX(), DY(), DR())
    IF ok% THEN
        DX(nd&) = cx!: DY(nd&) = cy!: DR(nd&) = r!: DP(nd&) = FX_Rnd! * 6.283
        gx& = INT(cx! / cs!): gy& = INT(cy! / cs!)
        j& = gy& * gw& + gx&
        IF cellN(j&) < 16 THEN cellL(j&, cellN(j&)) = nd&: cellN(j&) = cellN(j&) + 1
        nd& = nd& + 1
    END IF
NEXT k&

' the shadows: each drop's soft shadow, cast away from the light
IF shadow! > 0 THEN
    DIM SH(0 TO n& - 1) AS SINGLE
    FOR k& = 0 TO nd& - 1
        WD_Shadow DX(k&) - lx! * DR(k&) * 0.3, DY(k&) - ly! * DR(k&) * 0.3, DR(k&), SH()
    NEXT k&
    FOR i& = 0 TO n& - 1
        sh! = SH(i&) * shadow! * 0.55
        IF sh! > 0.003 THEN
            c~& = PX(i&): oa& = _ALPHA32(c~&)
            IF onShape% THEN
                PX(i&) = FX_Shade~&(c~&, 1 - sh!) ' darker, still only where it is drawn
            ELSE
                PX(i&) = FX_Over~&(c~&, FX_Fade~&(&HFF000000~&, sh!))
            END IF
        END IF
    NEXT i&
END IF

' the drops
FOR k& = 0 TO nd& - 1
    WD_Drop DX(k&), DY(k&), DR(k&), DP(k&), wob!, refr!, edge!, shine!, lx!, ly!, tintC~&, tintA!, onShape%
NEXT k&
FX_Done

'' TRUE when a drop of radius r at (x, y) touches none placed yet.
FUNCTION WD_Free% (x!, y!, r!, cs!, gw&, gh&, cellN() AS LONG, cellL() AS LONG, DX() AS SINGLE, DY() AS SINGLE, DR() AS SINGLE)
    DIM gx&, gy&, a&, b&, j&, m&, q&
    gx& = INT(x! / cs!): gy& = INT(y! / cs!)
    FOR b& = _MAX(0, gy& - 1) TO _MIN(gh& - 1, gy& + 1)
        FOR a& = _MAX(0, gx& - 1) TO _MIN(gw& - 1, gx& + 1)
            j& = b& * gw& + a&
            FOR m& = 0 TO cellN(j&) - 1
                q& = cellL(j&, m&)
                IF (DX(q&) - x!) ^ 2 + (DY(q&) - y!) ^ 2 < (DR(q&) + r! + 1.5) ^ 2 THEN EXIT FUNCTION
            NEXT m&
        NEXT a&
    NEXT b&
    WD_Free% = -1
END FUNCTION

'' A soft round shadow of radius r at (x, y) into SH (the darker one wins).
SUB WD_Shadow (x!, y!, r!, SH() AS SINGLE)
    DIM xx&, yy&, d!, v!, rr!, i&
    rr! = r! * 1.05 + 2
    FOR yy& = _MAX(0, INT(y! - rr!)) TO _MIN(H& - 1, INT(y! + rr!))
        FOR xx& = _MAX(0, INT(x! - rr!)) TO _MIN(W& - 1, INT(x! + rr!))
            d! = SQR((xx& + 0.5 - x!) ^ 2 + (yy& + 0.5 - y!) ^ 2)
            v! = 1 - FX_Smooth!(r! * 0.55, rr!, d!)
            i& = yy& * W& + xx&
            IF v! > SH(i&) THEN SH(i&) = v!
        NEXT xx&
    NEXT yy&
END SUB

'' One drop at (x, y), radius r: a lens with a rim, a glint and a glow (see the header).
SUB WD_Drop (x!, y!, r!, ph!, wob!, refr!, edge!, shine!, lx!, ly!, tintC~&, tintA!, onShape%)
    DIM xx&, yy&, i&, dx!, dy!, d!, th!, re!, q!, cov!, nx!, ny!, nz!, l!, s~&, c~&, a!, rr!
    DIM rim!, cau!, sp!, hx!, hy!, hz!, oa!, lit!, g!
    rr! = r! * (1 + wob! * 0.2) + 1
    hx! = lx! * 0.55: hy! = ly! * 0.55: hz! = 1.8: l! = SQR(hx! * hx! + hy! * hy! + hz! * hz!)
    hx! = hx! / l!: hy! = hy! / l!: hz! = hz! / l!
    FOR yy& = _MAX(0, INT(y! - rr!)) TO _MIN(H& - 1, INT(y! + rr!))
        FOR xx& = _MAX(0, INT(x! - rr!)) TO _MIN(W& - 1, INT(x! + rr!))
            i& = yy& * W& + xx&
            oa! = _ALPHA32(FX_ORIG(i&)) / 255
            IF onShape% = 0 _ORELSE oa! > 0 THEN
                dx! = xx& + 0.5 - x!: dy! = yy& + 0.5 - y!
                d! = SQR(dx! * dx! + dy! * dy!)
                th! = _ATAN2(dy!, dx!)
                ' a not-quite-round outline
                re! = r! * (1 + wob! * (0.1 * SIN(2 * th! + ph!) + 0.06 * SIN(3 * th! + ph! * 1.7)))
                cov! = FX_Cov!(re! - d! + 0.5)
                IF cov! > 0 THEN
                    q! = FX_Clamp!(d! / re!, 0, 0.999)
                    ' a flattened dome: steep only at its rim
                    nz! = SQR(1 - q! * q!) * 1.3
                    IF d! > 0 THEN nx! = dx! / d! * q!: ny! = dy! / d! * q! ELSE nx! = 0: ny! = 0
                    l! = SQR(nx! * nx! + ny! * ny! + nz! * nz!): nx! = nx! / l!: ny! = ny! / l!: nz! = nz! / l!
                    ' the lens: it shows what is around it, squeezed in (and flipped, bent hard)
                    s~& = FX_Sample~&(xx& + 0.5 + nx! * re! * refr! * 2.4 - 0.5, yy& + 0.5 + ny! * re! * refr! * 2.4 - 0.5, onShape%)
                    IF onShape% _ANDALSO _ALPHA32(s~&) < 255 THEN s~& = FX_Over~&(FX_ORIG(i&), s~&)
                    IF tintA! > 0 THEN s~& = FX_Mix~&(s~&, FX_Shade~&(tintC~&, 0.4 + FX_Lum!(s~&) * 0.9) AND &HFFFFFF OR (s~& AND &HFF000000~&), tintA!)
                    lit! = -(nx! * lx! + ny! * ly!) ' > 0 on the side away from the light
                    ' a lens is a little brighter inside, and the light comes out on its far side
                    c~& = FX_Shade~&(s~&, 1.06)
                    cau! = FX_Smooth!(0.35, 0.85, q!) * (1 - FX_Smooth!(0.88, 1, q!)) * FX_Clamp!(lit!, 0, 1)
                    c~& = FX_Light~&(c~&, cau! * 0.55)
                    ' the dark rim, heaviest toward the light
                    rim! = FX_Smooth!(0.62, 1, q!) * edge! * (0.55 + 0.45 * FX_Clamp!(-lit! + 0.3, 0, 1))
                    c~& = FX_Over~&(c~&, FX_Fade~&(&HFF000814~&, FX_Clamp!(rim! * 0.9, 0, 0.95)))
                    ' the glint toward the light, and a small one across from it
                    sp! = (_MAX(0, nx! * hx! + ny! * hy! + nz! * hz!)) ^ 90 * 1.4
                    g! = (_MAX(0, -nx! * hx! - ny! * hy! + nz! * hz!)) ^ 300 * 0.35
                    sp! = FX_Clamp!((sp! + g!) * shine!, 0, 1)
                    c~& = FX_Over~&(c~&, FX_Fade~&(&HFFFFFFFF~&, sp!))
                    IF onShape% THEN
                        a! = oa!
                    ELSE
                        ' water on clear: just a hint of body, its rim and glints show
                        a! = _MAX(_ALPHA32(c~&) / 255, 0.12 + rim! * 0.8 + sp!)
                    END IF
                    c~& = FX_Fade~&(c~& OR &HFF000000~&, FX_Clamp!(a!, 0, 1))
                    PX(i&) = FX_Mix~&(PX(i&), c~&, cov!)
                END IF
            END IF
        NEXT xx&
    NEXT yy&
END SUB

'$INCLUDE:'../FX-KIT.BM'
