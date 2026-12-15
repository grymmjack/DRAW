'' REPTILE-SKIN - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > REPTILE
'' SKIN): domed, glossy scales lit from LIGHT. PATTERN: lizard, gecko (big bumps among
'' small beads), snake (rows of keeled scales) or crocodile (plates). SIZE is a scale's
'' size, RELIEF its depth, GLOSS its shine, BLOTCHES the darker markings across them.
'' COLOURS: a skin, FG/BG, or the picture's own colours.

'$DRAW:EFFECT
'$UX:INPUT PATTERN SELECT LIZARD|GECKO|SNAKE|CROCODILE LIZARD "PATTERN"
'$UX:INPUT SIZE RANGE 4 80 12 1 "SIZE"
'$UX:INPUT RELIEF RANGE 0 100 60 1 "RELIEF"
'$UX:INPUT GLOSS RANGE 0 100 50 1 "GLOSS"
'$UX:INPUT BLOTCHES RANGE 0 100 50 1 "BLOTCHES"
'$UX:INPUT BSIZE RANGE 2 20 6 1 "BLOTCH SIZE"
'$UX:INPUT LIGHT RANGE 0 359 135 1 "LIGHT ANGLE"
'$UX:INPUT ANGLE RANGE 0 359 0 1 "ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT COLORS SELECT GREEN|DESERT|PYTHON|CROCODILE|GOLD|BLUE|RED|FG/BG|PICTURE GREEN "COLOURS"
'$UX:INPUT MODE SELECT REPLACE|INSIDE|OVER|BEHIND|MULTIPLY|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED RS_ID&, RS_CX!, RS_CY!, RS_D1!
DIM pat$, sz!, relief!, gloss!, blot!, bsz!, lang!, ang!, cols$, mode$, amt!, ramp$, usePic%
DIM n&, x&, y&, i&, k&, ca!, sa!, cx!, cy!, u!, v!, e!, h!, t!, m!, bx!, by!, e2!, big%
DIM c~&, sc~&, lx!, ly!, lz!, gx!, gy!, nx!, ny!, nz!, l!, dif!, spec!, hx!, hy!, rx!, ry!, ao!

pat$ = UCASE$(FX_In$("PATTERN", "LIZARD"))
sz! = _MAX(4, FX_Num!("SIZE", 12))
relief! = FX_Num!("RELIEF", 60) / 100
gloss! = FX_Num!("GLOSS", 50) / 100
blot! = FX_Num!("BLOTCHES", 50) / 100
bsz! = FX_Num!("BSIZE", 6)
lang! = FX_Num!("LIGHT", 135) * 3.14159265 / 180
ang! = FX_Num!("ANGLE", 0) * 3.14159265 / 180
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "GREEN"))
mode$ = UCASE$(FX_In$("MODE", "REPLACE"))
amt! = FX_Num!("AMOUNT", 100) / 100
SELECT CASE cols$
    CASE "DESERT": ramp$ = "#4A3420 #8A6A44 #B89468 #E0C898"
    CASE "PYTHON": ramp$ = "#1E160C #4E3A20 #9A7C48 #D8C088"
    CASE "CROCODILE": ramp$ = "#1E2614 #36421E #56603A #848C58"
    CASE "GOLD": ramp$ = "#4A2E06 #946814 #D4A836 #FFF0A0"
    CASE "BLUE": ramp$ = "#081638 #1A4282 #3C84C8 #A0DCFF"
    CASE "RED": ramp$ = "#300808 #78160E #C03C1E #F0A060"
    CASE "FG/BG": ramp$ = RS_Hex$(FX_BG~&) + " " + RS_Hex$(FX_FG~&)
    CASE "PICTURE": usePic% = -1: ramp$ = "#606060 #A0A0A0"
    CASE ELSE: ramp$ = "#142E10 #2E6420 #62A034 #C8DC64"
