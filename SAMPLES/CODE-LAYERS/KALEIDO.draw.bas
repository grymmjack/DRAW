'' KALEIDO - a kaleidoscope: random shapes thrown into one wedge, then that wedge turned
'' (and mirrored) around the middle of the layer. Its form is KALEIDO.html (with
'' KALEIDO.css) beside this file: tabs, a segmented row, a seed with a NEW SEED button,
'' a switch, a toggle button. The values reach the program as DRAW_<NAME>.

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

Dim seed As Long, shapes As Long, sizePct As Single, kind$, pal$, hue As Single, alpha As Long
Dim outline As Long, back As Long, sym As Long, mirror As Long, spin As Single, zoom As Single, roundOn As Long
Dim cx As Single, cy As Single, rView As Single, side As Long, mid As Single, src As Long, wedge As Single
Dim i As Long, k As Long, sr As Single, sa As Single, sx As Single, sy As Single, sz As Single, turn As Single
Dim r As Integer, g As Integer, b As Integer, c As _Unsigned Long, edge As _Unsigned Long
Dim x As Long, y As Long, dx As Single, dy As Single, d As Single, a As Single, part As Long
Dim px As Long, py As Long, limit As Single, mSrc As _MEM, mOut As _MEM, pix As _Unsigned Long

' the form's values (KALEIDO.html, in the LAYER PROPERTIES panel); run by hand, the defaults
seed = DRAW_NUM#("SEED", 7)
shapes = DRAW_NUM#("SHAPES", 30): If shapes < 1 Then shapes = 1
sizePct = DRAW_NUM#("SHAPESIZE", 20)
kind$ = UCase$(DRAW_IN$("KIND", "MIXED"))
pal$ = UCase$(DRAW_IN$("PALETTE", "JEWEL"))
hue = DRAW_NUM#("HUE", 0)
alpha = DRAW_NUM#("ALPHA", 75) * 255 / 100
outline = DRAW_NUM#("OUTLINE", -1)
back = DRAW_NUM#("BACK", -1)
sym = DRAW_NUM#("SYM", 8): If sym < 2 Then sym = 2
mirror = DRAW_NUM#("MIRROR", -1)
spin = DRAW_NUM#("SPIN", 0) * 3.14159265 / 180
zoom = DRAW_NUM#("ZOOM", 100) / 100: If zoom < .5 Then zoom = .5
roundOn = DRAW_NUM#("ROUND", 0)

' the wedge's picture, in the layer's pixels: a square that reaches the corners, middle at (mid, mid)
cx = DO_CW& / 2: cy = DO_CH& / 2
rView = Sqr(cx * cx + cy * cy) + 2
side = Int(rView * 2) + 4: mid = side / 2
wedge = 2 * 3.14159265 / sym
src = _NewImage(side, side, 32)
_Dest src
If back Then
    PaletteAt pal$, .5, hue + 180, r, g, b ' a dark ground opposite the palette's middle
    Cls , _RGBA32(r * .12, g * .12, b * .12, 255)
Else
    Cls , _RGBA32(0, 0, 0, 0)
End If

' the shapes lie in a wedge twice as long as the view (ZOOM 50% sees all of it): COUNT of them
' inside the view at ZOOM 100%, three times as many beyond it. Every shape takes the same
' random numbers whatever is drawn, so a seed keeps its shapes while the other values change.
Randomize Using seed
For i = 1 To shapes * 4
    ' spread evenly over the area: the first COUNT inside the view, the rest out to twice that
    If i <= shapes Then sr = rView * Sqr(Rnd) Else sr = rView * Sqr(1 + 3 * Rnd)
    sa = Rnd * wedge
    sz = ((.3 + Rnd * .7) * sizePct / 100 * rView * .6 + 1) * zoom
    turn = Rnd * 6.2831853
    PaletteAt pal$, Rnd, hue, r, g, b
    k = Int(Rnd * 4)
    sr = sr * zoom
    If sr - sz < rView Then ' (not wholly outside the view)
        sx = mid + sr * Cos(sa): sy = mid + sr * Sin(sa)
        c = _RGBA32(r, g, b, alpha)
        edge = _RGBA32(r * .35, g * .35, b * .35, 255)
        Select Case kind$
            Case "CIRCLES": k = 0
            Case "BOXES": k = 1
            Case "TRIANGLES": k = 2
            Case "RINGS": k = 3
        End Select
        Select Case k
            Case 0: DiscAt sx, sy, sz, c: If outline Then Circle (sx, sy), sz, edge
            Case 1: NGonAt sx, sy, sz, turn, 4, c, edge, outline
            Case 2: NGonAt sx, sy, sz, turn, 3, c, edge, outline
            Case Else
                RingAt sx, sy, sz, sz * .55, c
                If outline Then Circle (sx, sy), sz, edge: Circle (sx, sy), sz * .55, edge
        End Select
    End If
Next i

