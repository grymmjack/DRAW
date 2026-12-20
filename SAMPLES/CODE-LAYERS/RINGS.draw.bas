'' RINGS - rings out from the middle of the layer, round, square or diamond, with a
'' twist. Its form is not '$UX:INPUT lines: it is RINGS.html (with RINGS.css) beside
'' this file, a form written in plain HTML. Open RINGS.html in a web browser to see it
'' there too. The values reach the program the same way: DRAW_<NAME>.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
$Console:Only
Dim OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
On Error GoTo LayerFailed ' an error ends the run with its message (DRAW shows it on the layer)
OUTPUT$ = Command$(1): If OUTPUT$ = "" Then OUTPUT$ = "OUTPUT.PNG"
DO_CW& = Val(Command$(2)): If DO_CW& < 1 Then DO_CW& = 320
DO_CH& = Val(Command$(3)): If DO_CH& < 1 Then DO_CH& = 200
OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
_Dest OUTPUT_IMAGE&
Cls , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

Dim x As Long, y As Long, dx As Single, dy As Single, rx As Single, ry As Single
Dim d As Single, maxD As Single, a As Single, k As Single, ring As Single
Dim r As Integer, g As Integer, b As Integer, lift As Single
Dim shape$, rings As Single, twist As Single, pal$, hue As Single, soft As Long, gap As Single

' the form's values (RINGS.html, in the LAYER PROPERTIES panel); run by hand, the defaults
shape$ = UCase$(DRAW_IN$("SHAPE", "CIRCLE"))
rings = DRAW_NUM#("RINGS", 12): If rings < 1 Then rings = 1
twist = DRAW_NUM#("TWIST", 0)
pal$ = UCase$(DRAW_IN$("PALETTE", "SUNSET"))
hue = DRAW_NUM#("HUE", 0)
soft = DRAW_NUM#("SOFT", 0)
gap = DRAW_NUM#("GAP", 0) / 100

maxD = Sqr((DO_CW& / 2) ^ 2 + (DO_CH& / 2) ^ 2)
If shape$ = "SQUARE" Then maxD = maxD * .75
For y = 0 To DO_CH& - 1
    For x = 0 To DO_CW& - 1
        dx = x - DO_CW& / 2 + .5: dy = y - DO_CH& / 2 + .5
        ' the twist turns each ring a little more than the one inside it
        a = twist * 3.14159 / 180 * Sqr(dx * dx + dy * dy) / maxD * rings
        rx = dx * Cos(a) - dy * Sin(a): ry = dx * Sin(a) + dy * Cos(a)
        Select Case shape$
            Case "SQUARE": d = Abs(rx): If Abs(ry) > d Then d = Abs(ry)
            Case "DIAMOND": d = (Abs(rx) + Abs(ry)) * .7071
            Case Else: d = Sqr(rx * rx + ry * ry)
        End Select
        ring = d / maxD * rings
        If soft Then k = ring / rings Else k = Int(ring) / rings
        If k > 1 Then k = 1
        lift = 1: If Int(ring) Mod 2 = 1 Then lift = .8 ' every other ring a shade darker
        If gap > 0 And ring - Int(ring) < gap Then
            PSet (x, y), _RGBA32(0, 0, 0, 0) ' the gap between rings shows what is under the layer
        Else
            PaletteAt pal$, k, hue, r, g, b
            PSet (x, y), _RGB32(r * lift, g * lift, b * lift)
        End If
    Next x
Next y

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
LayerFailed:
_Dest _Console ' the message to the console (DRAW's log), not into the picture
Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

'' The colour at k (0 = the middle, 1 = the edge) of palette pal$, its hue turned hue degrees.
Sub PaletteAt (pal$, k As Single, hue As Single, r As Integer, g As Integer, b As Integer)
    Dim h As Single, s As Single, v As Single
    Select Case pal$
        Case "OCEAN": h = 170 + 60 * k: s = .8: v = 1 - .6 * k
        Case "NEON": h = 280 + 140 * k: s = 1: v = 1
        Case "MONO": h = 0: s = 0: v = 1 - .85 * k
        Case Else: h = 50 - 60 * k: s = .9: v = 1 - .5 * k ' SUNSET
    End Select
    If pal$ <> "MONO" Then h = h + hue
    HsvToRgb h, s, v, r, g, b
End Sub

Sub HsvToRgb (h As Single, s As Single, v As Single, r As Integer, g As Integer, b As Integer)
    Dim f As Single, p As Single, q As Single, t As Single, i As Integer
    h = h - 360 * Int(h / 360)
    i = Int(h / 60): f = h / 60 - i
    p = v * (1 - s): q = v * (1 - s * f): t = v * (1 - s * (1 - f))
    Select Case i
        Case 0: r = 255 * v: g = 255 * t: b = 255 * p
        Case 1: r = 255 * q: g = 255 * v: b = 255 * p
        Case 2: r = 255 * p: g = 255 * v: b = 255 * t
        Case 3: r = 255 * p: g = 255 * q: b = 255 * v
        Case 4: r = 255 * t: g = 255 * p: b = 255 * v
        Case Else: r = 255 * v: g = 255 * p: b = 255 * q
    End Select
End Sub

'$INCLUDE:'DRAW-LAYER.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER.BM: DRAW_IN$ / DRAW_NUM#)
