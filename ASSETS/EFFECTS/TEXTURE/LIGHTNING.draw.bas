'' LIGHTNING - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > LIGHTNING):
'' jagged bolts with a white-hot core and a coloured glow, drawn over the picture. A bolt
'' runs from START to END (in % of the picture), JAGGEDNESS bends it, SPIKINESS adds the
'' small zigzags, FORKS branch off it (FORK LENGTH, TAPER: how they thin). BOLTS is how
'' many; DARKEN dims the picture under them, as in a storm.

'$DRAW:EFFECT
'$UX:INPUT X1 RANGE 0 100 45 1 "START X"
'$UX:INPUT Y1 RANGE 0 100 0 1 "START Y"
'$UX:INPUT X2 RANGE 0 100 55 1 "END X"
'$UX:INPUT Y2 RANGE 0 100 100 1 "END Y"
'$UX:INPUT BOLTS RANGE 1 6 1 1 "BOLTS"
'$UX:INPUT JAG RANGE 0 100 50 1 "JAGGEDNESS"
'$UX:INPUT SPIKY RANGE 0 100 45 1 "SPIKINESS"
'$UX:INPUT FORKS RANGE 0 20 5 1 "FORKS"
'$UX:INPUT FORKLEN RANGE 10 100 45 1 "FORK LENGTH"
'$UX:INPUT TAPER RANGE 0 100 60 1 "TAPER"
'$UX:INPUT CORE RANGE 1 12 2 1 "CORE WIDTH"
'$UX:INPUT GLOW RANGE 0 100 50 1 "GLOW"
'$UX:INPUT GCOLOR COLOR #7090FF "GLOW COLOUR"
'$UX:INPUT DARKEN RANGE 0 100 0 1 "DARKEN PICTURE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT MODE SELECT OVER|SCREEN|ADD|REPLACE|BEHIND|INSIDE OVER "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
'$INCLUDE:'../FX-KIT.BI'

' the segments of every bolt: ends, width (times CORE) and brightness
DIM SHARED LT_N&, LT_MAX&
LT_MAX& = 20000
DIM SHARED LT_X1!(1 TO LT_MAX&), LT_Y1!(1 TO LT_MAX&), LT_X2!(1 TO LT_MAX&), LT_Y2!(1 TO LT_MAX&), LT_WD!(1 TO LT_MAX&), LT_BR!(1 TO LT_MAX&)
DIM SHARED LT_JAG!, LT_SPIKY!
' a path being built (LT_Path)
DIM SHARED LT_PX!(0 TO 4096), LT_PY!(0 TO 4096), LT_PN&

DIM ax!, ay!, bx!, by!, bolts&, forks&, forkLen!, taper!, coreW!, glow!, gcol~&, darken!, mode$, amt!
DIM b&, f&, k&, j&, n&, i&, mx!, my!, dx!, dy!, ln!, a!, fl!, w0!, w1!, ex!, ey!, s0&, np&, tw&
DIM r1&, r2&, g!, cv!, c~&, gl~&, cr!, gamma!, sx!, sy!
DIM mainX!(0 TO 4096), mainY!(0 TO 4096)

ax! = FX_Num!("X1", 45) / 100 * W&: ay! = FX_Num!("Y1", 0) / 100 * H&
bx! = FX_Num!("X2", 55) / 100 * W&: by! = FX_Num!("Y2", 100) / 100 * H&
bolts& = FX_Num!("BOLTS", 1)
LT_JAG! = FX_Num!("JAG", 50) / 100
LT_SPIKY! = FX_Num!("SPIKY", 45) / 100
forks& = FX_Num!("FORKS", 5)
forkLen! = FX_Num!("FORKLEN", 45) / 100
taper! = FX_Num!("TAPER", 60) / 100
coreW! = FX_Num!("CORE", 2)
glow! = FX_Num!("GLOW", 50) / 100
gcol~& = FX_Color~&("GCOLOR", "#7090FF")
darken! = FX_Num!("DARKEN", 0) / 100
FX_SetSeed FX_Num!("SEED", 1)
mode$ = UCASE$(FX_In$("MODE", "OVER"))
amt! = FX_Num!("AMOUNT", 100) / 100

