' =============================================================================
' QA/unit/ansimate-unit.bas - headless unit test for TOOLS/ANSIMATE.BM, the
' ANSIMATION encoder (PLANS/ANSIMATION.md part 2): limits, the cheapest cursor
' move, minimal SGR, the screen's last cell, the wrap rule, baud padding and
' overruns - and the ROUND TRIP: each frame's stream prefix played through
' DRAW's own ANSI interpreter (INPUT/ANS-PARSE.BM, ESC[2J honoured) must show
' that frame. Build + run:
'   ~/git/qb64pe/qb64pe -w -x -o ansimate-unit.run ansimate-unit.bas && ./ansimate-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
CONST TRUE = -1, FALSE = 0
CONST TEXT_LAYER_POOL_SIZE = 4
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER, ASCII_ONLY AS INTEGER, UERRS AS LONG, UERR_AT AS STRING
CONST ANSM_BAS_OUT = "ansimate-unit-player.bas" ' (compile it: the player the .bas export writes)
'$INCLUDE:'../../TOOLS/TEXTMODE.BI'
'$INCLUDE:'../../INPUT/ANS-PARSE.BI'
'$INCLUDE:'../../TOOLS/ANSIMATE.BI'

DIM s AS STRING, e AS STRING, part AS STRING, i AS INTEGER, n AS LONG
e = CHR$(27) + "["

' --- limits ---
check "too wide", STR$(ANSM_begin%(81, 25, 1)), STR$(FALSE)
check "too tall", STR$(ANSM_begin%(80, 51, 1)), STR$(FALSE)
check "80x26", STR$(ANSM_begin%(80, 26, 2)), STR$(TRUE)
check "26 rows: a 50-line screen", STR$(ANSM.scrRows), STR$(50)
check "80x25", STR$(ANSM_begin%(80, 25, 2)), STR$(TRUE)
check "25 rows: a 25-line screen", STR$(ANSM.scrRows), STR$(25)

' --- one cell: an absolute move, the colours, the glyph ---
check "40x10 x3", STR$(ANSM_begin%(40, 10, 3)), STR$(TRUE)
blank_all
setc 2, 20, 5, 65, 14, 1: setc 2, 21, 5, 67, 14, 1: setc 2, 22, 5, 65, 14, 1
setc 3, 20, 5, 88, 14, 1: setc 3, 21, 5, 67, 14, 1: setc 3, 22, 5, 89, 14, 1
s = ANSM_encode$
check "frame 1 (blank): the clear only", vis$(LEFT$(s, ANSM_END(1))), vis$(e + "0m" + e + "2J")
part = MID$(s, ANSM_END(1) + 1, ANSM_DRAWN(2) - ANSM_END(1))
check "frame 2: absolute move, bright yellow on blue, ACA", vis$(part), vis$(e + "6;21H" + e + "1;33;44mACA")
part = MID$(s, ANSM_END(2) + 1, ANSM_DRAWN(3) - ANSM_END(2))
check "frame 3: 3 left, X, the unchanged C re-printed (1 byte < ESC[C), Y", vis$(part), vis$(e + "3DXCY")
check "no padding at baud 0", STR$(ANSM_END(3) - ANSM_DRAWN(3)), STR$(0)
check "the end: reset + parked below the art", vis$(MID$(s, ANSM_END(3) + 1)), vis$(e + "0m" + e + "11H")
check "secs = holds / fps", STR$(INT(ANSM.secs * 10 + 0.5)), STR$(3)
roundtrip "one cell", s

' --- a gap of blanks on another colour: ESC[nC beats re-printing ---
check "40x10 x2", STR$(ANSM_begin%(40, 10, 2)), STR$(TRUE)
blank_all
setc 1, 2, 1, 72, 15, 4: setc 1, 9, 1, 73, 15, 4
s = ANSM_encode$
check "a gap of 6 blanks on black: ESC[6C", STR$(INSTR(s, "H" + e + "6CI") > 0), STR$(TRUE)
ANSM_F(2) = ANSM_F(1): setc 2, 0, 2, 74, 15, 4
s = ANSM_encode$
part = MID$(s, ANSM_END(1) + 1, ANSM_DRAWN(2) - ANSM_END(1))
check "next row, column 0: CR LF (2 bytes)", vis$(part), vis$(CHR$(13) + CHR$(10) + "J")

' --- colours: bright off needs a reset; blanks keep the cheaper FG ---
check "40x10 x1", STR$(ANSM_begin%(40, 10, 1)), STR$(TRUE)
blank_all
setc 1, 0, 0, 65, 12, 0: setc 1, 1, 0, 66, 4, 0: setc 1, 2, 0, 66, 4, 9
s = ANSM_encode$
check "bright red, red (reset), bright blue BG (blink)", STR$(INSTR(s, e + "H" + e + "1;31mA" + e + "0;31mB" + e + "5;44mB") > 0), STR$(TRUE)
check "a bright BG sets ice", STR$(ANSM.ice), STR$(TRUE)
roundtrip "colours", s

' --- 80 x 25: the screen's last cell, the wrap rule ---
check "80x25 x2", STR$(ANSM_begin%(80, 25, 2)), STR$(TRUE)
blank_all
setc 1, 79, 3, 80, 2, 0: setc 1, 0, 4, 81, 2, 0
setc 2, 79, 3, 80, 2, 0: setc 2, 0, 4, 81, 2, 0: setc 2, 79, 24, 90, 2, 0
s = ANSM_encode$
check "after the last column: an absolute move (no trust in the wrap)", STR$(INSTR(s, "P" + e + "5HQ") > 0), STR$(TRUE)
check "the last cell (80, 25) is never written", STR$(INSTR(s, "Z")), STR$(0)
check "... and reported", STR$(ANSM.lastCellSkipped), STR$(TRUE)
roundtrip "80x25 edges", s

' --- padding: bytes are time ---
check "40x10 x3 padded", STR$(ANSM_begin%(40, 10, 3)), STR$(TRUE)
blank_all
setc 1, 1, 1, 65, 7, 0: setc 2, 2, 2, 66, 7, 0: setc 3, 3, 3, 67, 7, 0
ANSM_HOLD(2) = 2: ANSM.baud = 9600: ANSM.fps = 10
s = ANSM_encode$
check "frame 1 = 96 bytes (0.1 s at 960 B/s), within one pad", STR$(ANSM_END(1) > 90 _ANDALSO ANSM_END(1) <= 96), STR$(TRUE)
check "frames 1-2 = 288 bytes, within one pad", STR$(ANSM_END(2) > 282 _ANDALSO ANSM_END(2) <= 288), STR$(TRUE)
check "frames 1-3 = 384 bytes, within one pad", STR$(ANSM_END(3) > 378 _ANDALSO ANSM_END(3) <= 384), STR$(TRUE)
check "the padding is ESC[s ESC[u pairs", STR$(INSTR(MID$(s, ANSM_DRAWN(2) + 1, 6), e + "s" + e + "u")), STR$(1)
check "no overruns", STR$(ANSM.overruns), STR$(0)
check "play time 0.4 s", STR$(INT(ANSM.secs * 10 + 0.5)), STR$(4)
roundtrip "padded", s
ANSM.baud = 2400
FOR i = 0 TO 39: setc 2, i, 5, 35, 14, 1: NEXT i
s = ANSM_encode$
check "2400 baud: frame 2 (40 cells) overruns its 0.2 s", STR$(ANSM.overruns), STR$(1)
check "... the report names it", STR$(INSTR(ANSM_REPORT, "frame 2:") = 1), STR$(TRUE)

' --- the round trip: random frames, every frame as the interpreter sees it ---
RANDOMIZE USING 7
check "80x25 x10", STR$(ANSM_begin%(80, 25, 10)), STR$(TRUE)
random_frames 40
ANSM.hideCursor = TRUE: ANSM.baud = 14400
s = ANSM_encode$
roundtrip "80x25 random, hidden cursor, 14400", s
check "hide / show the cursor", STR$(LEFT$(s, 6) = e + "?25l" _ANDALSO INSTR(s, e + "?25h") > 0), STR$(TRUE)
check "80x50 x6", STR$(ANSM_begin%(80, 50, 6)), STR$(TRUE)
random_frames 120
s = ANSM_encode$
roundtrip "80x50 random", s
check "33x7 x8", STR$(ANSM_begin%(33, 7, 8)), STR$(TRUE)
random_frames 25
ANSM.clearWhenSmaller = FALSE
s = ANSM_encode$
n = LEN(s)
roundtrip "33x7 random, no clears", s
ANSM.clearWhenSmaller = TRUE
s = ANSM_encode$
check "a cut to a new picture: clearing is not longer", STR$(LEN(s) <= n), STR$(TRUE)
roundtrip "33x7 random, clears", s

' --- terminal colours + UTF-8 (.cast) ---
check "40x10 x1 modern", STR$(ANSM_begin%(40, 10, 1)), STR$(TRUE)
blank_all
setc 1, 0, 0, 219, 14, 1: setc 1, 1, 0, 65, 4, 1
ANSM.modern = TRUE: ANSM.utf8 = TRUE
s = ANSM_encode$
check "modern SGR: 93;44 (bright FG 9x, no bold), then 31 alone", vis$(MID$(s, 9, 20)), vis$(e + "H" + e + "93;44m" + CHR$(&HE2) + CHR$(&H96) + CHR$(&H88) + e + "31mA")
check "CP437 1 = U+263A, 127 = U+2302, 255 = U+00A0", HEX$(ANSM_cp437_u&(1)) + " " + HEX$(ANSM_cp437_u&(127)) + " " + HEX$(ANSM_cp437_u&(255)), "263A 2302 A0"
check "json escapes", ANSM_json$(e + CHR$(34) + "\" + CHR$(13) + CHR$(10) + "x"), "\u001b[\" + CHR$(34) + "\\\r\nx"
check "time 6 decimals", ANSM_time$(0.1#) + " " + ANSM_time$(2.5#) + " " + ANSM_time$(0), "0.100000 2.500000 0.000000"

RANDOMIZE USING 11
check "80x25 x6 modern", STR$(ANSM_begin%(80, 25, 6)), STR$(TRUE)
ASCII_ONLY = TRUE: random_frames 30: ASCII_ONLY = FALSE
ANSM.modern = TRUE: ANSM.utf8 = TRUE
s = ANSM_encode$
roundtrip "80x25 modern + UTF-8 (block / ASCII glyphs)", s

' --- .cast ---
check "40x10 x3 cast", STR$(ANSM_begin%(40, 10, 3)), STR$(TRUE)
blank_all
setc 1, 1, 1, 65, 7, 0: setc 2, 2, 2, 66, 7, 0: setc 3, 3, 3, 219, 7, 0
ANSM_HOLD(2) = 3: ANSM.fps = 10
s = ANSM_cast$("T " + CHR$(34) + "Q" + CHR$(34), 0)
check "cast: header", LEFT$(s, INSTR(s, CHR$(10)) - 1), "{" + qq$("version") + ": 2, " + qq$("width") + ": 80, " + qq$("height") + ": 25, " + qq$("title") + ": " + qq$("T \" + CHR$(34) + "Q\" + CHR$(34)) + ", " + qq$("env") + ": {" + qq$("TERM") + ": " + qq$("xterm-256color") + "}}"
check "cast: n + 2 lines", STR$(count_lines&(s)), STR$(5)
check "cast: frame 1 at 0, the clear first", STR$(INSTR(s, "[0.000000, " + qq$("o") + ", " + CHR$(34) + "\u001b[0m\u001b[2J") > 0), STR$(TRUE)
check "cast: frame 3 at 0.4 s (holds 1 + 3), its block in UTF-8", STR$(INSTR(s, "[0.400000, ") > 0 _ANDALSO INSTR(s, CHR$(&HE2) + CHR$(&H96) + CHR$(&H88)) > 0), STR$(TRUE)
check "cast: the end at 0.5 s", STR$(INSTR(s, "[0.500000, ") > 0), STR$(TRUE)
check "cast: secs", STR$(INT(ANSM.secs * 10 + 0.5)), STR$(5)
check "cast: options put back", STR$(ANSM.modern) + STR$(ANSM.utf8) + STR$(ANSM.baud), STR$(FALSE) + STR$(FALSE) + STR$(0)

' --- .bas ---
check "40x10 x2 bas", STR$(ANSM_begin%(40, 10, 2)), STR$(TRUE)
blank_all
setc 1, 3, 1, 72, 14, 1: setc 1, 4, 1, 73, 14, 1: setc 1, 5, 1, 219, 14, 1: setc 1, 6, 1, 33, 12, 1
ANSM_F(2) = ANSM_F(1): setc 2, 4, 1, 32, 7, 0
s = ANSM_bas$("TEST", 0)
check "bas: frame 1 runs - HI + a block (hex: not plain text) in yellow on blue, ! in red", STR$(INSTR(s, "' frame 1" + CHR$(13) + CHR$(10) + "DATA 1, 2" + CHR$(13) + CHR$(10) + "DATA 2, 4, 14, 1, 1, " + qq$("4849DB") + CHR$(13) + CHR$(10) + "DATA 2, 7, 12, 1, 0, " + qq$("!")) > 0), STR$(TRUE)
check "bas: frame 2 = the one cell blanked", STR$(INSTR(s, "' frame 2" + CHR$(13) + CHR$(10) + "DATA 1, 1" + CHR$(13) + CHR$(10) + "DATA 2, 5, 7, 0, 0, " + qq$(" ")) > 0), STR$(TRUE)
check "bas: FPS + LOOPS + 25 rows", STR$(INSTR(s, "CONST FPS = 10, LOOPS = 0") > 0 _ANDALSO INSTR(s, "WIDTH 80, 25") > 0), STR$(TRUE)
check "bas: no DATA line has a ' outside its quotes (READ would take it as data)", data_quote_ok$(s), "OK"
OPEN ANSM_BAS_OUT FOR OUTPUT AS #1: PRINT #1, s;: CLOSE #1

' --- IMPORT ANSIMATION: the decoder ---
' a pause longer than the longest hold: more frames than cuts (ANSM_DS / ANSM_DH grow - were ERR 9)
DIM lp AS STRING, lpn AS LONG
lp = "A"
FOR lpn = 1 TO 1000: lp = lp + CHR$(27) + "[s" + CHR$(27) + "[u": NEXT lpn
lp = lp + "B" + CHR$(27) + "[s" + CHR$(27) + "[u"
lpn = ANSM_decode&(lp, TRUE, 2400, 10, 1000, 80, 25, FALSE)
check "decode: a 250-tick pause (99 + 99 + 52 ticks of A), then B", STR$(lpn) + STR$(ANSM_DH(1)) + STR$(ANSM_DH(2)) + STR$(ANSM_DH(3)) + STR$(ANSM_DS(1) = ANSM_DS(3)) + STR$(ANSM_DS(3) <> ANSM_DS(4)), STR$(4) + STR$(99) + STR$(99) + STR$(52) + STR$(TRUE) + STR$(TRUE)
check "20x5 x6 decode", STR$(ANSM_begin%(20, 5, 6)), STR$(TRUE)
random_frames 12
ANSM.fps = 10: ANSM.baud = 57600
s = ANSM_encode$
check "20x5 at 57600: no overruns", STR$(ANSM.overruns), STR$(0)
decode_check "pauses, 57600 baud", s, TRUE, 57600, 10
check "80x25 x10 decode", STR$(ANSM_begin%(80, 25, 10)), STR$(TRUE)
random_frames 6
FOR i = 1 TO 10: ANSM_HOLD(i) = 3 + INT(RND * 4): NEXT i
ANSM.fps = 5: ANSM.baud = 115200: ANSM.hideCursor = TRUE
s = ANSM_encode$
ANSM.hideCursor = FALSE
check "80x25 at 115200 / 5 fps: no overruns", STR$(ANSM.overruns), STR$(0)
decode_check "pauses, 80x25, hidden cursor", s, TRUE, 115200, 5
n = ANSM_decode&(s, TRUE, 115200, 5, 4, 80, 50, TRUE)
check "decode: at most 4 frames", STR$(n) + STR$(ANSM_DCUT), STR$(4) + STR$(TRUE)
' ticks: a frame every 4 bytes (40 baud, 1 fps)
n = ANSM_decode&("abcdefghij", FALSE, 40, 1, 0, 80, 25, FALSE)
check "ticks: 3 frames", STR$(n) + STR$(ANSM_DH(1)) + STR$(ANSM_DH(3)), STR$(3) + STR$(1) + STR$(1)
check "ticks: frame 1 = abcd", CHR$(ASC(ANS_SNAP(ANSM_DS(1)), 3 * ANS_SNAP_CELL + 1)) + STR$(ASC(ANS_SNAP(ANSM_DS(1)), 4 * ANS_SNAP_CELL + 1)), "d 0"
check "ticks: frame 3 = abcdefghij", CHR$(ASC(ANS_SNAP(ANSM_DS(3)), 9 * ANS_SNAP_CELL + 1)), "j"
part = "ab" + e + "s" + e + "u" + e + "s" + e + "u" + "c"
n = ANSM_decode&(part, FALSE, 40, 1, 0, 80, 25, FALSE)
check "ticks: the same screen held (ab x3, abc)", STR$(n) + STR$(ANSM_DH(1)) + STR$(ANSM_DH(2)), STR$(2) + STR$(3) + STR$(1)
n = ANSM_decode&(part, TRUE, 40, 1, 0, 80, 25, FALSE)
check "pauses: ab until the run ends, then abc", STR$(n) + STR$(ANSM_DH(1)) + STR$(ANSM_DH(2)), STR$(2) + STR$(4) + STR$(1)
n = ANSM_decode&("ab" + e + "2Jcd", TRUE, 0, 0, 0, 80, 25, FALSE)
check "pauses: a clear after a drawing cuts", STR$(n) + " " + CHR$(ASC(ANS_SNAP(ANSM_DS(2)), 1)) + STR$(ASC(ANS_SNAP(ANSM_DS(2)), 2 * ANS_SNAP_CELL + 1)), STR$(2) + " c 0"
check "rows used", STR$(ANS_SNAP_ROWS), STR$(1)
n = ANSM_decode&(e + "0m" + e + "2J" + e + "s" + e + "u", TRUE, 0, 0, 0, 80, 25, FALSE)
check "nothing drawn: no frames", STR$(n), STR$(0)

' --- RECORD TAKE: cell diffs as events, replayed ---
DIM ta AS STRING, tb AS STRING, tc AS STRING, tev AS STRING, tn AS LONG, tp AS LONG, tok AS INTEGER
ta = TM_fill_cells$(TM_blank_cell$, 8) ' 4 x 2
tb = ta
MID$(tb, 1 * TM_CELL_BYTES + 1, TM_CELL_BYTES) = TM_make_cell$(65, 14, 1, 0)
MID$(tb, 6 * TM_CELL_BYTES + 1, TM_CELL_BYTES) = TM_make_cell$(66, 4, 0, 0)
part = ANSM_cells_diff$(ta, tb, 4 * TM_CELL_BYTES, tn)
check "take diff: 2 cells", STR$(tn) + STR$(LEN(part)), STR$(2) + STR$(2 * ANSM_TAKE_CH)
part = ANSM_cells_diff$(tb, tb, 4 * TM_CELL_BYTES, tn) ' (tn read after the call: QB64 may evaluate it first in one expression)
check "take diff: none", STR$(LEN(part)) + STR$(tn), STR$(0) + STR$(0)
part = ANSM_cells_diff$(ta, tb, 4 * TM_CELL_BYTES, tn)
tev = ANSM_take_event$(1234, 1, 0, 2, part) + ANSM_take_event$(2000, 2, 1, 0, "")
tc = ta
tp = ANSM_take_apply&(tc, tev, LEN(tev), 1)
check "take apply: the cells", STR$(tc = tb), STR$(TRUE)
check "take: the event's time, the next one", STR$(ANSM_take_ms&(tev, 1)) + STR$(ANSM_take_ms&(tev, tp)), STR$(1234) + STR$(2000)
tp = ANSM_take_apply&(tc, tev, LEN(tev), tp)
check "take: a cursor-only event changes nothing, then the end", STR$(tc = tb) + STR$(tp > LEN(tev)), STR$(TRUE) + STR$(TRUE)
check "take: a cut-off event", STR$(ANSM_take_apply&(tc, LEFT$(tev, 20), 20, 1)), STR$(0)
tok = FALSE
tc = ANSM_take_end$(ta, tev, LEN(tev), tok)
check "take end: replayed", STR$(tc = tb) + STR$(tok), STR$(TRUE) + STR$(TRUE)
tc = ANSM_take_end$(ta, LEFT$(tev, 20), 20, tok)
check "take end: broken events", STR$(tok), STR$(FALSE)

' --- the take in a .draw: TK01 ---
DIM tk AS STRING, kc AS INTEGER, kr AS INTEGER, kms AS LONG, kn AS LONG, kst AS STRING, kev AS STRING
tk = "TM02" + ANSM_take_pack$(4, 2, 5678, 2, ta, tev + "junk", LEN(tev)) + "after"
tp = ANSM_take_unpack&(tk, 5, kc, kr, kms, kn, kst, kev)
check "TK01: read back", STR$(kc) + STR$(kr) + STR$(kms) + STR$(kn) + STR$(kst = ta) + STR$(kev = tev), STR$(4) + STR$(2) + STR$(5678) + STR$(2) + STR$(TRUE) + STR$(TRUE)
check "TK01: the byte after it", MID$(tk, tp), "after"
check "TK01: none there", STR$(ANSM_take_unpack&(tk, 1, kc, kr, kms, kn, kst, kev)), STR$(0)
check "TK01: cut short", STR$(ANSM_take_unpack&(LEFT$(tk, LEN(tk) - 10), 5, kc, kr, kms, kn, kst, kev)), STR$(0)
check "TK01: a wrong count", STR$(ANSM_take_unpack&("TM02" + ANSM_take_pack$(4, 2, 1, 3, ta, tev, LEN(tev)), 5, kc, kr, kms, kn, kst, kev)), STR$(0)
check "TK01: a start of another size", STR$(ANSM_take_unpack&("TM02" + ANSM_take_pack$(4, 3, 1, 2, ta, tev, LEN(tev)), 5, kc, kr, kms, kn, kst, kev)), STR$(0)
kev = "x"
tp = ANSM_take_unpack&(ANSM_take_pack$(4, 2, 0, 0, ta, "", 0), 1, kc, kr, kms, kn, kst, kev) ' (kev read after: QB64's order)
check "TK01: an empty take", STR$(tp > 0) + STR$(LEN(kev)), STR$(TRUE) + STR$(0)

' --- seconds for the summaries ---
check "secs: 8.8 (not 8.800000000000001), 2, 0.5, 0.05 rounds", ANSM_secs_str$(88 / 10) + ANSM_secs_str$(2) + ANSM_secs_str$(0.5) + ANSM_secs_str$(0.05) + ANSM_secs_str$(123.44), " 8.8 2 0.5 0.1 123.4"

' --- EXPORT TAKE: a take as frames (ANSM_take_frames&) ---
' 4 x 2: A at 0 ms, B at 40 (the same tick), C at 2940, a cursor move at 2960, D at 5000
DIM tf AS STRING, tfn AS LONG, wide AS STRING
tf = ANSM_take_event$(0, 0, 0, 1, MKL$(0) + TM_make_cell$(65, 7, 0, 0)) + ANSM_take_event$(40, 1, 0, 1, MKL$(1) + TM_make_cell$(66, 7, 0, 0))
tf = tf + ANSM_take_event$(2940, 2, 0, 1, MKL$(2) + TM_make_cell$(67, 7, 0, 0)) + ANSM_take_event$(2960, 3, 0, 0, "")
tf = tf + ANSM_take_event$(5000, 3, 0, 1, MKL$(3) + TM_make_cell$(68, 7, 0, 0))
tfn = ANSM_take_frames&(ta, tf, LEN(tf), 4, 2, ANSM_TIME_REAL, 0, 0, 1, 0, 0, 10, 1000)
check "take frames REAL: start, AB, ABC, ABCD; holds", STR$(tfn) + take_row$ + holds$(tfn), STR$(4) + " |    |AB  |ABC |ABCD|" + " 1 28 21 10"
check "... events used, fps, size", STR$(ANSM_TUSED) + STR$(ANSM.fps) + STR$(ANSM.cols) + STR$(ANSM.rows) + STR$(ANSM_TCUT), STR$(5) + STR$(10) + STR$(4) + STR$(2) + STR$(FALSE)
tfn = ANSM_take_frames&(ta, tf, LEN(tf), 4, 2, ANSM_TIME_CAPPED, 1000, 0, 1, 0, 0, 10, 1000)
check "take frames CAPPED 1 s: the long gaps shortened", STR$(tfn) + holds$(tfn), STR$(4) + " 1 9 11 10"
tfn = ANSM_take_frames&(ta, tf, LEN(tf), 4, 2, ANSM_TIME_EVEN, 0, 200, 1, 0, 0, 10, 1000)
check "take frames EVEN 0.2 s: every change a frame", STR$(tfn) + take_row$ + holds$(tfn), STR$(5) + " |    |A   |AB  |ABC |ABCD|" + " 2 2 2 4 10"
tfn = ANSM_take_frames&(ta, tf, LEN(tf), 4, 2, ANSM_TIME_REAL, 0, 0, 2, 0, 0, 10, 1000)
check "take frames x2", STR$(tfn) + holds$(tfn), STR$(4) + " 1 14 10 10"
tfn = ANSM_take_frames&(ta, tf, LEN(tf), 4, 2, ANSM_TIME_REAL, 0, 0, 1, 1000, 0, 10, 1000)
check "take frames TRIM from 1 s: AB is the first screen", STR$(tfn) + take_row$ + holds$(tfn), STR$(3) + " |AB  |ABC |ABCD|" + " 19 21 10"
tfn = ANSM_take_frames&(ta, tf, LEN(tf), 4, 2, ANSM_TIME_REAL, 0, 0, 1, 0, 3000, 10, 1000)
check "take frames TRIM to 3 s", STR$(tfn) + take_row$ + STR$(ANSM_TUSED), STR$(3) + " |    |AB  |ABC |" + STR$(4)
tfn = ANSM_take_frames&(ta, tf, LEN(tf), 4, 2, ANSM_TIME_REAL, 0, 0, 1, 0, 0, 10, 2)
check "take frames: at most 2", STR$(tfn) + STR$(ANSM_TCUT) + STR$(ANSM_TUSED), STR$(2) + STR$(TRUE) + STR$(2)
wide = TM_fill_cells$(TM_blank_cell$, 82)
tf = ANSM_take_event$(100, 0, 0, 1, MKL$(0) + TM_make_cell$(65, 7, 0, 0)) + ANSM_take_event$(200, 0, 0, 1, MKL$(81) + TM_make_cell$(66, 7, 0, 0))
tfn = ANSM_take_frames&(wide, tf, LEN(tf), 82, 1, ANSM_TIME_REAL, 0, 0, 1, 0, 0, 10, 1000)
check "take frames: the top left 80 columns, a change off them no frame", STR$(tfn) + STR$(ANSM.cols) + STR$(LEN(ANSM_F(2))), STR$(2) + STR$(80) + STR$(80 * TM_CELL_BYTES)
check "take frames: a broken take", STR$(ANSM_take_frames&(LEFT$(ta, 8), tf, LEN(tf), 4, 2, 0, 0, 0, 1, 0, 0, 10, 1000)), STR$(0)

' --- TAKE TO FRAMES: key screens (ANSM_take_keys&) ---
' A 0, B 40, C 2940, (cursor) 2960, D 5000 on 4 x 2
tf = ANSM_take_event$(0, 0, 0, 1, MKL$(0) + TM_make_cell$(65, 7, 0, 0)) + ANSM_take_event$(40, 1, 0, 1, MKL$(1) + TM_make_cell$(66, 7, 0, 0))
tf = tf + ANSM_take_event$(2940, 2, 0, 1, MKL$(2) + TM_make_cell$(67, 7, 0, 0)) + ANSM_take_event$(2960, 3, 0, 0, "")
tf = tf + ANSM_take_event$(5000, 3, 0, 1, MKL$(3) + TM_make_cell$(68, 7, 0, 0))
tfn = ANSM_take_keys&(ta, tf, LEN(tf), 4, 2, TRUE, 1000, 0, 100)
check "keys at pauses > 1 s: start, AB, ABC, ABCD (the cursor move no frame)", STR$(tfn) + take_row$ + holds$(tfn) + STR$(ANSM.cols) + STR$(ANSM.rows), STR$(4) + " |    |AB  |ABC |ABCD|" + " 1 1 1 1" + STR$(4) + STR$(2)
tfn = ANSM_take_keys&(ta, tf, LEN(tf), 4, 2, TRUE, 3000, 0, 100)
check "keys at pauses > 3 s: start, the end", STR$(tfn) + take_row$, STR$(2) + " |    |ABCD|"
tfn = ANSM_take_keys&(ta, tf, LEN(tf), 4, 2, FALSE, 0, 2, 100)
check "keys every 2 events: start, AB, ABC (4th: the cursor, the same), ABCD", STR$(tfn) + take_row$, STR$(4) + " |    |AB  |ABC |ABCD|"
tfn = ANSM_take_keys&(ta, tf, LEN(tf), 4, 2, FALSE, 0, 1, 3)
check "keys: at most 3", STR$(tfn) + take_row$ + STR$(ANSM_TCUT) + STR$(ANSM_TUSED), STR$(3) + " |    |A   |AB  |" + STR$(TRUE) + STR$(2)
tfn = ANSM_take_keys&(wide, ANSM_take_event$(5, 0, 0, 1, MKL$(81) + TM_make_cell$(66, 7, 0, 0)), 20, 82, 1, TRUE, 1000, 0, 100)
check "keys: the whole grid (82 wide)", STR$(tfn) + STR$(ANSM.cols) + STR$(LEN(ANSM_F(2))), STR$(2) + STR$(82) + STR$(82 * TM_CELL_BYTES)

' --- the sheet for n frames (ANSMI_sheet%): about square, tall frames go wider (AN-22) ---
DIM gsc AS LONG, gsr AS LONG, gok AS INTEGER
gok = ANSM_sheet_grid%(25, 5, 5, gsc, gsr)
check "sheet: 25 in 5 x 5", STR$(gok) + STR$(gsc) + STR$(gsr), STR$(TRUE) + STR$(5) + STR$(5)
gok = ANSM_sheet_grid%(10, 5, 10, gsc, gsr)
check "sheet: 10 about square (4 x 3)", STR$(gok) + STR$(gsc) + STR$(gsr), STR$(TRUE) + STR$(4) + STR$(3)
gok = ANSM_sheet_grid%(31, 10, 5, gsc, gsr) ' (40 x 50 cells of 8 x 16: 320 x 800 px frames, 10 across, 5 down)
check "sheet: 31 tall frames, 5 rows at most: 7 x 5 (was refused: 6 x 6)", STR$(gok) + STR$(gsc) + STR$(gsr), STR$(TRUE) + STR$(7) + STR$(5)
gok = ANSM_sheet_grid%(50, 10, 5, gsc, gsr)
check "sheet: 50 = the cap: 10 x 5", STR$(gok) + STR$(gsc) + STR$(gsr), STR$(TRUE) + STR$(10) + STR$(5)
gok = ANSM_sheet_grid%(51, 10, 5, gsc, gsr)
check "sheet: 51 over the cap: refused", STR$(gok), STR$(FALSE)
gok = ANSM_sheet_grid%(30, 3, 20, gsc, gsr)
check "sheet: wide frames, 3 across at most: 3 x 10", STR$(gok) + STR$(gsc) + STR$(gsr), STR$(TRUE) + STR$(3) + STR$(10)

' (last: random_frames moves RND on for the checks after it) frames that overrun their hold (or leave under 6 bytes) still end in a pause: cut apart on import (were merged into one)
check "20x5 x5 overrun", STR$(ANSM_begin%(20, 5, 5)), STR$(TRUE)
random_frames 5
ANSM.fps = 10: ANSM.baud = 2400
s = ANSM_encode$
lpn = ANSM_decode&(s, TRUE, 2400, 10, 1000, 80, 25, FALSE)
check "2400 baud, 1-tick holds: every frame overruns, each still its own frame on import", STR$(ANSM.overruns >= 3) + STR$(lpn), STR$(TRUE) + STR$(5)

' a capped decode stops reading at the cap (AN-25): the frames up to it, the cut flagged
lp = CHR$(27) + "[2J"
FOR lpn = 1 TO 40: lp = lp + CHR$(64 + (lpn MOD 26) + 1) + CHR$(27) + "[s" + CHR$(27) + "[u": NEXT lpn
lpn = ANSM_decode&(lp, TRUE, 0, 10, 5, 80, 25, FALSE)
check "decode capped at 5 of 40: 5 frames, cut, the 5th = A..E typed", STR$(lpn) + STR$(ANSM_DCUT) + STR$(ANS_SNAP_STOP), STR$(5) + STR$(TRUE) + STR$(TRUE)
lpn = ANSM_decode&(lp, TRUE, 0, 10, 0, 80, 25, FALSE)
check "... uncapped: 40", STR$(lpn) + STR$(ANSM_DCUT) + STR$(ANS_SNAP_STOP), STR$(40) + STR$(FALSE) + STR$(FALSE)

' --- the interpreter on hostile streams (a crafted .ans through IMPORT ANSIMATION) ---
ANS_PARSE_CLEAR = FALSE
ON ERROR GOTO uerr
UERRS = 0: UERR_AT = "": lpn = ANS_parse_stream%("AB" + CHR$(27), 80, FALSE)
check "parse: a lone ESC at the end (was ERR 5)", STR$(UERRS) + STR$(lpn <> 0), STR$(0) + STR$(TRUE)
UERRS = 0: UERR_AT = "": lpn = ANS_parse_stream%(CHR$(27) + "[32767B" + CHR$(27) + "[32767B" + CHR$(27) + "[32767C" + CHR$(27) + "[32767C" + "X", 80, FALSE)
check "parse: ESC[32767B twice, ESC[32767C twice, then a glyph (y / x wrapped negative: ERR 9)", STR$(UERRS) + UERR_AT, STR$(0)
UERRS = 0: UERR_AT = "": lpn = ANS_parse_stream%(STRING$(32800, 10) + "X", 80, FALSE)
check "parse: 32800 line feeds, then a glyph (y wrapped negative: ERR 9)", STR$(UERRS) + UERR_AT, STR$(0)
UERRS = 0: UERR_AT = "": lpn = ANS_parse_stream%(STRING$(4200, 9) + "X", 80, FALSE)
check "parse: 4200 tabs, then a glyph (x overflowed)", STR$(UERRS) + UERR_AT, STR$(0)
ON ERROR GOTO 0

' --- cursor codes in a file that is opened (2026-12-27: save / restore were skipped, the lines broke) ---
lpn = ANS_parse_stream%("AB" + e + "s" + CHR$(13) + CHR$(10) + e + "uCD" + e + "s" + CHR$(13) + CHR$(10) + e + "uE" + CHR$(27) + "7" + CHR$(10) + CHR$(27) + "8F", 4, TRUE)
check "parse: save / restore over a line end", row4$(0) + "/" + row4$(1), "ABCD/EF.."
lpn = ANS_parse_stream%("ABCD" + e + "0m" + CHR$(13) + CHR$(10) + "E", 4, TRUE)
check "parse: a full row, a colour, a line end: a blank row (46 files of 960 say so in their SAUCE)", row4$(0) + "/" + row4$(1) + "/" + row4$(2), "ABCD/..../E..."
lpn = ANS_parse_stream%("ABCD" + CHR$(13) + CHR$(10) + "E", 4, TRUE)
check "parse: a full row and its line end", row4$(0) + "/" + row4$(1), "ABCD/E..."
lpn = ANS_parse_stream%("ABCD" + e + "0m" + CHR$(13) + CHR$(10) + "EFGH" + e + "0m" + CHR$(13) + CHR$(10) + "IJ", 4, TRUE)
check "parse: every full row ends so: no blank rows", row4$(0) + "/" + row4$(1) + "/" + row4$(2), "ABCD/EFGH/IJ.."
lpn = ANS_parse_stream%(CHR$(226) + CHR$(150) + CHR$(136) + "BCD" + e + "0m" + CHR$(10) + "E", 4, TRUE)
check "parse: UTF-8: a line end is the row's own", row4$(1), "E..."
lpn = ANS_parse_stream%("ABCD" + CHR$(13) + CHR$(10) + "E", 4, TRUE)
check "parse: a full row and its line end (2)", row4$(0) + "/" + row4$(1), "ABCD/E..."
lpn = ANS_parse_stream%("ABCD" + e + "A" + e + "2C" + e + "K" + CHR$(13) + CHR$(10) + "EFGH" + e + "A" + e + "2C" + e + "1K", 4, TRUE)
check "parse: erase line", row4$(0) + "/" + row4$(1), "AB../...H"
ANS_PARSE_CLEAR = TRUE
lpn = ANS_parse_stream%("AAAA" + STRING$(9, 10) + "B" + e + "2JCD", 4, TRUE)
check "parse: after a clear the page is as tall as what follows", row4$(0) + STR$(ANS_GRID_ROWS), "CD.. 1"
ANS_PARSE_CLEAR = FALSE
lpn = ANS_parse_stream%(e + "1;1;2;3t" + e + "0;4;5;6tA", 4, TRUE)
check "parse: PabloDraw's 24-bit colours", HEX$(ANS_CELLS(0, 0).fg) + HEX$(ANS_CELLS(0, 0).bg), "FF010203FF040506"

ANS_SNAP_SCROLL = TRUE
lpn = ANSM_decode&("AA" + CHR$(10) + "BB" + CHR$(10) + "CC" + e + "s" + e + "u" + CHR$(10) + "DD" + e + "s" + e + "u" + e + "2JE", TRUE, 0, 0, 0, 80, 3, TRUE)
ANS_SNAP_SCROLL = FALSE
check "decode: a screen that goes down with the art, up again at a clear", STR$(lpn) + LEFT$(ANS_SNAP(1), 1) + LEFT$(ANS_SNAP(2), 1) + MID$(ANS_SNAP(2), 80 * 9 * 2 + 1, 1) + LEFT$(ANS_SNAP(3), 1) + STR$(ANS_SNAP_LOW), " 3ABDE 3"

part = "": FOR i = 1 TO 6: part = part + CHR$(64 + i) + e + "s" + e + "u": NEXT i
ANSM_GAP = 3
lpn = ANSM_decode&(part + e + "2Jx" + STRING$(40, 0) + e + "s", TRUE, 70, 1, 0, 80, 25, TRUE)
ANSM_GAP = 0
check "decode: short pauses joined, the screen before a clear stays", STR$(lpn) + MID$(ANS_SNAP(lpn - 1), 5 * 9 + 1, 1) + LEFT$(ANS_SNAP(lpn), 1), " 3Fx"

PRINT "ansimate-unit:"; PASSES; "passed,"; FAILS; "failed"
IF FAILS THEN SYSTEM 1
SYSTEM 0

uerr:
UERRS = UERRS + 1: UERR_AT = " ERR" + STR$(ERR) + " at" + STR$(_ERRORLINE)
RESUME NEXT

SUB check (label AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN
        PASSES = PASSES + 1
    ELSE
        FAILS = FAILS + 1
        PRINT "FAIL "; label; ": got ["; got; "] want ["; want; "]"
    END IF
END SUB

''
' Bytes shown readably: ESC = ^, CR LF = <CR><LF>.
FUNCTION vis$ (t AS STRING)
    DIM o AS STRING, k AS LONG, ch AS INTEGER
    FOR k = 1 TO LEN(t)
        ch = ASC(t, k)
        SELECT CASE ch
            CASE 27: o = o + "^"
            CASE 13: o = o + "<CR>"
            CASE 10: o = o + "<LF>"
            CASE IS < 32, IS > 126: o = o + "<" + LTRIM$(STR$(ch)) + ">"
            CASE ELSE: o = o + CHR$(ch)
        END SELECT
    NEXT k
    vis$ = o
END FUNCTION

SUB blank_all
    DIM f AS INTEGER, k AS LONG, o AS STRING
    o = SPACE$(CLNG(ANSM.cols) * ANSM.rows * TM_CELL_BYTES)
    FOR k = 0 TO CLNG(ANSM.cols) * ANSM.rows - 1: MID$(o, k * TM_CELL_BYTES + 1, TM_CELL_BYTES) = TM_blank_cell$: NEXT k
    FOR f = 1 TO ANSM.n: ANSM_F(f) = o: NEXT f
END SUB

SUB setc (f AS INTEGER, c AS INTEGER, r AS INTEGER, ch AS INTEGER, fg AS INTEGER, bg AS INTEGER)
    MID$(ANSM_F(f), (CLNG(r) * ANSM.cols + c) * TM_CELL_BYTES + 1, TM_CELL_BYTES) = TM_make_cell$(ch, fg, bg, 0)
END SUB

''
' Frame 1 random everywhere; each frame after it = the one before with k cells
' changed (glyphs, colours, empties, clear BGs); frame 3 a new picture (a cut).
SUB random_frames (k AS INTEGER)
    DIM f AS INTEGER, j AS INTEGER, c AS INTEGER, r AS INTEGER, cells AS LONG, fl AS INTEGER, m AS LONG, ch AS INTEGER
    cells = CLNG(ANSM.cols) * ANSM.rows
    blank_all
    FOR f = 1 TO ANSM.n
        IF f > 1 _ANDALSO f <> 3 THEN ANSM_F(f) = ANSM_F(f - 1)
        m = k: IF f = 1 _ORELSE f = 3 THEN m = cells \ 2
        FOR j = 1 TO m
            c = INT(RND * ANSM.cols): r = INT(RND * ANSM.rows)
            fl = 0
            IF RND < 0.1 THEN fl = TM_F_EMPTY ELSE IF RND < 0.1 THEN fl = TM_F_CLEARBG
            ch = INT(RND * 256)
            IF ASCII_ONLY THEN ch = 32 + INT(RND * 95): IF RND < 0.3 THEN ch = 219 + INT(RND * 5)
            MID$(ANSM_F(f), (CLNG(r) * ANSM.cols + c) * TM_CELL_BYTES + 1, TM_CELL_BYTES) = TM_make_cell$(ch, INT(RND * 16), INT(RND * 16), fl)
        NEXT j
        ANSM_HOLD(f) = 1 + INT(RND * 3)
    NEXT f
END SUB

FUNCTION row4$ (r AS INTEGER) ' four cells of row r, nothing = .
    DIM c AS INTEGER, o AS STRING
    FOR c = 0 TO 3: o = o + _IIF(ANS_CELLS(c, r).ch = 0, ".", CHR$(ANS_CELLS(c, r).ch)): NEXT c
    row4$ = o
END FUNCTION

''
' Every frame's stream prefix (up to its padded end, and up to its changes)
' through the interpreter: the screen must show the frame (blanks by their BG
' only; the screen's last cell left out).
SUB roundtrip (label AS STRING, s AS STRING)
    DIM f AS INTEGER, bad AS LONG, k AS INTEGER, cut AS LONG, firstBad AS STRING
    ANS_PARSE_CLEAR = TRUE
    FOR f = 1 TO ANSM.n
        FOR k = 1 TO 2
            IF k = 1 THEN cut = ANSM_DRAWN(f) ELSE cut = ANSM_END(f)
            bad = 0
            IF ANS_parse_stream%(LEFT$(s, cut), ANSM_SCR_W, TRUE) = 0 THEN bad = 1
            bad = bad + screen_bad&(f, firstBad)
            IF bad THEN EXIT FOR
        NEXT k
        IF bad THEN EXIT FOR
    NEXT f
    ANS_PARSE_CLEAR = FALSE
    check "round trip " + label + " (" + firstBad + ")", STR$(bad), STR$(0)
END SUB

''
' The cells of ANS_CELLS that differ from frame f's (blanks by their BG only;
' the screen's last cell left out); the first one described in firstBad.
FUNCTION screen_bad& (f AS INTEGER, firstBad AS STRING)
    DIM c AS INTEGER, r AS INTEGER, ch AS INTEGER, fg AS INTEGER, bg AS INTEGER, bad AS LONG, gch AS INTEGER
    FOR r = 0 TO ANSM.rows - 1
        FOR c = 0 TO ANSM.cols - 1
            IF c = ANSM_SCR_W - 1 _ANDALSO r = ANSM.scrRows - 1 THEN _CONTINUE
            ANSM_target f, c, r, ch, fg, bg
            IF r > UBOUND(ANS_CELLS, 2) THEN
                IF bg <> 0 _ORELSE ANSM_blank_ch%(ch) = 0 THEN bad = bad + 1
                _CONTINUE
            END IF
            gch = ANS_CELLS(c, r).ch: IF gch = 0 THEN gch = 32
            IF (ANS_CELLS(c, r).bg AND &HFFFFFF) <> (ANS_PAL(sgr_idx%(bg)) AND &HFFFFFF) THEN
                bad = bad + 1
            ELSEIF ANSM_blank_ch%(ch) THEN
                IF ANSM_blank_ch%(gch) = 0 THEN bad = bad + 1
            ELSEIF gch <> ch _ORELSE (ANS_CELLS(c, r).fg AND &HFFFFFF) <> (ANS_PAL(sgr_idx%(fg)) AND &HFFFFFF) THEN
                bad = bad + 1
            END IF
            IF bad = 1 _ANDALSO LEN(firstBad) = 0 THEN firstBad = "frame" + STR$(f) + " cell" + STR$(c) + "," + STR$(r) + " want" + STR$(ch) + STR$(fg) + STR$(bg) + " got" + STR$(gch) + " " + HEX$(ANS_CELLS(c, r).fg AND &HFFFFFF) + " " + HEX$(ANS_CELLS(c, r).bg AND &HFFFFFF)
        NEXT c
    NEXT r
    screen_bad& = bad
END FUNCTION

''
' Decoded screen i (ANS_SNAP, 80 x 50) into ANS_CELLS.
SUB load_snap (i AS LONG)
    DIM c AS INTEGER, r AS INTEGER, p AS LONG
    REDIM ANS_CELLS(0 TO ANS_SNAP_W - 1, 0 TO ANS_SNAP_H - 1) AS ANS_CELL
    p = 1
    FOR r = 0 TO ANS_SNAP_H - 1
        FOR c = 0 TO ANS_SNAP_W - 1
            ANS_CELLS(c, r).ch = ASC(ANS_SNAP(i), p)
            ANS_CELLS(c, r).fg = _CV(_UNSIGNED LONG, MID$(ANS_SNAP(i), p + 1, 4))
            ANS_CELLS(c, r).bg = _CV(_UNSIGNED LONG, MID$(ANS_SNAP(i), p + 5, 4))
            p = p + ANS_SNAP_CELL
        NEXT c
    NEXT r
END SUB

''
' IMPORT ANSIMATION: stream s (the frames loaded in ANSM_F / ANSM_HOLD) decoded
' must show, tick by tick, the frame the encoder held there.
SUB decode_check (label AS STRING, s AS STRING, byPause AS INTEGER, baud AS LONG, fps AS INTEGER)
    DIM f AS INTEGER, d AS LONG, t AS LONG, tf AS LONG, td AS LONG, bad AS LONG, firstBad AS STRING, origT AS LONG, decT AS LONG
    IF ANSM_decode&(s, byPause, baud, fps, 0, 80, 50, TRUE) < 1 THEN check "decode " + label, "no frames", "frames": EXIT SUB
    FOR f = 1 TO ANSM.n: origT = origT + _MAX(1, ANSM_HOLD(f)): NEXT f
    FOR d = 1 TO ANSM_DN: decT = decT + ANSM_DH(d): NEXT d
    check "decode " + label + ": ticks", STR$(decT), STR$(origT)
    f = 1: d = 1: tf = 0: td = 0
    FOR t = 1 TO _MIN(origT, decT)
        IF t > tf + _MAX(1, ANSM_HOLD(f)) THEN tf = tf + _MAX(1, ANSM_HOLD(f)): f = f + 1
        IF t > td + ANSM_DH(d) THEN td = td + ANSM_DH(d): d = d + 1
        load_snap ANSM_DS(d)
        bad = bad + screen_bad&(f, firstBad)
        IF bad THEN firstBad = "tick" + STR$(t) + ": " + firstBad: EXIT FOR
    NEXT t
    check "decode " + label + " (" + firstBad + ")", STR$(bad), STR$(0)
END SUB

FUNCTION qq$ (t AS STRING)
    qq$ = CHR$(34) + t + CHR$(34)
END FUNCTION

FUNCTION count_lines& (t AS STRING)
    DIM k AS LONG, n AS LONG
    FOR k = 1 TO LEN(t): IF ASC(t, k) = 10 THEN n = n + 1
    NEXT k
    count_lines& = n
END FUNCTION

FUNCTION sgr_idx% (vga AS INTEGER)
    sgr_idx% = VAL(MID$("04261537", (vga AND 7) + 1, 1)) + (vga AND 8)
END FUNCTION

'$INCLUDE:'../../TOOLS/TEXTMODE.BM'
'$INCLUDE:'../../INPUT/ANS-PARSE.BM'
'$INCLUDE:'../../TOOLS/ANSIMATE.BM'

' (each loaded frame's first row as text: "|AB  |ABC |")
FUNCTION take_row$
    DIM o AS STRING, f AS INTEGER, c AS INTEGER, ch AS INTEGER
    o = " |"
    FOR f = 1 TO ANSM.n
        FOR c = 0 TO ANSM.cols - 1
            ch = ASC(ANSM_F(f), c * TM_CELL_BYTES + 1)
            IF ch < 33 THEN o = o + " " ELSE o = o + CHR$(ch)
        NEXT c
        o = o + "|"
    NEXT f
    take_row$ = o
END FUNCTION

' (the loaded holds: " 1 28 21 10")
FUNCTION holds$ (n AS LONG)
    DIM o AS STRING, f AS LONG
    FOR f = 1 TO n: o = o + STR$(ANSM_HOLD(f)): NEXT f
    holds$ = o
END FUNCTION

' "OK" when no DATA line of program text p has a ' outside double quotes; else the line
FUNCTION data_quote_ok$ (p AS STRING)
    DIM a AS LONG, b AS LONG, l AS STRING, k AS LONG, inq AS INTEGER
    data_quote_ok$ = "OK"
    a = 1
    DO WHILE a <= LEN(p)
        b = INSTR(a, p, CHR$(10)): IF b = 0 THEN b = LEN(p) + 1
        l = MID$(p, a, b - a)
        IF LEFT$(l, 5) = "DATA " THEN
            inq = FALSE
            FOR k = 1 TO LEN(l)
                IF ASC(l, k) = 34 THEN inq = NOT inq
                IF ASC(l, k) = 39 _ANDALSO inq = FALSE THEN data_quote_ok$ = l: EXIT FUNCTION
            NEXT k
        END IF
        a = b + 1
    LOOP
END FUNCTION
