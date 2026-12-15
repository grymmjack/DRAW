'' LEARN 11 - ERRORS: what happens when a code layer goes wrong, and how to find out
'' why. Pick a PROBLEM and watch the layer (and its code button) say so.
''
'' THREE KINDS OF WRONG
''  1. It doesn't compile: a typo, a missing END IF. DRAW shows the compiler's first
''     error ON the layer; right-click the layer > SHOW COMPILE LOG for all of it.
''     (Try it: put a stray word on a line of this file and save.)
''  2. It stops while running: a bad array index, a missing file, READ past the DATA.
''     The frame's ON ERROR GOTO LayerFailed catches it, PRINTs the message to the
''     console and ends with SYSTEM 1. Any exit code but 0 = failed: DRAW shows the
''     message the program printed, and keeps the last good picture underneath.
''  3. It "works" but the picture is wrong. PRINT what you need to know: everything
''     the program prints shows in SHOW COMPILE LOG under the compile's own output.
''     (PRINT goes to _DEST - in the frame that's the picture! - so _DEST _CONSOLE
''     first, then back: see Note below.) Or draw it on the picture: DEBUG-VARS,
''     DEBUG-RULER ... in ../DEBUG are layers made for that.
''
'' A picture that isn't written (no _SAVEIMAGE) also fails: DRAW waits for the file.
''
'' ONE TO AVOID: integer division by zero (a \ 0, a MOD 0) is not an error ON ERROR
'' can catch - QB64 stops the program with a message box of its own. Check a divisor
'' before you divide by it. (A float a / 0 is no error: it gives infinity.)
'' Next: the DEBUG folder, then the UI folder.

'$UX:INPUT SECTION "BREAK IT"
'$UX:INPUT PROBLEM SELECT NONE|OUT OF DATA|BAD INDEX|MISSING FILE|ERROR 5|EXIT CODE 3|NO PICTURE NONE "PROBLEM"
'$UX:INPUT NOTES   CHECK TRUE "PRINT NOTES TO THE LOG"
'$UX:INPUT SECTION "THE PICTURE (WHEN IT WORKS)"
'$UX:INPUT INK     COLOR #60E080 "COLOR"

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 320 120
$CONSOLE:ONLY
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&
ON ERROR GOTO LayerFailed
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 120
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
_DEST OUTPUT_IMAGE&
CLS , _RGBA32(0, 0, 0, 0)
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

DIM problem$, ink~&, n%, arr%(1 TO 3), f%

problem$ = UCASE$(DRAW_IN$("PROBLEM", "NONE"))
ink~& = HexColor~&(DRAW_IN$("INK", "#60E080"))

Note "PROBLEM = " + problem$ + ", CANVAS" + STR$(DO_CW&) + " X" + STR$(DO_CH&)

' the picture, drawn before anything breaks (a failed run keeps the OLD picture)
LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), _RGBA32(0, 0, 0, 180), BF
LINE (0, 0)-(DO_CW& - 1, DO_CH& - 1), ink~&, B
_FONT 16: COLOR ink~&, _RGBA32(0, 0, 0, 0)
_PRINTSTRING ((DO_CW& - _PRINTWIDTH("IT WORKED")) \ 2, DO_CH& \ 2 - 8), "IT WORKED"

SELECT CASE problem$
    CASE "OUT OF DATA" ' READ with no DATA left (this program has none)
        READ n%
    CASE "BAD INDEX" ' arr%(1 TO 3) has no 4
        n% = 4: arr%(n%) = 1
    CASE "MISSING FILE"
        f% = FREEFILE
        OPEN "no-such-file.txt" FOR INPUT AS #f%
    CASE "ERROR 5" ' your own error: ERROR n raises it (5 = "Illegal function call")
        ERROR 5
    CASE "EXIT CODE 3" ' no BASIC error: the program decides it failed and says why
        Note "SOMETHING I NEEDED WAS NOT THERE - GIVING UP"
        _DEST _CONSOLE: PRINT "GAVE UP ON PURPOSE (EXIT CODE 3)"
        SYSTEM 3
    CASE "NO PICTURE" ' ends "well" but never writes OUTPUT$
        Note "LEAVING WITHOUT A PICTURE"
        SYSTEM 0
END SELECT

Note "DONE - SAVING " + OUTPUT$

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"
SYSTEM 0
LayerFailed:
_DEST _CONSOLE ' the message to the console (DRAW's log), not into the picture
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' A line in the log (SHOW COMPILE LOG), when NOTES is on. PRINT writes to _DEST,
' which is the picture while drawing: switch to the console, print, switch back.
SUB Note (t$)
    DIM d&
    IF DRAW_NUM#("NOTES", -1) = 0 THEN EXIT SUB
    d& = _DEST
    _DEST _CONSOLE
    PRINT "NOTE: "; t$
    _DEST d&
END SUB

FUNCTION HexColor~& (h$)
    DIM t$
    t$ = LTRIM$(h$): IF LEFT$(t$, 1) = "#" THEN t$ = MID$(t$, 2)
    IF LEN(t$) <> 6 THEN t$ = "FFFFFF"
    HexColor~& = _RGB32(VAL("&H" + MID$(t$, 1, 2)), VAL("&H" + MID$(t$, 3, 2)), VAL("&H" + MID$(t$, 5, 2)))
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM'