FOR b& = 1 TO bolts&
    ' each bolt starts and ends a little apart from the others
    sx! = ax! + (b& > 1) * -(FX_Rnd! - 0.5) * W& * 0.3
    sy! = ay!
    ex! = bx! + (b& > 1) * -(FX_Rnd! - 0.5) * W& * 0.4
    ey! = by! + (b& > 1) * (FX_Rnd! * 0.3) * (by! - ay!)
    LT_Path sx!, sy!, ex!, ey!
    np& = LT_PN&
    FOR k& = 0 TO np&: mainX!(k&) = LT_PX!(k&): mainY!(k&) = LT_PY!(k&): NEXT k&
    IF b& = 1 THEN w0! = 1 ELSE w0! = 0.75
    LT_AddPath w0!, w0! * 0.8, 1
    ' forks: from a point on the bolt, off to one side, thinner, toward their own end
    FOR f& = 1 TO forks&
        k& = INT(np& * (0.08 + FX_Rnd! * 0.72))
        j& = _MIN(np&, k& + 3)
        dx! = mainX!(j&) - mainX!(k&): dy! = mainY!(j&) - mainY!(k&)
        a! = _ATAN2(dy!, dx!) + (0.35 + FX_Rnd! * 0.6) * SGN(FX_Rnd! - 0.5)
        ln! = SQR((ex! - mainX!(k&)) ^ 2 + (ey! - mainY!(k&)) ^ 2)
        fl! = ln! * forkLen! * (0.4 + FX_Rnd! * 0.6) + 4
        LT_Path mainX!(k&), mainY!(k&), mainX!(k&) + COS(a!) * fl!, mainY!(k&) + SIN(a!) * fl!
        w1! = w0! * (1 - k& / np& * 0.2) * (1 - taper! * 0.45)
        s0& = LT_N& + 1
        LT_AddPath w1!, w1! * (1 - taper! * 0.9), 0.85
        ' a twig or two off the fork
        FOR tw& = 1 TO INT(FX_Rnd! * 2.4)
            n& = s0& + INT(FX_Rnd! * (LT_N& - s0&) * 0.7)
            IF n& >= 1 _ANDALSO n& <= LT_N& THEN
                a! = _ATAN2(LT_Y2!(n&) - LT_Y1!(n&), LT_X2!(n&) - LT_X1!(n&)) + (0.4 + FX_Rnd! * 0.6) * SGN(FX_Rnd! - 0.5)
                mx! = LT_X1!(n&): my! = LT_Y1!(n&)
                LT_Path mx!, my!, mx! + COS(a!) * fl! * 0.35, my! + SIN(a!) * fl! * 0.35
                LT_AddPath LT_WD!(n&) * (1 - taper! * 0.4), LT_WD!(n&) * (1 - taper! * 0.95), 0.7
            END IF
        NEXT tw&
    NEXT f&
NEXT b&

' the core: each segment drawn soft into a map of 0..1
n& = W& * H&
DIM core(0 TO n& - 1) AS SINGLE, gl1(0 TO n& - 1) AS SINGLE, gl2(0 TO n& - 1) AS SINGLE
FOR k& = 1 TO LT_N&
    LT_Seg core(), k&, coreW!
NEXT k&
' the glow: the core blurred near and far
IF glow! > 0 THEN
    r1& = _MAX(1, INT(coreW! * 1.5 + glow! * 4))
    r2& = _MAX(2, INT(glow! * _MIN(W&, H&) * 0.06 + coreW! * 3))
    FOR i& = 0 TO n& - 1: gl1(i&) = core(i&): gl2(i&) = core(i&): NEXT i&
    FX_BlurMap gl1(), r1&
    FX_BlurMap gl2(), r2&
END IF
gamma! = 0.6

FOR i& = 0 TO n& - 1
    IF darken! > 0 THEN PX(i&) = FX_Shade~&(PX(i&), 1 - darken! * 0.8)
    cv! = core(i&)
    g! = 0
    IF glow! > 0 THEN g! = FX_Clamp!(gl1(i&) * (r1& * 2 + 1) / (coreW! + 1) * 0.55 + gl2(i&) * (r2& * 2 + 1) / (coreW! + 1) * 0.5, 0, 1) ^ gamma! * glow! * 1.4
    g! = FX_Clamp!(g!, 0, 1)
    IF cv! > 0.003 _ORELSE g! > 0.003 THEN
        ' glow colour, brightening to white in the core
        cr! = FX_Clamp!(cv! * 1.2, 0, 1)
        gl~& = FX_Fade~&(gcol~&, g!)
        c~& = FX_Over~&(gl~&, _RGBA32(255, 255, 255, cr! * 255))
        c~& = FX_Over~&(c~&, FX_Fade~&(FX_Mix~&(gcol~&, _RGB32(255, 255, 255), 0.6), FX_Clamp!(cv! * 3, 0, 1) * 0.5 * (1 - cr!)))
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    ELSEIF mode$ = "REPLACE" THEN
        PX(i&) = FX_Blend~&(PX(i&), 0, mode$, amt!)
    END IF
NEXT i&
FX_Done