END SELECT
DIM SHARED RS_LUT(0 TO 255) AS _UNSIGNED LONG
FOR k& = 0 TO 255: RS_LUT(k&) = FX_Ramp~&(k& / 255, ramp$): NEXT k&

' each cell's point: how far it wanders from the cell's middle (-0.5..0.5)
DIM SHARED RS_JX(0 TO 255, 0 TO 255) AS SINGLE, RS_JY(0 TO 255, 0 TO 255) AS SINGLE
FOR y& = 0 TO 255
    FOR x& = 0 TO 255: RS_JX(x&, y&) = FX_Rnd! - 0.5: RS_JY(x&, y&) = FX_Rnd! - 0.5: NEXT x&
NEXT y&

n& = W& * H&
DIM hm(0 TO n& - 1) AS SINGLE, col(0 TO n& - 1) AS _UNSIGNED LONG
ca! = COS(ang!): sa! = SIN(ang!): cx! = W& / 2: cy! = H& / 2
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        u! = (x& - cx!) * ca! + (y& - cy!) * sa! + 5000
        v! = -(x& - cx!) * sa! + (y& - cy!) * ca! + 5000
        ' e: how far (pixels) to the scale's edge; h: its height (0 in the groove, ~1 on top)
        SELECT CASE pat$
            CASE "GECKO"
                ' big round bumps here and there, small beads between
                e2! = RS_Vor!(u! / (sz! * 2.6), v! / (sz! * 2.6), 0.7, 0) * sz! * 2.6
                big% = (FX_Hash!(RS_ID& AND 1023, RS_ID& \ 1024, 7) > 0.55) _ANDALSO RS_D1! < 0.36
                IF big% THEN
                    t! = 1 - RS_D1! / 0.36
                    e! = t! * sz! * 0.9
                    h! = SQR(t!) * 0.9 + t! * 0.2
                ELSE
                    e! = RS_Vor!(u! / (sz! * 0.6), v! / (sz! * 0.6), 0.8, 0) * sz! * 0.6
                    h! = SQR(FX_Clamp!(e! / (sz! * 0.25), 0, 1)) * 0.7
                    e2! = 0
                END IF
            CASE "SNAKE"
                ' keeled scales in offset rows, each rising to its free (lower) edge
                e! = RS_Vor!(u! / sz!, v! / (sz! * 0.8), 0.12, 1) * sz! * 0.8
                hx! = (u! / sz! - RS_CX!): hy! = (v! / (sz! * 0.8) - RS_CY!)
                t! = FX_Clamp!(e! / (sz! * 0.3), 0, 1)
                h! = SQR(t!) * 0.75 + hy! * 0.5 + (1 - _MIN(1, ABS(hx!) * 6)) * 0.12 * t!
            CASE "CROCODILE"
                ' square plates in rows, wobbly, each with a keel along it; wrinkled joints
                hx! = u! + (FX_Noise!(u! / (sz! * 1.5), v! / (sz! * 1.5)) - 0.5) * sz! * 0.7
                hy! = v! + (FX_Noise!(u! / (sz! * 1.5) + 70, v! / (sz! * 1.5)) - 0.5) * sz! * 0.7
                e! = RS_Plates!(hx!, hy!, sz! * 2, sz! * 1.7) - sz! * 0.08
                t! = FX_Clamp!(e! / (sz! * 0.4), 0, 1)
                rx! = (hx! - RS_CX!) / (sz! * 0.9): ry! = (hy! - RS_CY!) / (sz! * 0.85)
                h! = SQR(t!) * 0.6 + FX_Clamp!(1 - ABS(rx!) * 2.2 - ry! * ry! * 0.6, 0, 1) * 0.55 * t!
                IF e! < 0 THEN h! = (FX_Noise!(u! / 1.6, v! / 3) - 0.5) * 0.25 ' the wrinkles between plates
            CASE ELSE ' LIZARD
                e! = RS_Vor!(u! / sz!, v! / sz!, 0.75, 0) * sz!
                t! = FX_Clamp!(e! / (sz! * 0.5), 0, 1)
                h! = SQR(t! * (2 - t!)) * 0.6 + FX_Clamp!(1 - RS_D1! * 1.6, 0, 1) * 0.4
        END SELECT
        h! = h! + (FX_Noise!(u! / 1.7, v! / 1.7) - 0.5) * 0.05 ' fine skin texture
        hm(i&) = h!
        ' the colour: blotches across the skin, a tone per scale, dark in the grooves
        IF pat$ = "CROCODILE" _ORELSE pat$ = "GECKO" THEN bx! = u!: by! = v! ELSE bx! = RS_CX! * sz!: by! = RS_CY! * sz!
        m! = FX_Noise!(bx! / (sz! * bsz!) + 300, by! / (sz! * bsz!)) * 0.7 + FX_Noise!(bx! / (sz! * bsz! * 0.45), by! / (sz! * bsz! * 0.45) + 300) * 0.3
        t! = 0.62 + (m! - 0.5) * blot! * 2.4 * -1 - blot! * 0.12
        t! = t! + (FX_Hash!(RS_ID& AND 1023, RS_ID& \ 1024, 4) - 0.5) * 0.22
        IF pat$ = "GECKO" _ANDALSO big% THEN t! = t! + 0.12
        IF usePic% THEN
            sc~& = FX_ORIG(i&): IF _ALPHA32(sc~&) = 0 THEN sc~& = RS_LUT(FX_Clamp!(t!, 0, 1) * 255)
            sc~& = FX_Shade~&(sc~&, 0.75 + t! * 0.4)
        ELSE
            sc~& = RS_LUT(FX_Clamp!(t!, 0, 1) * 255)
        END IF
        ao! = 0.55 + 0.45 * FX_Smooth!(0, sz! * 0.22 + 1, e! + e2!)
        col(i&) = FX_Shade~&(sc~&, ao!)
    NEXT x&
