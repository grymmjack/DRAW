'' BRICK WALL - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > BRICK WALL):
'' bricks in mortar, lit from the top left. BRICKS picks their colours (FG/BG: bricks in
'' the foreground colour, mortar in the background colour); PATTERN the bond - RUNNING,
'' STACK, FLEMISH, ENGLISH, HERRINGBONE, BASKETWEAVE. VARIATION mixes the bricks' shades,
'' ROUGHNESS chips their edges and grains them, RELIEF how much they stand out.

'$DRAW:EFFECT
'$UX:INPUT BRICK SELECT RED|BROWN|YELLOW|GREY|WHITEWASHED|BURNT|FG/BG RED "BRICKS"
'$UX:INPUT BOND SELECT RUNNING|STACK|FLEMISH|ENGLISH|HERRINGBONE|BASKETWEAVE RUNNING "PATTERN"
'$UX:INPUT BH RANGE 4 120 22 1 "BRICK HEIGHT"
'$UX:INPUT BL RANGE 8 360 64 1 "BRICK LENGTH"
'$UX:INPUT MORTAR RANGE 0 20 3 1 "MORTAR WIDTH"
'$UX:INPUT MORTARC COLOR #B4ADA0 "MORTAR COLOUR"
'$UX:INPUT VARY RANGE 0 100 50 1 "VARIATION"
'$UX:INPUT ROUGH RANGE 0 100 50 1 "ROUGHNESS"
'$UX:INPUT RELIEF RANGE 0 100 60 1 "RELIEF"
'$UX:INPUT ANGLE RANGE 0 359 0 1 "ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT MODE SELECT REPLACE|INSIDE|OVER|BEHIND|MULTIPLY|SCREEN|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED BW_GX(0 TO 1023) AS SINGLE, BW_GY(0 TO 1023) AS SINGLE ' gradients (BW_Perlin)
' BW_Cell's answer: where in its brick a point is, the brick's size, which brick
DIM SHARED BW_LX!, BW_LY!, BW_W!, BW_H!, BW_IDX&, BW_IDY&, BW_HDR%
DIM bh!, bl!, mort!, vary!, rough!, relief!, ang!, ca!, sa!, bond%, mode$, amt!, mortC~&
DIM pal$, np%, x&, y&, i&, k%, dx!, dy!, u!, v!, ds!, dsn!, hb!, bev!, bcol~&, c~&, t!, g!, sh!
DIM nx!, ny!, ao!, kk%, sd&
DIM bc(0 TO 7) AS _UNSIGNED LONG
REDIM hmap(0 TO W& * H& - 1) AS SINGLE, alb(0 TO W& * H& - 1) AS _UNSIGNED LONG, inm(0 TO W& * H& - 1) AS SINGLE
bh! = _MAX(3, FX_Num!("BH", 22))
bl! = _MAX(3, FX_Num!("BL", 64))
mort! = FX_Num!("MORTAR", 3)
vary! = FX_Num!("VARY", 50) / 100
rough! = FX_Num!("ROUGH", 50) / 100
relief! = FX_Num!("RELIEF", 60) / 100
ang! = FX_Num!("ANGLE", 0) * _PI / 180
mortC~& = FX_Color~&("MORTARC", "#B4ADA0")
FX_SetSeed FX_Num!("SEED", 1)
BW_Init
SELECT CASE UCASE$(FX_In$("BOND", "RUNNING"))
    CASE "STACK": bond% = 1
    CASE "FLEMISH": bond% = 2
    CASE "ENGLISH": bond% = 3
    CASE "HERRINGBONE": bond% = 4: ang! = ang! + _PI / 4
    CASE "BASKETWEAVE": bond% = 5
    CASE ELSE: bond% = 0