'' A jagged path from (x1, y1) to (x2, y2) into LT_PX / LT_PY (LT_PN segments): the
'' straight line split again and again, each middle pushed aside (JAGGEDNESS), less
'' each time - SPIKINESS keeps more of it at the fine end.
SUB LT_Path (x1!, y1!, x2!, y2!)
    DIM lvl&, k&, m&, ln!, amp!, dx!, dy!, mx!, my!, o!
    DIM tx!(0 TO 4096), ty!(0 TO 4096)
    LT_PX!(0) = x1!: LT_PY!(0) = y1!: LT_PX!(1) = x2!: LT_PY!(1) = y2!: LT_PN& = 1
    ln! = SQR((x2! - x1!) ^ 2 + (y2! - y1!) ^ 2)
    amp! = 0.06 + LT_JAG! * 0.3
    DO WHILE ln! / LT_PN& > 3 _ANDALSO LT_PN& < 2048
        m& = 0
        FOR k& = 0 TO LT_PN& - 1
            dx! = LT_PX!(k& + 1) - LT_PX!(k&): dy! = LT_PY!(k& + 1) - LT_PY!(k&)
            mx! = (LT_PX!(k&) + LT_PX!(k& + 1)) / 2: my! = (LT_PY!(k&) + LT_PY!(k& + 1)) / 2
            o! = (FX_Rnd! - 0.5) * 2 * amp!
            tx!(m&) = LT_PX!(k&): ty!(m&) = LT_PY!(k&)
            tx!(m& + 1) = mx! - dy! * o!: ty!(m& + 1) = my! + dx! * o!
            m& = m& + 2
        NEXT k&
        tx!(m&) = LT_PX!(LT_PN&): ty!(m&) = LT_PY!(LT_PN&)
        FOR k& = 0 TO m&: LT_PX!(k&) = tx!(k&): LT_PY!(k&) = ty!(k&): NEXT k&
        LT_PN& = m&
        lvl& = lvl& + 1
        IF lvl& < 3 THEN amp! = amp! * 0.9 ELSE amp! = amp! * (0.62 + LT_SPIKY! * 0.4) ' (the offset is of a segment that halves each time)
    LOOP
END SUB

'' The path in LT_PX / LT_PY as segments, width wa to wb (times CORE), brightness br.
SUB LT_AddPath (wa!, wb!, br!)
    DIM k&, t!
    FOR k& = 0 TO LT_PN& - 1
        IF LT_N& >= LT_MAX& THEN EXIT SUB
        LT_N& = LT_N& + 1
        t! = k& / LT_PN&
        LT_X1!(LT_N&) = LT_PX!(k&): LT_Y1!(LT_N&) = LT_PY!(k&)
        LT_X2!(LT_N&) = LT_PX!(k& + 1): LT_Y2!(LT_N&) = LT_PY!(k& + 1)
        LT_WD!(LT_N&) = wa! + (wb! - wa!) * t!
        LT_BR!(LT_N&) = br! * (1 - t! * 0.15)
    NEXT k&
END SUB

'' Segment k into the map m: a soft line, cw * its width wide (the brightest wins).
SUB LT_Seg (m() AS SINGLE, k&, cw!)
    DIM x1!, y1!, x2!, y2!, r!, xa&, xb&, ya&, yb&, i&, j&, dx!, dy!, l2!, t!, qx!, qy!, d!, v!, idx&
    x1! = LT_X1!(k&): y1! = LT_Y1!(k&): x2! = LT_X2!(k&): y2! = LT_Y2!(k&)
    r! = _MAX(0.35, cw! * LT_WD!(k&) / 2)
    xa& = _MAX(0, INT(_MIN(x1!, x2!) - r! - 1)): xb& = _MIN(W& - 1, INT(_MAX(x1!, x2!) + r! + 1))
    ya& = _MAX(0, INT(_MIN(y1!, y2!) - r! - 1)): yb& = _MIN(H& - 1, INT(_MAX(y1!, y2!) + r! + 1))
    dx! = x2! - x1!: dy! = y2! - y1!: l2! = dx! * dx! + dy! * dy!
    FOR j& = ya& TO yb&
        FOR i& = xa& TO xb&
            qx! = i& + 0.5: qy! = j& + 0.5
            IF l2! > 0 THEN t! = FX_Clamp!(((qx! - x1!) * dx! + (qy! - y1!) * dy!) / l2!, 0, 1) ELSE t! = 0
            d! = SQR((x1! + t! * dx! - qx!) ^ 2 + (y1! + t! * dy! - qy!) ^ 2)
            v! = FX_Cov!(r! + 0.5 - d!) * LT_BR!(k&)
            IF r! < 0.5 THEN v! = v! * (r! + 0.5) ' thinner than a pixel: fainter
            idx& = j& * W& + i&
            IF v! > m(idx&) THEN m(idx&) = v!
        NEXT i&
    NEXT j&
END SUB

'$INCLUDE:'../FX-KIT.BM'
