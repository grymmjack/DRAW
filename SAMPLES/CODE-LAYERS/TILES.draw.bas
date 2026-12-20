'' TILES - Truchet tiles: a grid of square tiles, each one the same picture turned or
'' flipped at random, and the turns join up into arcs, mazes and patchwork. Its form is
'' TILES.html (with TILES.css) beside this file: the PATTERN choices are pictures, the
'' small PNGs in TILES-IMAGES/ (made by this program, at 24 x 24 with an 8 px tile).
'' SEED picks the turns, so the same values always give the same picture.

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

Dim x As Long, y As Long, tx As Long, ty As Long, u As Single, v As Single, uu As Single, vv As Single
Dim d As Single, d2 As Single, cov As Single, half As Single, flip As Integer, flipV As Integer
Dim bgR As Integer, bgG As Integer, bgB As Integer, r1 As Integer, g1 As Integer, b1 As Integer
Dim r2 As Integer, g2 As Integer, b2 As Integer, ir As Integer, ig As Integer, ib As Integer
Dim nx As Long, ny As Long, ox As Long, oy As Long, x1 As Long, x2 As Long, y1 As Long, y2 As Long, reach As Single
Dim pat$, ts As Long, lw As Single, bias As Single, seed As Long, pal$, two As Long, showGrid As Long, seeThru As Long

