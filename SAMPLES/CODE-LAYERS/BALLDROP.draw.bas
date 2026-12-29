'' BALLDROP - the New Year's ball drop for 2027: a countdown, a ball coming down its pole
'' and fireworks over a city, in the VGA palette. Made for the QB64PE community.
''
''   In DRAW     a code layer. Its form is BALLDROP.html (with BALLDROP.css) beside this
''               file. Give the picture frames, key CLOCK on the first and the last one,
''               and the whole show plays. Any other slider can be keyed on top of that.
''   On its own  set $LET STANDALONE = 1 below and press F5 in QB64PE: a window that
''               counts down to the real midnight, with sound.
''
'' The guide is BALLDROP.md: every control, writing a show of your own, keyframes in the
'' X-sheet, the soundtrack, and a tour of this source.
''
'' HOW IT WORKS, in one paragraph. DRAW runs this program once for EVERY frame, and a run
'' remembers nothing of the run before it. So nothing here moves "a little more" each
'' frame: every spark, digit and light is worked out from one number, T, the seconds from
'' midnight (-10 = ten to go, 0 = midnight, 5 = five past). Same T, same picture. That is
'' why you can scrub the timeline, draw the frames in any order, and why the soundtrack
'' (made from the same list of shells) always fits.
''
'' THE PARTS OF THIS FILE (search for the number)
''   #1 START        the command line, one picture, or the window
''   #2 VALUES       what the form says, read into V
''   #3 THE PICTURE  the parts, back to front
''   #4 THE CITY     sky, stars, moon, buildings, tower, water
''   #5 THE BALL     crystal and disco, the lights in it, the beams
''   #6 THE COUNT    the clock, the big numbers, the message, confetti
''   #7 THE SHELLS   the list: automatic, heroes, midnight, words, your script
''   #8 FIREWORKS    where a spark is at T, and what each kind of shell looks like
''   #9 THE LOGO     an SVG taken apart: shapes, outlines, colours, dots
''   #10 THE SCRIPT  the show language (AT 3 WILLOW X 40 ...)
''   #11 THE SOUND   booms, whistles, ticks, bells, the crowd and a tune, into a WAV
''   #12 THE WINDOW  running on its own, live
''   #13 TOOLS       light, palette, letters, colours, random numbers

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
'$DRAW:LAYER
'$DRAW:SIZE 320 200
' 0 = for DRAW (no window)   1 = run it yourself: a window   2 = the window and its form
' (2 needs the UX library from DRAW's source: BALLDROP-LIVE.sh builds it for you)
$LET STANDALONE = 0
$IF STANDALONE = 0 THEN
    $CONSOLE:ONLY
$ELSE
    $CONSOLE
    $SCREENHIDE
$END IF
OPTION _EXPLICIT
$IF STANDALONE = 2 THEN
    '$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BI'
    '$INCLUDE:'DRAW-LAYER-FORM.BI'
$END IF

CONST TAU = 6.283185307
CONST MAXSHELLS = 4000
CONST RATE = 44100 ' the soundtrack: samples a second

TYPE HERO ' a shell of your own, every value of it keyable
    used AS LONG
    kind AS STRING
    at AS SINGLE
    every AS SINGLE
    x AS SINGLE
    y AS SINGLE
    size AS SINGLE
    ink AS STRING
END TYPE

TYPE VALUES ' the form (see #2)
    clock AS DOUBLE
    part AS STRING
    seed AS LONG
    pal AS STRING
    dither AS SINGLE
    pixel AS LONG
    ' the city
    sky AS STRING
    stars AS LONG
    moon AS LONG
    city AS LONG
    cityH AS SINGLE
    windows AS SINGLE
    tower AS LONG
    water AS LONG
    logo AS STRING
    logoFile AS STRING
    detail AS LONG
    logoSize AS SINGLE
    logoX AS SINGLE
    logoY AS SINGLE
    ' the ball
    ball AS STRING
    ballMove AS STRING
    dropLen AS SINGLE
    ballAt AS SINGLE
    ballX AS SINGLE
    ballSize AS SINGLE
    facets AS LONG
    spin AS SINGLE
    turn AS SINGLE
    lights AS STRING
    lightSpeed AS SINGLE
    ballInk AS _UNSIGNED LONG
    ballInk2 AS _UNSIGNED LONG
    beams AS LONG
    beamLight AS SINGLE
    glow AS SINGLE
    flash AS SINGLE
    ' the count
    counter AS STRING
    final AS LONG
    countStyle AS STRING
    countX AS SINGLE
    countY AS SINGLE
    countSize AS SINGLE
    punch AS SINGLE
    countInk AS _UNSIGNED LONG
    countInk2 AS _UNSIGNED LONG
    message AS STRING
    msgSize AS SINGLE
    msgFor AS SINGLE
    year AS STRING
    confetti AS LONG
    ' the fireworks
    show AS STRING
    shells AS STRING
    scheme AS STRING
    own AS STRING
    preLen AS SINGLE
    preRate AS SINGLE
    hush AS LONG
    rate AS SINGLE
    showLen AS SINGLE
    finale AS SINGLE
    finaleRate AS SINGLE
    amount AS SINGLE
    salvo AS LONG
    words AS STRING
    ending AS STRING
    droneLen AS SINGLE
    droneSize AS SINGLE
    flap AS SINGLE
    routine AS STRING
    dances AS STRING
    danceSpeed AS SINGLE
    droneInk AS STRING
    wordsEvery AS SINGLE
    spread AS SINGLE
    high AS SINGLE
    low AS SINGLE
    ' how they fly
    shellSize AS SINGLE
    sparks AS SINGLE
    gravity AS SINGLE
    wind AS SINGLE
    drag AS SINGLE
    trail AS SINGLE
    life AS SINGLE
    twinkle AS SINGLE
    lift AS SINGLE
    light AS SINGLE
    ' the script
    script AS STRING
    showFile AS STRING
    ' the sound
    wavOn AS LONG
    wavFile AS STRING
    wavFrom AS SINGLE
    wavLen AS SINGLE
    volume AS SINGLE
    vBoom AS SINGLE
    vWhistle AS SINGLE
    vCrackle AS SINGLE
    vTick AS SINGLE
    vBell AS SINGLE
    vCrowd AS SINGLE
    vMusic AS SINGLE
    vDrone AS SINGLE
    musicAt AS SINGLE
    tempo AS SINGLE
END TYPE

TYPE SHELL_OBJ ' one shell of the show (#7 makes them, #8 draws them, #11 plays them)
    kind AS STRING '                 PEONY, WILLOW ...
    t AS SINGLE '                    when it OPENS, in seconds from midnight
    lift AS SINGLE '                 its rocket climbs this long before that (0 = none)
    x AS SINGLE '                    where it opens, in pixels
    y AS SINGLE
    size AS SINGLE '                 how far its sparks reach, in pixels
    ink AS _UNSIGNED LONG '          its colour, and the one it fades to
    ink2 AS _UNSIGNED LONG
    seed AS LONG '                   its own random numbers
    bright AS SINGLE
    sparks AS SINGLE '               these four multiply the form's values
    life AS SINGLE
    gravity AS SINGLE
    trail AS SINGLE
    word AS STRING '                 what a TEXT shell spells, which SHAPE
END TYPE

DIM SHARED V AS VALUES
DIM SHARED HR(1 TO 4) AS HERO
DIM SHARED SH(1 TO MAXSHELLS) AS SHELL_OBJ, SHN AS LONG
DIM SHARED T AS DOUBLE '             the time: seconds from midnight
DIM SHARED W AS LONG, H AS LONG '    the picture, in its own (big) pixels
DIM SHARED U AS SINGLE '             one unit: 1/200 of the height, so 1 at 320 x 200
DIM SHARED GROUND AS LONG '          the row the city stands on
REDIM SHARED LR(0) AS SINGLE, LG(0) AS SINGLE, LB(0) AS SINGLE ' light waiting to be added (#13)
DIM SHARED LIT AS LONG
DIM SHARED PAL(0 TO 255) AS _UNSIGNED LONG, PALN AS LONG, PALMEMO(0 TO 32767) AS INTEGER, PALWHICH AS STRING

' The logo (#9). Its size does not matter: every x and y is -1 to 1, 0, 0 the middle.
TYPE LOGO_SHAPE ' one shape of the SVG
    ink AS _UNSIGNED LONG
    edge AS _UNSIGNED LONG '    its outline's colour (0 = none) and width
    edgeW AS SINGLE
    filled AS LONG
    first AS LONG '             its points: LP(first TO last)
    last AS LONG
    x AS SINGLE '               its middle
    y AS SINGLE
    r AS SINGLE '               and how far it reaches from there
    long1 AS SINGLE '           the length of its lines
END TYPE
TYPE LOGO_POINT ' a corner of a shape; begins = the pen was lifted to get here
    x AS SINGLE
    y AS SINGLE
    begins AS LONG
END TYPE
TYPE LOGO_DOT ' the logo as a grid of dots
    x AS SINGLE
    y AS SINGLE
    ink AS _UNSIGNED LONG
    lit AS LONG '               0 = too dark to be a light
    shape AS LONG
END TYPE
REDIM SHARED LS(1 TO 1) AS LOGO_SHAPE, LSN AS LONG
REDIM SHARED LP(1 TO 1) AS LOGO_POINT, LPN AS LONG
REDIM SHARED LD(1 TO 1) AS LOGO_DOT, LDN AS LONG
REDIM SHARED LO(1 TO 1) AS LOGO_DOT, LON AS LONG ' dots along the outlines, evenly
TYPE SCENE ' one scene of the drones' routine (#8)
    kind AS STRING
    word AS STRING
    at AS SINGLE
END TYPE
DIM SHARED SC(1 TO 42) AS SCENE, SCN AS LONG
DIM SHARED TX(0 TO 1, 0 TO 5120) AS SINGLE, TY(0 TO 1, 0 TO 5120) AS SINGLE, TXN(0 TO 1) AS LONG, TXW(0 TO 1) AS SINGLE
DIM SHARED LOGOIS AS STRING, LOGOTOP AS SINGLE '   which logo that is; how high it is (1 = as high as wide)
DIM SHARED SCRIPTERR AS STRING
DIM SHARED GIVEN AS STRING '         the values the command line gave: |CLOCK|BALL|  (ALL: a form is showing)
GIVEN = "|"
REDIM SHARED WL(0) AS SINGLE, WR(0) AS SINGLE, WN AS LONG ' the soundtrack, left and right
DIM SHARED WAV0 AS DOUBLE '          ... and the T it starts at

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #1 START
'   DRAW runs it as:   BALLDROP.draw out.png 320 200
'   You can too, with any of the form's values after that:
'                      BALLDROP.draw out.png 320 200 CLOCK=-5 BALL=DISCO
'   And the soundtrack on its own (from 20 s before midnight, 45 s long):
'                      BALLDROP.draw --wav show.wav -20 45
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
DIM OUTPUT$, DO_CW&, DO_CH&, OUTPUT_IMAGE&, i AS LONG, a$
ON ERROR GOTO LayerFailed ' an error ends the run with its message (DRAW shows it on the layer)
FOR i = 1 TO _COMMANDCOUNT ' NAME=value: as if the form said so
    a$ = COMMAND$(i)
    IF INSTR(a$, "=") > 1 THEN GIVEN = GIVEN + UCASE$(LEFT$(a$, INSTR(a$, "=") - 1)) + "|": ENVIRON "DRAW_" + UCASE$(LEFT$(a$, INSTR(a$, "=") - 1)) + "=" + Unesc$(MID$(a$, INSTR(a$, "=") + 1))
NEXT

IF LEN(ENVIRON$("BALLDROP_GIVEN")) THEN GIVEN = ENVIRON$("BALLDROP_GIVEN") ' (the window's helper, see #12)
IF COMMAND$(1) = "--wav" THEN
    ReadValues
    MakeShells 320, 200
    IF LEN(SCRIPTERR) THEN Fail SCRIPTERR
    IF LEN(COMMAND$(3)) _ANDALSO INSTR(COMMAND$(3), "=") = 0 THEN V.wavFrom = VAL(COMMAND$(3))
    IF LEN(COMMAND$(4)) _ANDALSO INSTR(COMMAND$(4), "=") = 0 THEN V.wavLen = VAL(COMMAND$(4))
    SoundMake V.wavFrom, V.wavLen
    SoundSave COMMAND$(2)
    SYSTEM 0
END IF

$IF STANDALONE > 0 THEN
    IF LEN(ENVIRON$("DRAW_OUTPUT")) = 0 _ANDALSO (LEN(COMMAND$(1)) = 0 _ORELSE INSTR(COMMAND$(1), "=") > 0) THEN
        LiveWindow
        SYSTEM 0
    END IF
$END IF

OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
DO_CW& = VAL(COMMAND$(2)): IF DO_CW& < 1 THEN DO_CW& = 320
DO_CH& = VAL(COMMAND$(3)): IF DO_CH& < 1 THEN DO_CH& = 200
OUTPUT_IMAGE& = _NEWIMAGE(DO_CW&, DO_CH&, 32)
ReadValues
DrawShow OUTPUT_IMAGE&
IF LEN(SCRIPTERR) THEN Fail SCRIPTERR ' (the layer keeps its last good picture and shows this)
_SAVEIMAGE OUTPUT$, OUTPUT_IMAGE&, "PNG"

' SAVE THE SOUNDTRACK (the SOUND tab): once, with the first frame
IF V.wavOn _ANDALSO DRAW_NUM#("FRAME", 0) <= 1 _ANDALSO LEN(V.wavFile) > 0 THEN
    SoundMake V.wavFrom, V.wavLen
    SoundSave BesideSource$(V.wavFile)
END IF
SYSTEM 0

LayerFailed:
_DEST _CONSOLE ' the message to the console (DRAW's log), not into the picture
PRINT "ERROR"; ERR; "ON LINE"; _ERRORLINE; ": "; _ERRORMESSAGE$
SYSTEM 1

' The QB64 Phoenix Edition logo, as SVG: the bird and its six letters, each a shape of its
' own. It is read by the same code (#9) as a logo file of yours.
PhoenixLogo:
DATA "<path id='phoenix' fill='#FF0000' stroke='#000000' stroke-width='.97' d='"
DATA "m 133.45,132.56c-16.63,2.2-27.79,10.43-27.79,10.43-2.12,14.4-.14,19.53 2.11,23.74-6.63-4.65-7.91-11.65-8.16-19"
DATA ".22-8.74,6.55-10.02,14.57-9.71,17.9 .31,3.33 11.68,14.02 17.18,17.92-8.24-.64-14.71-6.31-19.31-12.88-2.04,15.3"
DATA "9 3.35,20.47 7.4,22.25 4.05,1.78 20.1,4.46 23.82,5.63-6.22,.48-18-1.73-22.12-2.54 3.39,5.6 24.13,15.44 33.86,1"
DATA "6.68-2.83-.98-8.87-6.19-10.98-8.8 11.63,2.14 13.72,4.27 24.29,9.24-1.18,7.64-9.57,15.94-9.57,15.94l1.22,6.14c0"
DATA ",0 4.03-6.35 7.73-9.54 .28,5.45-4,10.56-6.7,15.8 3.82,2.2 7.24,8.11 9.47,12.3-1.32-8.43 1.42-22.91 1.42-22.91l"
DATA "5.32,31.35 3.42-31.55c0,0 2.62,10.41 2.22,22.81 3.48-8.24 9.81-12.19 9.81-12.19 0,0 .14-.36-4.02-6.28-3.71-5.1"
DATA "4-3.41-10.38-3.41-10.38l7.26,9.65 1.57-5.01-5.65-6.1c0,0-.89-4.95-1.3-10.02 5.08-2.86 11.84-6.43 20.85-8.67-1."
DATA "3,2.81-4.4,4.88-10.12,8.85 10.82-.55 30.64-13.68 34.81-17.47-6,1.84-15.96,2.67-22.09,1.8 6.67-.94 23.45-4.5 26"
DATA ".94-7.87 3.49-3.36 3.57-10.11 3.51-18.45-7.06,7.01-11.5,11.6-18.07,11.91 4.75-2.92 13.43-13.09 16.33-18.15-.74"
DATA "-4.32-2.07-8.31-9.43-17.01-1.35,10.58-3.14,12.52-8.73,17.71 6.56-8.84 1.18-22.61 1.18-22.61 0,0-11.53-5.97-27."
DATA "25-10.13 8.72,3.33 12.97,7.03 17.53,13.89 4.55,6.85 .44,16.1-1.57,20.75 8.6,15.92 2.27,24.12-20.46,33.08 19.9-"
DATA "11.63 19.36-14.54 20.75-24.56-6.16,11.9-19.07,15.46-19.07,15.46-1.15,5.92-1.04,5.67-1.72,9.12-1.49,.59-2.94,1."
DATA "14-4.28,1.63-1.65-3.84-3.07-13.45-3.07-13.45 0,0 .3-.2 2.42-1.51 1.84-1.14 3.98-5.33 3.76-9.59-2.53,6.9-8.22,5"
DATA ".98-15.25,6.95-7.03,.97-11.72,16.09-8.45,11.01 3.28-5.08 8.46-5.15 8.46-5.15 0,0-2.46,6.44-7.49,12.31-1.14-.34"
DATA "-2.23-.7-3.28-1.07-.94-3.48-.55-3.34-1.72-9.13 0,0-13.85-4.86-20.01-16.76 1.39,10.03 1.78,14.24 21.72,25.89-6."
DATA "45-2.27-34.9-13.69-20.19-34.35 0,0-4.59-3.58-4.59-14.92 .09-12.15 7.34-17.35 19.18-19.89 z"
DATA "'/>"
DATA "<path id='E' fill='#E5F20D' stroke='#000000' stroke-width='.97' d='"
DATA "m 161.85,199.39-6.18,23.09h17.65l1.07-4.65-10.84-.02 1.27-4.99 10.72,.02 1.11-4.82h-10.86l.88-3.6 10.8,.06 1.1"
DATA "7-5.08 z"
DATA "'/>"
DATA "<path id='P' fill='#E5F20D' stroke='#000000' stroke-width='.97' d='"
DATA "m 132.32,199.39-5.56,23.09h7.1l2.04-7.34h9.01c2.91,0 5.39-4.89 5.39-8.4 0-3.51-1.41-7.35-6.33-7.35zm 5.78,5.2h"
DATA "3.68c0,0 2.52-.52 2.33,2.42-.19,2.93-2.41,2.8-2.41,2.8h-4.84 z"
DATA "'/>"
DATA "<path id='4' fill='#F25E0D' stroke='#000000' stroke-width='.97' d='"
DATA "m 163.45,160.56-12.32,12.25v4.95h13.16v4.98h6.67v-4.98h3.93v-5.07h-3.93v-12.13zm .66,7.02v5.24h-5.1 z"
DATA "'/>"
DATA "<path id='6' fill='#F2AF0D' stroke='#000000' stroke-width='.97' d='"
DATA "m 137.36,160.56c0,0-5.13,5.75-6.38,7.02-.49,.49-4.35,4.23-4.34,7.33 .05,10.32 21.35,9.3 21.43,0 .06-7.33-9.45-"
DATA "7.33-9.45-7.33l6.11-7.02h-.63zm-.07,12.08c2.21,0 4.01,.93 4.01,2.08 0,1.15-1.79,2.08-4.01,2.08-2.21,0-4.01-.93"
DATA "-4.01-2.08 0-1.15 1.8-2.08 4.01-2.08 z"
DATA "'/>"
DATA "<path id='B' fill='#1A32E6' stroke='#000000' stroke-width='.97' d='"
DATA "m 153.07,134.99v21.27h16.42c2.82,0 5.08-2.47 5.08-6.51 0-2-.38-3.27-2.26-4.57 2.26-1.55 2.26-3.63 2.26-5.44 0-"
DATA "2.37-2.18-4.75-5.12-4.75zm 6.07,4.75 7.7,0c.87,0 1.57,.7 1.57,1.57 0,.87-.7,1.57-1.57,1.57l-7.7-0zm-.04,8.37 7"
DATA ".7,0c.87,0 1.57,.7 1.57,1.57 0,.87-.7,1.57-1.57,1.57l-7.7-0 z"
DATA "'/>"
DATA "<path id='Q' fill='#4B9CB0' stroke='#000000' stroke-width='.97' d='"
DATA "m 137.84,134.99c-6.12,0-11.08,4.76-11.08,10.64 0,5.87 4.96,10.64 11.08,10.64 1.08-0 2.16-.15 3.19-.45l1.95,2.7"
DATA "2h7.32l-4.31-5.7v0c1.9-1.96 2.91-4.52 2.92-7.2 0-5.87-4.96-10.64-11.08-10.64zm 0,4.75c2.66,0 4.82,2.69 4.82,6 "
DATA "0,3.31-2.16,6-4.82,6-2.66-0-4.82-2.68-4.82-6 0-3.31 2.16-6 4.82-6 z"
DATA "'/>"
DATA "END"

SUB Fail (msg AS STRING)
    _DEST _CONSOLE
    PRINT msg
    SYSTEM 1
