''
' DRAW - TOOLS/MODEM.BI
' =============================================================================
' The modem preview (MODEM_): the art over the whole window, coming in as over
' a modem. Num . / VIEW > MODEM PREVIEW; Num . on a document with frames plays
' the frames (TOOLS/ANIM-FS), M there comes here and back.
'
' What is sent is what EXPORT writes (MODEM_load%): a teletext layer's packets
' (.t42), the visible TEXTMODE layers stacked (.ans / .seq / UTF-8 / .asc), a
' RIP layer's recording, an IGS layer's file (bytes, at, MODEM_IG are 1/1000 s then), a picture opened from a .six file as EXPORT SIXEL makes
' it. An ANSI file that was opened and not edited is sent as it is (MODEM_FILE). Any other document has none (MODEM_can%: the menu row is grey). native/modem.h cuts the bytes into
' steps and says how far the picture is; MODEM_paint makes the picture of it.
' Text art with more than 25 rows scrolls as a terminal does; WHOLE shows it all.
'
'   SPACE / Num Enter play, pause    LEFT / RIGHT a step    HOME / END
'   UP / DOWN speed   Z compression   L loop   W whole   C code
'   S sound (IGS)   E stop here and edit   X export   M frames   wheel, middle drag zoom, pan
'   ESC / Num . close
'
' Speed: bits a second / 10 characters, x 1 - 4 with compression (Kaleidotron's
' rule: speed / 3600). cfg: MODEM_BAUD, MODEM_COMPRESSION, MODEM_LOOP, MODEM_CODE.
' QA dump (DOCK_DUMP_PATH, while open): MODEM playing byte bytes step steps speed
' compression loop codeOn codeShown whole zoom% x y w h kind; MODEMB name x y w h on
' for the seek bar, each button and list row (logical px); MODEMS the status line.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/modem"
    FUNCTION apl_load& (t AS STRING, BYVAL l AS LONG, BYVAL wrapAt AS LONG, BYVAL ice AS LONG, pal AS STRING)
    FUNCTION apl_moves& (t AS STRING, BYVAL l AS LONG, BYVAL wrapAt AS LONG)
    SUB apl_font (bits AS STRING, BYVAL gw AS LONG, BYVAL gh AS LONG, BYVAL cw AS LONG)
    FUNCTION apl_n& (BYVAL byte AS LONG, BYVAL what AS LONG)
    SUB apl_draw (BYVAL byte AS LONG, BYVAL dst AS _OFFSET, BYVAL w AS LONG, BYVAL top AS LONG, BYVAL rows AS LONG)
    FUNCTION mdm_load& (t AS STRING, BYVAL l AS LONG, BYVAL kind AS LONG, BYVAL cols AS LONG, BYVAL rows AS LONG)
    SUB mdm_free ()
    FUNCTION mdm_end& (BYVAL i AS LONG)
    FUNCTION mdm_through& (BYVAL n AS LONG)
    FUNCTION mdm_cells& (BYVAL n AS LONG)
    FUNCTION mdm_len& (BYVAL i AS LONG, BYVAL which AS LONG)
    SUB mdm_text (BYVAL i AS LONG, BYVAL which AS LONG, d AS STRING)
    FUNCTION mdm_draw& (BYVAL n AS LONG, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB mdm_image (BYVAL dst AS _OFFSET)
    SUB mdm_sixel (BYVAL byte AS LONG, BYVAL dst AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION mdm_part& (BYVAL a AS _OFFSET, BYVAL b AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    FUNCTION mdm_part_n& (BYVAL what AS LONG)
    SUB mdm_part_px (d AS STRING)
    SUB mdm_part_pal (d AS STRING)
END DECLARE

CONST MODEM_ACT_SHOW = 4010 ' VIEW > MODEM PREVIEW
CONST MODEM_K_ANSI = 1, MODEM_K_UTF8 = 2, MODEM_K_PETSCII = 3, MODEM_K_TELETEXT = 4, MODEM_K_RIP = 5, MODEM_K_ASCII = 6, MODEM_K_SIXEL = 7 ' (native/modem.h)
CONST MODEM_K_IGS = 8 ' (native/igs_script.h)
CONST MODEM_K_VT52 = 9, MODEM_K_ATASCII = 10 ' (native/modem.h, atari_text.h)
CONST MODEM_IGS_T = 1000 ' ... its "bytes" are time: so many a second
CONST MODEM_SPEEDS = "0 300 1200 2400 4800 9600 14400 28800 33600 56000 115200" ' 0: all at once
CONST MODEM_SPEED_N = 11
CONST MODEM_ONLY = "THE MODEM PREVIEW IS FOR TEXTMODE, RIP, IGS, SIXEL AND TELETEXT"
CONST MODEM_ROWS = 25 ' a terminal's
CONST MODEM_FPS = 15  ' an export's
CONST MODEM_STRIP_H = 46 ' the code strip, logical px

TYPE MODEM_OBJ
    isOpen  AS INTEGER
    asFile  AS INTEGER ' an ANSI file as it was opened: its own bytes play (native/ansi_play.h)
    other   AS INTEGER ' M: the other preview is next
    kind    AS INTEGER
    src     AS LONG    ' text art: the finished picture
    pic     AS LONG    ' the picture so far
    cols    AS INTEGER
    rows    AS INTEGER
    cw      AS INTEGER ' a cell
    ch      AS INTEGER
    bg      AS _UNSIGNED LONG ' the empty screen
    slot    AS INTEGER ' STOP HERE AND EDIT: this layer (0 = the picture has no commands of its own)
    first   AS LONG    ' ... RIP: the steps before the recording's own first command
    bytes   AS LONG
    steps   AS LONG
    at      AS DOUBLE  ' bytes in
    playing AS INTEGER
    whole   AS INTEGER
    igRes   AS INTEGER ' IGS: its resolution
    igLine  AS DOUBLE  ' ... the speed MODEM_IG is for
    igT     AS LONG    ' ... what is painted, -1 = from the start
    igSnd   AS INTEGER ' ... its sound was started
    igAt    AS DOUBLE  ' ... and where the picture was then
    nBtn    AS INTEGER
    pop     AS INTEGER ' the open list: MODEM_B_* (0 = none)
END TYPE
DIM SHARED MODEM AS MODEM_OBJ
REDIM SHARED MODEM_IG(1 TO 1) AS LONG ' IGS: when each step is done, 1/1000 s
' The ANSI file opened last (SAUCE off), and the page it made: while a layer still is that page,
' what plays is the file - an ansimation's cursor codes and clears are not in the page.
DIM SHARED MODEM_FILE AS STRING, MODEM_FILE_CELLS AS STRING
DIM SHARED MODEM_FILE_WRAP AS INTEGER, MODEM_FILE_ICE AS INTEGER
DIM SHARED MODEM_NOTE AS STRING ' the status line says this for a while (an export)
DIM SHARED MODEM_ERR AS STRING, MODEM_DUMP_LAST AS STRING

CONST MODEM_B_HOME = 1, MODEM_B_BACK = 2, MODEM_B_PLAY = 3, MODEM_B_NEXT = 4, MODEM_B_END = 5, MODEM_B_SPEED = 6, MODEM_B_COMP = 7
CONST MODEM_B_LOOP = 8, MODEM_B_WHOLE = 9, MODEM_B_CODE = 10, MODEM_B_SOUND = 11, MODEM_B_EDIT = 12, MODEM_B_EXPORT = 13, MODEM_B_FRAMES = 14, MODEM_B_CLOSE = 15
CONST MODEM_B_N = 15
CONST MODEM_BTN_NAMES = "HOME BACK PLAY NEXT END SPEED COMPRESSION LOOP WHOLE CODE SOUND EDIT EXPORT FRAMES CLOSE"
TYPE MODEM_BTN
    x AS INTEGER ' logical px in the bar; w 0 = not there
    y AS INTEGER
    w AS INTEGER
END TYPE
DIM SHARED MODEM_BT(1 TO MODEM_B_N) AS MODEM_BTN
