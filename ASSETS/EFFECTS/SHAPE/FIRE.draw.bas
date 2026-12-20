'' FIRE - a DRAW effect (EFFECTS > SHAPE > FIRE): flames rise from what is drawn on the
'' layer into the see-through space above it. HEIGHT is how tall they reach, FLAME SIZE how
'' wide the tongues are, TURBULENCE how much they writhe, WIND leans them, WRAP lets them lick
'' the sides too; GLOW adds a halo, BURN SHAPE scorches the shape's top. A picture with
'' nothing see-through burns from its bottom edge, the flames drawn over it.

'$DRAW:EFFECT
'$UX:INPUT HEIGHTP RANGE 4 400 70 1 "HEIGHT"
'$UX:INPUT FSIZE RANGE 2 100 16 1 "FLAME SIZE"
'$UX:INPUT TURB RANGE 0 100 50 1 "TURBULENCE"
'$UX:INPUT WIND RANGE -100 100 0 1 "WIND"
'$UX:INPUT WRAP RANGE 0 100 25 1 "WRAP SIDES"
'$UX:INPUT INTENSITY RANGE 10 200 100 1 "INTENSITY"
'$UX:INPUT GLOW RANGE 0 100 40 1 "GLOW"
'$UX:INPUT BURN RANGE 0 100 25 1 "BURN SHAPE"
'$UX:INPUT COLORS SELECT CLASSIC|WHITE HOT|BLUE GAS|GREEN MAGIC|PURPLE|EMBERS|FG/BG|ONE COLOUR CLASSIC "COLOURS"
'$UX:INPUT C1 COLOR #FF6A00 "FLAME COLOUR (ONE COLOUR)"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "OPACITY"
'$INCLUDE:'../FX-KIT.BI'

DIM hgt!, fsz!, turb!, wind!, wrap!, inten!, glow!, burn!, amt!, cols$, ramp$, c1~&
DIM x&, y&, i&, n&, dd!, d!, xw!, nz!, tongue!, flen!, heat!, k&, c~&, ga!, behind%
DIM sideK!, x0&, fx!, dTop!, dw!, da!, db!, d0!, xt&
hgt! = _MAX(2, FX_Num!("HEIGHTP", 70))
fsz! = _MAX(1, FX_Num!("FSIZE", 16))
turb! = FX_Num!("TURB", 50) / 100
wind! = FX_Num!("WIND", 0) / 100
wrap! = FX_Num!("WRAP", 25) / 100
inten! = FX_Num!("INTENSITY", 100) / 100
glow! = FX_Num!("GLOW", 40) / 100
burn! = FX_Num!("BURN", 25) / 100
amt! = FX_Num!("AMOUNT", 100) / 100
FX_SetSeed FX_Num!("SEED", 1)
c1~& = FX_Color~&("C1", "#FF6A00")
cols$ = UCASE$(FX_In$("COLORS", "CLASSIC"))
SELECT CASE cols$
    CASE "WHITE HOT": ramp$ = "#30000000 #A0200070 #FF7010D0 #FFC040 #FFF0B0 #FFFFFF #FFFFFF"
    CASE "BLUE GAS": ramp$ = "#00004000 #0010A060 #1050FFC0 #40A0FF #A0E0FF #FFFFFF"
    CASE "GREEN MAGIC": ramp$ = "#00200000 #00602060 #10C040C0 #60FF60 #C0FFB0 #FFFFF0"
    CASE "PURPLE": ramp$ = "#20004000 #50108070 #A020E0C0 #E060FF #FFB0FF #FFF0FF"
    CASE "EMBERS": ramp$ = "#10000000 #40000060 #800800B0 #C02800E0 #FF6000 #FFA040"
    CASE "FG/BG": ramp$ = FI_Hex$(FX_BG~&, 0) + " " + FI_Hex$(FX_BG~&, 140) + " " + FI_Hex$(FX_FG~&, 230) + " " + FI_Hex$(FX_Mix~&(FX_FG~&, &HFFFFFFFF, 0.5), 255) + " #FFFFFF"
    CASE "ONE COLOUR": ramp$ = FI_Hex$(FX_Shade~&(c1~&, 0.2), 0) + " " + FI_Hex$(FX_Shade~&(c1~&, 0.55), 130) + " " + FI_Hex$(c1~&, 220) + " " + FI_Hex$(FX_Light~&(c1~&, 0.55), 255) + " #FFFFFF"
    CASE ELSE: ramp$ = "#20000000 #60000060 #B01000C0 #F04000 #FF8C10 #FFD040 #FFFAC0"
