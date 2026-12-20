'' RUST - a DRAW effect (EFFECTS > SHAPE > RUST): corrosion eats into what is drawn - crusty
'' patches of rust, thicker toward the edges, with pits, stains running down from them and
'' a raised, lit crust. COVERAGE is how much rusts, PATCH SIZE how big the patches are, EDGE
'' RUST how much it creeps in from the edges, EAT EDGES lets it eat the edges away; KEEP
'' DETAIL lets the picture's own light and dark show through the rust.

'$DRAW:EFFECT
'$UX:INPUT COVER RANGE 0 100 45 1 "COVERAGE"
'$UX:INPUT SIZE RANGE 2 200 30 1 "PATCH SIZE"
'$UX:INPUT ROUGH RANGE 10 90 55 1 "ROUGHNESS"
'$UX:INPUT EDGES RANGE 0 100 50 1 "EDGE RUST"
'$UX:INPUT PITS RANGE 0 100 30 1 "PITTING"
'$UX:INPUT STAINS RANGE 0 100 40 1 "STAINS"
'$UX:INPUT RELIEF RANGE 0 100 50 1 "RELIEF"
'$UX:INPUT EAT RANGE 0 100 0 1 "EAT EDGES"
'$UX:INPUT KEEP RANGE 0 100 25 1 "KEEP DETAIL"
'$UX:INPUT COLORS SELECT IRON RUST|DEEP RUST|ORANGE FLAKE|VERDIGRIS|TARNISH|FG/BG IRON RUST "COLOURS"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "OPACITY"
'$INCLUDE:'../FX-KIT.BI'

DIM cover!, sz!, rough!, edges!, pits!, stains!, relief!, eat!, keep!, amt!, cols$, ramp$, stainC~&
DIM x&, y&, i&, n&, k&, nv!, e!, thr!, r!, t!, c~&, m~&, gx!, gy!, sh!, a!, p!, s!, lum!
cover! = FX_Num!("COVER", 45) / 100
sz! = _MAX(1, FX_Num!("SIZE", 30))
rough! = FX_Num!("ROUGH", 55) / 100
edges! = FX_Num!("EDGES", 50) / 100
pits! = FX_Num!("PITS", 30) / 100
stains! = FX_Num!("STAINS", 40) / 100
relief! = FX_Num!("RELIEF", 50) / 100
eat! = FX_Num!("EAT", 0) / 100
keep! = FX_Num!("KEEP", 25) / 100
amt! = FX_Num!("AMOUNT", 100) / 100
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "IRON RUST"))
SELECT CASE cols$
    CASE "DEEP RUST": ramp$ = "#200A04 #4A1A0A #7A2C10 #9A4418 #B86A30": stainC~& = _RGB32(70, 30, 14)
    CASE "ORANGE FLAKE": ramp$ = "#5A2008 #A04010 #D86A1C #F09A40 #F8C878": stainC~& = _RGB32(150, 70, 20)
    CASE "VERDIGRIS": ramp$ = "#1C3A30 #2E6A58 #48A088 #78C8B0 #B8E8D8": stainC~& = _RGB32(50, 110, 90)
    CASE "TARNISH": ramp$ = "#101010 #2A2622 #4A443C #6E665A #8E8678": stainC~& = _RGB32(40, 36, 30)
    CASE "FG/BG": ramp$ = RU_Hex$(FX_Shade~&(FX_BG~&, 0.6)) + " " + RU_Hex$(FX_BG~&) + " " + RU_Hex$(FX_Mix~&(FX_BG~&, FX_FG~&, 0.5)) + " " + RU_Hex$(FX_FG~&) + " " + RU_Hex$(FX_Light~&(FX_FG~&, 0.3)): stainC~& = FX_BG~&
    CASE ELSE: ramp$ = "#3A1408 #6E2A0E #A04818 #C46A28 #DC9A58": stainC~& = _RGB32(110, 48, 18)
END SELECT
DIM lut(0 TO 255) AS _UNSIGNED LONG
FOR k& = 0 TO 255: lut(k&) = FX_Ramp~&(k& / 255, ramp$) OR &HFF000000: NEXT k&