' every pixel of the layer looks up its place in the wedge
_Dest OUTPUT_IMAGE&
mSrc = _MemImage(src): mOut = _MemImage(OUTPUT_IMAGE&)
limit = cx: If cy < limit Then limit = cy
For y = 0 To DO_CH& - 1
    For x = 0 To DO_CW& - 1
        dx = x - cx + .5: dy = y - cy + .5
        d = Sqr(dx * dx + dy * dy)
        If roundOn = 0 Or d <= limit Then
            a = _Atan2(dy, dx) - spin
            a = a - 6.2831853 * Int(a / 6.2831853) ' 0 .. a whole turn
            part = Int(a / wedge)
            a = a - part * wedge
            If mirror And (part Mod 2) = 1 Then a = wedge - a ' every other wedge the mirror image
            px = mid + d * Cos(a): py = mid + d * Sin(a)
            If px >= 0 And px < side And py >= 0 And py < side Then
                pix = _MemGet(mSrc, mSrc.OFFSET + (py * side + px) * 4, _Unsigned Long)
                _MemPut mOut, mOut.OFFSET + (y * DO_CW& + x) * 4, pix
            End If
        End If
    Next x
Next y
_MemFree mSrc: _MemFree mOut
_FreeImage src

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

SampleFailed:
_Dest _Console: Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1

'' A filled circle, one line per row (each pixel blended once).
Sub DiscAt (x As Single, y As Single, rad As Single, c As _Unsigned Long)
    Dim yy As Long, half As Single
    For yy = -Int(rad) To Int(rad)
        half = Sqr(rad * rad - yy * yy)
        Line (x - half, y + yy)-(x + half, y + yy), c
    Next yy
End Sub

'' A filled ring between radii outer and inner.
Sub RingAt (x As Single, y As Single, outer As Single, inner As Single, c As _Unsigned Long)
    Dim yy As Long, ho As Single, hi As Single
    For yy = -Int(outer) To Int(outer)
        ho = Sqr(outer * outer - yy * yy)
        If Abs(yy) < inner Then
            hi = Sqr(inner * inner - yy * yy)
            Line (x - ho, y + yy)-(x - hi, y + yy), c
            Line (x + hi, y + yy)-(x + ho, y + yy), c
        Else
            Line (x - ho, y + yy)-(x + ho, y + yy), c
        End If
    Next yy
End Sub

'' A filled regular polygon of n corners (3 or 4), turned by turn radians.
Sub NGonAt (x As Single, y As Single, rad As Single, turn As Single, n As Long, c As _Unsigned Long, edge As _Unsigned Long, outline As Long)
    Dim i As Long, xs(4) As Single, ys(4) As Single, minY As Long, maxY As Long, yy As Long
    Dim j As Long, x1 As Single, y1 As Single, x2 As Single, y2 As Single, t As Single
    Dim lo As Single, hi As Single, hits As Long, xc As Single
    For i = 0 To n
        xs(i) = x + rad * Cos(turn + i * 6.2831853 / n): ys(i) = y + rad * Sin(turn + i * 6.2831853 / n)
    Next i
    minY = Int(y - rad): maxY = Int(y + rad) + 1
    For yy = minY To maxY
        ' a convex shape: one span per row, from where the row crosses its sides
        hits = 0: lo = 0: hi = 0
        For j = 0 To n - 1
            x1 = xs(j): y1 = ys(j): x2 = xs(j + 1): y2 = ys(j + 1)
            If (yy + .5 >= y1 And yy + .5 < y2) Or (yy + .5 >= y2 And yy + .5 < y1) Then
                t = (yy + .5 - y1) / (y2 - y1): xc = x1 + t * (x2 - x1)
                If hits = 0 Then
                    lo = xc: hi = xc
                ElseIf xc < lo Then
                    lo = xc
                ElseIf xc > hi Then
                    hi = xc
                End If
                hits = hits + 1
            End If
        Next j
        If hits >= 2 Then Line (lo, yy)-(hi, yy), c
    Next yy
    If outline Then
        For j = 0 To n - 1: Line (xs(j), ys(j))-(xs(j + 1), ys(j + 1)), edge: Next j
    End If
End Sub

'' The colour at k (0 .. 1) of palette pal$, its hue turned hue degrees.
Sub PaletteAt (pal$, k As Single, hue As Single, r As Integer, g As Integer, b As Integer)
    Dim h As Single, s As Single, v As Single
    Select Case pal$
        Case "RAINBOW": h = 360 * k: s = .85: v = 1
        Case "FIRE": h = 55 * k - 10: s = .9: v = .55 + .45 * k
        Case "ICE": h = 180 + 50 * k: s = .25 + .6 * k: v = 1 - .3 * k
        Case "PASTEL": h = 360 * k: s = .35: v = 1
        Case Else: h = 160 + 200 * k: s = .8: v = .7 + .3 * k ' JEWEL: emerald to ruby by way of sapphire
    End Select
    HsvToRgb h + hue, s, v, r, g, b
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