END SELECT
' the colour ramp as a table: no string work per pixel
DIM lut(0 TO 255) AS _UNSIGNED LONG
FOR k& = 0 TO 255: lut(k&) = FX_Ramp~&(k& / 255, ramp$): NEXT k&

n& = W& * H&
FX_Distances
behind% = FX_HASCLEAR%
' how far down to the shape, per pixel (a picture with nothing clear: its bottom edge burns)
DIM down(0 TO n& - 1) AS SINGLE
FOR x& = 0 TO W& - 1
    IF behind% THEN dd! = 1E+6 ELSE dd! = 0
    FOR y& = H& - 1 TO 0 STEP -1
        i& = y& * W& + x&
        IF behind% _ANDALSO _ALPHA32(FX_ORIG(i&)) >= 128 THEN dd! = 0 ELSE dd! = dd! + 1
        down(i&) = dd!
    NEXT y&
NEXT x&
' how far up to the clear (for BURN SHAPE)
DIM up(0 TO n& - 1) AS SINGLE
FOR x& = 0 TO W& - 1
    dd! = 0
    FOR y& = 0 TO H& - 1
        i& = y& * W& + x&
        IF _ALPHA32(FX_ORIG(i&)) >= 128 THEN dd! = dd! + 1 ELSE dd! = 0
        up(i&) = dd!
    NEXT y&
NEXT x&
IF wrap! > 0 _ANDALSO behind% THEN sideK! = 1 + (1 - wrap!) * 6

' the flames' heat, 0..1
DIM heatMap(0 TO n& - 1) AS SINGLE
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        IF behind% _ANDALSO FX_DIN(i&) > 0 THEN _CONTINUE
        d! = down(i&)
        IF sideK! > 0 THEN
            dw! = FI_Wrap!(i&, y&, sideK!, hgt!)
            IF dw! < d! THEN d! = dw!
        END IF
        IF d! > hgt! * 1.6 + 2 THEN _CONTINUE
        ' writhing: the flame here comes from further along, more so the higher it is
        nz! = FX_Fbm!(x& / (fsz! * 2.2), y& / (fsz! * 1.6) + 50, 2, 0.5) - 0.5
        d0! = d!
        xw! = x& + nz! * turb! * fsz! * (0.6 + 2.4 * d! / hgt!) - wind! * d! * 0.9
        ' how far down to the shape from there (between columns)
        IF xw! < 0 THEN xw! = 0
        IF xw! > W& - 1 THEN xw! = W& - 1
        x0& = INT(xw!): fx! = xw! - x0&
        ' (landing inside the shape: no flame from there - the wind blew it off)
        da! = down(y& * W& + x0&): IF da! <= 0 THEN da! = 1E+6
        IF x0& >= W& - 1 THEN db! = da! ELSE db! = down(y& * W& + x0& + 1): IF db! <= 0 THEN db! = 1E+6
        d! = da! * (1 - fx!) + db! * fx!
        IF sideK! > 0 THEN ' (the side flames writhe but do not lean)
            xt& = _MAX(0, _MIN(W& - 1, CLNG(xw! + wind! * d0! * 0.9)))
            dw! = FI_Wrap!(y& * W& + xt&, y&, sideK!, hgt!)
            IF dw! < d! THEN d! = dw!
        END IF
        ' tongues: each has its own reach (noise stretched upward)
        tongue! = FX_Fbm!(xw! / fsz!, y& / (fsz! * 3) + d! / (fsz! * 6), 3, 0.55)
        tongue! = FX_Clamp!((tongue! - 0.28) / 0.44, 0, 1)
        flen! = hgt! * (0.18 + 0.82 * tongue! * SQR(tongue!))
        heat! = 1 - d! / flen!
        IF heat! <= 0 THEN _CONTINUE
        ' broken up, flickering
        heat! = heat! * (0.75 + 0.5 * FX_Perlin!(xw! / (fsz! * 0.6), y& / (fsz! * 0.9) + 7.3))
        heatMap(i&) = FX_Clamp!(heat! * heat! * (3 - 2 * heat!) * inten! * 1.15, 0, 1)
    NEXT x&
