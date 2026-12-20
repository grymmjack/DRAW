'' BANNER - big pixel lettering: your message in QB64's own 8x16 (or 8x8) font, each
'' font pixel drawn as a block, with an outline, a drop shadow, a wave, a slant and a
'' choice of fills. Its form is BANNER.html (with BANNER.css) beside this file; the
'' values reach the program as DRAW_<NAME>. The message may have several lines.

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

Const MAXLINES = 32
Dim Shared fh As Long, stride As Long, sty$, ink As _Unsigned Long, ink2 As _Unsigned Long
Dim msg$, sizeOpt$, align$, fontOpt$, shadow As Long, outline As Long, wave As Long, italic As Long, bold As Long
Dim waveH As Long, spacing As Long, backdrop As Long, edge As _Unsigned Long, paper As _Unsigned Long
Dim lines$(1 To MAXLINES), nLines As Long, maxLen As Long, t$, c$, i As Long, j As Long, k As Long
Dim adv As Long, gw As Long, gh As Long, lw As Long, lx As Long, x As Long, y As Long, glyph As Long
Dim pad As Long, sh As Long, slant As Long, cellsW As Long, cellsH As Long, s As Long, ox As Long, oy As Long
Dim px As Long, py As Long, r As Long, cc As _Unsigned Long, n As Long, dot As Long

' the form's values (BANNER.html, in the LAYER PROPERTIES panel); run by hand, the defaults
msg$ = DRAW_IN$("MESSAGE", "HELLO" + Chr$(10) + "WORLD")
sizeOpt$ = UCase$(DRAW_IN$("SIZE", "FIT"))
fontOpt$ = UCase$(DRAW_IN$("FONT", "8X16"))
align$ = UCase$(DRAW_IN$("ALIGN", "CENTER"))
sty$ = UCase$(DRAW_IN$("STYLE", "GRADIENT"))
ink = HexColor~&(DRAW_IN$("INK", "#ffcc00"), _RGB32(255, 204, 0))
ink2 = HexColor~&(DRAW_IN$("INK2", "#ff3300"), _RGB32(255, 51, 0))
edge = HexColor~&(DRAW_IN$("EDGE", "#200830"), _RGB32(32, 8, 48))
shadow = DRAW_NUM#("SHADOW", -1)
outline = DRAW_NUM#("OUTLINE", -1)
wave = DRAW_NUM#("WAVE", 0)
waveH = DRAW_NUM#("WAVEH", 2): If waveH < 0 Then waveH = 0
If waveH > 16 Then waveH = 16
italic = DRAW_NUM#("ITALIC", 0)
bold = DRAW_NUM#("BOLD", 0)
spacing = DRAW_NUM#("SPACING", 0): If spacing < 0 Then spacing = 0
If spacing > 16 Then spacing = 16
backdrop = DRAW_NUM#("BACKDROP", 0)
paper = HexColor~&(DRAW_IN$("PAPER", "#102040"), _RGB32(16, 32, 64))
If wave = 0 Then waveH = 0
If sty$ = "LED" Then outline = 0 ' (an LED board has no outline: the dark dots are its ground)

If backdrop Then Line (0, 0)-(DO_CW& - 1, DO_CH& - 1), paper, BF

' the message as lines: a new line may come as LF, CR LF or CR; a tab is a space, and a
' character the 8-bit font does not have (UTF-8: more than one byte) is a "?"
t$ = ""
For i = 1 To Len(msg$)
    k = Asc(msg$, i)
    If k = 13 Then
        t$ = t$ + Chr$(10): If i < Len(msg$) Then If Asc(msg$, i + 1) = 10 Then i = i + 1
    ElseIf k = 10 Then
        t$ = t$ + Chr$(10)
    ElseIf k < 32 Then
        t$ = t$ + " "
    ElseIf k >= &HC0 Then
        t$ = t$ + "?"
    ElseIf k < 128 Then
        t$ = t$ + Chr$(k)
    End If ' (a UTF-8 continuation byte, &H80-&HBF, is dropped)
Next i
nLines = 1: lines$(1) = ""
For i = 1 To Len(t$)
    c$ = Mid$(t$, i, 1)
    If c$ = Chr$(10) Then
        If nLines = MAXLINES Then Exit For
        nLines = nLines + 1: lines$(nLines) = ""
    Else
        lines$(nLines) = lines$(nLines) + c$
    End If
