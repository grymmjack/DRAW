'' WEAVE - woven cloth: warp threads up and down, weft threads across, each passing over
'' or under the other by the weave (PLAIN, TWILL, BASKET, SATIN). The threads come in
'' stripes of colour, so a few stripes make a tartan or a plaid. Its form is WEAVE.html
'' (with WEAVE.css) beside this file, in three tabs: WARP, WEFT and WEAVE.
'' A colour is #RRGGBB; a colour it cannot read is left as the form's own.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
$Console:Only
Dim OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
On Error GoTo SampleFailed ' an error ends the run with a message, never a dialog
OUTPUT$ = Command$(1): If OUTPUT$ = "" Then OUTPUT$ = "OUTPUT.PNG"
DO_CW& = Val(Command$(2)): If DO_CW& < 1 Then DO_CW& = 320
DO_CH& = Val(Command$(3)): If DO_CH& < 1 Then DO_CH& = 200
OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
_Dest OUTPUT_IMAGE&
Cls , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

Dim x As Long, y As Long, i As Long, j As Long, k As Long
Dim fx As Single, fy As Single, ox As Single, oy As Single, px As Single, py As Single, ca As Single, sa As Single
Dim thread As Long, gap As Long, cell As Long, weave$, shade As Long, fuzz As Long, mirror As Long, match As Long
Dim angle As Single, onWarp As Integer, onWeft As Integer, up As Integer, b As Single, c As _Unsigned Long
Dim nWarp As Long, nWeft As Long, ends As Single

