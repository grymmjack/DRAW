'' ISLAND - a map of an island seen from above: value noise (a few layers of it, each
'' finer than the last) on a hill that falls away to the sea. Its form is ISLAND.html
'' (with ISLAND.css) beside this file: a seed with a NEW ISLAND button, a climate list
'' in groups, sections that fold, a bar that shows the sea level. The values reach the
'' program as DRAW_<NAME>, like any form's.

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

Dim Shared PERM(511) As Integer, NOISEV(255) As Single ' the noise lattice (made from SEED)
Dim Shared LANDC(5) As _Unsigned Long, SEAC(1) As _Unsigned Long, BEACHC As _Unsigned Long
Dim x As Long, y As Long, i As Long, dx As Single, dy As Single, d As Single, n As Single
Dim amp As Single, freq As Single, tot As Single, g As Single, h As Single, k As Single
Dim rr As Single, cell As Single, ca As Single, sa As Single, lx As Single, ly As Single
Dim shade As Single, c As _Unsigned Long, lvl As Long
Dim seed As Long, sea As Single, rough As Single, size As Single, detail As Long
Dim shape$, climate$, contours As Long, levels As Long, shading As Long, light As Single
Dim beaches As Long, clearSea As Long

' the form's values (ISLAND.html, in the LAYER PROPERTIES panel); run by hand, the defaults
seed = DRAW_NUM#("SEED", 7)
shape$ = UCase$(DRAW_IN$("SHAPE", "ROUND"))
size = DRAW_NUM#("SIZE", 70) / 100: If size < .1 Then size = .1
rough = DRAW_NUM#("ROUGH", 50) / 100
detail = DRAW_NUM#("DETAIL", 5): If detail < 1 Then detail = 1
If detail > 8 Then detail = 8
climate$ = UCase$(DRAW_IN$("CLIMATE", "TEMPERATE"))
sea = DRAW_NUM#("SEA", 45) / 100
contours = DRAW_NUM#("CONTOURS", 0)
levels = DRAW_NUM#("LEVELS", 8): If levels < 2 Then levels = 2
shading = DRAW_NUM#("SHADING", -1)
light = DRAW_NUM#("LIGHT", 315) * 3.14159 / 180
beaches = DRAW_NUM#("BEACHES", -1)
clearSea = DRAW_NUM#("CLEARSEA", 0)

MakeLattice seed
ClimateColors climate$

' 1. the height of every pixel: a hill (the shape) plus noise (the roughness)
Dim hgt(DO_CW& - 1, DO_CH& - 1) As Single
rr = size * (DO_CW& + DO_CH&) / 4 ' the island's radius in pixels
cell = (DO_CW& + DO_CH&) / 10 ' the size of the coarsest noise
ca = Cos(.6): sa = Sin(.6)
For y = 0 To DO_CH& - 1
    For x = 0 To DO_CW& - 1
        dx = (x - DO_CW& / 2) / rr: dy = (y - DO_CH& / 2) / rr
        Select Case shape$
            Case "LONG" ' stretched along a slant
                lx = dx * ca + dy * sa: ly = -dx * sa + dy * ca
                d = Sqr(lx * lx * .3 + ly * ly * 2.2)
                g = 1 - d
            Case "ATOLL" ' a ring around a lagoon
                d = Sqr(dx * dx + dy * dy)
                g = 1 - Abs(d - .7) * 3.2
            Case Else ' ROUND
                d = Sqr(dx * dx + dy * dy)
                g = 1 - d
        End Select
        tot = 0: amp = 1: freq = 1 / cell: n = 0
        For i = 1 To detail
            n = n + amp * Noise(x * freq + i * 17.3, y * freq + i * 9.1)
            tot = tot + amp: amp = amp * .5: freq = freq * 2
        Next i
        n = n / tot ' 0..1
        hgt(x, y) = g * .75 + (n - .5) * (.4 + rough * 1.4) + .2
    Next x
Next y

' 2. colour it: the sea under the sea level, the land above it
For y = 0 To DO_CH& - 1
    For x = 0 To DO_CW& - 1
        h = hgt(x, y)
        If h < sea Then
            If clearSea Then
                c = _RGBA32(0, 0, 0, 0) ' the sea shows what is under the layer
            Else
                k = (sea - h) / .35: If k > 1 Then k = 1
                c = Mix~&(SEAC(0), SEAC(1), k) ' shallow to deep
            End If
        Else
            k = (h - sea) / (1.15 - sea): If k > 1 Then k = 1
            If beaches And h - sea < .025 Then
                c = BEACHC
            Else
                c = Ramp~&(k)
            End If
            If shading And x > 0 And y > 0 And x < DO_CW& - 1 And y < DO_CH& - 1 Then
                ' the slope towards the light, lit or shadowed
                shade = ((hgt(x + 1, y) - hgt(x - 1, y)) * Cos(light) + (hgt(x, y + 1) - hgt(x, y - 1)) * Sin(light)) * -.35 * cell ' (x cell: the same at any layer size)
                If shade > .45 Then shade = .45
                If shade < -.45 Then shade = -.45
                c = Bright~&(c, 1 + shade)
            End If
            If contours And x < DO_CW& - 1 And y < DO_CH& - 1 Then
                ' a line where the height crosses into the next band
                lvl = Int(k * levels)
                If lvl <> Int(Band!(hgt(x + 1, y), sea) * levels) Or lvl <> Int(Band!(hgt(x, y + 1), sea) * levels) Then c = Bright~&(c, .6)
            End If
        End If
        PSet (x, y), c
    Next x
