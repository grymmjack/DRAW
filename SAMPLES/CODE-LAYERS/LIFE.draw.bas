'' LIFE - Conway's Game of Life (and its cousins) run for some generations from a random
'' start, then drawn as cells. Its form is LIFE.html (with LIFE.css) beside this file: a
'' dropdown with groups of rules, a number box with buttons that change it, a radio group,
'' a switch, a toggle button, a progress bar. The values reach the program as DRAW_<NAME>.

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

Dim seed As Long, rule$, gens As Long, density As Single, patch As Single, cell As Long, wrap As Long
Dim coloring$, hue As Single, gridOn As Long, ghosts As Long
Dim cols As Long, rows As Long, x As Long, y As Long, i As Long, n As Long, gen As Long
Dim x0 As Long, y0 As Long, x1 As Long, y1 As Long, sz As Long, k As Single, alive As Long
Dim r As Integer, g As Integer, b As Integer, c As _Unsigned Long

' the form's values (LIFE.html, in the LAYER PROPERTIES panel); run by hand, the defaults
seed = DRAW_NUM#("SEED", 1)
rule$ = UCase$(DRAW_IN$("RULE", "B3/S23"))
gens = DRAW_NUM#("GENERATIONS", 60): If gens < 0 Then gens = 0
If gens > 300 Then gens = 300 ' (a cap: the layer runs again on every change)
density = DRAW_NUM#("DENSITY", 35) / 100
patch = DRAW_NUM#("PATCH", 60) / 100
cell = DRAW_NUM#("CELL", 4): If cell < 2 Then cell = 2
wrap = DRAW_NUM#("WRAP", -1)
coloring$ = UCase$(DRAW_IN$("COLOR", "AGE"))
hue = DRAW_NUM#("HUE", 120)
gridOn = DRAW_NUM#("GRID", -1)
ghosts = DRAW_NUM#("GHOSTS", 0)

' the rule: Bxx/Syy - a dead cell with a B count of live neighbours is born, a live one
' with an S count stays alive
Dim born(8) As Long, stay(8) As Long, part$
part$ = ""
For i = 1 To Len(rule$)
    Select Case Mid$(rule$, i, 1)
        Case "B", "S": part$ = Mid$(rule$, i, 1)
        Case "0" To "8"
            n = Val(Mid$(rule$, i, 1))
            If part$ = "B" Then born(n) = 1
            If part$ = "S" Then stay(n) = 1
    End Select
Next i

' the grid, one cell wider all round: the border holds the far side's cells when WRAP is on
cols = DO_CW& \ cell: If cols < 1 Then cols = 1
rows = DO_CH& \ cell: If rows < 1 Then rows = 1
Dim now(cols + 1, rows + 1) As _Byte, nxt(cols + 1, rows + 1) As _Byte
Dim age(cols, rows) As Long, heat(cols, rows) As Long

' the start: a random patch in the middle (PATCH of the grid each way), DENSITY of it alive
Randomize Using seed
x0 = 1 + Int(cols * (1 - patch) / 2): x1 = cols - Int(cols * (1 - patch) / 2)
y0 = 1 + Int(rows * (1 - patch) / 2): y1 = rows - Int(rows * (1 - patch) / 2)
For y = 1 To rows
    For x = 1 To cols
        k = Rnd ' (one number per cell, inside the patch or not: PATCH keeps the same cells)
        If x >= x0 And x <= x1 And y >= y0 And y <= y1 And k < density Then now(x, y) = 1: age(x, y) = 1: heat(x, y) = 1
    Next x
Next y

$Checking:Off
' (no array checks in the busy loop: every index in it is inside the grid)
For gen = 1 To gens
    If wrap Then
        For y = 1 To rows: now(0, y) = now(cols, y): now(cols + 1, y) = now(1, y): Next y
        For x = 0 To cols + 1: now(x, 0) = now(x, rows): now(x, rows + 1) = now(x, 1): Next x
    End If
    For y = 1 To rows
        For x = 1 To cols
            n = now(x - 1, y - 1) + now(x, y - 1) + now(x + 1, y - 1) + now(x - 1, y) + now(x + 1, y) + now(x - 1, y + 1) + now(x, y + 1) + now(x + 1, y + 1)
            If now(x, y) Then nxt(x, y) = stay(n) Else nxt(x, y) = born(n)
        Next x
    Next y
    For y = 1 To rows
        For x = 1 To cols
            alive = nxt(x, y): now(x, y) = alive
            If alive Then age(x, y) = age(x, y) + 1: heat(x, y) = heat(x, y) + 1 Else age(x, y) = 0
        Next x
    Next y
Next gen
$Checking:On

' draw: each cell a square, with a one-pixel gap when GRID is on and the cells are big enough
sz = cell: If gridOn And cell >= 3 Then sz = cell - 1
x0 = (DO_CW& - cols * cell) \ 2: y0 = (DO_CH& - rows * cell) \ 2 ' (the grid centred on the layer)
For y = 1 To rows
    For x = 1 To cols
        c = 0
        If coloring$ = "HEAT" Then
            ' how much of the run each cell was alive: cold blue through red and yellow to white
            If heat(x, y) Then
                k = heat(x, y) / (gens + 1)
                HsvToRgb hue + 120 - 180 * Sqr(k), 1 - .7 * k * k, .35 + .65 * Sqr(k), r, g, b
                c = _RGB32(r, g, b)
            End If
        ElseIf now(x, y) Then
            If coloring$ = "AGE" Then
                ' newborn cells light, old ones deep: an age of 20 is the darkest
                k = (age(x, y) - 1) / 20: If k > 1 Then k = 1
                HsvToRgb hue + 50 * k, .25 + .75 * k, 1 - .45 * k, r, g, b
            Else
                HsvToRgb hue, .8, 1, r, g, b ' FLAT
            End If
            c = _RGB32(r, g, b)
        ElseIf ghosts And heat(x, y) > 0 Then
            HsvToRgb hue, .6, .6, r, g, b ' a cell that lived once, faint
            c = _RGBA32(r, g, b, 70)
        End If
        If c Then Line (x0 + (x - 1) * cell, y0 + (y - 1) * cell)-Step(sz - 1, sz - 1), c, BF
    Next x
Next y

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

SampleFailed:
_Dest _Console: Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1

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
