'' SNOW - a DRAW effect (EFFECTS > SHAPE > SNOW): snow piled on the top edges of what is
'' drawn - rounded, lumpy drifts that sit on flat tops and slide off steep sides, shaded
'' and sparkling, with falling flakes if you like. DEPTH is how deep it lies, GRIP how steep
'' a side still holds it, SINKS IN how much of the drift covers the shape rather than piling
'' above it. A picture with nothing see-through gets snow along its top edge.

'$DRAW:EFFECT
'$UX:INPUT DEPTH RANGE 2 120 22 1 "DEPTH"
'$UX:INPUT LUMPS RANGE 0 100 50 1 "LUMPINESS"
'$UX:INPUT GRIP RANGE 0 100 50 1 "GRIP ON SLOPES"
'$UX:INPUT SINK RANGE 0 100 35 1 "SINKS IN"
'$UX:INPUT SHADE RANGE 0 100 60 1 "SHADING"
'$UX:INPUT SPARKLE RANGE 0 100 30 1 "SPARKLE"
'$UX:INPUT FLAKES RANGE 0 100 0 1 "FALLING FLAKES"
'$UX:INPUT FSIZE RANGE 1 12 3 1 "FLAKE SIZE"
'$UX:INPUT COLORS SELECT SNOW|ICE|SLUSH|SUGAR|FG/BG|CUSTOM SNOW "COLOURS"
'$UX:INPUT SNOWC COLOR #FFFFFF "SNOW (CUSTOM)"
'$UX:INPUT SHADOWC COLOR #8FA8D8 "SHADOW (CUSTOM)"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "OPACITY"
'$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS"
'$INCLUDE:'../FX-KIT.BI'

DIM dep!, lumps!, grip!, sink!, shade!, sparkle!, flakes!, fsz!, amt!, cols$, snowC~&, shadC~&
DIM x&, y&, i&, n&, k&, ys&, t!, up!, gx!, gy!, gl!, hold!, lo!, hi!, top!, bot!, rr&
DIM sx!, sy!, lit!, c~&, a!, s!, nf&, fr!, seeThru%
dep! = _MAX(1, FX_Num!("DEPTH", 22))
lumps! = FX_Num!("LUMPS", 50) / 100
grip! = FX_Num!("GRIP", 50) / 100
sink! = FX_Num!("SINK", 35) / 100
shade! = FX_Num!("SHADE", 60) / 100
sparkle! = FX_Num!("SPARKLE", 30) / 100
flakes! = FX_Num!("FLAKES", 0) / 100
fsz! = _MAX(1, FX_Num!("FSIZE", 3))
amt! = FX_Num!("AMOUNT", 100) / 100
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "SNOW"))
SELECT CASE cols$
    CASE "ICE": snowC~& = _RGB32(226, 244, 255): shadC~& = _RGB32(70, 130, 200)
    CASE "SLUSH": snowC~& = _RGB32(222, 220, 212): shadC~& = _RGB32(120, 112, 100)
    CASE "SUGAR": snowC~& = _RGB32(255, 250, 240): shadC~& = _RGB32(214, 170, 150)
    CASE "FG/BG": snowC~& = FX_FG~&: shadC~& = FX_Mix~&(FX_FG~&, FX_BG~&, 0.6)
    CASE "CUSTOM": snowC~& = FX_Color~&("SNOWC", "#FFFFFF"): shadC~& = FX_Color~&("SHADOWC", "#8FA8D8")
    CASE ELSE: snowC~& = _RGB32(255, 255, 255): shadC~& = _RGB32(143, 168, 216)
END SELECT
snowC~& = snowC~& OR &HFF000000: shadC~& = shadC~& OR &HFF000000

n& = W& * H&
FX_Distances
seeThru% = FX_HASCLEAR%
IF seeThru% = 0 THEN sink! = 1 ' nothing see-through: the drift lies inside the top edge
lo! = 0.92 - grip! * 0.85: hi! = _MIN(1, lo! + 0.25)