NEXT y&

' a soft glow around the flames
REDIM glowMap(0 TO 0) AS SINGLE
IF glow! > 0 THEN
    REDIM glowMap(0 TO n& - 1) AS SINGLE
    FOR i& = 0 TO n& - 1: glowMap(i&) = heatMap(i&): NEXT i&
    FX_BlurMap glowMap(), _MAX(2, CLNG(fsz! * 0.8))
END IF

DIM bandH!, bc~&, bt!
bandH! = hgt! * 0.35
FOR i& = 0 TO n& - 1
    x& = i& MOD W&: y& = i& \ W&
    c~& = 0
    IF glow! > 0 THEN
        ga! = FX_Clamp!(glowMap(i&) * 1.6, 0, 1) * glow!
        IF ga! > 0.004 THEN c~& = FX_Fade~&(lut(110) OR &HFF000000, ga! * 0.85)
    END IF
    IF heatMap(i&) > 0 THEN c~& = FX_Over~&(c~&, lut(CLNG(heatMap(i&) * 255)))
    ' the shape's top scorched: darker, with the fire's colours glowing in it
    IF burn! > 0 _ANDALSO FX_DIN(i&) > 0 _ANDALSO behind% THEN
        dTop! = up(i&)
        IF dTop! < bandH! THEN
            bt! = (1 - dTop! / bandH!) * burn!
            bt! = bt! * (0.55 + 0.9 * FX_Fbm!(x& / (fsz! * 0.7), y& / (fsz! * 0.5), 3, 0.6))
            bc~& = FX_Mix~&(FX_Shade~&(PX(i&), 0.35), lut(CLNG(FX_Clamp!(bt!, 0, 1) * 200 + 55)) OR &HFF000000, FX_Clamp!(bt! * 1.2 - 0.25, 0, 1))
            PX(i&) = FX_Mix~&(PX(i&), _RGBA32(_RED32(bc~&), _GREEN32(bc~&), _BLUE32(bc~&), _ALPHA32(PX(i&))), FX_Clamp!(bt! * 1.4, 0, 1) * amt!)
        END IF
    END IF
    IF c~& THEN
        c~& = FX_Fade~&(c~&, amt!)
        IF behind% THEN PX(i&) = FX_Over~&(c~&, PX(i&)) ELSE PX(i&) = FX_Over~&(PX(i&), c~&)
    END IF
NEXT i&
FX_Done

'' The distance to the shape for WRAP SIDES at pixel i (row y): beside and above the shape
'' it counts (times k: shorter flames), below an overhang it does not (far away: far).
FUNCTION FI_Wrap! (i&, y&, k!, far!)
    DIM g!, a!, b!
    IF FX_DOUT(i&) <= 0 THEN FI_Wrap! = 1E+6: EXIT FUNCTION
    IF y& > 0 THEN a! = FX_DOUT(i& - W&) ELSE a! = FX_DOUT(i&)
    IF y& < H& - 1 THEN b! = FX_DOUT(i& + W&) ELSE b! = FX_DOUT(i&)
    g! = (b! - a!) * 0.5 ' +1 below the shape, 0 beside it, -1 above
    FI_Wrap! = FX_DOUT(i&) * k! + far! * 1.3 * FX_Smooth!(-0.1, 0.5, g!)
END FUNCTION

'' A colour as "#RRGGBBAA" with alpha a (for a ramp).
FUNCTION FI_Hex$ (c~&, a&)
    FI_Hex$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2) + RIGHT$("0" + HEX$(a&), 2)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