END SELECT
SELECT CASE UCASE$(FX_In$("BRICK", "RED")) ' the bricks' shades
    CASE "BROWN": pal$ = "#5E3A26 #6E4430 #7E5038 #4E3022 #8A5C40 #644034"
    CASE "YELLOW": pal$ = "#C8A468 #B89458 #D4B47C #A88448 #C09860 #B0905C"
    CASE "GREY": pal$ = "#6A6A68 #7A7976 #5C5C5A #888684 #727070 #646462"
    CASE "WHITEWASHED": pal$ = "#E8E4DC #DCD6CC #F0ECE4 #D4CCC0 #E4DED2 #C8A898"
    CASE "BURNT": pal$ = "#3A2420 #4A2C24 #2E1E1A #5A3428 #442822 #362220"
    CASE "FG/BG": pal$ = "FG": mortC~& = FX_BG~&
    CASE ELSE: pal$ = "#8E3424 #A23E2A #B04A30 #96382A #7E2E22 #B85A3C" ' red
END SELECT
IF pal$ = "FG" THEN
    np% = 6
    FOR k% = 0 TO 5: bc(k%) = FX_Light~&(FX_FG~&, (k% - 2.5) * 0.06): NEXT k%
ELSE
    np% = 6
    FOR k% = 0 TO 5: bc(k%) = FX_Hex~&(MID$(pal$, k% * 8 + 1, 7)): NEXT k%
END IF
mode$ = FX_In$("MODE", "REPLACE")
amt! = FX_Num!("AMOUNT", 100) / 100
ca! = COS(ang!): sa! = SIN(ang!)
bev! = _MAX(1, bh! * 0.12)
sd& = _MAX(1, CINT(mort! * 0.5))

' the wall: the height of each pixel (bricks stand out of the mortar) and its colour
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        dx! = x& - W& / 2: dy! = y& - H& / 2
        u! = dx! * ca! + dy! * sa! + 10000: v! = -dx! * sa! + dy! * ca! + 10000
        BW_Cell u!, v!, bond%, bl!, bh!
        ds! = _MIN(_MIN(BW_LX!, BW_W! - BW_LX!), _MIN(BW_LY!, BW_H! - BW_LY!)) ' to the brick's edge
        ' chipped edges: the edge wanders a little
        dsn! = ds! - mort! / 2 + rough! * ((BW_Perlin!(u! * 0.25, v! * 0.25) - 0.5) * 2.2 + (BW_Perlin!(u! * 0.7 + 9, v! * 0.7) - 0.5) * 1.2)
        ' the brick's colour: its own shade, a speckled grain, a few darker ones
        t! = FX_Hash!(BW_IDX&, BW_IDY&, 1 + BW_HDR%)
        k% = INT(t! * np%): IF k% >= np% THEN k% = np% - 1
        kk% = (k% + 1) MOD np%
        bcol~& = FX_Mix~&(bc(k%), bc(kk%), FX_Hash!(BW_IDX&, BW_IDY&, 5) * vary!)
        bcol~& = FX_Mix~&(bc(0), bcol~&, 0.35 + 0.65 * vary!)
        IF FX_Hash!(BW_IDX&, BW_IDY&, 7) > 1 - vary! * 0.18 THEN bcol~& = FX_Shade~&(bcol~&, 0.72) ' an overfired brick
        IF BW_HDR% _ANDALSO bond% = 2 THEN bcol~& = FX_Shade~&(bcol~&, 0.82) ' flemish: the headers darker
        g! = (BW_Perlin!(u! * 0.12 + 50, v! * 0.12) - 0.5) * 0.35 + (BW_Perlin!(u! * 0.6 + 70, v! * 0.6) - 0.5) * 0.25
        g! = g! * (0.3 + rough!)
        IF FX_Hash!(x&, y&, 3) > 1 - 0.05 * rough! THEN g! = g! - 0.25 ' pits
        IF dsn! > 0 THEN ' brick
            hb! = FX_Smooth!(0, bev!, dsn!) + g! * 0.25
            c~& = FX_Shade~&(bcol~&, 1 + g!)
            inm(i&) = 0
        ELSE ' mortar: sandy, darker close in under the bricks
            hb! = -0.25 + (FX_Hash!(x&, y&, 4) - 0.5) * 0.08
            t! = 0.92 + (FX_Hash!(x&, y&, 6) - 0.5) * 0.22 * (0.4 + rough!)
            c~& = FX_Shade~&(mortC~&, t!)
            inm(i&) = FX_Clamp!(-dsn! / _MAX(1, mort! * 0.6), 0, 1)
        END IF
        hmap(i&) = hb!
        alb(i&) = c~&
    NEXT x&
