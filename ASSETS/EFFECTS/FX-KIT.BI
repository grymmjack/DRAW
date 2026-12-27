'' FX-KIT.BI - the top of a DRAW effect (EFFECTS > CODE EFFECT, ASSETS/EFFECTS).
''
'' An effect in a folder of ASSETS/EFFECTS starts with its '$DRAW:EFFECT and '$UX:INPUT
'' lines, then includes this file; it works on PX(), calls FX_Done, and includes
'' FX-KIT.BM at its very end:
''
''     '$DRAW:EFFECT
''     '$UX:INPUT AMOUNT RANGE 0 100 50 1 "AMOUNT"
''     '$INCLUDE:'../FX-KIT.BI'
''     amount! = FX_Num!("AMOUNT", 50) / 100
''     FOR i& = 0 TO W& * H& - 1: PX(i&) = FX_Mix~&(PX(i&), FX_FG~&, amount!): NEXT i&
''     FX_Done
''     '$INCLUDE:'../FX-KIT.BM'
''
'' What it gives the effect:
''   PX(i)          the picture's pixels, &HAARRGGBB, i = y * W& + x - the result goes here
''   FX_ORIG(i)     the picture as it came (PX changes as the effect works)
''   W&, H&         its size
''   FX_PREVIEW%    TRUE in the dialog's preview (a crop of a big picture: do less, if you like)
''   FX_AA%         FALSE when its ANTI-ALIAS box is off ('$UX:INPUT ANTIALIAS CHECK TRUE "ANTI-ALIAS";
''                  it starts as DRAW's AA button): FX_Cov! then gives whole pixels
''   FX_FG~&, FX_BG~&  DRAW's foreground and background colours
'' and the routines in FX-KIT.BM: reading inputs, colours and blending, seeded noise
'' (value, Perlin, fBm, turbulence, ridged, Worley), ramps as tables (FX_RampLut / FX_RampAt),
'' blend modes resolved once (FX_ModeId% / FX_BlendId~&), the shape's distances (FX_Distances:
'' how far each pixel is from the edge of what is drawn), blur, soft lines and dots.
'' Run by hand (no DRAW_INPUT) it works on a test picture and writes OUTPUT.PNG.

$CONSOLE:ONLY
DIM SHARED OUTPUT$, IN_FILE$, SRC&, W&, H&, FX_PREVIEW%, FX_FG~&, FX_BG~&, FX_AA%
DIM SHARED FX_PERM(0 TO 2047) AS LONG ' the noise's shuffled table (FX_SetSeed)
DIM SHARED FX_W2!, FX_WID&, FX_WX!, FX_WY! ' FX_Worley's second distance, the nearest point's id and place
DIM SHARED FX_HASCLEAR% ' TRUE when the picture has a see-through pixel (else its border is the shape's edge)
DIM SHARED FX_GRADOK% ' FX_Grad's cos / sin table made
REDIM SHARED FX_GCOS(0) AS SINGLE, FX_GSIN(0) AS SINGLE
ON ERROR GOTO FX_Failed ' an error ends the run with its message (DRAW shows it)
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
IN_FILE$ = ENVIRON$("DRAW_INPUT") ' the picture to work on (the layer, or the selection's box of it)
IF LEN(IN_FILE$) THEN SRC& = _LOADIMAGE(IN_FILE$, 32)
IF SRC& >= -1 THEN SRC& = FX_TestPicture&(200, 140) ' run by hand: a test picture
W& = _WIDTH(SRC&): H& = _HEIGHT(SRC&)
REDIM SHARED PX(0 TO W& * H& - 1) AS _UNSIGNED LONG
REDIM SHARED FX_ORIG(0 TO W& * H& - 1) AS _UNSIGNED LONG
REDIM SHARED FX_DIN(0) AS SINGLE, FX_DOUT(0) AS SINGLE ' FX_Distances fills them
FX_GetPixels SRC&, PX()
FX_GetPixels SRC&, FX_ORIG()
FX_AA% = (LEN(ENVIRON$("DRAW_ANTIALIAS")) = 0 _ORELSE VAL(ENVIRON$("DRAW_ANTIALIAS")) <> 0) ' (not said: soft, as it was before there was a box)
FX_PREVIEW% = (VAL(ENVIRON$("DRAW_PREVIEW")) <> 0)
IF LEN(ENVIRON$("DRAW_DO_FG")) THEN
    FX_FG~& = VAL(ENVIRON$("DRAW_DO_FG")): FX_BG~& = VAL(ENVIRON$("DRAW_DO_BG"))
ELSE
    FX_FG~& = _RGB32(255, 255, 255): FX_BG~& = _RGB32(0, 0, 0)
END IF
FX_SetSeed 1
GOTO FX_Start
FX_Failed:
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
FX_Start:
