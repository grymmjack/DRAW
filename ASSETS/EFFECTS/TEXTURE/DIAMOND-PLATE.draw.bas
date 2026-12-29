'' DIAMOND-PLATE - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > DIAMOND
'' PLATE): metal tread plate - raised bars turned this way and that, lit from LIGHT. SIZE
'' is the pattern's pitch, LENGTH / WIDTH a bar's, SHARPNESS its edge, ROUNDNESS its ends
'' (pointed to round), DEPTH how high it stands. METAL picks the metal; BUMPS dents the
'' sheet, BRUSHED streaks it, GRIME darkens it round the bars (rust, on RUSTY).

'$DRAW:EFFECT
'$UX:INPUT SIZE RANGE 6 120 24 1 "SIZE"
'$UX:INPUT LENGTH RANGE 20 100 62 1 "BAR LENGTH"
'$UX:INPUT WIDTH RANGE 5 50 20 1 "BAR WIDTH"
'$UX:INPUT SHARP RANGE 0 100 50 1 "SHARPNESS"
'$UX:INPUT ROUND RANGE 0 100 30 1 "ROUNDNESS"
'$UX:INPUT DEPTH RANGE 0 100 60 1 "DEPTH"
'$UX:INPUT BUMPS RANGE 0 100 15 1 "BUMPS"
'$UX:INPUT BRUSHED RANGE 0 100 40 1 "BRUSHED"
'$UX:INPUT GRIME RANGE 0 100 20 1 "GRIME"
'$UX:INPUT LIGHT RANGE 0 359 135 1 "LIGHT ANGLE"
'$UX:INPUT ANGLE RANGE 0 359 0 1 "ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT METAL SELECT STEEL|ALUMINIUM|CHROME|BRASS|COPPER|GOLD|BLACK|RUSTY|FG/BG STEEL "METAL"
'$UX:INPUT MODE SELECT REPLACE|INSIDE|OVER|BEHIND|MULTIPLY|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
'$INCLUDE:'../FX-KIT.BI'

DIM sz!, blen!, bwid!, sharp!, rnd0!, depth!, bumps!, brushed!, grime!, lang!, ang!, metal$, mode$, amt!
DIM dk~&, md~&, lt~&, rust%, shiny!
DIM n&, x&, y&, i&, ca!, sa!, cx!, cy!, u!, v!, ci&, cj&, fu!, fv!, a!, b!, hl!, hw!, d!, dc!, dp!, qa!, bev!, t!, h!
DIM gx!, gy!, nx!, ny!, nz!, l!, lx!, ly!, lz!, dif!, spec!, env!, c~&, g!, r!, gr!, aa%, k%, x0!, y0!, hs!, ds!, ts!

sz! = _MAX(6, FX_Num!("SIZE", 24))
blen! = FX_Num!("LENGTH", 62) / 100
bwid! = FX_Num!("WIDTH", 20) / 100
sharp! = FX_Num!("SHARP", 50) / 100
rnd0! = FX_Num!("ROUND", 30) / 100
depth! = FX_Num!("DEPTH", 60) / 100
bumps! = FX_Num!("BUMPS", 15) / 100
brushed! = FX_Num!("BRUSHED", 40) / 100
grime! = FX_Num!("GRIME", 20) / 100
lang! = FX_Num!("LIGHT", 135) * 3.14159265 / 180
ang! = FX_Num!("ANGLE", 0) * 3.14159265 / 180
aa% = FX_On%("ANTIALIAS", 0) ' (not said: an older picture, as it was)
FX_SetSeed FX_Num!("SEED", 1)
metal$ = UCASE$(FX_In$("METAL", "STEEL"))
mode$ = UCASE$(FX_In$("MODE", "REPLACE"))
amt! = FX_Num!("AMOUNT", 100) / 100
' a metal: its dark, middle and light, and how mirror-like it is
shiny! = 0.6
SELECT CASE metal$
    CASE "ALUMINIUM": DP_Metal dk~&, md~&, lt~&, "#5C6064", "#A8ACB0", "#EEF0F2": shiny! = 0.45
    CASE "CHROME": DP_Metal dk~&, md~&, lt~&, "#202428", "#8890A0", "#FFFFFF": shiny! = 1
    CASE "BRASS": DP_Metal dk~&, md~&, lt~&, "#4A3810", "#A88A3C", "#F8E8A0": shiny! = 0.7
    CASE "COPPER": DP_Metal dk~&, md~&, lt~&, "#4A1C0C", "#B0603A", "#FFC8A0": shiny! = 0.7
    CASE "GOLD": DP_Metal dk~&, md~&, lt~&, "#5A3C00", "#C89820", "#FFF4B0": shiny! = 0.8
    CASE "BLACK": DP_Metal dk~&, md~&, lt~&, "#0C0C0E", "#2A2C30", "#7A7E86": shiny! = 0.5
    CASE "RUSTY": DP_Metal dk~&, md~&, lt~&, "#2E2A28", "#6E6A66", "#B8B4AE": shiny! = 0.35: rust% = -1
    CASE "FG/BG": dk~& = FX_BG~&: lt~& = FX_FG~&: md~& = FX_Mix~&(dk~&, lt~&, 0.55)
    CASE ELSE: DP_Metal dk~&, md~&, lt~&, "#3C4046", "#8A9098", "#E4E8EC"
END SELECT