Next i
Do While nLines > 1 And Len(_Trim$(lines$(nLines))) = 0: nLines = nLines - 1: Loop ' (no empty lines at the end)
maxLen = 0
For i = 1 To nLines
    If Len(lines$(i)) > maxLen Then maxLen = Len(lines$(i))
Next i
If maxLen = 0 Then GoTo done

' the lettering as a grid of font pixels: m(x, y) = 1 where the ink is
If fontOpt$ = "8X8" Then fh = 8 Else fh = 16
stride = fh + 2 ' (2 font pixels between lines)
adv = 8 + spacing - (bold <> 0) ' (a bold letter is a font pixel wider)
gw = maxLen * adv + 1: gh = nLines * stride
ReDim m(-1 To gw + 1, -1 To gh + 1) As _Byte
glyph = _NewImage(8, fh, 32)
_Dest glyph: _Font fh
Color _RGB32(255, 255, 255), _RGBA32(0, 0, 0, 0)
_Source glyph
For i = 1 To nLines
    lw = Len(lines$(i)) * adv - spacing
    Select Case align$
        Case "LEFT": lx = 0
        Case "RIGHT": lx = gw - 1 - lw
        Case Else: lx = (gw - 1 - lw) \ 2
    End Select
    For j = 1 To Len(lines$(i))
        Cls , _RGBA32(0, 0, 0, 0)
        _PrintString (0, 0), Mid$(lines$(i), j, 1)
        For y = 0 To fh - 1
            For x = 0 To 7
                If _Alpha32(Point(x, y)) > 0 Then
                    m(lx + (j - 1) * adv + x, (i - 1) * stride + y) = 1
                    If bold Then m(lx + (j - 1) * adv + x + 1, (i - 1) * stride + y) = 1
                End If
            Next x
        Next y
    Next j
Next i
_Dest OUTPUT_IMAGE&: _Source OUTPUT_IMAGE&
_FreeImage glyph

' the size: room round the grid for the outline, the shadow, the wave and the slant
If shadow Then sh = fh \ 8 Else sh = 0 ' (the shadow's drop, in font pixels)
pad = 1 + sh
If italic Then slant = (fh - 1) \ 4 Else slant = 0
cellsW = gw + slant + 2 * pad
cellsH = gh + 2 * waveH + 2 * pad
If sizeOpt$ = "FIT" Then
    s = DO_CW& \ cellsW: If DO_CH& \ cellsH < s Then s = DO_CH& \ cellsH
Else
    s = Val(sizeOpt$) ' (2X, 3X ...)
End If
If s < 1 Then s = 1
Select Case align$
    Case "LEFT": ox = pad * s
    Case "RIGHT": ox = DO_CW& - (cellsW - pad) * s
    Case Else: ox = (DO_CW& - cellsW * s) \ 2 + pad * s
End Select
oy = (DO_CH& - cellsH * s) \ 2 + (pad + waveH) * s

' 1. the shadow, under the letters and their outline
If shadow Then
    For y = -1 To gh
        For x = -1 To gw
            If m(x, y) Or (outline <> 0 And Near%(m(), x, y)) Then
                CellAt x, y, ox, oy, s, wave, waveH, italic, px, py
                Line (px + sh * s, py + sh * s)-Step(s - 1, s - 1), _RGBA32(0, 0, 0, 140), BF
            End If
        Next x
    Next y
End If
' 2. the outline: the font pixels next to the ink
If outline Then
    For y = -1 To gh
        For x = -1 To gw
            If m(x, y) = 0 And Near%(m(), x, y) Then
                CellAt x, y, ox, oy, s, wave, waveH, italic, px, py
                Line (px, py)-Step(s - 1, s - 1), edge, BF
            End If
        Next x
    Next y
End If
' 3. the ink (an LED board lights its dots; the dark ones fill each line's box)
dot = s: If (sty$ = "LED" Or sty$ = "BLOCKS") And s >= 3 Then dot = s - 1
For y = 0 To gh - 1
    r = y Mod stride
    If r >= fh Then _Continue
    For x = 0 To gw - 1
        If m(x, y) Then
            cc = InkAt~&(x, r)
        ElseIf sty$ = "LED" Then
            cc = _RGBA32(_Red32(ink), _Green32(ink), _Blue32(ink), 48)
        Else
            _Continue
        End If
        CellAt x, y, ox, oy, s, wave, waveH, italic, px, py
        If sty$ = "LED" And s >= 5 Then
            For n = 0 To dot - 1 ' a round dot
                k = Abs(2 * n - (dot - 1)) \ 2
                k = k * k \ ((dot + 1) \ 2) ' (how far in this row starts)
                Line (px + k, py + n)-(px + dot - 1 - k, py + n), cc
            Next n
        Else
            Line (px, py)-Step(dot - 1, dot - 1), cc, BF
            If sty$ = "BLOCKS" And s >= 4 And m(x, y) <> 0 Then Line (px, py)-Step(dot - 1, 0), Mix~&(cc, _RGB32(255, 255, 255), .45)
        End If
    Next x
