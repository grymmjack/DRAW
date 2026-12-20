$INCLUDEONCE
'' DRAW-LAYER-FORM.BI - a code layer that shows its own form when run by hand.
''
'' DRAW draws a code layer's form in its LAYER PROPERTIES panel. Run outside DRAW (no
'' output file on the command line, no DRAW_OUTPUT), a program with this include opens
'' a window of its own instead: the picture, live, beside the same form (the QB64_GJ_LIB
'' UX library shows it). Each change sets DRAW_<NAME> as DRAW would, so DRAW_IN$ /
'' DRAW_NUM# (DRAW-LAYER.BM) read the form there too. ESC or the window's close button
'' quits; CTRL+S saves the picture as OUTPUT.PNG.
''
'' The program needs a window for this: $CONSOLE (not $CONSOLE:ONLY) and $SCREENHIDE,
'' so when DRAW runs it the window stays hidden and it only writes its PNG (DRAW runs it
'' with a display). Include, in this order:
''
''     $CONSOLE
''     $SCREENHIDE
''     '$INCLUDE:'<QB64_GJ_LIB>/UX/UX.BI'          (the UX library)
''     '$INCLUDE:'DRAW-LAYER-FORM.BI'
''     ...
''     IF DRAW_FORM_standalone%(DO_CW&, DO_CH&) THEN   ' run by hand: the form
''         img& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
''         DO
''             IF DRAW_FORM_frame%(img&) THEN MyDraw img&   ' TRUE: the values changed
''         LOOP UNTIL DRAW_FORM_done%
''         SYSTEM 0
''     END IF
''     ... (run by DRAW: draw once, _SAVEIMAGE the output, SYSTEM 0)
''     '$INCLUDE:'DRAW-LAYER.BM'
''     '$INCLUDE:'DRAW-LAYER-FORM.BM'
''     '$INCLUDE:'<QB64_GJ_LIB>/UX/UX.BM'
''     '$INCLUDE:'<QB64_GJ_LIB>/UX/UX-HOST-DEFAULT.BM'
''
'' The form is the program's own: its '$UX:INPUT lines / '$UX:FORM block / NAME.html
'' sidecar, read from the source beside the program (NAME.draw.bas for the program
'' NAME.draw; DRAW_FORM_SOURCE names another). '$DRAW:SIZE w h sets the picture's size.
'' DRAW_FORM_SHOT=file.png: a second of frames, the window saved to the file, then done
'' (a check that needs no one at the screen).

TYPE DRAW_FORM_OBJ
    f        AS LONG    ' the form (0 = not shown)
    pw       AS LONG    ' the preview's size on screen
    ph       AS LONG
    changed  AS INTEGER ' the values changed since the last frame
    done     AS INTEGER ' ESC / the window closed / the shot taken
    frames   AS LONG
    saveDown AS INTEGER ' CTRL+S held (one save per press)
    shot     AS STRING
    msg      AS STRING  ' a line over the picture (SAVED ...)
    msgT     AS DOUBLE
END TYPE
DIM SHARED DRAW_FORM AS DRAW_FORM_OBJ
