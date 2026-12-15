'' TEXTURE-NOISE - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > TEXTURE > TEXTURE
'' NOISE): grain and surface noise over the picture. KIND picks the noise (pixel grain,
'' film, soft, paper fibres, canvas, stucco, speckle, brushed); SIZE its grain, STRENGTH
'' how strong, COLOUR how much it varies in hue, RELIEF lights it as a bumpy surface.
'' MODE GRAIN adds it to the picture's colours (so it shows on white and black too).

'$DRAW:EFFECT
'$UX:INPUT KIND SELECT GRAIN|FILM|SOFT|PAPER|CANVAS|STUCCO|SPECKLE|BRUSHED GRAIN "KIND"
'$UX:INPUT SIZE RANGE 1 60 1 1 "SIZE"
'$UX:INPUT STRENGTH RANGE 0 100 25 1 "STRENGTH"
'$UX:INPUT CHROMA RANGE 0 100 0 1 "COLOUR"
'$UX:INPUT RELIEF RANGE 0 100 0 1 "RELIEF"
'$UX:INPUT ANGLE RANGE 0 359 0 1 "ANGLE (PAPER, CANVAS, BRUSHED)"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT COLORS SELECT GRAY|FG/BG|TWO COLOURS GRAY "COLOURS"
'$UX:INPUT C1 COLOR #FFFFFF "LIGHT (TWO COLOURS)"
'$UX:INPUT C2 COLOR #000000 "DARK (TWO COLOURS)"
'$UX:INPUT MODE SELECT GRAIN|OVERLAY|SOFT LIGHT|MULTIPLY|SCREEN|REPLACE|OVER|INSIDE GRAIN "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM SHARED TN_KIND%, TN_S!, TN_CA!, TN_SA!, TN_OX!, TN_OY!
DIM kind$, strength!, chroma!, relief!, cols$, mode$, amt!, n&, x&, y&, i&, k&
DIM v!, vr!, vg!, vb!, gx!, gy!, dif!, d~&, c~&, lo~&, hi~&, rr!, gg!, bb!

kind$ = UCASE$(FX_In$("KIND", "GRAIN"))
TN_KIND% = INSTR("GRAIN  FILM   SOFT   PAPER  CANVAS STUCCO SPECKLEBRUSHED", LEFT$(kind$ + "       ", 7)) \ 7 + 1
TN_S! = _MAX(1, FX_Num!("SIZE", 1))
strength! = FX_Num!("STRENGTH", 25) / 100
chroma! = FX_Num!("CHROMA", 0) / 100
relief! = FX_Num!("RELIEF", 0) / 100
TN_CA! = COS(FX_Num!("ANGLE", 0) * 3.14159265 / 180): TN_SA! = SIN(FX_Num!("ANGLE", 0) * 3.14159265 / 180)
FX_SetSeed FX_Num!("SEED", 1)
TN_OX! = FX_Rnd! * 300: TN_OY! = FX_Rnd! * 300
cols$ = UCASE$(FX_In$("COLORS", "GRAY"))
mode$ = UCASE$(FX_In$("MODE", "GRAIN"))
amt! = FX_Num!("AMOUNT", 100) / 100
SELECT CASE cols$
    CASE "FG/BG": lo~& = FX_BG~&: hi~& = FX_FG~&
    CASE "TWO COLOURS": lo~& = FX_Color~&("C2", "#000000"): hi~& = FX_Color~&("C1", "#FFFFFF")
    CASE ELSE: lo~& = _RGB32(0, 0, 0): hi~& = _RGB32(255, 255, 255)
END SELECT
DIM SHARED TN_LUT(0 TO 255) AS _UNSIGNED LONG
FOR k& = 0 TO 255: TN_LUT(k&) = FX_Mix~&(lo~&, hi~&, k& / 255): NEXT k&

' the noise, 0..1 (0.5 = no change), and two more for its colour
n& = W& * H&
DIM hm(0 TO n& - 1) AS SINGLE
REDIM hg(0) AS SINGLE, hb(0) AS SINGLE
IF chroma! > 0 THEN REDIM hg(0 TO n& - 1) AS SINGLE, hb(0 TO n& - 1) AS SINGLE
FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        hm(i&) = TN_Gen!(x&, y&, 0)
        IF chroma! > 0 THEN hg(i&) = TN_Hue!(x&, y&, 1): hb(i&) = TN_Hue!(x&, y&, 2)
    NEXT x&
NEXT y&

FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        v! = hm(i&)
        IF relief! > 0 THEN ' lit from the top left, as a surface
            gx! = hm(y& * W& + _MIN(W& - 1, x& + 1)) - hm(y& * W& + _MAX(0, x& - 1))
            gy! = hm(_MIN(H& - 1, y& + 1) * W& + x&) - hm(_MAX(0, y& - 1) * W& + x&)
            dif! = 0.5 - (gx! + gy!) * (1.5 + 3 / TN_S!)
            v! = v! + (dif! - v!) * relief!
        END IF
        v! = 0.5 + (v! - 0.5) * strength! * 1.5
        IF chroma! > 0 THEN ' the colour: each channel pushed its own way
            vr! = v! + (hg(i&) - 0.5) * chroma! * strength!
            vg! = v! + (hb(i&) - 0.5) * chroma! * strength!
            vb! = v! - (hg(i&) + hb(i&) - 1) * chroma! * strength!
        ELSE
            vr! = v!: vg! = v!: vb! = v!
        END IF
        d~& = PX(i&)
        IF mode$ = "GRAIN" THEN
            ' the noise added to the colours (what is see-through stays so)
            rr! = _RED32(d~&) + (vr! - 0.5) * 255 * amt!
            gg! = _GREEN32(d~&) + (vg! - 0.5) * 255 * amt!
            bb! = _BLUE32(d~&) + (vb! - 0.5) * 255 * amt!
            PX(i&) = _RGBA32(FX_C255&(rr!), FX_C255&(gg!), FX_C255&(bb!), _ALPHA32(d~&))
        ELSE
            IF chroma! > 0 THEN
                c~& = _RGB32(_RED32(TN_LUT(FX_C255&(vr! * 255))), _GREEN32(TN_LUT(FX_C255&(vg! * 255))), _BLUE32(TN_LUT(FX_C255&(vb! * 255))))
            ELSE
                c~& = TN_LUT(FX_C255&(v! * 255))
            END IF
            PX(i&) = FX_Blend~&(d~&, c~&, mode$, amt!)
        END IF
    NEXT x&