NEXT y&

' lit from the top left: slopes facing it lighter, the far ones darker
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        nx! = BW_H0!(hmap(), x& - 1, y&) - BW_H0!(hmap(), x& + 1, y&)
        ny! = BW_H0!(hmap(), x&, y& - 1) - BW_H0!(hmap(), x&, y& + 1)
        sh! = 1 - relief! * 0.9 * (nx! * 0.7 + ny! * 0.7)
        ao! = 1
        IF hmap(i&) < 0 THEN ' mortar: darker in close, in the bricks' shadow below right of them
            ao! = 1 - relief! * 0.35 * (1 - inm(i&))
            IF BW_H0!(hmap(), x& - sd&, y& - sd&) > 0 THEN ao! = ao! * (1 - relief! * 0.4)
        END IF
        c~& = FX_Shade~&(alb(i&), sh! * ao!)
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' The height map at (x, y), the nearest edge pixel when outside.
FUNCTION BW_H0! (m() AS SINGLE, x&, y&)
    DIM xx&, yy&
    xx& = x&: yy& = y&
    IF xx& < 0 THEN xx& = 0 ELSE IF xx& >= W& THEN xx& = W& - 1
    IF yy& < 0 THEN yy& = 0 ELSE IF yy& >= H& THEN yy& = H& - 1
    BW_H0! = m(yy& * W& + xx&)
END FUNCTION

