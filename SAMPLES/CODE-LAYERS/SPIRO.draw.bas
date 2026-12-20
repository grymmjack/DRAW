'' SPIRO - a spirograph: the curve a pen draws through a wheel rolling around inside
'' (HYPO) or outside (EPI) a ring. Its form is SPIRO.html (with SPIRO.css) beside this
'' file: sliders for the gears, toggle buttons, colour fields and a GRADIENT switch.
'' The values reach the program as DRAW_<NAME>, like any form's.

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

Dim Shared GR(DO_CW& - 1, DO_CH& - 1) As Single, GG(DO_CW& - 1, DO_CH& - 1) As Single
Dim Shared GB(DO_CW& - 1, DO_CH& - 1) As Single ' the glow: light added where the pen goes
Dim Shared THICK As Long, GATHER As Long ' GATHER: plotting only gathers the glow
Dim mode$, ring As Long, wheel As Long, penD As Single, loops As Long, turn As Single
Dim glow As Long, dots As Long, fill As Long, gradient As Long, back$, ink As _Unsigned Long, ink2 As _Unsigned Long
Dim i As Long, n As Long, t As Single, tmax As Single, k As Single, rr As Single, sc As Single
Dim ext As Single, cx As Single, cy As Single, ca As Single, sa As Single, u As Single, v As Single

' the form's values (SPIRO.html, in the LAYER PROPERTIES panel); run by hand, the defaults
mode$ = UCase$(DRAW_IN$("MODE", "HYPO"))
ring = DRAW_NUM#("RING", 96): If ring < 1 Then ring = 1
wheel = DRAW_NUM#("WHEEL", 54): If wheel < 1 Then wheel = 1
penD = DRAW_NUM#("PEN", 30)
loops = DRAW_NUM#("LOOPS", 0): If loops < 0 Then loops = 0
If loops > 200 Then loops = 200
turn = DRAW_NUM#("TURN", 0) * 3.14159 / 180
THICK = DRAW_NUM#("THICK", 1): If THICK < 1 Then THICK = 1
If THICK > 4 Then THICK = 4
glow = DRAW_NUM#("GLOW", -1)
dots = DRAW_NUM#("DOTS", 0)
fill = DRAW_NUM#("FILL", 0)
ink = HexColor~&(DRAW_IN$("INK", "#FF66CC"), _RGB32(255, 102, 204))
gradient = DRAW_NUM#("GRADIENT", -1)
ink2 = HexColor~&(DRAW_IN$("INK2", "#66CCFF"), _RGB32(102, 204, 255))
If gradient = 0 Then ink2 = ink
back$ = UCase$(DRAW_IN$("BACK", "CLEAR"))

' the curve: the wheel turns k times for each time round the ring
If mode$ = "EPI" Then rr = ring + wheel Else rr = ring - wheel
k = rr / wheel
' 0 loops = until the curve closes: wheel / gcd(ring, wheel) times round the ring
If loops = 0 Then loops = wheel \ Gcd&(ring, wheel)
tmax = 2 * 3.14159265 * loops
ext = Abs(rr) + Abs(penD): If ext <= 0 Then ext = 1
sc = .47 * Min!(DO_CW&, DO_CH&) / ext
cx = DO_CW& / 2: cy = DO_CH& / 2: ca = Cos(turn): sa = Sin(turn)
' enough points that each step is about 1.5 pixels
n = tmax * (Abs(rr) + Abs(penD * k)) * sc / 1.5
If n < 200 Then n = 200
If n > 400000 Then n = 400000
Dim px(n) As Single, py(n) As Single
For i = 0 To n
    t = tmax * i / n
    If mode$ = "EPI" Then
        u = rr * Cos(t) - penD * Cos(k * t): v = rr * Sin(t) - penD * Sin(k * t)
    Else
        u = rr * Cos(t) + penD * Cos(k * t): v = rr * Sin(t) - penD * Sin(k * t)
    End If
    px(i) = cx + (u * ca - v * sa) * sc: py(i) = cy + (u * sa + v * ca) * sc
Next i

' QB64's own blending darkens a see-through colour laid on a clear pixel: Over~& blends
' instead (the glow and the fill, reading the layer with POINT), and every PSET writes
' the colour as it is
_DontBlend
_Source OUTPUT_IMAGE&

' 1. the background
Select Case back$
    Case "NIGHT": Cls , _RGB32(10, 10, 30)
    Case "PAPER": Cls , _RGB32(244, 238, 224)
End Select

' 2. FILL: inside the curve, every other crossing (even-odd), see-through
If fill Then FillCurve px(), py(), n, ink, ink2

