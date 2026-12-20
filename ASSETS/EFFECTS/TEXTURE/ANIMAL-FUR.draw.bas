'' ANIMAL-FUR - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > ANIMAL FUR):
'' thousands of hairs, dark at the root and light at the tip, lying the way DIRECTION
'' says and wandering by CURL. COLOURS: a coat (tabby, ginger, tiger...), FG/BG, two
'' colours, or PICTURE - the picture's own colours grow fur, and its edges go fuzzy.
'' MARKINGS adds stripes, spots, rosettes or patches, furry at their edges too.

'$DRAW:EFFECT
'$UX:INPUT LENGTH RANGE 3 60 14 1 "HAIR LENGTH"
'$UX:INPUT DENSITY RANGE 10 100 60 1 "DENSITY"
'$UX:INPUT DIRECTION RANGE 0 359 100 1 "DIRECTION"
'$UX:INPUT CURL RANGE 0 100 25 1 "CURL"
'$UX:INPUT SHINE RANGE 0 100 45 1 "SHINE"
'$UX:INPUT COLORS SELECT PICTURE|FG/BG|TWO COLOURS|TABBY|GINGER|GOLDEN|TIGER|LEOPARD|GREY|BLACK|WHITE PICTURE "COLOURS"
'$UX:INPUT C1 COLOR #B08050 "FUR (TWO COLOURS)"
'$UX:INPUT C2 COLOR #302010 "MARKINGS (TWO COLOURS)"
'$UX:INPUT MARKS SELECT NONE|STRIPES|SPOTS|ROSETTES|PATCHES NONE "MARKINGS"
'$UX:INPUT MARKSIZE RANGE 10 300 60 1 "MARKING SIZE"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT MODE SELECT REPLACE|INSIDE|OVER|BEHIND|MULTIPLY|SCREEN|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED AF_UNDER~&, AF_MID~&, AF_TIP~&, AF_MRK~&, AF_MARKS$, AF_MS!, AF_DIR!, AF_SEEDX!
DIM hairL!, dens!, curl!, shine!, cols$, mode$, amt!, usePic%, anyDrawn%
DIM x&, y&, i&, n&, k&, nS&, s&, st&, steps&, b&, nb&, kMin!, kMax!
DIM rx!, ry!, px0!, py0!, a!, ca!, sa!, t!, m!, tone!, flowS!, hl!, jit!
DIM cMid~&, cUnd~&, cTip~&, alpha!, rootC~&, r0!, g0!, b0!, r1!, g1!, b1!, r2!, g2!, b2!, cr!, cg!, cb!, u!
DIM gx0&, gw&, gh&, fx!, fy!, ix&, iy&, f!

hairL! = _MAX(3, FX_Num!("LENGTH", 14))
dens! = FX_Num!("DENSITY", 60) / 100
AF_DIR! = FX_Num!("DIRECTION", 100) * 3.14159265 / 180
curl! = FX_Num!("CURL", 25) / 100
shine! = FX_Num!("SHINE", 45) / 100
cols$ = UCASE$(FX_In$("COLORS", "PICTURE"))
AF_MARKS$ = UCASE$(FX_In$("MARKS", "NONE"))
AF_MS! = _MAX(4, FX_Num!("MARKSIZE", 60))
FX_SetSeed FX_Num!("SEED", 1)
AF_SEEDX! = FX_Rnd! * 500
mode$ = UCASE$(FX_In$("MODE", "REPLACE"))
amt! = FX_Num!("AMOUNT", 100) / 100
n& = W& * H&

' PICTURE with nothing drawn falls back to FG/BG (else there is nothing to grow fur on)
FOR i& = 0 TO n& - 1
    IF _ALPHA32(FX_ORIG(i&)) THEN anyDrawn% = -1: EXIT FOR
