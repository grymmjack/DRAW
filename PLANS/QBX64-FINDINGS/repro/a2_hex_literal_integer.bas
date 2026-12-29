$CONSOLE:ONLY
' QB64-PE / QB4.5: &H8008 fits 16 bits, so it is an INTEGER literal (-32760).
DIM r AS INTEGER
r = &H8008
IF r = &H8008 THEN _ECHO "match" ELSE _ECHO "no match   (QB64-PE: match)"
_ECHO STR$(&H8008) + "   (QB64-PE: -32760)"
SYSTEM
