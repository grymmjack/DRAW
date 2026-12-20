'' MARBLE - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > MARBLE): polished
'' stone with veins. MARBLE picks the stone (FG/BG: veins in the foreground colour on the
'' background colour); VEINS and VEIN WIDTH set how many and how bold, TURBULENCE how they
'' twist, CLOUDINESS the mottling of the stone between them. TILE SIZE cuts it into tiles.

'$DRAW:EFFECT
'$UX:INPUT STONE SELECT CARRARA|CALACATTA|NERO MARQUINA|VERDE|ROSSO|EMPERADOR|ONYX|LAPIS|FG/BG CARRARA "MARBLE"
'$UX:INPUT SCALE RANGE 20 600 180 1 "SIZE"
'$UX:INPUT VEINS RANGE 0 100 60 1 "VEINS"
'$UX:INPUT THICK RANGE 1 100 35 1 "VEIN WIDTH"
'$UX:INPUT TURB RANGE 0 100 55 1 "TURBULENCE"
'$UX:INPUT CLOUDY RANGE 0 100 50 1 "CLOUDINESS"
'$UX:INPUT TILE RANGE 0 400 0 1 "TILE SIZE (0 = ONE SLAB)"
'$UX:INPUT ANGLE RANGE 0 359 30 1 "ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT MODE SELECT REPLACE|INSIDE|OVER|BEHIND|MULTIPLY|SCREEN|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED MB_GX(0 TO 1023) AS SINGLE, MB_GY(0 TO 1023) AS SINGLE ' gradients (MB_Perlin)
DIM sc!, veins!, thick!, turb!, cloudy!, tile!, ang!, ca!, sa!, mode$, amt!, stone$
DIM body$, veinC~&, fineC~&, fleckC~&, fleck%, x&, y&, i&, kk%, dx!, dy!, u!, v!, px!, py!
DIM row&, col&, tu!, tv!, ds!, seam!, ox!, oy!, qx!, qy!, m!, vn!, fn!, cl!, c~&, wr!, fw!, sh!
DIM cr!, dn!, k!
DIM lut(0 TO 255) AS _UNSIGNED LONG
sc! = _MAX(5, FX_Num!("SCALE", 180))
veins! = FX_Num!("VEINS", 60) / 100
thick! = FX_Num!("THICK", 35) / 100
turb! = FX_Num!("TURB", 55) / 100
cloudy! = FX_Num!("CLOUDY", 50) / 100
tile! = FX_Num!("TILE", 0)
ang! = FX_Num!("ANGLE", 30) * _PI / 180
FX_SetSeed FX_Num!("SEED", 1)
MB_Init
stone$ = UCASE$(FX_In$("STONE", "CARRARA"))
SELECT CASE stone$ ' the stone's body (dark .. light), its veins, its fine veins
    CASE "CALACATTA": body$ = "#E4DED4 #F2EEE6 #FBF9F4": veinC~& = FX_Hex~&("#8C7A5C"): fineC~& = FX_Hex~&("#B8A684")
    CASE "NERO MARQUINA": body$ = "#0A0A0C #16161A #222226": veinC~& = FX_Hex~&("#ECECE8"): fineC~& = FX_Hex~&("#8A8A88")
    CASE "VERDE": body$ = "#0C2418 #163A28 #24503A": veinC~& = FX_Hex~&("#D8E8DC"): fineC~& = FX_Hex~&("#5C8A6C")
    CASE "ROSSO": body$ = "#5A1410 #7C2420 #9A3A30": veinC~& = FX_Hex~&("#F0D8CC"): fineC~& = FX_Hex~&("#C07060")
    CASE "EMPERADOR": body$ = "#3A2618 #553A26 #6E4E36": veinC~& = FX_Hex~&("#E2CCA8"): fineC~& = FX_Hex~&("#A48460")
    CASE "ONYX": body$ = "#A0601C #D09038 #F0CC7C": veinC~& = FX_Hex~&("#FFF4D8"): fineC~& = FX_Hex~&("#7A4010")
    CASE "LAPIS": body$ = "#0C1450 #1A2A80 #2C44A8": veinC~& = FX_Hex~&("#B8C0D8"): fineC~& = FX_Hex~&("#6070B0"): fleckC~& = FX_Hex~&("#E8C860"): fleck% = -1
    CASE "FG/BG": body$ = MB_HexOf$(FX_Shade~&(FX_BG~&, 0.88)) + " " + MB_HexOf$(FX_BG~&) + " " + MB_HexOf$(FX_Light~&(FX_BG~&, 0.12)): veinC~& = FX_FG~&: fineC~& = FX_Mix~&(FX_FG~&, FX_BG~&, 0.5)
    CASE ELSE: body$ = "#D8D8D6 #E8E8E6 #F6F6F4": veinC~& = FX_Hex~&("#6C6E74"): fineC~& = FX_Hex~&("#A4A6AC") ' carrara