NEXT i&
IF cols$ = "PICTURE" _ANDALSO anyDrawn% = 0 THEN cols$ = "FG/BG"
SELECT CASE cols$
    CASE "PICTURE": usePic% = -1: AF_Coat "#000000", "#000000", "#000000", "#000000"
    CASE "FG/BG": AF_Coat "", "", "", "": AF_MID~& = FX_FG~&: AF_MRK~& = FX_BG~&
    CASE "TWO COLOURS": AF_Coat "", "", "", "": AF_MID~& = FX_Color~&("C1", "#B08050"): AF_MRK~& = FX_Color~&("C2", "#302010")
    CASE "TABBY": AF_Coat "#3A2A1E", "#8C7458", "#E0D0B0", "#2A1E14"
    CASE "GINGER": AF_Coat "#5A2A10", "#C86A28", "#F8C888", "#8A3C14"
    CASE "GOLDEN": AF_Coat "#6A4418", "#C8963C", "#F8E0A0", "#8A5A20"
    CASE "TIGER": AF_Coat "#5A2A08", "#E07818", "#F8D090", "#140A04"
    CASE "LEOPARD": AF_Coat "#6A4818", "#D0A048", "#F8E8B8", "#24160A"
    CASE "GREY": AF_Coat "#2A2C30", "#787E88", "#DCE0E8", "#34363C"
    CASE "BLACK": AF_Coat "#060606", "#1E1E22", "#787884", "#000000"
    CASE "WHITE": AF_Coat "#8A8478", "#DCD8D0", "#FFFFFF", "#A09888"
END SELECT
IF AF_UNDER~& = 0 _ANDALSO usePic% = 0 THEN ' FG/BG and TWO COLOURS: the coat from one colour
    AF_UNDER~& = FX_Shade~&(AF_MID~&, 0.35): AF_TIP~& = FX_Light~&(AF_MID~&, 0.45)
END IF

' the markings, once per pixel
DIM mk(0 TO n& - 1) AS SINGLE
IF usePic% = 0 _ANDALSO AF_MARKS$ <> "NONE" THEN
    FOR y& = 0 TO H& - 1
        FOR x& = 0 TO W& - 1: mk(y& * W& + x&) = AF_Mark!(x&, y&): NEXT x&
    NEXT y&
END IF

' the undercoat: the short dark hair under the long hair
DIM SHARED AF_FUR(0 TO n& - 1) AS _UNSIGNED LONG
FOR i& = 0 TO n& - 1
    IF usePic% THEN
        AF_FUR(i&) = FX_Shade~&(FX_ORIG(i&), 0.4)
    ELSE
        AF_FUR(i&) = FX_Mix~&(AF_UNDER~&, FX_Shade~&(AF_MRK~&, 0.7), mk(i&))
    END IF
NEXT i&

' the way the fur lies, on a coarse grid over the picture and a hair's length round it
flowS! = hairL! * 3 + 20
gx0& = INT(hairL!) + 8: gw& = (W& + 2 * gx0&) \ 4 + 2: gh& = (H& + 2 * gx0&) \ 4 + 2
DIM fl(0 TO gw& - 1, 0 TO gh& - 1) AS SINGLE
FOR y& = 0 TO gh& - 1
    FOR x& = 0 TO gw& - 1
        fl(x&, y&) = (FX_Perlin!((x& * 4 - gx0&) / flowS! + AF_SEEDX!, (y& * 4 - gx0&) / flowS!) - 0.5) * curl! * 7
    NEXT x&
NEXT y&

' the hairs: roots scattered over the picture and a hair's length round it
nS& = INT((W& + 2 * hairL!) * (H& + 2 * hairL!) * dens! * 2.4 / (hairL! + 2)) + 1
DIM hx!(0 TO nS& - 1), hy!(0 TO nS& - 1), hk!(0 TO nS& - 1), ord&(0 TO nS& - 1)
ca! = COS(AF_DIR!): sa! = SIN(AF_DIR!)
kMin! = 1E+30: kMax! = -1E+30
FOR s& = 0 TO nS& - 1
    hx!(s&) = -hairL! + FX_Rnd! * (W& + 2 * hairL!)
    hy!(s&) = -hairL! + FX_Rnd! * (H& + 2 * hairL!)
    hk!(s&) = hx!(s&) * ca! + hy!(s&) * sa! ' how far along the fur's way
    IF hk!(s&) < kMin! THEN kMin! = hk!(s&)
    IF hk!(s&) > kMax! THEN kMax! = hk!(s&)
NEXT s&
' drawn from the far end back: a hair's tip lies over the roots of the hairs ahead of it
nb& = INT(kMax! - kMin!) + 2
DIM cnt&(0 TO nb&)
FOR s& = 0 TO nS& - 1: b& = INT(kMax! - hk!(s&)): cnt&(b& + 1) = cnt&(b& + 1) + 1: NEXT s&
FOR b& = 1 TO nb&: cnt&(b&) = cnt&(b&) + cnt&(b& - 1): NEXT b&
FOR s& = 0 TO nS& - 1
    b& = INT(kMax! - hk!(s&)): ord&(cnt&(b&)) = s&: cnt&(b&) = cnt&(b&) + 1
