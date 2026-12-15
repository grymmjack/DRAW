'' CITY - a city skyline: a row of far towers in the haze, a row of near ones with their
'' windows, antennas, a billboard with your own words on the tallest roof, and a sky for
'' the time of day. Its form is CITY.html (with CITY.css) beside this file; the values
'' reach the program as DRAW_<NAME>. Change SEED (or click NEW CITY) for another city.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
$Console:Only
Dim OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = Command$(1): If OUTPUT$ = "" Then OUTPUT$ = "OUTPUT.PNG"
DO_CW& = Val(Command$(2)): If DO_CW& < 1 Then DO_CW& = 320
DO_CH& = Val(Command$(3)): If DO_CH& < 1 Then DO_CH& = 200
OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
_Dest OUTPUT_IMAGE&
Cls , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
On Error GoTo SampleFailed ' (an error ends the run with a message, never a dialog)

Const MAXB = 60
Dim Shared u As Long, groundY As Long, tod$, sty$, seed As Long
Dim Shared cw As Long, ch As Long, outImg As Long ' (the SUBs' copies of the layer's size and image)
cw = DO_CW&: ch = DO_CH&: outImg = OUTPUT_IMAGE&
Dim Shared As _Unsigned Long skyTop, skyMid, skyLow
Dim bx(1 To 2, 1 To MAXB) As Single, bw(1 To 2, 1 To MAXB) As Single, bh(1 To 2, 1 To MAXB) As Single
Dim bKind(1 To 2, 1 To MAXB) As Integer, bTop(1 To 2, 1 To MAXB) As Integer, bAnt(1 To 2, 1 To MAXB) As Single
Dim Shared nB As Long
Dim tall As Single, lit As Long, lights As Single, antennas As Long
Dim stars As Long, sky As Long, water As Long, signTxt$
Dim row As Integer, i As Integer, cellW As Single, best As Integer, k As Single

' the form's values (CITY.html, in the LAYER PROPERTIES panel); run by hand, the defaults
tod$ = UCase$(DRAW_IN$("TIME", "DUSK"))
sky = DRAW_NUM#("SKY", -1)
stars = DRAW_NUM#("STARS", -1)
water = DRAW_NUM#("WATER", 0)
sty$ = UCase$(DRAW_IN$("STYLE", "MODERN"))
nB = DRAW_NUM#("BUILDINGS", 14): If nB < 1 Then nB = 1
If nB > MAXB Then nB = MAXB
tall = DRAW_NUM#("HEIGHT", 60) / 100: If tall < .05 Then tall = .05
If tall > 1 Then tall = 1
seed = DRAW_NUM#("SEED", 1)
lit = DRAW_NUM#("LIT", -1)
lights = DRAW_NUM#("LIGHTS", 35) / 100
antennas = DRAW_NUM#("ANTENNAS", -1)
signTxt$ = Left$(DRAW_IN$("SIGN", "DRAW"), 16)

u = DO_CH& \ 200: If u < 1 Then u = 1 ' one "city pixel": windows, posts, lights
groundY = DO_CH&: If water Then groundY = Int(DO_CH& * .72) ' the waterline

SkyColors
If sky Then DrawSky stars

' the city: two rows, the far one first. Each building takes the same number of RND
' calls, so BUILDINGS and HEIGHT change the city but STYLE and TIME never do.
Randomize Using seed
cellW = DO_CW& / nB
For row = 1 To 2
    For i = 1 To nB
        If row = 1 Then
            bx(row, i) = (i - .5 + (Rnd - .5) * .4) * cellW
            bw(row, i) = cellW * (1.2 + Rnd * .4)
            bh(row, i) = groundY * (.1 + tall * (.45 + Rnd * .45))
        Else
            bx(row, i) = (i - .5 + (Rnd - .5) * .5) * cellW
            bw(row, i) = cellW * (.55 + Rnd * .45)
            bh(row, i) = groundY * (.04 + tall * (.2 + Rnd * .75))
        End If
        bKind(row, i) = Int(Rnd * 4)
        bTop(row, i) = Int(Rnd * 3) ' 0 flat, 1 stepped / pitched, 2 a ledge
        k = Rnd: If k < .45 Then bAnt(row, i) = .06 + Rnd * .1 Else bAnt(row, i) = 0: k = Rnd
        If bw(row, i) < 4 * u Then bw(row, i) = 4 * u
        If bh(row, i) > groundY - 2 * u Then bh(row, i) = groundY - 2 * u
    Next i
