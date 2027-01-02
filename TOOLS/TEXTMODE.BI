''
' DRAW - TOOLS/TEXTMODE.BI
' =============================================================================
' TEXTMODE ART: a text layer that is a grid of character cells (PabloDraw /
' Moebius style editing). PLANS/TEXTMODE-ART.md, .claude/instructions/draw-textmode.md.
'
' A TEXTMODE layer is an ordinary text layer (LAYERS().textDataIdx -> a
' TEXT_LAYER_DATA slot) whose slot is marked TM(slot).active: its content is the
' cell grid TM_CELLS(slot), not the TL_* character stream. One STRING per
' slot, 4 bytes per cell, row-major: char (CP437 / screen code), FG index, BG
' index, flags. The colours index the layer's own palette TM_PAL(slot, 0..15),
' so iCE / bright and 16-colour export are lossless.
'
' This file and TOOLS/TEXTMODE.BM are pure (they read nothing of DRAW's but
' TEXT_LAYER_POOL_SIZE), so QA/unit/textmode-unit.bas tests them headless.
' Rendering / editing glue lives in TOOLS/TEXTMODE-EDIT.BM.
' =============================================================================
$INCLUDEONCE

CONST TM_POOL = TEXT_LAYER_POOL_SIZE ' one per text layer slot
CONST TM_MAX_COLS = 400              ' (a 160-column BIN fits; PabloDraw allows 2000 rows)
CONST TM_MAX_ROWS = 2000
CONST TM_CELL_BYTES = 4
CONST TM_PAL_N = 16    ' (a UNICODE layer: up to TM_PAL_MAX, new ones as they are used - TM_nearest%)
CONST TM_PAL_MAX = 256

' cell flags
CONST TM_F_CLEARBG = 1 ' the BG shows through (no BG fill)
CONST TM_F_EMPTY = 2   ' nothing drawn: neither glyph nor BG (a cell never written)
' A shadow cell (the DOS drop shadow, PLANS/QB-HERITAGE.md stage 4): colours with no
' character of its own - it shows the character of the layers below in its FG / BG,
' as rewriting the attribute byte alone did. Its own character is a space, so what
' does not know the flag sees a blank in the shadow's BG.
CONST TM_F_SHADE = 4
' bits 3 - 7: the page of the character (0: CP437 / the font's 256): TM_code%, TM_make_cell$
CONST TM_FRAMES = 6 ' frame styles of ASCII / ANSI (TM_frame_glyphs$; PETSCII has 3)

' kinds
CONST TM_KIND_ASCII = 0
CONST TM_KIND_ANSI = 1
CONST TM_KIND_PETSCII = 2
CONST TM_KIND_UNICODE = 3 ' (TOOLS/TEXTMODE-UNI)
CONST TM_KIND_VT52 = 4    ' the Atari ST's console (TOOLS/TEXTMODE-ATARI): CP437 characters, shown as the ST can
CONST TM_KIND_ATASCII = 5 ' the 8-bit Ataris' screen: its own codes, letters and screen in one hue, FG on BG the other way round = inverse
' PETSCII background modes (TM_OBJ.bgMode; Rick 2026-12-07) - how a cell's BG shows:
CONST TM_BG_FREE = 0 ' any BG per cell ("illegal" on a real C=64: the stored BG)
CONST TM_BG_ONE = 1  ' one screen colour behind everything ($D021 = scrBg 0)
CONST TM_BG_ECM = 2  ' Extended Background Colour: the cell's BG is one of scrBg 0-3 ($D021-$D024), 64 glyphs
' The palettes as RRGGBB lists (TM_pal_hex; Settings > TEXTMODE's colour rows, TM_hex_rgb~&)
CONST TM_HEX_EGA = "000000 0000AA 00AA00 00AAAA AA0000 AA00AA AA5500 AAAAAA 555555 5555FF 55FF55 55FFFF FF5555 FF55FF FFFF55 FFFFFF"
CONST TM_HEX_C64 = "000000 FFFFFF 813338 75CEC8 8E3C97 56AC4D 2E2C9B EDF171 8E5029 553800 C46C71 4A4A4A 7B7B7B A9FF9F 706DEB B2B2B2"

' The ST's start colors by register: LOW (16), MEDIUM (4), HIGH (2); the 8-bit machines' screen and letters
CONST TM_HEX_ST = "FFFFFF FF0000 00FF00 FFFF00 0000FF FF00FF 00FFFF B6B6B6 6D6D6D FF6D6D 6DFF6D FFFF6D 6D6DFF FF6DFF 6DFFFF 000000"
CONST TM_HEX_ST4 = "FFFFFF FF0000 00FF00 000000"
CONST TM_HEX_ST2 = "FFFFFF 000000"
CONST TM_HEX_ATA = "134EA0 79B4FF"
DIM SHARED TM_VT_N AS INTEGER ' the next VT-52 grid's colors: 16 LOW, 4 MEDIUM, 2 HIGH
TM_VT_N = 16