' gradient noise from a table (faster than the kit's: no COS / SIN per point)
DIM SHARED RU_GX(0 TO 1023) AS SINGLE, RU_GY(0 TO 1023) AS SINGLE
FOR k& = 0 TO 1023: t! = FX_Hash!(k&, 0, 1) * 6.2831853: RU_GX(k&) = COS(t!): RU_GY(k&) = SIN(t!): NEXT k&

n& = W& * H&
FX_Distances
' the corrosion: a noise field, raised near the edges; rust where it is over the line
DIM fld(0 TO n& - 1) AS SINGLE, rst(0 TO n& - 1) AS SINGLE
thr! = 0.92 - cover! * 0.7
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        IF FX_DIN(i&) <= 0 THEN _CONTINUE
        nv! = RU_Fbm!(x& / sz!, y& / sz!, 5, rough!)
        e! = 1 - FX_Smooth!(0, sz! * 0.9 + 2, FX_DIN(i&))
        nv! = nv! + e! * edges! * 0.38
        fld(i&) = nv!
        rst(i&) = FX_Smooth!(thr! - 0.035, thr! + 0.035, nv!)
    NEXT x&
NEXT y&

' stains: rust washed down by rain, in streaks
DIM stn(0 TO n& - 1) AS SINGLE
IF stains! > 0 THEN
    DIM lenC!, runS!
    FOR x& = 0 TO W& - 1
        lenC! = sz! * (0.3 + 4 * FX_Noise!(x& / 4.5, 11.5) * FX_Noise!(x& / 15, 3.3)) * stains! * 1.5
        runS! = 0
        FOR y& = 0 TO H& - 1
            i& = y& * W& + x&
            IF FX_DIN(i&) <= 0 THEN runS! = 0: _CONTINUE
            IF rst(i&) > runS! THEN runS! = rst(i&) ELSE runS! = runS! * (1 - 1 / (lenC! + 1))
            stn(i&) = runS!
        NEXT y&
    NEXT x&
    FX_BlurMap stn(), 1
END IF

' the crust's height for its light: rust stands up, a little
DIM hgt(0 TO n& - 1) AS SINGLE
FOR i& = 0 TO n& - 1: hgt(i&) = rst(i&) * (0.7 + 0.6 * fld(i&)): NEXT i&
FX_BlurMap hgt(), 1

FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        IF FX_DIN(i&) <= 0 THEN _CONTINUE
        m~& = FX_ORIG(i&)
        lum! = FX_Lum!(m~&)
        r! = rst(i&)
        ' the bare surface: darkened and tinted near the rust, stained below it
        s! = FX_Smooth!(thr! - 0.22, thr!, fld(i&)) * 0.4 + stn(i&) * stains! * 0.9
        IF s! > 0 THEN m~& = FX_Mix~&(m~&, _RGBA32(_RED32(stainC~&), _GREEN32(stainC~&), _BLUE32(stainC~&), _ALPHA32(m~&)), FX_Clamp!(s!, 0, 0.85))
        IF r! > 0 THEN
            ' the rust's own colour: blotchy, grainy
            t! = RU_Fbm!(x& / (sz! * 0.7) + 31, y& / (sz! * 0.7) + 17, 4, 0.6)
            t! = FX_Clamp!(0.5 + (t! - 0.5) * 1.5 + (FX_Hash!(x&, y&, 9) - 0.5) * 0.12 + (r! - 0.5) * 0.25, 0, 1)
            c~& = lut(CLNG(t! * 255))
            IF keep! > 0 THEN c~& = FX_Shade~&(c~&, 1 - keep! + keep! * lum! * 1.8)
            ' pits: dark holes in the thickest rust
            IF pits! > 0 _ANDALSO r! > 0.3 THEN
                p! = RU_Perlin!(x& / 2.3 + 7, y& / 2.3 + 3)
                p! = FX_Smooth!(1 - pits! * 0.32, 1 - pits! * 0.26, p! + r! * 0.1 - 0.1) * r!
                IF p! > 0 THEN c~& = FX_Shade~&(c~&, 1 - p! * 0.75)
            END IF
            m~& = FX_Mix~&(m~&, (c~& AND &HFFFFFF) OR (m~& AND &HFF000000), r!)
        END IF
        ' the crust lit from the top left
        IF relief! > 0 THEN
            gx! = RU_H!(hgt(), x& + 1, y&) - RU_H!(hgt(), x& - 1, y&)
            gy! = RU_H!(hgt(), x&, y& + 1) - RU_H!(hgt(), x&, y& - 1)
            sh! = FX_Clamp!(-(gx! + gy!) * 2.2 * relief!, -0.6, 0.6)
            IF sh! <> 0 THEN m~& = FX_Light~&(m~&, sh! * 0.7)
        END IF
        ' eaten edges: the rust has gone right through
        IF eat! > 0 THEN
            e! = 1 - FX_Smooth!(0, 2 + eat! * sz! * 0.5, FX_DIN(i&))
            a! = FX_Smooth!(1.15 - eat! * 0.6, 1.25 - eat! * 0.6, e! * (0.4 + fld(i&)) + FX_Hash!(x&, y&, 4) * 0.05)
            IF a! > 0 THEN m~& = FX_Fade~&(m~&, 1 - a!)
        END IF
        PX(i&) = FX_Mix~&(PX(i&), m~&, amt!)
    NEXT x&