' the form's values (WEAVE.html, in the LAYER PROPERTIES panel); run by hand, the defaults
Dim warpC(1 To 3) As _Unsigned Long, warpN(1 To 3) As Long, weftC(1 To 3) As _Unsigned Long, weftN(1 To 3) As Long
warpC(1) = HexColor~&(DRAW_IN$("WARP1", "#B02828"), &HFFB02828): warpN(1) = Between#(DRAW_NUM#("WARP1N", 8), 0, 99)
warpC(2) = HexColor~&(DRAW_IN$("WARP2", "#1E2A50"), &HFF1E2A50): warpN(2) = Between#(DRAW_NUM#("WARP2N", 4), 0, 99)
warpC(3) = HexColor~&(DRAW_IN$("WARP3", "#E8C840"), &HFFE8C840): warpN(3) = Between#(DRAW_NUM#("WARP3N", 1), 0, 99)
match = (DRAW_NUM#("MATCH", -1) <> 0)
weftC(1) = HexColor~&(DRAW_IN$("WEFT1", "#2A6A3A"), &HFF2A6A3A): weftN(1) = Between#(DRAW_NUM#("WEFT1N", 8), 0, 99)
weftC(2) = HexColor~&(DRAW_IN$("WEFT2", "#1E2A50"), &HFF1E2A50): weftN(2) = Between#(DRAW_NUM#("WEFT2N", 4), 0, 99)
weftC(3) = HexColor~&(DRAW_IN$("WEFT3", "#F0ECE0"), &HFFF0ECE0): weftN(3) = Between#(DRAW_NUM#("WEFT3N", 1), 0, 99)
weave$ = UCase$(DRAW_IN$("WEAVE", "TWILL"))
thread = Between#(DRAW_NUM#("THREAD", 4), 1, 64)
gap = Between#(DRAW_NUM#("GAP", 0), 0, 1024)
shade = (DRAW_NUM#("SHADE", -1) <> 0)
fuzz = (DRAW_NUM#("FUZZ", 0) <> 0)
mirror = (DRAW_NUM#("MIRROR", -1) <> 0)
angle = Between#(DRAW_NUM#("ANGLE", 0), -3600, 3600) ' (a number typed in the box can be anything)
If match Then
    For k = 1 To 3: weftC(k) = warpC(k): weftN(k) = warpN(k): Next k
End If

' the sett: the colour of every thread in one repeat, then the same again back (MIRROR)
Dim warpSet(0 To 199) As _Unsigned Long, weftSet(0 To 199) As _Unsigned Long
nWarp = MakeSett(warpC(), warpN(), warpSet(), mirror)
nWeft = MakeSett(weftC(), weftN(), weftSet(), mirror)

' the light across one thread: brightest along the middle, darker at its edges
Dim across(0 To 63) As Single
For k = 0 To thread - 1
    If shade Then across(k) = .62 + .45 * Sin(3.14159 * (k + .5) / thread) Else across(k) = 1
Next k

cell = thread + gap
ca = Cos(angle * 3.14159 / 180): sa = Sin(angle * 3.14159 / 180)
For y = 0 To DO_CH& - 1
    For x = 0 To DO_CW& - 1
        ' turn the cloth ANGLE degrees round the middle of the layer
        px = x + .5 - DO_CW& / 2: py = y + .5 - DO_CH& / 2
        fx = px * ca + py * sa + DO_CW& / 2: fy = py * ca - px * sa + DO_CH& / 2
        i = Int(fx / cell): ox = fx - i * cell ' warp thread i, ox across it
        j = Int(fy / cell): oy = fy - j * cell ' weft thread j, oy across it
        onWarp = (ox < thread): onWeft = (oy < thread)
        If onWarp Or onWeft Then ' both off: the GAP, see-through
            If onWarp And onWeft Then up = WarpUp%(i, j, weave$) Else up = onWarp
            If up Then ' the warp: its colour, the light across it, darker where it goes under
                c = warpSet(Wrap&(i, nWarp)): b = across(Int(ox))
                If shade And onWeft Then
                    ends = thread * .4
                    If oy < ends And WarpUp%(i, j - 1, weave$) = 0 Then b = b * (.6 + .4 * oy / ends)
                    If thread - oy < ends And WarpUp%(i, j + 1, weave$) = 0 Then b = b * (.6 + .4 * (thread - oy) / ends)
                End If
            Else ' the weft, the same the other way
                c = weftSet(Wrap&(j, nWeft)): b = across(Int(oy))
                If shade And onWarp Then
                    ends = thread * .4
                    If ox < ends And WarpUp%(i - 1, j, weave$) Then b = b * (.6 + .4 * ox / ends)
                    If thread - ox < ends And WarpUp%(i + 1, j, weave$) Then b = b * (.6 + .4 * (thread - ox) / ends)
                End If
            End If
            If fuzz Then b = b * (.82 + .3 * Noise!(x, y)) ' a woollen fuzz
            PSet (x, y), _RGB32(Lit%(_Red32(c), b), Lit%(_Green32(c), b), Lit%(_Blue32(c), b))
        End If
    Next x
Next y

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

SampleFailed:
_Dest _Console: Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1

'' Is the warp thread i over the weft thread j? The weave decides.
Function WarpUp% (i As Long, j As Long, weave$)
    Select Case weave$
        Case "PLAIN": WarpUp% = (Wrap&(i + j, 2) = 0) ' over one, under one
        Case "BASKET": WarpUp% = (Wrap&(i \ 2 + j \ 2, 2) = 0) ' plain, with threads in pairs
        Case "SATIN": WarpUp% = (Wrap&(i * 2 + j, 5) <> 0) ' long floats, one crossing in five
        Case Else: WarpUp% = (Wrap&(i + j, 4) < 2) ' TWILL: over two, under two, a step each row
    End Select
End Function

'' a MOD m, from 0 to m - 1 for negative a too.
Function Wrap& (a As Long, m As Long)
    Wrap& = a - m * Int(a / m)
End Function

'' Fills sett() with the colour of each thread: count(k) threads of colour col(k) for each
'' stripe, then (mirror) the same back again. Gives the number of threads in it.
Function MakeSett& (col() As _Unsigned Long, count() As Long, sett() As _Unsigned Long, mirror As Long)
    Dim k As Long, t As Long, n As Long
    For k = 1 To 3
        For t = 1 To count(k)
            If n <= 99 Then sett(n) = col(k): n = n + 1
        Next t
    Next k
    If n = 0 Then sett(0) = col(1): n = 1 ' no threads at all: one of the first colour
    If mirror Then
        For t = n - 1 To 0 Step -1: sett(n + (n - 1 - t)) = sett(t): Next t
        n = n * 2
    End If
    MakeSett& = n
End Function

'' #RRGGBB (or RRGGBB) as a colour; dflt~& if it is not one.
Function HexColor~& (s$, dflt~&)
    Dim h$, k As Long
    h$ = UCase$(LTrim$(RTrim$(s$)))
    If Left$(h$, 1) = "#" Then h$ = Mid$(h$, 2)
    If Len(h$) <> 6 Then HexColor~& = dflt~&: Exit Function
    For k = 1 To 6
        If InStr("0123456789ABCDEF", Mid$(h$, k, 1)) = 0 Then HexColor~& = dflt~&: Exit Function
    Next k
    HexColor~& = _RGB32(Val("&H" + Mid$(h$, 1, 2)), Val("&H" + Mid$(h$, 3, 2)), Val("&H" + Mid$(h$, 5, 2)))
End Function

'' v, kept from lo to hi (a value typed in can be anything).
Function Between# (v As Double, lo As Double, hi As Double)
    Between# = v: If v < lo Then Between# = lo Else If v > hi Then Between# = hi
End Function

'' A colour channel v lit by b, kept from 0 to 255.
Function Lit% (v As Long, b As Single)
    Dim r As Single
    r = v * b: If r > 255 Then r = 255
    Lit% = r
End Function

'' A number from 0 to 1 for pixel (x, y): always the same there.
Function Noise! (x As Long, y As Long)
    Dim t As Double
    t = Sin(x * 12.9898# + y * 78.233#) * 43758.5453#
    Noise! = t - Int(t)
End Function

'$INCLUDE:'DRAW-LAYER.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER.BM: DRAW_IN$ / DRAW_NUM#)