' how a block lands (T / O / U)
CONST TM_BLEND_OVER = 0        ' every block cell replaces the one under it
CONST TM_BLEND_TRANSPARENT = 1 ' blank block cells (empty, or a space on a clear / black BG) are skipped
CONST TM_BLEND_UNDER = 2       ' block cells land only where the grid is blank

DECLARE LIBRARY "../native/uni_cell"
    FUNCTION uc_load& (f AS STRING)
    FUNCTION uc_code& (BYVAL cp AS LONG)
    FUNCTION uc_cp& (BYVAL code AS LONG)
    FUNCTION uc_has& (BYVAL code AS LONG)
    FUNCTION uc_joins& (BYVAL code AS LONG)
    SUB uc_bits (BYVAL pg AS LONG, BYVAL w AS LONG, BYVAL h AS LONG, o AS STRING)
    FUNCTION uc_wide& (BYVAL code AS LONG)
    FUNCTION uc_page_wide& (BYVAL pg AS LONG)
    SUB uc_bits_wide (BYVAL pg AS LONG, BYVAL w AS LONG, BYVAL h AS LONG, o AS STRING)
    FUNCTION uc_two& (BYVAL cp AS LONG)
    FUNCTION uc_flip& (BYVAL code AS LONG, BYVAL op AS LONG)
    FUNCTION uc_classic& (BYVAL code AS LONG)
    FUNCTION uc_reduce& (BYVAL px AS _OFFSET, BYVAL n AS LONG, BYVAL want AS LONG)
    FUNCTION uc_hits& (BYVAL was AS _OFFSET, BYVAL nowImg AS _OFFSET, BYVAL iw AS LONG, BYVAL ih AS LONG, BYVAL ox AS LONG, BYVAL oy AS LONG, BYVAL cw AS LONG, BYVAL ch AS LONG, BYVAL nc AS LONG, BYVAL nr AS LONG, BYVAL res AS LONG)
    FUNCTION uc_hit& (BYVAL i AS LONG, BYVAL what AS LONG)
    FUNCTION uc_hit_rgb~& (BYVAL i AS LONG, BYVAL k AS LONG)
    FUNCTION uc_sub& (cell AS STRING, BYVAL res AS LONG, BYVAL k AS LONG)
    FUNCTION uc_paint& (cell AS STRING, BYVAL res AS LONG, BYVAL mask AS LONG, idx AS STRING)
END DECLARE

DECLARE LIBRARY "../native/atari_text"
    FUNCTION atx_is& (t AS STRING, BYVAL n AS LONG, BYVAL kind AS LONG)
    FUNCTION atx_read& (t AS STRING, BYVAL n AS LONG, BYVAL kind AS LONG, BYVAL cols AS LONG, BYVAL colors AS LONG)
    FUNCTION atx_cols& ()
    FUNCTION atx_rows& ()
    FUNCTION atx_colors& ()
    FUNCTION atx_frames& ()
    FUNCTION atx_frame_rows& (BYVAL f AS LONG)
    SUB atx_cells (BYVAL f AS LONG, o AS STRING, BYVAL n AS LONG)
    FUNCTION atx_write& (cells AS STRING, BYVAL cols AS LONG, BYVAL rows AS LONG, BYVAL frames AS LONG, BYVAL kind AS LONG, BYVAL colors AS LONG)
    SUB atx_made (o AS STRING)
    FUNCTION atx_lost& ()
    FUNCTION atx_legal& (cell AS STRING, BYVAL kind AS LONG, BYVAL colors AS LONG)
    FUNCTION atx_word& (t AS STRING, BYVAL n AS LONG, BYVAL p AS LONG, BYVAL kind AS LONG)
    FUNCTION atx_words& ()
    SUB atx_words_get (o AS STRING)
    FUNCTION atx_code& (BYVAL cp437 AS LONG)
    FUNCTION atx_cp& (BYVAL code AS LONG)
    FUNCTION atx_rgb~& (BYVAL i AS LONG)
    FUNCTION atx_near& (BYVAL c AS _UNSIGNED LONG)
    FUNCTION atx_lum& (BYVAL c AS _UNSIGNED LONG)
    FUNCTION atx_hue_of& (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG)
    SUB atx_gray (BYVAL img AS _OFFSET, BYVAL w AS LONG, BYVAL h AS LONG, BYVAL ref AS _OFFSET, BYVAL rw AS LONG, BYVAL rh AS LONG)
    SUB atx_turn (cells AS STRING, BYVAL n AS LONG, BYVAL from AS LONG, BYVAL into AS LONG, pal AS STRING, want AS STRING, BYVAL colors AS LONG)
END DECLARE

