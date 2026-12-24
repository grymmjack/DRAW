' =============================================================================
' QA/unit/snap-unit.bas - headless unit test for TOOLS/SNAP-FIND.BM (SNAP TO OBJECTS' search).
'   ~/git/qb64pe/qb64pe -w -x -o snap-unit.run snap-unit.bas && env -u DISPLAY -u WAYLAND_DISPLAY ./snap-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER, WAY AS INTEGER
'$INCLUDE:'../../TOOLS/SNAP-FIND.BI'
DIM dx AS DOUBLE, dy AS DOUBLE, i AS LONG

SNP_add_box 10, 10, 30, 20, -1, 1, 0
check "a box: 5 points, 4 sides", STR$(SNP_N), " 9"
check "its corner", near$(12, 11, 8), "10,10 CORNER"
check "its middle", near$(21, 14, 8), "20,15 CENTER"
check "a side, at the height of the pointer", near$(33, 15, 8), "30,15 SIDE"
check "out of reach", near$(40, 40, 8), "-"
check "a point goes before a line a little nearer", near$(28.9, 19, 8), "30,20 CORNER"
SNP_add 50, 10, 50, 10, SNP_NODE, 1, 7, 1: SNP_add 50, 10, 70, 30, SNP_EDGE, 1, 7, 0
check "a node", near$(48, 9, 8), "50,10 NODE"
check "a slanted edge", near$(62, 18, 8), "60,20 EDGE"
FOR i = 1 TO SNP_N: SNP_I(i).skip = (SNP_I(i).own = 7): NEXT i
check "what is dragged is no target", near$(48, 9, 8), "-"
FOR i = 1 TO SNP_N: SNP_I(i).skip = 0: NEXT i

SNP_box_pts 33, 21, 43, 31
check "a dragged box: corner on corner", box$(33, 21, 43, 31, dx, dy), "-3,-1 at 30,20"
SNP_box_pts 32, 0, 42, 40 ' (its left side beside the box's right corners)
check "a dragged box: its side on a corner", box$(32, 0, 42, 40, dx, dy), "-2,0 at 30,10"
SNP_box_pts 33, 12, 43, 31: WAY = 1
check "sideways only: its side on a corner between its ends", box$(33, 12, 43, 31, dx, dy), "-3,0 at 30,20"
WAY = 2
check "up and down only: no corner above its middle", box$(33, 12, 43, 31, dx, dy), "-"
WAY = 0
SNP_box_pts 100, 100, 110, 110
check "a dragged box: nothing there", box$(100, 100, 110, 110, dx, dy), "-"
check "pixel beside an edge, pointer left", STR$(SNP_pixel&(30, 28.2)), " 29"
check "pixel beside an edge, pointer right", STR$(SNP_pixel&(30, 30.4)), " 30"
check "pixel of a node in a pixel's middle", STR$(SNP_pixel&(10.5, 12)), " 10"
FOR i = 1 TO 5000: SNP_add i, 200, i, 200, SNP_NODE, 1, 9, i: NEXT i
check "the list grows", near$(4321.2, 201, 8), "4321,200 NODE"
PRINT _TRIM$(STR$(PASSES)); " passed,"; FAILS; "failed"
SYSTEM FAILS

SUB check (n AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN PASSES = PASSES + 1: PRINT "ok   "; n ELSE FAILS = FAILS + 1: PRINT "FAIL "; n; ": got "; got; ", wanted "; want
END SUB

FUNCTION num$ (v AS DOUBLE): num$ = _TRIM$(STR$(INT(v * 100 + .5) / 100)): END FUNCTION

FUNCTION near$ (x AS DOUBLE, y AS DOUBLE, r AS DOUBLE)
    IF SNP_near#(x, y, r, SNP_LINE_MORE) < 0 THEN near$ = "-" ELSE near$ = num$(SNP_FX) + "," + num$(SNP_FY) + " " + SNP_what$(SNP_I(SNP_FK).what)
END FUNCTION

FUNCTION box$ (x1 AS DOUBLE, y1 AS DOUBLE, x2 AS DOUBLE, y2 AS DOUBLE, dx AS DOUBLE, dy AS DOUBLE)
    IF SNP_near_box#(x1, y1, x2, y2, 8, SNP_LINE_MORE, WAY, dx, dy) < 0 THEN box$ = "-" ELSE box$ = num$(dx) + "," + num$(dy) + " at " + num$(SNP_FX) + "," + num$(SNP_FY)
END FUNCTION
'$INCLUDE:'../../TOOLS/SNAP-FIND.BM'