Next y

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
LayerFailed:
_Dest _Console ' (the message to the console, not into the picture)
Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

'' The noise lattice for seed: a shuffled table of 0..255 and a value at each point.
'' Its own little random numbers, so the same seed is always the same island.
Sub MakeLattice (seed As Long)
    Dim s As _Unsigned _Integer64, i As Long, j As Long, t As Integer
    s = ((Abs(seed) Mod 1000000) * 2654435761~&& + 12345) And &HFFFFFFFF~&&
    For i = 0 To 255: PERM(i) = i: Next i
    For i = 255 To 1 Step -1
        s = (s * 1664525 + 1013904223) And &HFFFFFFFF~&&
        j = (s \ 256) Mod (i + 1)
        t = PERM(i): PERM(i) = PERM(j): PERM(j) = t
    Next i
    For i = 0 To 255
        s = (s * 1664525 + 1013904223) And &HFFFFFFFF~&&
        NOISEV(i) = (s \ 256) / 16777216
        PERM(i + 256) = PERM(i)
    Next i
End Sub

'' Value noise at (x, y): 0..1, smooth between the lattice points.
Function Noise! (x As Single, y As Single)
    Dim xi As Long, yi As Long, fx As Single, fy As Single
    Dim a As Single, b As Single, c As Single, d As Single
    xi = Int(x): yi = Int(y): fx = x - xi: fy = y - yi
    fx = fx * fx * (3 - 2 * fx): fy = fy * fy * (3 - 2 * fy)
    xi = xi And 255: yi = yi And 255
    a = NOISEV(PERM(PERM(xi) + yi)): b = NOISEV(PERM(PERM(xi + 1) + yi))
    c = NOISEV(PERM(PERM(xi) + yi + 1)): d = NOISEV(PERM(PERM(xi + 1) + yi + 1))
    a = a + (b - a) * fx: c = c + (d - c) * fx
    Noise! = a + (c - a) * fy
End Function

'' How far up the land h is: 0 at the shore, 1 at the top.
Function Band! (h As Single, sea As Single)
    Dim k As Single
    k = (h - sea) / (1.15 - sea)
    If k < 0 Then k = 0
    If k > 1 Then k = 1
    Band! = k
End Function

'' The colours of a climate: the sea (shallow, deep), the beach, the land from the shore up.
Sub ClimateColors (climate$)
    Dim c$, i As Integer
    Select Case climate$
        Case "DESERT": c$ = "3FB8C8 1B5E86 F4E2A8 E8C47A D9A25A C27C45 9C5A38 7A4232 F2D9B8"
        Case "ARCTIC": c$ = "6A8FB0 1C3550 C9D6DE B8C8CC 8FA0A8 6F7C84 DCE8F0 F4FAFF FFFFFF"
        Case "LAVA": c$ = "FFB020 C02008 3A2A28 2A2222 3A3030 4A3A36 2C2424 1C1616 FF6A1A"
        Case "CANDY": c$ = "FF9AD0 B04A9A FFF0C8 9CF0C8 6ED8B0 F4A6E0 C890F0 FFE6F6 FFFFFF"
        Case "TOXIC": c$ = "A8F030 3E6A0A 5A4A6A 6A3E86 54307A 7A5096 3A2050 B070D0 E0FF60"
        Case Else: c$ = "4A90C8 16386E E8DAA0 6AB04A 3E8C34 2E6A2A 7A6A58 9A8C80 F4F4F4" ' TEMPERATE
    End Select
    SEAC(0) = Hex2~&(Mid$(c$, 1, 6)): SEAC(1) = Hex2~&(Mid$(c$, 8, 6))
    BEACHC = Hex2~&(Mid$(c$, 15, 6))
    For i = 0 To 5: LANDC(i) = Hex2~&(Mid$(c$, 22 + i * 7, 6)): Next i
End Sub

'' The land colour at k (0 = the shore, 1 = the top of the island).
Function Ramp~& (k As Single)
    Dim f As Single, i As Integer
    f = k * 5: i = Int(f): If i > 4 Then i = 4
    Ramp~& = Mix~&(LANDC(i), LANDC(i + 1), f - i)
End Function

Function Hex2~& (h$)
    Hex2~& = _RGB32(Val("&H" + Mid$(h$, 1, 2)), Val("&H" + Mid$(h$, 3, 2)), Val("&H" + Mid$(h$, 5, 2)))
End Function

Function Mix~& (a As _Unsigned Long, b As _Unsigned Long, k As Single)
    Mix~& = _RGB32(_Red32(a) + (_Red32(b) - _Red32(a)) * k, _Green32(a) + (_Green32(b) - _Green32(a)) * k, _Blue32(a) + (_Blue32(b) - _Blue32(a)) * k)
End Function

Function Bright~& (c As _Unsigned Long, k As Single)
    Bright~& = _RGB32(_Red32(c) * k, _Green32(c) * k, _Blue32(c) * k)
End Function

'$INCLUDE:'DRAW-LAYER.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER.BM: DRAW_IN$ / DRAW_NUM#)