Next row

' the billboard goes on the tallest near building in the middle of the layer
best = 0
If Len(_Trim$(signTxt$)) Then
    For i = 1 To nB
        If bx(2, i) > DO_CW& * .2 And bx(2, i) < DO_CW& * .8 Then
            If best = 0 Then
                best = i
            ElseIf bh(2, i) > bh(2, best) Then
                best = i
            End If
        End If
    Next i
    If best = 0 Then best = (nB + 1) \ 2
    bTop(2, best) = 0: bAnt(2, best) = 0 ' a flat roof for it
End If

For row = 1 To 2
    For i = 1 To nB
        DrawBuilding row, i, bx(row, i), bw(row, i), bh(row, i), bKind(row, i), bTop(row, i), bAnt(row, i) * groundY * -(antennas <> 0), lit, lights
    Next i
Next row
If best Then DrawBillboard signTxt$, bx(2, best), groundY - bh(2, best)
If water Then DrawWater

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0

SampleFailed:
_Dest _Console: Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

'' The sky's three colours (top, middle, the horizon) for the time of day and style.
Sub SkyColors
    Select Case tod$
        Case "DAY": skyTop = _RGB32(70, 140, 225): skyMid = _RGB32(125, 185, 240): skyLow = _RGB32(205, 230, 250)
        Case "NIGHT": skyTop = _RGB32(4, 6, 22): skyMid = _RGB32(14, 20, 52): skyLow = _RGB32(38, 48, 92)
        Case Else: skyTop = _RGB32(35, 30, 85): skyMid = _RGB32(185, 80, 120): skyLow = _RGB32(255, 178, 92) ' DUSK
    End Select
    If sty$ = "NEON" And tod$ <> "DAY" Then ' a purple glow over a neon town
        skyTop = Mix~&(skyTop, _RGB32(30, 0, 60), .5): skyMid = Mix~&(skyMid, _RGB32(120, 20, 140), .5): skyLow = Mix~&(skyLow, _RGB32(230, 60, 160), .45)
    End If
End Sub

'' The sky down to the waterline in dithered bands, the sun or the moon, the stars.
Sub DrawSky (stars As Long)
    Dim x As Long, y As Long, t As Single, band As Long, c As _Unsigned Long, sx As Single, sy As Single, sr As Single
    Dim dx As Single, dy As Single, n As Long, j As Long, bands As Long
    bands = 14
    For y = 0 To groundY - 1
        For x = 0 To cw - 1
            t = y / groundY * bands + ((x + y * 2) Mod 4) / 4 - .375 ' a 4-step ordered dither between bands
            band = Int(t): If band < 0 Then band = 0
            If band > bands Then band = bands
            t = band / bands
            If t < .55 Then c = Mix~&(skyTop, skyMid, t / .55) Else c = Mix~&(skyMid, skyLow, (t - .55) / .45)
            PSet (x, y), c
        Next x
    Next y
    Select Case tod$
        Case "DAY"
            sx = cw * .8: sy = groundY * .2: sr = groundY * .07 + u
            Disc sx, sy, sr + 2 * u, Mix~&(skyMid, _RGB32(255, 250, 220), .5)
            Disc sx, sy, sr, _RGB32(255, 248, 210)
        Case "NIGHT"
            sx = cw * .8: sy = groundY * .2: sr = groundY * .06 + u
            For y = -sr To sr ' a crescent: in one disc, out of another
                For x = -sr To sr
                    dx = x + sr * .45: dy = y - sr * .25
                    If x * x + y * y <= sr * sr And dx * dx + dy * dy > sr * sr * .8 Then PSet (sx + x, sy + y), _RGB32(240, 235, 205)
                Next x
            Next y
        Case Else ' DUSK: a big low sun with gaps across it
            sx = cw * .3: sy = groundY * .5: sr = groundY * .18
            For y = -sr To sr
                If y < sr * .1 Or ((y + sr) \ (2 * u)) Mod 3 <> 0 Then
                    dx = sr * sr - y * y: If dx < 0 Then dx = 0 Else dx = Sqr(dx)
                    Line (sx - dx, sy + y)-(sx + dx, sy + y), Mix~&(_RGB32(255, 235, 140), _RGB32(255, 110, 90), (y + sr) / (2 * sr))
                End If
            Next y
    End Select
    If tod$ = "NIGHT" And stars <> 0 Then
        Randomize Using seed * 3 + 12345 ' (its own stream: the stars stay put when the city changes)
        n = cw * groundY \ 220
        For j = 1 To n
            x = Rnd * cw: y = Rnd * groundY * .8: t = Rnd
            c = Mix~&(skyTop, _RGB32(255, 255, 240), .35 + t * .65)
            If t > .93 Then ' a bright one: a small cross
                Line (x - u, y)-(x + u, y), c: Line (x, y - u)-(x, y + u), c
            Else
                PSet (x, y), c
            End If
        Next j
    End If
