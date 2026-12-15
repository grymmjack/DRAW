'' MOTION-TRAIL - a DRAW effect (EFFECTS > SHAPE > MOTION TRAIL): what is drawn speeds
'' along, leaving a fading trail of itself into the see-through space behind it. DIRECTION
'' is the way the trail goes (180: to the left, as if moving right), LENGTH how long it is,
'' FADE how quickly it dies away; SMEAR stretches the shape, GHOSTS leaves copies; STREAKS
'' breaks it into speed lines. A picture with nothing see-through is smeared over itself.

'$DRAW:EFFECT
'$UX:INPUT LENGTH RANGE 2 400 70 1 "LENGTH"
'$UX:INPUT ANGLE RANGE 0 359 180 1 "DIRECTION"
'$UX:INPUT STYLE SELECT SMEAR|GHOSTS SMEAR "STYLE"
'$UX:INPUT COPIES RANGE 2 16 5 1 "GHOSTS (GHOSTS)"
'$UX:INPUT FADE RANGE 0 100 50 1 "FADE"
'$UX:INPUT STREAKS RANGE 0 100 0 1 "STREAKS"
'$UX:INPUT OPAC RANGE 0 100 80 1 "TRAIL OPACITY"
'$UX:INPUT TINT SELECT OWN COLOURS|TO FG|TO COLOUR OWN COLOURS "TRAIL COLOUR"
'$UX:INPUT C1 COLOR #40A0FF "FADES TO (TO COLOUR)"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$INCLUDE:'../FX-KIT.BI'

DIM tlen!, ang!, ghosts%, copies&, fade!, streaks!, opac!, tint%, tintC~&, ux!, uy!, sx!, sy!, sl!
DIM x&, y&, i&, n&, k&, x0&, x1&, xs&, y0&, y1&, ys&, qx!, qy!, d!, q!, t!, a!, c~&, v!, pw!, acc~&, ox&, oy&
tlen! = _MAX(1, FX_Num!("LENGTH", 70))
ang! = FX_Num!("ANGLE", 180) * 3.14159265 / 180
ghosts% = (UCASE$(FX_In$("STYLE", "SMEAR")) = "GHOSTS")
copies& = _MAX(1, FX_Num!("COPIES", 5))
fade! = FX_Num!("FADE", 50) / 100
streaks! = FX_Num!("STREAKS", 0) / 100
opac! = FX_Num!("OPAC", 80) / 100
SELECT CASE UCASE$(FX_In$("TINT", "OWN COLOURS"))
    CASE "TO FG": tint% = 1: tintC~& = FX_FG~&
    CASE "TO COLOUR": tint% = 1: tintC~& = FX_Color~&("C1", "#40A0FF")
END SELECT
FX_SetSeed FX_Num!("SEED", 1)
pw! = 0.35 + fade! * 2.6 ' how the trail fades: (1 - t) ^ pw
' the trail's way (screen y runs down) and one step along it (its longer part is 1 pixel)
ux! = COS(ang!): uy! = -SIN(ang!)
sl! = 1 / _MAX(ABS(ux!), ABS(uy!))
sx! = ux! * sl!: sy! = uy! * sl!
n& = W& * H&
IF sx! >= 0 THEN x0& = 0: x1& = W& - 1: xs& = 1 ELSE x0& = W& - 1: x1& = 0: xs& = -1
IF sy! >= 0 THEN y0& = 0: y1& = H& - 1: ys& = 1 ELSE y0& = H& - 1: y1& = 0: ys& = -1

FX_Distances
IF FX_HASCLEAR% = 0 THEN
    ' nothing see-through: a smear over the picture itself (a one-sided motion blur)
    DIM cr(0 TO n& - 1) AS SINGLE, cg(0 TO n& - 1) AS SINGLE, cb(0 TO n& - 1) AS SINGLE
    q! = EXP(-sl! / (tlen! * (0.15 + 0.5 * (1 - fade!))))
    FOR y& = y0& TO y1& STEP ys&
        FOR x& = x0& TO x1& STEP xs&
            i& = y& * W& + x&
            c~& = FX_ORIG(i&)
            qx! = x& - sx!: qy! = y& - sy!
            IF qx! < 0 _ORELSE qy! < 0 _ORELSE qx! > W& - 1 _ORELSE qy! > H& - 1 THEN
                cr(i&) = _RED32(c~&): cg(i&) = _GREEN32(c~&): cb(i&) = _BLUE32(c~&)
            ELSE
                cr(i&) = _RED32(c~&) * (1 - q!) + MT_Bi!(cr(), qx!, qy!) * q!
                cg(i&) = _GREEN32(c~&) * (1 - q!) + MT_Bi!(cg(), qx!, qy!) * q!
                cb(i&) = _BLUE32(c~&) * (1 - q!) + MT_Bi!(cb(), qx!, qy!) * q!
            END IF
            PX(i&) = FX_Mix~&(c~&, _RGBA32(cr(i&), cg(i&), cb(i&), _ALPHA32(c~&)), opac!)
        NEXT x&
    NEXT y&
    FX_Done
END IF