NEXT y&

' lit: diffuse from LIGHT, and a wet highlight (GLOSS)
lx! = COS(lang!) * 0.65: ly! = -SIN(lang!) * 0.65: lz! = 0.76
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        gx! = (hm(y& * W& + _MIN(W& - 1, x& + 1)) - hm(y& * W& + _MAX(0, x& - 1))) * 0.5
        gy! = (hm(_MIN(H& - 1, y& + 1) * W& + x&) - hm(_MAX(0, y& - 1) * W& + x&)) * 0.5
        nx! = -gx! * relief! * sz! * 0.45: ny! = -gy! * relief! * sz! * 0.45: nz! = 1
        l! = SQR(nx! * nx! + ny! * ny! + 1)
        nx! = nx! / l!: ny! = ny! / l!: nz! = nz! / l!
        dif! = _MAX(0, nx! * lx! + ny! * ly! + nz! * lz!)
        ' the highlight: the light reflected toward the viewer (0, 0, 1)
        t! = 2 * dif! * nz! - lz!
        spec! = FX_Clamp!(t!, 0, 1) ^ (8 + gloss! * 40) * gloss! * 1.1
        c~& = FX_Shade~&(col(i&), 0.28 + dif! * 0.9)
        c~& = FX_Light~&(c~&, FX_Clamp!(spec!, 0, 0.9))
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' Voronoi scales: the distance (cells) from (x, y) to its scale's edge. rows: points on
'' offset rows (a lattice) rather than one per square. Sets RS_ID&, RS_D1! (to the middle)
'' and RS_CX!, RS_CY! (the middle, in cells). The points' wander comes from RS_JX / RS_JY.
FUNCTION RS_Vor! (x!, y!, jit!, rows%)
    DIM cx&, cy&, i&, j&, px!, py!, d!, best!, mx!, my!, mi&, mj&, ex!, ey!, ll!, md!, sh!
    cx& = INT(x!): cy& = INT(y!)
    best! = 99
    FOR j& = cy& - 1 TO cy& + 1
        IF rows% _ANDALSO (j& AND 1) THEN sh! = 1 ELSE sh! = 0.5
        FOR i& = cx& - 1 TO cx& + 1
            px! = i& + sh! + RS_JX(i& AND 255, j& AND 255) * jit! - x!
            py! = j& + 0.5 + RS_JY(i& AND 255, j& AND 255) * jit! - y!
            d! = px! * px! + py! * py!
            IF d! < best! THEN best! = d!: mx! = px!: my! = py!: mi& = i&: mj& = j&
        NEXT i&
    NEXT j&
    md! = 99
    FOR j& = mj& - 1 TO mj& + 1
        IF rows% _ANDALSO (j& AND 1) THEN sh! = 1 ELSE sh! = 0.5
        FOR i& = mi& - 1 TO mi& + 1
            IF i& <> mi& _ORELSE j& <> mj& THEN
                px! = i& + sh! + RS_JX(i& AND 255, j& AND 255) * jit! - x!
                py! = j& + 0.5 + RS_JY(i& AND 255, j& AND 255) * jit! - y!
                ex! = px! - mx!: ey! = py! - my!
                ll! = SQR(ex! * ex! + ey! * ey!)
                IF ll! > 0.0001 THEN
                    d! = ((mx! + px!) * 0.5 * ex! + (my! + py!) * 0.5 * ey!) / ll!
                    IF d! < md! THEN md! = d!
                END IF
            END IF
        NEXT i&
    NEXT j&
    RS_ID& = (mj& AND 1023) * 1024 + (mi& AND 1023)
    RS_D1! = SQR(best!)
    RS_CX! = x! + mx!: RS_CY! = y! + my!
    RS_Vor! = md!