End Sub

'' One building: row 1 is far (hazy, only a few lights), row 2 near (every window).
Sub DrawBuilding (row As Integer, i As Integer, cx As Single, w As Single, h As Single, kind As Integer, top As Integer, antH As Single, lit As Long, lights As Single)
    Dim x1 As Long, x2 As Long, yT As Long, body As _Unsigned Long, dark As _Unsigned Long, warm As _Unsigned Long
    Dim c As _Unsigned Long, roofC As _Unsigned Long, trim As _Unsigned Long
    Dim sw As Long, sh As Long, wx As Long, wy As Long, ww As Long, wh As Long, gx As Long, gy As Long
    Dim r1 As Single, r2 As Single, yy As Long, half As Single, rh As Long, ax As Long, ay As Long

    x1 = Int(cx - w / 2): x2 = x1 + Int(w) - 1: yT = groundY - Int(h)
    If row = 1 And i = 1 Then x1 = 0 ' (the far row reaches both edges: no gap down to the ground)
    If row = 1 And i = nB Then x2 = cw - 1
    Select Case sty$
        Case "OLD TOWN"
            body = Pick~&(kind, _RGB32(128, 64, 48), _RGB32(150, 98, 66), _RGB32(110, 88, 76), _RGB32(160, 128, 94))
            dark = _RGB32(52, 42, 40): warm = _RGB32(255, 196, 100): roofC = _RGB32(96, 38, 32)
            ww = 2 * u: wh = 3 * u: gx = 3 * u: gy = 3 * u
        Case "NEON"
            body = Pick~&(kind, _RGB32(26, 22, 44), _RGB32(36, 26, 56), _RGB32(20, 28, 48), _RGB32(44, 30, 60))
            dark = _RGB32(14, 12, 26): warm = Pick~&(kind, _RGB32(255, 60, 200), _RGB32(60, 240, 255), _RGB32(255, 230, 80), _RGB32(140, 255, 120))
            ww = 2 * u: wh = u: gx = u: gy = 2 * u
        Case Else ' MODERN
            body = Pick~&(kind, _RGB32(62, 72, 92), _RGB32(84, 94, 116), _RGB32(52, 62, 82), _RGB32(98, 104, 124))
            dark = _RGB32(34, 40, 56): warm = _RGB32(255, 222, 130)
            ww = 2 * u: wh = 2 * u: gx = u: gy = 2 * u
    End Select
    trim = warm
    Select Case tod$ ' light: the day shows the colours, dusk and night dim them
        Case "DAY": If sty$ <> "OLD TOWN" Then dark = Mix~&(_RGB32(120, 150, 185), body, .3)
            warm = Mix~&(dark, warm, .3)
            If sty$ = "NEON" Then body = Mix~&(body, _RGB32(120, 120, 140), .45)
        Case "NIGHT": body = Mix~&(body, _RGB32(6, 8, 20), .55): roofC = Mix~&(roofC, _RGB32(6, 8, 20), .55)
        Case Else: body = Mix~&(body, _RGB32(70, 40, 80), .35): roofC = Mix~&(roofC, _RGB32(70, 40, 80), .35)
    End Select
    If row = 1 Then ' far: the haze takes most of the colour
        Select Case tod$
            Case "DAY": body = Mix~&(body, skyLow, .45)
            Case "NIGHT": body = Mix~&(body, skyLow, .25)
            Case Else: body = Mix~&(body, Mix~&(skyMid, skyTop, .3), .5)
        End Select
        roofC = body: dark = body
        warm = Mix~&(warm, body, .35)
    End If

    ' the top first (it sits on the body's roof line), then the body over it
    If top = 1 And sty$ = "OLD TOWN" And row = 2 Then ' a pitched roof
        rh = (x2 - x1) \ 3
        For yy = 0 To rh
            half = (x2 - x1 + 2 * u) / 2 * (1 - yy / (rh + 1))
            Line (cx - half, yT - yy)-(cx + half, yT - yy), roofC
        Next yy
        yT = yT - rh \ 2 ' (an antenna stands on the roof's ridge)
    ElseIf top = 1 Then ' a narrower storey on top
        sw = (x2 - x1) * .55: sh = h * .12 + u
        Line (cx - sw / 2, yT - sh)-(cx + sw / 2, yT), body, BF
        If row = 2 Then Line (cx + sw / 2 - u + 1, yT - sh)-(cx + sw / 2, yT), Mix~&(body, _RGB32(0, 0, 0), .3), BF
        yT = yT - sh
    End If
    If antH > 0 Then
        ax = cx: ay = yT - antH
        Line (ax, yT)-(ax + u - 1, ay), Mix~&(body, _RGB32(0, 0, 0), .2), BF
        If sty$ = "OLD TOWN" Then Line (ax - 2 * u, ay + u)-(ax + 3 * u - 1, ay + 2 * u - 1), Mix~&(body, _RGB32(0, 0, 0), .2), BF
        If tod$ <> "DAY" Then c = _RGB32(255, 40, 40) Else c = _RGB32(150, 40, 40)
        Line (ax, ay - u)-(ax + u - 1, ay), c, BF
    End If
    yT = groundY - Int(h)
    Line (x1, yT)-(x2, groundY - 1), body, BF
    If top = 2 Then Line (x1 - u, yT)-(x2 + u, yT + u - 1), Mix~&(body, _RGB32(255, 255, 255), .15), BF ' a ledge
    If row = 2 Then Line (x2 - u + 1, yT)-(x2, groundY - 1), Mix~&(body, _RGB32(0, 0, 0), .3), BF ' the shaded side
    If sty$ = "NEON" And row = 2 And tod$ <> "DAY" Then ' neon trim along the roof
        Line (x1, yT)-(x2, yT + u - 1), trim, BF
        If kind Mod 2 Then Line (x1, yT)-(x1 + u - 1, groundY - 1), Mix~&(trim, body, .3), BF
    End If

    ' the windows: one RND per window, every time, so LIGHTS only moves the threshold
    Randomize Using seed * 97 + i * 13 + row * 7919
    If row = 1 Then ww = u: wh = u: gx = 2 * u: gy = 3 * u
    For wy = yT + 3 * u To groundY - wh - 2 * u Step wh + gy
        For wx = x1 + 2 * u To x2 - ww - 2 * u Step ww + gx
            r1 = Rnd: r2 = Rnd
            If lit <> 0 And r1 < lights Then
                c = warm
                If sty$ = "NEON" Then c = Pick~&(Int(r2 * 4), _RGB32(255, 60, 200), _RGB32(60, 240, 255), _RGB32(255, 230, 80), warm)
                If tod$ = "DAY" Then c = Mix~&(dark, c, .3)
                If row = 1 Then c = Mix~&(c, body, .35)
            ElseIf row = 1 Then
                _Continue ' far: dark windows are not seen
            Else
                c = dark
            End If
            Line (wx, wy)-(wx + ww - 1, wy + wh - 1), c, BF
        Next wx
    Next wy
