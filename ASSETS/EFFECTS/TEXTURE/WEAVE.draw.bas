'' WEAVE - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > WEAVE): woven
'' strands, lit and rounded, ducking under each other. PATTERN picks the weave (plain,
'' basket, twill, herringbone); SIZE is a strand's width, GAP the space between strands
'' (CLEAR GAPS lets the picture show through), THREADS the fibres in a strand. COLOURS:
'' a material, FG/BG (warp / weft), two colours, or the picture's own colours.

'$DRAW:EFFECT
'$UX:INPUT PATTERN SELECT PLAIN|BASKET|TWILL|HERRINGBONE PLAIN "PATTERN"
'$UX:INPUT SIZE RANGE 3 80 14 1 "SIZE"
'$UX:INPUT GAP RANGE 0 60 14 1 "GAP"
'$UX:INPUT ROUND RANGE 0 100 70 1 "ROUNDNESS"
'$UX:INPUT THREADS RANGE 0 12 4 1 "THREADS"
'$UX:INPUT VARY RANGE 0 100 25 1 "STRAND VARIATION"
'$UX:INPUT ANGLE RANGE 0 359 0 1 "ANGLE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT COLORS SELECT STRAW|WICKER|RATTAN|LINEN|DENIM|TARTAN|FG/BG|TWO COLOURS|PICTURE STRAW "COLOURS"
'$UX:INPUT C1 COLOR #C8783C "WARP (TWO COLOURS)"
'$UX:INPUT C2 COLOR #F0D8A0 "WEFT (TWO COLOURS)"
'$UX:INPUT CLEARGAP CHECK FALSE "CLEAR GAPS"
'$UX:INPUT MODE SELECT REPLACE|INSIDE|OVER|BEHIND|MULTIPLY|SCREEN|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM pat$, ss!, gapF!, rnd0!, thr!, vary!, ang!, cols$, clearGap%, mode$, amt!
DIM warpC~&, weftC~&, gapC~&, usePic%, tartan%
DIM x&, y&, i&, ca!, sa!, cx!, cy!, u!, v!, ci&, cj&, fu!, fv!, half!, inWarp%, inWeft%
DIM top%, a!, b!, nx!, ny!, nz!, l!, lx!, ly!, lz!, dif!, spec!, k!, dip!, under%
DIM c~&, baseC~&, sh!, fib!, jit!, hx!, hy!, shadow!, d!, ov%, alongP!

pat$ = UCASE$(FX_In$("PATTERN", "PLAIN"))
ss! = _MAX(3, FX_Num!("SIZE", 14))
gapF! = FX_Num!("GAP", 14) / 100
rnd0! = FX_Num!("ROUND", 70) / 100
thr! = FX_Num!("THREADS", 4)
vary! = FX_Num!("VARY", 25) / 100
ang! = FX_Num!("ANGLE", 0) * 3.14159265 / 180
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "STRAW"))
clearGap% = FX_On%("CLEARGAP", 0)
mode$ = UCASE$(FX_In$("MODE", "REPLACE"))
amt! = FX_Num!("AMOUNT", 100) / 100

SELECT CASE cols$
    CASE "WICKER": warpC~& = FX_Hex~&("#8A5A2C"): weftC~& = FX_Hex~&("#B07840")
    CASE "RATTAN": warpC~& = FX_Hex~&("#D8B070"): weftC~& = FX_Hex~&("#C89858")
    CASE "LINEN": warpC~& = FX_Hex~&("#E4DCC8"): weftC~& = FX_Hex~&("#D4CAB2")
    CASE "DENIM": warpC~& = FX_Hex~&("#2E4A7C"): weftC~& = FX_Hex~&("#C8CCD4")
    CASE "TARTAN": warpC~& = FX_Hex~&("#B02828"): weftC~& = FX_Hex~&("#1E3C28"): tartan% = -1
    CASE "FG/BG": warpC~& = FX_FG~&: weftC~& = FX_BG~&
    CASE "TWO COLOURS": warpC~& = FX_Color~&("C1", "#C8783C"): weftC~& = FX_Color~&("C2", "#F0D8A0")
    CASE "PICTURE": usePic% = -1: warpC~& = FX_Hex~&("#E0C080"): weftC~& = warpC~&
    CASE ELSE: warpC~& = FX_Hex~&("#E6C478"): weftC~& = FX_Hex~&("#D8B060")
END SELECT
gapC~& = FX_Shade~&(FX_Mix~&(warpC~&, weftC~&, 0.5), 0.22)

' the light: from the top left, 45 degrees up
lx! = -0.55: ly! = -0.55: lz! = 0.63
half! = (1 - gapF!) / 2 ' a strand's half width, in cells
ca! = COS(ang!): sa! = SIN(ang!): cx! = W& / 2: cy! = H& / 2

FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        ' the weave's own coordinates (turned by ANGLE), in strands
        u! = ((x& - cx!) * ca! + (y& - cy!) * sa!) / ss! + 1000.5
        v! = (-(x& - cx!) * sa! + (y& - cy!) * ca!) / ss! + 1000.5
        ci& = INT(u!): cj& = INT(v!)
        fu! = u! - ci& - 0.5: fv! = v! - cj& - 0.5 ' -0.5..0.5 across the cell
        inWarp% = (ABS(fu!) < half!) ' the vertical strand of column ci
        inWeft% = (ABS(fv!) < half!) ' the horizontal strand of row cj
        IF inWarp% _ANDALSO inWeft% THEN
            top% = WV_Over%(ci&, cj&, pat$)
        ELSEIF inWarp% THEN
            top% = 1
        ELSEIF inWeft% THEN
            top% = 0
        ELSE
            top% = -1
        END IF
        IF top% = -1 THEN
            ' the gap between strands: dark, or see-through
            IF clearGap% THEN c~& = 0 ELSE c~& = gapC~&
            IF usePic% _ANDALSO clearGap% = 0 THEN c~& = FX_Shade~&(FX_ORIG(i&), 0.25)
        ELSE
            ' a = across the strand (-1..1), b = along it (-0.5..0.5 in this cell)
            IF top% = 1 THEN a! = fu! / half!: b! = fv! ELSE a! = fv! / half!: b! = fu!
            ' the strand ducks under the next crossing: down toward that side of the cell
            dip! = 0: under% = 0
            IF top% = 1 THEN
                IF b! > 0 THEN ov% = WV_Over%(ci&, cj& + 1, pat$) ELSE ov% = WV_Over%(ci&, cj& - 1, pat$)
                under% = (ov% = 0)
            ELSE
                IF b! > 0 THEN ov% = WV_Over%(ci& + 1, cj&, pat$) ELSE ov% = WV_Over%(ci& - 1, cj&, pat$)
                under% = (ov% = 1)
            END IF
            IF under% THEN dip! = FX_Smooth!(0.05, 0.5, ABS(b!)) * SGN(b!)
            ' the normal: round across (ROUNDNESS), tipped down where it dips
            k! = rnd0! * 1.4
            hx! = a! * k!: hy! = dip! * 1.6 * rnd0!
            IF top% = 1 THEN nx! = hx!: ny! = hy! ELSE nx! = hy!: ny! = hx!
            nz! = SQR(_MAX(0.05, 1 - a! * a! * rnd0!)) + 0.3
            l! = SQR(nx! * nx! + ny! * ny! + nz! * nz!)
            nx! = nx! / l!: ny! = ny! / l!: nz! = nz! / l!
            dif! = _MAX(0, -(nx! * lx! + ny! * ly!) + nz! * lz!)
            spec! = dif! ^ 12 * 0.35 * rnd0!
            ' the colour: per strand, with a little variation and its threads
            IF top% = 1 THEN
                baseC~& = warpC~&
                IF tartan% _ANDALSO (ci& MOD 4) = 0 THEN baseC~& = FX_Hex~&("#E8D068")
                jit! = FX_Hash!(ci&, 77, 5)
            ELSE
                baseC~& = weftC~&
                IF tartan% _ANDALSO (cj& MOD 3) = 0 THEN baseC~& = FX_Hex~&("#1A1A40")
                jit! = FX_Hash!(91, cj&, 6)
            END IF
            IF usePic% THEN baseC~& = FX_ORIG(i&): IF _ALPHA32(baseC~&) = 0 THEN baseC~& = warpC~&
            sh! = 1 + (jit! - 0.5) * vary! * 0.6
            IF top% = 1 THEN alongP! = v! ELSE alongP! = u!
            sh! = sh! * (1 + (FX_Noise!(a! * 2.5 + jit! * 400, alongP! * 2.5) - 0.5) * (0.15 + vary! * 0.5))
            IF thr! > 0 THEN
                fib! = ABS(SIN((a! * 0.5 + 0.5) * thr! * 3.14159265))
                sh! = sh! * (0.8 + 0.2 * fib!)
            END IF
            ' a soft shadow where the strand meets the gap and where it ducks under
            shadow! = 1 - (1 - FX_Smooth!(1.0, 0.75, ABS(a!))) * 0.35
            IF under% THEN shadow! = shadow! * (1 - FX_Smooth!(0.3, 0.5, ABS(b!)) * 0.45)
            d! = (0.28 + 0.95 * dif!) * sh! * shadow!
            c~& = FX_Light~&(FX_Shade~&(baseC~&, d!), spec!)
        END IF
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' 1 = the warp (vertical strand of column ci) is on top at the crossing (ci, cj), 0 = the weft.
FUNCTION WV_Over% (ci&, cj&, pat$)
    DIM r&, k&
    SELECT CASE pat$
        CASE "BASKET": r& = ((ci& \ 2) + (cj& \ 2)) AND 1
        CASE "TWILL": r& = -(((ci& + cj&) AND 3) < 2)
        CASE "HERRINGBONE"
            k& = ci& AND 7: IF k& >= 4 THEN k& = 7 - k& ' a twill, mirrored every 4 strands
            r& = -(((k& - cj& + 4000) AND 3) < 2)
        CASE ELSE: r& = (ci& + cj&) AND 1
    END SELECT
    WV_Over% = r&
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