IF ghosts% THEN
    ' copies of the shape along the way, the furthest faintest, the nearest on top
    FOR y& = 0 TO H& - 1
        FOR x& = 0 TO W& - 1
            i& = y& * W& + x&
            acc~& = 0
            FOR k& = copies& TO 1 STEP -1
                t! = k& / copies&
                ox& = CLNG(x& - ux! * tlen! * t!): oy& = CLNG(y& - uy! * tlen! * t!)
                c~& = FX_AtClear~&(ox&, oy&)
                IF _ALPHA32(c~&) = 0 THEN _CONTINUE
                a! = (1 - t! + 1 / copies&) ^ pw! * opac!
                IF tint% THEN c~& = FX_Mix~&(c~&, (tintC~& AND &HFFFFFF) OR (c~& AND &HFF000000), t!)
                acc~& = FX_Over~&(acc~&, FX_Fade~&(c~&, FX_Clamp!(a! * MT_Streak!(x&, y&, ux!, uy!, streaks!, t!), 0, 1)))
            NEXT k&
            IF acc~& THEN PX(i&) = FX_Over~&(acc~&, PX(i&))
        NEXT x&
    NEXT y&
    FX_Done
END IF

' the smear: each pixel takes from the one a step back toward the shape - how far that is,
' how much shape is behind it, and the colour of the shape's trailing edge
DIM dist(0 TO n& - 1) AS SINGLE, cov(0 TO n& - 1) AS SINGLE
DIM pr(0 TO n& - 1) AS SINGLE, pg(0 TO n& - 1) AS SINGLE, pb(0 TO n& - 1) AS SINGLE
FOR y& = y0& TO y1& STEP ys&
    FOR x& = x0& TO x1& STEP xs&
        i& = y& * W& + x&
        c~& = FX_ORIG(i&)
        IF _ALPHA32(c~&) >= 128 THEN
            dist(i&) = 0: cov(i&) = 1
            pr(i&) = _RED32(c~&): pg(i&) = _GREEN32(c~&): pb(i&) = _BLUE32(c~&)
        ELSE
            qx! = x& - sx!: qy! = y& - sy!
            IF qx! < 0 _ORELSE qy! < 0 _ORELSE qx! > W& - 1 _ORELSE qy! > H& - 1 THEN
                dist(i&) = tlen! + 1
            ELSE
                d! = MT_Bi!(dist(), qx!, qy!) + sl!
                IF d! > tlen! + 1 THEN d! = tlen! + 1
                dist(i&) = d!
                cov(i&) = MT_Bi!(cov(), qx!, qy!)
                pr(i&) = MT_Bi!(pr(), qx!, qy!): pg(i&) = MT_Bi!(pg(), qx!, qy!): pb(i&) = MT_Bi!(pb(), qx!, qy!)
            END IF
        END IF
    NEXT x&
NEXT y&
FOR i& = 0 TO n& - 1
    IF FX_DIN(i&) > 0 _ORELSE cov(i&) <= 0.002 THEN _CONTINUE
    x& = i& MOD W&: y& = i& \ W&
    t! = dist(i&) / tlen!
    v! = MT_Streak!(x&, y&, ux!, uy!, streaks!, t!)
    IF t! >= 1 _ORELSE v! <= 0 THEN _CONTINUE
    a! = cov(i&) * (1 - t!) ^ pw! * opac! * v!
    IF a! <= 0.002 THEN _CONTINUE
    q! = cov(i&)
    c~& = _RGB32(pr(i&) / q!, pg(i&) / q!, pb(i&) / q!)
    IF tint% THEN c~& = FX_Mix~&(c~&, tintC~& OR &HFF000000, t!)
    PX(i&) = FX_Over~&(FX_Fade~&(c~&, FX_Clamp!(a!, 0, 1)), PX(i&))
NEXT i&
FX_Done

'' m at (x, y) between pixels (bilinear; inside the picture).
FUNCTION MT_Bi! (m() AS SINGLE, x!, y!)
    DIM x0&, y0&, fx!, fy!, x1&, y1&
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    x1& = _MIN(W& - 1, x0& + 1): y1& = _MIN(H& - 1, y0& + 1)
    MT_Bi! = (m(y0& * W& + x0&) * (1 - fx!) + m(y0& * W& + x1&) * fx!) * (1 - fy!) + (m(y1& * W& + x0&) * (1 - fx!) + m(y1& * W& + x1&) * fx!) * fy!
END FUNCTION

'' STREAKS: how much of the trail shows at (x, y), t of the way along it - each line across
'' the trail its own length, so it breaks into speed lines. 1 = all of it.
FUNCTION MT_Streak! (x&, y&, ux!, uy!, s!, t!)
    DIM v!, l!
    IF s! <= 0 THEN MT_Streak! = 1: EXIT FUNCTION
    v! = -uy! * x& + ux! * y& ' (across the trail)
    l! = FX_Noise!(v! / 2.5, 5.5) * 0.6 + FX_Noise!(v! / 9, 9.5) * 0.4
    l! = 1 - s! * (1 - l! * l! * 1.6)
    IF l! <= 0 THEN EXIT FUNCTION
    MT_Streak! = 1 - FX_Smooth!(l! * 0.7, l!, t!) * s!
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