' the form's values (TILES.html, in the LAYER PROPERTIES panel); run by hand, the defaults
pat$ = UCase$(DRAW_IN$("PATTERN", "ARCS"))
ts = Between#(DRAW_NUM#("TILE", 16), 2, 1024)
lw = Between#(DRAW_NUM#("LINE", 3), 1, 1024)
bias = Between#(DRAW_NUM#("BIAS", 50), 0, 100) / 100
seed = Between#(DRAW_NUM#("SEED", 1), -999999, 999999) ' (a number typed in the box can be anything)
pal$ = UCase$(DRAW_IN$("COLORS", "INK"))
two = (DRAW_NUM#("TWO", -1) <> 0)
showGrid = (DRAW_NUM#("GRID", 0) <> 0)
seeThru = (DRAW_NUM#("CLEAR", 0) <> 0)

' the palette: a paper colour and two inks
Select Case pal$
    Case "CANDY": SetRGB bgR, bgG, bgB, 255, 244, 248: SetRGB r1, g1, b1, 236, 80, 140: SetRGB r2, g2, b2, 50, 170, 185
    Case "NEON": SetRGB bgR, bgG, bgB, 16, 12, 30: SetRGB r1, g1, b1, 0, 235, 215: SetRGB r2, g2, b2, 255, 60, 200
    Case "EMBER": SetRGB bgR, bgG, bgB, 42, 20, 14: SetRGB r1, g1, b1, 255, 150, 40: SetRGB r2, g2, b2, 215, 55, 30
    Case "MONO": SetRGB bgR, bgG, bgB, 250, 250, 250: SetRGB r1, g1, b1, 20, 20, 20: SetRGB r2, g2, b2, 120, 120, 120
    Case Else: SetRGB bgR, bgG, bgB, 240, 230, 205: SetRGB r1, g1, b1, 28, 40, 85: SetRGB r2, g2, b2, 180, 60, 45 ' INK
End Select

' each tile's turns, worked out once: BIAS is the share of tiles turned the first way
Dim cols As Long, rows As Long
cols = DO_CW& \ ts + 1: rows = DO_CH& \ ts + 1
Dim tFlip(-1 To cols, -1 To rows) As Integer, tFlipV(-1 To cols, -1 To rows) As Integer
Dim tInk2(-1 To cols, -1 To rows) As Integer
For ty = -1 To rows
    For tx = -1 To cols
        tFlip(tx, ty) = (Hash#(tx, ty, seed) < bias)
        tFlipV(tx, ty) = (Hash#(tx + 101, ty + 57, seed) < .5)
        tInk2(tx, ty) = two And (Hash#(tx + 7, ty + 211, seed) >= .5) ' TWO COLORS: the second ink
    Next tx
Next ty

half = ts / 2
For y = 0 To DO_CH& - 1
    ty = y \ ts: v = y - ty * ts + .5
    For x = 0 To DO_CW& - 1
        tx = x \ ts: u = x - tx * ts + .5
        flip = tFlip(tx, ty): flipV = tFlipV(tx, ty)
        uu = u: If flip Then uu = ts - u
        vv = v: If flipV Then vv = ts - v
        ox = tx: oy = ty ' the tile whose picture this pixel is part of
        Select Case pat$
            Case "MAZE" ' one diagonal per tile: the 10 PRINT maze (the tiles around it
                ' too, so the lines join round the corners - only those the pen could reach)
                d = ts: reach = lw / 2 + 1
                y1 = ty: y2 = ty: If v < reach Then y1 = ty - 1
                If ts - v < reach Then y2 = ty + 1
                x1 = tx: x2 = tx: If u < reach Then x1 = tx - 1
                If ts - u < reach Then x2 = tx + 1
                For ny = y1 To y2
                    For nx = x1 To x2
                        d2 = MazeDist!(x + .5, y + .5, nx, ny, ts, tFlip(nx, ny))
                        If d2 < d Then d = d2: ox = nx: oy = ny
                    Next nx
                Next ny
                cov = lw / 2 - d + .5
            Case "BARS" ' a bar across the middle, one way or the other
                If flip Then d = Abs(v - half) Else d = Abs(u - half)
                cov = lw / 2 - d + .5
            Case "TRIS" ' half the tile filled, cut corner to corner
                cov = vv - uu + .5
            Case "PIES" ' a quarter of a circle in one corner
                cov = ts - Sqr(uu * uu + vv * vv) + .5
            Case "DOTS" ' a big dot or a small one
                d = Sqr((u - half) ^ 2 + (v - half) ^ 2)
                If flip Then cov = ts * .4 - d + .5 Else cov = ts * .18 - d + .5
            Case Else ' ARCS: two quarter circles joining the middles of the sides
                d = Abs(Sqr(uu * uu + v * v) - half)
                d2 = Abs(Sqr((ts - uu) ^ 2 + (ts - v) ^ 2) - half)
                If d2 < d Then d = d2
                cov = lw / 2 - d + .5
        End Select
        If cov < 0 Then cov = 0 Else If cov > 1 Then cov = 1
        ' the ink: the first one, or the second for some tiles (TWO COLORS)
        If tInk2(ox, oy) Then ir = r2: ig = g2: ib = b2 Else ir = r1: ig = g1: ib = b1
        If showGrid Then
            If x Mod ts = 0 Or y Mod ts = 0 Then ' the grid: a thin line between tiles
                If cov < .35 Then cov = .35
            End If
        End If
        If seeThru Then ' no paper: what is under the layer shows between the lines
            If cov > 0 Then PSet (x, y), _RGBA32(ir, ig, ib, 255 * cov)
        Else
            PSet (x, y), _RGB32(bgR + (ir - bgR) * cov, bgG + (ig - bgG) * cov, bgB + (ib - bgB) * cov)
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

'' v, kept from lo to hi (a value typed in can be anything).
Function Between# (v As Double, lo As Double, hi As Double)
    Between# = v: If v < lo Then Between# = lo Else If v > hi Then Between# = hi
End Function

'' A number from 0 to 1 for tile (a, b) and seed c: always the same for the same three.
Function Hash# (a As Long, b As Long, c As Long)
    Dim t As Double
    t = Sin(a * 12.9898# + b * 78.233# + c * 37.719#) * 43758.5453#
    Hash# = t - Int(t)
End Function

'' How far (px, py) is from the diagonal of tile (tx, ty): \ or, flipped, /.
Function MazeDist! (px As Single, py As Single, tx As Long, ty As Long, ts As Long, flip As Integer)
    Dim ax As Single, ay As Single, dx As Single, dy As Single, t As Single
    ax = tx * ts: ay = ty * ts: dx = ts: dy = ts
    If flip Then ax = ax + ts: dx = -ts
    t = ((px - ax) * dx + (py - ay) * dy) / (2 * ts * ts)
    If t < 0 Then t = 0 Else If t > 1 Then t = 1
    MazeDist! = Sqr((px - ax - t * dx) ^ 2 + (py - ay - t * dy) ^ 2)
End Function

Sub SetRGB (r As Integer, g As Integer, b As Integer, rv As Integer, gv As Integer, bv As Integer)
    r = rv: g = gv: b = bv
End Sub

'$INCLUDE:'DRAW-LAYER.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER.BM: DRAW_IN$ / DRAW_NUM#)
