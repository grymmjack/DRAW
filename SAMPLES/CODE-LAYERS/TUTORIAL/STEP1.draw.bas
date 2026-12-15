'' TUTORIAL STEP 1 - a code layer with no inputs: a gold star in the middle of the layer.
'' The lines between the ''''' rows are the frame every code layer has (DRAW writes them
'' for you in a new one); the star is the part that is yours.
'' Next: STEP2 asks DRAW for its numbers and colours instead of fixing them here.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 256 256
$Console:Only
Dim OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
On Error GoTo LayerFailed ' an error ends the run with its message (DRAW shows it on the layer)
OUTPUT$ = Command$(1): If OUTPUT$ = "" Then OUTPUT$ = "OUTPUT.PNG"
DO_CW& = Val(Command$(2)): If DO_CW& < 1 Then DO_CW& = 256
DO_CH& = Val(Command$(3)): If DO_CH& < 1 Then DO_CH& = 256
OUTPUT_IMAGE& = _NewImage(DO_CW&, DO_CH&, 32)
_Dest OUTPUT_IMAGE&
Cls , _RGBA32(0, 0, 0, 0) ' see-through: the layers under it show
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

Dim points As Long, inner As Single, fill As _Unsigned Long, edge As _Unsigned Long
Dim cx As Single, cy As Single, r As Single, i As Long, a As Single, rr As Single
Dim x As Single, y As Single, x0 As Single, y0 As Single

points = 5 '                     how many tips
inner = .45 '                    the corners between them, as a share of the radius
fill = _RGB32(255, 210, 63) '    gold
edge = _RGB32(122, 59, 0) '      brown

' the middle of the layer, and a radius that fits it
cx = DO_CW& / 2: cy = DO_CH& / 2
r = cx: If cy < r Then r = cy
r = r * .9

' the outline: 2 * points corners, out to the radius and in to inner of it, by turns
For i = 0 To points * 2
    a = i * 3.14159265 / points - 3.14159265 / 2 ' (the first tip straight up)
    rr = r: If i Mod 2 Then rr = r * inner
    x = cx + Cos(a) * rr: y = cy + Sin(a) * rr
    If i > 0 Then Line (x0, y0)-(x, y), edge
    x0 = x: y0 = y
Next
' the inside, filled from the middle out to the outline
Paint (cx, cy), fill, edge

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SaveImage OUTPUT$, OUTPUT_IMAGE&, "PNG"
System 0
LayerFailed:
_Dest _Console ' the message to the console (DRAW's log), not into the picture
Print "ERROR"; Err; "ON LINE"; _ErrorLine; ": "; _ErrorMessage$
System 1
