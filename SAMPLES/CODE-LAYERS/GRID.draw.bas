'' GRID - a grid of any kind, to draw on or to draw with: SQUARE, GRAPH paper (minor and
'' major lines), DOTs, BRICK, ISOMETRIC (true 30 degrees or pixel art's 2:1), TRIANGLE,
'' HEX, POLAR (rings and spokes), PERSPECTIVE (a floor running to a vanishing point - and
'' a ceiling, for a tunnel) and LOG paper. Its form is GRID.html (with GRID.css) beside
'' this file. SHIFT X / Y move the grid: key them over frames and it scrolls (a
'' PERSPECTIVE floor rolls toward you).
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

' what every SUB draws with (set once from the form)
Dim Shared GX0 As Single, GY0 As Single, GCA As Single, GSA As Single ' grid space -> the layer: origin, turn
Dim Shared GW As Single, GMINOR~&, GMAJOR~&, GFAR As Single ' line width, colours, how far lines reach

Dim kind$, cell As Single, aspect As Single, major As Long, angle As Single, offX As Single, offY As Single
Dim op As Single, bgOn As Long, bgC~&, lineC~&, majC~&, d As Single
Dim i As Long, j As Long, k As Long, m As Long, x As Single, y As Single, r As Single, t As Single
Dim cw As Single, ch As Single, theta As Single, kmin As Long, kmax As Long

' the form's values (GRID.html, in the LAYER PROPERTIES panel); run by hand, the defaults
kind$ = UCase$(DRAW_IN$("KIND", "GRAPH"))
cell = Between#(DRAW_NUM#("CELL", 16), 4, 512)
aspect = Between#(DRAW_NUM#("ASPECT", 100), 10, 1000) / 100
GW = Between#(DRAW_NUM#("WIDTH", 1), 1, 16)
op = Between#(DRAW_NUM#("OPACITY", 100), 0, 100) / 100
major = Between#(DRAW_NUM#("MAJOR", 4), 0, 64)
angle = Between#(DRAW_NUM#("ANGLE", 0), -3600, 3600) ' (a number typed in the box can be anything)
offX = DRAW_NUM#("OFFX", 0): offY = DRAW_NUM#("OFFY", 0)
bgOn = (DRAW_NUM#("BGON", 0) <> 0)
bgC~& = HexColor~&(DRAW_IN$("BG", "#101828"), &HFF101828)
lineC~& = HexColor~&(DRAW_IN$("COLOR", "#4A6890"), &HFF4A6890)
majC~& = HexColor~&(DRAW_IN$("MAJORC", "#8CB4E6"), &HFF8CB4E6)

If bgOn Then Line (0, 0)-(DO_CW& - 1, DO_CH& - 1), bgC~&, BF
If kind$ = "GRAPH" Then ' graph paper: the minor lines fainter, the major ones heavier
    GMINOR~& = Ink~&(lineC~&, op * .55, bgOn, bgC~&)
Else
    GMINOR~& = Ink~&(lineC~&, op, bgOn, bgC~&)
End If
GMAJOR~& = Ink~&(majC~&, op, bgOn, bgC~&)
_DontBlend ' (the colours are worked out: a pixel two lines cross is not darker)

GCA = Cos(angle * _Pi / 180): GSA = Sin(angle * _Pi / 180)
GX0 = DO_CW& / 2: GY0 = DO_CH& / 2
GFAR = Sqr(DO_CW& * DO_CW& + DO_CH& * DO_CH&) / 2 + cell * 2
cw = cell: ch = cell * aspect

Select Case kind$
    Case "SQUARE", "GRAPH"
        Family 90, cw, offX, offY, major, kind$ = "GRAPH" ' the lines down, then across
        Family 0, ch, offX, offY, major, kind$ = "GRAPH"

    Case "DOT" ' a dot where the lines of a square grid would cross
        d = Between#(DRAW_NUM#("DOT", 2), 1, 32)
        kmin = Int((-GFAR - offX) / cw) - 1: kmax = Int((GFAR - offX) / cw) + 1
        For i = kmin To kmax
            For j = Int((-GFAR - offY) / ch) - 1 To Int((GFAR - offY) / ch) + 1
                If major > 0 And Wrap&(i, major) = 0 And Wrap&(j, major) = 0 Then
                    Dot i * cw + offX, j * ch + offY, d + 1, GMAJOR~&
                Else
                    Dot i * cw + offX, j * ch + offY, d, GMINOR~&
                End If
            Next j
        Next i

    Case "BRICK" ' rows of bricks CELL wide, every other row half a brick along
        ch = cell * aspect / 2
        Family 0, ch, offX, offY, 0, 0
        For j = Int((-GFAR - offY) / ch) - 1 To Int((GFAR - offY) / ch) + 1
            y = j * ch + offY
            t = offX + _IIf(Wrap&(j, 2), cw / 2, 0)
            For i = Int((-GFAR - t) / cw) - 1 To Int((GFAR - t) / cw) + 1
                x = i * cw + t
                GLine x, y, x, y + ch, GMINOR~&
            Next i
        Next j

    Case "ISOMETRIC" ' diamonds CELL wide: true 30 degrees, or pixel art's 2 across 1 up
        If DRAW_NUM#("PIXEL", -1) <> 0 Then theta = _Atan2(1, 2) * 180 / _Pi Else theta = 30
        Family theta, cw * Sin(theta * _Pi / 180), offX, offY, major, 0
        Family 180 - theta, cw * Sin(theta * _Pi / 180), offX, offY, major, 0
        If DRAW_NUM#("VERTS", 0) <> 0 Then Family 90, cw / 2, offX, offY, major * 2, 0 ' (through the corners)

    Case "TRIANGLE" ' three sets of lines 60 degrees apart: triangles CELL a side
        For k = 0 To 2
            Family k * 60, cell * Sin(_Pi / 3), offX, offY, major, 0
        Next k

    Case "HEX" ' a honeycomb, each hexagon CELL across its corners
        r = cell / 2
        For i = Int((-GFAR - offX) / (1.5 * r)) - 1 To Int((GFAR - offX) / (1.5 * r)) + 1
            For j = Int((-GFAR - offY) / (Sqr(3) * r)) - 2 To Int((GFAR - offY) / (Sqr(3) * r)) + 2
                x = i * 1.5 * r + offX
                y = j * Sqr(3) * r + _IIf(Wrap&(i, 2), Sqr(3) * r / 2, 0) + offY
                For m = 0 To 2 ' three edges each: the next hexagons draw the other three
                    GLine x + r * Cos(m * _Pi / 3), y + r * Sin(m * _Pi / 3), x + r * Cos((m + 1) * _Pi / 3), y + r * Sin((m + 1) * _Pi / 3), GMINOR~&
                Next m
            Next j
        Next i

    Case "POLAR" ' rings CELL apart round CENTER X / Y, and SPOKES lines out from it
        GX0 = DO_CW& * Between#(DRAW_NUM#("CX", 50), -100, 200) / 100
        GY0 = DO_CH& * Between#(DRAW_NUM#("CY", 50), -100, 200) / 100
        GFAR = Sqr(DO_CW& ^ 2 + DO_CH& ^ 2) + Abs(GX0) + Abs(GY0)
        t = offX - cell * Int(offX / cell) ' (SHIFT X: the rings grow outward)
        k = 0
        For r = t To GFAR Step cell
            If r > 0 Then Ring r, _IIf(major > 0 And Wrap&(k - Int(offX / cell), major) = 0, GMAJOR~&, GMINOR~&)
            k = k + 1
        Next r
        m = Between#(DRAW_NUM#("SPOKES", 12), 0, 360)
        For i = 0 To m - 1
            t = (i * 360 / m + offY) * _Pi / 180 ' (SHIFT Y: the spokes turn)
            GLine 0, 0, GFAR * Cos(t), GFAR * Sin(t), _IIf(major > 0 And Wrap&(i, major) = 0, GMAJOR~&, GMINOR~&)
        Next i

    Case "PERSPECTIVE" ' a floor to the HORIZON: lines to the vanishing point, lines across
        Perspective cell, offX, offY, major, DRAW_NUM#("HORIZON", 40), DRAW_NUM#("VX", 50), DRAW_NUM#("CEILING", 0) <> 0, DRAW_NUM#("FADE", -1) <> 0, lineC~&, majC~&, op, bgOn, bgC~&

    Case "LOG" ' log paper: DECADES of 1 to 10 each way, the 1s major
        m = Between#(DRAW_NUM#("DECADES", 2), 1, 6)
        cw = DO_CW& / m: ch = DO_CH& / m
        For k = -1 To m
            For i = 1 To 9
                x = (k + Log(i) / Log(10)) * cw - DO_CW& / 2 + offX
                y = DO_CH& / 2 - (k + Log(i) / Log(10)) * ch + offY
                GLine x, -GFAR, x, GFAR, _IIf(i = 1, GMAJOR~&, GMINOR~&)
                GLine -GFAR, y, GFAR, y, _IIf(i = 1, GMAJOR~&, GMINOR~&)
            Next i
        Next k
End Select

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

SampleFailed:
_Dest _Console: Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1

'' A set of parallel lines across the layer at theta degrees (grid space), sp apart,
'' moved by (ox, oy): every major-th one (0: none) in the major colour. heavy: the
'' major lines a pixel wider (graph paper).
Sub Family (theta As Single, sp As Single, ox As Single, oy As Single, major As Long, heavy As Long)
    Dim nx As Single, ny As Single, dx As Single, dy As Single, s As Single, k As Long, p As Single, w As Single
    If sp < 1 Then Exit Sub
    dx = Cos(theta * _Pi / 180): dy = Sin(theta * _Pi / 180)
    nx = -dy: ny = dx
    s = ox * nx + oy * ny ' (the move, across the lines)
    w = GW
    For k = Int((-GFAR - s) / sp) - 1 To Int((GFAR - s) / sp) + 1
        p = k * sp + s
        If major > 0 And Wrap&(k, major) = 0 Then
            If heavy Then GW = w + 1
            GLine nx * p - dx * GFAR, ny * p - dy * GFAR, nx * p + dx * GFAR, ny * p + dy * GFAR, GMAJOR~&
            GW = w
        Else
            GLine nx * p - dx * GFAR, ny * p - dy * GFAR, nx * p + dx * GFAR, ny * p + dy * GFAR, GMINOR~&
        End If
    Next k
End Sub

'' A line in grid space (turned by ANGLE round the origin GX0, GY0), GW pixels wide.
Sub GLine (x1 As Single, y1 As Single, x2 As Single, y2 As Single, c~&)
    WideLine GX0 + x1 * GCA - y1 * GSA, GY0 + x1 * GSA + y1 * GCA, GX0 + x2 * GCA - y2 * GSA, GY0 + x2 * GSA + y2 * GCA, c~&
End Sub

'' A line on the layer, GW pixels wide (lines side by side, half a pixel apart).
Sub WideLine (x1 As Single, y1 As Single, x2 As Single, y2 As Single, c~&)
    Dim nx As Single, ny As Single, l As Single, o As Single
    If GW <= 1 Then Line (x1, y1)-(x2, y2), c~&: Exit Sub
    l = Sqr((x2 - x1) ^ 2 + (y2 - y1) ^ 2): If l = 0 Then Exit Sub
    nx = -(y2 - y1) / l: ny = (x2 - x1) / l
    For o = -(GW - 1) / 2 To (GW - 1) / 2 Step .5
        Line (x1 + nx * o, y1 + ny * o)-(x2 + nx * o, y2 + ny * o), c~&
    Next o
End Sub

'' A round dot d pixels across at (x, y) in grid space.
Sub Dot (x As Single, y As Single, d As Single, c~&)
    Dim sx As Single, sy As Single, r As Single, yy As Long, hw As Single
    sx = GX0 + x * GCA - y * GSA: sy = GY0 + x * GSA + y * GCA
    If sx < -d Or sy < -d Or sx > _Width + d Or sy > _Height + d Then Exit Sub
    If d <= 2 Then Line (Int(sx), Int(sy))-(Int(sx) + d - 1, Int(sy) + d - 1), c~&, BF: Exit Sub
    r = d / 2
    For yy = Int(sy - r) To Int(sy + r)
        hw = r * r - (yy + .5 - sy) ^ 2
        If hw >= 0 Then
            hw = Sqr(hw)
            If Int(sx + hw - .5) >= Int(sx - hw + .5) Then Line (Int(sx - hw + .5), yy)-(Int(sx + hw - .5), yy), c~&
        End If
    Next yy
End Sub

'' A ring of radius r round the origin, GW pixels wide.
Sub Ring (r As Single, c~&)
    Dim o As Single
    For o = -(GW - 1) / 2 To (GW - 1) / 2 Step .5
        If r + o > 0 Then Circle (GX0, GY0), r + o, c~&
    Next o
End Sub

'' The PERSPECTIVE floor: the horizon hz% of the way down, the vanishing point vx% across;
'' lines CELL apart where the floor meets the bottom, run to the vanishing point; lines
'' across coming nearer as SHIFT Y grows (key it: the floor rolls). ceiling: the same
'' upside down above the horizon. fade: lines fainter toward the horizon.
Sub Perspective (cell As Single, ox As Single, oy As Single, major As Long, hz As Double, vxp As Double, ceiling As Long, fade As Long, lc~&, mc~&, op As Single, bgOn As Long, bgC~&)
    Dim hy As Single, vx As Single, depth As Single, k As Long, x As Single, y As Single, z As Single, ph As Single, a As Single, lastY As Single
    Dim c~&, side As Long, kmin As Long, kmax As Long, f As Single, piece As Long
    hy = _Height * Between#(hz, 0, 100) / 100: vx = _Width * Between#(vxp, -100, 200) / 100
    depth = _Height - hy: If depth < 2 Then depth = 2
    f = depth * 2 ' (how deep the floor looks)
    For side = 0 To _IIf(ceiling, 1, 0)
        ' the lines across: one each CELL of depth, nearer as SHIFT Y grows
        ph = oy / cell - Int(oy / cell)
        lastY = 1E+9
        For k = 0 To 4000
            z = (k - ph) * cell ' (how far in)
            If f + z > 0 Then
                y = depth * f / (f + z)
                If y < .5 Or lastY - y < 1.6 Then Exit For ' (closer than that they are a solid band)
                lastY = y
                a = 1: If fade Then a = (y / depth) ^ .6
                c~& = _IIf(major > 0 And Wrap&(k - Int(oy / cell), major) = 0, Ink~&(mc~&, op * a, bgOn, bgC~&), Ink~&(lc~&, op * a, bgOn, bgC~&))
                If side = 0 Then Line (0, hy + y)-(_Width - 1, hy + y), c~& Else Line (0, hy - y)-(_Width - 1, hy - y), c~&
            End If
        Next k
        If lastY > depth Then lastY = depth
        ' the lines to the vanishing point, CELL apart along the bottom edge; past the
        ' farthest line across in pieces, each fainter (fade), to the horizon
        kmin = Int((-_Width * 3 - ox) / cell): kmax = Int((_Width * 3 - ox) / cell) + 1
        For k = kmin To kmax
            x = k * cell + ox ' (from the vanishing point, along the bottom)
            For piece = 0 To 4 ' 0: the bottom to the farthest line across; 1-4 on to the horizon
                If piece = 0 Then y = depth: z = lastY Else y = lastY * (5 - piece) / 4: z = lastY * (4 - piece) / 4
                a = 1: If fade Then a = (y / depth) ^ .6
                c~& = _IIf(major > 0 And Wrap&(k, major) = 0, Ink~&(mc~&, op * a, bgOn, bgC~&), Ink~&(lc~&, op * a, bgOn, bgC~&))
                If side = 0 Then
                    Line (vx + x * z / depth, hy + z)-(vx + x * y / depth, hy + y), c~&
                Else
                    Line (vx + x * z / depth, hy - z)-(vx + x * y / depth, hy - y), c~&
                End If
            Next piece
        Next k
    Next side
End Sub

'' Colour c~& at opacity a (0..1): over the background colour when there is one,
'' else see-through.
Function Ink~& (c~&, a As Single, bgOn As Long, bgC~&)
    If bgOn Then
        Ink~& = _RGB32(_Red32(bgC~&) + (_Red32(c~&) - _Red32(bgC~&)) * a, _Green32(bgC~&) + (_Green32(c~&) - _Green32(bgC~&)) * a, _Blue32(bgC~&) + (_Blue32(c~&) - _Blue32(bgC~&)) * a)
    Else
        Ink~& = _RGBA32(_Red32(c~&), _Green32(c~&), _Blue32(c~&), 255 * a)
    End If
End Function

'' a MOD m, from 0 to m - 1 for negative a too.
Function Wrap& (a As Long, m As Long)
    Wrap& = a - m * Int(a / m)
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