END SELECT
FOR kk% = 0 TO 255: lut(kk%) = FX_Ramp~&(kk% / 255, body$): NEXT kk%
mode$ = FX_In$("MODE", "REPLACE")
amt! = FX_Num!("AMOUNT", 100) / 100
ca! = COS(ang!): sa! = SIN(ang!)
wr! = 0.01 + thick! * 0.09 ' the main veins' half width (in the ridge's units)
fw! = 0.014 + thick! * 0.03 '           the fine veins'

FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        dx! = x& - W& / 2: dy! = y& - H& / 2
        u! = dx!: v! = dy!: seam! = 0: ox! = 0: oy! = 0: sh! = 1
        IF tile! > 0 THEN ' tiles: each a different cut of the stone, grout between
            row& = INT(v! / tile!): col& = INT(u! / tile!)
            tu! = u! - col& * tile!: tv! = v! - row& * tile!
            ds! = _MIN(_MIN(tu!, tile! - tu!), _MIN(tv!, tile! - tv!))
            seam! = 1 - FX_Clamp!(ds! - 1, 0, 1)
            sh! = 1 - 0.12 * (1 - FX_Clamp!(ds! / 4, 0, 1)) ' a soft bevel
            ox! = FX_Hash!(col&, row&, 3) * 900: oy! = FX_Hash!(col&, row&, 4) * 900
            u! = tu! - tile! / 2: v! = tv! - tile! / 2
        END IF
        ' turned, in units of SIZE
        px! = (u! * ca! + v! * sa!) / sc! + ox!: py! = (-u! * sa! + v! * ca!) / sc! + oy!
        ' the twist: the stone pushed about by two noise fields
        qx! = px! + turb! * 1.7 * (MB_Perlin!(px! * 0.6, py! * 0.6) - 0.5 + (MB_Perlin!(px! * 1.4 + 5, py! * 1.4) - 0.5) * 0.45)
        qy! = py! + turb! * 1.7 * (MB_Perlin!(px! * 0.6 + 41, py! * 0.6) - 0.5 + (MB_Perlin!(px! * 1.4 + 47, py! * 1.4) - 0.5) * 0.45)
        ' crinkle: a turbulence that makes the veins' edges jagged, like cracks
        cr! = ABS(MB_Perlin!(qx! * 4, qy! * 4) - 0.5) + ABS(MB_Perlin!(qx! * 8 + 7, qy! * 8) - 0.5) * 0.5 + ABS(MB_Perlin!(qx! * 16 + 3, qy! * 16) - 0.5) * 0.25
        cr! = (cr! - 0.3) * (0.25 + turb! * 0.5)
        ' the body: cloudy, light and dark
        cl! = 0.5 + ((MB_Perlin!(qx! * 0.8 + 20, qy! * 0.8) - 0.5) * 1.6 + cr! * 1.2) * cloudy!
        c~& = lut(CINT(FX_Clamp!(cl!, 0, 1) * 255))
        ' veins: where the noise crosses its middle - long main veins with a haze about them,
        ' and a web of fine ones; each comes and goes along its length
        dn! = MB_Perlin!(qx! * 0.7 + 60, qy! * 0.7)
        m! = ABS(MB_Perlin!(qx! * 0.45, qy! * 1.0) - 0.5 + cr! * 0.35) * 2
        k! = wr! * (0.35 + 1.3 * dn!)
        vn! = ((1 - FX_Smooth!(k! * 0.3, k!, m!)) * 0.85 + (1 - FX_Smooth!(0, k! * 5, m!)) * 0.3) * FX_Smooth!(0.15, 0.65, veins! + (dn! - 0.5) * 1.3)
        m! = ABS(MB_Perlin!(qx! * 1.7 + 11, qy! * 1.7) - 0.5 + cr! * 0.5) * 2
        fn! = (1 - FX_Smooth!(fw! * 0.2, fw!, m!)) * veins! * 0.9 * FX_Smooth!(0.3, 0.6, MB_Perlin!(qx! * 1.1 + 80, qy! * 1.1))
        c~& = FX_Mix~&(c~&, fineC~&, fn!)
        c~& = FX_Mix~&(c~&, veinC~&, FX_Clamp!(vn!, 0, 1))
        IF fleck% THEN ' lapis: flecks of pyrite
            IF FX_Hash!(x&, y&, 9) > 0.996 - 0.006 * veins! THEN c~& = FX_Mix~&(fleckC~&, c~&, FX_Hash!(x&, y&, 10) * 0.5)
        END IF
        IF sh! < 1 THEN c~& = FX_Shade~&(c~&, sh!)
        IF seam! > 0 THEN c~& = FX_Mix~&(c~&, FX_Mix~&(c~&, &HFF8C8A86~&, 0.75), seam!)
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' A colour as "#RRGGBBAA" (for a ramp).
FUNCTION MB_HexOf$ (c~&)
    MB_HexOf$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2) + RIGHT$("0" + HEX$(_ALPHA32(c~&)), 2)