NEXT y&
FX_Done

'' The noise of KIND at (x, y), 0..1 about 0.5; ch 0/1/2 = another field for each colour.
FUNCTION TN_Gen! (x&, y&, ch%)
    DIM u!, v!, s!, r!, a!, b!, fx!, fy!, p!, q!, iu&, iv&
    s! = TN_S!
    fx! = x& + ch% * 1013 + TN_OX!: fy! = y& + ch% * 517 + TN_OY!
    u! = fx! * TN_CA! + fy! * TN_SA!: v! = -fx! * TN_SA! + fy! * TN_CA!
    SELECT CASE TN_KIND%
        CASE 1 ' GRAIN: one value per SIZE x SIZE block, peaked about the middle
            iu& = INT(fx! / s!): iv& = INT(fy! / s!)
            r! = (FX_Hash!(iu&, iv&, 11) + FX_Hash!(iu&, iv&, 12)) / 2
        CASE 2 ' FILM: clumped grain
            iu& = INT(fx!): iv& = INT(fy!)
            a! = FX_Noise!(fx! / (s! * 1.5), fy! / (s! * 1.5))
            r! = 0.5 + ((FX_Hash!(iu&, iv&, 13) - 0.5) * 0.7 + (a! - 0.5)) * (0.6 + a! * 0.8)
        CASE 3 ' SOFT: smooth fractal noise
            r! = FX_Fbm!(fx! / (s! * 4), fy! / (s! * 4), 4, 0.5)
        CASE 4 ' PAPER: a cloudy mottle, fine tooth, and a few fibres
            a! = FX_Noise!(u! / (s! * 7), v! / (s! * 0.9))
            b! = FX_Noise!((u! + v!) * 0.7071 / (s! * 7) + 40, (v! - u!) * 0.7071 / (s! * 0.9))
            p! = FX_Smooth!(0.8, 0.92, _MAX(a!, b!))
            r! = 0.5 + (FX_Fbm!(fx! / (s! * 12), fy! / (s! * 12), 3, 0.55) - 0.5) * 0.7
            r! = r! + (FX_Noise!(fx! / s!, fy! / s!) - 0.5) * 0.35 + p! * 0.18
        CASE 5 ' CANVAS: threads over and under
            p! = s! * 2 + 1
            iu& = INT(u! / p!): iv& = INT(v! / p!)
            a! = ABS(SIN(u! / p! * 3.14159265)): b! = ABS(SIN(v! / p! * 3.14159265))
            IF ((iu& + iv&) AND 1) THEN q! = a! * 0.8 + b! * 0.2 ELSE q! = b! * 0.8 + a! * 0.2
            r! = 0.2 + q! * 0.6 + (FX_Hash!(INT(u!), INT(v!), 14) - 0.5) * 0.15 + (FX_Noise!(u! / 3, v! / 30) - 0.5) * 0.25
        CASE 6 ' STUCCO: blobs of plaster
            a! = FX_Worley!(fx! / (s! * 3), fy! / (s! * 3), 1)
            r! = 1 - a! * 1.1 + (FX_Fbm!(fx! / (s! * 2), fy! / (s! * 2), 3, 0.5) - 0.5) * 0.6
        CASE 7 ' SPECKLE: scattered dark and light flecks
            iu& = INT(fx! / s!): iv& = INT(fy! / s!)
            a! = FX_Hash!(iu&, iv&, 15)
            r! = 0.5
            IF a! > 0.93 THEN r! = 0.95 ELSE IF a! < 0.07 THEN r! = 0.05
        CASE 8 ' BRUSHED: long streaks along ANGLE
            r! = 0.5 + (FX_Noise!(u! / (s! * 40), v! / s!) - 0.5) * 0.8 + (FX_Noise!(u! / (s! * 12) + 30, v! / (s! * 0.5)) - 0.5) * 0.5
    END SELECT
    TN_Gen! = FX_Clamp!(r!, 0, 1)
END FUNCTION

'' A second noise field for the colour (ch 1 / 2): blocks for GRAIN and SPECKLE, else smooth.
FUNCTION TN_Hue! (x&, y&, ch%)
    IF TN_KIND% = 1 _ORELSE TN_KIND% = 7 THEN
        TN_Hue! = FX_Hash!(INT(x& / TN_S!), INT(y& / TN_S!), 20 + ch%)
    ELSE
        TN_Hue! = FX_Noise!(x& / TN_S! + ch% * 211 + TN_OX!, y& / TN_S! + TN_OY!)
    END IF
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
