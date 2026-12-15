'' PLASMA - a classic sine plasma. Its colours move on every 2 seconds
'' (REFRESH EVERY 2), so leave it visible and watch it flow.
'' Its '$UX:INPUT lines make a form in the LAYER PROPERTIES panel: change SPEED,
'' WAVE SIZE, BANDS or the COLORS there and the layer redraws with them.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$UX:INPUT SPEED RANGE 0 4 1 0.1 "SPEED"
'$UX:INPUT WAVES RANGE 25 400 100 5 "WAVE SIZE"
'$UX:INPUT BANDS RANGE 1 6 1 1 "BANDS"
'$UX:INPUT COLORS SELECT RAINBOW|FIRE|ICE|MONO RAINBOW "COLORS"
$Console:Only
Dim OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = Command$(1): If OUTPUT$ = "" Then OUTPUT$ = "OUTPUT.PNG"
DO_CW& = Val(Command$(2)): If DO_CW& < 1 Then DO_CW& = 320
DO_CH& = Val(Command$(3)): If DO_CH& < 1 Then DO_CH& = 200
OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
_Dest OUTPUT_IMAGE&
Cls , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

Dim x As Long, y As Long, v As Single, t As Single, cx As Single, cy As Single
Dim sc As Single, r As Integer, g As Integer, b As Integer, k As Single
Dim speed As Single, waves As Single, bands As Single, pal$
' the form's values (LAYER PROPERTIES): DRAW_<NAME>; run by hand, the defaults
speed = 1: If Len(Environ$("DRAW_SPEED")) Then speed = Val(Environ$("DRAW_SPEED"))
waves = 100: If Len(Environ$("DRAW_WAVES")) Then waves = Val(Environ$("DRAW_WAVES"))
If waves < 1 Then waves = 1
bands = 1: If Len(Environ$("DRAW_BANDS")) Then bands = Val(Environ$("DRAW_BANDS"))
pal$ = UCase$(Environ$("DRAW_COLORS")): If pal$ = "" Then pal$ = "RAINBOW"

t = Timer / 2 * speed
cx = DO_CW& / 2: cy = DO_CH& / 2
sc = 320 / DO_CW& ' (the same waves on any canvas size)
If DO_CH& * 1.6 < DO_CW& Then sc = 200 / DO_CH&
sc = sc * 100 / waves
For y = 0 To DO_CH& - 1
    For x = 0 To DO_CW& - 1
        v = Sin(x * sc / 16 + t) + Sin(y * sc / 11 - t * .7) + Sin((x + y) * sc / 23 + t * 1.3)
        v = v + Sin(Sqr((x - cx) ^ 2 + (y - cy) ^ 2) * sc / 9 - t)
        v = v * 3.14159 * bands
        k = (Sin(v) + 1) / 2
        Select Case pal$
            Case "FIRE": r = 255 * Sqr(k): g = 255 * k ^ 1.6: b = 255 * k ^ 5
            Case "ICE": r = 255 * k ^ 3: g = 255 * k ^ 1.4: b = 255 * Sqr(k)
            Case "MONO": r = 255 * k: g = r: b = r
            Case Else
                r = 128 + 127 * Sin(v)
                g = 128 + 127 * Sin(v + 2.094)
                b = 128 + 127 * Sin(v + 4.188)
        End Select
        PSet (x, y), _RGB32(r, g, b)
    Next x
Next y

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