End Sub

'' The billboard: the text in the 8x8 font, scaled up whole pixels, on a board on posts.
Sub DrawBillboard (t$, cx As Single, roofY As Long)
    Dim s As Long, tw As Long, bwid As Long, bhgt As Long, x1 As Long, y1 As Long, img As Long, oldDest As Long
    Dim x As Long, y As Long, board As _Unsigned Long, ink As _Unsigned Long, frame As _Unsigned Long, glow As _Unsigned Long
    s = u
    tw = Len(t$) * 8 * s: bwid = tw + 6 * s: bhgt = 8 * s + 6 * s
    x1 = cx - bwid / 2
    If x1 + bwid > cw Then x1 = cw - bwid
    If x1 < 0 Then x1 = 0
    y1 = roofY - 4 * u - bhgt
    If y1 < u Then y1 = u ' (no room above the roof: the sign hangs on the wall)
    Select Case sty$
        Case "NEON": board = _RGB32(12, 10, 24): frame = _RGB32(255, 60, 200): ink = _RGB32(80, 250, 255): glow = _RGB32(20, 90, 130)
        Case "OLD TOWN": board = _RGB32(230, 214, 170): frame = _RGB32(110, 60, 40): ink = _RGB32(130, 30, 30): glow = board
        Case Else: board = _RGB32(238, 238, 228): frame = _RGB32(60, 62, 74): ink = _RGB32(30, 60, 140): glow = board
    End Select
    If tod$ = "NIGHT" And sty$ <> "NEON" Then board = Mix~&(board, _RGB32(255, 240, 180), .3) ' lit from below
    If tod$ = "DAY" And sty$ = "NEON" Then frame = Mix~&(frame, board, .4): ink = Mix~&(ink, board, .3)
    ' the posts, the frame, the board
    Line (x1 + bwid \ 4, y1 + bhgt)-(x1 + bwid \ 4 + u - 1, roofY - 1), frame, BF
    Line (x1 + bwid * 3 \ 4, y1 + bhgt)-(x1 + bwid * 3 \ 4 + u - 1, roofY - 1), frame, BF
    Line (x1, y1)-(x1 + bwid - 1, y1 + bhgt - 1), frame, BF
    Line (x1 + s, y1 + s)-(x1 + bwid - 1 - s, y1 + bhgt - 1 - s), board, BF
    ' the text: printed small, then each of its pixels drawn as an s x s block
    oldDest = _Dest
    img = _NewImage(Len(t$) * 8, 8, 32)
    _Dest img: _Font 8: Cls , _RGBA32(0, 0, 0, 0)
    Color _RGB32(255, 255, 255), _RGBA32(0, 0, 0, 0)
    _PrintString (0, 0), t$
    _Dest oldDest: _Source img
    For y = 0 To 7
        For x = 0 To Len(t$) * 8 - 1
            If _Alpha32(Point(x, y)) > 0 Then
                If glow <> board Then Line (x1 + 3 * s + x * s + u, y1 + 3 * s + y * s + u)-Step(s - 1, s - 1), glow, BF
                Line (x1 + 3 * s + x * s, y1 + 3 * s + y * s)-Step(s - 1, s - 1), ink, BF
            End If
        Next x
    Next y
    _Source outImg
    _FreeImage img
