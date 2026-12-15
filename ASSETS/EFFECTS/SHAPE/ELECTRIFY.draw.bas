'' ELECTRIFY - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > SHAPE > ELECTRIFY):
'' electricity crackles around what is drawn - forked bolts leap off its edge, a crackle
'' of thin sparks hugs it, the whole lit by a glow. REACH is how far it gets from the
'' edge, BOLTS how many leap, BRANCH / JAGGED / ARC their forks, kinks and curl back to
'' the shape, CRACKLE the sparks, GLOW the haze. On a picture with nothing see-through
'' it crackles in from the picture's border. COLOURS: electric blue, violet ... or yours.

'$DRAW:EFFECT
'$UX:INPUT REACH RANGE 4 300 45 1 "REACH"
'$UX:INPUT BOLTS RANGE 0 100 40 1 "BOLTS"
'$UX:INPUT BRANCH RANGE 0 100 50 1 "BRANCH"
'$UX:INPUT JAGGED RANGE 0 100 55 1 "JAGGED"
'$UX:INPUT ARC RANGE 0 100 30 1 "ARC"
'$UX:INPUT CRACKLE RANGE 0 100 50 1 "CRACKLE"
'$UX:INPUT GLOW RANGE 0 100 60 1 "GLOW"
'$UX:INPUT THICK RANGE 5 60 12 1 "BOLT WIDTH"
'$UX:INPUT COLORS SELECT ELECTRIC|VIOLET|PINK|TOXIC|FIRE|GOLD|FG|COLOUR ELECTRIC "COLOURS"
'$UX:INPUT C1 COLOR #40A0FF "COLOUR"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$INCLUDE:'../FX-KIT.BI'

DIM reach!, bolts!, branch!, jag!, arcK!, crackle!, glow!, thick!, cols$, arcC~&
DIM x&, y&, i&, n&, k&, ne&, nb&, fd!, m!, r1!, r2!, s1!, s2!, v!, c~&, a!, t!, inward%
DIM nx!, ny!, ang!, gr&, wx!, wy!
reach! = _MAX(2, FX_Num!("REACH", 45))
bolts! = FX_Num!("BOLTS", 40) / 100
branch! = FX_Num!("BRANCH", 50) / 100
jag! = FX_Num!("JAGGED", 55) / 100
arcK! = FX_Num!("ARC", 30) / 100
crackle! = FX_Num!("CRACKLE", 50) / 100
glow! = FX_Num!("GLOW", 60) / 100
thick! = FX_Num!("THICK", 12) / 10
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "ELECTRIC"))
SELECT CASE cols$
    CASE "VIOLET": arcC~& = &HFF9050FF~&
    CASE "PINK": arcC~& = &HFFFF40C0~&
    CASE "TOXIC": arcC~& = &HFF60FF40~&
    CASE "FIRE": arcC~& = &HFFFF6018~&
    CASE "GOLD": arcC~& = &HFFFFC030~&
    CASE "FG": arcC~& = FX_FG~&
    CASE "COLOUR": arcC~& = FX_Color~&("C1", "#40A0FF")
    CASE ELSE: arcC~& = &HFF3C8CFF~&
END SELECT

n& = W& * H&
FX_Distances
' the free space the electricity goes into: around the shape (or in from the border)
inward% = (FX_HASCLEAR% = 0)
DIM FD(0 TO n& - 1) AS SINGLE, E(0 TO n& - 1) AS SINGLE, G(0 TO n& - 1) AS SINGLE
DIM ex(0 TO n& - 1) AS LONG ' the edge pixels (where bolts start)
FOR i& = 0 TO n& - 1
    IF inward% THEN FD(i&) = FX_DIN(i&) ELSE FD(i&) = FX_DOUT(i&)
    IF FD(i&) > 0 _ANDALSO FD(i&) <= 1.5 THEN ex(ne&) = i&: ne& = ne& + 1
NEXT i&

' crackle: thin ridges of a warped noise, strongest at the edge
IF crackle! > 0 THEN
    s1! = 1 / (14 + reach! * 0.25): s2! = s1! * 2.3
    FOR y& = 0 TO H& - 1
        FOR x& = 0 TO W& - 1
            i& = y& * W& + x&
            fd! = FD(i&)
            IF fd! > 0 _ANDALSO fd! < reach! * 1.1 THEN
                m! = EXP(-fd! / (reach! * 0.28)) * crackle!
                IF m! > 0.02 THEN
                    wx! = (FX_Perlin!(x& * s1! * 0.5, y& * s1! * 0.5) - 0.5) * 3
                    wy! = (FX_Perlin!(x& * s1! * 0.5 + 9.7, y& * s1! * 0.5 + 3.1) - 0.5) * 3
                    r1! = 1 - ABS(FX_Perlin!(x& * s1! + wx!, y& * s1! + wy!) - 0.5) * 2
                    r2! = 1 - ABS(FX_Perlin!(x& * s2! + wx! * 2 + 5.3, y& * s2! + wy! * 2) - 0.5) * 2
                    v! = r1! ^ 28 + 0.7 * r2! ^ 36 * FX_Smooth!(0.3, 0.6, r1!)
                    E(i&) = v! * m! * 1.6
                END IF
            END IF
        NEXT x&
    NEXT y&
END IF