NEXT y&
FX_Done

'' Gradient noise 0..1 (as FX_Perlin, from the table RU_GX / RU_GY).
FUNCTION RU_Perlin! (x!, y!)
    DIM x0&, y0&, fx!, fy!, u!, v!, a!, b!, c!, d!, h&
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    u! = fx! * fx! * fx! * (fx! * (fx! * 6 - 15) + 10)
    v! = fy! * fy! * fy! * (fy! * (fy! * 6 - 15) + 10)
    h& = FX_PERM((FX_PERM(x0& AND 1023) + (y0& AND 1023)) AND 1023): a! = RU_GX(h&) * fx! + RU_GY(h&) * fy!
    h& = FX_PERM((FX_PERM((x0& + 1) AND 1023) + (y0& AND 1023)) AND 1023): b! = RU_GX(h&) * (fx! - 1) + RU_GY(h&) * fy!
    h& = FX_PERM((FX_PERM(x0& AND 1023) + ((y0& + 1) AND 1023)) AND 1023): c! = RU_GX(h&) * fx! + RU_GY(h&) * (fy! - 1)
    h& = FX_PERM((FX_PERM((x0& + 1) AND 1023) + ((y0& + 1) AND 1023)) AND 1023): d! = RU_GX(h&) * (fx! - 1) + RU_GY(h&) * (fy! - 1)
    a! = a! + (b! - a!) * u!: c! = c! + (d! - c!) * u!
    RU_Perlin! = 0.5 + (a! + (c! - a!) * v!) * 0.7071
END FUNCTION

'' Fractal noise 0..1 (as FX_Fbm, on RU_Perlin).
FUNCTION RU_Fbm! (x!, y!, oct%, gain!)
    DIM i%, f!, amp!, s!, t!
    f! = 1: amp! = 1
    FOR i% = 1 TO oct%
        s! = s! + (RU_Perlin!(x! * f! + i% * 17.1, y! * f! + i% * 31.7) - 0.5) * amp!
        t! = t! + amp!
        f! = f! * 2: amp! = amp! * gain!
    NEXT i%
    RU_Fbm! = FX_Clamp!(0.5 + s! / t! * 1.6, 0, 1)
END FUNCTION

'' m at (x, y), the edge pixel outside the picture.
FUNCTION RU_H! (m() AS SINGLE, x&, y&)
    DIM xx&, yy&
    xx& = _MAX(0, _MIN(W& - 1, x&)): yy& = _MAX(0, _MIN(H& - 1, y&))
    RU_H! = m(yy& * W& + xx&)
END FUNCTION

'' A colour as "#RRGGBB" (for a ramp).
FUNCTION RU_Hex$ (c~&)
    RU_Hex$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
