$CONSOLE:ONLY
' Offscreen, no window: checks CLS-with-colour, _PUTIMAGE and alpha blending by reading pixels back.
OPTION _EXPLICIT
DIM a AS LONG, b AS LONG, c AS LONG, h AS LONG

a = _NEWIMAGE(8, 8, 32)
_DEST a: CLS , _RGB32(48, 48, 48): _DEST 0
_SOURCE a: _ECHO "1 CLS , gray      -> " + HEX$(POINT(1, 1)) + "   (QB64-PE: FF303030)"

b = _NEWIMAGE(8, 8, 32)
_DEST b: LINE (0, 0)-(7, 7), _RGB32(0, 200, 0), BF: _DEST 0
c = _NEWIMAGE(8, 8, 32)
_PUTIMAGE (0, 0), b, c
_SOURCE c: _ECHO "2 _PUTIMAGE green -> " + HEX$(POINT(1, 1)) + "   (QB64-PE: FF00C800)"

h = _NEWIMAGE(8, 8, 32)
_DEST h: LINE (0, 0)-(7, 7), _RGBA32(0, 0, 255, 128), BF: _DEST 0
_DEST c: LINE (0, 0)-(7, 7), _RGB32(255, 0, 0), BF: _DEST 0
_SOURCE h: _ECHO "3  translucent src -> " + HEX$(POINT(1, 1)) + "   (QB64-PE: 8000007F)"
_SOURCE c: _ECHO "3a red underlay   -> " + HEX$(POINT(1, 1)) + "   (QB64-PE: FFFF0000)"
_PUTIMAGE (0, 0), h, c
_SOURCE c: _ECHO "3b 50% blue over red -> " + HEX$(POINT(1, 1)) + "   (QB64-PE: FF7F003F)"

DIM h2 AS LONG
h2 = _NEWIMAGE(8, 8, 32)
_DEST h2: _DONTBLEND: LINE (0, 0)-(7, 7), _RGBA32(0, 0, 255, 128), BF: _BLEND: _DEST 0
_DEST c: LINE (0, 0)-(7, 7), _RGB32(255, 0, 0), BF: _DEST 0
_PUTIMAGE (0, 0), h2, c
_SOURCE h2: _ECHO "3c _DONTBLEND src -> " + HEX$(POINT(1, 1)) + "   (QB64-PE: 800000FF)"
_SOURCE c: _ECHO "3d it over red    -> " + HEX$(POINT(1, 1)) + "   (QB64-PE: FF7F007F)"

_DEST b: CLS , _RGB32(0, 0, 200): _DEST 0
_SOURCE b: _ECHO "4 CLS , blue on image -> " + HEX$(POINT(1, 1)) + "   (QB64-PE: FF0000C8)"
SYSTEM
