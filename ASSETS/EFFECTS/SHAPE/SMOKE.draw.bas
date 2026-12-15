'' SMOKE - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > SHAPE > SMOKE): smoke rises
'' off what is drawn (its top edges, or all round it: RISES FROM) into the see-through
'' space, curling as it goes. HEIGHT is how far it rises, DENSITY how thick, PLUMES how
'' much it gathers into columns, CURL / CURL SIZE its swirls, WISPS how stringy it is,
'' SPREAD how it billows, WIND leans it. COLOURS: smoke, soot, steam, FG or your own.

'$DRAW:EFFECT
'$UX:INPUT HEIGHT RANGE 10 480 150 1 "HEIGHT"
'$UX:INPUT DENSITY RANGE 0 100 55 1 "DENSITY"
'$UX:INPUT PLUMES RANGE 0 100 45 1 "PLUMES"
'$UX:INPUT CURL RANGE 0 100 50 1 "CURL"
'$UX:INPUT SIZE RANGE 4 200 45 1 "CURL SIZE"
'$UX:INPUT WISPS RANGE 0 100 50 1 "WISPS"
'$UX:INPUT SPREAD RANGE 0 100 45 1 "SPREAD"
'$UX:INPUT WIND RANGE -100 100 0 1 "WIND"
'$UX:INPUT FROM SELECT TOP|ALL EDGES TOP "RISES FROM"
'$UX:INPUT COLORS SELECT SMOKE|SOOT|STEAM|TOXIC|FG|FG/BG|COLOUR SMOKE "COLOURS"
'$UX:INPUT C1 COLOR #C8C8C8 "COLOUR"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$INCLUDE:'../FX-KIT.BI'

DIM hgt!, dens!, plumes!, curl!, csz!, wisps!, spread!, wind!, cols$
DIM x&, y&, i&, n&, k&, b%, steps&, emisFreq!, thr!, e!, prob!
DIM px!, py!, vx!, vy!, age!, life!, rise!, a!, wgt!, t!, c~&, lo~&, hi~&, ps!, p0!
DIM r1&, r2&, r3&, gain!, tone!, allEdges%, src%
hgt! = _MAX(4, FX_Num!("HEIGHT", 150))
dens! = FX_Num!("DENSITY", 55) / 100
plumes! = FX_Num!("PLUMES", 45) / 100
curl! = FX_Num!("CURL", 50) / 100
csz! = _MAX(2, FX_Num!("SIZE", 45))
wisps! = FX_Num!("WISPS", 50) / 100
spread! = FX_Num!("SPREAD", 45) / 100
wind! = FX_Num!("WIND", 0) / 100
allEdges% = (UCASE$(FX_In$("FROM", "TOP")) <> "TOP")
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "SMOKE"))
SELECT CASE cols$
    CASE "SOOT": lo~& = &HFF5A5650~&: hi~& = &HFF181614~&
    CASE "STEAM": lo~& = &HFFC8D4DC~&: hi~& = &HFFFFFFFF~&
    CASE "TOXIC": lo~& = &HFF4A7A18~&: hi~& = &HFFD0FF70~&
    CASE "FG": lo~& = FX_Shade~&(FX_FG~&, 0.7): hi~& = FX_FG~&
    CASE "FG/BG": lo~& = FX_BG~&: hi~& = FX_FG~&
    CASE "COLOUR": c~& = FX_Color~&("C1", "#C8C8C8"): lo~& = FX_Shade~&(c~&, 0.7): hi~& = c~&
    CASE ELSE: lo~& = &HFF7A7A80~&: hi~& = &HFFE4E4E4~&
END SELECT

n& = W& * H&
' three buffers by the smoke's age: young smoke is thin strands, old smoke has billowed out
DIM D1(0 TO n& - 1) AS SINGLE, D2(0 TO n& - 1) AS SINGLE, D3(0 TO n& - 1) AS SINGLE
DIM emis(0 TO W& - 1) AS SINGLE

' how much each column gives off: PLUMES 0 = all of it evenly, 100 = a few separate columns
emisFreq! = 1 / (10 + (1 - plumes!) * 50)
thr! = plumes! * 0.6
FOR x& = 0 TO W& - 1
    e! = FX_Fbm!(x& * emisFreq!, 7.31, 3, 0.5)
    emis(x&) = FX_Smooth!(thr!, thr! + 0.2 + (1 - plumes!) * 0.4, e!)
NEXT x&

