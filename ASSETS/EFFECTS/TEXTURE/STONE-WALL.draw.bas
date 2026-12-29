'' STONE-WALL - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > STONE WALL):
'' a wall of stones set in mortar, lit from LIGHT. KIND: rubble, cobbles, flagstones,
'' dry stone (no mortar), ashlar blocks or bricks. SIZE is a stone's size, MORTAR the
'' joint's width, ROUNDNESS how worn the edges are, ROUGHNESS the stone's surface, RELIEF
'' how deep it all looks. COLOURS: a stone, FG/BG, or the picture's own colours.

'$DRAW:EFFECT
'$UX:INPUT KIND SELECT RUBBLE|COBBLES|FLAGSTONE|DRY STONE|ASHLAR|BRICK RUBBLE "KIND"
'$UX:INPUT SIZE RANGE 6 200 40 1 "SIZE"
'$UX:INPUT MORTAR RANGE 0 30 4 1 "MORTAR"
'$UX:INPUT ROUND RANGE 0 100 50 1 "ROUNDNESS"
'$UX:INPUT ROUGH RANGE 0 100 40 1 "ROUGHNESS"
'$UX:INPUT RELIEF RANGE 0 100 60 1 "RELIEF"
'$UX:INPUT LIGHT RANGE 0 359 135 1 "LIGHT ANGLE"
'$UX:INPUT ANGLE RANGE 0 359 0 1 "ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT COLORS SELECT FIELDSTONE|GRANITE|SANDSTONE|SLATE|LIMESTONE|RED BRICK|MOSSY|FG/BG|PICTURE FIELDSTONE "COLOURS"
'$UX:INPUT MCOLOR COLOR #9A948A "MORTAR COLOUR"
'$UX:INPUT MODE SELECT REPLACE|INSIDE|OVER|BEHIND|MULTIPLY|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED SW_ID&, SW_CX!, SW_CY!
DIM kind$, sz!, mort!, rnd0!, rough!, relief!, lang!, ang!, cols$, mcol~&, mode$, amt!, ramp$
DIM n&, x&, y&, i&, k&, ca!, sa!, cx!, cy!, u!, v!, e!, h!, t!, bev!, jit!, sty!, mossy%, usePic%
DIM c~&, sc~&, lx!, ly!, lz!, gx!, gy!, nx!, ny!, nz!, l!, dif!, spec!, ao!, mot!, cov!, dc!, mc~&, mh!, aa%

kind$ = UCASE$(FX_In$("KIND", "RUBBLE"))
sz! = _MAX(6, FX_Num!("SIZE", 40))
mort! = FX_Num!("MORTAR", 4)
rnd0! = FX_Num!("ROUND", 50) / 100
rough! = FX_Num!("ROUGH", 40) / 100
relief! = FX_Num!("RELIEF", 60) / 100
lang! = FX_Num!("LIGHT", 135) * 3.14159265 / 180
ang! = FX_Num!("ANGLE", 0) * 3.14159265 / 180
aa% = FX_On%("ANTIALIAS", 0) ' (not said: an older picture, as it was)
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "FIELDSTONE"))
mcol~& = FX_Color~&("MCOLOR", "#9A948A")
mode$ = UCASE$(FX_In$("MODE", "REPLACE"))
amt! = FX_Num!("AMOUNT", 100) / 100
SELECT CASE cols$
    CASE "GRANITE": ramp$ = "#5E5C5C #7C7A78 #9A9894 #6C6A6E #B0ACA6"
    CASE "SANDSTONE": ramp$ = "#A8865A #C4A274 #B08C60 #D4B88C #9A7A50"
    CASE "SLATE": ramp$ = "#343840 #464C56 #3A3E46 #545A64 #2C3036"
    CASE "LIMESTONE": ramp$ = "#B8B098 #CCC4AC #C0B8A0 #DAD2BC #ACA48E"
    CASE "RED BRICK": ramp$ = "#7E3424 #9A4430 #8A3A28 #A8543A #6E2C1E"
    CASE "MOSSY": ramp$ = "#6A6A60 #7E7A6C #5E6250 #8A8676 #707060": mossy% = -1
    CASE "FG/BG": ramp$ = SW_Hex$(FX_FG~&) + " " + SW_Hex$(FX_Mix~&(FX_FG~&, FX_BG~&, 0.5))
    CASE "PICTURE": usePic% = -1: ramp$ = "#808080"
    CASE ELSE: ramp$ = "#7A7060 #8E7E68 #6A6A68 #A09078 #5E5648 #847C70"
END SELECT
DIM SHARED SW_LUT(0 TO 255) AS _UNSIGNED LONG
FOR k& = 0 TO 255: SW_LUT(k&) = FX_Ramp~&(k& / 255, ramp$): NEXT k&

' the shapes: per KIND, how irregular the stones are and how they are set
jit! = 0.9: sty! = 1
SELECT CASE kind$
    CASE "COBBLES": jit! = 0.55
    CASE "FLAGSTONE": jit! = 1
    CASE "DRY STONE": jit! = 0.8: sty! = 2.2: mort! = _MAX(mort!, 1.5)
