'' GRID - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > RENDER > GRID): a smooth,
'' even grid - SQUARE, DOTS, CROSSES, ISOMETRIC, TRIANGLES or HEX - every SPACING
'' pixels, LINE WIDTH wide, SUBDIVISIONS fainter lines between. COLOURS: the foreground
'' (or background) colour, your own, or a look (GRAPH PAPER, BLUEPRINT, SYNTHWAVE ...).
'' PERSPECTIVE FLOOR lays it flat to a HORIZON, ROTATION turns it, GLOW makes it shine.

'$DRAW:EFFECT
'$UX:INPUT KIND SELECT SQUARE|DOTS|CROSSES|ISOMETRIC|TRIANGLES|HEX SQUARE "GRID"
'$UX:INPUT SPACING RANGE 2 200 16 1 "SPACING"
'$UX:INPUT LINEW RANGE 0.5 12 1 0.5 "LINE WIDTH"
'$UX:INPUT SUBDIV RANGE 1 10 1 1 "SUBDIVISIONS"
'$UX:INPUT STYLE SELECT FG|BG|CUSTOM|GRAPH PAPER|BLUEPRINT|SYNTHWAVE|TERMINAL FG "COLOURS"
'$UX:INPUT C1 COLOR #FFFFFF "LINES (CUSTOM)"
'$UX:INPUT C2 COLOR #102040 "BACKGROUND (CUSTOM)"
'$UX:INPUT FILL CHECK FALSE "FILL THE BACKGROUND"
'$UX:INPUT GLOW RANGE 0 100 0 1 "GLOW"
'$UX:INPUT PERSP CHECK FALSE "PERSPECTIVE FLOOR"
'$UX:INPUT HORIZON RANGE 0 95 40 1 "HORIZON (%)"
'$UX:INPUT FADE RANGE 0 100 50 1 "FADE INTO THE DISTANCE"
'$UX:INPUT ANGLE RANGE 0 359 0 1 "ROTATION"
'$UX:INPUT MODE SELECT OVER|REPLACE|BEHIND|INSIDE|MULTIPLY|SCREEN|OVERLAY|DIFFERENCE OVER "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
'$INCLUDE:'../FX-KIT.BI'

DIM kind%, sp!, lw!, sbd%, style$, fill%, glow!, persp%, hy!, fade!, ang!, ca!, sa!, mode$, amt!
DIM lineC~&, minC~&, bgC~&, glowC~&, skyTop~&, skyMid~&, skyHor~&, sky%, minA!
DIM x&, y&, i&, k%, sx!, sy!, wx!, wz!, ux!, uy!, vx!, vy!, ax!, ay!, bx!, by!, dyh!, camH!
DIM cm!, cn!, c~&, t!, sc!, nx!, ny!, gt!, gr&, a!, ga!, fr!
DIM fnx!(1 TO 3), fny!(1 TO 3), nf%
REDIM cmap(0 TO W& * H& - 1) AS SINGLE, nmap(0 TO W& * H& - 1) AS SINGLE, fmap(0 TO W& * H& - 1) AS SINGLE
SELECT CASE UCASE$(FX_In$("KIND", "SQUARE"))
    CASE "DOTS": kind% = 1
    CASE "CROSSES": kind% = 2
    CASE "ISOMETRIC": kind% = 3
    CASE "TRIANGLES": kind% = 4
    CASE "HEX": kind% = 5
    CASE ELSE: kind% = 0
END SELECT
sp! = _MAX(2, FX_Num!("SPACING", 16))
lw! = _MAX(0.25, FX_Num!("LINEW", 1))
sbd% = _MAX(1, FX_Num!("SUBDIV", 1))
fill% = FX_On%("FILL", 0)
glow! = FX_Num!("GLOW", 0) / 100
persp% = FX_On%("PERSP", 0)
hy! = FX_Num!("HORIZON", 40) / 100 * H&
fade! = FX_Num!("FADE", 50) / 100
ang! = FX_Num!("ANGLE", 0) * _PI / 180
mode$ = FX_In$("MODE", "OVER")
amt! = FX_Num!("AMOUNT", 100) / 100
style$ = UCASE$(FX_In$("STYLE", "FG"))
minA! = 0.45
SELECT CASE style$ ' the lines, the background (clear unless filled)
    CASE "BG": lineC~& = FX_BG~&: IF fill% THEN bgC~& = FX_FG~&
    CASE "CUSTOM": lineC~& = FX_Color~&("C1", "#FFFFFF"): IF fill% THEN bgC~& = FX_Color~&("C2", "#102040")
    CASE "GRAPH PAPER": lineC~& = FX_Hex~&("#5C94C8"): minC~& = FX_Hex~&("#A8CCEC"): bgC~& = FX_Hex~&("#F8F6EC"): minA! = 0.8
    CASE "BLUEPRINT": lineC~& = FX_Hex~&("#E4F0FCE0"): bgC~& = FX_Hex~&("#1C4C8C"): minA! = 0.4
    CASE "SYNTHWAVE": lineC~& = FX_Hex~&("#FF48C8"): glowC~& = FX_Hex~&("#FF2AA0"): bgC~& = FX_Hex~&("#0C0420"): sky% = -1
        skyTop~& = FX_Hex~&("#0A0420"): skyMid~& = FX_Hex~&("#40104E"): skyHor~& = FX_Hex~&("#FF5A8C")
    CASE "TERMINAL": lineC~& = FX_Hex~&("#38FF78"): glowC~& = FX_Hex~&("#10C048"): bgC~& = FX_Hex~&("#020C06"): minA! = 0.35
    CASE ELSE: lineC~& = FX_FG~&: IF fill% THEN bgC~& = FX_BG~&
