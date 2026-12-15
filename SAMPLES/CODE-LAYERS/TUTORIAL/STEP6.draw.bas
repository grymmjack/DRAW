'' TUTORIAL STEP 6 - motion. STEP5 with a MOTION tab (STEP6.html + STEP6.css):
''   TURN  the star's angle. Give the document frames (ANIM) and key TURN at the first
''         and last frames (the diamond beside it): the layer draws once per frame with
''         that frame's TURN - it spins.
''   PULSE uses DRAW_FRAME / DRAW_FRAMES, which DRAW sets for each frame it draws: the
''         star grows and shrinks over the frames, no keys needed.
'' The form's id is STAR, so its presets (SAVE on the panel's bar) are kept under STAR;
'' DRAW ships a few in ASSETS/PRESETS/CODE-LAYERS/STAR.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 256 256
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
Dim cx As Single, cy As Single, r As Single, edgeW As Long, pal$, h As Long, ox As Long, oy As Long
Dim turn As Single, frm As Long, frms As Long

shape$ = UCase$(DRAW_IN$("SHAPE", "STAR"))
points = DRAW_NUM#("POINTS", 5)
inner = DRAW_NUM#("INNER", 45) / 100
' a palette by name sets both colours; OWN takes the two colour fields
pal$ = UCase$(DRAW_IN$("PALETTE", "GOLD"))
Select Case pal$
    Case "FIRE": fill = _RGB32(255, 106, 0): edge = _RGB32(90, 0, 0)
    Case "ICE": fill = _RGB32(155, 231, 255): edge = _RGB32(27, 79, 114)
    Case "MINT": fill = _RGB32(125, 255, 176): edge = _RGB32(11, 93, 59)
    Case "OWN": fill = HexColor~&(DRAW_IN$("FILL", "#FFD23F")): edge = HexColor~&(DRAW_IN$("EDGE", "#7A3B00"))
    Case Else: fill = _RGB32(255, 210, 63): edge = _RGB32(122, 59, 0) ' GOLD
End Select
edgeW = DRAW_NUM#("EDGEW", 2)
If DRAW_NUM#("OUTLINE", -1) = 0 Then edgeW = 0

turn = DRAW_NUM#("TURN", 0) * 3.14159265 / 180 ' degrees -> radians

cx = DO_CW& / 2: cy = DO_CH& / 2
r = cx: If cy < r Then r = cy
r = r * .85
' PULSE: bigger and smaller over the frames (frame 1 .. frames; one frame: no change)
frm = DRAW_NUM#("FRAME", 1): frms = DRAW_NUM#("FRAMES", 1)
If DRAW_NUM#("PULSE", 0) <> 0 _AndAlso frms > 1 Then r = r * (1 + .1 * Sin((frm - 1) / frms * 6.2831853))
' the inside first: its outline in the fill colour, filled up to it
r = r - edgeW / 2 ' (room for the outline's outer half)
Outline shape$, points, inner, DRAW_NUM#("SEED", 1), turn, cx, cy, r, fill
Paint (cx, cy), fill, fill
' then the outline, EDGEW thick: drawn again and again, moved a pixel each time over a
' small disc - like a round brush along the edge
h = edgeW \ 2
If edgeW > 0 Then
    For oy = -h To h
        For ox = -h To h
            If ox * ox + oy * oy <= h * h Then Outline shape$, points, inner, DRAW_NUM#("SEED", 1), turn, cx + ox, cy + oy, r, edge
        Next
    Next
End If
Words DRAW_TEXT$("WORDS", "STAR!"), DRAW_NUM#("TEXTSIZE", 2), HexColor~&(DRAW_IN$("INK", "#3A1C00")), cx, cy

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
LayerFailed:
_Dest _Console
Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' The shape's outline in colour c around cx, cy out to radius r, turned by turn
' (radians). A BURST's spikes are ragged: their lengths come from the seed.
Sub Outline (shape$, points As Long, inner As Single, seed As Single, turn As Single, cx As Single, cy As Single, r As Single, c As _Unsigned Long)
    Dim i As Long, n As Long, a As Single, rr As Single, x As Single, y As Single, x0 As Single, y0 As Single
    Dim fx As Single, fy As Single
    Select Case shape$
        Case "FLOWER": n = 360
        Case "BURST": n = points * 6
        Case Else: n = points * 2
    End Select
    Randomize Using seed
    For i = 0 To n - 1
        a = i * 6.2831853 / n - 1.5707963
        Select Case shape$
            Case "FLOWER": rr = r * (inner + (1 - inner) * Abs(Cos(points * (a + 1.5707963) / 2)))
            Case "BURST": rr = r * (.85 + Rnd * .15): If i Mod 2 Then rr = r * .7
            Case Else: rr = r: If i Mod 2 Then rr = r * inner
        End Select
        x = cx + Cos(a + turn) * rr: y = cy + Sin(a + turn) * rr
        If i = 0 Then fx = x: fy = y Else Line (x0, y0)-(x, y), c
        x0 = x: y0 = y
    Next
    Line (x0, y0)-(fx, fy), c ' (closed: back to the first corner)
End Sub

' Words in the middle, in QB64's 8x16 font made size times bigger (whole pixels).
Sub Words (t$, size As Long, ink As _Unsigned Long, cx As Single, cy As Single)
    Dim img As Long, w As Long, old As Long
    If Len(t$) = 0 Then Exit Sub ' (an empty WORDS field: no words)
    If size < 1 Then size = 1
    old = _Dest
    w = Len(t$) * 8
    img = _NewImage(w, 16, 32)
    _Dest img
    Cls , _RGBA32(0, 0, 0, 0)
    _PrintMode _KeepBackground
    Color ink
    _PrintString (0, 0), t$
    _Dest old
    _PutImage (cx - w * size / 2, cy - 8 * size)-Step(w * size - 1, 16 * size - 1), img
    _FreeImage img
End Sub

Function HexColor~& (h$)
    HexColor~& = _RGB32(Val("&H" + Mid$(h$, 2, 2)), Val("&H" + Mid$(h$, 4, 2)), Val("&H" + Mid$(h$, 6, 2)))
End Function

'$INCLUDE:'DRAW-LAYER.BM'