END SUB

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #2 VALUES
'   DRAW hands each control over as text in DRAW_<NAME>. DRAW_NUM# and DRAW_IN$
'   (DRAW-LAYER.BM, included at the end) read them; the second argument is the value to
'   use when the program runs without DRAW - the same as the form's own.
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
SUB ReadValues
    DIM i AS LONG, n AS STRING
    V.clock = DRAW_NUM#("CLOCK", 3)
    V.part = UCASE$(DRAW_IN$("PART", "ALL"))
    V.seed = DRAW_NUM#("SEED", 2027)
    V.pal = UCASE$(DRAW_IN$("PAL", "VGA"))
    V.dither = Clamp!(DRAW_NUM#("DITHER", 25), 0, 100) / 100
    V.pixel = Clamp!(DRAW_NUM#("PIXEL", 0), 0, 16)

    V.sky = UCASE$(DRAW_IN$("SKY", "NIGHT"))
    V.stars = Clamp!(DRAW_NUM#("STARS", 90), 0, 1000)
    V.moon = DRAW_NUM#("MOON", -1)
    V.city = DRAW_NUM#("CITY", -1)
    V.cityH = Clamp!(DRAW_NUM#("CITYH", 100), 0, 300) / 100
    V.windows = Clamp!(DRAW_NUM#("WINDOWS", 35), 0, 100) / 100
    V.tower = DRAW_NUM#("TOWER", -1)
    V.water = DRAW_NUM#("WATER", -1)
    V.logo = UCASE$(DRAW_IN$("LOGO", "MIDNIGHT"))
    V.logoFile = FormText$("LOGOFILE", "")
    V.detail = Clamp!(DRAW_NUM#("DETAIL", 56), 12, 160)
    V.logoSize = Clamp!(DRAW_NUM#("LOGOSIZE", 28), 4, 200) / 100
    V.logoX = DRAW_NUM#("LOGOX", 90) / 100
    V.logoY = DRAW_NUM#("LOGOY", 20) / 100

    V.ball = UCASE$(DRAW_IN$("BALL", "CRYSTAL"))
    V.ballMove = UCASE$(DRAW_IN$("BALLMOVE", "SMOOTH"))
    V.dropLen = Clamp!(DRAW_NUM#("DROPLEN", 20), .1, 3600)
    V.ballAt = Clamp!(DRAW_NUM#("BALLAT", 0), 0, 100) / 100
    V.ballX = DRAW_NUM#("BALLX", 72) / 100
    V.ballSize = Clamp!(DRAW_NUM#("BALLSIZE", 16), 2, 200)
    V.facets = Clamp!(DRAW_NUM#("FACETS", 7), 2, 40)
    V.spin = DRAW_NUM#("SPIN", 40)
    V.turn = DRAW_NUM#("TURN", 0)
    V.lights = UCASE$(DRAW_IN$("LIGHTS", "RAINBOW"))
    V.lightSpeed = DRAW_NUM#("LIGHTSPEED", 100) / 100
    V.ballInk = HexColor~&(DRAW_IN$("BALLINK", "#55FFFF"), &HFF55FFFF)
    V.ballInk2 = HexColor~&(DRAW_IN$("BALLINK2", "#FF55FF"), &HFFFF55FF)
    V.beams = Clamp!(DRAW_NUM#("BEAMS", 10), 0, 64)
    V.beamLight = Clamp!(DRAW_NUM#("BEAMLIGHT", 30), 0, 200) / 100
    V.glow = Clamp!(DRAW_NUM#("GLOW", 60), 0, 200) / 100
    V.flash = Clamp!(DRAW_NUM#("FLASH", 80), 0, 100) / 100

    V.counter = UCASE$(DRAW_IN$("COUNTER", "AUTO"))
    V.final = Clamp!(DRAW_NUM#("FINAL", 10), 0, 99)
    V.countStyle = UCASE$(DRAW_IN$("COUNTSTYLE", "CHROME"))
    V.countX = DRAW_NUM#("COUNTX", 33) / 100
    V.countY = DRAW_NUM#("COUNTY", 36) / 100
    V.countSize = Clamp!(DRAW_NUM#("COUNTSIZE", 100), 5, 400) / 100
    V.punch = Clamp!(DRAW_NUM#("PUNCH", 60), 0, 200) / 100
    V.countInk = HexColor~&(DRAW_IN$("COUNTINK", "#FFFF55"), &HFFFFFF55)
    V.countInk2 = HexColor~&(DRAW_IN$("COUNTINK2", "#FF5555"), &HFFFF5555)
    V.message = FormText$("MESSAGE", "HAPPY|NEW YEAR")
    V.msgSize = Clamp!(DRAW_NUM#("MSGSIZE", 85), 5, 400) / 100
    V.msgFor = Clamp!(DRAW_NUM#("MSGFOR", 5), 0, 900)
    V.year = FormText$("YEAR", "2027")
    V.confetti = Clamp!(DRAW_NUM#("CONFETTI", 80), 0, 2000)

    V.show = UCASE$(DRAW_IN$("SHOW", "AUTO"))
    V.shells = "|" + UCASE$(FormText$("SHELLS", "PEONY|CHRYSANTHEMUM|WILLOW|RING|SATURN|PALM|CROSSETTE|CRACKLE|STROBE|HEART|STAR|SPIRAL")) + "|"
    V.scheme = UCASE$(DRAW_IN$("SCHEME", "PARTY"))
    V.own = DRAW_IN$("OWN1", "#FF5555") + "," + DRAW_IN$("OWN2", "#FFFFFF") + "," + DRAW_IN$("OWN3", "#5555FF")
    V.preLen = Clamp!(DRAW_NUM#("PRELEN", 60), 0, 3600)
    V.preRate = Clamp!(DRAW_NUM#("PRERATE", .4), 0, 20)
    V.hush = DRAW_NUM#("HUSH", 0)
    V.rate = Clamp!(DRAW_NUM#("RATE", 1.6), 0, 20)
    V.showLen = Clamp!(DRAW_NUM#("SHOWLEN", 25), 0, 900)
    V.finale = Clamp!(DRAW_NUM#("FINALE", 6), 0, 120)
    V.finaleRate = Clamp!(DRAW_NUM#("FINALERATE", 5), 0, 40)
    V.amount = Clamp!(DRAW_NUM#("AMOUNT", 100), 0, 100) / 100
    V.salvo = Clamp!(DRAW_NUM#("SALVO", 5), 0, 30)
    V.words = FormText$("WORDS", "2027|QB64PE")
    V.wordsEvery = Clamp!(DRAW_NUM#("WORDSEVERY", 7), 0, 600)
    V.ending = UCASE$(DRAW_IN$("ENDING", "DRONES"))
    V.droneLen = Clamp!(DRAW_NUM#("DRONELEN", 30), 2, 120)
    V.droneSize = Clamp!(DRAW_NUM#("DRONESIZE", 100), 20, 300) / 100
    V.flap = Clamp!(DRAW_NUM#("FLAP", 100), 0, 300) / 100
    V.routine = DRAW_IN$("ROUTINE", "OUTLINE LOGO * * * YEAR LOGO")
    V.dances = UCASE$(DRAW_IN$("DANCES", "SPHERE|GALAXY|HELIX|WAVE|HEART|CUBE|TORUS|ATOM|SWARM|FLOWER|TUNNEL"))
    V.danceSpeed = Clamp!(DRAW_NUM#("DANCESPEED", 100), -400, 400) / 100
    V.droneInk = UCASE$(DRAW_IN$("DRONEINK", "RAINBOW"))
    V.spread = Clamp!(DRAW_NUM#("SPREAD", 90), 0, 200) / 100
    V.high = DRAW_NUM#("HIGH", 14) / 100
    V.low = DRAW_NUM#("LOW", 48) / 100

    V.shellSize = Clamp!(DRAW_NUM#("SHELLSIZE", 100), 5, 500) / 100
    V.sparks = Clamp!(DRAW_NUM#("SPARKS", 100), 5, 500) / 100
    V.gravity = DRAW_NUM#("GRAVITY", 100) / 100
    V.wind = DRAW_NUM#("WIND", 0)
    V.drag = Clamp!(DRAW_NUM#("DRAG", 100), 10, 500) / 100
    V.trail = Clamp!(DRAW_NUM#("TRAIL", 100), 0, 400) / 100
    V.life = Clamp!(DRAW_NUM#("LIFE", 100), 10, 500) / 100
    V.twinkle = Clamp!(DRAW_NUM#("TWINKLE", 30), 0, 100) / 100
    V.lift = Clamp!(DRAW_NUM#("LIFT", 1.2), 0, 5)
    V.light = Clamp!(DRAW_NUM#("LIGHT", 100), 0, 300) / 100

    FOR i = 1 TO 4 ' the heroes: H1ON, H1KIND, H1AT ...
        n = "H" + _TOSTR$(i)
        HR(i).used = DRAW_NUM#(n + "ON", 0)
        HR(i).kind = UCASE$(DRAW_IN$(n + "KIND", "WILLOW"))
        HR(i).at = DRAW_NUM#(n + "AT", i * 2)
        HR(i).every = Clamp!(DRAW_NUM#(n + "EVERY", 0), 0, 600)
        HR(i).x = DRAW_NUM#(n + "X", i * 20)
        HR(i).y = DRAW_NUM#(n + "Y", 30)
        HR(i).size = DRAW_NUM#(n + "SIZE", 50)
        HR(i).ink = UCASE$(DRAW_IN$(n + "INK", "GOLD"))
    NEXT

    V.script = FormText$("SCRIPT", "")
    V.showFile = FormText$("SHOWFILE", "")

    V.wavOn = DRAW_NUM#("WAVON", 0)
    V.wavFile = FormText$("WAVFILE", "BALLDROP.wav")
    V.wavFrom = DRAW_NUM#("WAVFROM", -20)
    V.wavLen = Clamp!(DRAW_NUM#("WAVLEN", 85), 1, 600)
    V.volume = Clamp!(DRAW_NUM#("VOLUME", 80), 0, 200) / 100
    V.vBoom = Clamp!(DRAW_NUM#("VBOOM", 100), 0, 200) / 100
    V.vWhistle = Clamp!(DRAW_NUM#("VWHISTLE", 60), 0, 200) / 100
    V.vCrackle = Clamp!(DRAW_NUM#("VCRACKLE", 80), 0, 200) / 100
    V.vTick = Clamp!(DRAW_NUM#("VTICK", 100), 0, 200) / 100
    V.vBell = Clamp!(DRAW_NUM#("VBELL", 100), 0, 200) / 100
    V.vCrowd = Clamp!(DRAW_NUM#("VCROWD", 70), 0, 200) / 100
    V.vMusic = Clamp!(DRAW_NUM#("VMUSIC", 70), 0, 200) / 100
    V.vDrone = Clamp!(DRAW_NUM#("VDRONE", 80), 0, 200) / 100
    V.musicAt = DRAW_NUM#("MUSICAT", 2)
    V.tempo = Clamp!(DRAW_NUM#("TEMPO", 116), 30, 300)
END SUB

' Text that may be empty on purpose (MESSAGE with nothing in it = no message): "" counts
' when DRAW, a form or the command line gave it, else dflt
FUNCTION FormText$ (nm AS STRING, dflt AS STRING)
    DIM isGiven AS LONG
    ' DRAW gives every value or, the first time, before its form was read, none: CLOCK tells
    isGiven = LEN(ENVIRON$("DRAW_OUTPUT")) > 0 _ANDALSO LEN(ENVIRON$("DRAW_CLOCK")) > 0
    IF GIVEN = "ALL" _ORELSE INSTR(GIVEN, "|" + nm + "|") > 0 THEN isGiven = -1
    FormText$ = ENVIRON$("DRAW_" + nm)
    IF isGiven = 0 _ANDALSO LEN(ENVIRON$("DRAW_" + nm)) = 0 THEN FormText$ = dflt
END FUNCTION

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #3 THE PICTURE
'   Back to front. PART picks one of them, on a see-through layer, so you can stack
'   several of these layers and give each its own keys, opacity or live effects.
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
SUB DrawShow (img AS LONG)
    DIM pic AS LONG, z AS LONG, all AS LONG, sky AS LONG, city AS LONG, shells AS LONG, ball AS LONG, count AS LONG
    T = V.clock
    ' the picture is drawn small and blown up in whole steps, so its pixels stay square and
    ' crisp at any size: PIXEL 0 = as big as keeps it about 200 rows high
    z = V.pixel: IF z < 1 THEN z = _MAX(1, INT(_HEIGHT(img) / 200))
    W = _MAX(8, -INT(-_WIDTH(img) / z)): H = _MAX(8, -INT(-_HEIGHT(img) / z))
    U = H / 200
    GROUND = H: IF V.water THEN GROUND = INT(H * .9)
    REDIM LR(0 TO W * H - 1) AS SINGLE, LG(0 TO W * H - 1) AS SINGLE, LB(0 TO W * H - 1) AS SINGLE

    all = V.part = "ALL"
    sky = all OR V.part = "SKY" OR V.part = "BACKDROP"
    city = all OR V.part = "CITY" OR V.part = "BACKDROP"
    shells = all OR V.part = "FIREWORKS"
    ball = all OR V.part = "BALL"
    count = all OR V.part = "COUNTDOWN"

    MakeShells W, H
    pic = _NEWIMAGE(W, H, 32)
    _DEST pic
    CLS , _RGBA32(0, 0, 0, 0)
    IF sky THEN SkyDraw pic
    IF shells THEN FireworksDraw: LightAdd pic
    IF ball THEN BeamsDraw: LightAdd pic
    IF city THEN CityDraw
    IF ball THEN BallDraw: LightAdd pic
    IF city OR sky THEN LogoDraw
    IF city _ANDALSO V.water THEN WaterDraw pic
    IF count THEN CountDraw: ConfettiDraw
    IF sky _ANDALSO T >= 0 _ANDALSO V.flash > 0 THEN ' midnight: a white flash over everything
        LINE (0, 0)-(W - 1, H - 1), _RGBA32(255, 255, 255, 255 * V.flash * EXP(-T * 7)), BF
    END IF
    ToPalette pic

    _DEST img
    CLS , _RGBA32(0, 0, 0, 0)
    _DONTBLEND
    _PUTIMAGE (0, 0)-(W * z - 1, H * z - 1), pic, img
    _BLEND
    _FREEIMAGE pic
END SUB

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #4 THE CITY
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
SUB SkyDraw (pic AS LONG)
    DIM y AS LONG, x AS LONG, i AS LONG, j AS LONG, f AS SINGLE, a AS SINGLE, r AS LONG
    DIM top AS _UNSIGNED LONG, mid AS _UNSIGNED LONG, low AS _UNSIGNED LONG
    SELECT CASE V.sky
        CASE "NONE": EXIT SUB
        CASE "BLACK": top = &HFF000000: mid = top: low = top
        CASE "DUSK": top = &HFF100828: mid = &HFF50186A: low = &HFFE06030
        CASE "VIOLET": top = &HFF08001A: mid = &HFF280A50: low = &HFF782090
        CASE "TEAL": top = &HFF000810: mid = &HFF002838: low = &HFF087070
        CASE ELSE: top = &HFF000008: mid = &HFF040428: low = &HFF202060 ' NIGHT
    END SELECT
    FOR y = 0 TO GROUND - 1
        f = y / GROUND
        IF f < .55 THEN LINE (0, y)-(W - 1, y), Mix~&(top, mid, f / .55) ELSE LINE (0, y)-(W - 1, y), Mix~&(mid, low, (f - .55) / .45)
    NEXT
    FOR i = 1 TO V.stars ' more of them near the top; each twinkles at its own pace
        x = Rn!(V.seed, i * 3) * W
        y = Rn!(V.seed, i * 3 + 1) ^ 1.6 * GROUND * .75
        a = (.3 + .7 * Rn!(V.seed, i * 3 + 2)) * (.75 + .25 * SIN(T * (1 + 3 * Rn!(i, 77)) + i))
        PSET (x, y), _RGBA32(230, 235, 255, 255 * a)
    NEXT
    IF V.moon THEN
        r = 11 * U
        x = W * .1: y = H * .15
        LightDisc x, y, r * 2.6, 60, 70, 110
        LightAdd pic
        FOR i = -r TO r ' a crescent: what is in one circle but not in the one beside it
            FOR j = -r TO r
                IF i * i + j * j <= r * r _ANDALSO (j - r * .5) ^ 2 + (i + r * .2) ^ 2 > r * r * .8 THEN PSET (x + j, y + i), _RGB32(235, 235, 210)
            NEXT
        NEXT
    END IF
END SUB

SUB CityDraw
    DIM row AS LONG, x AS LONG, i AS LONG, bw AS LONG, bh AS LONG, top AS LONG, wx AS LONG, wy AS LONG, gx AS LONG, gy AS LONG
    DIM c AS _UNSIGNED LONG, edge AS _UNSIGNED LONG, n AS LONG
    IF V.city THEN
        FOR row = 0 TO 1 ' the far buildings, then the near ones
            x = -INT(Rn!(V.seed + row, 900) * 12 * U): i = 0
            DO WHILE x < W
                i = i + 1: n = V.seed * 7 + row * 1000 + i
                bw = (12 + 20 * Rn!(n, 1)) * U
                bh = (22 + 46 * Rn!(n, 2) ^ 1.6) * U * V.cityH
                IF row = 0 THEN bh = bh * 1.25 + 12 * U * V.cityH
                top = GROUND - bh
                IF row = 0 THEN c = &HFF101034 ELSE c = &HFF08081A
                c = Lighten~&(c, x + bw / 2, .5 + .3 * (row = 0) * -1) ' the shells light it up
                edge = Lighten~&(Mix~&(c, &HFF5560A0, .35), x + bw / 2, 1)
                LINE (x, top)-(x + bw - 1, GROUND - 1), c, BF
                LINE (x, top)-(x + bw - 1, top), edge
                LINE (x, top)-(x, GROUND - 1), Mix~&(c, edge, .4)
                IF Rn!(n, 3) < .3 THEN ' an aerial, with a red light that blinks
                    LINE (x + bw \ 2, top - 7 * U)-(x + bw \ 2, top), edge
                    IF Frac!(T * .7 + Rn!(n, 4)) < .5 THEN PSET (x + bw \ 2, top - 7 * U), _RGB32(255, 60, 60)
                END IF
                gx = _MAX(2, 3 * U): gy = _MAX(3, 4 * U)
                FOR wy = top + gy TO GROUND - 3 STEP gy
                    FOR wx = x + 2 TO x + bw - 3 STEP gx
                        ' most windows keep their light; a few go on and off
                        IF Rn!(n * 31 + wx, wy) < V.windows * (.7 + .3 * row) THEN
                            IF Rn!(n * 31 + wx, wy + 5000) > .04 _ORELSE Frac!(T * .13 + Rn!(wx, wy)) > .5 THEN
                                c = &HFFFFD070: IF Rn!(wx, wy + n) < .25 THEN c = &HFFA0C8FF
                                IF row = 0 THEN c = Mix~&(c, &HFF101034, .5)
                                PSET (wx, wy), c
                            END IF
                        END IF
                    NEXT
                NEXT
                x = x + bw + INT(Rn!(n, 5) * 2.4) * (row = 1) * -1
            LOOP
        NEXT
    END IF
    IF V.tower THEN TowerDraw
END SUB

' The tower the ball comes down on, with the year on its sign: dark until midnight.
SUB TowerDraw
    DIM x AS LONG, top AS LONG, hw AS LONG, c AS _UNSIGNED LONG, e AS _UNSIGNED LONG, y AS LONG, i AS LONG, on1 AS LONG, k AS LONG
    x = W * V.ballX: top = PoleBottom!: hw = 21 * U
    c = Lighten~&(&HFF181830, x, .6): e = Lighten~&(&HFF6870B0, x, .8)
    LINE (x - hw, top)-(x + hw, GROUND - 1), c, BF
    LINE (x - hw, top)-(x + hw, GROUND - 1), e, B
    LINE (x - hw * .6, top - 4 * U)-(x + hw * .6, top), c, BF
    LINE (x - hw * .6, top - 4 * U)-(x + hw * .6, top), e, B
    FOR i = -2 TO 2 ' the stripes of light down its front run faster after midnight
        k = x + i * hw / 3
        FOR y = top + 24 * U TO GROUND - 3 STEP 2
            on1 = Frac!((y - top) / (22 * U) - T * (.4 + .8 * -(T >= 0)) + ABS(i) * .15) < .35
            IF on1 THEN PSET (k, y), Hue~&(Frac!(i * .13 + T * .1 + .55), .8, 1) ELSE PSET (k, y), Mix~&(c, e, .4)
        NEXT
    NEXT
    ' the sign
    LINE (x - hw + 2, top + 4 * U)-(x + hw - 2, top + 20 * U), &HFF000000, BF
    LINE (x - hw + 2, top + 4 * U)-(x + hw - 2, top + 20 * U), e, B
    IF LEN(V.year) THEN
        IF T >= 0 THEN
            IF T > 1.5 _ORELSE Frac!(T * 6) < .6 THEN Letters V.year, x + .5, top + 12 * U, (hw * 2 - 8) / (LEN(V.year) * 8), 8, "SOLID", &HFFFFFF55, &HFFFFFF55, 1
            LightDisc x, top + 12 * U, hw * 1.7, 90, 80, 20
            LightAdd _DEST
        ELSE
            Letters V.year, x + .5, top + 12 * U, (hw * 2 - 8) / (LEN(V.year) * 8), 8, "SOLID", &HFF303048, &HFF303048, 1
        END IF
    END IF
END SUB

SUB LogoDraw
    DIM x AS LONG, y AS LONG, i AS LONG, s AS LONG, cx AS LONG, half AS LONG
    IF V.logo = "NEVER" _ORELSE (V.logo = "MIDNIGHT" AND T < 0) THEN EXIT SUB
    IF V.ending = "DRONES" _ANDALSO V.show <> "NONE" _ANDALSO V.logo = "MIDNIGHT" _ANDALSO T > V.showLen _ANDALSO T < ShowOver! THEN EXIT SUB ' (the drones are being it)
    ' it is drawn as big as a whole number of pixels a dot allows, so the dots stay square
    s = _MAX(1, INT(_MIN(H, W) * V.logoSize / V.detail + .5))
    cx = W * V.logoX: half = V.detail * s \ 2 + 1
    IF V.logoX > .5 _ANDALSO V.logoX <= 1 THEN cx = _MAX(half, _MIN(cx, W - half)) ' a narrow picture: not over the edge
    FOR i = 1 TO LDN
        ' it appears a row at a time, top to bottom, in the first second
        IF V.logo = "ALWAYS" _ORELSE T * 2 > LD(i).y + 1 THEN
            x = cx + INT(LD(i).x * V.detail / 2) * s: y = H * V.logoY + INT(LD(i).y * V.detail / 2) * s
            LINE (x, y)-STEP(s - 1, s - 1), LD(i).ink, BF
        END IF
    NEXT
END SUB

' The river under the city: the picture above it upside down, darker, with ripples
SUB WaterDraw (pic AS LONG)
    DIM x AS LONG, y AS LONG, sx AS LONG, sy AS LONG, d AS LONG, c AS _UNSIGNED LONG
    _SOURCE pic
    FOR y = GROUND TO H - 1
        d = y - GROUND
        FOR x = 0 TO W - 1
            sy = GROUND - 1 - d * 4 - 2 * SIN(x * .15 / U + T * 2 + d)
            sx = x + (1 + d * .12) * SIN(y * 1.9 / U + T * 3) * U
            IF sx < 0 THEN sx = 0
            IF sx > W - 1 THEN sx = W - 1
            c = POINT(sx, _MAX(0, sy))
            PSET (x, y), Mix~&(&HFF04081C, c OR &HFF000000, .75 - .3 * d / (H - GROUND))
        NEXT
    NEXT
    LINE (0, GROUND)-(W - 1, GROUND), Mix~&(&HFF04081C, &HFF5560A0, .4)
END SUB

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #5 THE BALL
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
FUNCTION PoleTop!
    PoleTop! = H * .06 + V.ballSize * U
END FUNCTION

FUNCTION PoleBottom!
    PoleBottom! = GROUND - 62 * U
END FUNCTION

' How far down the pole it is: 0 = the top, 1 = landed
FUNCTION BallDown!
    DIM p AS SINGLE, s AS SINGLE
    IF V.ballMove = "HAND" THEN BallDown! = V.ballAt: EXIT FUNCTION ' the slider (key it!)
    p = Clamp!((T + V.dropLen) / V.dropLen, 0, 1)
    IF V.ballMove = "TICK" THEN ' a step a second, each a quick slide
        s = p * V.dropLen
        p = (INT(s) + Clamp!(Frac!(s) * 4, 0, 1)) / V.dropLen
        IF p > 1 THEN p = 1
    END IF
    BallDown! = p
END FUNCTION

FUNCTION BallY!
    BallY! = PoleTop! + (PoleBottom! - 5 * U - V.ballSize * U - PoleTop!) * BallDown!
END FUNCTION

' How the lights in the ball are at row, column: this is the place to add a pattern
FUNCTION BallLight~& (row AS LONG, col AS LONG, cols AS LONG, tri AS LONG)
    DIM s AS SINGLE, k AS SINGLE
    s = T * V.lightSpeed: IF T >= 0 THEN s = s * 2 ' (twice as fast after midnight)
    SELECT CASE V.lights
        CASE "OFF": BallLight~& = &HFF9098B0
        CASE "WHITE": k = Rn!(row * 97 + col, tri + INT(s * 6)): BallLight~& = Mix~&(&HFF8090C0, &HFFFFFFFF, k)
        CASE "SPIRAL": IF Frac!(col / cols * 3 + row * .16 - s * .5) < .5 THEN BallLight~& = V.ballInk ELSE BallLight~& = V.ballInk2
        CASE "RINGS": IF Frac!(row * .25 - s * .8) < .5 THEN BallLight~& = V.ballInk ELSE BallLight~& = V.ballInk2
        CASE "SPARKLE": IF Rn!(row * 97 + col, tri + INT(s * 9) * 3) < .3 THEN BallLight~& = &HFFFFFFFF ELSE BallLight~& = Mix~&(V.ballInk, V.ballInk2, Rn!(row, col * 5 + tri))
        CASE "PULSE": BallLight~& = Mix~&(V.ballInk, V.ballInk2, .5 + .5 * SIN(s * 5 + row * .4))
        CASE ELSE: BallLight~& = Hue~&(Frac!(col / cols + row * .07 + s * .35), .75, 1) ' RAINBOW
    END SELECT
END FUNCTION

SUB BallDraw
    DIM bx AS SINGLE, by AS SINGLE, r AS SINGLE, x AS LONG, y AS LONG, nx AS SINGLE, ny AS SINGLE, nz AS SINGLE, d AS SINGLE
    DIM lat AS SINGLE, lon AS SINGLE, a AS SINGLE, b AS SINGLE, row AS LONG, col AS LONG, cols AS LONG, tri AS LONG
    DIM fu AS SINGLE, fv AS SINGLE, c AS _UNSIGNED LONG, seam AS LONG, ang AS SINGLE, rows AS LONG, g AS SINGLE
    IF V.ball = "NONE" THEN EXIT SUB
    bx = W * V.ballX: by = BallY!: r = V.ballSize * U
    c = Lighten~&(&HFF808898, bx, .7)
    LINE (bx, PoleTop! - r - 3 * U)-(bx, PoleBottom!), c ' the pole
    LINE (bx + 1, PoleTop! - r - 3 * U)-(bx + 1, PoleBottom!), Mix~&(c, &HFF000000, .5)
    ang = (T * V.spin + V.turn) / 360 * TAU
    rows = V.facets: IF V.ball = "DISCO" THEN rows = rows + 4
    ' Every pixel of the disc is a point on the front of a sphere: nx, ny, nz is the way
    ' it faces. Its latitude and longitude (turned by ang) say which facet it belongs to.
    FOR y = -INT(r) TO INT(r)
        FOR x = -INT(r) TO INT(r)
            nx = x / r: ny = y / r: d = nx * nx + ny * ny
            IF d <= 1 THEN
                nz = SQR(1 - d)
                lat = _ASIN(ny): lon = _ATAN2(nx, nz) + ang
                fv = (lat / (TAU / 2) + .5) * rows: row = INT(fv): IF row > rows - 1 THEN row = rows - 1
                cols = _MAX(3, INT(rows * 2 * COS(((row + .5) / rows - .5) * TAU / 2) + .5)) ' fewer near the poles
                fu = Frac!(lon / TAU) * cols: col = INT(fu)
                fu = fu - col: fv = fv - row
                IF V.ball = "DISCO" THEN
                    ' mirrors: each a flat square, bright when it catches one of three lights
                    lat = ((row + .5) / rows - .5) * TAU / 2: lon = (col + .5) / cols * TAU - ang
                    a = COS(lat) * SIN(lon): b = SIN(lat): g = COS(lat) * COS(lon) ' (the way the mirror faces)
                    c = Mix~&(&HFF282C40, &HFFB0B8D0, Clamp!(.25 + .45 * (g * .6 - b * .5 - a * .4) + .5 * (Rn!(row, col + 50) - .4), 0, 1))
                    d = Frac!(Rn!(row * 31 + col, 9) + ang * .8 + a * .3)
                    IF d < .16 THEN c = Mix~&(c, BallLight~&(row, col, cols, 0), .85)
                    IF d > .95 THEN c = &HFFFFFFFF
                    seam = (fu < 1.1 * cols / (TAU * r)) OR (fv < .9 * rows / (TAU / 2 * r))
                    IF seam _ANDALSO r > 9 THEN c = Mix~&(c, &HFF101020, .55)
                ELSE
                    ' crystal: triangles, lit from inside
                    IF (row + col) AND 1 THEN tri = -(fu + fv > 1) ELSE tri = -(fu > fv)
                    c = BallLight~&(row, col, cols, tri)
                    b = .55 + .45 * Rn!(row * 53 + col * 2 + tri, 3) ' (each cut a little different)
                    b = b * (.45 + .55 * nz)
                    c = Mix~&(&HFF080818, c, b)
                    IF (row + col) AND 1 THEN d = ABS(fu + fv - 1) ELSE d = ABS(fu - fv)
                    IF d < .1 _ORELSE fv < .1 THEN c = Mix~&(c, &HFFFFFFFF, .35)
                    IF Rn!(row * 53 + col * 2 + tri, INT(T * 8)) > .95 THEN c = &HFFFFFFFF ' a glint
                    d = (nx + .4) * (nx + .4) + (ny + .5) * (ny + .5)
                    IF d < .05 THEN c = Mix~&(c, &HFFFFFFFF, .7)
                END IF
                PSET (bx + x, by + y), c
            END IF
        NEXT
    NEXT
    IF V.glow > 0 THEN ' the air around it glows in its colours, brightest at midnight
        c = BallLight~&(rows \ 2, 1, rows * 2, 0)
        a = V.glow * (.6 + 1.4 * EXP(-ABS(T) * 1.5))
        LightRing bx, by, r, r * 3, _RED32(c) * a * .5, _GREEN32(c) * a * .5, _BLUE32(c) * a * .5
    END IF
END SUB

' Beams of light turning with the ball
SUB BeamsDraw
    DIM i AS LONG, bx AS SINGLE, by AS SINGLE, a AS SINGLE, x AS LONG, y AS LONG, d AS SINGLE, k AS SINGLE, b AS SINGLE, c AS _UNSIGNED LONG
    DIM ang AS SINGLE, far1 AS SINGLE, dx AS SINGLE, dy AS SINGLE
    IF V.ball = "NONE" _ORELSE V.beams = 0 _ORELSE V.beamLight <= 0 THEN EXIT SUB
    bx = W * V.ballX: by = BallY!
    ang = (T * V.spin * .35 + V.turn) / 360
    far1 = 190 * U
    FOR y = 0 TO GROUND - 1
        FOR x = 0 TO W - 1
            dx = x - bx: dy = y - by
            d = SQR(dx * dx + dy * dy)
            IF d < far1 _ANDALSO d > 1 THEN
                a = (_ATAN2(dy, dx) / TAU + ang) * V.beams
                k = ABS(Frac!(a) - .5) * 2 '         0 in the middle of a beam
                b = (1 - k * 2.6) * (1 - d / far1) * V.beamLight
                IF b > .01 THEN
                    i = INT(a) - INT(INT(a) / V.beams) * V.beams
                    c = Hue~&(Frac!(i / V.beams + .1), .6, 1)
                    IF V.lights <> "RAINBOW" THEN IF i AND 1 THEN c = V.ballInk ELSE c = V.ballInk2
                    Light x, y, _RED32(c) * b, _GREEN32(c) * b, _BLUE32(c) * b
                END IF
            END IF
        NEXT
    NEXT
END SUB

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #6 THE COUNT
'   AUTO: the clock (MM:SS), then the last FINAL seconds as big numbers, then the message.
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
SUB CountDraw
    DIM what AS STRING, n AS LONG, f AS SINGLE, s AS SINGLE, x AS SINGLE, y AS SINGLE, lines1 AS LONG, i AS LONG, m AS STRING, widest AS LONG, l AS STRING
    x = W * V.countX: y = H * V.countY
    what = V.counter
    IF what = "AUTO" THEN
        IF T >= 0 THEN
            what = "MESSAGE"
        ELSEIF -T <= V.final THEN
            what = "NUMBER"
        ELSE
            what = "CLOCK"
        END IF
    END IF
    SELECT CASE what
        CASE "CLOCK"
            l = ClockText$(-T)
            Letters l, x, y, 24 * U * V.countSize / LEN(l), 16, V.countStyle, V.countInk, V.countInk2, 1
        CASE "NUMBER"
            n = -INT(T): IF T >= 0 THEN n = 0 '    -9.5 is still "10"
            f = 1 - Frac!(-T) '                    0 .. 1 through this second
            IF Frac!(-T) = 0 THEN f = 0
            s = 7 * U * V.countSize * (1 + V.punch * (1 - Clamp!(f / .2, 0, 1)) ^ 2) ' it lands big and settles
            Letters _TOSTR$(n), x, y, s, 16, V.countStyle, V.countInk, V.countInk2, Clamp!((1 - f) * 5, 0, 1)
        CASE "MESSAGE"
            m = V.message: IF LEN(m) = 0 THEN EXIT SUB
            l = m: lines1 = 1: n = 0
            FOR i = 1 TO LEN(m) ' how many lines, and the widest
                IF MID$(m, i, 1) = "|" _ORELSE MID$(m, i, 1) = CHR$(10) THEN lines1 = lines1 + 1: n = 0 ELSE n = n + 1: widest = _MAX(widest, n)
            NEXT
            IF widest = 0 THEN EXIT SUB
            s = _MIN(3 * U, W * .62 / (widest * 8)) * V.msgSize
            m = m + "|"
            FOR i = 0 TO lines1 - 1
                n = INSTR(m, "|"): IF INSTR(m, CHR$(10)) > 0 _ANDALSO INSTR(m, CHR$(10)) < n THEN n = INSTR(m, CHR$(10))
                l = LEFT$(m, n - 1): m = MID$(m, n + 1)
                f = Clamp!((T - i * .25) * 3, 0, 1): IF V.counter <> "AUTO" THEN f = 1
                IF V.counter = "AUTO" _ANDALSO V.msgFor > 0 THEN ' it makes room for the show, and is back when that is over
                    IF T < ShowOver! THEN f = _MIN(f, Clamp!((V.msgFor - T) * 2, 0, 1)) ELSE f = Clamp!((T - ShowOver!) * 2, 0, 1)
                END IF
                IF f > 0 THEN Letters l, x, y + ((i - (lines1 - 1) / 2) * 17 + 2 * SIN(T * 2.5 + i)) * s, s * (1 + (1 - f) ^ 2), 16, V.countStyle, V.countInk, V.countInk2, f
            NEXT
    END SELECT
END SUB

' When the last of the show has gone out
FUNCTION ShowOver!
    ShowOver! = V.showLen + 1.5
    IF V.show <> "NONE" _ANDALSO V.ending = "DRONES" THEN ShowOver! = DronesFrom! + V.droneLen + 3.5
END FUNCTION

' 95 -> 01:35, 3700 -> 1:01:40, a day or more -> 2D 03:12:44
FUNCTION ClockText$ (secs AS DOUBLE)
    DIM s AS _INTEGER64, r AS STRING
    s = -INT(-secs): IF s < 0 THEN s = 0
    r = Two$((s \ 60) MOD 60) + ":" + Two$(s MOD 60)
    IF s >= 86400 THEN
        r = _TOSTR$(s \ 86400) + "D " + Two$((s \ 3600) MOD 24) + ":" + r
    ELSEIF s >= 3600 THEN
        r = _TOSTR$(s \ 3600) + ":" + r
    END IF
    ClockText$ = r
END FUNCTION

FUNCTION Two$ (n AS _INTEGER64)
    Two$ = RIGHT$("0" + _TOSTR$(n), 2)
END FUNCTION

SUB ConfettiDraw
    DIM i AS LONG, a AS SINGLE, x AS SINGLE, y AS SINGLE, speed AS SINGLE, c AS _UNSIGNED LONG
    IF T < 0 THEN EXIT SUB
    FOR i = 1 TO V.confetti
        a = T - Rn!(i, 1) * 6 '              each piece starts in the first six seconds
        IF a > 0 THEN
            speed = (18 + 26 * Rn!(i, 2)) * U
            y = a * speed - 4
            IF y < H THEN
                x = Rn!(i, 3) * W + 9 * U * SIN(a * (1 + 2 * Rn!(i, 4)) + i) + V.wind * U * a * .5
                c = Hue~&(Rn!(i, 5), .7, 1)
                IF SIN(a * 9 + i) > 0 THEN LINE (x, y)-(x + 1, y), c ELSE PSET (x, y), Mix~&(c, &HFF000000, .35) ' (it flutters)
            END IF
        END IF
    NEXT
END SUB

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #7 THE SHELLS
'   The whole show as one list, SH(1 TO SHN), made the same way every run. Nothing here
'   looks at T: a shell is in the list with the time it opens, whether or not that is now.
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
SUB MakeShells (pw AS LONG, ph AS LONG)
    DIM i AS LONG, k AS LONG, a AS SINGLE, b1 AS SINGLE, e AS SINGLE, n AS LONG, w1 AS STRING
    W = pw: H = ph: U = H / 200: SHN = 0: SCRIPTERR = ""
    IF GROUND = 0 THEN GROUND = H
    LogoLoad
    IF LEN(SCRIPTERR) THEN EXIT SUB

    IF V.show = "AUTO" _ORELSE V.show = "BOTH" THEN
        ' before midnight, a few; HUSH keeps the last count quiet
        e = 0: IF V.hush THEN e = -V.final - .5
        AutoShells -V.preLen, e, V.preRate, 1, .8
        ' midnight itself: SALVO shells side by side, all at once
        FOR i = 1 TO V.salvo
            n = SHN: AutoShell .15 + .05 * Rn!(V.seed + i, 40), 50000 + i, 1.25
            IF SHN > n THEN SH(SHN).x = W * (i - .5) / V.salvo ' (AMOUNT may have left it out)
        NEXT
        ' the show, then the finale
        AutoShells .8, V.showLen - V.finale, V.rate, 2, 1
        AutoShells V.showLen - V.finale, V.showLen, V.finaleRate, 3, 1.1
        ' the words, one after another
        IF V.wordsEvery > 0 _ANDALSO LEN(V.words) > 0 THEN
            a = 2.5: k = 0
            DO WHILE a < V.showLen - 1 _ANDALSO k < 500
                n = Pieces&(V.words, "|"): w1 = Piece$(V.words, "|", k MOD n + 1)
                NewShell "TEXT", a, W * (.3 + .4 * Rn!(V.seed + k, 71)), H * .24, 58 * U * V.shellSize, 70000 + k
                SH(SHN).word = w1
                SH(SHN).ink = SchemeInk~&(Rn!(V.seed + k, 72)): SH(SHN).ink2 = SH(SHN).ink
                a = a + V.wordsEvery: k = k + 1
            LOOP
        END IF
    END IF
    IF V.show <> "NONE" THEN ' the ending: the last thing in the sky (#8, DronesDraw)
        SELECT CASE V.ending
            CASE "LOGO": NewShell "LOGO", V.showLen + .8, W * .4, H * .36, 60 * U * V.shellSize, 79999
            CASE "DRONES"
                DronesPlan: IF LEN(SCRIPTERR) THEN EXIT SUB
                a = DronesFrom! + V.droneLen
                NewShell "BLAZE", a, DroneX!, DroneY!, DroneR!, 79999: SH(SHN).lift = 0: SH(SHN).ink = &HFFFF7D00
                k = 0
                FOR i = 1 TO LSN ' the logo's own shapes, thrown out over the sky, each a shell in its own colour
                    IF Lamp~&(LS(i).ink) <> 0 _ANDALSO k < 12 THEN k = k + 1
                NEXT
                n = 0
                FOR i = 1 TO LSN
                    IF Lamp~&(LS(i).ink) <> 0 _ANDALSO n < 12 THEN
                        n = n + 1
                        NewShell "SHAPE", a + 1.5 + n * .18, W * (n - .5) / k, H * (.2 + .22 * (n AND 1)), 24 * U * V.shellSize, 79950 + i
                        SH(SHN).word = _TOSTR$(i)
                    END IF
                NEXT
                FOR i = 1 TO 14 ' and everything at once, from the logo outwards
                    b1 = ABS(i - 7.5) / 7
                    NewShell Piece$("CHRYSANTHEMUM|WILLOW|CROSSETTE|PALM|CRACKLE", "|", 1 + i MOD 5), a + .15 + b1 * .9, W * (.04 + .92 * (i - 1) / 13), H * (.2 + .25 * Rn!(i, 75)), (40 + 18 * Rn!(i, 76)) * U * V.shellSize, 79900 + i
                    SH(SHN).ink = Ink~&(Piece$("RED,GOLD,ORANGE,YELLOW,WHITE", ",", 1 + i MOD 5), 0): SH(SHN).ink2 = &HFFFF4100
                NEXT
        END SELECT
    END IF

    FOR i = 1 TO 4 ' the heroes, once or every so many seconds
        IF HR(i).used _ANDALSO V.show <> "NONE" THEN
            a = HR(i).at: k = 0
            DO
                NewShell HR(i).kind, a, W * HR(i).x / 100, H * HR(i).y / 100, HR(i).size * U * V.shellSize, 80000 + i * 1000 + k
                SH(SHN).ink = Ink~&(HR(i).ink, i * 7 + k): SH(SHN).ink2 = SH(SHN).ink
                IF HR(i).kind = "TEXT" THEN SH(SHN).word = V.year
                IF HR(i).every <= 0 THEN EXIT DO
                a = a + HR(i).every: k = k + 1
            LOOP UNTIL a > V.showLen _ORELSE k > 999
        END IF
    NEXT

    IF V.show = "SCRIPT" _ORELSE V.show = "BOTH" THEN ReadScript
END SUB

' RATE shells a second from a to b, evenly but not too evenly
SUB AutoShells (a AS SINGLE, b AS SINGLE, rate1 AS SINGLE, group AS LONG, size AS SINGLE)
    DIM i AS LONG, n AS LONG
    IF b <= a _ORELSE rate1 <= 0 THEN EXIT SUB
    n = INT((b - a) * rate1)
    FOR i = 0 TO n - 1
        AutoShell a + (i + .8 * Rn!(V.seed + group * 100 + i, 41)) / rate1, group * 10000 + i, size
    NEXT
END SUB

' One shell of the automatic show: all of it from its number, so shell 12 stays the same
' shell when RATE or anything else changes
SUB AutoShell (at1 AS SINGLE, id AS LONG, size AS SINGLE)
    DIM s AS LONG, x AS SINGLE, y AS SINGLE, b AS SINGLE, kind AS STRING, n AS LONG
    s = V.seed * 13 + id
    n = Pieces&(V.shells, "|") - 2 ' (V.shells is |A|B|C|)
    IF n < 1 _ORELSE V.shells = "||" THEN EXIT SUB
    ' AMOUNT thins the show out: every shell has a rank, and fades as AMOUNT passes it
    b = Clamp!((V.amount * 1.1 - Rn!(s, 6)) * 10, 0, 1)
    kind = Piece$(V.shells, "|", 2 + INT(Rn!(s, 1) * n))
    x = W * (.5 + (Rn!(s, 2) - .5) * V.spread)
    y = H * (V.high + (V.low - V.high) * Rn!(s, 3))
    NewShell kind, at1, x, y, (30 + 24 * Rn!(s, 4)) * U * size * V.shellSize, s
    SH(SHN).bright = b
    SH(SHN).ink = SchemeInk~&(Rn!(s, 5))
    SH(SHN).ink2 = SH(SHN).ink: IF Rn!(s, 7) < .4 THEN SH(SHN).ink2 = SchemeInk~&(Rn!(s, 8)) ' some change colour
END SUB

SUB NewShell (kind AS STRING, at1 AS SINGLE, x AS SINGLE, y AS SINGLE, size AS SINGLE, seed AS LONG)
    IF SHN < MAXSHELLS THEN SHN = SHN + 1 ' (full: the last one is used again)
    SH(SHN).kind = kind: SH(SHN).t = at1: SH(SHN).lift = V.lift
    SH(SHN).x = x: SH(SHN).y = y: SH(SHN).size = _MAX(1, size): SH(SHN).seed = seed
    SH(SHN).ink = &HFFFFFFFF: SH(SHN).ink2 = &HFFFFFFFF
    SH(SHN).bright = 1: SH(SHN).sparks = 1: SH(SHN).life = 1: SH(SHN).gravity = 1: SH(SHN).trail = 1
    SH(SHN).word = ""
END SUB

' What makes one kind of shell unlike another: how many sparks, how long they live, how
' much they fall, how long their trails are, how soon the air stops them
SUB KindOf (kind AS STRING, sparks AS LONG, life AS SINGLE, fall1 AS SINGLE, trail AS SINGLE, drag AS SINGLE)
    sparks = 130: life = 2.1: fall1 = 1: trail = .25: drag = 2.6 '  PEONY: a round ball of sparks
    SELECT CASE kind
        CASE "CHRYSANTHEMUM": sparks = 70: life = 2.5: trail = 1 '           ... that leave trails
        CASE "WILLOW": sparks = 54: life = 3.8: fall1 = 1.3: trail = 2.6: drag = 2.1
        CASE "PALM": sparks = 13: life = 2.3: fall1 = 1.6: trail = 3: drag = 2
        CASE "RING": sparks = 44: life = 1.8: trail = .4
        CASE "SATURN": sparks = 110: life = 1.9
        CASE "CROSSETTE": sparks = 12: life = 1.9: trail = 1.4: drag = 2
        CASE "CRACKLE": sparks = 60: life = 2.4: trail = .2
        CASE "STROBE": sparks = 110: life = 3.4: fall1 = .7: trail = 0: drag = 3
        CASE "HEART", "STAR": sparks = 72: life = 2: fall1 = .6: trail = .3: drag = 3.4
        CASE "SPIRAL": sparks = 84: life = 2: fall1 = .6: trail = .6: drag = 3
        CASE "BLAZE": sparks = 0: life = 5: fall1 = .55: trail = 1: drag = 1.5 ' (the drones' logo, blowing up)
        CASE "TEXT", "LOGO": sparks = 0: life = 3: fall1 = .22: trail = 0: drag = 5
        CASE "TRACE", "SHAPE": sparks = 0: life = 3: fall1 = .5: trail = .5: drag = 4
    END SELECT
END SUB

FUNCTION KindOk% (kind AS STRING)
    KindOk% = INSTR("|PEONY|CHRYSANTHEMUM|WILLOW|PALM|RING|SATURN|CROSSETTE|CRACKLE|STROBE|HEART|STAR|SPIRAL|TEXT|LOGO|TRACE|SHAPE|BLAZE|", "|" + kind + "|") > 0
END FUNCTION

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #8 FIREWORKS
'   A spark that leaves the middle at speed v, slowed by the air, is after t seconds at
'       v * Reach(t)      Reach(t) = (1 - e^(-drag * t)), 1 once it has stopped
'   and has fallen
'       g * Fall(t)       Fall(t)  = (t - (1 - e^(-drag * t)) / drag) / drag
'   Two formulas instead of a loop that moves it: we can ask for any t, at any time, in
'   any order. A trail is the same spark asked for a little earlier.
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
FUNCTION Reach! (tt AS SINGLE, drag AS SINGLE)
    Reach! = 1 - EXP(-drag * tt)
END FUNCTION

FUNCTION Fall! (tt AS SINGLE, drag AS SINGLE)
    Fall! = (tt - (1 - EXP(-drag * tt)) / drag) / drag
END FUNCTION

SUB FireworksDraw
    DIM i AS LONG, sparks AS LONG, life AS SINGLE, fall1 AS SINGLE, trail AS SINGLE, drag AS SINGLE
    FOR i = 1 TO SHN
        KindOf SH(i).kind, sparks, life, fall1, trail, drag
        IF T >= SH(i).t - SH(i).lift _ANDALSO T < SH(i).t + life * V.life * SH(i).life _ANDALSO SH(i).bright > .01 THEN
            IF T < SH(i).t THEN RocketDraw i ELSE ShellDraw i
        END IF
    NEXT
    IF V.ending = "DRONES" _ANDALSO V.show <> "NONE" THEN DronesDraw
END SUB

' THE DRONES. One for every lit dot of the logo, in a routine of scenes: ROUTINE lists them,
'   OUTLINE LOGO * * * YEAR LOGO
' and the drones fly from each to the next. * is one of the ticked DANCES, by chance (SEED);
' words in "quotes" are written in the sky. After the last scene they blow up: a BLAZE.
FUNCTION DronesFrom!: DronesFrom! = V.showLen + 1.5: END FUNCTION
FUNCTION DroneX!: DroneX! = W * .5: END FUNCTION
FUNCTION DroneY!: DroneY! = H * .37: END FUNCTION
FUNCTION DroneR!: DroneR! = 60 * U * V.droneSize: END FUNCTION ' half the logo's size

SUB DronesPlan ' ROUTINE into scenes, each with the time it starts
    DIM i AS LONG, c AS STRING, cur AS STRING, q AS LONG, n AS LONG, k AS LONG, all AS SINGLE, was AS STRING, d AS STRING
    SCN = 0: n = Pieces&(V.dances, "|")
    FOR i = 1 TO LEN(V.routine) + 1
        c = MID$(V.routine + " ", i, 1)
        IF c = CHR$(34) THEN q = NOT q
        IF q = 0 _ANDALSO INSTR(" ,|" + CHR$(10) + CHR$(13), c) > 0 THEN
            IF LEN(cur) > 0 _ANDALSO SCN < 40 THEN
                SCN = SCN + 1: SC(SCN).word = ""
                IF LEFT$(cur, 1) = CHR$(34) THEN
                    SC(SCN).kind = "TEXT": SC(SCN).word = _TRIM$(MID$(cur, 2, LEN(cur) - 2))
                ELSEIF UCASE$(cur) = "YEAR" THEN
                    SC(SCN).kind = "TEXT": SC(SCN).word = V.year
                ELSEIF cur = "*" THEN
                    k = INT(Rn!(V.seed + SCN, 87) * n) ' (not the same one twice in a row)
                    d = Piece$(V.dances, "|", k + 1): IF d = was THEN d = Piece$(V.dances, "|", (k + 1) MOD n + 1)
                    SC(SCN).kind = d: was = d
                ELSE
                    SC(SCN).kind = UCASE$(cur)
                END IF
                IF INSTR("|OUTLINE|LOGO|TEXT|SPHERE|GALAXY|HELIX|WAVE|HEART|CUBE|TORUS|ATOM|SWARM|FLOWER|TUNNEL|", "|" + SC(SCN).kind + "|") = 0 THEN SCRIPTERR = "ROUTINE: WHAT IS " + SC(SCN).kind + "?": EXIT SUB
            END IF
            cur = ""
        ELSE
            cur = cur + c
        END IF
    NEXT
    IF q THEN SCRIPTERR = "ROUTINE: A " + CHR$(34) + " IS MISSING": EXIT SUB
    IF SCN = 0 THEN SCN = 1: SC(1).kind = "LOGO"
    all = SCN + .4 ' (the last one is a little longer)
    FOR i = 1 TO SCN: SC(i).at = DronesFrom! + V.droneLen * (i - 1) / all: NEXT
    SC(SCN + 1).at = DronesFrom! + V.droneLen
END SUB

SUB DronesDraw
    DIM s AS LONG, n AS LONG, r AS SINGLE, secs AS SINGLE, f AS SINGLE, late AS SINGLE, b AS SINGLE, big AS SINGLE, white AS SINGLE
    DIM x AS SINGLE, y AS SINGLE, z AS SINGLE, x1 AS SINGLE, y1 AS SINGLE, z1 AS SINGLE, c AS _UNSIGNED LONG, c1 AS _UNSIGNED LONG
    IF T <= DronesFrom! _ORELSE T >= SC(SCN + 1).at THEN EXIT SUB
    s = 1: DO WHILE s < SCN _ANDALSO T >= SC(s + 1).at: s = s + 1: LOOP
    r = DroneR!: big = r * 2 / V.detail
    secs = _MIN(1.8, (SC(s + 1).at - SC(s).at) * .55) '     how long they take to change places
    white = Clamp!(1 - (SC(SCN + 1).at - T) / 1.2, 0, 1) '  whiter and whiter in the last second
    DroneLetters s: IF s > 1 THEN DroneLetters s - 1
    FOR n = 1 TO LDN
        IF LD(n).lit THEN
            DronePlace s, n, T, x, y, z, c
            late = Rn!(n, 80) * .35 ' (they do not all set off at once)
            f = Ease!((T - SC(s).at - late * secs) / (secs * .65))
            IF f < 1 THEN
                IF s = 1 THEN ' up from behind the city, blinking
                    x1 = (Rn!(n, 81) - .5) * W * 1.1 / r: y1 = (GROUND - 30 * U - DroneY!) / r: z1 = 0: c1 = &HFF98A0B8
                    IF Rn!(n, INT(T * 6)) < .25 THEN c1 = &HFF404860
                    IF f <= 0 THEN c = 0
                ELSE
                    DronePlace s - 1, n, T, x1, y1, z1, c1
                END IF
                ' over there in a curve of its own
                x = x1 + (x - x1) * f + SIN(f * TAU / 2) * (Rn!(n, 82) - .5) * .7
                y = y1 + (y - y1) * f + SIN(f * TAU / 2) * (Rn!(n, 86) - .5) * .5
                z = z1 + (z - z1) * f
                IF c THEN c = Mix~&(c1, c, f)
            END IF
            IF c THEN
                b = .82 + .3 * z '                                 the nearer, the brighter
                IF white > 0 THEN c = Mix~&(c, &HFFFFFFFF, white): b = b * (1 + SIN(T * 45) * .35 * white) + white * .7
                x = DroneX! + x * r: y = DroneY! + y * r
                Light x, y, _RED32(c) * b, _GREEN32(c) * b, _BLUE32(c) * b
                IF big > 1.6 THEN ' a big logo: a little glow between the dots
                    b = b * .3
                    Light x + 1, y, _RED32(c) * b, _GREEN32(c) * b, _BLUE32(c) * b
                    Light x, y + 1, _RED32(c) * b, _GREEN32(c) * b, _BLUE32(c) * b
                END IF
            END IF
        END IF
    NEXT
END SUB

' Where drone n is in scene s at time tt: x, y -1 to 1 (the logo's size; a dance may be
' wider), z -1 far to 1 near. A new dance is a CASE here, and its name in DronesPlan.
SUB DronePlace (s AS LONG, n AS LONG, tt AS SINGLE, x AS SINGLE, y AS SINGLE, z AS SINGLE, c AS _UNSIGNED LONG)
    DIM k AS SINGLE, a AS SINGLE, b AS SINGLE, q AS SINGLE, r AS SINGLE, i AS LONG, m AS LONG, tone AS SINGLE, r1 AS SINGLE, r2 AS SINGLE, slot AS LONG, f AS SINGLE
    k = (n - .5) / LDN '                     0 to 1 through the drones
    a = (tt - SC(s).at) * V.danceSpeed '     the dance's own time
    r1 = Rn!(n, 88): r2 = Rn!(n, 89): z = 0: tone = k
    SELECT CASE SC(s).kind
        CASE "OUTLINE" ' the logo's vectors
            i = 1 + INT((n - 1) * (LON / LDN)): x = LO(i).x: y = LO(i).y
            c = Mix~&(&HFFFFFFFF, Lamp~&(LO(i).ink), .35): EXIT SUB
        CASE "LOGO" ' its wings beat: the further out, the more
            x = LD(n).x: y = LD(n).y
            b = SIN((tt - SC(s).at) * 4.4) * V.flap * Clamp!((tt - SC(s).at - 1.2) * 2, 0, 1) * Clamp!((SC(s + 1).at - tt) * 2, 0, 1)
            f = Clamp!((ABS(x) - .22) / .78, 0, 1)
            y = y - b * f * f * .3
            ' the colours run out from the middle, unless it was seen before
            f = 1: IF s <= 2 THEN f = Clamp!((tt - SC(s).at - .5) * 1.6 - SQR(x * x + y * y), 0, 1)
            x = x * (1 - .1 * ABS(b) * Clamp!((ABS(x) - .22) / .78, 0, 1))
            c = Mix~&(&HFF98A0B8, Lamp~&(LD(n).ink), f): EXIT SUB
        CASE "TEXT"
            slot = s AND 1: m = TXN(slot): IF m = 0 THEN x = 0: y = 0: c = 0: EXIT SUB
            i = (n * 7) MOD m: IF n MOD 4 = 0 THEN i = INT(r1 * m)
            x = TX(slot, i) + (r1 - .5) * TXW(slot) * .7: y = TY(slot, i) + (r2 - .5) * TXW(slot) * .7
            y = y + .05 * SIN(a * 3 + x * 3): tone = x * .3
        CASE "SPHERE" ' a globe that turns
            y = 1 - 2 * k: r = SQR(1 - y * y): b = n * 2.39996 + a * 1.4
            x = COS(b) * r: z = SIN(b) * r
            tone = y * .5: Tilt y, z, .4
        CASE "GALAXY" ' three arms; the middle turns faster
            r = SQR(k): b = r * 5 + (n MOD 3) * TAU / 3 - a * (2 - r) + (r1 - .5) * .5
            x = COS(b) * r * 1.4: z = SIN(b) * r: y = (r2 - .5) * .22 * (1 - r)
            tone = r: Tilt y, z, .55
        CASE "HELIX" ' two strands, and the rungs between
            x = (k * 2 - 1) * 1.7: b = x * 3.4 + a * 2.2
            IF n MOD 7 = 0 THEN
                b = INT(x * 7) / 7 * 3.4 + a * 2.2: x = INT(x * 7) / 7: q = r1 * 2 - 1: tone = .5
            ELSE
                q = 1: tone = .1: IF n AND 1 THEN q = -1: tone = .9
            END IF
            y = COS(b) * .5 * q: z = SIN(b) * q
        CASE "WAVE" ' a sea of lights
            m = INT(SQR(LDN * 3)): q = (n MOD m) / m * 2 - 1: r = INT(n / m) / (LDN / m) * 2 - 1
            z = r: b = SIN(q * 5 + a * 3) * .5 + SIN(r * 4 - a * 2.2 + q * 2) * .5
            x = q * (1.45 + .4 * r): y = .15 + r * .4 - b * .22: tone = b * .3
        CASE "HEART" ' it beats twice, and rests
            b = (r1 + INT(k * 60) / 60) * TAU: r = SQR(r2): IF n MOD 3 = 0 THEN r = 1
            q = 1 + .16 * (EXP(-Frac!(a) * 6) + .7 * EXP(-Frac!(a - .25) * 6)): r = r * q * .85
            x = SIN(b) ^ 3 * r: y = -(13 * COS(b) - 5 * COS(2 * b) - 2 * COS(3 * b) - COS(4 * b)) / 16 * r: tone = r2 * .1
        CASE "CUBE" ' twelve edges
            i = n MOD 12: q = r1 * 2 - 1: r = (i AND 1) * 2 - 1: b = ((i \ 2) AND 1) * 2 - 1
            SELECT CASE i \ 4
                CASE 0: x = q: y = r: z = b
                CASE 1: x = r: y = q: z = b
                CASE 2: x = r: y = b: z = q
            END SELECT
            x = x * .62: y = y * .62: z = z * .62: tone = i / 12
            Tilt x, z, a * 1.2: Tilt y, z, a * .7
        CASE "TORUS" ' a ring that tumbles
            b = r1 * TAU + a * .6: q = r2 * TAU + a * 2: r = .72 + .28 * COS(q)
            x = COS(b) * r: y = SIN(b) * r: z = SIN(q) * .28: tone = r1
            Tilt y, z, a * .9: Tilt x, z, .5
        CASE "ATOM" ' a kernel, and three orbits with a bright one on each
            IF n MOD 6 = 0 THEN
                y = (r1 * 2 - 1): r = SQR(1 - y * y): b = r2 * TAU + a * 3
                x = COS(b) * r * .2: z = SIN(b) * r * .2: y = y * .2: tone = 0
            ELSE
                i = n MOD 3: b = r1 * TAU - a * 2.4: x = COS(b): y = SIN(b) * .3: z = SIN(b)
                q = x: r = i * TAU / 6: x = q * COS(r) - y * SIN(r): y = q * SIN(r) + y * COS(r)
                tone = .3 + i * .22: z = z - Frac!(r1) * 1.3 + .6
            END IF
        CASE "SWARM" ' a flock: each follows the same way through the air, a little later than the last
            b = a * 1.1 - k * 2.2
            x = SIN(b * 1.3) * 1.2 + SIN(b * 2.9 + 1) * .3 + (r1 - .5) * (.35 + .25 * SIN(b * 1.7))
            y = SIN(b * 1.9 + .6) * .5 + SIN(b * 3.7) * .15 + (r2 - .5) * (.3 + .2 * SIN(b * 2.3))
            z = COS(b * 1.3) * .8: tone = k
        CASE "FLOWER" ' it opens and closes as it turns
            b = r1 * TAU: q = .35 + .65 * ABS(COS(b * 3)): q = q * (.75 + .25 * SIN(a * 2)) * SQR(.15 + .85 * r2)
            x = COS(b + a * .7) * q * 1.05: y = SIN(b + a * .7) * q * 1.05: tone = r2 * .5: z = .3 - q * .5
        CASE "TUNNEL" ' rings that come at you
            i = n MOD 12: q = Frac!(i / 12 + a * .35): r = .12 / (1.05 - q)
            b = INT(r1 * 60) / 60 * TAU + i * .3 + a * .5
            r = _MIN(r, 1.7): x = COS(b) * r + SIN(a + q * 3) * .25 * (1 - q): y = SIN(b) * r * .8: z = q * 2 - 1.2: tone = i / 12
    END SELECT
    SELECT CASE V.droneInk
        CASE "LOGO": c = Lamp~&(LD(n).ink)
        CASE "SCHEME": c = SchemeInk~&(Frac!(tone * .999 + 10))
        CASE ELSE: c = Hue~&(Frac!(tone + tt * .12 + 10), .72, 1)
    END SELECT
END SUB

SUB Tilt (a AS SINGLE, b AS SINGLE, ang AS SINGLE) ' turn two of x, y, z round the third
    DIM a1 AS SINGLE
    a1 = a * COS(ang) - b * SIN(ang): b = a * SIN(ang) + b * COS(ang): a = a1
END SUB

SUB DroneLetters (s AS LONG) ' the dots of scene s's words (two scenes are on at a time: two slots)
    DIM g AS LONG, os AS LONG, x AS LONG, y AS LONG, l AS STRING, slot AS LONG, n AS LONG
    IF SC(s).kind <> "TEXT" THEN EXIT SUB
    l = LEFT$(SC(s).word, 40): slot = s AND 1: TXN(slot) = 0: IF LEN(l) = 0 THEN EXIT SUB
    TXW(slot) = _MIN(.075, 3.3 / (LEN(l) * 8))
    g = Glyphs&(l, 16): os = _SOURCE: _SOURCE g
    FOR y = 0 TO 15: FOR x = 0 TO LEN(l) * 8 - 1
            IF _RED32(POINT(x, y)) > 128 _ANDALSO n < 5120 THEN TX(slot, n) = (x + .5 - LEN(l) * 4) * TXW(slot): TY(slot, n) = (y - 7.5) * TXW(slot): n = n + 1
    NEXT: NEXT
    TXN(slot) = n
    _SOURCE os: _FREEIMAGE g
END SUB

FUNCTION Ease! (f AS SINGLE) ' 0 to 1, slow at both ends
    DIM k AS SINGLE
    k = Clamp!(f, 0, 1): Ease! = k * k * (3 - 2 * k)
END FUNCTION

' The rocket on its way up: fast at first, slow at the top
SUB RocketDraw (i AS LONG)
    DIM q AS SINGLE, p AS SINGLE, j AS LONG, x0 AS SINGLE, b AS SINGLE, y AS SINGLE, x AS SINGLE
    x0 = SH(i).x + (Rn!(SH(i).seed, 60) - .5) * 40 * U
    FOR j = 0 TO 9
        q = (T - j * .025 - (SH(i).t - SH(i).lift)) / SH(i).lift
        IF q > 0 THEN
            p = 1 - (1 - q) * (1 - q)
            x = x0 + (SH(i).x - x0) * p + SIN(q * 40 + i) * .5 * U
            y = GROUND + (SH(i).y - GROUND) * p
            b = SH(i).bright * (1 - j / 10) * (1.1 - q * .5)
            Light x, y, 255 * b, 200 * b, 110 * b
        END IF
    NEXT
END SUB

' One shell, a seconds after it opened
SUB ShellDraw (i AS LONG)
    DIM a AS SINGLE, sparks AS LONG, life AS SINGLE, fall1 AS SINGLE, trail AS SINGLE, drag AS SINGLE, g AS SINGLE, wind AS SINGLE
    DIM n AS LONG, k AS LONG, dx AS SINGLE, dy AS SINGLE, lf AS SINGLE, b AS SINGLE, c AS _UNSIGNED LONG, j AS LONG, steps AS LONG
    DIM tt AS SINGLE, x AS SINGLE, y AS SINGLE, ts AS SINGLE, m AS LONG, f AS SINGLE, s AS LONG, size AS SINGLE, bb AS SINGLE
    a = T - SH(i).t: s = SH(i).seed: size = SH(i).size
    KindOf SH(i).kind, sparks, life, fall1, trail, drag
    life = life * V.life * SH(i).life
    drag = drag * V.drag
    g = 42 * U * fall1 * V.gravity * SH(i).gravity
    wind = V.wind * U * 1.5
    trail = trail * V.trail * SH(i).trail
    sparks = _MAX(3, sparks * V.sparks * SH(i).sparks)

    ' the flash as it opens
    IF a < .16 THEN
        b = (1 - a / .16) * SH(i).bright
        LightDisc SH(i).x, SH(i).y, size * .5, 255 * b, 245 * b, 210 * b
    END IF
    SELECT CASE SH(i).kind
        CASE "TEXT", "LOGO", "BLAZE", "TRACE", "SHAPE": PictureShell i, a, life, g, wind, drag, trail: EXIT SUB
    END SELECT

    steps = INT(trail * 6): IF steps > 24 THEN steps = 24
    FOR n = 1 TO sparks
        SparkWay SH(i).kind, n, sparks, s, dx, dy
        lf = life * (.7 + .3 * Rn!(s + n, 11)) ' (they do not all go out together)
        IF a < lf THEN
            f = a / lf
            c = Mix~&(SH(i).ink, SH(i).ink2, Clamp!(f * 2 - .5, 0, 1)) '   one colour to the other
            IF a < .22 THEN c = Mix~&(&HFFFFFFFF, c, a / .22) '            white-hot at first
            b = SH(i).bright * 1.8 * (1 - f) ^ .7
            IF V.twinkle > 0 _ANDALSO f > .35 THEN b = b * (1 - V.twinkle * Rn!(s + n, INT(T * 15)))
            SELECT CASE SH(i).kind
                CASE "STROBE": IF Rn!(s + n, INT(T * 11 + n)) < .72 THEN b = 0 ELSE b = b * 2: c = &HFFFFFFFF
                CASE "CRACKLE" ' each spark ends in a pop
                    IF f > .82 THEN
                        SparkAt i, dx, dy, lf * .82, drag, g, wind, x, y
                        FOR k = 1 TO 4
                            Light x + (Rn!(n * 9 + k, INT(T * 24)) - .5) * 9 * U, y + (Rn!(n * 7 + k, INT(T * 24)) - .5) * 9 * U, 255, 235, 170
                        NEXT
                        b = 0
                    END IF
            END SELECT
            ts = life * .3 ' (a crossette's sparks split in four here)
            IF b > 0 THEN
                FOR j = 0 TO steps ' the spark, then its trail
                    tt = a - j * .05
                    IF tt < 0 THEN EXIT FOR
                    bb = b * (1 - j / (steps + 1)) ^ 1.5
                    IF SH(i).kind = "CROSSETTE" _ANDALSO tt > ts THEN
                        SparkAt i, dx, dy, ts, drag, g, wind, x, y
                        FOR m = 0 TO 3
                            f = m * TAU / 4 + .785 + n
                            Light x + COS(f) * size * .42 * Reach!(tt - ts, drag * 1.6), y + SIN(f) * size * .42 * Reach!(tt - ts, drag * 1.6) + g * Fall!(tt - ts, drag) * .8, _RED32(c) * bb, _GREEN32(c) * bb, _BLUE32(c) * bb
                        NEXT
                    ELSE
                        SparkAt i, dx, dy, tt, drag, g, wind, x, y
                        IF j = 0 THEN Glint x, y, c, bb ELSE Light x, y, _RED32(c) * bb, _GREEN32(c) * bb, _BLUE32(c) * bb
                        IF SH(i).kind = "PALM" THEN Light x + 1, y, _RED32(c) * bb * .7, _GREEN32(c) * bb * .7, _BLUE32(c) * bb * .7
                    END IF
                NEXT
            END IF
        END IF
    NEXT
END SUB

' Where the spark that flies toward dx, dy is, tt seconds after the shell opened
SUB SparkAt (i AS LONG, dx AS SINGLE, dy AS SINGLE, tt AS SINGLE, drag AS SINGLE, g AS SINGLE, wind AS SINGLE, x AS SINGLE, y AS SINGLE)
    x = SH(i).x + SH(i).size * dx * Reach!(tt, drag) + wind * Fall!(tt, drag)
    y = SH(i).y + SH(i).size * dy * Reach!(tt, drag) + g * Fall!(tt, drag)
END SUB

' Which way spark n of many flies: this is what gives a shell its shape. dx, dy = 1 is
' as far as the shell's size.
SUB SparkWay (kind AS STRING, n AS LONG, many AS LONG, seed AS LONG, dx AS SINGLE, dy AS SINGLE)
    DIM a AS SINGLE, z AS SINGLE, r AS SINGLE, k AS SINGLE, q AS SINGLE, px AS SINGLE, py AS SINGLE
    SELECT CASE kind
        CASE "RING": GOSUB OnRing
        CASE "SATURN" ' a small ball with a ring round it
            IF n MOD 2 = 0 THEN GOSUB OnRing ELSE GOSUB OnBall: dx = dx * .52: dy = dy * .52
        CASE "HEART"
            a = n / many * TAU: k = 1: IF n MOD 3 = 0 THEN k = .6
            dx = SIN(a) ^ 3 * k: dy = -(13 * COS(a) - 5 * COS(2 * a) - 2 * COS(3 * a) - COS(4 * a)) / 16 * k
        CASE "STAR" ' along the ten sides of a five-pointed star
            a = (n - 1) / many * 10: q = INT(a): a = a - q
            r = 1: k = .42: IF q AND 1 THEN SWAP r, k
            px = SIN(q * TAU / 10) * r: py = -COS(q * TAU / 10) * r
            dx = px + (SIN((q + 1) * TAU / 10) * k - px) * a
            dy = py + (-COS((q + 1) * TAU / 10) * k - py) * a
        CASE "SPIRAL" ' three arms
            r = n / many: a = r * 5 + (n MOD 3) * TAU / 3 + Rn!(seed, 20) * TAU
            dx = COS(a) * r: dy = SIN(a) * r
        CASE "PALM" ' up and out
            a = -TAU / 4 + (n - (many + 1) / 2) / many * TAU * .8
            k = .8 + .2 * Rn!(seed + n, 21): dx = COS(a) * k: dy = SIN(a) * k
        CASE "CROSSETTE": a = (n + Rn!(seed, 22)) / many * TAU: dx = COS(a) * .7: dy = SIN(a) * .7
        CASE ELSE: GOSUB OnBall
    END SELECT
    EXIT SUB
    OnBall: ' anywhere on a ball, seen from the front
    a = Rn!(seed + n, 23) * TAU: z = Rn!(seed + n, 24) * 2 - 1
    r = SQR(1 - z * z) * (.86 + .14 * Rn!(seed + n, 25))
    dx = COS(a) * r: dy = z * (.86 + .14 * Rn!(seed + n, 25))
    RETURN
    OnRing: ' a ring, tilted its own way
    a = n / many * TAU: k = .25 + .5 * Rn!(seed, 26): q = (Rn!(seed, 27) - .5) * 1.6
    px = COS(a): py = SIN(a) * k
    dx = px * COS(q) - py * SIN(q): dy = px * SIN(q) + py * COS(q)
    RETURN
END SUB

' The shells that are a picture. They take their dots from
'   TEXT    the letters of QB64's font       TRACE   the outlines of the logo, its vectors
'   LOGO    the logo, filled                 SHAPE   one shape of it, on its own
'   BLAZE   the logo again, but its dots start where they are and fly apart
SUB PictureShell (i AS LONG, a AS SINGLE, life AS SINGLE, g AS SINGLE, wind AS SINGLE, drag AS SINGLE, trail AS SINGLE)
    DIM x AS LONG, y AS LONG, cw AS LONG, glyph AS LONG, os AS LONG, k AS LONG, n AS LONG, cell AS SINGLE, dot AS LONG, stp AS SINGLE, px AS SINGLE, py AS SINGLE, z AS SINGLE, c AS _UNSIGNED LONG
    SELECT CASE SH(i).kind
        CASE "TEXT"
            IF LEN(SH(i).word) = 0 THEN EXIT SUB
            cw = LEN(SH(i).word) * 8
            cell = SH(i).size * 2 / cw: dot = _MAX(1, INT(cell * .55 + .3))
            stp = 1: IF cell < 1 THEN stp = INT(1 / cell + .5) ' (a small one: not two sparks on one pixel)
            glyph = Glyphs&(SH(i).word, 8): os = _SOURCE: _SOURCE glyph
            FOR y = 0 TO 7 STEP stp
                FOR x = 0 TO cw - 1 STEP stp
                    IF _RED32(POINT(x, y)) > 128 THEN PictureSpark i, y * 97 + x, (x + .5) / cw * 2 - 1, (y - 3.5) / cw * 2, SH(i).ink, dot, a, life, g, wind, drag, trail
                NEXT
            NEXT
            _SOURCE os: _FREEIMAGE glyph
        CASE "TRACE", "SHAPE" ' sparks along the lines, about three pixels apart
            stp = _MAX(1, 3 * U / (SH(i).size * LogoStep!)): n = VAL(SH(i).word)
            IF SH(i).kind = "SHAPE" _ANDALSO n >= 1 _ANDALSO n <= LSN THEN stp = _MAX(1, 2.5 * U / (SH(i).size / _MAX(.02, LS(n).r) * LogoStep!))
            x = 0
            DO WHILE INT(x * stp) + 1 <= LON
                k = INT(x * stp) + 1: x = x + 1
                IF SH(i).kind = "TRACE" THEN
                    IF LO(k).lit THEN PictureSpark i, k, LO(k).x, LO(k).y, Lamp~&(LO(k).ink), _MAX(1, U), a, life, g, wind, drag, trail
                ELSEIF LO(k).shape = n THEN ' (moved to the middle, and as big as the shell)
                    PictureSpark i, k, (LO(k).x - LS(n).x) / LS(n).r, (LO(k).y - LS(n).y) / LS(n).r, Lamp~&(LO(k).ink), _MAX(1, U), a, life, g, wind, drag, trail
                END IF
            LOOP
        CASE ELSE
            IF SH(i).seed = 79999 _ANDALSO V.ending = "DRONES" THEN DroneLetters SCN
            cell = SH(i).size * 2 / V.detail: dot = _MAX(1, INT(cell * .55 + .3))
            stp = 1: IF cell < 1 THEN stp = 1 / cell / cell
            x = 0
            DO WHILE INT(x * stp) + 1 <= LDN
                k = INT(x * stp) + 1: x = x + 1
                px = LD(k).x: py = LD(k).y: c = Lamp~&(LD(k).ink)
                ' (the drones' own: from where their last scene left them)
                IF SH(i).seed = 79999 _ANDALSO V.ending = "DRONES" _ANDALSO LD(k).lit THEN DronePlace SCN, k, SC(SCN + 1).at, px, py, z, c
                IF LD(k).lit THEN PictureSpark i, k, px, py, c, dot, a, life, g, wind, drag, trail
            LOOP
    END SELECT
END SUB

' One of their sparks: number n, whose place in the picture is dx, dy (-1 to 1)
SUB PictureSpark (i AS LONG, n AS LONG, dx AS SINGLE, dy AS SINGLE, ink1 AS _UNSIGNED LONG, dot AS LONG, a AS SINGLE, life AS SINGLE, g AS SINGLE, wind AS SINGLE, drag AS SINGLE, trail AS SINGLE)
    DIM c AS _UNSIGNED LONG, b AS SINGLE, x AS SINGLE, y AS SINGLE, j AS LONG, tt AS SINGLE, k AS SINGLE, ang AS SINGLE, k1 AS SINGLE, steps AS LONG
    c = ink1
    b = SH(i).bright * Clamp!((1 - a / life) * 2.2, 0, 1.4)
    IF a > life * .45 THEN b = b * (1 - V.twinkle * 1.4 * Rn!(n, INT(T * 15)))
    IF a < .25 THEN c = Mix~&(&HFFFFFFFF, c, a / .25)
    IF b <= 0 THEN EXIT SUB
    IF SH(i).kind = "BLAZE" THEN
        k = .4 + 2.2 * Rn!(n, 31) ^ 1.5: ang = Rn!(n, 32) * TAU '    how fast, and a push some way of its own
        IF a > .5 THEN c = Mix~&(c, &HFFFFA020, _MIN(1, a - .5)) '   it turns to embers
        FOR j = 0 TO 5
            tt = a - j * .05: IF tt < 0 THEN EXIT FOR
            SparkAt i, dx * k + COS(ang) * .5 * k, dy * k + SIN(ang) * .5 * k, tt, drag, g * (.6 + .8 * Rn!(n, 30)), wind, x, y
            k1 = b * (1 - j / 6) ^ 1.5 * .9
            Light x + dx * SH(i).size, y + dy * SH(i).size, _RED32(c) * k1, _GREEN32(c) * k1, _BLUE32(c) * k1
        NEXT
    ELSE
        steps = _MIN(12, INT(trail * 6))
        FOR j = steps TO 1 STEP -1
            tt = a - j * .05
            IF tt > 0 THEN
                SparkAt i, dx, dy, tt, drag, g * (.8 + .4 * Rn!(n, 30)), wind, x, y
                k1 = b * (1 - j / (steps + 1)) ^ 1.5 * .5
                Light x, y, _RED32(c) * k1, _GREEN32(c) * k1, _BLUE32(c) * k1
            END IF
        NEXT
        SparkAt i, dx, dy, a, drag, g * (.8 + .4 * Rn!(n, 30)), wind, x, y
        LightBox x, y, dot, _RED32(c) * b, _GREEN32(c) * b, _BLUE32(c) * b
    END IF
END SUB

' A colour, lit up by the shells open near x. The light dies away in half a second or so.
FUNCTION Lighten~& (c AS _UNSIGNED LONG, x AS SINGLE, much AS SINGLE)
    DIM i AS LONG, a AS SINGLE, b AS SINGLE, r AS SINGLE, g AS SINGLE, bl AS SINGLE, d AS SINGLE
    r = _RED32(c): g = _GREEN32(c): bl = _BLUE32(c)
    IF V.light > 0 THEN
        FOR i = 1 TO SHN
            a = T - SH(i).t
            IF a >= 0 _ANDALSO a < 2 THEN
                d = (x - SH(i).x) / (90 * U)
                b = EXP(-a * 3) * SH(i).size / (40 * U) * V.light * much * SH(i).bright / (1 + d * d) * .3
                r = r + _RED32(SH(i).ink) * b: g = g + _GREEN32(SH(i).ink) * b: bl = bl + _BLUE32(SH(i).ink) * b
            END IF
        NEXT
        IF T >= 0 THEN b = V.flash * EXP(-T * 3) * 120 * much: r = r + b: g = g + b: bl = bl + b
    END IF
    Lighten~& = _RGB32(_MIN(r, 255), _MIN(g, 255), _MIN(bl, 255))
END FUNCTION

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #9 THE LOGO
'   Any SVG, taken apart three ways:
'     LS, LP   its shapes, each a list of points: curves become short straight lines
'     LO       dots along those lines (the drones' first formation, TRACE and SHAPE shells)
'     LD       dots that fill it, a grid DETAIL dots high or wide (the drones, LOGO, BLAZE)
'   It reads path, rect, circle, ellipse, line, polyline and polygon, in groups, with
'   transforms, and fills and strokes from attributes, style="" and .class rules; of a
'   gradient it takes the first colour. Text has to be turned into paths first.
'   A .png or any other picture works as well: it has no lines, so its edges are used.
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
SUB LogoLoad
    DIM f AS STRING, t1 AS STRING, l AS STRING, h1 AS LONG, want AS STRING
    want = V.logoFile + "|" + _TOSTR$(V.detail)
    IF LOGOIS = want THEN EXIT SUB
    LOGOIS = want: LSN = 0: LPN = 0: LDN = 0: LON = 0
    REDIM LS(1 TO 64) AS LOGO_SHAPE, LP(1 TO 4096) AS LOGO_POINT
    IF LEN(V.logoFile) = 0 THEN
        RESTORE PhoenixLogo
        DO: READ l: IF l <> "END" THEN t1 = t1 + l
        LOOP UNTIL l = "END"
        SvgRead t1
    ELSE
        f = BesideSource$(V.logoFile)
        IF _FILEEXISTS(f) = 0 THEN SCRIPTERR = "LOGO FILE NOT FOUND: " + f: LOGOIS = "": EXIT SUB
        IF LCASE$(RIGHT$(f, 4)) <> ".svg" THEN LogoFromPicture f: EXIT SUB
        h1 = FREEFILE
        OPEN f FOR BINARY ACCESS READ AS #h1
        t1 = SPACE$(LOF(h1)): GET #h1, , t1
        CLOSE #h1
        SvgRead t1
    END IF
    IF LSN = 0 THEN SCRIPTERR = "NO SHAPES IN THE LOGO (TEXT IN AN SVG HAS TO BE TURNED INTO PATHS)": LOGOIS = "": EXIT SUB
    LogoFit
    LogoOutline
    LogoFill
END SUB

' The tags one after another. A <g> hands its transform and its colours to what is in it,
' so both go on a stack.
SUB SvgRead (t1 AS STRING)
    DIM p AS LONG, e AS LONG, tag AS STRING, nm AS STRING, k AS LONG, deep AS LONG, skip AS LONG, st AS STRING, i AS LONG, closed AS LONG
    DIM m(0 TO 40, 0 TO 5) AS DOUBLE, style(0 TO 40) AS STRING, one(0 TO 5) AS DOUBLE
    m(0, 0) = 1: m(0, 3) = 1 ' x' = m0 x + m2 y + m4, y' = m1 x + m3 y + m5
    p = 1
    DO
        p = INSTR(p, t1, "<"): IF p = 0 THEN EXIT DO
        IF MID$(t1, p, 4) = "<!--" THEN
            p = INSTR(p, t1, "-->"): IF p = 0 THEN EXIT DO
            _CONTINUE
        END IF
        e = TagEnd&(t1, p): tag = MID$(t1, p + 1, e - p - 1): p = e + 1
        closed = RIGHT$(tag, 1) = "/"
        nm = "": k = 1: IF LEFT$(tag, 1) = "/" THEN k = 2
        DO WHILE k <= LEN(tag)
            IF INSTR(" /" + CHR$(9) + CHR$(10) + CHR$(13), MID$(tag, k, 1)) THEN EXIT DO
            nm = nm + LCASE$(MID$(tag, k, 1)): k = k + 1
        LOOP
        SELECT CASE nm
            CASE "defs", "clippath", "mask", "symbol", "marker", "pattern", "metadata", "style", "title" ' not drawn
                IF LEFT$(tag, 1) = "/" THEN skip = _MAX(0, skip - 1) ELSE IF closed = 0 THEN skip = skip + 1
                _CONTINUE
        END SELECT
        IF skip THEN _CONTINUE
        IF LEFT$(tag, 1) = "/" THEN
            IF (nm = "g" OR nm = "a") _ANDALSO deep > 0 THEN deep = deep - 1
            _CONTINUE
        END IF
        ' what it looks like: its own attributes before its parents'
        st = SvgStyle$(t1, tag)
        FOR i = 0 TO 5: one(i) = m(deep, i): NEXT
        IF LEN(SvgAttr$(tag, "transform")) THEN SvgTransform SvgAttr$(tag, "transform"), one()
        SELECT CASE nm
            CASE "g", "a"
                IF closed = 0 _ANDALSO deep < 40 THEN
                    st = st + style(deep): deep = deep + 1: style(deep) = st
                    FOR i = 0 TO 5: m(deep, i) = one(i): NEXT
                END IF
            CASE "path", "rect", "circle", "ellipse", "line", "polyline", "polygon"
                SvgShape t1, nm, tag, st + style(deep), one()
        END SELECT
    LOOP
END SUB

FUNCTION TagEnd& (t1 AS STRING, p AS LONG) ' the > of the tag at p (one in quotes does not count)
    DIM i AS LONG, q AS STRING, c AS STRING
    FOR i = p TO LEN(t1)
        c = MID$(t1, i, 1)
        IF LEN(q) THEN
            IF c = q THEN q = ""
        ELSEIF c = CHR$(34) OR c = "'" THEN
            q = c
        ELSEIF c = ">" THEN
            EXIT FOR
        END IF
    NEXT
    TagEnd& = i
END FUNCTION

FUNCTION SvgAttr$ (tag AS STRING, nm AS STRING) ' name="value" of a tag
    DIM p AS LONG, q AS LONG, c AS STRING
    p = 1
    DO
        p = INSTR(p, tag, nm + "="): IF p = 0 THEN EXIT FUNCTION
        c = MID$(tag, p + LEN(nm) + 1, 1)
        IF p > 1 _ANDALSO ASC(tag, p - 1) <= 32 _ANDALSO (c = CHR$(34) OR c = "'") THEN
            p = p + LEN(nm) + 2: q = INSTR(p, tag, c)
            IF q THEN SvgAttr$ = MID$(tag, p, q - p)
            EXIT FUNCTION
        END IF
        p = p + 1
    LOOP
END FUNCTION

' The looks of a tag as one text: "fill:red;stroke:none;", the strongest first
FUNCTION SvgStyle$ (t1 AS STRING, tag AS STRING)
    DIM s AS STRING, p AS LONG, q AS LONG, i AS LONG, n AS STRING, c AS STRING
    s = SvgAttr$(tag, "style") + ";"
    c = SvgAttr$(tag, "class")
    IF LEN(c) THEN
        FOR i = 1 TO Pieces&(c, " ") ' .st0{fill:#FF0000;}   .a,.b{...}
            n = "." + Piece$(c, " ", i): p = 1
            DO
                p = INSTR(p, t1, n): IF p = 0 THEN EXIT DO
                p = p + LEN(n)
                IF INSTR(" ,{" + CHR$(9) + CHR$(10) + CHR$(13), MID$(t1, p, 1)) THEN
                    p = INSTR(p, t1, "{"): q = INSTR(p + 1, t1, "}"): IF p = 0 OR q = 0 THEN EXIT DO
                    s = s + MID$(t1, p + 1, q - p - 1) + ";"
                END IF
            LOOP
        NEXT
    END IF
    FOR i = 1 TO 5
        n = Piece$("fill|stroke|stroke-width|display|visibility", "|", i)
        IF LEN(SvgAttr$(tag, n)) THEN s = s + n + ":" + SvgAttr$(tag, n) + ";"
    NEXT
    SvgStyle$ = s
END FUNCTION

FUNCTION StyleOf$ (st AS STRING, nm AS STRING) ' the first nm: in it
    DIM i AS LONG, l AS STRING, p AS LONG, q AS LONG, s AS STRING
    s = ";" + st: p = 1
    DO
        q = INSTR(p, s, ";"): IF q = 0 THEN EXIT FUNCTION
        i = INSTR(q + 1, s + ";", ";"): l = MID$(s, q + 1, i - q - 1)
        IF INSTR(l, ":") _ANDALSO LCASE$(_TRIM$(LEFT$(l, INSTR(l, ":") - 1))) = nm THEN StyleOf$ = _TRIM$(MID$(l, INSTR(l, ":") + 1)): EXIT FUNCTION
        p = q + 1
    LOOP
END FUNCTION

' A colour as SVG writes it; 0 = none
FUNCTION SvgInk~& (t1 AS STRING, c0 AS STRING, dflt AS _UNSIGNED LONG)
    DIM c AS STRING, p AS LONG, q AS LONG, n AS LONG, id AS STRING, i AS LONG
    c = LCASE$(_TRIM$(c0))
    IF c = "" THEN SvgInk~& = dflt: EXIT FUNCTION
    IF c = "none" OR c = "transparent" THEN EXIT FUNCTION
    IF LEFT$(c, 4) = "url(" THEN ' a gradient: its first colour, or that of the one it refers to
        id = MID$(c0, INSTR(c0, "#") + 1): id = LEFT$(id, INSTR(id + ")", ")") - 1)
        FOR n = 1 TO 6
            p = INSTR(t1, "id=" + CHR$(34) + id + CHR$(34)): IF p = 0 THEN p = INSTR(t1, "id='" + id + "'")
            IF p = 0 THEN EXIT FOR
            p = _INSTRREV(p, t1, "<"): q = TagEnd&(t1, p)
            IF MID$(t1, q - 1, 1) = "/" THEN ' (no colours of its own)
                id = MID$(t1, p, q - p): p = INSTR(id, "href="): IF p = 0 THEN EXIT FOR
                id = MID$(id, p + 7): id = LEFT$(id, INSTR(id + CHR$(34), CHR$(34)) - 1): IF INSTR(id, "'") THEN id = LEFT$(id, INSTR(id, "'") - 1)
            ELSE
                p = INSTR(q, t1, "stop-color"): IF p = 0 THEN EXIT FOR
                c = LCASE$(_TRIM$(MID$(t1, p + 11, 24))): IF LEFT$(c, 1) = CHR$(34) OR LEFT$(c, 1) = "'" THEN c = MID$(c, 2)
                FOR i = 1 TO LEN(c): IF INSTR(";'<>/ " + CHR$(34), MID$(c, i, 1)) THEN EXIT FOR
                NEXT
                SvgInk~& = SvgInk~&("", LEFT$(c, i - 1), &HFFFFFFFF): EXIT FUNCTION
            END IF
        NEXT
        SvgInk~& = &HFFFFFFFF: EXIT FUNCTION
    END IF
    IF LEFT$(c, 1) = "#" THEN
        IF LEN(c) < 7 THEN c = "#" + STRING$(2, MID$(c, 2, 1)) + STRING$(2, MID$(c, 3, 1)) + STRING$(2, MID$(c, 4, 1))
        SvgInk~& = HexColor~&(LEFT$(c, 7), &HFFFFFFFF): EXIT FUNCTION
    END IF
    IF LEFT$(c, 3) = "rgb" THEN
        c = MID$(c, INSTR(c, "(") + 1): p = 1
        DIM v1(1 TO 3) AS DOUBLE
        FOR i = 1 TO 3
            v1(i) = NextNumber#(c, p): IF INSTR(c, "%") THEN v1(i) = v1(i) * 2.55
        NEXT
        SvgInk~& = _RGB32(v1(1), v1(2), v1(3)): EXIT FUNCTION
    END IF
    SELECT CASE c ' the names people use; the rest from the script's list (red, gold, pink ...)
        CASE "black": SvgInk~& = &HFF000000
        CASE "currentcolor": SvgInk~& = &HFFFFFFFF
        CASE "gray", "grey": SvgInk~& = &HFF808080
        CASE "darkblue", "navy": SvgInk~& = &HFF000080
        CASE "darkred", "maroon": SvgInk~& = &HFF800000
        CASE "darkgreen": SvgInk~& = &HFF006400
        CASE "teal": SvgInk~& = &HFF008080
        CASE "brown": SvgInk~& = &HFFA52A2A
        CASE ELSE: SvgInk~& = Ink~&(c, 0): IF Ink~&(c, 0) = 0 THEN SvgInk~& = &HFFFFFFFF
    END SELECT
END FUNCTION

' "translate(10 20) rotate(45)" onto the matrix m
SUB SvgTransform (l AS STRING, m() AS DOUBLE)
    DIM p AS LONG, q AS LONG, nm AS STRING, a(0 TO 5) AS DOUBLE, n AS LONG, b(0 TO 5) AS DOUBLE, i AS LONG, s AS STRING, k AS LONG, c AS DOUBLE, d AS DOUBLE
    p = 1
    DO
        q = INSTR(p, l, "("): IF q = 0 THEN EXIT DO
        nm = LCASE$(_TRIM$(MID$(l, p, q - p))): IF LEFT$(nm, 1) = "," THEN nm = _TRIM$(MID$(nm, 2))
        p = INSTR(q, l, ")"): IF p = 0 THEN p = LEN(l) + 1
        s = MID$(l, q + 1, p - q - 1): p = p + 1
        FOR i = 0 TO 5: a(i) = 0: NEXT
        n = 0: k = 1
        DO WHILE n < 6 _ANDALSO MoreNumbers%(s, k): a(n) = NextNumber#(s, k): n = n + 1: LOOP
        b(0) = 1: b(1) = 0: b(2) = 0: b(3) = 1: b(4) = 0: b(5) = 0
        SELECT CASE nm
            CASE "matrix": FOR i = 0 TO 5: b(i) = a(i): NEXT
            CASE "translate": b(4) = a(0): b(5) = a(1)
            CASE "scale": b(0) = a(0): b(3) = a(1): IF n < 2 THEN b(3) = a(0)
            CASE "skewx": b(2) = TAN(a(0) * TAU / 360)
            CASE "skewy": b(1) = TAN(a(0) * TAU / 360)
            CASE "rotate" ' (round a point: there, turn, back)
                c = COS(a(0) * TAU / 360): d = SIN(a(0) * TAU / 360)
                b(0) = c: b(1) = d: b(2) = -d: b(3) = c
                b(4) = a(1) - c * a(1) + d * a(2): b(5) = a(2) - d * a(1) - c * a(2)
        END SELECT
        FOR i = 0 TO 5: a(i) = m(i): NEXT
        m(0) = a(0) * b(0) + a(2) * b(1): m(1) = a(1) * b(0) + a(3) * b(1)
        m(2) = a(0) * b(2) + a(2) * b(3): m(3) = a(1) * b(2) + a(3) * b(3)
        m(4) = a(0) * b(4) + a(2) * b(5) + a(4): m(5) = a(1) * b(4) + a(3) * b(5) + a(5)
    LOOP
END SUB

' One shape: its colours, then its points
SUB SvgShape (t1 AS STRING, nm AS STRING, tag AS STRING, st AS STRING, m() AS DOUBLE)
    DIM fil AS _UNSIGNED LONG, edge AS _UNSIGNED LONG, x AS DOUBLE, y AS DOUBLE, w1 AS DOUBLE, h1 AS DOUBLE, i AS LONG, wide AS DOUBLE, first1 AS LONG, q$
    IF StyleOf$(st, "display") = "none" _ORELSE StyleOf$(st, "visibility") = "hidden" THEN EXIT SUB
    fil = SvgInk~&(t1, StyleOf$(st, "fill"), &HFF000000)
    IF nm = "line" OR nm = "polyline" THEN IF StyleOf$(st, "fill") = "" THEN fil = 0
    edge = SvgInk~&(t1, StyleOf$(st, "stroke"), 0)
    IF fil = 0 _ANDALSO edge = 0 THEN EXIT SUB
    first1 = LPN + 1
    SELECT CASE nm
        CASE "path": SvgPath SvgAttr$(tag, "d"), m()
        CASE "rect"
            x = VAL(SvgAttr$(tag, "x")): y = VAL(SvgAttr$(tag, "y")): w1 = VAL(SvgAttr$(tag, "width")): h1 = VAL(SvgAttr$(tag, "height"))
            IF RIGHT$(SvgAttr$(tag, "width"), 1) = "%" THEN EXIT SUB ' (a background)
            SvgPoint x, y, -1, m(): SvgPoint x + w1, y, 0, m(): SvgPoint x + w1, y + h1, 0, m(): SvgPoint x, y + h1, 0, m(): SvgPoint x, y, 0, m()
        CASE "circle", "ellipse"
            x = VAL(SvgAttr$(tag, "cx")): y = VAL(SvgAttr$(tag, "cy")): w1 = VAL(SvgAttr$(tag, "r")): h1 = w1
            IF nm = "ellipse" THEN w1 = VAL(SvgAttr$(tag, "rx")): h1 = VAL(SvgAttr$(tag, "ry"))
            FOR i = 0 TO 40: SvgPoint x + w1 * COS(i / 40 * TAU), y + h1 * SIN(i / 40 * TAU), i = 0, m(): NEXT
        CASE "line": SvgPoint VAL(SvgAttr$(tag, "x1")), VAL(SvgAttr$(tag, "y1")), -1, m(): SvgPoint VAL(SvgAttr$(tag, "x2")), VAL(SvgAttr$(tag, "y2")), 0, m()
        CASE ELSE ' polyline, polygon: the same as a path from point to point
            q$ = "": IF nm = "polygon" THEN q$ = "Z"
            SvgPath "M" + SvgAttr$(tag, "points") + q$, m()
    END SELECT
    IF LPN <= first1 THEN LPN = first1 - 1: EXIT SUB
    LSN = LSN + 1: IF LSN > UBOUND(LS) THEN REDIM _PRESERVE LS(1 TO LSN * 2) AS LOGO_SHAPE
    LS(LSN).ink = fil: LS(LSN).filled = fil <> 0
    IF fil = 0 THEN LS(LSN).ink = edge
    LS(LSN).edge = edge
    wide = 1: IF LEN(StyleOf$(st, "stroke-width")) THEN wide = VAL(StyleOf$(st, "stroke-width"))
    LS(LSN).edgeW = wide * SQR(ABS(m(0) * m(3) - m(1) * m(2)))
    IF edge = 0 THEN LS(LSN).edgeW = 0
    LS(LSN).first = first1: LS(LSN).last = LPN
END SUB

SUB SvgPoint (x AS DOUBLE, y AS DOUBLE, begins AS LONG, m() AS DOUBLE)
    LPN = LPN + 1: IF LPN > UBOUND(LP) THEN REDIM _PRESERVE LP(1 TO LPN * 2) AS LOGO_POINT
    LP(LPN).x = m(0) * x + m(2) * y + m(4): LP(LPN).y = m(1) * x + m(3) * y + m(5): LP(LPN).begins = begins
END SUB

' The d="" of a path: a pen that is told where to go. Capitals: to a place; small letters:
' that far from where it is.
SUB SvgPath (d AS STRING, m() AS DOUBLE)
    DIM p AS LONG, c AS STRING, u1 AS STRING, was AS STRING, x AS DOUBLE, y AS DOUBLE, sx AS DOUBLE, sy AS DOUBLE, ox AS DOUBLE, oy AS DOUBLE
    DIM x1 AS DOUBLE, y1 AS DOUBLE, x2 AS DOUBLE, y2 AS DOUBLE, x3 AS DOUBLE, y3 AS DOUBLE, cx AS DOUBLE, cy AS DOUBLE, i AS LONG, k AS DOUBLE, j AS DOUBLE
    DIM rx AS DOUBLE, ry AS DOUBLE, rot AS DOUBLE, big AS LONG, sweep AS LONG
    p = 1
    DO
        DO WHILE p <= LEN(d) _ANDALSO INSTR(" ,", MID$(d, p, 1)) + (ASC(d, p) < 32) * -1 > 0: p = p + 1: LOOP
        IF p > LEN(d) THEN EXIT DO
        IF INSTR("MLHVCSQTAZmlhvcsqtaz", MID$(d, p, 1)) THEN
            c = MID$(d, p, 1): p = p + 1
        ELSEIF MoreNumbers%(d, p) = 0 _ORELSE c = "" _ORELSE UCASE$(c) = "Z" THEN
            EXIT DO ' (not a path we know)
        ELSE
            IF c = "M" THEN c = "L" ' more numbers: the same again; after a move, lines
            IF c = "m" THEN c = "l"
        END IF
        u1 = UCASE$(c): ox = 0: oy = 0: IF c <> u1 THEN ox = x: oy = y
        SELECT CASE u1
            CASE "M", "L"
                x = ox + NextNumber#(d, p): y = oy + NextNumber#(d, p)
                IF u1 = "M" THEN sx = x: sy = y
                SvgPoint x, y, u1 = "M", m()
            CASE "H": x = ox + NextNumber#(d, p): SvgPoint x, y, 0, m()
            CASE "V": y = oy + NextNumber#(d, p): SvgPoint x, y, 0, m()
            CASE "Z": x = sx: y = sy: SvgPoint x, y, 0, m()
            CASE "C", "S", "Q", "T" ' curves, pulled toward one or two points on the way
                IF u1 = "C" OR u1 = "Q" THEN
                    x1 = ox + NextNumber#(d, p): y1 = oy + NextNumber#(d, p)
                ELSE ' (a smooth one: the last curve's point, mirrored)
                    x1 = x: y1 = y
                    IF (u1 = "S" AND INSTR("CS", was) > 0) OR (u1 = "T" AND INSTR("QT", was) > 0) THEN x1 = 2 * x - cx: y1 = 2 * y - cy
                END IF
                IF u1 = "C" OR u1 = "S" THEN x2 = ox + NextNumber#(d, p): y2 = oy + NextNumber#(d, p)
                x3 = ox + NextNumber#(d, p): y3 = oy + NextNumber#(d, p)
                IF u1 = "C" OR u1 = "S" THEN
                    cx = x2: cy = y2
                ELSE
                    cx = x1: cy = y1 ' one point: the same curve with two
                    x2 = x3 + (x1 - x3) * 2 / 3: y2 = y3 + (y1 - y3) * 2 / 3
                    x1 = x + (x1 - x) * 2 / 3: y1 = y + (y1 - y) * 2 / 3
                END IF
                FOR i = 1 TO 12
                    k = i / 12: j = 1 - k
                    SvgPoint j * j * j * x + 3 * j * j * k * x1 + 3 * j * k * k * x2 + k * k * k * x3, j * j * j * y + 3 * j * j * k * y1 + 3 * j * k * k * y2 + k * k * k * y3, 0, m()
                NEXT
                x = x3: y = y3
            CASE "A"
                rx = NextNumber#(d, p): ry = NextNumber#(d, p): rot = NextNumber#(d, p)
                big = NextFlag&(d, p): sweep = NextFlag&(d, p)
                x3 = ox + NextNumber#(d, p): y3 = oy + NextNumber#(d, p)
                SvgArc x, y, rx, ry, rot, big, sweep, x3, y3, m()
                x = x3: y = y3
        END SELECT
        was = u1
    LOOP
END SUB

' A piece of an ellipse from x, y to x3, y3 (the formulas are in the SVG standard, B.2.4)
SUB SvgArc (x AS DOUBLE, y AS DOUBLE, rx0 AS DOUBLE, ry0 AS DOUBLE, rot AS DOUBLE, big AS LONG, sweep AS LONG, x3 AS DOUBLE, y3 AS DOUBLE, m() AS DOUBLE)
    DIM c AS DOUBLE, s AS DOUBLE, a AS DOUBLE, b AS DOUBLE, rx AS DOUBLE, ry AS DOUBLE, k AS DOUBLE, cx1 AS DOUBLE, cy1 AS DOUBLE, a0 AS DOUBLE, da AS DOUBLE, i AS LONG, n AS LONG, ex AS DOUBLE, ey AS DOUBLE
    rx = ABS(rx0): ry = ABS(ry0)
    IF rx = 0 OR ry = 0 OR (x = x3 AND y = y3) THEN SvgPoint x3, y3, 0, m(): EXIT SUB
    c = COS(rot * TAU / 360): s = SIN(rot * TAU / 360)
    a = c * (x - x3) / 2 + s * (y - y3) / 2: b = -s * (x - x3) / 2 + c * (y - y3) / 2
    k = a * a / (rx * rx) + b * b / (ry * ry)
    IF k > 1 THEN rx = rx * SQR(k): ry = ry * SQR(k) ' (too small to reach: made bigger)
    k = (rx * rx * ry * ry - rx * rx * b * b - ry * ry * a * a) / (rx * rx * b * b + ry * ry * a * a)
    IF k < 0 THEN k = 0
    k = SQR(k): IF (big <> 0) = (sweep <> 0) THEN k = -k
    cx1 = k * rx * b / ry: cy1 = -k * ry * a / rx
    a0 = _ATAN2((b - cy1) / ry, (a - cx1) / rx)
    da = _ATAN2((-b - cy1) / ry, (-a - cx1) / rx) - a0
    IF sweep <> 0 AND da < 0 THEN da = da + TAU
    IF sweep = 0 AND da > 0 THEN da = da - TAU
    n = _MAX(2, INT(ABS(da) * 6))
    FOR i = 1 TO n
        ex = cx1 + rx * COS(a0 + da * i / n): ey = cy1 + ry * SIN(a0 + da * i / n)
        SvgPoint c * ex - s * ey + (x + x3) / 2, s * ex + c * ey + (y + y3) / 2, 0, m()
    NEXT
END SUB

' The numbers of an SVG may touch: "1.5-3" is two, "1.5.5" as well, and so is "1e-3,2"
FUNCTION NextNumber# (d AS STRING, p AS LONG)
    DIM a AS LONG, dot AS LONG, c AS LONG
    IF MoreNumbers%(d, p) = 0 THEN EXIT FUNCTION
    a = p: IF INSTR("+-", MID$(d, p, 1)) THEN p = p + 1
    DO WHILE p <= LEN(d)
        c = ASC(d, p)
        SELECT CASE c
            CASE 48 TO 57
            CASE 46: IF dot THEN EXIT DO ELSE dot = -1
            CASE 69, 101: dot = -1: IF p < LEN(d) _ANDALSO INSTR("+-", MID$(d, p + 1, 1)) > 0 THEN p = p + 1
            CASE ELSE: EXIT DO
        END SELECT
        p = p + 1
    LOOP
    NextNumber# = VAL(MID$(d, a, p - a))
END FUNCTION

FUNCTION MoreNumbers% (d AS STRING, p AS LONG) ' past spaces and commas: is a number there?
    DO WHILE p <= LEN(d)
        SELECT CASE ASC(d, p)
            CASE 0 TO 32, 44: p = p + 1
            CASE 48 TO 57, 45, 46, 43: MoreNumbers% = -1: EXIT FUNCTION
            CASE ELSE: EXIT FUNCTION
        END SELECT
    LOOP
END FUNCTION

FUNCTION NextFlag& (d AS STRING, p AS LONG) ' an arc's 0 or 1, one digit even with no space after it
    IF MoreNumbers%(d, p) THEN NextFlag& = VAL(MID$(d, p, 1)): p = p + 1
END FUNCTION

' Moved to the middle and scaled so that the longer side is -1 to 1
SUB LogoFit
    DIM i AS LONG, k AS LONG, x0 AS SINGLE, x1 AS SINGLE, y0 AS SINGLE, y1 AS SINGLE, s AS SINGLE, bx0 AS SINGLE, bx1 AS SINGLE, by0 AS SINGLE, by1 AS SINGLE
    ' a first shape with four corners that is as big as all the rest is a background: not lit
    IF LSN > 1 _ANDALSO LS(1).last - LS(1).first = 4 THEN
        LogoBox 1, 1, bx0, by0, bx1, by1: LogoBox 2, LSN, x0, y0, x1, y1
        IF bx0 <= x0 AND by0 <= y0 AND bx1 >= x1 AND by1 >= y1 THEN
            FOR i = 2 TO LSN: LS(i - 1) = LS(i): NEXT
            LSN = LSN - 1
        END IF
    END IF
    LogoBox 1, LSN, x0, y0, x1, y1
    s = 2 / _MAX(.0001, _MAX(x1 - x0, y1 - y0)): LOGOTOP = (y1 - y0) * s / 2
    FOR i = LS(1).first TO LPN
        LP(i).x = (LP(i).x - (x0 + x1) / 2) * s: LP(i).y = (LP(i).y - (y0 + y1) / 2) * s
    NEXT
    FOR k = 1 TO LSN
        LogoBox k, k, x0, y0, x1, y1
        LS(k).x = (x0 + x1) / 2: LS(k).y = (y0 + y1) / 2
        LS(k).r = _MAX(.01, _MAX(x1 - x0, y1 - y0) / 2)
        LS(k).edgeW = LS(k).edgeW * s: LS(k).long1 = 0
        FOR i = LS(k).first + 1 TO LS(k).last
            IF LP(i).begins = 0 THEN LS(k).long1 = LS(k).long1 + SQR((LP(i).x - LP(i - 1).x) ^ 2 + (LP(i).y - LP(i - 1).y) ^ 2)
        NEXT
    NEXT
END SUB

SUB LogoBox (a AS LONG, b AS LONG, x0 AS SINGLE, y0 AS SINGLE, x1 AS SINGLE, y1 AS SINGLE)
    DIM k AS LONG, i AS LONG
    x0 = 1E+30: y0 = 1E+30: x1 = -1E+30: y1 = -1E+30
    FOR k = a TO b
        FOR i = LS(k).first TO LS(k).last
            x0 = _MIN(x0, LP(i).x): x1 = _MAX(x1, LP(i).x): y0 = _MIN(y0, LP(i).y): y1 = _MAX(y1, LP(i).y)
        NEXT
    NEXT
END SUB

FUNCTION LogoStep! ' how far apart the outlines' dots are
    LogoStep! = .02
END FUNCTION

' Along every line of every shape, a dot each LogoStep!
SUB LogoOutline
    DIM k AS LONG, i AS LONG, d AS SINGLE, l AS SINGLE, f AS SINGLE, all AS SINGLE, stp AS SINGLE
    FOR k = 1 TO LSN: all = all + LS(k).long1: NEXT
    stp = LogoStep!
    REDIM LO(1 TO INT(all / stp) + LPN + 2) AS LOGO_DOT
    FOR k = 1 TO LSN
        d = 0
        FOR i = LS(k).first + 1 TO LS(k).last
            IF LP(i).begins = 0 THEN
                l = SQR((LP(i).x - LP(i - 1).x) ^ 2 + (LP(i).y - LP(i - 1).y) ^ 2)
                DO WHILE d < l _ANDALSO LON < UBOUND(LO)
                    f = d / l: LON = LON + 1
                    LO(LON).x = LP(i - 1).x + (LP(i).x - LP(i - 1).x) * f: LO(LON).y = LP(i - 1).y + (LP(i).y - LP(i - 1).y) * f
                    LO(LON).ink = LS(k).ink: LO(LON).shape = k: LO(LON).lit = Lamp~&(LS(k).ink) <> 0
                    d = d + stp
                LOOP
                d = d - l
            END IF
        NEXT
    NEXT
END SUB

' The grid of dots. Each is asked at 3 x 3 places which shape is there; most votes win.
' (Inside or outside: go along a row and count the lines crossed, up as +1, down as -1.
' Not 0 = inside. That is SVG's "nonzero" rule.)
SUB LogoFill
    DIM n AS LONG, big AS LONG, k AS LONG, i AS LONG, x AS LONG, y AS LONG, sy AS SINGLE, xs AS SINGLE, c AS LONG, j AS LONG, w1 AS LONG, best AS LONG, a AS LONG
    DIM x0 AS LONG, x1 AS LONG, y0 AS LONG, y1 AS LONG, dx AS SINGLE, dy AS SINGLE, l AS SINGLE, f AS SINGLE, hw AS SINGLE, px AS SINGLE, py AS SINGLE, v1 AS LONG
    n = V.detail: big = n * 3
    DIM g(0 TO big - 1, 0 TO big - 1) AS LONG, turn(0 TO big) AS LONG, votes(0 TO LSN * 2) AS LONG
    FOR k = 1 TO LSN
        IF LS(k).filled THEN
            FOR y = 0 TO big - 1
                sy = (y + .5) / big * 2 - 1
                FOR x = 0 TO big: turn(x) = 0: NEXT
                FOR i = LS(k).first + 1 TO LS(k).last
                    IF LP(i).begins = 0 THEN
                        IF (LP(i - 1).y <= sy) <> (LP(i).y <= sy) THEN
                            xs = LP(i - 1).x + (sy - LP(i - 1).y) / (LP(i).y - LP(i - 1).y) * (LP(i).x - LP(i - 1).x)
                            c = Clamp!(-INT(-((xs + 1) / 2 * big - .5)), 0, big)
                            IF LP(i).y > LP(i - 1).y THEN turn(c) = turn(c) + 1 ELSE turn(c) = turn(c) - 1
                        END IF
                    END IF
                NEXT
                w1 = 0
                FOR x = 0 TO big - 1
                    w1 = w1 + turn(x): IF w1 THEN g(x, y) = k
                NEXT
            NEXT
        END IF
        hw = LS(k).edgeW / 2 ' its outline: every place nearer to a line than half the width
        IF LS(k).edge <> 0 _ANDALSO hw > 0 THEN
            IF hw < .7 / n _ANDALSO LS(k).filled = 0 THEN hw = .7 / n ' (a line on its own shows)
            FOR i = LS(k).first + 1 TO LS(k).last
                IF LP(i).begins = 0 THEN
                    x0 = Clamp!(INT((_MIN(LP(i).x, LP(i - 1).x) - hw + 1) / 2 * big), 0, big - 1): x1 = Clamp!(INT((_MAX(LP(i).x, LP(i - 1).x) + hw + 1) / 2 * big), 0, big - 1)
                    y0 = Clamp!(INT((_MIN(LP(i).y, LP(i - 1).y) - hw + 1) / 2 * big), 0, big - 1): y1 = Clamp!(INT((_MAX(LP(i).y, LP(i - 1).y) + hw + 1) / 2 * big), 0, big - 1)
                    dx = LP(i).x - LP(i - 1).x: dy = LP(i).y - LP(i - 1).y: l = dx * dx + dy * dy
                    FOR y = y0 TO y1
                        FOR x = x0 TO x1
                            px = (x + .5) / big * 2 - 1 - LP(i - 1).x: py = (y + .5) / big * 2 - 1 - LP(i - 1).y
                            f = 0: IF l > 0 THEN f = Clamp!((px * dx + py * dy) / l, 0, 1)
                            IF (px - dx * f) ^ 2 + (py - dy * f) ^ 2 <= hw * hw THEN g(x, y) = LSN + k
                        NEXT
                    NEXT
                END IF
            NEXT
        END IF
    NEXT
    REDIM LD(1 TO n * n) AS LOGO_DOT
    FOR y = 0 TO n - 1
        FOR x = 0 TO n - 1
            FOR i = 0 TO LSN * 2: votes(i) = 0: NEXT
            FOR j = 0 TO 2: FOR i = 0 TO 2: v1 = g(x * 3 + i, y * 3 + j): votes(v1) = votes(v1) + 2
            NEXT: NEXT
            best = 0
            FOR i = 0 TO LSN * 2
                a = votes(i): IF i > LSN THEN a = a * .6 ' (thin outlines do not eat the shape)
                IF a > votes(best) - (best > LSN) * -votes(best) * .4 THEN best = i
            NEXT
            IF best > 0 THEN
                LDN = LDN + 1
                LD(LDN).x = (x + .5) / n * 2 - 1: LD(LDN).y = (y + .5) / n * 2 - 1
                IF best > LSN THEN LD(LDN).shape = best - LSN: LD(LDN).ink = LS(best - LSN).edge ELSE LD(LDN).shape = best: LD(LDN).ink = LS(best).ink
                LD(LDN).lit = Lamp~&(LD(LDN).ink) <> 0
            END IF
        NEXT
    NEXT
END SUB

' A colour as a light. Black does not shine, so black outlines stay dark (0) - unless the
' whole logo is that dark: then it is lit in white.
FUNCTION Lamp~& (c AS _UNSIGNED LONG)
    DIM i AS LONG, top AS SINGLE
    IF LogoGlow&(c) >= 70 THEN
        top = 255 / _MAX(_RED32(c), _MAX(_GREEN32(c), _BLUE32(c))) ' as bright as that colour gets
        Lamp~& = Mix~&(c, _RGB32(_RED32(c) * top, _GREEN32(c) * top, _BLUE32(c) * top), .8)
        EXIT FUNCTION
    END IF
    FOR i = 1 TO LSN: IF LogoGlow&(LS(i).ink) >= 70 THEN EXIT FUNCTION
    NEXT
    Lamp~& = &HFFFFFFFF
END FUNCTION

FUNCTION LogoGlow& (c AS _UNSIGNED LONG)
    LogoGlow& = _MAX(_RED32(c), _MAX(_GREEN32(c), _BLUE32(c)))
END FUNCTION

' A .png, .jpg, .bmp ...: its pixels are the dots, and the ones at its edges the outline
SUB LogoFromPicture (f AS STRING)
    DIM img AS LONG, n AS LONG, w1 AS LONG, h1 AS LONG, x AS LONG, y AS LONG, s AS SINGLE, c AS _UNSIGNED LONG, os AS LONG, i AS LONG
    img = _LOADIMAGE(f, 32)
    IF img >= -1 THEN SCRIPTERR = "NOT A PICTURE: " + f: LOGOIS = "": EXIT SUB
    n = V.detail: w1 = _WIDTH(img): h1 = _HEIGHT(img): s = _MAX(w1, h1) / n: LOGOTOP = h1 / _MAX(w1, h1)
    DIM g(-1 TO n, -1 TO n) AS _UNSIGNED LONG
    REDIM LD(1 TO n * n) AS LOGO_DOT, LO(1 TO n * n) AS LOGO_DOT
    os = _SOURCE: _SOURCE img
    LSN = 1: LS(1).ink = &HFFFFFFFF: LS(1).r = 1
    FOR y = 0 TO n - 1: FOR x = 0 TO n - 1
            i = (y + .5) * s - (_MAX(w1, h1) - h1) / 2
            IF i >= 0 _ANDALSO i < h1 _ANDALSO (x + .5) * s - (_MAX(w1, h1) - w1) / 2 >= 0 _ANDALSO (x + .5) * s - (_MAX(w1, h1) - w1) / 2 < w1 THEN
                c = POINT(INT((x + .5) * s - (_MAX(w1, h1) - w1) / 2), i)
                IF _ALPHA32(c) > 127 THEN g(x, y) = c OR &HFF000000
            END IF
    NEXT: NEXT
    _SOURCE os: _FREEIMAGE img
    FOR y = 0 TO n - 1: FOR x = 0 TO n - 1
            IF g(x, y) THEN
                LDN = LDN + 1
                LD(LDN).x = (x + .5) / n * 2 - 1: LD(LDN).y = (y + .5) / n * 2 - 1
                LD(LDN).ink = g(x, y): LD(LDN).shape = 1: LD(LDN).lit = Lamp~&(g(x, y)) <> 0
                IF g(x - 1, y) = 0 OR g(x + 1, y) = 0 OR g(x, y - 1) = 0 OR g(x, y + 1) = 0 THEN LON = LON + 1: LO(LON) = LD(LDN)
            END IF
    NEXT: NEXT
    IF LDN = 0 THEN SCRIPTERR = "NOTHING IN THE LOGO PICTURE: " + f: LOGOIS = "": EXIT SUB
    IF LON = 0 THEN LON = 1: LO(1) = LD(1)
END SUB

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #10 THE SCRIPT
'   A show of your own, a line a shell (or a volley of them):
'
'       AT 0 PEONY X 50 Y 30 COLOR RED
'       AT 1 TO 9 EVERY 0.5 RANDOM X 10 ~ 90
'       AT 10 COUNT 5 GAP 0.1 WILLOW X 10 TO 90 COLOR GOLD
'       AT 12 TEXT "QB64PE" SIZE 60
'
'   n TO m = spread evenly over the shells of the line, n ~ m = anywhere between.
'   BALLDROP.md has all of it.
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
SUB ReadScript
    DIM all AS STRING, l AS STRING, p AS LONG, n AS LONG, f AS STRING, h1 AS LONG
    all = V.script
    IF LEN(V.showFile) THEN
        f = BesideSource$(V.showFile)
        IF _FILEEXISTS(f) = 0 THEN SCRIPTERR = "SHOW FILE NOT FOUND: " + f: EXIT SUB
        h1 = FREEFILE
        OPEN f FOR BINARY ACCESS READ AS #h1
        l = SPACE$(LOF(h1)): GET #h1, , l
        CLOSE #h1
        all = l + CHR$(10) + all ' (the file's lines, then the form's)
    END IF
    all = all + CHR$(10)
    DO WHILE LEN(all)
        p = INSTR(all, CHR$(10)): l = LEFT$(all, p - 1): all = MID$(all, p + 1): n = n + 1
        ScriptLine l
        IF LEN(SCRIPTERR) THEN SCRIPTERR = "SHOW LINE " + _TOSTR$(n) + ": " + SCRIPTERR: EXIT SUB
    LOOP
END SUB

SUB ScriptLine (l AS STRING)
    DIM w1(1 TO 80) AS STRING, n AS LONG, i AS LONG, c AS STRING, cur AS STRING, q AS LONG
    DIM kind AS STRING, word1 AS STRING, times AS LONG, count AS LONG, i1 AS LONG, i2 AS LONG, total AS LONG, k AS LONG, at1 AS SINGLE, s AS LONG
    DIM t0 AS SINGLE, t1 AS SINGLE, every AS SINGLE, gap AS SINGLE, lift AS SINGLE, sp AS SINGLE, lf AS SINGLE, gr AS SINGLE, tr AS SINGLE, seed AS LONG
    DIM xa AS SINGLE, xb AS SINGLE, xm AS LONG, ya AS SINGLE, yb AS SINGLE, ym AS LONG, sa AS SINGLE, sb AS SINGLE, sm AS LONG, ink1 AS STRING, fade AS STRING
    DIM junk AS SINGLE, key1 AS STRING, x AS SINGLE, y AS SINGLE, kd AS STRING, col AS _UNSIGNED LONG
    ' the words of the line: "..." is one word, ' starts a comment, commas inside a word stay
    FOR i = 1 TO LEN(l) + 1
        c = MID$(l + " ", i, 1)
        IF c = CHR$(34) THEN
            q = NOT q: cur = cur + c
        ELSEIF q = 0 _ANDALSO (c = " " OR c = CHR$(9) OR c = CHR$(13) OR c = "'") THEN
            IF LEN(cur) _ANDALSO n < 80 THEN n = n + 1: w1(n) = cur
            cur = ""
            IF c = "'" THEN EXIT FOR
        ELSE
            cur = cur + c
        END IF
    NEXT
    IF q THEN SCRIPTERR = "A " + CHR$(34) + " IS MISSING": EXIT SUB
    IF n = 0 THEN EXIT SUB
    FOR i = 1 TO n: IF LEFT$(w1(i), 1) <> CHR$(34) THEN w1(i) = UCASE$(w1(i))
    NEXT
    IF w1(1) <> "AT" THEN SCRIPTERR = "A LINE STARTS WITH AT AND A TIME, NOT " + w1(1): EXIT SUB

    ' what a line has when it does not say
    count = 1: gap = 0: lift = V.lift: sp = 1: lf = 1: gr = 1: tr = 1: seed = 1: ink1 = "RANDOM"
    xa = 15: xb = 85: xm = 2: ya = V.high * 100: yb = V.low * 100: ym = 2: sa = 45: sb = 45: every = 0
    i = 2
    ScriptRange w1(), n, i, "AT", t0, t1, k
    IF LEN(SCRIPTERR) THEN EXIT SUB
    IF k = 2 THEN SCRIPTERR = "AT n ~ m: USE AT n TO m EVERY s": EXIT SUB
    DO WHILE i <= n
        key1 = w1(i): i = i + 1
        SELECT CASE key1
            CASE "X": ScriptRange w1(), n, i, key1, xa, xb, xm
            CASE "Y": ScriptRange w1(), n, i, key1, ya, yb, ym
            CASE "SIZE": ScriptRange w1(), n, i, key1, sa, sb, sm
            CASE "EVERY": ScriptRange w1(), n, i, key1, every, junk, k: IF every < .02 THEN SCRIPTERR = "EVERY NEEDS 0.02 OR MORE"
            CASE "COUNT": ScriptRange w1(), n, i, key1, junk, junk, k: count = junk: IF count < 1 _ORELSE count > 200 THEN SCRIPTERR = "COUNT IS 1 TO 200"
            CASE "GAP": ScriptRange w1(), n, i, key1, gap, junk, k
            CASE "LIFT": ScriptRange w1(), n, i, key1, lift, junk, k: IF lift < 0 _ORELSE lift > 10 THEN SCRIPTERR = "LIFT IS 0 TO 10"
            CASE "SPARKS": ScriptRange w1(), n, i, key1, sp, junk, k: sp = sp / 100
            CASE "LIFE": ScriptRange w1(), n, i, key1, lf, junk, k: lf = lf / 100: IF lf <= 0 THEN SCRIPTERR = "LIFE IS MORE THAN 0"
            CASE "GRAVITY": ScriptRange w1(), n, i, key1, gr, junk, k: gr = gr / 100
            CASE "TRAIL": ScriptRange w1(), n, i, key1, tr, junk, k: tr = tr / 100
            CASE "SEED": ScriptRange w1(), n, i, key1, junk, junk, k: seed = junk
            CASE "COLOR", "FADE"
                IF i > n THEN SCRIPTERR = key1 + " NEEDS A COLOR": EXIT SUB
                FOR k = 1 TO Pieces&(w1(i), ",")
                    IF InkOk%(Piece$(w1(i), ",", k)) = 0 THEN SCRIPTERR = "NO SUCH COLOR: " + Piece$(w1(i), ",", k): EXIT SUB
                NEXT
                IF key1 = "COLOR" THEN ink1 = w1(i) ELSE fade = w1(i)
                i = i + 1
            CASE ELSE
                IF LEFT$(key1, 1) = CHR$(34) THEN
                    word1 = MID$(key1, 2, LEN(key1) - 2)
                ELSEIF key1 = "RANDOM" _ORELSE KindOk%(key1) THEN
                    IF LEN(kind) THEN SCRIPTERR = "TWO SHELLS ON ONE LINE: " + kind + " AND " + key1: EXIT SUB
                    kind = key1
                    IF kind = "SHAPE" THEN ' SHAPE 3 = the logo's third shape
                        ScriptRange w1(), n, i, key1, junk, junk, k: word1 = _TOSTR$(CLNG(junk))
                        IF LEN(SCRIPTERR) = 0 _ANDALSO (junk < 1 _ORELSE junk > LSN) THEN SCRIPTERR = "SHAPE IS 1 TO " + _TOSTR$(LSN) + " (THE LOGO'S SHAPES)"
                    END IF
                ELSE
                    SCRIPTERR = "WHAT IS " + key1 + "?"
                END IF
        END SELECT
        IF LEN(SCRIPTERR) THEN EXIT SUB
    LOOP
    IF LEN(kind) = 0 THEN SCRIPTERR = "WHICH SHELL? (PEONY, WILLOW, RANDOM ...)": EXIT SUB
    IF kind = "TEXT" _ANDALSO LEN(word1) = 0 THEN SCRIPTERR = "TEXT NEEDS ITS WORDS IN " + CHR$(34) + CHR$(34): EXIT SUB
    IF t1 <> t0 _ANDALSO every = 0 THEN SCRIPTERR = "AT n TO m NEEDS EVERY s": EXIT SUB
    IF t1 < t0 THEN SCRIPTERR = "AT n TO m: m IS BEFORE n": EXIT SUB

    times = 1: IF every > 0 _ANDALSO t1 > t0 THEN times = INT((t1 - t0) / every + 1.0001)
    total = times * count
    FOR i1 = 0 TO times - 1
        FOR i2 = 0 TO count - 1
            k = i1 * count + i2 ' this one's number on the line
            at1 = t0 + i1 * every + i2 * gap
            s = V.seed * 17 + CLNG(t0 * 100) * 3 + seed * 1009 + k * 31 + LEN(l)
            x = Between!(xa, xb, xm, k, total, s): y = Between!(ya, yb, ym, k, total, s + 1)
            kd = kind
            IF kind = "RANDOM" THEN kd = Piece$("PEONY|CHRYSANTHEMUM|WILLOW|PALM|RING|SATURN|CROSSETTE|CRACKLE|STROBE|HEART|STAR|SPIRAL", "|", 1 + INT(Rn!(s, 50) * 12))
            NewShell kd, at1, W * x / 100, H * y / 100, Between!(sa, sb, sm, k, total, s + 2) * U * V.shellSize, s
            col = Ink~&(Piece$(ink1, ",", 1 + k MOD Pieces&(ink1, ",")), s) ' RED,WHITE,BLUE = in turn
            SH(SHN).ink = col: SH(SHN).ink2 = col
            IF LEN(fade) THEN SH(SHN).ink2 = Ink~&(Piece$(fade, ",", 1 + k MOD Pieces&(fade, ",")), s + 1)
            SH(SHN).lift = lift: SH(SHN).word = word1
            SH(SHN).sparks = sp: SH(SHN).life = lf: SH(SHN).gravity = gr: SH(SHN).trail = tr
        NEXT
    NEXT
END SUB

' A number, or n TO m (how = 1), or n ~ m (how = 2); i moves past it
SUB ScriptRange (w1() AS STRING, n AS LONG, i AS LONG, what AS STRING, a AS SINGLE, b AS SINGLE, how AS LONG)
    how = 0
    IF i > n THEN SCRIPTERR = what + " NEEDS A NUMBER": EXIT SUB
    IF NumOk%(w1(i)) = 0 THEN SCRIPTERR = what + " NEEDS A NUMBER, NOT " + w1(i): EXIT SUB
    a = VAL(w1(i)): b = a: i = i + 1
    IF i <= n THEN
        IF w1(i) = "TO" OR w1(i) = "~" THEN
            how = 1: IF w1(i) = "~" THEN how = 2
            IF i + 1 > n THEN SCRIPTERR = what + " ... " + w1(i) + " NEEDS A NUMBER": EXIT SUB
            IF NumOk%(w1(i + 1)) = 0 THEN SCRIPTERR = what + " NEEDS A NUMBER, NOT " + w1(i + 1): EXIT SUB
            b = VAL(w1(i + 1)): i = i + 2
        END IF
    END IF
END SUB

FUNCTION Between! (a AS SINGLE, b AS SINGLE, how AS LONG, k AS LONG, total AS LONG, seed AS LONG)
    Between! = a
    IF how = 1 _ANDALSO total > 1 THEN Between! = a + (b - a) * k / (total - 1)
    IF how = 2 THEN Between! = a + (b - a) * Rn!(seed, 51)
END FUNCTION

FUNCTION NumOk% (s AS STRING)
    DIM i AS LONG, d AS LONG, dots AS LONG
    FOR i = 1 TO LEN(s)
        SELECT CASE MID$(s, i, 1)
            CASE "0" TO "9": d = d + 1
            CASE ".": dots = dots + 1
            CASE "-", "+": IF i > 1 THEN EXIT FUNCTION
            CASE ELSE: EXIT FUNCTION
        END SELECT
    NEXT
    NumOk% = d > 0 AND dots < 2
END FUNCTION

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #11 THE SOUND
'   No sound files: every sound is made here, from sine waves and noise. SoundMake asks
'   the same list of shells the picture is drawn from, so a boom is where its flash is,
'   in time and from left to right. SoundSave writes a .WAV: put it on the X-sheet.
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
SUB SoundMake (from AS SINGLE, secs AS SINGLE)
    DIM i AS LONG, k AS LONG, pan AS SINGLE, big AS SINGLE, v1 AS SINGLE, p AS SINGLE, q AS SINGLE
    WAV0 = from: WN = secs * RATE
    REDIM WL(0 TO WN - 1) AS SINGLE, WR(0 TO WN - 1) AS SINGLE

    FOR i = 1 TO SHN
        IF SH(i).t + 5 > from _ANDALSO SH(i).t - 5 < from + secs _ANDALSO SH(i).bright > .05 THEN
            pan = Clamp!(SH(i).x / W, 0, 1): big = Clamp!(SH(i).size / (50 * U), .3, 2.2): v1 = SH(i).bright
            IF SH(i).lift > .2 THEN SndWhistle SH(i).t - SH(i).lift, SH(i).lift, pan, v1 * V.vWhistle * .16, SH(i).seed
            SndBoom SH(i).t, big, pan, v1 * V.vBoom * .5 * SQR(big), SH(i).seed
            SELECT CASE SH(i).kind
                CASE "CRACKLE": SndCrackle SH(i).t + 1.4 * V.life * SH(i).life, 1, pan, v1 * V.vCrackle * .5, SH(i).seed, 130
                CASE "STROBE": SndCrackle SH(i).t + .3, 2.6 * V.life * SH(i).life, pan, v1 * V.vCrackle * .22, SH(i).seed, 60
                CASE "CROSSETTE": SndCrackle SH(i).t + .57 * V.life * SH(i).life, .12, pan, v1 * V.vCrackle * .8, SH(i).seed, 60
                CASE "WILLOW", "CHRYSANTHEMUM", "PALM": SndCrackle SH(i).t + .25, 1.6 * V.life * SH(i).life, pan, v1 * V.vCrackle * .1, SH(i).seed, 160
            END SELECT
        END IF
    NEXT

    FOR i = 1 TO V.final ' the last count: a beep a second, higher for the last three, and a heartbeat
        IF i <= 3 THEN p = 1318.5 ELSE p = 880
        SndTone -i, .16, p, .5, V.vTick * .22, 12, 3
        SndTone -i, .3, 62, .5, V.vTick * .5, 9, 1
        SndTone -i + .5, .2, 55, .5, V.vTick * .22, 12, 1
    NEXT
    FOR i = V.final + 1 TO 60 ' before it, a clock
        q = 2100: IF i AND 1 THEN q = 1700
        SndTone -i, .04, q, .5, V.vTick * .05, 60, 2
    NEXT

    IF V.vBell > 0 THEN ' midnight: a chord of bells, twice
        FOR k = 0 TO 1
            FOR i = 0 TO 4
                p = 261.63 * VAL(MID$("1.0001.2601.4982.0002.520", i * 5 + 1, 5))
                SndBell k * 1.2 + i * .02, p, .25 + .125 * i, V.vBell * .13
            NEXT
        NEXT
    END IF
    IF V.vCrowd > 0 THEN SndCrowd 0, 9, V.vCrowd * .2
    IF V.show <> "NONE" _ANDALSO V.ending = "DRONES" THEN
        p = DronesFrom!
        IF V.vDrone > 0 THEN SndDrones p, V.droneLen, V.vDrone * .14
        FOR i = 2 TO SCN: SndCrowd SC(i).at - .1, 1.3, V.vDrone * .09: NEXT ' they whoosh from scene to scene
        SndBoom p + V.droneLen, 2.6, .5, V.vBoom * 1.1, 1 ' the biggest one
        IF V.vCrowd > 0 THEN SndCrowd p + V.droneLen * .28, 3.5, V.vCrowd * .1: SndCrowd p + V.droneLen + .2, 8, V.vCrowd * .26
    END IF
    IF V.vMusic > 0 THEN SndAuldLangSyne V.musicAt, 60 / V.tempo, V.vMusic * .12

    FOR i = 0 TO WN - 1 ' the volume, and a soft ceiling: louder than 1 bends instead of clipping
        WL(i) = SoftTop!(WL(i) * V.volume): WR(i) = SoftTop!(WR(i) * V.volume)
    NEXT
END SUB

FUNCTION SoftTop! (x AS SINGLE)
    SoftTop! = x / (1 + ABS(x)) * 1.25
    IF ABS(x) > 4 THEN SoftTop! = SGN(x)
END FUNCTION

' Add a sample at n; pan 0 = left, 1 = right
SUB SndAdd (n AS LONG, x AS SINGLE, pan AS SINGLE)
    IF n < 0 _ORELSE n >= WN THEN EXIT SUB
    WL(n) = WL(n) + x * (1.2 - pan): WR(n) = WR(n) + x * (.2 + pan)
END SUB

' The bang: a low note that drops, under a burst of noise that gets duller
SUB SndBoom (at1 AS SINGLE, big AS SINGLE, pan AS SINGLE, vol AS SINGLE, seed AS LONG)
    DIM n AS LONG, s0 AS LONG, tt AS SINGLE, ph AS SINGLE, lp AS SINGLE, lp2 AS SINGLE, e AS SINGLE, k AS SINGLE, x AS SINGLE, r AS _UNSIGNED LONG
    s0 = (at1 - WAV0) * RATE: r = seed * 7919 + 12345
    FOR n = 0 TO RATE * (.9 + .5 * big)
        tt = n / RATE
        r = r * 1664525 + 1013904223
        x = r / 2147483648 - 1 '                                      noise, -1 to 1
        k = .02 + .5 * EXP(-tt * 26): lp = lp + (x - lp) * k '        ... through a filter that closes
        lp2 = lp2 + (lp - lp2) * .5
        ph = ph + (34 + 85 * EXP(-tt * 9)) / RATE
        e = EXP(-tt * 4.2 / big)
        SndAdd s0 + n, (lp2 * 2.6 + SIN(ph * TAU) * .9) * e * vol, pan
    NEXT
END SUB

' The rocket: a thump, then a thin whistle that rises and wavers
SUB SndWhistle (at1 AS SINGLE, secs AS SINGLE, pan AS SINGLE, vol AS SINGLE, seed AS LONG)
    DIM n AS LONG, s0 AS LONG, tt AS SINGLE, ph AS SINGLE, q AS SINGLE, r AS _UNSIGNED LONG, x AS SINGLE, lp AS SINGLE, f AS SINGLE, many AS LONG
    IF vol <= 0 THEN EXIT SUB
    s0 = (at1 - WAV0) * RATE: r = seed * 31 + 99: many = secs * RATE: f = 700 + 500 * Rn!(seed, 90)
    FOR n = 0 TO many - 1
        tt = n / RATE: q = n / many
        r = r * 1664525 + 1013904223: x = r / 2147483648 - 1
        lp = lp + (x - lp) * .12
        ph = ph + (f * (1 + 1.1 * q) + 25 * SIN(tt * 60)) / RATE
        SndAdd s0 + n, (SIN(ph * TAU) * .55 * q + lp * .8) * (1 - q) ^ .5 * _MIN(1, n / 400) * vol, pan
        IF tt < .12 THEN SndAdd s0 + n, SIN(tt * TAU * 80) * EXP(-tt * 30) * vol * 3, pan
    NEXT
END SUB

' Crackles: tiny clicks, thick at first
SUB SndCrackle (at1 AS SINGLE, secs AS SINGLE, pan AS SINGLE, vol AS SINGLE, seed AS LONG, many AS LONG)
    DIM i AS LONG, n AS LONG, s0 AS LONG, r AS _UNSIGNED LONG, v1 AS SINGLE, p AS SINGLE, x AS SINGLE
    IF vol <= 0 THEN EXIT SUB
    r = seed * 131 + 7
    FOR i = 1 TO many
        s0 = (at1 + secs * Rn!(seed + i, 91) ^ 1.4 - WAV0) * RATE
        v1 = vol * (.3 + .7 * Rn!(seed + i, 92)): p = Clamp!(pan + (Rn!(seed + i, 93) - .5) * .4, 0, 1)
        FOR n = 0 TO 500
            r = r * 1664525 + 1013904223: x = r / 2147483648 - 1
            SndAdd s0 + n, x * EXP(-n / 90) * v1, p
        NEXT
    NEXT
END SUB

' A note. shape 1 = sine, 2 = triangle, 3 = square; fade = how fast it dies
SUB SndTone (at1 AS SINGLE, secs AS SINGLE, freq AS SINGLE, pan AS SINGLE, vol AS SINGLE, fade AS SINGLE, shape AS LONG)
    DIM n AS LONG, s0 AS LONG, tt AS SINGLE, x AS SINGLE, ph AS SINGLE, many AS LONG
    IF vol <= 0 THEN EXIT SUB
    s0 = (at1 - WAV0) * RATE: many = secs * RATE
    IF s0 + many < 0 _ORELSE s0 >= WN THEN EXIT SUB
    FOR n = 0 TO many - 1
        tt = n / RATE: ph = Frac!(tt * freq)
        SELECT CASE shape
            CASE 1: x = SIN(ph * TAU)
            CASE 2: x = ABS(ph * 4 - 2) - 1
            CASE 3: IF ph < .5 THEN x = .6 ELSE x = -.6
        END SELECT
        SndAdd s0 + n, x * EXP(-tt * fade) * _MIN(1, n / 60) * _MIN(1, (many - n) / 200) * vol, pan
    NEXT
END SUB

' A bell is several notes that do not quite agree; the high ones die first
SUB SndBell (at1 AS SINGLE, freq AS SINGLE, pan AS SINGLE, vol AS SINGLE)
    SndTone at1, 5, freq, pan, vol, .9, 1
    SndTone at1, 4, freq * 2.01, pan, vol * .6, 1.5, 1
    SndTone at1, 3, freq * 2.76, pan, vol * .4, 2.4, 1
    SndTone at1, 1.5, freq * 5.4, pan, vol * .25, 5, 1
END SUB

' The drones: a hum that climbs, and an arpeggio that grows with the bird
SUB SndDrones (at1 AS SINGLE, secs AS SINGLE, vol AS SINGLE)
    DIM n AS LONG, s0 AS LONG, tt AS SINGLE, q AS SINGLE, p1 AS SINGLE, p2 AS SINGLE, f AS SINGLE, i AS LONG, e AS SINGLE, k AS LONG
    s0 = (at1 - WAV0) * RATE
    FOR n = 0 TO secs * RATE - 1
        tt = n / RATE: q = tt / secs
        f = 87.31: IF q > .85 THEN f = 87.31 * 2 ^ ((q - .85) / .15 * 2) '        two octaves up at the end
        p1 = p1 + f / RATE: p2 = p2 + f * 1.503 / RATE
        e = Clamp!(q * 6, 0, 1) * Clamp!((1 - q) * 60, 0, 1) * (.5 + q)
        SndAdd s0 + n, ((ABS(Frac!(p1) * 4 - 2) - 1) + (ABS(Frac!(p2) * 4 - 2) - 1) * .6) * e * vol * (.8 + .2 * SIN(tt * 31)), .5 + .4 * SIN(tt * .9)
    NEXT
    DO WHILE i * .16 < secs * .97 ' F major and D minor by turns: the same key as the tune
        q = i * .16 / secs: k = VAL(MID$("0007121619161207", (i MOD 8) * 2 + 1, 2)) '     half-notes above F
        IF (i \ 16) AND 1 THEN k = VAL(MID$("0007121519151207", (i MOD 8) * 2 + 1, 2)) - 3
        SndTone at1 + i * .16, .4, 174.61 * 2 ^ (k / 12), .2 + .6 * (i AND 1), vol * (.15 + .9 * q), 7, 2
        i = i + 1
    LOOP
END SUB

' The crowd: noise in the shape of voices, that swells and dies away
SUB SndCrowd (at1 AS SINGLE, secs AS SINGLE, vol AS SINGLE)
    DIM n AS LONG, s0 AS LONG, tt AS SINGLE, r AS _UNSIGNED LONG, x AS SINGLE, a AS SINGLE, b AS SINGLE, a2 AS SINGLE, b2 AS SINGLE, e AS SINGLE, y AS SINGLE
    s0 = (at1 - WAV0) * RATE: r = 4242
    FOR n = 0 TO secs * RATE
        tt = n / RATE
        r = r * 1664525 + 1013904223: x = r / 2147483648 - 1
        a = a + .13 * b: b = b + .13 * (x - a - .22 * b) '            (two filters that ring, near 900
        a2 = a2 + .2 * b2: b2 = b2 + .2 * (x - a2 - .25 * b2) '         and 1400 Hz: "aah" and "eeh")
        y = a + a2 * .7
        e = _MIN(1, tt * 5) * (1 - tt / secs) ^ 1.3 * (.75 + .15 * SIN(tt * 7) + .1 * SIN(tt * 17.3))
        SndAdd s0 + n, y * e * vol, .5 + .3 * SIN(tt * 1.3)
    NEXT
END SUB

' "Auld Lang Syne" (traditional): the tune, and a bass under it
SUB SndAuldLangSyne (at1 AS SINGLE, beat AS SINGLE, vol AS SINGLE)
    DIM m AS STRING, i AS LONG, n AS LONG, note AS LONG, beats AS SINGLE, at2 AS SINGLE, f AS SINGLE, l AS STRING
    ' a note and its beats: C4 1 is a middle C, one beat long
    m = "C4 1 F4 1.5 F4 .5 F4 1 A4 1 G4 1.5 F4 .5 G4 1 A4 1 F4 1.5 F4 .5 A4 1 C5 1 D5 3 "
    m = m + "D5 1 C5 1.5 A4 .5 A4 1 F4 1 G4 1.5 F4 .5 G4 1 A4 1 F4 1.5 D4 .5 D4 1 C4 1 F4 3 "
    m = m + "D5 1 C5 1.5 A4 .5 A4 1 F4 1 G4 1.5 F4 .5 G4 1 D5 1 C5 1.5 A4 .5 A4 1 C5 1 D5 3 "
    m = m + "D5 1 C5 1.5 A4 .5 A4 1 F4 1 G4 1.5 F4 .5 G4 1 A4 1 F4 1.5 D4 .5 D4 1 C4 1 F4 3"
    at2 = at1: n = Pieces&(m, " ")
    FOR i = 1 TO n STEP 2
        l = Piece$(m, " ", i): beats = VAL(Piece$(m, " ", i + 1))
        note = INSTR("C D EF G A B", LEFT$(l, 1)) - 1 + (VAL(MID$(l, 2)) - 4) * 12 ' half-notes above middle C
        f = 261.63 * 2 ^ (note / 12)
        SndTone at2, beats * beat * .95, f, .4, vol, 1.2, 3
        SndTone at2, beats * beat * .95, f * 2.005, .65, vol * .35, 2, 2
        at2 = at2 + beats * beat
    NEXT
    m = "FCFBFCBFFCFBFCBF" ' a chord a bar, played as bass notes: 1 - 5 - 8 - 5
    FOR i = 0 TO 63
        f = 87.31 ' F
        SELECT CASE MID$(m, i \ 4 + 1, 1)
            CASE "C": f = 65.41
            CASE "B": f = 58.27: IF (i \ 4) MOD 8 = 6 _ANDALSO (i AND 2) THEN f = 65.41
        END SELECT
        IF i AND 1 THEN f = f * 1.4983
        IF (i AND 3) = 2 THEN f = f * 2
        SndTone at1 + (i + 1) * beat, beat * .9, f, .5, vol * 1.6, 2, 2
    NEXT
END SUB

SUB SoundSave (f AS STRING)
    DIM h1 AS LONG, d AS STRING, i AS LONG, n AS LONG, bytes AS LONG
    bytes = WN * 4
    d = SPACE$(bytes)
    FOR i = 0 TO WN - 1
        MID$(d, i * 4 + 1, 4) = MKI$(WL(i) * 32000) + MKI$(WR(i) * 32000)
    NEXT
    IF _FILEEXISTS(f + ".part") THEN KILL f + ".part" ' (its name comes last: nobody reads half a file)
    h1 = FREEFILE
    OPEN f + ".part" FOR BINARY AS #h1
    n = RATE
    d = "RIFF" + MKL$(36 + bytes) + "WAVEfmt " + MKL$(16) + MKI$(1) + MKI$(2) + MKL$(n) + MKL$(n * 4) + MKI$(4) + MKI$(16) + "data" + MKL$(bytes) + d
    PUT #h1, , d
    CLOSE #h1
    IF _FILEEXISTS(f) THEN KILL f
    NAME f + ".part" AS f
END SUB

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #12 THE WINDOW
'   Only in a program you build with STANDALONE = 1 or 2. It asks the computer's clock
'   for T instead of the form, and draws as fast as it can (up to 60 a second).
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
$IF STANDALONE > 0 THEN
    SUB LiveWindow
        DIM img AS LONG, demo AS LONG, demoFrom AS DOUBLE, formClock AS DOUBLE, start AS DOUBLE, k AS LONG, snd AS LONG, i AS LONG, making AS LONG, nth AS LONG, moves AS LONG, from AS SINGLE, wav AS STRING, me1 AS STRING
        DIM mute AS LONG, playing AS LONG, want AS DOUBLE, soundAt AS DOUBLE, fresh AS LONG, msg AS STRING, msgTill AS DOUBLE
        DIM w1 AS LONG, h2 AS LONG, shot AS STRING, frames AS LONG, done AS LONG
        w1 = 320: h2 = 200
        demo = LEN(ENVIRON$("DRAW_CLOCK")) > 0: demoFrom = VAL(ENVIRON$("DRAW_CLOCK")) ' CLOCK=-20 on the command line: start there
        shot = ENVIRON$("BALLDROP_SHOT") ' (a test: BALLDROP_SHOT_AT seconds, the window saved to this file, done)
        $IF STANDALONE = 2 THEN
            IF DRAW_FORM_standalone%(w1, h2) = 0 THEN EXIT SUB
            GIVEN = "ALL"
        $ELSE
            DIM full AS LONG, z AS SINGLE, sw AS LONG, sh1 AS LONG
            SCREEN _NEWIMAGE(960, 600, 32)
            _SCREENSHOW
            _TITLE "BALL DROP 2027 - QB64 PHOENIX EDITION"
        $END IF
        img = _NEWIMAGE(w1, h2, 32)
        me1 = COMMAND$(0): IF _FILEEXISTS(me1) = 0 THEN me1 = _CWD$ + "/" + MID$(me1, _MAX(_INSTRREV(me1, "/"), _INSTRREV(me1, "\")) + 1)
        wav = _DIR$("TEMP") + "balldrop-" + _TOSTR$(INT(TIMER(.001) * 1000)) + "-"
        start = NowSecs#: fresh = -1
        msg = "SPACE: REHEARSE FROM -20   L: LIVE   F: FULL SCREEN   M: MUTE   ESC: QUIT": msgTill = start + 8
        DO
            $IF STANDALONE = 2 THEN
                IF DRAW_FORM_frame%(img) THEN fresh = -1
                done = DRAW_FORM_done%
            $END IF
            IF fresh THEN ' the values changed: read them, make the shells again ...
                fresh = 0
                ReadValues
                MakeShells w1, h2
                IF frames > 0 _ANDALSO V.clock <> formClock THEN ' only CLOCK moved: rehearse from there (RESET: live again)
                    demo = V.clock <> 3: demoFrom = V.clock: start = NowSecs#
                ELSE
                    IF snd THEN _SNDSTOP snd: _SNDCLOSE snd: snd = 0
                    playing = 0: making = 0: soundAt = NowSecs# + .7
                    IF frames = 0 THEN soundAt = 0
                END IF
                formClock = V.clock
            END IF
            ' ... and, once they rest, the sound. It is some seconds' work, so this program starts
            ' itself a second time, with --wav, and goes on drawing until that file is there.
            IF making = 0 _ANDALSO snd = 0 _ANDALSO NowSecs# > soundAt THEN
                making = -1: nth = nth + 1: from = -65
                ENVIRON "BALLDROP_GIVEN=" + GIVEN
                SHELL _HIDE _DONTWAIT CHR$(34) + me1 + CHR$(34) + " --wav " + CHR$(34) + wav + _TOSTR$(nth) + ".wav" + CHR$(34) + " " + _TOSTR$(from) + " " + _TOSTR$(CLNG(_MAX(V.showLen, _MAX(V.musicAt + 66 * 60 / V.tempo, ShowOver!)) + 5 - from))
            END IF
            IF making _ANDALSO _FILEEXISTS(wav + _TOSTR$(nth) + ".wav") THEN
                snd = _SNDOPEN(wav + _TOSTR$(nth) + ".wav"): making = 0: soundAt = NowSecs# + 60
            END IF

            IF demo THEN V.clock = demoFrom + NowSecs# - start ELSE V.clock = -SecsToMidnight#
            DrawShow img
            IF LEN(SCRIPTERR) THEN msg = SCRIPTERR: msgTill = NowSecs# + 1

            ' the sound follows the clock: started where the clock is, moved if they part
            want = V.clock - from
            IF snd > 0 _ANDALSO want >= 0 _ANDALSO want < _SNDLEN(snd) - .1 THEN
                IF playing = 0 _ORELSE ABS(_SNDGETPOS(snd) - want) > .3 THEN
                    moves = moves + 1
                    _SNDSETPOS snd, want
                    IF _SNDPLAYING(snd) = 0 THEN _SNDPLAY snd: _SNDSETPOS snd, want
                    playing = -1
                END IF
                IF mute THEN _SNDVOL snd, 0 ELSE _SNDVOL snd, 1
            ELSEIF playing THEN
                _SNDSTOP snd: playing = 0
            END IF

            $IF STANDALONE = 1 THEN
                sw = _WIDTH(0): sh1 = _HEIGHT(0)
                z = _MIN(sw / w1, sh1 / h2): IF z >= 1 THEN z = INT(z)
                _DEST 0
                CLS
                _PUTIMAGE ((sw - w1 * z) / 2, (sh1 - h2 * z) / 2)-STEP(w1 * z - 1, h2 * z - 1), img, 0
                IF NowSecs# < msgTill THEN _PRINTMODE _KEEPBACKGROUND: COLOR _RGB32(200, 200, 220): _PRINTSTRING ((sw - LEN(msg) * 8) / 2, sh1 - 20), msg
                _DISPLAY
                _LIMIT 60
            $END IF
            _DEST 0

            k = _KEYHIT
            IF k = 27 THEN done = -1
            $IF STANDALONE = 1 THEN
                SELECT CASE k
                    CASE 32: demo = -1: demoFrom = -20: start = NowSecs#
                    CASE 76, 108: demo = 0
                    CASE 77, 109: mute = NOT mute
                    CASE 70, 102: full = NOT full: IF full THEN _FULLSCREEN _SQUAREPIXELS ELSE _FULLSCREEN _OFF
                END SELECT
            $END IF
            IF _EXIT THEN done = -1
            frames = frames + 1
            IF LEN(shot) _ANDALSO NowSecs# - start > VAL(ENVIRON$("BALLDROP_SHOT_AT")) THEN
                _SAVEIMAGE shot, 0
                _DEST _CONSOLE: PRINT "FRAMES"; frames; "PLAYING"; _SNDPLAYING(snd); "OFF BY"; _SNDGETPOS(snd) - want; "MOVES"; moves
                done = -1
            END IF
        LOOP UNTIL done
        IF snd THEN _SNDSTOP snd: _SNDCLOSE snd
        FOR i = 1 TO nth: IF _FILEEXISTS(wav + _TOSTR$(i) + ".wav") THEN KILL wav + _TOSTR$(i) + ".wav"
        NEXT
    END SUB

    FUNCTION NowSecs#
        STATIC last AS DOUBLE, days AS LONG
        DIM t1 AS DOUBLE
        t1 = TIMER(.001)
        IF t1 < last - 43200 THEN days = days + 1 ' TIMER starts again at midnight - tonight of all nights
        last = t1
        NowSecs# = t1 + days * 86400#
    END FUNCTION

    ' Seconds to the next January 1st, 0:00, by this computer's clock. On January 1st
    ' itself: less than 0, the seconds since.
    FUNCTION SecsToMidnight#
        DIM d AS STRING, t1 AS DOUBLE, m AS LONG, dd AS LONG, y AS LONG, i AS LONG, days AS LONG
        DO: d = DATE$: t1 = TIMER(.001): LOOP UNTIL d = DATE$ ' (both from the same day)
        m = VAL(LEFT$(d, 2)): dd = VAL(MID$(d, 4, 2)): y = VAL(RIGHT$(d, 4))
        IF m = 1 _ANDALSO dd = 1 THEN SecsToMidnight# = -t1: EXIT FUNCTION
        days = MonthDays&(m, y) - dd + 1
        FOR i = m + 1 TO 12: days = days + MonthDays&(i, y): NEXT
        SecsToMidnight# = days * 86400# - t1
    END FUNCTION

    FUNCTION MonthDays& (m AS LONG, y AS LONG)
        MonthDays& = VAL(MID$("312831303130313130313031", m * 2 - 1, 2)) + (m = 2 AND (y MOD 4 = 0 AND (y MOD 100 <> 0 OR y MOD 400 = 0))) * -1
    END FUNCTION
$END IF

'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
' #13 TOOLS
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' LIGHT ADDS UP. Two sparks on one pixel are brighter than one, which PSET cannot do. So
' everything that glows goes into LR, LG, LB first, and LightAdd puts it onto the picture.
SUB Light (x AS SINGLE, y AS SINGLE, r AS SINGLE, g AS SINGLE, b AS SINGLE)
    DIM p AS LONG
    IF x < 0 _ORELSE y < 0 _ORELSE x >= W _ORELSE y >= H THEN EXIT SUB
    p = INT(y) * W + INT(x)
    LR(p) = LR(p) + r: LG(p) = LG(p) + g: LB(p) = LB(p) + b
    LIT = -1
END SUB

' A spark's bright head: a dot with a glow around it
SUB Glint (x AS SINGLE, y AS SINGLE, c AS _UNSIGNED LONG, b AS SINGLE)
    DIM r AS SINGLE, g AS SINGLE, bl AS SINGLE
    r = _RED32(c) * b: g = _GREEN32(c) * b: bl = _BLUE32(c) * b
    LightBox x, y, _MAX(1, INT(U + .5)), r + 50 * b, g + 50 * b, bl + 50 * b
    r = r * .38: g = g * .38: bl = bl * .38
    Light x - U, y, r, g, bl: Light x + U, y, r, g, bl
    Light x, y - U, r, g, bl: Light x, y + U, r, g, bl
END SUB

SUB LightBox (x AS SINGLE, y AS SINGLE, size AS LONG, r AS SINGLE, g AS SINGLE, b AS SINGLE)
    DIM i AS LONG, j AS LONG
    FOR j = 0 TO size - 1: FOR i = 0 TO size - 1: Light x + i - size / 2 + .5, y + j - size / 2 + .5, r, g, b: NEXT: NEXT
END SUB

' A round glow, bright in the middle
SUB LightDisc (cx AS SINGLE, cy AS SINGLE, r AS SINGLE, red AS SINGLE, green AS SINGLE, blue AS SINGLE)
    LightRing cx, cy, 0, r, red, green, blue
END SUB

' ... or bright at r0 and gone at r1, with nothing inside r0
SUB LightRing (cx AS SINGLE, cy AS SINGLE, r0 AS SINGLE, r1 AS SINGLE, red AS SINGLE, green AS SINGLE, blue AS SINGLE)
    DIM x AS LONG, y AS LONG, d AS SINGLE, k AS SINGLE
    IF r1 <= r0 THEN EXIT SUB
    FOR y = _MAX(0, INT(cy - r1)) TO _MIN(H - 1, INT(cy + r1))
        FOR x = _MAX(0, INT(cx - r1)) TO _MIN(W - 1, INT(cx + r1))
            d = SQR((x - cx) * (x - cx) + (y - cy) * (y - cy))
            IF d < r1 _ANDALSO d >= r0 THEN k = 1 - (d - r0) / (r1 - r0): k = k * k: Light x, y, red * k, green * k, blue * k
        NEXT
    NEXT
END SUB

' The waiting light onto the picture. (_MEM reads and writes pixels directly, much faster
' than POINT and PSET. A pixel is 4 bytes: blue, green, red, alpha.)
SUB LightAdd (pic AS LONG)
    DIM m AS _MEM, o AS _OFFSET, p AS LONG, c AS _UNSIGNED LONG, r AS SINGLE, g AS SINGLE, b AS SINGLE, top AS SINGLE
    IF LIT = 0 THEN EXIT SUB
    m = _MEMIMAGE(pic)
    FOR p = 0 TO W * H - 1
        IF LR(p) + LG(p) + LB(p) > 1 THEN
            o = m.OFFSET + p * 4
            _MEMGET m, o, c
            r = LR(p): g = LG(p): b = LB(p)
            IF _ALPHA32(c) = 0 THEN ' nothing under it: the light's own colour, as solid as it is bright
                top = _MAX(r, _MAX(g, b))
                IF top > 2 THEN
                    IF top < 255 THEN c = _RGBA32(r / top * 255, g / top * 255, b / top * 255, top) ELSE c = _RGB32(_MIN(255, r), _MIN(255, g), _MIN(255, b))
                END IF
            ELSE
                c = _RGBA32(_MIN(255, _RED32(c) + r), _MIN(255, _GREEN32(c) + g), _MIN(255, _BLUE32(c) + b), _ALPHA32(c))
            END IF
            _MEMPUT m, o, c
        END IF
    NEXT
    _MEMFREE m
    REDIM LR(0 TO W * H - 1) AS SINGLE, LG(0 TO W * H - 1) AS SINGLE, LB(0 TO W * H - 1) AS SINGLE
    LIT = 0
END SUB

' Every pixel to the nearest colour of the VGA palette (or its first 16, the EGA ones).
' DITHER mixes two of them in a pattern where the colour is between them.
SUB ToPalette (pic AS LONG)
    DIM m AS _MEM, o AS _OFFSET, x AS LONG, y AS LONG, c AS _UNSIGNED LONG, a AS LONG, r AS LONG, g AS LONG, b AS LONG, d AS SINGLE, k AS LONG, bay AS STRING, amp AS SINGLE
    IF V.pal = "TRUE" THEN EXIT SUB
    IF PALWHICH <> V.pal THEN
        PALWHICH = V.pal
        k = _NEWIMAGE(1, 1, 256) ' a 256-colour picture starts out with the VGA's own palette
        PALN = 248: IF V.pal = "EGA" THEN PALN = 16
        FOR x = 0 TO 255: PAL(x) = _PALETTECOLOR(x, k): NEXT
        _FREEIMAGE k
        FOR x = 0 TO 32767: PALMEMO(x) = -1: NEXT
    END IF
    bay = "00080210120414060311010915071305" ' the order the dots of a 4 x 4 square fill in
    amp = V.dither * 34: IF V.pal = "EGA" THEN amp = V.dither * 110
    m = _MEMIMAGE(pic)
    FOR y = 0 TO H - 1
        FOR x = 0 TO W - 1
            o = m.OFFSET + (y * W + x) * 4
            _MEMGET m, o, c
            a = _ALPHA32(c)
            IF a THEN
                k = (y AND 3) * 4 + (x AND 3)
                d = VAL(MID$(bay, k * 2 + 1, 2)) / 16 - .5
                IF a < 255 _ANDALSO a / 255 < .5 + d * .9 THEN ' see-through or not, nothing between
                    c = 0
                ELSE
                    r = Clamp!(_RED32(c) + d * amp, 0, 255): g = Clamp!(_GREEN32(c) + d * amp, 0, 255): b = Clamp!(_BLUE32(c) + d * amp, 0, 255)
                    c = PAL(NearestInk%(r, g, b))
                END IF
                _MEMPUT m, o, c
            END IF
        NEXT
    NEXT
    _MEMFREE m
END SUB

' The nearest colour's number; what was found is remembered, 32 steps of each colour
FUNCTION NearestInk% (r AS LONG, g AS LONG, b AS LONG)
    DIM k AS LONG, i AS LONG, d AS LONG, best AS LONG, dr AS LONG, dg AS LONG, db AS LONG, r1 AS LONG, g1 AS LONG, b1 AS LONG
    k = (r \ 8) * 1024 + (g \ 8) * 32 + b \ 8
    IF PALMEMO(k) < 0 THEN
        r1 = (r \ 8) * 255 \ 31: g1 = (g \ 8) * 255 \ 31: b1 = (b \ 8) * 255 \ 31
        best = 2000000000
        FOR i = 0 TO PALN - 1
            dr = _RED32(PAL(i)) - r1: dg = _GREEN32(PAL(i)) - g1: db = _BLUE32(PAL(i)) - b1
            d = dr * dr * 3 + dg * dg * 4 + db * db * 2
            IF d < best THEN best = d: PALMEMO(k) = i
        NEXT
    END IF
    NearestInk% = PALMEMO(k)
END FUNCTION

' LETTERS: QB64's own 8 x 16 (or 8 x 8) font, blown up to any size and coloured in. x, y is
' the middle; s the size of one dot. looks: SOLID, CHROME, LED, OUTLINE
SUB Letters (l AS STRING, x AS SINGLE, y AS SINGLE, s AS SINGLE, fh AS LONG, look AS STRING, c1 AS _UNSIGNED LONG, c2 AS _UNSIGNED LONG, solid AS SINGLE)
    DIM g AS LONG, gw AS LONG, px AS LONG, py AS LONG, x0 AS LONG, y0 AS LONG, dw AS LONG, dh AS LONG, sx AS SINGLE, sy AS SINGLE, os AS LONG, c AS _UNSIGNED LONG, f AS SINGLE, e AS LONG, a AS LONG
    IF LEN(l) = 0 _ORELSE s <= 0 _ORELSE solid <= 0 THEN EXIT SUB
    gw = LEN(l) * 8: g = Glyphs&(l, fh)
    dw = gw * s: dh = fh * s: x0 = x - dw / 2: y0 = y - dh / 2
    a = 255 * solid: os = _SOURCE
    _SOURCE g
    e = _MAX(1, INT(s * .4)) ' the black edge
    IF look <> "LED" _ANDALSO s >= 1.5 THEN
        FOR py = -e TO dh + e
            FOR px = -e TO dw + e
                IF GlyphNear%(px / s, py / s, e / s, gw, fh) THEN PSET (x0 + px, y0 + py), _RGBA32(0, 0, 0, a)
            NEXT
        NEXT
    END IF
    FOR py = 0 TO dh - 1
        sy = (py + .5) / s: f = sy / fh
        SELECT CASE look
            CASE "CHROME" ' light down to a dark horizon, then the second colour, light again
                IF f < .5 THEN c = Mix~&(&HFFFFFFFF, c1, f * 2) ELSE c = Mix~&(Mix~&(c2, &HFF000000, .45), Mix~&(c2, &HFFFFFFFF, .35), (f - .5) * 2.4)
            CASE "OUTLINE": c = c2
            CASE ELSE: c = c1
        END SELECT
        c = _RGBA32(_RED32(c), _GREEN32(c), _BLUE32(c), a)
        FOR px = 0 TO dw - 1
            sx = (px + .5) / s
            IF GlyphOn%(sx, sy, gw, fh) THEN
                IF look = "LED" THEN ' a lamp in each dot
                    IF s < 3 _ORELSE (Frac!(sx) > .18 AND Frac!(sy) > .18) THEN PSET (x0 + px, y0 + py), c
                ELSEIF look = "OUTLINE" THEN ' only the rim
                    IF GlyphOn%(sx - .5, sy, gw, fh) = 0 _ORELSE GlyphOn%(sx + .5, sy, gw, fh) = 0 _ORELSE GlyphOn%(sx, sy - .5, gw, fh) = 0 _ORELSE GlyphOn%(sx, sy + .5, gw, fh) = 0 THEN PSET (x0 + px, y0 + py), _RGBA32(_RED32(c1), _GREEN32(c1), _BLUE32(c1), a)
                ELSE
                    PSET (x0 + px, y0 + py), c
                END IF
            END IF
        NEXT
    NEXT
    _SOURCE os
    _FREEIMAGE g
END SUB

' The words in white on black, one pixel a dot (the caller frees it)
FUNCTION Glyphs& (l AS STRING, fh AS LONG)
    DIM g AS LONG, od AS LONG
    od = _DEST: g = _NEWIMAGE(LEN(l) * 8, fh, 32)
    _DEST g: _FONT fh
    COLOR &HFFFFFFFF, &HFF000000
    _PRINTSTRING (0, 0), l
    _DEST od
    Glyphs& = g
END FUNCTION

FUNCTION GlyphOn% (x AS SINGLE, y AS SINGLE, gw AS LONG, fh AS LONG)
    IF x < 0 _ORELSE y < 0 _ORELSE x >= gw _ORELSE y >= fh THEN EXIT FUNCTION
    GlyphOn% = _RED32(POINT(INT(x), INT(y))) > 128
END FUNCTION

FUNCTION GlyphNear% (x AS SINGLE, y AS SINGLE, e AS SINGLE, gw AS LONG, fh AS LONG)
    GlyphNear% = GlyphOn%(x - e, y, gw, fh) OR GlyphOn%(x + e, y, gw, fh) OR GlyphOn%(x, y - e, gw, fh) OR GlyphOn%(x, y + e, gw, fh) OR GlyphOn%(x - e, y - e, gw, fh) OR GlyphOn%(x + e, y + e, gw, fh) OR GlyphOn%(x + e, y - e, gw, fh) OR GlyphOn%(x - e, y + e, gw, fh)
END FUNCTION

' COLOURS
FUNCTION Mix~& (a AS _UNSIGNED LONG, b AS _UNSIGNED LONG, f AS SINGLE)
    DIM k AS SINGLE
    k = Clamp!(f, 0, 1)
    Mix~& = _RGB32(_RED32(a) + (_RED32(b) - _RED32(a)) * k, _GREEN32(a) + (_GREEN32(b) - _GREEN32(a)) * k, _BLUE32(a) + (_BLUE32(b) - _BLUE32(a)) * k)
END FUNCTION

FUNCTION Hue~& (hh AS SINGLE, s AS SINGLE, b AS SINGLE) ' once round the rainbow, hh 0 to 1
    Hue~& = _HSB32(hh * 360, s * 100, b * 100)
END FUNCTION

FUNCTION HexColor~& (h1 AS STRING, dflt AS _UNSIGNED LONG) ' #RRGGBB
    DIM t1 AS STRING
    t1 = _TRIM$(h1): IF LEFT$(t1, 1) = "#" THEN t1 = MID$(t1, 2)
    HexColor~& = dflt
    IF LEN(t1) = 6 THEN HexColor~& = _RGB32(VAL("&H" + LEFT$(t1, 2)), VAL("&H" + MID$(t1, 3, 2)), VAL("&H" + RIGHT$(t1, 2)))
END FUNCTION

' The colours a script and the heroes know by name, all of them in the VGA palette
FUNCTION Ink~& (n AS STRING, k AS LONG)
    SELECT CASE UCASE$(_TRIM$(n))
        CASE "RED": Ink~& = &HFFFF0000
        CASE "ORANGE": Ink~& = &HFFFF7D00
        CASE "GOLD": Ink~& = &HFFFFBE00
        CASE "YELLOW": Ink~& = &HFFFFFF55
        CASE "LIME": Ink~& = &HFFBEFF00
        CASE "GREEN": Ink~& = &HFF00FF00
        CASE "CYAN": Ink~& = &HFF55FFFF
        CASE "SKY": Ink~& = &HFF00BEFF
        CASE "BLUE": Ink~& = &HFF4141FF
        CASE "PURPLE": Ink~& = &HFF9D55FF
        CASE "MAGENTA": Ink~& = &HFFFF00FF
        CASE "PINK": Ink~& = &HFFFF7DBE
        CASE "WHITE": Ink~& = &HFFFFFFFF
        CASE "SILVER": Ink~& = &HFFB6B6B6
        CASE "RANDOM", "": Ink~& = SchemeInk~&(Rn!(V.seed + k, 61))
        CASE ELSE: Ink~& = HexColor~&(n, 0) ' 0 = no such colour
    END SELECT
END FUNCTION

FUNCTION InkOk% (n AS STRING)
    InkOk% = Ink~&(n, 0) <> 0 AND LEN(n) > 0
END FUNCTION

FUNCTION SchemeInk~& (r AS SINGLE) ' one of the SCHEME's colours, r 0 to 1
    DIM s AS STRING, i AS LONG
    SELECT CASE V.scheme
        CASE "GOLD": s = "GOLD,YELLOW,ORANGE,WHITE,GOLD"
        CASE "PATRIOT": s = "RED,WHITE,BLUE"
        CASE "ICE": s = "CYAN,SKY,WHITE,BLUE,SILVER"
        CASE "NEON": s = "MAGENTA,CYAN,LIME,PINK,YELLOW"
        CASE "FIRE": s = "RED,ORANGE,GOLD,YELLOW"
        CASE "LOGO" ' the logo's own
            FOR i = 1 TO LSN
                IF Lamp~&(LS(i).ink) THEN s = s + ",#" + RIGHT$(HEX$(Lamp~&(LS(i).ink)), 6)
            NEXT
            s = MID$(s, 2): IF LEN(s) = 0 THEN s = "WHITE"
        CASE "OWN": s = V.own
        CASE ELSE: s = "RED,GOLD,GREEN,CYAN,BLUE,MAGENTA,WHITE,ORANGE,PINK,PURPLE"
    END SELECT
    SchemeInk~& = Ink~&(Piece$(s, ",", 1 + INT(r * Pieces&(s, ","))), 0)
END FUNCTION

' NUMBERS. Rn! is a random number, 0 to just under 1, that is always the same for the same
' a and b. RND gives the next one of a row, so everything after it would change when one
' more thing asked; with Rn!, spark 7 of shell 12 is the same spark in every frame.
FUNCTION Rn! (a AS LONG, b AS LONG)
    DIM h1 AS _UNSIGNED _INTEGER64
    h1 = (a + 1048576) * 374761393~&& + (b + 1048576) * 668265263~&&
    h1 = h1 AND 4294967295~&&
    h1 = ((h1 XOR _SHR(h1, 13)) * 1274126177~&&) AND 4294967295~&&
    h1 = ((h1 XOR _SHR(h1, 16)) * 2246822519~&&) AND 4294967295~&&
    h1 = h1 XOR _SHR(h1, 15)
    Rn! = (h1 AND 16777215) / 16777216
END FUNCTION

FUNCTION Clamp! (x AS DOUBLE, lo AS DOUBLE, hi AS DOUBLE)
    IF x < lo THEN Clamp! = lo ELSE IF x > hi THEN Clamp! = hi ELSE Clamp! = x
END FUNCTION

FUNCTION Frac! (x AS DOUBLE) ' the part after the point, 0 to 1 below zero too
    Frac! = x - INT(x)
END FUNCTION

' WORDS. How many pieces "A|B|C" has (3), and piece n of it
FUNCTION Pieces& (l AS STRING, by1 AS STRING)
    DIM i AS LONG, n AS LONG
    n = 1
    FOR i = 1 TO LEN(l): IF MID$(l, i, 1) = by1 THEN n = n + 1
    NEXT
    Pieces& = n
END FUNCTION

FUNCTION Piece$ (l AS STRING, by1 AS STRING, n AS LONG)
    DIM i AS LONG, p AS LONG, q AS LONG
    p = 1
    FOR i = 2 TO n
        q = INSTR(p, l, by1): IF q = 0 THEN EXIT FUNCTION
        p = q + 1
    NEXT
    q = INSTR(p, l, by1): IF q = 0 THEN q = LEN(l) + 1
    Piece$ = MID$(l, p, q - p)
END FUNCTION

FUNCTION Unesc$ (l AS STRING) ' \n on the command line = a new line
    DIM i AS LONG, r AS STRING
    FOR i = 1 TO LEN(l)
        IF MID$(l, i, 2) = "\n" THEN r = r + CHR$(10): i = i + 1 ELSE r = r + MID$(l, i, 1)
    NEXT
    Unesc$ = r
END FUNCTION

' A path as it is, or in the folder this source is in when it has no folder of its own
FUNCTION BesideSource$ (f AS STRING)
    DIM p AS STRING
    BesideSource$ = f
    IF LEFT$(f, 1) = "/" _ORELSE LEFT$(f, 1) = "\" _ORELSE MID$(f, 2, 1) = ":" THEN EXIT FUNCTION
    p = DRAW_IN$("S_PN", _STARTDIR$)
    IF LEN(p) _ANDALSO RIGHT$(p, 1) <> "/" _ANDALSO RIGHT$(p, 1) <> "\" THEN p = p + "/"
    BesideSource$ = p + f
END FUNCTION

'$INCLUDE:'DRAW-LAYER.BM' ' (a copy of ASSETS/CODE/DRAW-LAYER.BM: DRAW_IN$ / DRAW_NUM# / DRAW_TEXT$)
$IF STANDALONE = 2 THEN
    '$INCLUDE:'DRAW-LAYER-FORM.BM'
    '$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX.BM'
    '$INCLUDE:'../../includes/QB64_GJ_LIB/UX/UX-HOST-DEFAULT.BM'
$END IF