NEXT s&

FOR k& = 0 TO nS& - 1
    s& = ord&(k&)
    rx! = hx!(s&): ry! = hy!(s&)
    x& = _MAX(0, _MIN(W& - 1, INT(rx!))): y& = _MAX(0, _MIN(H& - 1, INT(ry!)))
    ' its colours: the coat (or the picture at its root), its markings, its own tone
    IF usePic% THEN
        rootC~& = FX_ORIG(y& * W& + x&)
        IF rx! < 0 _ORELSE ry! < 0 _ORELSE rx! >= W& _ORELSE ry! >= H& THEN rootC~& = 0
        IF _ALPHA32(rootC~&) < 128 THEN _CONTINUE
        cMid~& = rootC~&: cUnd~& = FX_Shade~&(rootC~&, 0.45): cTip~& = FX_Light~&(rootC~&, 0.5)
    ELSE
        m! = mk(y& * W& + x&)
        cMid~& = FX_Mix~&(AF_MID~&, AF_MRK~&, m!)
        cUnd~& = FX_Mix~&(AF_UNDER~&, FX_Shade~&(AF_MRK~&, 0.7), m!)
        cTip~& = FX_Mix~&(AF_TIP~&, FX_Light~&(AF_MRK~&, 0.25), m!)
    END IF
    ' hairs clump: neighbours share a tone
    tone! = (0.8 + 0.45 * FX_Perlin!(rx! / (hairL! * 1.2) + AF_SEEDX!, ry! / (hairL! * 1.2))) * (0.88 + FX_Rnd! * 0.24)
    cTip~& = FX_Mix~&(cMid~&, cTip~&, 0.35 + shine! * 0.65)
    cUnd~& = FX_Shade~&(cUnd~&, tone!): cMid~& = FX_Shade~&(cMid~&, tone!): cTip~& = FX_Shade~&(cTip~&, tone!)
    r0! = _RED32(cUnd~&): g0! = _GREEN32(cUnd~&): b0! = _BLUE32(cUnd~&)
    r1! = _RED32(cMid~&): g1! = _GREEN32(cMid~&): b1! = _BLUE32(cMid~&)
    r2! = _RED32(cTip~&): g2! = _GREEN32(cTip~&): b2! = _BLUE32(cTip~&)
    hl! = hairL! * (0.7 + FX_Rnd! * 0.5)
    steps& = INT(hl!) + 1
    jit! = (FX_Rnd! - 0.5) * 0.35
    px0! = rx!: py0! = ry!
    FOR st& = 0 TO steps&
        t! = st& / steps&
        IF t! < 0.45 THEN
            u! = t! / 0.45: cr! = r0! + (r1! - r0!) * u!: cg! = g0! + (g1! - g0!) * u!: cb! = b0! + (b1! - b0!) * u!
        ELSE
            u! = (t! - 0.45) / 0.55: cr! = r1! + (r2! - r1!) * u!: cg! = g1! + (g2! - g1!) * u!: cb! = b1! + (b2! - b1!) * u!
        END IF
        IF t! > 0.6 THEN alpha! = 0.9 * (1 - FX_Smooth!(0.6, 1, t!) * 0.85) ELSE alpha! = 0.9
        AF_Plot px0!, py0!, cr!, cg!, cb!, alpha!
        ' the way it lies: DIRECTION, bent by the flow (CURL), and its own lean
        fx! = (px0! + gx0&) / 4: fy! = (py0! + gx0&) / 4
        ix& = _MAX(0, _MIN(gw& - 2, INT(fx!))): iy& = _MAX(0, _MIN(gh& - 2, INT(fy!)))
        fx! = FX_Clamp!(fx! - ix&, 0, 1): fy! = FX_Clamp!(fy! - iy&, 0, 1)
        f! = (fl(ix&, iy&) * (1 - fx!) + fl(ix& + 1, iy&) * fx!) * (1 - fy!) + (fl(ix&, iy& + 1) * (1 - fx!) + fl(ix& + 1, iy& + 1) * fx!) * fy!
        a! = AF_DIR! + jit! + f! * (0.4 + t!)
        px0! = px0! + COS(a!) * 0.9: py0! = py0! + SIN(a!) * 0.9
    NEXT st&
