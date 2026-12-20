'' TUTORIAL STEP 2 - inputs. Each '$UX:INPUT line below is a control in DRAW's LAYER
'' PROPERTIES panel; move one and the layer draws again with the new value. The program
'' reads a value with DRAW_NUM# (a number) or DRAW_IN$ (text), giving the value to use
'' when it is not set - run by hand, outside DRAW. Those two live in DRAW-LAYER.BM,
'' included at the very end.
'' New here: '$UX:INPUT, DRAW_NUM#, DRAW_IN$, colours as #RRGGBB, a SHAPE choice.
'' Next: STEP3 moves the controls into an HTML file of their own.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 256 256
'$UX:INPUT SHAPE   SELECT STAR|BURST|FLOWER STAR "SHAPE"
'$UX:INPUT POINTS  RANGE 3 24 5 1 "POINTS"
'$UX:INPUT INNER   RANGE 10 90 45 1 "INNER %"
'$UX:INPUT SECTION "COLOR"
'$UX:INPUT FILL    COLOR #FFD23F "FILL"
'$UX:INPUT OUTLINE CHECK TRUE "OUTLINE"
'$UX:INPUT EDGE    COLOR #7A3B00 "EDGE"
$Console:Only
Dim OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
On Error GoTo LayerFailed
OUTPUT$ = Command$(1): If OUTPUT$ = "" Then OUTPUT$ = "OUTPUT.PNG"
DO_CW& = Val(Command$(2)): If DO_CW& < 1 Then DO_CW& = 256
DO_CH& = Val(Command$(3)): If DO_CH& < 1 Then DO_CH& = 256
OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
_Dest OUTPUT_IMAGE&
Cls , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

Dim shape$, points As Long, inner As Single, fill As _Unsigned Long, edge As _Unsigned Long
Dim cx As Single, cy As Single, r As Single

' the form's values (each one arrives as DRAW_<NAME>; the second argument: run by hand)
shape$ = UCase$(DRAW_IN$("SHAPE", "STAR"))
points = DRAW_NUM#("POINTS", 5)
inner = DRAW_NUM#("INNER", 45) / 100
fill = HexColor~&(DRAW_IN$("FILL", "#FFD23F"))
edge = HexColor~&(DRAW_IN$("EDGE", "#7A3B00"))
If DRAW_NUM#("OUTLINE", -1) = 0 Then edge = fill ' (a CHECK is -1 when ticked, 0 when not)

cx = DO_CW& / 2: cy = DO_CH& / 2
r = cx: If cy < r Then r = cy
r = r * .9
Outline shape$, points, inner, cx, cy, r, edge
Paint (cx, cy), fill, edge

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
LayerFailed:
_Dest _Console
Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' The shape's outline in colour c: STAR (straight points), BURST (many short spikes) or
' FLOWER (round petals), around cx, cy out to radius r.
Sub Outline (shape$, points As Long, inner As Single, cx As Single, cy As Single, r As Single, c As _Unsigned Long)
    Dim i As Long, n As Long, a As Single, rr As Single, x As Single, y As Single, x0 As Single, y0 As Single
    Select Case shape$
        Case "FLOWER": n = 360 '              a smooth curve: many short lines
        Case "BURST": n = points * 6 '        three times the spikes, shallow
        Case Else: n = points * 2 '           STAR: out, in, out, in ...
    End Select
    For i = 0 To n
        a = i * 6.2831853 / n - 1.5707963
        Select Case shape$
            Case "FLOWER": rr = r * (inner + (1 - inner) * Abs(Cos(points * (a + 1.5707963) / 2)))
            Case "BURST": rr = r: If i Mod 2 Then rr = r * .8
            Case Else: rr = r: If i Mod 2 Then rr = r * inner
        End Select
        x = cx + Cos(a) * rr: y = cy + Sin(a) * rr
        If i > 0 Then Line (x0, y0)-(x, y), c
        x0 = x: y0 = y
    Next
End Sub

' "#RRGGBB" (as a COLOR input gives it) as a colour.
Function HexColor~& (h$)
    HexColor~& = _RGB32(Val("&H" + Mid$(h$, 2, 2)), Val("&H" + Mid$(h$, 4, 2)), Val("&H" + Mid$(h$, 6, 2)))
End Function

'$INCLUDE:'DRAW-LAYER.BM'
