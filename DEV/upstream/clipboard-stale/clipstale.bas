' [Linux, needs xclip] Another program copies a new text each round; _CLIPBOARD$ must return it.
OPTION _EXPLICIT
DIM AS LONG i, bad, f
DIM AS DOUBLE t, secs
DIM AS STRING got, want, note
CONST ROUNDS = 250
SCREEN _NEWIMAGE(720, 400, 32): CLS , _RGB32(16, 16, 24): _PRINTMODE _KEEPBACKGROUND
COLOR _RGB32(120, 200, 255): PRINT " ROUND  XCLIP COPIED         _CLIPBOARD$ GAVE     SECONDS": PRINT
FOR i = 1 TO ROUNDS
    _CLIPBOARD$ = "my own text" + STR$(i) ' what this program copied before
    SHELL _HIDE "xclip -selection clipboard -o >/dev/null 2>&1"
    want = "text from xclip" + STR$(i)
    f = FREEFILE: OPEN "in.txt" FOR OUTPUT AS #f: PRINT #f, want;: CLOSE #f
    SHELL _HIDE "xclip -selection clipboard -i in.txt >/dev/null 2>&1" ' now xclip owns the clipboard
    SHELL _HIDE "xclip -selection clipboard -o >/dev/null 2>&1" ' (and answers: it is there)
    t = TIMER(.001): got = _CLIPBOARD$: secs = TIMER(.001) - t
    IF got <> want THEN
        bad = bad + 1: note = "THE OLD TEXT": IF got = "" THEN note = "NOTHING"
        COLOR _RGB32(230, 230, 230): PRINT USING " ##### "; i;
        LOCATE , 9: PRINT want;: LOCATE , 30: PRINT CHR$(34); got; CHR$(34);: LOCATE , 51: PRINT USING "#.###"; secs;
        COLOR _RGB32(255, 100, 100): LOCATE , 60: PRINT note
    END IF
NEXT
COLOR _RGB32(255, 255, 120): PRINT: PRINT bad; "of"; ROUNDS; "reads were wrong"
_SAVEIMAGE "result.png"
SYSTEM