NEXT k&

FOR i& = 0 TO n& - 1
    PX(i&) = FX_Blend~&(PX(i&), AF_FUR(i&), mode$, amt!)
NEXT i&
FX_Done

'' The coat's four colours: the undercoat, the hair, its tips, the markings.
SUB AF_Coat (u$, m$, t$, k$)
    IF LEN(u$) = 0 THEN EXIT SUB
    AF_UNDER~& = FX_Hex~&(u$): AF_MID~& = FX_Hex~&(m$): AF_TIP~& = FX_Hex~&(t$): AF_MRK~& = FX_Hex~&(k$)
END SUB

'' How much of a marking is at (x, y): 0 none .. 1.
FUNCTION AF_Mark! (x&, y&)
    DIM u!, v!, q!, d!, r!, w!
    u! = x& / AF_MS!: v! = y& / AF_MS!
    SELECT CASE AF_MARKS$
        CASE "STRIPES" ' wavy, broken bands across the way the fur lies
            q! = (x& * COS(AF_DIR!) + y& * SIN(AF_DIR!)) / AF_MS!
            w! = SIN((q! + (FX_Fbm!(u! * 0.5 + AF_SEEDX!, v! * 0.5, 3, 0.5) - 0.5) * 1.3) * 6.2831853)
            r! = FX_Smooth!(0.5, 0.7, w! - (FX_Perlin!(u! * 1.1, v! * 1.1 + AF_SEEDX!) - 0.5) * 0.9)
        CASE "SPOTS"
            d! = FX_Worley!(u! * 1.6 + AF_SEEDX!, v! * 1.6, 0.8)
            r! = FX_Smooth!(0.3, 0.2, d! + (FX_Perlin!(u! * 5, v! * 5) - 0.5) * 0.15)
        CASE "ROSETTES" ' broken rings, a little darker inside
            d! = FX_Worley!(u! * 1.4 + AF_SEEDX!, v! * 1.4, 0.75) + (FX_Perlin!(u! * 6, v! * 6) - 0.5) * 0.12
            r! = FX_Smooth!(0.12, 0.05, ABS(d! - 0.3)) * FX_Smooth!(0.3, 0.45, FX_Perlin!(u! * 4 + 9, v! * 4))
            IF d! < 0.27 THEN r! = _MAX(r!, 0.25)
        CASE "PATCHES"
            r! = FX_Smooth!(0.5, 0.56, FX_Fbm!(u! * 0.6 + AF_SEEDX!, v! * 0.6, 4, 0.5))
        CASE ELSE: r! = 0
    END SELECT
    AF_Mark! = r!
END FUNCTION

'' The colour (r, g, b) over the fur at (x, y) with strength a, spread on the four pixels round it.
SUB AF_Plot (x!, y!, r!, g!, b!, a!)
    DIM x0&, y0&, fx!, fy!
    x0& = INT(x!): y0& = INT(y!): fx! = x! - x0&: fy! = y! - y0&
    AF_Put x0&, y0&, r!, g!, b!, a! * (1 - fx!) * (1 - fy!)
    AF_Put x0& + 1, y0&, r!, g!, b!, a! * fx! * (1 - fy!)
    AF_Put x0&, y0& + 1, r!, g!, b!, a! * (1 - fx!) * fy!
    AF_Put x0& + 1, y0& + 1, r!, g!, b!, a! * fx! * fy!
END SUB

SUB AF_Put (x&, y&, r!, g!, b!, a!)
    DIM i&, d~&, da!, oa!, k!
    IF x& < 0 _ORELSE y& < 0 _ORELSE x& >= W& _ORELSE y& >= H& _ORELSE a! <= 0.004 THEN EXIT SUB
    i& = y& * W& + x&
    d~& = AF_FUR(i&)
    da! = _ALPHA32(d~&) / 255
    oa! = a! + da! * (1 - a!)
    k! = da! * (1 - a!) / oa!
    AF_FUR(i&) = _RGBA32(r! * a! / oa! + _RED32(d~&) * k!, g! * a! / oa! + _GREEN32(d~&) * k!, b! * a! / oa! + _BLUE32(d~&) * k!, oa! * 255)
END SUB

'$INCLUDE:'../FX-KIT.BM'