END SELECT
bev! = 1 + sz! * (0.05 + rnd0! * 0.4) ' how far in from the edge a stone rounds over
IF kind$ = "COBBLES" THEN bev! = bev! * 1.8
IF kind$ = "FLAGSTONE" THEN bev! = bev! * 0.5

n& = W& * H&
DIM hm(0 TO n& - 1) AS SINGLE, col(0 TO n& - 1) AS _UNSIGNED LONG, stone(0 TO n& - 1) AS SINGLE
ca! = COS(ang!): sa! = SIN(ang!): cx! = W& / 2: cy! = H& / 2
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        u! = (x& - cx!) * ca! + (y& - cy!) * sa! + 5000
        v! = -(x& - cx!) * sa! + (y& - cy!) * ca! + 5000
        ' e: how far (pixels) to the stone's edge
        SELECT CASE kind$
            CASE "ASHLAR": e! = SW_Blocks!(u!, v!, sz! * 1.8, sz!, 0.7)
            CASE "BRICK": e! = SW_Blocks!(u!, v!, sz! * 2.1, sz!, 0)
            CASE ELSE: e! = SW_Vor!(u! / (sz! * sty!), v! / sz!, jit!) * sz!: SW_CX! = SW_CX! * sz! * sty!: SW_CY! = SW_CY! * sz!
        END SELECT
        e! = e! + (FX_Noise!(u! / 7, v! / 7) - 0.5) * (1 + rough! * 3) ' ragged edges
        ' the stone: rounded over near its edge, rough on top
        ' cov: how much of the pixel is stone, the rest is mortar
        IF e! < mort! / 2 THEN cov! = 0 ELSE cov! = 1
        IF aa% THEN cov! = FX_Clamp!(0.5 + e! - mort! / 2, 0, 1)
        IF cov! < 1 THEN mh! = -0.1 + (FX_Hash!(x&, y&, 7) - 0.5) * 0.08
        h! = mh!
        IF cov! > 0 THEN
            t! = FX_Clamp!((e! - mort! / 2) / bev!, 0, 1)
            h! = SQR(t!) * (2 - t!) * 0.8 + 0.2
            h! = h! + (FX_Noise!(u! / (sz! * 0.3) + 77, v! / (sz! * 0.3)) * 0.65 + FX_Noise!(u! / (sz! * 0.1) + 31, v! / (sz! * 0.1)) * 0.35 - 0.5) * rough! * 0.7
            h! = h! + (FX_Hash!(SW_ID& AND 1023, SW_ID& \ 1024, 9) - 0.5) * 0.15 ' some stand proud
            IF cov! < 1 THEN h! = mh! + (h! - mh!) * cov!
        END IF
        hm(i&) = h!
        stone(i&) = cov!
        ' its colour: one per stone, mottled; darker toward its edge
        IF cov! < 1 THEN
            c~& = FX_Shade~&(mcol~&, 0.72 + FX_Hash!(x&, y&, 8) * 0.22) ' set back, in the stones' shade
            IF kind$ = "DRY STONE" THEN c~& = FX_Shade~&(mcol~&, 0.25)
            mc~& = c~&
        END IF
        IF cov! > 0 THEN
            IF usePic% THEN
                ' the picture at the stone's middle (back from the wall's own turned coordinates)
                sc~& = FX_At~&(INT(cx! + (SW_CX! - 5000) * ca! - (SW_CY! - 5000) * sa!), INT(cy! + (SW_CX! - 5000) * sa! + (SW_CY! - 5000) * ca!))
                IF _ALPHA32(sc~&) = 0 THEN sc~& = FX_ORIG(i&)
                sc~& = FX_Mix~&(sc~&, FX_ORIG(i&), 0.3)
            ELSE
                sc~& = SW_LUT(FX_Hash!(SW_ID& AND 1023, SW_ID& \ 1024, 4) * 255)
            END IF
            mot! = 0.82 + FX_Noise!(u! / (sz! * 0.25), v! / (sz! * 0.25)) * 0.22 + (FX_Hash!(x&, y&, 5) - 0.5) * 0.1 * rough!
            ao! = 0.72 + 0.28 * FX_Smooth!(0, bev! * 1.2 + 2, e! - mort! / 2)
            c~& = FX_Shade~&(sc~&, mot! * ao!)
            IF mossy% THEN ' moss in the low places
                dc! = FX_Smooth!(0.55, 0.75, FX_Fbm!(u! / (sz! * 0.6), v! / (sz! * 0.6), 3, 0.5)) * (1 - FX_Smooth!(0, bev! * 2, e!))
                c~& = FX_Mix~&(c~&, _RGB32(70, 96, 40), dc! * 0.9)
            END IF
            IF cov! < 1 THEN c~& = FX_Mix~&(mc~&, c~&, cov!)
        END IF
        col(i&) = c~&
    NEXT x&
NEXT y&

' lit: the height's slope against the light
lx! = COS(lang!) * 0.7: ly! = -SIN(lang!) * 0.7: lz! = 0.7
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        gx! = (hm(y& * W& + _MIN(W& - 1, x& + 1)) - hm(y& * W& + _MAX(0, x& - 1))) * 0.5
        gy! = (hm(_MIN(H& - 1, y& + 1) * W& + x&) - hm(_MAX(0, y& - 1) * W& + x&)) * 0.5
        nx! = -gx! * relief! * sz! * 0.35: ny! = -gy! * relief! * sz! * 0.35: nz! = 1
        l! = SQR(nx! * nx! + ny! * ny! + 1)
        dif! = (nx! * lx! + ny! * ly! + nz! * lz!) / l!
        spec! = FX_Clamp!((dif! - 0.9) * 4, 0, 1) * 0.25
        c~& = FX_Shade~&(col(i&), 0.3 + dif! * 0.95)
        IF stone(i&) > 0 THEN c~& = FX_Light~&(c~&, spec! * stone(i&))
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' Voronoi stones: the distance (cells) from (x, y) to the edge of its stone. Sets SW_ID&
'' (the stone) and SW_CX!, SW_CY! (its middle, in cells - for PICTURE colours).
FUNCTION SW_Vor! (x!, y!, jit!)
    DIM cx&, cy&, i&, j&, px!, py!, d!, best!, mx!, my!, mi&, mj&, ex!, ey!, ll!, md!
    cx& = INT(x!): cy& = INT(y!)
    best! = 99
    FOR j& = cy& - 1 TO cy& + 1
        FOR i& = cx& - 1 TO cx& + 1
            px! = i& + 0.5 + (FX_Hash!(i&, j&, 2) - 0.5) * jit! - x!
            py! = j& + 0.5 + (FX_Hash!(i&, j&, 3) - 0.5) * jit! - y!
            d! = px! * px! + py! * py!
            IF d! < best! THEN best! = d!: mx! = px!: my! = py!: mi& = i&: mj& = j&
        NEXT i&
    NEXT j&
    md! = 99
    FOR j& = mj& - 1 TO mj& + 1
        FOR i& = mi& - 1 TO mi& + 1
            IF i& <> mi& _ORELSE j& <> mj& THEN
                px! = i& + 0.5 + (FX_Hash!(i&, j&, 2) - 0.5) * jit! - x!
                py! = j& + 0.5 + (FX_Hash!(i&, j&, 3) - 0.5) * jit! - y!
                ex! = px! - mx!: ey! = py! - my!
                ll! = SQR(ex! * ex! + ey! * ey!)
                IF ll! > 0.0001 THEN
                    d! = ((mx! + px!) * 0.5 * ex! + (my! + py!) * 0.5 * ey!) / ll!
                    IF d! < md! THEN md! = d!
                END IF
            END IF
        NEXT i&
    NEXT j&
    SW_ID& = (mj& AND 1023) * 1024 + (mi& AND 1023)
    SW_CX! = x! + mx!: SW_CY! = y! + my!
    SW_Vor! = md!
END FUNCTION

'' Blocks in courses rowH high, about bw wide (vary: how much the widths differ, 0 = a
'' running bond of bricks): the distance (pixels) from (u, v) to the block's edge; sets
'' SW_ID& and SW_CX!, SW_CY! (the block's middle).
FUNCTION SW_Blocks! (u!, v!, bw!, rowH!, vary!)
    DIM j&, k&, k0&, shiftX!, e0!, e1!, xx!, d!
    j& = INT(v! / rowH!)
    IF vary! > 0 THEN shiftX! = FX_Hash!(j& AND 1023, 5, 10) * bw! ELSE shiftX! = (j& AND 1) * bw! / 2
    xx! = u! - shiftX!
    k0& = INT(xx! / bw!)
    FOR k& = k0& - 1 TO k0& + 1
        e0! = k& * bw! + (FX_Hash!(k& AND 1023, j& AND 1023, 11) - 0.5) * bw! * vary!
        e1! = (k& + 1) * bw! + (FX_Hash!((k& + 1) AND 1023, j& AND 1023, 11) - 0.5) * bw! * vary!
        IF xx! >= e0! _ANDALSO xx! < e1! THEN EXIT FOR
    NEXT k&
    IF k& > k0& + 1 THEN k& = k0&: e0! = k& * bw!: e1! = e0! + bw!
    d! = _MIN(xx! - e0!, e1! - xx!)
    d! = _MIN(d!, _MIN(v! - j& * rowH!, (j& + 1) * rowH! - v!))
    SW_ID& = (j& AND 1023) * 1024 + (k& AND 1023)
    SW_CX! = shiftX! + (e0! + e1!) / 2: SW_CY! = (j& + 0.5) * rowH!
    SW_Blocks! = d!
END FUNCTION

'' A colour as "#RRGGBB" (for a ramp).
FUNCTION SW_Hex$ (c~&)
    SW_Hex$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
