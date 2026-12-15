'' MOIRE - two sets of rings (or stripes) laid over each other: where they cross, a
'' moire pattern. A code layer that also runs ON ITS OWN: set $Let STANDALONE = 1 below,
'' compile it and run it with no arguments, and it opens a window with the picture beside
'' its form - the same form LAYER PROPERTIES shows in DRAW (DRAW-LAYER-FORM.BI, the
'' QB64_GJ_LIB UX library). With STANDALONE = 0 (as it ships) it needs no library: DRAW
'' runs it anywhere, a release of DRAW included.
''
''     qb64pe -x MOIRE.draw.bas      (from this folder: the includes are relative)
''     ./MOIRE.draw                  the window: ESC quits, CTRL+S saves OUTPUT.PNG
''     ./MOIRE.draw out.png 640 400  no window: draws out.png (what DRAW does)
''
'' To show a form it needs $CONSOLE (not $CONSOLE:ONLY) and $SCREENHIDE: in DRAW the
'' window stays hidden. The UX include paths below point into DRAW's own copy of
'' QB64_GJ_LIB - change them to where yours is.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 320 200
'$UX:INPUT SECTION "RINGS"
'$UX:INPUT SHAPE   SELECT RINGS|STRIPES|SQUARES RINGS "SHAPE"
'$UX:INPUT SPACING RANGE 2 40 9 1 "SPACING"
'$UX:INPUT SPREAD  RANGE 0 100 30 1 "SPREAD"
'$UX:INPUT TURN    RANGE 0 90 0 1 "TURN"
'$UX:INPUT SECTION "LOOK"
'$UX:INPUT INK     COLOR #F0E6C8 "INK"
'$UX:INPUT PAPER   COLOR #1C2B4A "PAPER"
'$UX:INPUT SOFT    CHECK FALSE "SOFT EDGES"
$Console
$ScreenHide
' STANDALONE 1 = it also runs ON ITS OWN with its form (needs the QB64_GJ_LIB UX library: DRAW's source)
$Let STANDALONE = 0
$If STANDALONE = 1 Then
    '$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BI'
    '$INCLUDE:'DRAW-LAYER-FORM.BI'
$End If
Dim OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
On Error GoTo LayerFailed ' an error ends the run with its message (DRAW shows it on the layer)
OUTPUT$ = Command$(1): If OUTPUT$ = "" Then OUTPUT$ = "OUTPUT.PNG"
DO_CW& = Val(Command$(2)): If DO_CW& < 1 Then DO_CW& = 320
DO_CH& = Val(Command$(3)): If DO_CH& < 1 Then DO_CH& = 200
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

$If STANDALONE = 1 Then
    ' run by hand: the window with the form, drawn again on each change
    If DRAW_FORM_standalone%(DO_CW&, DO_CH&) Then
        OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
        Do
            If DRAW_FORM_frame%(OUTPUT_IMAGE&) Then MoireDraw OUTPUT_IMAGE&
        Loop Until DRAW_FORM_done%
        System 0
    End If
$End If

' run by DRAW (or with an output file): draw once
OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
MoireDraw OUTPUT_IMAGE&
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
LayerFailed:
_Dest _Console ' the message to the console (DRAW's log), not into the picture
Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' the pattern into img: two copies of the shape, their centres SPREAD % apart (the second
' one turned by TURN degrees); a pixel is INK where exactly one of them is "on"
Sub MoireDraw (img As Long)
    Dim x As Long, y As Long, w As Long, h As Long, od As Long, ok As Integer
    Dim shape$, sp As Single, spread As Single, turn As Single, soft As Integer
    Dim ink As _Unsigned Long, paper As _Unsigned Long
    Dim ax As Single, ay As Single, bx As Single, by As Single, ca As Single, sa As Single
    Dim a As Single, b As Single, t As Single
    w = _Width(img): h = _Height(img)
    shape$ = UCase$(DRAW_IN$("SHAPE", "RINGS"))
    sp = DRAW_NUM#("SPACING", 9): If sp < 2 Then sp = 2
    spread = DRAW_NUM#("SPREAD", 30) / 100 * w / 2
    turn = DRAW_NUM#("TURN", 0) * 3.14159265 / 180
    soft = DRAW_NUM#("SOFT", 0) <> 0
    ink = HexColor~&(DRAW_IN$("INK", "#F0E6C8"), _RGB32(240, 230, 200), ok)
    paper = HexColor~&(DRAW_IN$("PAPER", "#1C2B4A"), _RGB32(28, 43, 74), ok)
    ax = w / 2 - spread / 2: ay = h / 2
    bx = w / 2 + spread / 2: by = h / 2
    ca = Cos(turn): sa = Sin(turn)
    od = _Dest: _Dest img
    For y = 0 To h - 1
        For x = 0 To w - 1
            a = Wave(shape$, x - ax, y - ay, 1, 0, sp)
            b = Wave(shape$, x - bx, y - by, ca, sa, sp)
            If soft Then
                t = Abs(a - b) ' 0 = alike, 1 = opposite
            Else
                t = Abs((a > .5) - (b > .5))
            End If
            PSet (x, y), _RGB32(_Red32(paper) + (_Red32(ink) - _Red32(paper)) * t, _Green32(paper) + (_Green32(ink) - _Green32(paper)) * t, _Blue32(paper) + (_Blue32(ink) - _Blue32(paper)) * t)
        Next x
    Next y
    _Dest od
End Sub

' 0 .. 1 across one band of the shape at (dx, dy) from its centre, turned by (c, s)
Function Wave! (shape$, dx As Single, dy As Single, c As Single, s As Single, sp As Single)
    Dim u As Single, v As Single, d As Single
    u = dx * c - dy * s: v = dx * s + dy * c
    Select Case shape$
        Case "STRIPES": d = u
        Case "SQUARES": d = Abs(u): If Abs(v) > d Then d = Abs(v)
        Case Else: d = Sqr(u * u + v * v)
    End Select
    Wave! = (Sin(d / sp * 6.2831853) + 1) / 2
End Function

' #RRGGBB as a colour (dflt when it is not one)
Function HexColor~& (h$, dflt As _Unsigned Long, ok As Integer)
    Dim t$
    t$ = LTrim$(RTrim$(h$)): If Left$(t$, 1) = "#" Then t$ = Mid$(t$, 2)
    ok = Len(t$) = 6
    If ok Then HexColor~& = _RGB32(Val("&H" + Mid$(t$, 1, 2)), Val("&H" + Mid$(t$, 3, 2)), Val("&H" + Mid$(t$, 5, 2))) Else HexColor~& = dflt
End Function

'$INCLUDE:'DRAW-LAYER.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER.BM: DRAW_IN$ / DRAW_NUM#)
$If STANDALONE = 1 Then
    '$INCLUDE:'DRAW-LAYER-FORM.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER-FORM.BM: the form run by hand)
    '$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BM'
    '$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX-HOST-DEFAULT.BM'
$End If