' particles: each leaves a see-through pixel just above the shape and drifts up through a
' swirling (curl noise) wind, leaving its trail in the buffers
p0! = 0.35 + dens! * 0.65 ' how many of the edge pixels give off a particle
ps! = 1 / csz!
FOR y& = 1 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        src% = 0
        IF _ALPHA32(FX_ORIG(i&)) >= 128 THEN
            IF _ALPHA32(FX_ORIG(i& - W&)) < 128 THEN
                src% = -1
            ELSEIF allEdges% THEN
                IF x& > 0 THEN IF _ALPHA32(FX_ORIG(i& - 1)) < 128 THEN src% = -1
                IF x& < W& - 1 THEN IF _ALPHA32(FX_ORIG(i& + 1)) < 128 THEN src% = -1
                IF y& < H& - 1 THEN IF _ALPHA32(FX_ORIG(i& + W&)) < 128 THEN src% = -1
            END IF
        END IF
        IF src% THEN
            prob! = emis(x&) * p0!
            IF FX_Rnd! < prob! THEN
                px! = x& + FX_Rnd!: py! = y& - 0.5
                life! = hgt! * (0.55 + 0.6 * FX_Rnd!)
                rise! = 0.8 + 0.4 * FX_Rnd!
                steps& = INT(life! / rise!)
                FOR k& = 0 TO steps&
                    age! = k& / steps&
                    SM_Flow px!, py!, ps!, vx!, vy!
                    ' the swirl grows as the smoke gets away from the source
                    px! = px! + vx! * curl! * (0.25 + age! * 1.5) * 2.2 + wind! * (0.2 + age!) * 1.2
                    py! = py! - rise! + vy! * curl! * (0.25 + age!) * 1.2
                    IF py! < -2 _ORELSE px! < -40 _ORELSE px! > W& + 40 THEN EXIT FOR
                    ' fade in off the edge, fade out with age
                    a! = FX_Smooth!(0, 0.06, age!) * (1 - age!) ^ 0.8
                    b% = INT(age! * 2.999)
                    SM_Deposit px!, py!, a!, b%, D1(), D2(), D3()
                NEXT k&
            END IF
        END IF
    NEXT x&
NEXT y&

' strands stay sharp (WISPS) or soften; older smoke spreads more (SPREAD)
r1& = INT((1 - wisps!) * 2 + 0.5)
r2& = INT(1 + (1 - wisps!) * 2 + spread! * 4)
r3& = INT(2 + (1 - wisps!) * 3 + spread! * 12)
FX_BlurMap D1(), r1&
FX_BlurMap D2(), r2&
FX_BlurMap D3(), r3&

' density -> colour, put behind the shape
gain! = 0.3 + dens! * 1.1
FOR i& = 0 TO n& - 1
    wgt! = D1(i&) + D2(i&) * 1.5 + D3(i&) * 2.6
    IF wgt! > 0.001 THEN
        t! = 1 - EXP(-wgt! * gain!)
        tone! = FX_Clamp!(D1(i&) * 0.6 + t! * 0.7, 0, 1)
        c~& = FX_Mix~&(lo~&, hi~&, tone!)
        a! = FX_Clamp!(t! * (0.6 + 0.4 * dens!), 0, 1)
        PX(i&) = FX_Over~&(FX_Fade~&(c~&, a!), FX_ORIG(i&))
    END IF
NEXT i&
FX_Done

'' The swirling wind at (x, y): a curl noise (it never piles up or thins out).
SUB SM_Flow (x!, y!, s!, vx!, vy!)
    DIM n0!, nx!, ny!, e!, u!, v!
    e! = 0.25
    ' big slow swirls
    u! = x! * s! * 0.4: v! = y! * s! * 0.4
    n0! = FX_Perlin!(u!, v!): nx! = FX_Perlin!(u! + e!, v!): ny! = FX_Perlin!(u!, v! + e!)
    vx! = (ny! - n0!) / e! * 1.1: vy! = -(nx! - n0!) / e! * 1.1
    ' and the curls in them
    u! = x! * s! + 31.7: v! = y! * s! + 11.3
    n0! = FX_Perlin!(u!, v!): nx! = FX_Perlin!(u! + e!, v!): ny! = FX_Perlin!(u!, v! + e!)
    vx! = vx! + (ny! - n0!) / e! * 0.7: vy! = vy! - (nx! - n0!) / e! * 0.7
END SUB

'' Add a! to buffer b% (0..2) at (x, y), spread over four pixels.
SUB SM_Deposit (x!, y!, a!, b%, D1() AS SINGLE, D2() AS SINGLE, D3() AS SINGLE)
    DIM x0&, y0&, fx!, fy!, i&
    x0& = INT(x!): y0& = INT(y!)
    IF x0& < 0 _ORELSE y0& < 0 _ORELSE x0& >= W& - 1 _ORELSE y0& >= H& - 1 THEN EXIT SUB
    fx! = x! - x0&: fy! = y! - y0&
    i& = y0& * W& + x0&
    SELECT CASE b%
        CASE 0
            D1(i&) = D1(i&) + a! * (1 - fx!) * (1 - fy!): D1(i& + 1) = D1(i& + 1) + a! * fx! * (1 - fy!)
            D1(i& + W&) = D1(i& + W&) + a! * (1 - fx!) * fy!: D1(i& + W& + 1) = D1(i& + W& + 1) + a! * fx! * fy!
        CASE 1
            D2(i&) = D2(i&) + a! * (1 - fx!) * (1 - fy!): D2(i& + 1) = D2(i& + 1) + a! * fx! * (1 - fy!)
            D2(i& + W&) = D2(i& + W&) + a! * (1 - fx!) * fy!: D2(i& + W& + 1) = D2(i& + W& + 1) + a! * fx! * fy!
        CASE ELSE
            D3(i&) = D3(i&) + a! * (1 - fx!) * (1 - fy!): D3(i& + 1) = D3(i& + 1) + a! * fx! * (1 - fy!)
            D3(i& + W&) = D3(i& + W&) + a! * (1 - fx!) * fy!: D3(i& + W& + 1) = D3(i& + W& + 1) + a! * fx! * fy!
    END SELECT
END SUB

'$INCLUDE:'../FX-KIT.BM'