' 3. GLOW: the pen's path once without drawing, to gather its light, blurred and laid down
If glow Then GATHER = -1: DrawPen px(), py(), n, ink, ink2, dots: GlowUnder: GATHER = 0

' 4. the pen on top: a line, or dots along it
DrawPen px(), py(), n, ink, ink2, dots

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
LayerFailed:
_Dest _Console ' (the message to the console, not into the picture)
Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

'' The pen along the curve, INK to INK2 and back to INK: a line, or a dot every few pixels.
Sub DrawPen (px() As Single, py() As Single, n As Long, ink As _Unsigned Long, ink2 As _Unsigned Long, dots As Long)
    Dim i As Long, f As Single, c As _Unsigned Long, gap As Single, walked As Single
    gap = 5 + THICK * 2: walked = gap
    For i = 1 To n
        f = i / n: f = 1 - Abs(2 * f - 1)
        c = Mix~&(ink, ink2, f)
        If dots Then
            walked = walked + Sqr((px(i) - px(i - 1)) ^ 2 + (py(i) - py(i - 1)) ^ 2)
            If walked >= gap Then walked = walked - gap: Dab px(i), py(i), c, THICK
        Else
            Segment px(i - 1), py(i - 1), px(i), py(i), c
        End If
    Next i
End Sub

'' A line from (x1, y1) to (x2, y2), THICK pixels wide, one pixel step at a time.
Sub Segment (x1 As Single, y1 As Single, x2 As Single, y2 As Single, c As _Unsigned Long)
    Dim s As Long, i As Long, x As Single, y As Single
    s = Int(Max!(Abs(x2 - x1), Abs(y2 - y1))) + 1
    For i = 1 To s
        x = x1 + (x2 - x1) * i / s: y = y1 + (y2 - y1) * i / s
        Plot x, y, c, THICK
    Next i
End Sub

'' A round dot: a size-wide line's worth of pixels, plus one.
Sub Dab (x As Single, y As Single, c As _Unsigned Long, size As Long)
    Dim r As Single, ox As Long, oy As Long, rl As Long
    r = size * .5 + .75: rl = Int(r)
    For oy = -rl To rl
        For ox = -rl To rl
            If ox * ox + oy * oy <= r * r Then Plot x + ox, y + oy, c, 1
        Next ox
    Next oy
End Sub

'' One pen pixel (a size x size block), or its share of the glow while GATHER is on.
Sub Plot (x As Single, y As Single, c As _Unsigned Long, size As Long)
    Dim ix As Long, iy As Long, a As Long, b As Long, o As Long
    o = (size - 1) \ 2
    For b = 0 To size - 1
        For a = 0 To size - 1
            ix = Int(x) + a - o: iy = Int(y) + b - o
            If ix >= 0 And iy >= 0 And ix < _Width And iy < _Height Then
                If GATHER Then
                    GR(ix, iy) = GR(ix, iy) + _Red32(c) / 255
                    GG(ix, iy) = GG(ix, iy) + _Green32(c) / 255
                    GB(ix, iy) = GB(ix, iy) + _Blue32(c) / 255
                Else
                    PSet (ix, iy), c
                End If
            End If
        Next a
    Next b
End Sub

'' GLOW: the light the pen gathered, blurred, laid over what is there (see-through).
Sub GlowUnder
    Dim w As Long, h As Long, x As Long, y As Long, rad As Long, pass As Long
    Dim m As Single, a As Single
    w = _Width: h = _Height: rad = 2 + THICK
    For pass = 1 To 2
        Blur GR(), w, h, rad: Blur GG(), w, h, rad: Blur GB(), w, h, rad
    Next pass
    For y = 0 To h - 1
        For x = 0 To w - 1
            m = Max!(GR(x, y), Max!(GG(x, y), GB(x, y)))
            If m > .004 Then
                a = m * 3: If a > .85 Then a = .85
                PSet (x, y), Over~&(Point(x, y), _RGBA32(255 * GR(x, y) / m, 255 * GG(x, y) / m, 255 * GB(x, y) / m, 255 * a))
            End If
        Next x
    Next y
End Sub

'' A box blur of g(), rad pixels each way: across, then down.
Sub Blur (g() As Single, w As Long, h As Long, rad As Long)
    Dim x As Long, y As Long, s As Single, d As Single
    Dim row(w - 1) As Single, col(h - 1) As Single
    d = 2 * rad + 1
    For y = 0 To h - 1
        s = 0
        For x = -rad To rad: If x >= 0 And x < w Then s = s + g(x, y)
        Next x
        For x = 0 To w - 1
            row(x) = s / d
            If x + rad + 1 < w Then s = s + g(x + rad + 1, y)
            If x - rad >= 0 Then s = s - g(x - rad, y)
        Next x
        For x = 0 To w - 1: g(x, y) = row(x): Next x
    Next y
    For x = 0 To w - 1
        s = 0
        For y = -rad To rad: If y >= 0 And y < h Then s = s + g(x, y)
        Next y
        For y = 0 To h - 1
            col(y) = s / d
            If y + rad + 1 < h Then s = s + g(x, y + rad + 1)
            If y - rad >= 0 Then s = s - g(x, y - rad)
        Next y
        For y = 0 To h - 1: g(x, y) = col(y): Next y
    Next x