END SELECT
IF minC~& = 0 THEN minC~& = lineC~&
IF glowC~& = 0 THEN glowC~& = lineC~&
' the line families' normals (in the grid's own turn)
SELECT CASE kind%
    CASE 3: nf% = 3: FOR k% = 1 TO 3: fnx!(k%) = COS((k% - 1) * _PI / 3): fny!(k%) = SIN((k% - 1) * _PI / 3): NEXT k%
    CASE 4: nf% = 3: FOR k% = 1 TO 3: fnx!(k%) = COS(_PI / 2 + (k% - 1) * _PI / 3): fny!(k%) = SIN(_PI / 2 + (k% - 1) * _PI / 3): NEXT k%
    CASE ELSE: nf% = 2: fnx!(1) = 1: fny!(1) = 0: fnx!(2) = 0: fny!(2) = 1
END SELECT
ca! = COS(ang!): sa! = SIN(ang!)
camH! = _MAX(1, H& - hy!)

' 1. how much of each pixel is line (major, minor), with no shimmer where they crowd
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        sx! = x& + 0.5 - W& / 2: sy! = y& + 0.5 - H& / 2
        fr! = 1
        IF persp% THEN ' onto the floor: (wx, wz), and how they change a pixel across / down
            dyh! = y& + 0.5 - hy!
            IF dyh! < 0.5 THEN cmap(i&) = 0: nmap(i&) = 0: _CONTINUE
            wx! = sx! * camH! / dyh!: wz! = H& * camH! / dyh!
            ax! = camH! / dyh!: ay! = 0 '                 d(wx, wz) / dx
            bx! = -sx! * camH! / (dyh! * dyh!): by! = -H& * camH! / (dyh! * dyh!) ' d(wx, wz) / dy
            fr! = (dyh! / camH!) ^ (fade! * 2.4)
        ELSE
            wx! = sx!: wz! = sy!: ax! = 1: ay! = 0: bx! = 0: by! = 1
        END IF
        ' turned by ROTATION
        ux! = wx! * ca! + wz! * sa!: uy! = -wx! * sa! + wz! * ca!
        vx! = ax! * ca! + ay! * sa!: vy! = -ax! * sa! + ay! * ca!: ax! = vx!: ay! = vy!
        vx! = bx! * ca! + by! * sa!: vy! = -bx! * sa! + by! * ca!: bx! = vx!: by! = vy!
        cm! = 0: cn! = 0
        SELECT CASE kind%
            CASE 0, 3, 4 ' lines
                FOR k% = 1 TO nf%
                    cm! = _MAX(cm!, GR_Line!(ux! * fnx!(k%) + uy! * fny!(k%), ax! * fnx!(k%) + ay! * fny!(k%), bx! * fnx!(k%) + by! * fny!(k%), sp!, lw!))
                    IF sbd% > 1 THEN cn! = _MAX(cn!, GR_Line!(ux! * fnx!(k%) + uy! * fny!(k%), ax! * fnx!(k%) + ay! * fny!(k%), bx! * fnx!(k%) + by! * fny!(k%), sp! / sbd%, _MAX(0.5, lw! * 0.7)))
                NEXT k%
            CASE 1 ' dots, at the crossings
                sc! = SQR(ABS(ax! * by! - ay! * bx!)) ' grid units a pixel holds
                nx! = ux! / sp!: ny! = uy! / sp!
                t! = SQR((nx! - CINT(nx!)) ^ 2 + (ny! - CINT(ny!)) ^ 2) * sp! / sc!
                cm! = FX_Cov!(lw! * 1.2 + 0.5 - t!)
                gt! = sc! / sp!: IF gt! > 0.2 THEN cm! = cm! + (_MIN(1, 4.5 * (lw! * 1.2) ^ 2 * gt! * gt!) - cm!) * FX_Smooth!(0.2, 0.45, gt!)
            CASE 2 ' crosses: the lines only near the crossings
                nx! = ux! / sp!: ny! = uy! / sp!
                IF ABS(ny! - CINT(ny!)) < 0.18 THEN cm! = GR_Line!(ux!, ax!, bx!, sp!, lw!)
                IF ABS(nx! - CINT(nx!)) < 0.18 THEN cm! = _MAX(cm!, GR_Line!(uy!, ay!, by!, sp!, lw!))
            CASE ELSE ' hexagons: the distance to the edge of the one the pixel is in
                sc! = SQR(ABS(ax! * by! - ay! * bx!))
                t! = GR_HexEdge!(ux! / sp!, uy! / sp!) * sp! / sc!
                cm! = FX_Cov!(lw! / 2 + 0.5 - t!)
                gt! = sc! / sp!: IF gt! > 0.25 THEN cm! = cm! + (_MIN(1, lw! * gt! * 2.3) - cm!) * FX_Smooth!(0.25, 0.6, gt!)
        END SELECT
        cmap(i&) = cm! * fr!: nmap(i&) = cn! * fr!
    NEXT x&
NEXT y&

' 2. a glow: the lines blurred and laid under them
IF glow! > 0 THEN
    FOR i& = 0 TO W& * H& - 1: fmap(i&) = cmap(i&): NEXT i&
    gr& = 1 + CLNG(glow! * _MAX(3, sp! * 0.35))
    FX_BlurMap fmap(), gr&
END IF

' 3. the colours
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        c~& = bgC~&
        IF sky% THEN ' synthwave: a sky to the horizon, the floor dark below
            IF persp% = 0 _ORELSE y& < hy! THEN
                t! = y& / _MAX(1, GR_SkyH!(persp%, hy!, H&))
                IF t! < 0.6 THEN c~& = FX_Mix~&(skyTop~&, skyMid~&, t! / 0.6) ELSE c~& = FX_Mix~&(skyMid~&, skyHor~&, (t! - 0.6) / 0.4)
            END IF
            IF persp% _ANDALSO y& >= hy! THEN c~& = FX_Mix~&(skyHor~&, bgC~&, FX_Clamp!((y& - hy!) / 6, 0, 1))
        END IF
        IF glow! > 0 THEN
            ga! = FX_Clamp!(fmap(i&) * glow! * 2.6, 0, 0.9)
            IF ga! > 0 THEN c~& = FX_Over~&(c~&, FX_Fade~&(glowC~&, ga!))
        END IF
        a! = nmap(i&) * minA!
        IF a! > 0 THEN c~& = FX_Over~&(c~&, FX_Fade~&(minC~&, a!))
        a! = cmap(i&)
        IF a! > 0 THEN c~& = FX_Over~&(c~&, FX_Fade~&(lineC~&, a!))
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' How much of a pixel a family of lines covers: d = where the pixel is across them (grid
'' units), dx / dy = how that changes a pixel right / down; lines every s, wid pixels wide.
'' Where they crowd closer than a few pixels they fade to their average (no shimmer).
FUNCTION GR_Line! (d!, dx!, dy!, s!, wid!)
    DIM t!, g!, px!, cv!
    t! = d! / s!: t! = ABS(t! - CINT(t!))
    g! = SQR(dx! * dx! + dy! * dy!) / s! ' lines a pixel crosses
    IF g! <= 0 THEN EXIT FUNCTION
    px! = t! / g!
    cv! = FX_Cov!(wid! / 2 + 0.5 - px!)
    IF g! > 0.2 THEN cv! = cv! + (_MIN(0.65, wid! * g!) - cv!) * FX_Smooth!(0.2, 0.5, g!)
    GR_Line! = cv!
END FUNCTION

'' In a field of hexagons one unit across (flat side to flat side): how far (x, y) is from
'' the edge of the hexagon it is in.
FUNCTION GR_HexEdge! (x!, y!)
    DIM ax!, ay!, bx!, by!, qx!, qy!, h!
    ax! = x! - (INT(x! / 1) + 0.5): ay! = y! - (INT(y! / 1.7320508) + 0.5) * 1.7320508
    bx! = x! - (INT((x! - 0.5) / 1) + 1): by! = y! - (INT((y! - 0.8660254) / 1.7320508) + 1) * 1.7320508
    IF ax! * ax! + ay! * ay! < bx! * bx! + by! * by! THEN qx! = ABS(ax!): qy! = ABS(ay!) ELSE qx! = ABS(bx!): qy! = ABS(by!)
    h! = _MAX(qx! * 0.5 + qy! * 0.8660254, qx!)
    GR_HexEdge! = _MAX(0, 0.5 - h!)
END FUNCTION

'' The sky's height: down to the horizon on a floor, else the whole picture.
FUNCTION GR_SkyH! (persp%, hy!, h&)
    IF persp% THEN GR_SkyH! = hy! ELSE GR_SkyH! = h&
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
