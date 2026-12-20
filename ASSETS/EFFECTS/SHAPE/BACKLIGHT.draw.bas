'' BACKLIGHT - a DRAW effect (EFFECTS > SHAPE > BACKLIGHT): a light behind what is drawn,
'' streaming out past its edges in rays. RAY LENGTH is how far they reach, RAYS how many
'' streaks they break into (0: a smooth glow) and RAY CONTRAST how strongly; LIGHT X / Y move
'' the light from the shape's middle. RIM LIGHT brightens the shape's edges, SILHOUETTE darkens
'' the shape. A picture with nothing see-through: its bright parts shine, over it.

'$DRAW:EFFECT
'$UX:INPUT LENGTH RANGE 2 400 110 1 "RAY LENGTH"
'$UX:INPUT RAYS RANGE 0 160 28 1 "RAYS"
'$UX:INPUT STREAKS RANGE 0 100 65 1 "RAY CONTRAST"
'$UX:INPUT HALO RANGE 0 100 40 1 "HALO"
'$UX:INPUT BRIGHT RANGE 0 200 100 1 "BRIGHTNESS"
'$UX:INPUT LX RANGE -100 100 0 1 "LIGHT X"
'$UX:INPUT LY RANGE -100 100 0 1 "LIGHT Y"
'$UX:INPUT RIM RANGE 0 100 35 1 "RIM LIGHT"
'$UX:INPUT DARK RANGE 0 100 0 1 "SILHOUETTE"
'$UX:INPUT COLORS SELECT SUNLIGHT|WHITE|GOLD|ICE|NEON PINK|EMERALD|FG|CUSTOM SUNLIGHT "COLOURS"
'$UX:INPUT C1 COLOR #FFC040 "LIGHT (CUSTOM)"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "OPACITY"
'$INCLUDE:'../FX-KIT.BI'

DIM rlen!, rays!, streaks!, halo!, bright!, rim!, dark!, amt!, cols$, ramp$, c1~&
DIM x&, y&, i&, n&, k&, ns&, lx!, ly!, sw!, cx!, cy!, dx!, dy!, r!, ux!, uy!, stp!, t!, w!, acc!, wsum!
DIM qx&, qy&, e!, inten!, ang!, st!, c~&, behind%, hr!, jit!, nx!, ny!, f!, rw!
rlen! = _MAX(1, FX_Num!("LENGTH", 110))
rays! = FX_Num!("RAYS", 28)
streaks! = FX_Num!("STREAKS", 65) / 100
halo! = FX_Num!("HALO", 40) / 100
bright! = FX_Num!("BRIGHT", 100) / 100
rim! = FX_Num!("RIM", 35) / 100
dark! = FX_Num!("DARK", 0) / 100
amt! = FX_Num!("AMOUNT", 100) / 100
FX_SetSeed FX_Num!("SEED", 1)
c1~& = FX_Color~&("C1", "#FFC040")
cols$ = UCASE$(FX_In$("COLORS", "SUNLIGHT"))
SELECT CASE cols$
    CASE "WHITE": ramp$ = "#C8D0E0 #F0F4FF #FFFFFF"
    CASE "GOLD": ramp$ = "#C06000 #FFB020 #FFF0A0"
    CASE "ICE": ramp$ = "#2050C0 #60B0FF #E8F8FF"
    CASE "NEON PINK": ramp$ = "#8000C0 #FF40C0 #FFE0FF"
    CASE "EMERALD": ramp$ = "#006040 #20E080 #E0FFE8"
    CASE "FG": ramp$ = BL_Hex$(FX_Shade~&(FX_FG~&, 0.7)) + " " + BL_Hex$(FX_FG~&) + " " + BL_Hex$(FX_Light~&(FX_FG~&, 0.75))
    CASE "CUSTOM": ramp$ = BL_Hex$(FX_Shade~&(c1~&, 0.7)) + " " + BL_Hex$(c1~&) + " " + BL_Hex$(FX_Light~&(c1~&, 0.75))
    CASE ELSE: ramp$ = "#FF7020 #FFC050 #FFFBE0"
END SELECT
DIM lut(0 TO 255) AS _UNSIGNED LONG
FOR k& = 0 TO 255: lut(k&) = FX_Ramp~&(k& / 255, ramp$) OR &HFF000000: NEXT k&

n& = W& * H&
FX_Distances
behind% = FX_HASCLEAR%
' what gives off the light: the shape and a halo around it (nothing clear: the bright parts)
DIM em(0 TO n& - 1) AS SINGLE
hr! = 2 + halo! * rlen! * 0.25
' (nothing clear: how light the lightest parts are - the top 25 % shine)
DIM hist(0 TO 255) AS LONG, lo!, hi!
IF behind% = 0 THEN
    FOR i& = 0 TO n& - 1: k& = CLNG(FX_Lum!(FX_ORIG(i&)) * 255): hist(k&) = hist(k&) + 1: NEXT i&
    acc! = 0: lo! = -1
    FOR k& = 0 TO 255
        acc! = acc! + hist(k&)
        IF lo! < 0 _ANDALSO acc! >= n& * 0.75 THEN lo! = k& / 255
        IF acc! >= n& * 0.995 THEN hi! = k& / 255: EXIT FOR
    NEXT k&
    IF hi! <= lo! + 0.02 THEN hi! = lo! + 0.02