END FUNCTION

'' The gradients of MB_Perlin, from the seeded table (after FX_SetSeed).
SUB MB_Init
    DIM k&
    FOR k& = 0 TO 1023
        MB_GX(k&) = COS(FX_PERM(k&) * 6.2831853 / 1024): MB_GY(k&) = SIN(FX_PERM(k&) * 6.2831853 / 1024)
    NEXT k&
END SUB

'' FX_Perlin's noise (0..1), about three times as fast: the gradients come from a table.
FUNCTION MB_Perlin! (x!, y!)
    DIM x0&, y0&, fx!, fy!, u!, v!, h&, a!, b!, c!, d!, xa&, xb&, ya&, yb&
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    u! = fx! * fx! * fx! * (fx! * (fx! * 6 - 15) + 10)
    v! = fy! * fy! * fy! * (fy! * (fy! * 6 - 15) + 10)
    xa& = x0& AND 1023: xb& = (x0& + 1) AND 1023: ya& = y0& AND 1023: yb& = (y0& + 1) AND 1023
    h& = FX_PERM(FX_PERM(xa&) + ya&): a! = MB_GX(h&) * fx! + MB_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xb&) + ya&): b! = MB_GX(h&) * (fx! - 1) + MB_GY(h&) * fy!
    h& = FX_PERM(FX_PERM(xa&) + yb&): c! = MB_GX(h&) * fx! + MB_GY(h&) * (fy! - 1)
    h& = FX_PERM(FX_PERM(xb&) + yb&): d! = MB_GX(h&) * (fx! - 1) + MB_GY(h&) * (fy! - 1)
    a! = a! + (b! - a!) * u!: c! = c! + (d! - c!) * u!
    MB_Perlin! = 0.5 + (a! + (c! - a!) * v!) * 0.7071
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