n& = W& * H&
DIM hm(0 TO n& - 1) AS SINGLE, gm(0 TO n& - 1) AS SINGLE
hl! = sz! * 1.4142 * 0.5 * blen! ' a bar's half length and half width, pixels
hw! = _MAX(0.8, sz! * bwid! * 0.5)
IF hw! > hl! THEN hw! = hl!
bev! = _MAX(0.6, hw! * (1.05 - sharp!)) ' how far in its edge slopes
ca! = COS(ang!): sa! = SIN(ang!): cx! = W& / 2: cy! = H& / 2
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        ' the bars: at the pixel's middle, or the mean of 4 x 4 places in it
        hs! = 0: ds! = 0: ts! = 0
        FOR k% = 0 TO _IIF(aa%, 15, 0)
            IF aa% THEN x0! = x& + (k% AND 3) / 4 - 0.375: y0! = y& + (k% \ 4) / 4 - 0.375 ELSE x0! = x&: y0! = y&
            u! = (x0! - cx!) * ca! + (y0! - cy!) * sa! + sz! * 500
            v! = -(x0! - cx!) * sa! + (y0! - cy!) * ca! + sz! * 500
            ci& = INT(u! / sz!): cj& = INT(v! / sz!)
            fu! = u! - (ci& + 0.5) * sz!: fv! = v! - (cj& + 0.5) * sz!
            ' each cell's bar lies one diagonal or the other, by turns
            IF (ci& + cj&) AND 1 THEN
                a! = (fu! + fv!) * 0.70711: b! = (fv! - fu!) * 0.70711
            ELSE
                a! = (fu! - fv!) * 0.70711: b! = (fu! + fv!) * 0.70711
            END IF
            ' the bar's distance (pixels, - inside): pointed ends mixed with round ones
            qa! = _MAX(ABS(a!) - (hl! - hw!), 0)
            dc! = SQR(qa! * qa! + b! * b!) - hw!
            dp! = (ABS(a!) * hw! / hl! + ABS(b!) - hw!) / SQR(1 + (hw! / hl!) * (hw! / hl!))
            d! = dp! + (dc! - dp!) * rnd0!
            t! = FX_Clamp!(-d! / bev!, 0, 1)
            h! = t! * (2 - t!) * hw! * 0.9 * depth! ' raised, rounded over at the edge
            hs! = hs! + h!: ds! = ds! + d!: ts! = ts! + t!
        NEXT k%
        h! = hs! / k%: d! = ds! / k%: t! = ts! / k% ' (k% = how many)
        ' the sheet: dented, and brushed (streaks along the plate)
        IF bumps! > 0 THEN h! = h! + (FX_Noise!(x& / (sz! * 0.6), y& / (sz! * 0.6)) - 0.5) * bumps! * sz! * 0.12
        hm(i&) = h!
        g! = 0
        IF grime! > 0 THEN ' dirt where the bars meet the sheet, and in patches
            g! = (1 - FX_Smooth!(0, hw! * 1.5 + 2, d!)) * (1 - t!) * 0.8
            g! = g! + FX_Smooth!(0.45, 0.75, FX_Fbm!(x& / (sz! * 3) + 40, y& / (sz! * 3), 3, 0.55)) * (1 - t! * 0.7) * 0.7
            g! = FX_Clamp!(g! * grime! * 1.4, 0, 1)
        END IF
        gm(i&) = g!
    NEXT x&
NEXT y&

' lit as metal: a dark-to-light ramp by how it faces the light, a sharp highlight
lx! = COS(lang!) * 0.7: ly! = -SIN(lang!) * 0.7: lz! = 0.7
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        gx! = (hm(y& * W& + _MIN(W& - 1, x& + 1)) - hm(y& * W& + _MAX(0, x& - 1))) * 0.5
        gy! = (hm(_MIN(H& - 1, y& + 1) * W& + x&) - hm(_MAX(0, y& - 1) * W& + x&)) * 0.5
        nx! = -gx!: ny! = -gy!: nz! = 1
        l! = SQR(nx! * nx! + ny! * ny! + 1)
        nx! = nx! / l!: ny! = ny! / l!: nz! = nz! / l!
        dif! = nx! * lx! + ny! * ly! + nz! * lz! ' -1..1
        spec! = FX_Clamp!(2 * dif! * nz! - lz!, 0, 1) ^ (6 + shiny! * 50) * (0.4 + shiny! * 0.8)
        ' brushed streaks and a soft reflection of the room across the sheet
        r! = (FX_Noise!(x& * ca! / 40 + y& * sa! / 40, (-x& * sa! + y& * ca!) / 0.8) - 0.5) * brushed! * 0.35
        env! = (FX_Noise!(x& / (sz! * 6) + 9, y& / (sz! * 6)) - 0.5) * 0.25 * shiny!
        t! = FX_Clamp!(0.18 + (dif! - 0.2) * 1.1 + r! + env!, 0, 1)
        IF t! < 0.5 THEN c~& = FX_Mix~&(dk~&, md~&, t! * 2) ELSE c~& = FX_Mix~&(md~&, lt~&, (t! - 0.5) * 2)
        gr! = gm(i&)
        IF gr! > 0 THEN
            IF rust% THEN
                c~& = FX_Mix~&(c~&, FX_Shade~&(_RGB32(150, 70, 30), 0.6 + dif! * 0.6 + (FX_Noise!(x& / 2.5, y& / 2.5) - 0.5) * 0.7), gr!)
                spec! = spec! * (1 - gr!)
            ELSE
                c~& = FX_Shade~&(c~&, 1 - gr! * 0.75): spec! = spec! * (1 - gr! * 0.8)
            END IF
        END IF
        c~& = FX_Light~&(c~&, FX_Clamp!(spec!, 0, 1))
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' A metal's three colours from hex.
SUB DP_Metal (dk~&, md~&, lt~&, a$, b$, c$)
    dk~& = FX_Hex~&(a$): md~& = FX_Hex~&(b$): lt~& = FX_Hex~&(c$)
END SUB

'$INCLUDE:'../FX-KIT.BM'
