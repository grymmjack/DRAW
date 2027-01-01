'$INCLUDE:'../../../includes/QB64_GJ_LIB/UX/UX.BI'
DIM SHARED pic AS LONG, seed AS LONG
DIM frames AS LONG
SCREEN _NEWIMAGE(960, 480, 32)
_TITLE "PLANET MAKER"
pic = _NEWIMAGE(160, 120, 32)
seed = 7
IF UX_load%("planet.html") = 0 THEN PRINT UX_LAST_ERROR: END
UX_place 640, 0: UX_size 320, 480
DO
    draw_planet
    _PUTIMAGE (0, 0)-(639, 479), pic
    UX_frame
    DO WHILE UX_poll%
        IF UX_EVENT.kind = UX_EV_CLICK THEN
            IF UX_EVENT.target = "ANOTHER" THEN seed = seed + 1
            IF UX_EVENT.target = "SAVE" THEN _SAVEIMAGE "planet.png", pic
        END IF
    LOOP
    _DISPLAY: _LIMIT 60
    frames = frames + 1
    IF COMMAND$(1) = "--shot" AND frames = 20 THEN _SAVEIMAGE "window.png", 0: EXIT DO
LOOP UNTIL _EXIT
UX_shutdown
SYSTEM

SUB draw_planet
    DIM i AS LONG, x AS LONG, y AS LONG, r AS SINGLE, h AS SINGLE, lit AS SINGLE, z AS SINGLE
    DIM c AS _UNSIGNED LONG, sea AS _UNSIGNED LONG, ground AS _UNSIGNED LONG, ok AS INTEGER, old AS LONG
    DIM px AS SINGLE, py AS SINGLE, d AS SINGLE, rw AS SINGLE
    old = _DEST: _DEST pic
    CLS , _RGB32(18, 12, 24)
    RANDOMIZE USING seed
    FOR i = 1 TO UX_num#("STARS")
        h = 90 + RND * 165
        PSET (RND * 159, RND * 119), _RGB32(h, h, h * .9)
    NEXT
    sea = UX_color~&(UX_get$("SEA"), ok): ground = UX_color~&(UX_get$("GROUND"), ok)
    r = UX_num#("SIZE"): rw = UX_num#("RINGW") / 20
    FOR y = 0 TO 119
        FOR x = 0 TO 159
            px = (x - 80) / r: py = (y - 60) / r
            d = px * px + py * py
            IF d < 1 THEN
                z = SQR(1 - d)
                h = SIN(px * 3 + seed * 2.1 + SIN(py * 4 + seed)) + SIN(py * 5 - seed * 1.3 + z * 2) + .5 * SIN((px + z) * 9 + seed) * SIN(py * 8)
                c = sea: IF h > 1.6 - UX_num#("LAND") / 31 THEN c = ground
                lit = -px * .55 - py * .55 + z * .65
                lit = INT((lit + ((x + y) AND 1) * .1) * 4) / 4
                IF lit < .15 THEN lit = .15
                IF lit > 1 THEN lit = 1
                lit = lit * 1.15
                PSET (x, y), _RGB32(_RED32(c) * lit, _GREEN32(c) * lit, _BLUE32(c) * lit)
            END IF
            IF UX_num#("RING") THEN
                h = SQR(px * px + ((py + px * .25) * 3.6) ^ 2)
                IF h > 1.35 _ANDALSO h < 1.35 + rw _ANDALSO (d >= 1 _ORELSE py + px * .25 > 0) THEN
                    PSET (x, y), _RGB32(230 - 60 * (INT(h * 14) AND 1), 190 - 50 * (INT(h * 14) AND 1), 120)
                END IF
            END IF
        NEXT
    NEXT
    _DEST old
END SUB
'$INCLUDE:'../../../includes/QB64_GJ_LIB/UX/UX.BM'
'$INCLUDE:'../../../includes/QB64_GJ_LIB/UX/UX-HOST-DEFAULT.BM'
