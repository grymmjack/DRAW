'' PLASMA - a classic sine plasma. Its colours move on every 2 seconds
'' (REFRESH EVERY 2), so leave it visible and watch it flow.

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

Dim x As Long, y As Long, v As Single, t As Single, cx As Single, cy As Single
Dim sc As Single, r As Integer, g As Integer, b As Integer
t = Timer / 2
cx = DO_CW& / 2: cy = DO_CH& / 2
sc = 320 / DO_CW& ' (the same waves on any canvas size)
If DO_CH& * 1.6 < DO_CW& Then sc = 200 / DO_CH&
For y = 0 To DO_CH& - 1
    For x = 0 To DO_CW& - 1
        v = Sin(x * sc / 16 + t) + Sin(y * sc / 11 - t * .7) + Sin((x + y) * sc / 23 + t * 1.3)
        v = v + Sin(Sqr((x - cx) ^ 2 + (y - cy) ^ 2) * sc / 9 - t)
        r = 128 + 127 * Sin(v * 3.14159)
        g = 128 + 127 * Sin(v * 3.14159 + 2.094)
        b = 128 + 127 * Sin(v * 3.14159 + 4.188)
        PSet (x, y), _RGB32(r, g, b)
    Next x
Next y

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