END IF
FOR i& = 0 TO n& - 1
    IF behind% THEN
        IF FX_DIN(i&) > 0 THEN
            em(i&) = 1
        ELSEIF halo! > 0 THEN
            e! = 1 - FX_DOUT(i&) / hr!
            IF e! > 0 THEN em(i&) = e! * e! * 0.85
        END IF
    ELSE
        em(i&) = FX_Smooth!(lo!, hi!, FX_Lum!(FX_ORIG(i&)))
    END IF
    IF em(i&) > 0 THEN sw! = sw! + em(i&): cx! = cx! + (i& MOD W&) * em(i&): cy! = cy! + (i& \ W&) * em(i&)
NEXT i&
IF sw! > 0 THEN cx! = cx! / sw!: cy! = cy! / sw! ELSE cx! = W& / 2: cy! = H& / 2
IF behind% = 0 THEN cx! = W& / 2: cy! = H& / 2
lx! = cx! + FX_Num!("LX", 0) / 100 * W&
ly! = cy! - FX_Num!("LY", 0) / 100 * H&

' the rays: a table of streak strengths around the light (seamless round the circle)
DIM streak(0 TO 4095) AS SINGLE
FOR k& = 0 TO 4095
    ang! = k& / 4096 * 6.2831853
    IF rays! > 0 THEN
        st! = FX_Fbm!(COS(ang!) * rays! / 6.2831853 + 40, SIN(ang!) * rays! / 6.2831853 + 40, 3, 0.45)
        st! = FX_Smooth!(0.3, 0.75, st!)
        streak(k&) = 1 - streaks! * (1 - st! * st!)
    ELSE
        streak(k&) = 1
    END IF
NEXT k&

ns& = _MAX(10, _MIN(56, CLNG(rlen! / 3)))
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        IF behind% _ANDALSO FX_DIN(i&) > 0 _ANDALSO rim! <= 0 _ANDALSO dark! <= 0 THEN _CONTINUE
        dx! = lx! - x&: dy! = ly! - y&: r! = SQR(dx! * dx! + dy! * dy!)
        IF r! < 0.5 THEN r! = 0.5
        ux! = dx! / r!: uy! = dy! / r!
        ' gather the light along the way back to the light, the nearest counting most
        stp! = _MIN(rlen!, r!) / ns&
        jit! = FX_Hash!(x&, y&, 5)
        acc! = 0: wsum! = 0
        FOR k& = 0 TO ns& - 1
            t! = (k& + jit!) * stp!
            w! = 1 - t! / rlen!
            wsum! = wsum! + w!
            qx& = CLNG(x& + ux! * t!): qy& = CLNG(y& + uy! * t!)
            IF qx& >= 0 _ANDALSO qy& >= 0 _ANDALSO qx& < W& _ANDALSO qy& < H& THEN acc! = acc! + em(qy& * W& + qx&) * w!
        NEXT k&
        IF wsum! <= 0 THEN _CONTINUE
        inten! = acc! / wsum!
        ang! = _ATAN2(-dy!, -dx!): IF ang! < 0 THEN ang! = ang! + 6.2831853
        ' (the streaks fade in away from the light, so they do not pinch to a point there)
        st! = 1 - (1 - streak(CLNG(ang! / 6.2831853 * 4095))) * _MIN(1, r! / (rlen! * 0.35 + 1))
        inten! = inten! * st!
        inten! = 1 - EXP(-inten! * 3.2 * bright!)
        IF behind% _ANDALSO FX_DIN(i&) > 0 THEN
            ' inside the shape: silhouette, then the rim the light wraps round
            IF dark! > 0 THEN PX(i&) = FX_Mix~&(PX(i&), _RGBA32(_RED32(PX(i&)) * 0.12, _GREEN32(PX(i&)) * 0.12, _BLUE32(PX(i&)) * 0.14, _ALPHA32(PX(i&))), dark! * amt!)
            rw! = 2 + rlen! * 0.03
            IF rim! > 0 _ANDALSO FX_DIN(i&) < rw! THEN
                FX_Normal x&, y&, nx!, ny!
                f! = (1 - FX_DIN(i&) / rw!): f! = f! * f! * (0.35 + 0.65 * _MAX(0, -(nx! * ux! + ny! * uy!))) * rim! * 1.3
                c~& = lut(200)
                PX(i&) = FX_Mix~&(PX(i&), _RGBA32(_RED32(c~&), _GREEN32(c~&), _BLUE32(c~&), _ALPHA32(PX(i&))), FX_Clamp!(f!, 0, 1) * amt!)
            END IF
            _CONTINUE
        END IF
        IF inten! <= 0.003 THEN _CONTINUE
        c~& = lut(CLNG(FX_Clamp!(inten! * 1.15, 0, 1) * 255))
        IF behind% THEN
            PX(i&) = FX_Over~&(FX_Fade~&(c~&, inten! * amt!), PX(i&))
        ELSE
            PX(i&) = FX_Blend~&(PX(i&), FX_Fade~&(c~&, inten!), "SCREEN", amt!)
        END IF
    NEXT x&
NEXT y&
FX_Done

'' A colour as "#RRGGBB" (for a ramp).
FUNCTION BL_Hex$ (c~&)
    BL_Hex$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
