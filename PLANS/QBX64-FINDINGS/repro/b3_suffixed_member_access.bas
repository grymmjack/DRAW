$CONSOLE:ONLY
TYPE T
    h AS LONG
    s AS STRING
END TYPE
DIM t AS T
t.h& = 5: t.s$ = "x"
_ECHO STR$(t.h&) + " " + t.s$
SYSTEM
