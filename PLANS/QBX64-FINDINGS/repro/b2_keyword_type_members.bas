$CONSOLE:ONLY
TYPE T
    name AS STRING
    width AS INTEGER
    color AS _UNSIGNED LONG
    pos AS INTEGER
END TYPE
DIM t AS T
t.name = "x": t.width = 3: t.color = &HFF00FF00: t.pos = 4
_ECHO t.name + STR$(t.width + t.pos)
SYSTEM
