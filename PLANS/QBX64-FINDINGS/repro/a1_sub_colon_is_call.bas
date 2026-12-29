$CONSOLE:ONLY
' QB64-PE: a known SUB name followed by ':' at the start of a line is a CALL.
DIM SHARED n AS INTEGER
Foo
_ECHO "n =" + STR$(n) + "   (QB64-PE: n = 2)"
SYSTEM
SUB Foo
    Bump: Bump
END SUB
SUB Bump
    n = n + 1
END SUB