Next y

done:
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0

SampleFailed:
_Dest _Console: Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

'' Where font pixel (x, y) lands on the layer: whole font pixels, so it stays crisp -
'' the wave lifts each column, the slant pushes each row of a line along.
Sub CellAt (x As Long, y As Long, ox As Long, oy As Long, s As Long, wave As Long, waveH As Long, italic As Long, px As Long, py As Long)
    Dim r As Long, dx As Long, dy As Long
    If italic Then
        r = y Mod stride: If r < 0 Then r = 0
        If r >= fh Then r = fh - 1
        dx = (fh - 1 - r) \ 4
    End If
    If wave Then dy = Int(Sin(x * 6.2832 / 24) * waveH + .5)
    px = ox + (x + dx) * s
    py = oy + (y + dy) * s
End Sub

'' TRUE when a neighbour of (x, y) (the 8 round it) has ink
Function Near% (m() As _Byte, x As Long, y As Long)
    Dim a As Long, b As Long
    For b = y - 1 To y + 1
        If b < LBound(m, 2) Or b > UBound(m, 2) Then _Continue
        For a = x - 1 To x + 1
            If a < LBound(m, 1) Or a > UBound(m, 1) Then _Continue
            If m(a, b) Then Near% = -1: Exit Function
        Next a
    Next b
End Function

'' The ink's colour at font column x, row r of its line (0 = the top), by STYLE.
Function InkAt~& (x As Long, r As Long)
    Dim t As Single, rr As Integer, gg As Integer, bb As Integer
    t = r / (fh - 1)
    Select Case sty$
        Case "GRADIENT": InkAt~& = Mix~&(ink, ink2, t)
        Case "STRIPES": If (r \ (fh \ 8)) Mod 2 Then InkAt~& = ink2 Else InkAt~& = ink
        Case "RAINBOW": HsvToRgb x * 8, .75, 1, rr, gg, bb: InkAt~& = _RGB32(rr, gg, bb)
        Case "CHROME" ' a bright sky over a sharp horizon, the ground under it
            If t < .5 Then
                InkAt~& = Mix~&(_RGB32(255, 255, 255), ink2, t * 1.6)
            ElseIf r = fh \ 2 Then
                InkAt~& = Mix~&(ink2, _RGB32(0, 0, 0), .55)
            Else
                InkAt~& = Mix~&(ink, _RGB32(255, 255, 255), (t - .5) * 1.2)
            End If
        Case Else: InkAt~& = ink ' SOLID, BLOCKS, LED
    End Select
End Function

'' #RRGGBB (or RRGGBB, or #RGB) as a colour; dflt when it is not one.
Function HexColor~& (t$, dflt As _Unsigned Long)
    Dim h$, i As Integer
    h$ = UCase$(_Trim$(t$))
    If Left$(h$, 1) = "#" Then h$ = Mid$(h$, 2)
    If Len(h$) = 3 Then h$ = String$(2, Mid$(h$, 1, 1)) + String$(2, Mid$(h$, 2, 1)) + String$(2, Mid$(h$, 3, 1))
    HexColor~& = dflt
    If Len(h$) <> 6 Then Exit Function
    For i = 1 To 6
        If InStr("0123456789ABCDEF", Mid$(h$, i, 1)) = 0 Then Exit Function
    Next i
    HexColor~& = _RGB32(Val("&H" + Mid$(h$, 1, 2)), Val("&H" + Mid$(h$, 3, 2)), Val("&H" + Mid$(h$, 5, 2)))
End Function

'' a to b, by t (0 = a, 1 = b)
Function Mix~& (a As _Unsigned Long, b As _Unsigned Long, t As Single)
    Dim f As Single
    f = t: If f < 0 Then f = 0
    If f > 1 Then f = 1
    Mix~& = _RGB32(_Red32(a) + (_Red32(b) - _Red32(a)) * f, _Green32(a) + (_Green32(b) - _Green32(a)) * f, _Blue32(a) + (_Blue32(b) - _Blue32(a)) * f)
End Function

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
