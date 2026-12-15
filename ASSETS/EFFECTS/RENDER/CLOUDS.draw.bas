'' CLOUDS - a DRAW effect (EFFECTS > CODE EFFECT, or EFFECTS > RENDER > CLOUDS): soft
'' fractal clouds between two colours (DRAW's FG and BG by default), put on the picture
'' by MODE - REPLACE, OVER, BEHIND (only where it is see-through), INSIDE (only where
'' it is drawn), or a colour mode: DIFFERENCE is the classic "difference clouds".
'' TURBULENT makes billows (smoke, fire); SEED picks another sky.

'$DRAW:EFFECT
'$UX:INPUT SCALE RANGE 4 400 60 1 "SIZE"
'$UX:INPUT DETAIL RANGE 1 8 5 1 "DETAIL"
'$UX:INPUT ROUGH RANGE 10 90 50 1 "ROUGHNESS"
'$UX:INPUT CONTRAST RANGE 0 200 100 5 "CONTRAST"
'$UX:INPUT TURB CHECK FALSE "TURBULENT"
'$UX:INPUT SEED RANGE 1 999 1 1 "SEED"
'$UX:INPUT COLORS SELECT FG/BG|TWO COLOURS|GRAY|SKY|SUNSET|SMOKE FG/BG "COLOURS"
'$UX:INPUT C1 COLOR #FFFFFF "FIRST (TWO COLOURS)"
'$UX:INPUT C2 COLOR #2040A0 "SECOND (TWO COLOURS)"
'$UX:INPUT MODE SELECT REPLACE|OVER|BEHIND|INSIDE|DIFFERENCE|MULTIPLY|SCREEN|OVERLAY|SOFT LIGHT REPLACE "MODE"
'$UX:INPUT AMOUNT RANGE 0 100 100 1 "AMOUNT"
'$INCLUDE:'../FX-KIT.BI'

DIM sc!, oct%, gain!, con!, turb%, ramp$, mode$, amt!, x&, y&, i&, t!, c~&, cols$
sc! = _MAX(1, FX_Num!("SCALE", 60))
oct% = FX_Num!("DETAIL", 5)
gain! = FX_Num!("ROUGH", 50) / 100
con! = FX_Num!("CONTRAST", 100) / 100
turb% = FX_On%("TURB", 0)
FX_SetSeed FX_Num!("SEED", 1)
cols$ = UCASE$(FX_In$("COLORS", "FG/BG"))
SELECT CASE cols$
    CASE "TWO COLOURS": ramp$ = FX_In$("C2", "#2040A0") + " " + FX_In$("C1", "#FFFFFF")
    CASE "GRAY": ramp$ = "#000000 #FFFFFF"
    CASE "SKY": ramp$ = "#2A5CB8 #5E8FDA #A9C8F0 #FFFFFF"
    CASE "SUNSET": ramp$ = "#2A1640 #9C3060 #F07848 #FFD890"
    CASE "SMOKE": ramp$ = "#30303000 #60606080 #B0B0B0E0 #F0F0F0"
    CASE ELSE: ramp$ = FX_RampOf$(FX_BG~&) + " " + FX_RampOf$(FX_FG~&)
END SELECT
mode$ = FX_In$("MODE", "REPLACE")
amt! = FX_Num!("AMOUNT", 100) / 100

FOR y& = 0 TO H& - 1
    FOR x& = 0 TO W& - 1
        i& = y& * W& + x&
        IF turb% THEN t! = FX_Turb!(x& / sc!, y& / sc!, oct%, gain!) ELSE t! = FX_Fbm!(x& / sc!, y& / sc!, oct%, gain!)
        t! = FX_Clamp!(0.5 + (t! - 0.5) * con!, 0, 1)
        c~& = FX_Ramp~&(t!, ramp$)
        PX(i&) = FX_Blend~&(PX(i&), c~&, mode$, amt!)
    NEXT x&
NEXT y&
FX_Done

'' A colour as "#RRGGBBAA" (for a ramp).
FUNCTION FX_RampOf$ (c~&)
    FX_RampOf$ = "#" + RIGHT$("0" + HEX$(_RED32(c~&)), 2) + RIGHT$("0" + HEX$(_GREEN32(c~&)), 2) + RIGHT$("0" + HEX$(_BLUE32(c~&)), 2) + RIGHT$("0" + HEX$(_ALPHA32(c~&)), 2)
END FUNCTION

'$INCLUDE:'../FX-KIT.BM'