End Sub

'' FILL: each row, where it crosses the curve; between every other pair is inside.
'' See-through, INK at the top to INK2 at the bottom.
Sub FillCurve (px() As Single, py() As Single, n As Long, ink As _Unsigned Long, ink2 As _Unsigned Long)
    Dim y As Long, i As Long, j As Long, x As Long, cnt As Long, yc As Single, t As Single
    Dim xs(n + 1) As Single, c As _Unsigned Long
    For y = 0 To _Height - 1
        yc = y + .5: cnt = 0
        For i = 1 To n + 1 ' (n + 1: the edge from the last point back to the first)
            j = i Mod (n + 1)
            If (py(i - 1) <= yc) <> (py(j) <= yc) Then
                xs(cnt) = px(i - 1) + (yc - py(i - 1)) / (py(j) - py(i - 1)) * (px(j) - px(i - 1))
                cnt = cnt + 1
            End If
        Next i
        If cnt > 1 Then
            ' insertion sort: a row crosses the curve a few dozen times at most
            For i = 1 To cnt - 1
                t = xs(i): j = i - 1
                Do While j >= 0
                    If xs(j) <= t Then Exit Do
                    xs(j + 1) = xs(j): j = j - 1
                Loop
                xs(j + 1) = t
            Next i
            c = Mix~&(ink, ink2, y / _Height)
            c = _RGBA32(_Red32(c), _Green32(c), _Blue32(c), 90)
            For i = 0 To cnt - 2 Step 2
                For x = Int(xs(i) + .5) To Int(xs(i + 1))
                    If x >= 0 And x < _Width Then PSet (x, y), Over~&(Point(x, y), c)
                Next x
            Next i
        End If
    Next y
End Sub

'' #RRGGBB (or RRGGBB, or #RGB) as a colour; dflt when it is not one.
Function HexColor~& (s$, dflt As _Unsigned Long)
    Dim h$, i As Integer
    h$ = UCase$(_Trim$(s$))
    If Left$(h$, 1) = "#" Then h$ = Mid$(h$, 2)
    If Len(h$) = 3 Then h$ = String$(2, Mid$(h$, 1, 1)) + String$(2, Mid$(h$, 2, 1)) + String$(2, Mid$(h$, 3, 1))
    HexColor~& = dflt
    If Len(h$) <> 6 Then Exit Function
    For i = 1 To 6
        If InStr("0123456789ABCDEF", Mid$(h$, i, 1)) = 0 Then Exit Function
    Next i
    HexColor~& = _RGB32(Val("&H" + Mid$(h$, 1, 2)), Val("&H" + Mid$(h$, 3, 2)), Val("&H" + Mid$(h$, 5, 2)))
End Function

'' src laid over dst, each with its own alpha (src over dst, the usual way).
Function Over~& (dst As _Unsigned Long, src As _Unsigned Long)
    Dim sa As Single, da As Single, oa As Single
    sa = _Alpha32(src) / 255: da = _Alpha32(dst) / 255 * (1 - sa): oa = sa + da
    If oa <= 0 Then Over~& = 0: Exit Function
    Over~& = _RGBA32((_Red32(src) * sa + _Red32(dst) * da) / oa, (_Green32(src) * sa + _Green32(dst) * da) / oa, (_Blue32(src) * sa + _Blue32(dst) * da) / oa, 255 * oa)
End Function

Function Mix~& (a As _Unsigned Long, b As _Unsigned Long, k As Single)
    Mix~& = _RGB32(_Red32(a) + (_Red32(b) - _Red32(a)) * k, _Green32(a) + (_Green32(b) - _Green32(a)) * k, _Blue32(a) + (_Blue32(b) - _Blue32(a)) * k)
End Function

Function Gcd& (a As Long, b As Long)
    Dim x As Long, y As Long, t As Long
    x = a: y = b
    Do While y: t = x Mod y: x = y: y = t: Loop
    Gcd& = x
End Function

Function Min! (a As Single, b As Single)
    If a < b Then Min! = a Else Min! = b
End Function

Function Max! (a As Single, b As Single)
    If a > b Then Max! = a Else Max! = b
End Function

'$INCLUDE:'DRAW-LAYER.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER.BM: DRAW_IN$ / DRAW_NUM#)