' the drifts: for every top surface, a column of snow, thick where it is flat
DIM m(0 TO n& - 1) AS SINGLE
rr& = _MAX(1, CLNG(dep! / 8))
FOR x& = 0 TO W& - 1
    FOR ys& = 0 TO H& - 1
        i& = ys& * W& + x&
        IF FX_DIN(i&) <= 0 THEN _CONTINUE
        IF ys& > 0 THEN
            IF FX_DIN(i& - W&) > 0 THEN _CONTINUE
        ELSE
            IF seeThru% THEN _CONTINUE ' the shape runs off the top: no room for snow
        END IF
        ' how much this surface faces up (1 flat, 0 a wall)
        IF seeThru% THEN
            gx! = FX_SDist!(x& + rr&, ys&) - FX_SDist!(x& - rr&, ys&)
            gy! = FX_SDist!(x&, ys& + rr&) - FX_SDist!(x&, ys& - rr&)
            gl! = SQR(gx! * gx! + gy! * gy!)
            IF gl! > 0 THEN up! = gy! / gl! ELSE up! = 1
        ELSE
            up! = 1
        END IF
        hold! = FX_Smooth!(lo!, hi!, up!)
        IF hold! <= 0 THEN _CONTINUE
        ' lumpy: the depth wanders along the surface
        t! = dep! * hold! * FX_Clamp!(1 + lumps! * (FX_Fbm!(x& / (dep! * 1.3), ys& / (dep! * 1.3), 3, 0.5) - 0.5) * 2.2, 0.15, 2)
        top! = ys& - t! * (1 - sink!)
        bot! = ys& + t! * sink! * (0.55 + 0.9 * FX_Noise!(x& / (dep! * 0.5), ys& / dep! + 3.7))
        FOR y& = _MAX(0, INT(top!)) TO _MIN(H& - 1, INT(bot!))
            k& = y& * W& + x&
            IF y& < ys& THEN
                IF FX_DIN(k&) > 0 THEN _CONTINUE ' (another shape above)
                m(k&) = 1
            ELSE
                IF FX_DIN(k&) <= 0 THEN EXIT FOR ' (a hole in the shape)
                m(k&) = 1
            END IF
            IF y& = INT(top!) THEN m(k&) = 1 - (top! - INT(top!))
        NEXT y&
    NEXT ys&
NEXT x&

' rounded, puffy edges: blur and threshold
FX_BlurMap m(), _MAX(1, CLNG(dep! * 0.18))
DIM cov(0 TO n& - 1) AS SINGLE, hgt(0 TO n& - 1) AS SINGLE
FOR i& = 0 TO n& - 1
    cov(i&) = FX_Cov!(FX_Smooth!(0.32, 0.55, m(i&)))
    hgt(i&) = cov(i&)
NEXT i&
' a soft height of the snow, for its light (puffy: lit from the top left)
FX_BlurMap hgt(), _MAX(1, CLNG(dep! * 0.22))

FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        ' the drift's shadow on the shape just under it
        IF shade! > 0 _ANDALSO cov(i&) < 1 _ANDALSO FX_DIN(i&) > 0 _ANDALSO y& > 2 THEN
            s! = hgt((y& - 3) * W& + x&) * (1 - cov(i&)) * shade! * 0.45
            IF s! > 0.003 THEN PX(i&) = FX_Mix~&(PX(i&), _RGBA32(_RED32(shadC~&) * 0.45, _GREEN32(shadC~&) * 0.45, _BLUE32(shadC~&) * 0.55, _ALPHA32(PX(i&))), s! * amt!)
        END IF
        a! = cov(i&)
        IF a! <= 0.002 THEN _CONTINUE
        sx! = SN_H!(hgt(), x& + 1, y&) - SN_H!(hgt(), x& - 1, y&)
        sy! = SN_H!(hgt(), x&, y& + 1) - SN_H!(hgt(), x&, y& - 1)
        ' light from the top left, a little blue in the hollows and underneath
        lit! = FX_Clamp!(0.5 + (sx! * 0.7 + sy! * 1.2) * dep! * 0.35, 0, 1)
        s! = FX_Clamp!((1 - lit!) * 1.6 - 0.25, 0, 1) * shade!
        c~& = FX_Mix~&(snowC~&, shadC~&, s!)
        IF sparkle! > 0 _ANDALSO lit! > 0.4 THEN
            fr! = FX_Hash!(x&, y&, 77)
            IF fr! > 1 - sparkle! * 0.035 THEN c~& = FX_Mix~&(c~&, &HFFFFFFFF, 0.8)
        END IF
        PX(i&) = FX_Over~&(PX(i&), FX_Fade~&(c~&, a! * amt!))
    NEXT x&
NEXT y&

' falling flakes, over everything
IF flakes! > 0 THEN
    nf& = CLNG(flakes! * W& * H& / 260)
    FOR k& = 1 TO nf&
        sx! = FX_Rnd! * W&: sy! = FX_Rnd! * H&
        fr! = FX_Rnd!
        t! = 0.35 + fsz! * fr! * fr! * 0.6
        FX_Dot sx!, sy!, t!, snowC~&, (0.45 + 0.55 * FX_Rnd!) * amt!
    NEXT k&
END IF
FX_Done

'' m at (x, y), the edge pixel outside the picture.
FUNCTION SN_H! (m() AS SINGLE, x&, y&)
    DIM xx&, yy&
    xx& = _MAX(0, _MIN(W& - 1, x&)): yy& = _MAX(0, _MIN(H& - 1, y&))
    SN_H! = m(yy& * W& + xx&)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