TYPE TM_OBJ
    active   AS INTEGER ' TRUE: this text slot is a TEXTMODE layer
    cols     AS INTEGER
    rows     AS INTEGER
    cellW    AS INTEGER ' 8 (9 when nineCol)
    cellH    AS INTEGER ' 16 / 8 ...
    nineCol  AS INTEGER ' 9 px wide cells, the 9th column repeating C0-DF (VGA)
    kind     AS INTEGER ' TM_KIND_*
    ice      AS INTEGER ' iCE colours: BG 8-15 are bright, not blink
    fontIdx  AS INTEGER ' FONT_LIST index (resolved from TM_FONT$ on load)
    palN     AS INTEGER ' colours in TM_PAL (16; 2 for PET)
    curCol   AS INTEGER ' the cursor (kept with the layer: re-editing resumes there)
    curRow   AS INTEGER
    bgMode   AS INTEGER  ' PETSCII: TM_BG_* (a view + export rule: the cells keep what they store)
    scrBg    AS STRING * 4 ' PETSCII: the screen colours $D021-$D024 (palette indices)
END TYPE

DIM SHARED TM(1 TO TM_POOL) AS TM_OBJ
DIM SHARED TM_CELLS(1 TO TM_POOL) AS STRING  ' cols * rows * TM_CELL_BYTES
DIM SHARED TM_FONT(1 TO TM_POOL) AS STRING   ' FONT_LIST display name ("QB64 8x16", "PETSCII unshifted 8x8")
DIM SHARED TM_SAUCE(1 TO TM_POOL) AS STRING  ' the SAUCE record as fields (TM_sauce_get$ / _set)
DIM SHARED TM_LAST_EXPORT(1 TO TM_POOL) AS STRING ' where [EXPORT] last wrote it: [EDITOR...] opens that file (TOOLS/TEXTMODE-IO)
DIM SHARED TM_PAL(1 TO TM_POOL, 0 TO TM_PAL_MAX - 1) AS _UNSIGNED LONG
' Blinking text (Rick 2027-01-01): a cell has no free flag bit (the UNICODE pages take them), so a
' blinking cell's FG is a color of its own past the 16, its blinking twin. Its alpha says so:
' TM_BLINK_A + k = color k's (0-15, it follows that color), TM_BLINK_OWN = one with its own RGB.
' Copies, undo, takes and .draw files carry it like any color. Only an FG is ever a twin (TM_put_cell).
CONST TM_BLINK_A = &HE0
CONST TM_BLINK_OWN = &HFE
DIM SHARED TM_BLINK_HIDE AS INTEGER ' TRUE: TM_draw_cells leaves the blinking characters out (TOOLS/TM-BLINK)
DIM SHARED TM_GEN(1 TO TM_POOL) AS LONG ' goes up with every change of the slot's cells or look (TM_changed)
' RECORD TAKE (TOOLS/TAKE, PLANS/ANSIMATION.md part 3): the layer's edits logged
' with their times. Kept with the grid (TM_on / TM_off clear it). An event in
' TAKE_EV: MKL$ ms, MKI$ cursor col, MKI$ row, MKL$ cells changed, then each
' change MKL$ cell index (from 0, row-major) + the new cell (TM_CELL_BYTES).
TYPE TAKE_OBJ
    rec  AS INTEGER ' recording now
    t0   AS DOUBLE  ' TIMER(.001) its clock counts from (less the time already in it)
    ms   AS LONG    ' its length (ms) when it last stopped
    cols AS INTEGER ' the grid it was recorded on (another size ends it)
    rows AS INTEGER
    n    AS LONG    ' events
    bytes AS LONG   ' TAKE_EV's length in use (it grows in steps)
    curC AS INTEGER ' the cursor last logged
    curR AS INTEGER
END TYPE
DIM SHARED TAKE(1 TO TM_POOL) AS TAKE_OBJ
DIM SHARED TAKE_START(1 TO TM_POOL) AS STRING  ' the cells when the take began
DIM SHARED TAKE_EV(1 TO TM_POOL) AS STRING     ' its events (LEFT$(.., TAKE(s).bytes))
DIM SHARED TAKE_SHADOW(1 TO TM_POOL) AS STRING ' the cells as last logged (while recording)
' Half-blocks (R4-32, Moebius's half-block mode): a cell as two "pixels", top
' and bottom. The glyphs that draw them: TM_HB_UP (top half inked), TM_HB_DN,
' TM_HB_FULL - CP437 223 / 220 / 219 (TM_on); a PETSCII font's own codes are
' found in its glyphs (TEXTMODE-HB's TM_hb_glyphs). A half's colour is a
' palette index, TM_HB_CLEAR = nothing (the layers under it show).
CONST TM_HB_UP = 0
CONST TM_HB_DN = 1
CONST TM_HB_FULL = 2
CONST TM_HB_CLEAR = -1
CONST TM_HB_UNSET = -2 ' (TM_composite_into: a half no layer has set yet)
DIM SHARED TM_HB_G(1 TO TM_POOL, 0 TO 2) AS INTEGER

' CP437 glyph maps for flips / rotation (TM_glyph_maps_init): the glyph that looks
' like c mirrored left-right, top-bottom, or turned a quarter clockwise.
DIM SHARED TM_MIRROR_X(0 TO 255) AS INTEGER
DIM SHARED TM_MIRROR_Y(0 TO 255) AS INTEGER
DIM SHARED TM_ROT_CW(0 TO 255) AS INTEGER
TM_glyph_maps_init
