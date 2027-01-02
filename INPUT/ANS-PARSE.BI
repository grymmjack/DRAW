''
' DRAW - INPUT/ANS-PARSE.BI
' =============================================================================
' The ANSI interpreter's state (INPUT/ANS-PARSE.BM): the SGR-order palette and
' the cell grid every ANSI import / export shares. Nothing here reads any other
' DRAW name, so a unit test can include it alone.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

DECLARE LIBRARY "../native/ansi_play"
    FUNCTION apl_lines& (t AS STRING, BYVAL l AS LONG, BYVAL wrapAt AS LONG)
END DECLARE

CONST ANS_IMPORT_MAX_ROWS = 10000 ' runaway-cursor safety cap

' -----------------------------------------------------------------------------
' Standard 16-color ANSI palette, in SGR index order (0=black .. 15=white).
' Index maps directly: fg SGR n (30-37) -> n-30; bright (90-97) -> n-90+8.
' -----------------------------------------------------------------------------
DIM SHARED ANS_PAL(0 TO 15) AS _UNSIGNED LONG

' -----------------------------------------------------------------------------
' Cell grid — the intermediate representation shared by every export mode and
' produced by ANS_build_cells. One cell = one CP437 character position.
' -----------------------------------------------------------------------------
TYPE ANS_CELL
    ch    AS INTEGER        ' CP437 glyph: 223 ▀ (fg=top,bg=bottom) or 219 █ (solid)
    fg    AS _UNSIGNED LONG ' foreground RGB (top half, or whole cell if solid)
    bg    AS _UNSIGNED LONG ' background RGB (bottom half)
    fgIdx AS INTEGER        ' nearest ANS_PAL index for fg (16/iCE modes)
    bgIdx AS INTEGER        ' nearest ANS_PAL index for bg
    blink AS INTEGER        ' it blinks (SGR 5 / the attribute's high bit, no iCE)
    cp    AS LONG           ' UTF-8 art: the character as it was (0: ch is it)
END TYPE
REDIM SHARED ANS_CELLS(0, 0) AS ANS_CELL
DIM SHARED ANS_GRID_COLS      AS INTEGER
DIM SHARED ANS_GRID_ROWS      AS INTEGER
DIM SHARED ANS_PARSE_ROW_CAP  AS INTEGER ' > 0: parsers stop after this many rows (the file dialog's text-art thumbnails: 100 - R4-45); 0 = the whole file
' TRUE: ESC[2J clears the grid and homes the cursor, as a terminal does. On for an
' ansimation and for a file that is opened (ANS_parse_raw%: its last screen, not every
' screen over the last - 2026-12-27), off when nothing would be left of it.
DIM SHARED ANS_PARSE_CLEAR    AS INTEGER
' A file without SAUCE does not say what the blink bit is: TRUE = bright backgrounds (a picture of
' it), 0 = it blinks, as DOS shows it (a TEXTMODE layer, an ansimation; Rick 2027-01-01).
DIM SHARED ANS_NO_SAUCE_ICE AS INTEGER: ANS_NO_SAUCE_ICE = -1
' ANS_to_utf8$: the body's SGR 5 is blink, not a bright background.
DIM SHARED ANS_SGR5_BLINKS AS INTEGER

' Snapshots (IMPORT ANSIMATION, TOOLS/ANSIMATE ANSM_decode%): with ANS_SNAP_N > 0
' the screen's top ANS_SNAP_W x ANS_SNAP_H cells are recorded once the stream
' has been read past each cut ANS_SNAP_AT(k) (byte offsets, ascending; a cut
' inside an escape sequence takes the screen after it). A screen is kept only
' when it differs from the last one kept: ANS_SNAP_OF(k) = cut k's screen in
' ANS_SNAP (0 = past ANS_SNAP_MAX). A screen is ANS_SNAP_CELL bytes a cell:
' the glyph (0 = never written), fg, bg (_MK$(_UNSIGNED LONG): RGB, as ANS_CELLS).
' The fg's alpha: 254 = it blinks.
CONST ANS_SNAP_CELL = 9
REDIM SHARED ANS_SNAP_AT(1 TO 1) AS LONG
REDIM SHARED ANS_SNAP_OF(1 TO 1) AS LONG
REDIM SHARED ANS_SNAP(1 TO 1) AS STRING
DIM SHARED ANS_SNAP_N AS LONG     ' cuts (0 = no snapshots: a plain parse)
DIM SHARED ANS_SNAP_W AS INTEGER  ' the screen recorded: columns ...
DIM SHARED ANS_SNAP_H AS INTEGER  ' ... and rows
DIM SHARED ANS_SNAP_MAX AS LONG   ' keep at most this many screens (0 = no cap)
DIM SHARED ANS_SNAP_COUNT AS LONG ' screens kept
DIM SHARED ANS_SNAP_ROWS AS INTEGER ' rows down to the lowest written cell in any kept screen
DIM SHARED ANS_SNAP_LAST AS STRING  ' (the last snapshot taken: the next one = it + the rows written since)
DIM SHARED ANS_SNAP_LO AS LONG, ANS_SNAP_HI AS LONG ' ... rows written since it (HI < LO: none)
DIM SHARED ANS_SNAP_SCROLL AS INTEGER ' the screen goes down with the art, as a terminal's (a file taller than it)
DIM SHARED ANS_SNAP_TOP AS LONG       ' ... the art's row at its top
DIM SHARED ANS_SNAP_LOW AS LONG       ' the furthest row the file ever writes, before a clear too
DIM SHARED ANS_SNAP_STOP AS INTEGER ' (ANS_SNAP_MAX screens kept and a new one: the rest of the stream cannot count)

ANS_palette_init

' What each CP437 character is in Unicode, 4 hex digits each: the symbols at 1 - 31 and 127 as a PC
' shows them (ANS_cp437_to_unicode&, ANS_unicode_to_cp437%).
CONST ANS_CP_0 = "0020263A263B2665266626632660202225D825CB25D926422640266A266B263C25BA25C42195203C00B600A725AC21A82191219321922190221F219425B225BC0020002100220023002400250026002700280029002A002B002C002D002E002F0030003100320033003400350036003700380039003A003B003C003D003E003F"
CONST ANS_CP_1 = "0040004100420043004400450046004700480049004A004B004C004D004E004F0050005100520053005400550056005700580059005A005B005C005D005E005F0060006100620063006400650066006700680069006A006B006C006D006E006F0070007100720073007400750076007700780079007A007B007C007D007E2302"
CONST ANS_CP_2 = "00C700FC00E900E200E400E000E500E700EA00EB00E800EF00EE00EC00C400C500C900E600C600F400F600F200FB00F900FF00D600DC00A200A300A520A7019200E100ED00F300FA00F100D100AA00BA00BF231000AC00BD00BC00A100AB00BB259125922593250225242561256225562555256325512557255D255C255B2510"
CONST ANS_CP_3 = "25142534252C251C2500253C255E255F255A25542569256625602550256C25672568256425652559255825522553256B256A2518250C25882584258C2590258003B100DF039303C003A303C300B503C403A6039803A903B4221E03C603B52229226100B1226522642320232100F7224800B0221900B7221A207F00B225A000A0"
CONST ANS_RAW = 14 ' in a stream for ANS_to_utf8$: the next byte - 64 is a character ANSI would act on (TM_ans_stream$)
DIM SHARED ANS_RAW_ON AS INTEGER