End Sub

'' Water under the waterline: the city upside down, darker, its rows rippled sideways.
Sub DrawWater
    Dim x As Long, y As Long, d As Long, sy As Long, ofs As Long, c As _Unsigned Long, wc As _Unsigned Long, depth As Long
    Select Case tod$
        Case "DAY": wc = _RGB32(40, 90, 140)
        Case "NIGHT": wc = _RGB32(6, 10, 30)
        Case Else: wc = _RGB32(60, 40, 80)
    End Select
    depth = ch - groundY
    _Source outImg
    For y = groundY To ch - 1
        d = y - groundY
        sy = groundY - 1 - d * 1.2: If sy < 0 Then sy = 0
        ofs = Int(Sin(d * 1.3 + seed) * (u + d * 3 * u / depth))
        For x = 0 To cw - 1
            c = Point((x + ofs + cw) Mod cw, sy)
            If _Alpha32(c) = 0 Then _Continue ' (no sky: the water shows only the city)
            PSet (x, y), Mix~&(c, wc, .45 + .4 * d / depth)
        Next x
    Next y
    Line (0, groundY)-(cw - 1, groundY + u - 1), Mix~&(skyLow, _RGB32(255, 255, 255), .3), BF ' the shore light
End Sub

Sub Disc (x As Single, y As Single, r As Single, c As _Unsigned Long)
    Dim j As Long, dx As Single
    For j = -r To r
        dx = r * r - j * j: If dx < 0 Then dx = 0 Else dx = Sqr(dx)
        Line (x - dx, y + j)-(x + dx, y + j), c
    Next j
End Sub

'' a to b, by t (0 = a, 1 = b); the alpha is a's.
Function Mix~& (a As _Unsigned Long, b As _Unsigned Long, t As Single)
    Dim f As Single
    f = t: If f < 0 Then f = 0
    If f > 1 Then f = 1
    Mix~& = _RGBA32(_Red32(a) + (_Red32(b) - _Red32(a)) * f, _Green32(a) + (_Green32(b) - _Green32(a)) * f, _Blue32(a) + (_Blue32(b) - _Blue32(a)) * f, _Alpha32(a))
End Function

'' one of four colours, by n (0-3)
Function Pick~& (n As Integer, a As _Unsigned Long, b As _Unsigned Long, c As _Unsigned Long, d As _Unsigned Long)
    Select Case n
        Case 0: Pick~& = a
        Case 1: Pick~& = b
        Case 2: Pick~& = c
        Case Else: Pick~& = d
    End Select
End Function

'$INCLUDE:'DRAW-LAYER.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER.BM: DRAW_IN$ / DRAW_NUM#)
