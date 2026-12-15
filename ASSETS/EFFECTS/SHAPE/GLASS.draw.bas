'' GLASS - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > SHAPE > GLASS): what is
'' drawn becomes a piece of bevelled glass that bends (refracts) the picture under it, with
'' a shine, a glow where light comes through and darker, thicker edges. BEVEL sizes the
'' rounded edge (BEVEL SHAPE its profile), REFRACT how much it bends, SEE THROUGH lets the
'' layers below show, FLAWS ripples it, STREAKS adds window glints. COLOURS tints it.

'$DRAW:EFFECT
'$UX:INPUT BEVEL RANGE 2 100 20 1 "BEVEL"
'$UX:INPUT PROFILE SELECT ROUND|SLOPE|SMOOTH|DOME ROUND "BEVEL SHAPE"
'$UX:INPUT REFRACT RANGE 0 100 50 1 "REFRACT"
'$UX:INPUT SEE RANGE 0 100 40 1 "SEE THROUGH"
'$UX:INPUT COLORS SELECT SHAPE|CLEAR|FG|COLOUR|AQUA|EMERALD|RUBY|AMBER|SMOKY SHAPE "COLOURS"
'$UX:INPUT C1 COLOR #60B0E0 "COLOUR"
'$UX:INPUT TINT RANGE 0 100 80 1 "TINT"
'$UX:INPUT SHINE RANGE 0 100 70 1 "SHINE"
'$UX:INPUT SHARP RANGE 0 100 60 1 "SHINE SHARPNESS"
'$UX:INPUT GLOW RANGE 0 100 40 1 "GLOW"
'$UX:INPUT EDGE RANGE 0 100 55 1 "EDGE DARKNESS"
'$UX:INPUT FLAWS RANGE 0 100 0 1 "FLAWS"
'$UX:INPUT STREAKS RANGE 0 100 0 1 "STREAKS"
'$UX:INPUT ANGLE RANGE 0 359 135 1 "LIGHT ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$INCLUDE:'../FX-KIT.BI'

DIM bev!, prof$, refr!, see!, cols$, tintC~&, tint!, shine!, sharp!, glow!, edge!, flaws!, streaks!, ang!
DIM x&, y&, i&, n&, t!, h!, hx!, hy!, nx!, ny!, nz!, l!, lx!, ly!, lz!, bx!, by!, bz!, sp!, dif!
DIM sx!, sy!, s~&, c~&, a!, oa!, mx!, rim!, cau!, st!, u!, fr!, shp!, lum!, dpt!
bev! = _MAX(1, FX_Num!("BEVEL", 20))
prof$ = UCASE$(FX_In$("PROFILE", "ROUND"))
refr! = FX_Num!("REFRACT", 50) / 100
see! = FX_Num!("SEE", 40) / 100
cols$ = UCASE$(FX_In$("COLORS", "SHAPE"))
tint! = FX_Num!("TINT", 80) / 100
shine! = FX_Num!("SHINE", 70) / 100
sharp! = FX_Num!("SHARP", 60) / 100
glow! = FX_Num!("GLOW", 40) / 100
edge! = FX_Num!("EDGE", 55) / 100
flaws! = FX_Num!("FLAWS", 0) / 100
streaks! = FX_Num!("STREAKS", 0) / 100
ang! = FX_Num!("ANGLE", 135) * 3.14159265 / 180
FX_SetSeed FX_Num!("SEED", 1)
SELECT CASE cols$
    CASE "CLEAR": tintC~& = &HFFE8F0F4~&
    CASE "FG": tintC~& = FX_FG~&
    CASE "COLOUR": tintC~& = FX_Color~&("C1", "#60B0E0")
    CASE "AQUA": tintC~& = &HFF40B8D0~&
    CASE "EMERALD": tintC~& = &HFF20A060~&
    CASE "RUBY": tintC~& = &HFFC01838~&
    CASE "AMBER": tintC~& = &HFFE09020~&
    CASE "SMOKY": tintC~& = &HFF404850~&
    CASE ELSE: tint! = 0 ' SHAPE: the glass is what is drawn
END SELECT

n& = W& * H&
FX_Distances
' the height of the glass: 0 at its edge, 1 where the bevel ends
DIM HT(0 TO n& - 1) AS SINGLE
IF prof$ = "DOME" THEN
    mx! = 1
    FOR i& = 0 TO n& - 1
        IF FX_DIN(i&) > mx! THEN mx! = FX_DIN(i&)
    NEXT i&
    bev! = mx!
END IF
FOR i& = 0 TO n& - 1
    t! = FX_Clamp!(FX_DIN(i&) / bev!, 0, 1)
    SELECT CASE prof$
        CASE "SLOPE": h! = t!
        CASE "SMOOTH": h! = t! * t! * (3 - 2 * t!)
        CASE ELSE: h! = SQR(1 - (1 - t!) * (1 - t!)) ' ROUND, DOME
    END SELECT
    HT(i&) = h!
