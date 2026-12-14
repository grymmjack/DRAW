'' MAZE - a new maze each time it runs (click the layer's code button). Its
'' corridors are DRAW's grid cells (the grid size: DRAW_DO_GRD_W / DRAW_DO_GRD_H,
'' 8 when the grid is smaller than 4); white walls, a transparent floor.

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:REFRESH MANUAL
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM cw AS LONG, ch AS LONG, cols AS LONG, rows AS LONG
cw = VAL(ENVIRON$("DRAW_DO_GRD_W")): IF cw < 4 THEN cw = 8 ' (a corridor is one grid cell)
ch = VAL(ENVIRON$("DRAW_DO_GRD_H")): IF ch < 4 THEN ch = 8
cols = (DO_CW& - 1) \ cw: rows = (DO_CH& - 1) \ ch
IF cols < 2 _ORELSE rows < 2 THEN _SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG": SYSTEM 0

' each cell: bit 1 = wall east, bit 2 = wall south (west / north = the neighbour's)
DIM wall(0 TO cols - 1, 0 TO rows - 1) AS INTEGER, seen(0 TO cols - 1, 0 TO rows - 1) AS INTEGER
DIM stackX(1 TO cols * rows) AS LONG, stackY(1 TO cols * rows) AS LONG, sp AS LONG
DIM x AS LONG, y AS LONG, nx AS LONG, ny AS LONG, d AS INTEGER, k AS INTEGER, n AS INTEGER
DIM opts(1 TO 4) AS INTEGER, ink AS _UNSIGNED LONG
FOR y = 0 TO rows - 1: FOR x = 0 TO cols - 1: wall(x, y) = 3: NEXT x: NEXT y

' the recursive backtracker, with a stack
RANDOMIZE TIMER
sp = 1: stackX(1) = 0: stackY(1) = 0: seen(0, 0) = -1
DO WHILE sp > 0
    x = stackX(sp): y = stackY(sp): n = 0
    IF x > 0 THEN IF seen(x - 1, y) = 0 THEN n = n + 1: opts(n) = 1
    IF x < cols - 1 THEN IF seen(x + 1, y) = 0 THEN n = n + 1: opts(n) = 2
    IF y > 0 THEN IF seen(x, y - 1) = 0 THEN n = n + 1: opts(n) = 3
    IF y < rows - 1 THEN IF seen(x, y + 1) = 0 THEN n = n + 1: opts(n) = 4
    IF n = 0 THEN
        sp = sp - 1
    ELSE
        d = opts(INT(RND * n) + 1)
        nx = x: ny = y
        SELECT CASE d
            CASE 1: nx = x - 1: wall(nx, y) = wall(nx, y) AND NOT 1
            CASE 2: nx = x + 1: wall(x, y) = wall(x, y) AND NOT 1
            CASE 3: ny = y - 1: wall(x, ny) = wall(x, ny) AND NOT 2
            CASE 4: ny = y + 1: wall(x, y) = wall(x, y) AND NOT 2
        END SELECT
        seen(nx, ny) = -1
        sp = sp + 1: stackX(sp) = nx: stackY(sp) = ny
    END IF
LOOP

' walls: the outer box, then each cell's east / south wall (the way in and out left open)
ink = _RGB32(240, 240, 240)
LINE (0, 0)-(cols * cw, 0), ink
LINE (0, ch)-(0, rows * ch), ink
LINE (0, rows * ch)-(cols * cw, rows * ch), ink
LINE (cols * cw, 0)-(cols * cw, (rows - 1) * ch), ink
FOR y = 0 TO rows - 1
    FOR x = 0 TO cols - 1
        IF wall(x, y) AND 1 THEN IF x < cols - 1 THEN LINE ((x + 1) * cw, y * ch)-((x + 1) * cw, (y + 1) * ch), ink
        IF wall(x, y) AND 2 THEN IF y < rows - 1 THEN LINE (x * cw, (y + 1) * ch)-((x + 1) * cw, (y + 1) * ch), ink
    NEXT x
NEXT y
k = cw \ 4
LINE (k, k)-(cw - k, ch - k), _RGB32(80, 220, 120), BF ' start
LINE ((cols - 1) * cw + k, (rows - 1) * ch + k)-(cols * cw - k, rows * ch - k), _RGB32(230, 80, 80), BF ' goal

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
