'' VAPORWAVE - a 1980s synthwave scene: a sky in sunset (or night) colours with stars,
'' a sun cut by bands, mountains (wireframe or solid), palm trees, a glowing grid floor
'' running to the horizon, chrome lettering and scanlines. Its form is VAPORWAVE.html
'' (with VAPORWAVE.css) beside this file, in four tabs: SKY, LAND, FLOOR and FX.
'' With frames (ANIM), key SCROLL from 0 on the first frame to one step less than
'' the CELL size on the last (CELL 20 over 20 frames: 0 to 19) and the floor rolls
'' toward you, round and round.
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

Dim W As Long, H As Long, hy As Long, x As Long, y As Long, i As Long, k As Long
Dim sky$, stars As Long, seed As Long, sunOn As Long, sunR As Single, sunX As Single, sunY As Single
Dim rise As Single, bands As Long, glow As Long, sunTop~&, sunBot~&, t As Single, a As Single, ph As Single, gap As Single
Dim hills$, peaks As Long, hillH As Single, hillC~&, palms As Long, palmC~&
Dim floorKind$, gridC~&, floorC~&, cell As Single, scroll As Single, lineGlow As Long
Dim scan As Single, msg$, size As Long, msgY As Single, chrome As Long
Dim c1~&, c2~&, c3~&, dx As Single, dy As Single, r As Single