END FUNCTION

'' Plates in rows rowH high, about bw wide: the distance (pixels) from (u, v) to the
'' plate's edge; sets RS_ID& and RS_CX!, RS_CY! (the plate's middle, in pixels).
FUNCTION RS_Plates! (u!, v!, bw!, rowH!)
    DIM j&, k&, k0&, shiftX!, e0!, e1!, xx!, d!, dx!, dy!, rr!
    j& = INT(v! / rowH!)
    shiftX! = FX_Hash!(j& AND 1023, 5, 10) * bw!
    xx! = u! - shiftX!
    k0& = INT(xx! / bw!)
    FOR k& = k0& - 1 TO k0& + 1
        e0! = k& * bw! + (FX_Hash!(k& AND 1023, j& AND 1023, 11) - 0.5) * bw! * 0.8
        e1! = (k& + 1) * bw! + (FX_Hash!((k& + 1) AND 1023, j& AND 1023, 11) - 0.5) * bw! * 0.8
        IF xx! >= e0! _ANDALSO xx! < e1! THEN EXIT FOR
    NEXT k&
    IF k& > k0& + 1 THEN k& = k0&: e0! = k& * bw!: e1! = e0! + bw!
    dx! = _MIN(xx! - e0!, e1! - xx!)
    dy! = _MIN(v! - j& * rowH!, (j& + 1) * rowH! - v!)
    rr! = rowH! * 0.3 ' rounded corners
    IF dx! < rr! _ANDALSO dy! < rr! THEN d! = rr! - SQR((rr! - dx!) * (rr! - dx!) + (rr! - dy!) * (rr! - dy!)) ELSE d! = _MIN(dx!, dy!)
    RS_ID& = (j& AND 1023) * 1024 + (k& AND 1023)
    RS_CX! = shiftX! + (e0! + e1!) / 2: RS_CY! = (j& + 0.5) * rowH!
    RS_Plates! = d!
END FUNCTION

'' A colour as "#RRGGBB" (for a ramp).
FUNCTION RS_Hex$ (c~&)
    RS_Hex$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