' bolts: from edge pixels picked at random, out along the edge's normal
nb& = INT(bolts! * bolts! * 60 * _MIN(4, _MAX(0.3, ne& / 1500)) + 0.5)
IF ne& > 0 THEN
    FOR k& = 1 TO nb&
        i& = ex(INT(FX_Rnd! * ne&))
        x& = i& MOD W&: y& = i& \ W&
        FX_Normal x&, y&, nx!, ny!
        IF inward% THEN nx! = -nx!: ny! = -ny!
        IF nx! = 0 _ANDALSO ny! = 0 THEN ang! = FX_Rnd! * 6.283 ELSE ang! = _ATAN2(ny!, nx!)
        ang! = ang! + (FX_Rnd! - 0.5) * 1.2
        EL_Bolt x& + 0.5, y& + 0.5, ang!, reach! * (0.45 + 0.9 * FX_Rnd!), thick!, 1, jag!, branch!, arcK!, E(), 0
    NEXT k&
END IF

' the glow: the light blurred out
IF glow! > 0 THEN
    FOR i& = 0 TO n& - 1: G(i&) = E(i&): NEXT i&
    gr& = INT(2 + reach! * 0.12 + glow! * 6)
    FX_BlurMap G(), gr&
END IF
' a thin glowing rim along the edge itself
FOR i& = 0 TO n& - 1
    fd! = FD(i&)
    IF fd! > 0 THEN t! = EXP(-fd! / 2.2) * 0.35 ELSE t! = 0
    v! = E(i&) + G(i&) * glow! * 7 + t! * (0.3 + glow!)
    IF FX_DIN(i&) > 0 _ANDALSO inward% = 0 THEN v! = v! * EXP(-FX_DIN(i&) / 3) ' (only a touch over the shape)
    IF v! > 0.01 THEN
        ' hot white core, the colour around it
        c~& = FX_Mix~&(arcC~&, &HFFFFFFFF~&, FX_Clamp!((v! - 0.55) * 1.6, 0, 1))
        a! = FX_Clamp!(v! * 1.3, 0, 1)
        PX(i&) = FX_Over~&(FX_ORIG(i&), FX_Fade~&(c~&, a!))
    END IF
NEXT i&
FX_Done

'' A bolt from (x, y) heading ang! (radians) for ln! pixels, wid! wide, at strength a!; it
'' kinks (jag), forks (branch, up to two levels) and bends round (arc) as it goes.
SUB EL_Bolt (x!, y!, ang!, ln!, wid!, a!, jag!, branch!, arcK!, E() AS SINGLE, depth%)
    DIM px!, py!, qx!, qy!, d!, st!, bend!, aa!, t!, heading!, sd!
    px! = x!: py! = y!: heading! = ang!
    st! = 3 + (1 - jag!) * 6 + FX_Rnd! * 3
    bend! = (0.3 + 0.7 * FX_Rnd!) * arcK! * 0.09
    IF FX_Rnd! < 0.5 THEN bend! = -bend!
    d! = 0
    DO WHILE d! < ln!
        t! = d! / ln!
        ' each step kinks off the bolt's course; the course itself wanders and bends round
        heading! = heading! + (FX_Rnd! - 0.5) * 0.25 + bend! * (1 + t! * 3)
        sd! = heading! + (FX_Rnd! - 0.5) * (0.3 + jag! * 1.9)
        qx! = px! + COS(sd!) * st!: qy! = py! + SIN(sd!) * st!
        aa! = a! * (1 - t! * 0.75)
        EL_Seg px!, py!, qx!, qy!, wid! * (1 - t! * 0.6), aa!, E()
        IF depth% < 2 _ANDALSO FX_Rnd! < branch! * 0.09 THEN
            EL_Bolt qx!, qy!, heading! + (FX_Rnd! - 0.5) * 1.8, (ln! - d!) * (0.3 + 0.4 * FX_Rnd!), wid! * 0.6, aa! * 0.75, jag!, branch!, arcK!, E(), depth% + 1
        END IF
        px! = qx!: py! = qy!: d! = d! + st!
        IF px! < -10 _ORELSE py! < -10 _ORELSE px! > W& + 10 _ORELSE py! > H& + 10 THEN EXIT DO
    LOOP
END SUB

'' A soft line segment into E (the brighter one wins).
SUB EL_Seg (x1!, y1!, x2!, y2!, wid!, a!, E() AS SINGLE)
    DIM x0&, xe&, y0&, ye&, i&, j&, dx!, dy!, l2!, t!, d!, r!, v!, qx!, qy!
    r! = wid! / 2
    x0& = _MAX(0, INT(_MIN(x1!, x2!) - r! - 2)): xe& = _MIN(W& - 1, INT(_MAX(x1!, x2!) + r! + 2))
    y0& = _MAX(0, INT(_MIN(y1!, y2!) - r! - 2)): ye& = _MIN(H& - 1, INT(_MAX(y1!, y2!) + r! + 2))
    dx! = x2! - x1!: dy! = y2! - y1!: l2! = dx! * dx! + dy! * dy!
    FOR j& = y0& TO ye&
        FOR i& = x0& TO xe&
            qx! = i& + 0.5: qy! = j& + 0.5
            IF l2! > 0 THEN t! = FX_Clamp!(((qx! - x1!) * dx! + (qy! - y1!) * dy!) / l2!, 0, 1) ELSE t! = 0
            d! = SQR((x1! + t! * dx! - qx!) ^ 2 + (y1! + t! * dy! - qy!) ^ 2)
            v! = a! * FX_Clamp!(r! + 0.7 - d!, 0, 1)
            IF v! > E(j& * W& + i&) THEN E(j& * W& + i&) = v!
        NEXT i&
    NEXT j&
END SUB

'$INCLUDE:'../FX-KIT.BM'