' the form's values (VAPORWAVE.html, in the LAYER PROPERTIES panel); run by hand, the defaults
sky$ = UCase$(DRAW_IN$("SKY", "SUNSET"))
stars = Between#(DRAW_NUM#("STARS", 60), 0, 1000)
seed = DRAW_NUM#("SEED", 1984)
sunOn = (DRAW_NUM#("SUN", -1) <> 0)
sunR = Between#(DRAW_NUM#("SUNSIZE", 30), 5, 90) / 100
sunX = Between#(DRAW_NUM#("SUNX", 50), -50, 150) / 100
rise = Between#(DRAW_NUM#("RISE", 80), 0, 150) / 100
bands = Between#(DRAW_NUM#("BANDS", 6), 0, 24)
glow = (DRAW_NUM#("GLOW", -1) <> 0)
sunTop~& = HexColor~&(DRAW_IN$("SUNTOP", "#FFE04A"), &HFFFFE04A)
sunBot~& = HexColor~&(DRAW_IN$("SUNBOT", "#FF2A8A"), &HFFFF2A8A)
hills$ = UCase$(DRAW_IN$("HILLS", "WIRE"))
peaks = Between#(DRAW_NUM#("PEAKS", 5), 1, 20)
hillH = Between#(DRAW_NUM#("HILLH", 30), 2, 100) / 100
hillC~& = HexColor~&(DRAW_IN$("HILLC", "#2AE8FF"), &HFF2AE8FF)
palms = Between#(DRAW_NUM#("PALMS", 2), 0, 8)
palmC~& = HexColor~&(DRAW_IN$("PALMC", "#12001E"), &HFF12001E)
floorKind$ = UCase$(DRAW_IN$("FLOOR", "GRID"))
gridC~& = HexColor~&(DRAW_IN$("GRIDC", "#FF2BD6"), &HFFFF2BD6)
floorC~& = HexColor~&(DRAW_IN$("FLOORC", "#14002A"), &HFF14002A)
cell = Between#(DRAW_NUM#("CELL", 20), 4, 200)
scroll = DRAW_NUM#("SCROLL", 0)
lineGlow = (DRAW_NUM#("LINEGLOW", -1) <> 0)
scan = Between#(DRAW_NUM#("SCAN", 25), 0, 100) / 100
msg$ = DRAW_IN$("TEXT", "")
size = Between#(DRAW_NUM#("TEXTSIZE", 3), 1, 16)
msgY = Between#(DRAW_NUM#("TEXTY", 18), 0, 100) / 100
chrome = (DRAW_NUM#("CHROME", -1) <> 0)

W = DO_CW&: H = DO_CH&
hy = H * Between#(DRAW_NUM#("HORIZON", 58), 5, 95) / 100

' -- the sky: three colours top to horizon (NONE: see-through) --
Select Case sky$
    Case "NIGHT": c1~& = &HFF02021A: c2~& = &HFF1A0A4A: c3~& = &HFF5A1A7A
    Case "MIAMI": c1~& = &HFF0A2A5A: c2~& = &HFF1AA0B0: c3~& = &HFFFF7AB0
    Case "DUSK": c1~& = &HFF100020: c2~& = &HFF5A0A6A: c3~& = &HFFFF6A3A
    Case "MONO": c1~& = &HFF000000: c2~& = &HFF20002A: c3~& = &HFF8A0A8A
    Case Else: c1~& = &HFF1A0640: c2~& = &HFF8A1A8A: c3~& = &HFFFF8A5A ' SUNSET
End Select
If sky$ <> "NONE" Then
    For y = 0 To hy - 1
        t = y / hy
        If t < .55 Then Line (0, y)-(W - 1, y), Mix~&(c1~&, c2~&, t / .55) Else Line (0, y)-(W - 1, y), Mix~&(c2~&, c3~&, (t - .55) / .45)
    Next y
End If
Randomize Using seed
For i = 1 To stars ' more at the top, fewer toward the horizon
    x = Int(Rnd * W): y = Int(hy * Rnd ^ 1.8)
    a = .35 + .65 * Rnd
    PSet (x, y), _RGBA32(255, 240, 255, 255 * a * (1 - y / hy))
    If Rnd < .08 Then ' a few twinkle: a little cross
        PSet (x - 1, y), _RGBA32(255, 220, 255, 120 * a): PSet (x + 1, y), _RGBA32(255, 220, 255, 120 * a)
        PSet (x, y - 1), _RGBA32(255, 220, 255, 120 * a): PSet (x, y + 1), _RGBA32(255, 220, 255, 120 * a)
    End If
Next i

' -- the sun: a glow, a gradient, bands cut out of its lower half, set into the horizon --
If sunOn Then
    r = H * sunR / 2
    sunX = W * sunX: sunY = hy + r - 2 * r * rise ' (RISE 100%: its bottom on the horizon)
    If glow Then
        For y = _Max(0, sunY - r * 1.8) To _Min(hy - 1, sunY + r * 1.8)
            For x = _Max(0, sunX - r * 1.8) To _Min(W - 1, sunX + r * 1.8)
                dx = x - sunX: dy = y - sunY: t = Sqr(dx * dx + dy * dy) / r
                If t > 1 And t < 1.8 Then
                    a = (1.8 - t) / .8
                    PSet (x, y), _RGBA32(_Red32(sunBot~&), _Green32(sunBot~&), _Blue32(sunBot~&), 110 * a * a)
                End If
            Next x
        Next y
    End If
    For y = _Max(0, sunY - r) To _Min(hy - 1, sunY + r)
        t = (y - (sunY - r)) / (2 * r) ' 0 at the top, 1 at the bottom
        gap = 0
        If bands > 0 And t > .3 Then ' the bands: thin gaps that grow toward the bottom
            ph = (t - .3) / .7 * bands
            ph = ph - Int(ph)
            If ph < .1 + .5 * (t - .3) / .7 Then gap = -1
        End If
        If gap = 0 Then
            dy = y + .5 - sunY: dx = r * r - dy * dy
            If dx > 0 Then
                dx = Sqr(dx)
                Line (sunX - dx, y)-(sunX + dx, y), Mix~&(sunTop~&, sunBot~&, t)
            End If
        End If
    Next y
End If

' -- the mountains: peaks along the horizon, solid or a wireframe --
Dim px(1 To 20) As Single, ph2(1 To 20) As Single, pw(1 To 20) As Single, ridge(0 To W) As Single
If hills$ <> "NONE" Then
    For k = 1 To peaks
        px(k) = W * (k - .5 + (Rnd - .5) * .8) / peaks
        ph2(k) = hy * hillH * (.45 + .55 * Rnd)
        pw(k) = W / peaks * (.8 + .9 * Rnd)
    Next k
    For x = 0 To W
        ridge(x) = 0
        For k = 1 To peaks
            t = ph2(k) * (1 - Abs(x - px(k)) / pw(k))
            If t > ridge(x) Then ridge(x) = t
        Next k
        ridge(x) = ridge(x) * (.94 + .06 * Noise!(x \ 3, k))
    Next x
    For x = 0 To W - 1 ' the mountains in front of the sun
        If ridge(x) > 0 Then
            If hills$ = "SOLID" Then
                For y = hy - ridge(x) To hy - 1
                    t = (hy - y) / (hy * hillH + 1)
                    PSet (x, y), Mix~&(floorC~&, Mix~&(floorC~&, hillC~&, .55), t)
                Next y
            Else
                Line (x, hy - ridge(x))-(x, hy - 1), floorC~&
            End If
        End If
    Next x
    For x = 0 To W - 1 ' the ridge line
        If ridge(x) > 0 Or ridge(x + 1) > 0 Then Line (x, hy - ridge(x))-(x + 1, hy - ridge(x + 1)), hillC~&
    Next x
    If hills$ = "WIRE" Then ' facets: lines from each peak down its sides
        For k = 1 To peaks
            For i = -3 To 3
                x = px(k) + i * pw(k) / 4
                If x >= 0 And x <= W And ph2(k) > 4 Then
                    Line (px(k), hy - ph2(k) * .97)-(x, hy - ridge(_Max(0, _Min(W, x))) * .25), _RGBA32(_Red32(hillC~&), _Green32(hillC~&), _Blue32(hillC~&), 150)
                End If
            Next i
        Next k
    End If
End If

' -- the floor: its colour, then the grid --
For y = hy To H - 1
    t = (y - hy) / (H - hy + 1)
    Line (0, y)-(W - 1, y), Mix~&(Mix~&(floorC~&, gridC~&, .25), floorC~&, t ^ .5) ' (a haze at the horizon)
Next y
If lineGlow Then Floor floorKind$, hy, cell, scroll, _RGBA32(_Red32(gridC~&), _Green32(gridC~&), _Blue32(gridC~&), 70), 3, W, H
Floor floorKind$, hy, cell, scroll, gridC~&, 1, W, H
Line (0, hy)-(W - 1, hy), Mix~&(gridC~&, &HFFFFFFFF, .5) ' the horizon line

' -- palm trees: silhouettes at the sides --
For i = 1 To palms
    If i Mod 2 Then x = W * (.02 + .16 * Rnd) Else x = W * (.82 + .16 * Rnd)
    Palm x, H * (.92 + .1 * Rnd), H * (.3 + .2 * Rnd), _IIf(x < W / 2, 1, -1) * (.15 + .2 * Rnd), palmC~&
Next i

' -- chrome lettering --
If Len(msg$) Then Lettering msg$, size, W / 2, H * msgY, chrome

' -- scanlines --
If scan > 0 Then
    For y = 1 To H - 1 Step 2
        Line (0, y)-(W - 1, y), _RGBA32(0, 0, 0, 160 * scan)
    Next y
End If

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

SampleFailed:
_Dest _Console: Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1

'' The floor below the horizon hy: kind GRID (both ways), RAYS (to the vanishing point),
'' ROWS (across) or DOTS (where they would cross), CELL apart along the bottom edge,
'' rolling toward you as scroll grows; lines lw pixels wide in colour c~&.
Sub Floor (kind$, hy As Long, cell As Single, scroll As Single, c~&, lw As Long, W As Long, H As Long)
    Dim depth As Single, f As Single, k As Long, z As Single, y As Single, lastY As Single, ph As Single, x As Single
    Dim nRows As Long, j As Long, o As Long, vx As Single
    Dim rowY(0 To 4000) As Single
    depth = H - hy: If depth < 2 Then Exit Sub
    f = depth * 2: vx = W / 2
    ph = scroll / cell - Int(scroll / cell)
    lastY = 1E+9
    For k = 0 To 4000 ' the rows across, nearer as scroll grows
        z = (k - ph) * cell
        If f + z > 0 Then
            y = depth * f / (f + z)
            If y < .5 Or lastY - y < 1.6 Then Exit For
            lastY = y: rowY(nRows) = y: nRows = nRows + 1
        End If
    Next k
    If lastY > depth Then lastY = depth
    For o = -(lw - 1) \ 2 To lw \ 2
        If kind$ = "GRID" Or kind$ = "ROWS" Then
            For j = 0 To nRows - 1
                Line (0, hy + rowY(j) + o)-(W - 1, hy + rowY(j) + o), c~&
            Next j
        End If
        If kind$ = "GRID" Or kind$ = "RAYS" Then
            For k = -Int(W * 3 / cell) To Int(W * 3 / cell)
                x = k * cell
                Line (vx + x * lastY / depth + o, hy + lastY)-(vx + x + o, hy + depth), c~&
                Line (vx + o, hy + 1)-(vx + x * lastY / depth + o, hy + lastY), _RGBA32(_Red32(c~&), _Green32(c~&), _Blue32(c~&), _Alpha32(c~&) * .35)
            Next k
        End If
    Next o
    If kind$ = "DOTS" Then
        For j = 0 To nRows - 1
            For k = -Int(W * 3 / cell) To Int(W * 3 / cell)
                x = vx + k * cell * rowY(j) / depth
                If x >= 0 And x < W Then
                    If lw > 1 Then
                        Line (x - 1, hy + rowY(j) - 1)-(x + 1, hy + rowY(j) + 1), c~&, BF
                    Else
                        PSet (x, hy + rowY(j)), c~&
                        If rowY(j) > depth * .4 Then PSet (x + 1, hy + rowY(j)), c~&: PSet (x, hy + rowY(j) + 1), c~&: PSet (x + 1, hy + rowY(j) + 1), c~&
                    End If
                End If
            Next k
        Next j
    End If
End Sub

'' A palm tree: its foot at (bx, by), ht tall, leaning lean (a fraction of its height,
'' + to the right), in colour c~&.
Sub Palm (bx As Single, by As Single, ht As Single, lean As Single, c~&)
    Dim t As Single, x As Single, y As Single, ox As Single, oy As Single, w As Single, k As Long, s As Single, ang As Single, ln As Single
    Dim tx As Single, ty As Single
    ox = bx: oy = by
    For t = 0 To 1 Step .02 ' the trunk: thick at the foot, bending as it goes up
        x = bx + lean * ht * t * t: y = by - ht * t
        w = ht * (.045 - .025 * t)
        Line (x - w, y)-(x + w, y + ht * .02 + 1), c~&, BF
        ox = x: oy = y
    Next t
    tx = ox: ty = oy
    For k = 0 To 8 ' the fronds: arcs out and drooping, with leaves along them
        ang = (-170 + k * 20 + (Rnd - .5) * 14) * _Pi / 180
        ln = ht * (.35 + .15 * Rnd)
        ox = tx: oy = ty
        For s = 0 To 1 Step .04
            x = tx + Cos(ang) * ln * s
            y = ty + Sin(ang) * ln * s * .55 + ln * .55 * s * s
            Line (ox, oy)-(x, y), c~&
            Line (ox, oy + 1)-(x, y + 1), c~&
            If s > .1 Then ' leaves: short strokes hanging off the frond
                Line (x, y)-(x + Cos(ang + 1.9) * ln * .12 * (1 - s), y + ln * .14 * (1 - s) + 2), c~&
                Line (x, y)-(x + Cos(ang - 1.9) * ln * .12 * (1 - s), y + ln * .14 * (1 - s) + 2), c~&
            End If
            ox = x: oy = y
        Next s
    Next k
    Line (tx - ht * .03, ty - ht * .02)-(tx + ht * .03, ty + ht * .02), c~&, BF ' (where they meet)
End Sub

'' msg$ in QB64's 8x16 font, size times as big, centred on (cx, cy): chrome (a sky
'' blue top, a bright line, a sunset bottom) with a magenta edge, else white.
Sub Lettering (msg$, size As Long, cx As Single, cy As Single, chrome As Long)
    Dim img&, big&, tw As Long, th As Long, x As Long, y As Long, t As Single, c~&, oldDest&
    Dim mx As Long, my As Long, dx As Long, dy As Long, near As Long
    oldDest& = _Dest
    tw = Len(msg$) * 8: th = 16
    img& = _NewImage(tw, th, 32)
    _Dest img&: _Font 16
    Cls , _RGBA32(0, 0, 0, 0)
    Color _RGB32(255, 255, 255), _RGBA32(0, 0, 0, 0)
    _PrintString (0, 0), msg$
    big& = _NewImage(tw * size + 2, th * size + 2, 32)
    _Dest big&: Cls , _RGBA32(0, 0, 0, 0)
    _PutImage (1, 1)-(tw * size, th * size), img&, big&
    _Dest oldDest&
    _Source big&
    mx = cx - (tw * size + 2) / 2: my = cy - (th * size + 2) / 2
    For y = 0 To th * size + 1
        t = (y - 1) / (th * size)
        If chrome Then
            If t < .5 Then
                c~& = Mix~&(&HFF2A6AD0, &HFFE6F6FF, t / .5)
            ElseIf t < .56 Then
                c~& = &HFFFFFFFF
            Else
                c~& = Mix~&(&HFF4A1A08, &HFFFFB050, (t - .56) / .44)
            End If
        Else
            c~& = &HFFFFFFFF
        End If
        For x = 0 To tw * size + 1
            If mx + x >= 0 And my + y >= 0 And mx + x < _Width(oldDest&) And my + y < _Height(oldDest&) Then
                If _Alpha32(Point(x, y)) > 0 Then
                    PSet (mx + x, my + y), c~&
                ElseIf chrome Then ' the edge: a pixel beside the letters
                    near = 0
                    For dy = -1 To 1
                        For dx = -1 To 1
                            If x + dx >= 0 And y + dy >= 0 And x + dx <= tw * size + 1 And y + dy <= th * size + 1 Then
                                If _Alpha32(Point(x + dx, y + dy)) > 0 Then near = -1
                            End If
                        Next dx
                    Next dy
                    If near Then PSet (mx + x, my + y), &HFFFF2BD6
                End If
            End If
        Next x
    Next y
    _Source oldDest&
    _FreeImage img&: _FreeImage big&
End Sub

'' The colour between a~& (t = 0) and b~& (t = 1).
Function Mix~& (a~&, b~&, t As Single)
    Dim u As Single
    u = t: If u < 0 Then u = 0 Else If u > 1 Then u = 1
    Mix~& = _RGBA32(_Red32(a~&) + (_Red32(b~&) - _Red32(a~&)) * u, _Green32(a~&) + (_Green32(b~&) - _Green32(a~&)) * u, _Blue32(a~&) + (_Blue32(b~&) - _Blue32(a~&)) * u, _Alpha32(a~&) + (_Alpha32(b~&) - _Alpha32(a~&)) * u)
End Function

'' A number from 0 to 1 for (x, y): always the same there.
Function Noise! (x As Long, y As Long)
    Dim t As Double
    t = Sin(x * 12.9898# + y * 78.233#) * 43758.5453#
    Noise! = t - Int(t)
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

'$INCLUDE:'DRAW-LAYER.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER.BM: DRAW_IN$ / DRAW_NUM#)