'' Which brick (u, v) is in, for bond (0 running, 1 stack, 2 flemish, 3 english,
'' 4 herringbone, 5 basketweave), bricks l long and h high: sets BW_LX/LY (where in the
'' brick), BW_W/H (its size), BW_IDX/IDY (which one), BW_HDR (a header: end on).
SUB BW_Cell (u!, v!, bond%, l!, h!)
    DIM row&, hd!, pp!, x!, k&, cx&, cy&, fx!, fy!, w&, n&
    BW_HDR% = 0
    SELECT CASE bond%
        CASE 0, 1 ' running / stack
            row& = INT(v! / h!): x! = u!
            IF bond% = 0 _ANDALSO (row& AND 1) THEN x! = x! + l! / 2
            k& = INT(x! / l!)
            BW_LX! = x! - k& * l!: BW_LY! = v! - row& * h!: BW_W! = l!: BW_H! = h!
            BW_IDX& = k&: BW_IDY& = row&
        CASE 2 ' flemish: stretcher, header, stretcher ...; each course half a repeat along
            hd! = l! / 2: pp! = l! + hd!
            row& = INT(v! / h!): x! = u!
            IF (row& AND 1) THEN x! = x! + pp! / 2
            k& = INT(x! / pp!): fx! = x! - k& * pp!
            IF fx! < l! THEN
                BW_LX! = fx!: BW_W! = l!: BW_IDX& = k& * 2
            ELSE
                BW_LX! = fx! - l!: BW_W! = hd!: BW_IDX& = k& * 2 + 1: BW_HDR% = -1
            END IF
            BW_LY! = v! - row& * h!: BW_H! = h!: BW_IDY& = row&
        CASE 3 ' english: a course of stretchers, a course of headers
            hd! = l! / 2
            row& = INT(v! / h!): x! = u!
            IF (row& AND 1) THEN
                x! = x! + hd! / 2: k& = INT(x! / hd!): BW_LX! = x! - k& * hd!: BW_W! = hd!: BW_HDR% = -1
            ELSE
                k& = INT(x! / l!): BW_LX! = x! - k& * l!: BW_W! = l!
            END IF
            BW_LY! = v! - row& * h!: BW_H! = h!: BW_IDX& = k&: BW_IDY& = row&
        CASE 4 ' herringbone: bricks n high-units long, in steps
            n& = _MAX(2, CINT(l! / h!))
            cx& = INT(u! / h!): cy& = INT(v! / h!): fx! = u! / h! - cx&: fy! = v! / h! - cy&
            w& = (cx& - cy&) MOD (2 * n&): IF w& < 0 THEN w& = w& + 2 * n&
            IF w& < n& THEN ' lying
                BW_LX! = (w& + fx!) * h!: BW_LY! = fy! * h!: BW_W! = n& * h!: BW_H! = h!
                BW_IDX& = cx& - w&: BW_IDY& = cy& * 2
            ELSE ' standing
                k& = n& - 1 - (w& - n&)
                BW_LX! = fx! * h!: BW_LY! = (k& + fy!) * h!: BW_W! = h!: BW_H! = n& * h!
                BW_IDX& = cx&: BW_IDY& = (cy& - k&) * 2 + 1
            END IF
        CASE ELSE ' basketweave: squares of n bricks, lying and standing by turns
            n& = _MAX(2, CINT(l! / h!)): pp! = n& * h!
            cx& = INT(u! / pp!): cy& = INT(v! / pp!): fx! = u! - cx& * pp!: fy! = v! - cy& * pp!
            IF ((cx& + cy&) AND 1) THEN
                k& = INT(fx! / h!): BW_LX! = fx! - k& * h!: BW_LY! = fy!: BW_W! = h!: BW_H! = pp!
            ELSE
                k& = INT(fy! / h!): BW_LX! = fx!: BW_LY! = fy! - k& * h!: BW_W! = pp!: BW_H! = h!
            END IF
            BW_IDX& = cx& * 8 + k&: BW_IDY& = cy&
    END SELECT
END SUB

'' The gradients of BW_Perlin, from the seeded table (after FX_SetSeed).
SUB BW_Init
    DIM k&
    FOR k& = 0 TO 1023
        BW_GX(k&) = COS(FX_PERM(k&) * 6.2831853 / 1024): BW_GY(k&) = SIN(FX_PERM(k&) * 6.2831853 / 1024)
    NEXT k&
END SUB

'' FX_Perlin's noise (0..1), about three times as fast: the gradients come from a table.
FUNCTION BW_Perlin! (x!, y!)
    DIM x0&, y0&, fx!, fy!, u!, v!, h&, a!, b!, c!, d!, xa&, xb&, ya&, yb&
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    u! = fx! * fx! * fx! * (fx! * (fx! * 6 - 15) + 10)
    v! = fy! * fy! * fy! * (fy! * (fy! * 6 - 15) + 10)
    xa& = x0& AND 1023: xb& = (x0& + 1) AND 1023: ya& = y0& AND 1023: yb& = (y0& + 1) AND 1023
    h& = FX_PERM(FX_PERM(xa&) + ya&): a! = BW_GX(h&) * fx! + BW_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xb&) + ya&): b! = BW_GX(h&) * (fx! - 1) + BW_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xa&) + yb&): c! = BW_GX(h&) * fx! + BW_GY(h&) * (fy! - 1)
    h& = FX_PERM(FX_PERM(xb&) + yb&): d! = BW_GX(h&) * (fx! - 1) + BW_GY(h&) * (fy! - 1)
    a! = a! + (b! - a!) * u!: c! = c! + (d! - c!) * u!
    BW_Perlin! = 0.5 + (a! + (c! - a!) * v!) * 0.7071
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
