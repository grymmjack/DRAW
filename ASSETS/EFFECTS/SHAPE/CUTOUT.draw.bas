'' CUTOUT - a DRAW effect (EFFECTS > SHAPE > CUTOUT): what is drawn becomes a hole cut into
'' the surface - its walls cast a soft shadow inside it, the far wall catches the light.
'' LIGHT ANGLE is where the light comes from, SHADOW OFFSET how deep the hole looks, SHADOW
'' BLUR how soft; FLOOR is what the hole shows (the picture, a colour, or CLEAR: see-through
'' but for the shadow); LIT LIP the bright edge on the far wall.

'$DRAW:EFFECT
'$UX:INPUT ANGLE RANGE 0 359 135 1 "LIGHT ANGLE"
'$UX:INPUT DIST RANGE 0 80 10 1 "SHADOW OFFSET"
'$UX:INPUT BLUR RANGE 0 60 7 1 "SHADOW BLUR"
'$UX:INPUT SHADOW RANGE 0 100 80 1 "SHADOW OPACITY"
'$UX:INPUT SHADC COLOR #000000 "SHADOW COLOUR"
'$UX:INPUT FLOOR SELECT PICTURE|DARKER|FG|BG|COLOUR|CLEAR PICTURE "FLOOR"
'$UX:INPUT FLOORC COLOR #303840 "FLOOR COLOUR (COLOUR)"
'$UX:INPUT LIP RANGE 0 100 40 1 "LIT LIP"
'$UX:INPUT LIPC COLOR #FFFFFF "LIP COLOUR"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "OPACITY"
'$INCLUDE:'../FX-KIT.BI'

DIM fm%, ang!, dist!, blur!, shad!, shadC~&, floor$, floorC~&, lip!, lipC~&, amt!
DIM x&, y&, i&, lx!, ly!, s!, b!, sh!, f!, lw!, c~&, a!, src~&
ang! = FX_Num!("ANGLE", 135) * 3.14159265 / 180
dist! = FX_Num!("DIST", 10)
blur! = FX_Num!("BLUR", 7)
shad! = FX_Num!("SHADOW", 80) / 100
shadC~& = FX_Color~&("SHADC", "#000000") OR &HFF000000
floor$ = UCASE$(FX_In$("FLOOR", "PICTURE"))
floorC~& = FX_Color~&("FLOORC", "#303840") OR &HFF000000
SELECT CASE floor$ ' (as a number: no string work per pixel)
    CASE "DARKER": fm% = 1
    CASE "FG": fm% = 2: floorC~& = FX_FG~& OR &HFF000000
    CASE "BG": fm% = 2: floorC~& = FX_BG~& OR &HFF000000
    CASE "COLOUR": fm% = 2
    CASE "CLEAR": fm% = 3
END SELECT
lip! = FX_Num!("LIP", 40) / 100
lipC~& = FX_Color~&("LIPC", "#FFFFFF") OR &HFF000000
amt! = FX_Num!("AMOUNT", 100) / 100
' toward the light (screen y runs down)
lx! = COS(ang!): ly! = -SIN(ang!)
b! = _MAX(0.6, blur!)
lw! = 1.5 + dist! * 0.3

FX_Distances
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        IF FX_DIN(i&) <= 0 THEN _CONTINUE
        src~& = FX_ORIG(i&)
        ' the floor
        SELECT CASE fm%
            CASE 1: c~& = FX_Shade~&(src~&, 0.55)
            CASE 2: c~& = floorC~&
            CASE 3: c~& = 0
            CASE ELSE: c~& = src~&
        END SELECT
        ' the walls' shadow: is the surface between here and the light?
        s! = CU_S!(x& + lx! * dist!, y& + ly! * dist!)
        sh! = (1 - FX_Smooth!(-b!, b!, s! - 0.5)) * shad!
        ' a little shadow right at every wall, too (the hole has depth all round)
        sh! = _MAX(sh!, (1 - FX_Smooth!(0, b! * 0.6 + 1, FX_DIN(i&))) * shad! * 0.35)
        IF fm% = 3 THEN
            c~& = FX_Fade~&(shadC~&, sh!)
        ELSE
            c~& = FX_Over~&(c~&, FX_Fade~&(shadC~&, sh!))
        END IF
        ' the far wall, lit: is the surface just behind here, away from the light?
        IF lip! > 0 _ANDALSO FX_DIN(i&) < lw! + 2 THEN
            f! = 1 - FX_Smooth!(-0.9, 0.9, CU_S!(x& - lx! * lw!, y& - ly! * lw!) - 0.5)
            f! = f! * (1 - FX_Smooth!(lw! * 0.5, lw! + 1.5, FX_DIN(i&))) * lip!
            IF f! > 0.003 THEN c~& = FX_Over~&(c~&, FX_Fade~&(lipC~&, FX_Clamp!(f! * 1.1, 0, 1)))
        END IF
        ' keep the shape's own soft edge
        a! = _ALPHA32(src~&) / 255
        IF fm% <> 3 THEN c~& = (c~& AND &HFFFFFF) OR (src~& AND &HFF000000) ELSE c~& = FX_Fade~&(c~&, a!)
        PX(i&) = FX_Mix~&(src~&, c~&, amt!)
    NEXT x&
NEXT y&
FX_Done

'' The signed distance to the hole's edge at (x, y) between pixels (+ inside).
FUNCTION CU_S! (x!, y!)
    DIM x0&, y0&, fx!, fy!, a!, b!, c!, d!
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    a! = FX_SDist!(x0&, y0&): b! = FX_SDist!(x0& + 1, y0&)
    c! = FX_SDist!(x0&, y0& + 1): d! = FX_SDist!(x0& + 1, y0& + 1)
    CU_S! = (a! + (b! - a!) * fx!) * (1 - fy!) + (c! + (d! - c!) * fx!) * fy!
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