NEXT i&
FX_BlurMap HT(), 1 + INT(bev! / 25)

' the light: from ANGLE (0 = from the right, 90 = from the top), up 50 degrees
lx! = COS(ang!) * 0.64: ly! = -SIN(ang!) * 0.64: lz! = 0.77
bx! = lx!: by! = ly!: bz! = lz! + 1: l! = SQR(bx! * bx! + by! * by! + bz! * bz!): bx! = bx! / l!: by! = by! / l!: bz! = bz! / l!
shp! = 8 + sharp! * sharp! * 220
dpt! = bev! * 0.9 ' how steep the bevel is (its height in pixels)

FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        oa! = _ALPHA32(FX_ORIG(i&)) / 255
        IF oa! > 0 THEN
            ' the surface's normal, from the height map (and the flaws' ripples)
            hx! = (GL_H!(x& + 1, y&, HT()) - GL_H!(x& - 1, y&, HT())) * 0.5 * dpt!
            hy! = (GL_H!(x&, y& + 1, HT()) - GL_H!(x&, y& - 1, HT())) * 0.5 * dpt!
            IF flaws! > 0 THEN
                fr! = 1 / (6 + (1 - flaws!) * 30)
                hx! = hx! + (FX_Perlin!(x& * fr!, y& * fr! * 0.6) - 0.5) * flaws! * 1.6
                hy! = hy! + (FX_Perlin!(x& * fr! + 19.3, y& * fr! * 0.6 + 7.1) - 0.5) * flaws! * 1.6
            END IF
            l! = SQR(hx! * hx! + hy! * hy! + 1)
            nx! = -hx! / l!: ny! = -hy! / l!: nz! = 1 / l!

            ' what is under it, bent by the surface
            sx! = x& - nx! * refr! * bev! * 1.4: sy! = y& - ny! * refr! * bev! * 1.4
            s~& = FX_Sample~&(sx!, sy!, 0)
            IF _ALPHA32(s~&) < 255 THEN s~& = FX_Over~&(FX_ORIG(i&) OR &HFF000000~&, s~&)
            IF tint! > 0 THEN
                lum! = FX_Lum!(s~&)
                c~& = FX_Mix~&(s~&, FX_Shade~&(tintC~&, 0.45 + lum! * 0.9), tint!)
            ELSE
                c~& = s~&
            END IF

            ' light: a little shading, darker thick edges, a glow where the light comes out
            dif! = nx! * lx! + ny! * ly! + nz! * lz!
            c~& = FX_Shade~&(c~&, 0.82 + 0.3 * dif!)
            rim! = (1 - nz!) * edge!
            c~& = FX_Mix~&(c~&, FX_Shade~&(c~&, 0.35), FX_Clamp!(rim! * 1.6, 0, 1))
            cau! = FX_Clamp!(-(nx! * lx! + ny! * ly!) / 0.64, 0, 1) * (1 - nz! * 0.5) * glow!
            c~& = FX_Light~&(c~&, FX_Clamp!(cau! * 0.6, 0, 1))
            ' see-through: the flat middle lets the layers below show, the bevel less so
            a! = oa! * (1 - see! * (0.25 + 0.75 * HT(i&)) * 0.9)
            ' the shine (and streaks) on top
            sp! = (_MAX(0, nx! * bx! + ny! * by! + nz! * bz!)) ^ shp! * shine! * 1.4
            ' and a softer sheen along the lit side of the bevel (the sky in it)
            sp! = sp! + FX_Clamp!((nx! * lx! + ny! * ly!) / 0.64, 0, 1) * (1 - nz!) ^ 0.7 * shine! * 0.85
            IF streaks! > 0 THEN
                u! = (x& * COS(ang! + 1.5708) - y& * SIN(ang! + 1.5708)) / (bev! * 2.5 + 20)
                st! = u! - INT(u!)
                st! = EXP(-((st! - 0.5) / 0.06) ^ 2) + 0.5 * EXP(-((st! - 0.68) / 0.025) ^ 2)
                sp! = sp! + st! * streaks! * 0.55 * (0.4 + 0.6 * HT(i&))
            END IF
            sp! = FX_Clamp!(sp!, 0, 1)
            c~& = FX_Mix~&(c~&, &HFFFFFFFF~&, sp!)
            a! = FX_Clamp!(a! + sp! * oa! * (1 - a!), 0, 1)
            PX(i&) = FX_Fade~&(c~& OR &HFF000000~&, a!)
        END IF
    NEXT x&
NEXT y&
FX_Done

'' The height map at (x, y), the nearest edge pixel when outside the picture.
FUNCTION GL_H! (x&, y&, HT() AS SINGLE)
    DIM xx&, yy&
    xx& = x&: yy& = y&
    IF xx& < 0 THEN xx& = 0 ELSE IF xx& >= W& THEN xx& = W& - 1
    IF yy& < 0 THEN yy& = 0 ELSE IF yy& >= H& THEN yy& = H& - 1
    GL_H! = HT(yy& * W& + xx&)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
