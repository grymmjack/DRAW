' =============================================================================
' QA/unit/textmode-unit.bas - headless unit test for TOOLS/TEXTMODE.BM (the
' TEXTMODE cell grid: cells, resize, rows / columns, blocks, flips / rotation,
' fills, SAUCE fields, serialization). Stubs TEXT_LAYER_POOL_SIZE. Build + run:
'   ~/git/qb64pe/qb64pe -w -x -o textmode-unit.run textmode-unit.bas && ./textmode-unit.run
' Exit code 0 = all pass.
' =============================================================================
$CONSOLE:ONLY
OPTION _EXPLICIT
CONST TRUE = -1, FALSE = 0
CONST TEXT_LAYER_POOL_SIZE = 4
DIM SHARED FAILS AS INTEGER, PASSES AS INTEGER
'$INCLUDE:'../../TOOLS/TEXTMODE.BI'
'$INCLUDE:'../../TOOLS/TEXTMODE-FX.BI'

DIM b AS STRING, d AS STRING, q AS LONG

' --- a fresh grid is empty ---
check "off by default", STR$(TM_ok%(1)), STR$(FALSE)
TM_on 1, 4, 3, 8, 16, TM_KIND_ANSI
check "a new grid is blank", STR$(TM_is_blank%(1)), STR$(TRUE)
check "on", STR$(TM_ok%(1)), STR$(TRUE)
check "size", STR$(TM(1).cols) + STR$(TM(1).rows), STR$(4) + STR$(3)
check "cells bytes", STR$(LEN(TM_CELLS(1))), STR$(4 * 3 * 4)
check "empty cell", STR$(TM_flags%(1, 2, 1)), STR$(TM_F_EMPTY)
check "empty is blank", STR$(TM_cell_blank%(TM_cell$(1, 0, 0))), STR$(TRUE)
check "off-grid reads blank", STR$(TM_ch%(1, 9, 9)), STR$(32)
check "palette 3 is cyan", HEX$(TM_PAL(1, 3) AND &HFFFFFF), "AAAA"
check "palette 14 is yellow", HEX$(TM_PAL(1, 14) AND &HFFFFFF), "FFFF55"

' --- put / get ---
fill_abc 1
check "grid", rowsof$(1), "ABCD|EFGH|IJKL"
check "fg", STR$(TM_fg%(1, 1, 0)), STR$(1)
check "bg", STR$(TM_bg%(1, 2, 2)), STR$(2)
check "written cell not empty", STR$(TM_flags%(1, 1, 1)), STR$(0)
check "a written grid is not blank", STR$(TM_is_blank%(1)), STR$(FALSE)
TM_put 1, 9, 0, 88, 1, 1, 0
check "off-grid put ignored", rowsof$(1), "ABCD|EFGH|IJKL"
check "space on black is blank", STR$(TM_cell_blank%(TM_make_cell$(32, 7, 0, 0))), STR$(TRUE)
check "space on blue is not", STR$(TM_cell_blank%(TM_make_cell$(32, 7, 1, 0))), STR$(FALSE)
check "space on clear BG is blank", STR$(TM_cell_blank%(TM_make_cell$(32, 7, 1, TM_F_CLEARBG))), STR$(TRUE)

' --- rows / columns ---
TM_insert_row 1, 1
check "insert row", rowsof$(1), "ABCD|....|EFGH"
TM_delete_row 1, 1
check "delete row", rowsof$(1), "ABCD|EFGH|...."
fill_abc 1
TM_insert_col 1, 1
check "insert col", rowsof$(1), "A.BC|E.FG|I.JK"
TM_delete_col 1, 1
check "delete col", rowsof$(1), "ABC.|EFG.|IJK."
fill_abc 1
TM_row_shift 1, 1, 1, -1
check "row shift left (Delete)", rowsof$(1), "ABCD|EGH.|IJKL"
TM_row_shift 1, 0, 2, 1
check "row shift right (INSERT)", rowsof$(1), "ABCD|EGH.|.IJK"
TM_row_shift 1, 3, 0, -1
check "row shift at the last column", rowsof$(1), "ABC.|EGH.|.IJK"
TM_row_shift 1, 4, 0, 1
check "row shift off the grid ignored", rowsof$(1), "ABC.|EGH.|.IJK"
fill_abc 1
TM_delete_row 1, 2
check "delete last row", rowsof$(1), "ABCD|EFGH|...."
TM_insert_row 1, 5
check "insert past the end ignored", rowsof$(1), "ABCD|EFGH|...."

' --- resize keeps the top left ---
fill_abc 1
TM(1).curCol = 3: TM(1).curRow = 2
TM_resize 1, 2, 2
check "shrink", rowsof$(1), "AB|EF"
check "cursor clamped", STR$(TM(1).curCol) + STR$(TM(1).curRow), STR$(1) + STR$(1)
TM_resize 1, 3, 3
check "grow", rowsof$(1), "AB.|EF.|..."

' --- blocks ---
TM_on 1, 4, 3, 8, 16, TM_KIND_ANSI
fill_abc 1
b = TM_copy_rect$(1, 2, 2, 1, 0) ' corners in any order
check "block size", STR$(TM_block_w%(b)) + STR$(TM_block_h%(b)), STR$(2) + STR$(3)
check "block cells", blockrows$(b), "BC|FG|JK"
check "clipped copy", blockrows$(TM_copy_rect$(1, 3, 2, 9, 9)), "L"
TM_clear_rect 1, 1, 0, 2, 1
check "clear rect", rowsof$(1), "A..D|E..H|IJKL"
TM_paste_block 1, b, 3, 1, TM_BLEND_OVER
check "paste clipped", rowsof$(1), "A..D|E..B|IJKF"
fill_abc 1
TM_paste_block 1, TM_copy_rect$(1, 0, 0, 1, 0), -1, 2, TM_BLEND_OVER
check "paste off the left edge", rowsof$(1), "ABCD|EFGH|BJKL"

' T / O / U
TM_on 2, 3, 1, 8, 16, TM_KIND_ANSI
TM_put 2, 0, 0, ASC("x"), 7, 0, 0: TM_put 2, 2, 0, ASC("z"), 7, 0, 0 ' grid "x.z"
TM_on 3, 3, 1, 8, 16, TM_KIND_ANSI
TM_put 3, 0, 0, ASC("1"), 7, 0, 0: TM_put 3, 1, 0, ASC("2"), 7, 0, 0 ' block "12."
b = TM_copy_rect$(3, 0, 0, 2, 0)
d = TM_CELLS(2)
TM_paste_block 2, b, 0, 0, TM_BLEND_OVER
check "over", rowsof$(2), "12."
TM_CELLS(2) = d
TM_paste_block 2, b, 0, 0, TM_BLEND_TRANSPARENT
check "transparent", rowsof$(2), "12z"
TM_CELLS(2) = d
TM_paste_block 2, b, 0, 0, TM_BLEND_UNDER
check "under", rowsof$(2), "x2z"

' --- flips / rotation ---
TM_on 1, 3, 2, 8, 16, TM_KIND_ANSI
TM_put 1, 0, 0, 221, 7, 0, 0 ' left half block
TM_put 1, 1, 0, ASC("/"), 7, 0, 0
TM_put 1, 2, 0, 218, 7, 0, 0 ' single top-left corner
TM_put 1, 0, 1, ASC("a"), 7, 0, 0
TM_put 1, 1, 1, 223, 7, 0, 0 ' upper half block
TM_put 1, 2, 1, ASC("c"), 4, 1, 0
b = TM_copy_rect$(1, 0, 0, 2, 1)
check "flip x glyphs", codes$(TM_block_flip_x$(b, TRUE)), "191 92 222|99 223 97"
check "flip x plain", codes$(TM_block_flip_x$(b, FALSE)), "218 47 221|99 223 97"
check "flip y glyphs", codes$(TM_block_flip_y$(b, TRUE)), "97 220 99|221 92 192"
d = TM_block_rot_cw$(b, TRUE)
check "rotate size", STR$(TM_block_w%(d)) + STR$(TM_block_h%(d)), STR$(2) + STR$(3)
check "rotate glyphs", codes$(d), "97 223|222 92|99 191"
check "rotate keeps colours", STR$(ASC(TM_block_cell$(d, 0, 2), 2)) + STR$(ASC(TM_block_cell$(d, 0, 2), 3)), STR$(4) + STR$(1)
check "two turns = flip x + y", codes$(TM_block_rot_cw$(d, TRUE)), codes$(TM_block_flip_x$(TM_block_flip_y$(b, TRUE), TRUE))
check "rot map closes", STR$(TM_ROT_CW(TM_ROT_CW(TM_ROT_CW(TM_ROT_CW(201))))), STR$(201)
check "mirror maps pair", STR$(TM_MIRROR_X(TM_MIRROR_X(213))) + STR$(TM_MIRROR_Y(TM_MIRROR_Y(209))), STR$(213) + STR$(209)

' --- fill ---
TM_on 1, 3, 2, 8, 16, TM_KIND_ANSI
TM_fill_rect 1, 2, 1, 1, 0, 178, 0, 0, 1
check "fill chars", rowsof$(1), ".##|.##"
check "filled cells not empty", STR$(TM_flags%(1, 1, 0)), STR$(0)
TM_fill_rect 1, 0, 0, 0, 1, 0, 0, 5, 4
check "fill BG only", STR$(TM_bg%(1, 0, 1)) + STR$(TM_ch%(1, 0, 1)) + STR$(TM_fg%(1, 0, 1)), STR$(5) + STR$(32) + STR$(7)
TM_put 1, 2, 0, 65, 7, 3, TM_F_CLEARBG
TM_fill_rect 1, 2, 0, 2, 0, 0, 12, 6, 6
check "fill FG + BG clears the clear-BG flag", STR$(TM_fg%(1, 2, 0)) + STR$(TM_bg%(1, 2, 0)) + STR$(TM_flags%(1, 2, 0)) + STR$(TM_ch%(1, 2, 0)), STR$(12) + STR$(6) + STR$(0) + STR$(65)

' --- palette ---
check "nearest red", STR$(TM_nearest%(1, _RGB32(200, 10, 10))), STR$(4)
check "nearest white", STR$(TM_nearest%(1, _RGB32(250, 250, 240))), STR$(15)

' --- SAUCE fields ---
TM_sauce_set 1, "TITLE", "Hello"
TM_sauce_set 1, "AUTHOR", "Rick"
TM_sauce_set 1, "TITLE", "World"
check "sauce get", TM_sauce_get$(1, "TITLE") + "/" + TM_sauce_get$(1, "AUTHOR"), "World/Rick"
check "sauce missing", TM_sauce_get$(1, "GROUP"), ""
TM_sauce_set 1, "AUTHOR", ""
check "sauce clear", TM_SAUCE(1), "TITLE=World"
TM_sauce_set 1, "COMMENT", "a" + CHR$(10) + "b"
check "sauce one line", TM_sauce_get$(1, "COMMENT"), "a"

' --- serialize ---
TM_on 1, 5, 2, 9, 16, TM_KIND_ANSI
fill_abc 1
TM(1).nineCol = TRUE: TM(1).ice = TRUE: TM(1).curCol = 4: TM(1).curRow = 1
TM_FONT(1) = "QB64 8x16": TM_sauce_set 1, "TITLE", "T"
TM_PAL(1, 6) = _RGB32(1, 2, 3)
d = "stream" + TM_serialize$(1) + "after"
q = TM_deserialize&(2, d, 7)
check "deserialize ends after the block", MID$(d, q), "after"
check "round trip cells", TM_CELLS(2), TM_CELLS(1)
check "round trip settings", STR$(TM(2).cols) + STR$(TM(2).rows) + STR$(TM(2).cellW) + STR$(TM(2).nineCol) + STR$(TM(2).ice) + STR$(TM(2).curCol) + STR$(TM(2).curRow), STR$(5) + STR$(2) + STR$(9) + STR$(TRUE) + STR$(TRUE) + STR$(4) + STR$(1)
check "round trip font + sauce", TM_FONT(2) + "|" + TM_sauce_get$(2, "TITLE"), "QB64 8x16|T"
check "round trip palette", HEX$(TM_PAL(2, 6)), HEX$(_RGB32(1, 2, 3))
q = TM_deserialize&(3, "stream", 7) ' (slot 3 is on from T / O / U)
check "no block", STR$(q) + STR$(TM_ok%(3)), STR$(0) + STR$(FALSE)
TM_on 3, 2, 2, 8, 8, TM_KIND_ANSI
q = TM_deserialize&(3, LEFT$(d, LEN(d) - 20), 7)
check "damaged block", STR$(q) + STR$(TM_ok%(3)), STR$(0) + STR$(FALSE)
check "plain slot serializes to nothing", STR$(LEN(TM_serialize$(4))), STR$(0)
TM_copy_slot 1, 4
check "copy slot", TM_CELLS(4) + TM_FONT(4), TM_CELLS(1) + TM_FONT(1)
TM_off 1
check "off", STR$(TM_ok%(1)) + STR$(LEN(TM_CELLS(1))), STR$(FALSE) + STR$(0)

' --- palettes by kind (PETSCII: the C=64's, in its own order; a PET font: two)
TM_on 2, 2, 1, 8, 8, TM_KIND_PETSCII
check "PETSCII palette", STR$(TM(2).palN) + " " + HEX$(TM_PAL(2, 1) AND &HFFFFFF) + " " + HEX$(TM_PAL(2, 6) AND &HFFFFFF), STR$(16) + " FFFFFF 2E2C9B"
TM_on 3, 2, 1, 8, 16, TM_KIND_ANSI
TM_put 3, 0, 0, 65, 15, 1, 0 ' bright white on blue
TM_put 3, 1, 0, 66, 4, 0, 0  ' red on black
TM(3).kind = TM_KIND_PETSCII: TM_pal_switch 3
check "ANSI -> PETSCII remaps the cells", STR$(TM_fg%(3, 0, 0)) + STR$(TM_bg%(3, 0, 0)) + STR$(TM_fg%(3, 1, 0)) + STR$(TM_bg%(3, 1, 0)), STR$(1) + STR$(6) + STR$(2) + STR$(0)
TM_FONT(3) = "PETSCII PET 8x8": TM_pal_switch 3
check "a PET font: two colours, the cells on them", STR$(TM(3).palN) + STR$(TM_fg%(3, 0, 0)) + STR$(TM_bg%(3, 0, 0)) + STR$(TM_fg%(3, 1, 0)), STR$(2) + STR$(1) + STR$(0) + STR$(0)
TM(3).kind = TM_KIND_ANSI: TM_pal_switch 3
check "back to ANSI: EGA", STR$(TM(3).palN) + " " + HEX$(TM_PAL(3, 1) AND &HFFFFFF), STR$(16) + " AA"

' --- PETSCII BG modes (R4-24): FREE / ONE / ECM are a view rule; TM02 keeps them
TM_on 2, 3, 1, 8, 8, TM_KIND_PETSCII
TM_put 2, 0, 0, 1, 1, 6, 0     ' A, white on blue
TM_put 2, 1, 0, 65, 1, 2, 0    ' a code past 63, on red
TM_put 2, 2, 0, 32, 1, 6, 0    ' a space on blue (blue: 2 cells, red: 1)
check "new layer: FREE, C=64 screen colours", STR$(TM(2).bgMode) + STR$(TM_scr_bg%(2, 0)) + STR$(TM_scr_bg%(2, 1)) + STR$(TM_scr_bg%(2, 2)) + STR$(TM_scr_bg%(2, 3)), STR$(TM_BG_FREE) + STR$(6) + STR$(1) + STR$(2) + STR$(3)
check "FREE: the cell as it is", TM_look_cell$(2, TM_cell$(2, 1, 0)), TM_cell$(2, 1, 0)
TM_bg_mode_set 2, TM_BG_ONE
check "into ONE: screen colour = the most used BG (blue, then red)", STR$(TM_scr_bg%(2, 0)) + STR$(TM_scr_bg%(2, 1)), STR$(6) + STR$(2)
check "ONE: every BG the screen's", STR$(ASC(TM_look_cell$(2, TM_cell$(2, 1, 0)), 3)), STR$(6)
TM_put_cell 2, 2, 0, TM_blank_cell$
check "ONE: an empty cell is a space on it", STR$(ASC(TM_look_cell$(2, TM_cell$(2, 2, 0)), 1)) + STR$(ASC(TM_look_cell$(2, TM_cell$(2, 2, 0)), 3)) + STR$(ASC(TM_look_cell$(2, TM_cell$(2, 2, 0)), 4)), STR$(32) + STR$(6) + STR$(0)
check "ONE: the cells are untouched", STR$(TM_bg%(2, 1, 0)) + STR$(TM_ch%(2, 1, 0)), STR$(2) + STR$(65)
TM(2).bgMode = TM_BG_ECM
check "ECM: a BG that is a screen colour shows", STR$(ASC(TM_look_cell$(2, TM_cell$(2, 1, 0)), 3)), STR$(2)
check "ECM: glyphs 0-63 only", STR$(ASC(TM_look_cell$(2, TM_cell$(2, 1, 0)), 1)), STR$(1)
check "ECM: the C=64 screen code = glyph + register", STR$(TM_c64_screen_code%(2, TM_cell$(2, 1, 0))), STR$(1 + 64)
TM_put 2, 2, 0, 2, 1, 7, 0     ' on yellow: no register
check "ECM: no register = BG 0", STR$(ASC(TM_look_cell$(2, TM_cell$(2, 2, 0)), 3)), STR$(6)
TM_bg_mode_set 2, TM_BG_FREE
check "back to FREE: nothing lost", STR$(TM_ch%(2, 1, 0)) + STR$(TM_bg%(2, 1, 0)) + STR$(TM_bg%(2, 2, 0)), STR$(65) + STR$(2) + STR$(7)
TM(2).kind = TM_KIND_ANSI: TM(2).bgMode = TM_BG_ONE
check "not PETSCII: modes do not apply", STR$(TM_bg_mode%(2)), STR$(TM_BG_FREE)
TM(2).kind = TM_KIND_PETSCII: TM(2).bgMode = TM_BG_ECM: TM_scr_bg_set 2, 3, 13
d = TM_serialize$(2)
check "TM02 tag", LEFT$(d, 4), "TM02"
q = TM_deserialize&(3, d, 1)
check "TM02 round trip: mode + screen colours", STR$(q > 0) + STR$(TM(3).bgMode) + STR$(TM_scr_bg%(3, 0)) + STR$(TM_scr_bg%(3, 3)), STR$(TRUE) + STR$(TM_BG_ECM) + STR$(6) + STR$(13)
b = "TM01" + MID$(d, 5, 20) + MID$(d, 31)
q = TM_deserialize&(3, b, 1)
check "a TM01 block still reads (FREE)", STR$(q = LEN(b) + 1) + STR$(TM(3).bgMode) + STR$(TM_ch%(3, 1, 0)), STR$(TRUE) + STR$(TM_BG_FREE) + STR$(65)

' --- half-blocks (R4-32): a cell as two pixels, Moebius's rules ---
DIM hu AS INTEGER, hd AS INTEGER
TM_on 4, 3, 2, 8, 16, TM_KIND_ANSI
TM_hb_get 4, 0, 0, hu, hd
check "hb: an empty cell is clear both halves", STR$(hu) + STR$(hd), STR$(TM_HB_CLEAR) + STR$(TM_HB_CLEAR)
check "hb: paint the top half", STR$(TM_hb_set%(4, 0, 0, 12)), STR$(TRUE)
check "hb: top only = 223 FG 12 on a clear BG", STR$(TM_ch%(4, 0, 0)) + STR$(TM_fg%(4, 0, 0)) + STR$(TM_flags%(4, 0, 0)), STR$(223) + STR$(12) + STR$(TM_F_CLEARBG)
check "hb: the same again changes nothing", STR$(TM_hb_set%(4, 0, 0, 12)), STR$(FALSE)
hu = TM_hb_set%(4, 0, 1, 1)
check "hb: + bottom blue = 223 bright red on blue", STR$(TM_ch%(4, 0, 0)) + STR$(TM_fg%(4, 0, 0)) + STR$(TM_bg%(4, 0, 0)) + STR$(TM_flags%(4, 0, 0)), STR$(223) + STR$(12) + STR$(1) + STR$(0)
TM_hb_get 4, 0, 0, hu, hd
check "hb: reads back 12 / 1", STR$(hu) + STR$(hd), STR$(12) + STR$(1)
hu = TM_hb_set%(4, 1, 0, 2): hu = TM_hb_set%(4, 1, 1, 14)
check "hb: a bright bottom goes in FG (220 yellow on green)", STR$(TM_ch%(4, 1, 0)) + STR$(TM_fg%(4, 1, 0)) + STR$(TM_bg%(4, 1, 0)), STR$(220) + STR$(14) + STR$(2)
hu = TM_hb_set%(4, 2, 0, 9): hu = TM_hb_set%(4, 2, 1, 14)
check "hb: two brights, no iCE: the bottom dimmed", STR$(TM_ch%(4, 2, 0)) + STR$(TM_fg%(4, 2, 0)) + STR$(TM_bg%(4, 2, 0)), STR$(223) + STR$(9) + STR$(6)
TM(4).ice = TRUE: hu = TM_hb_set%(4, 2, 1, 14)
check "hb: iCE: a bright BG", STR$(TM_ch%(4, 2, 0)) + STR$(TM_fg%(4, 2, 0)) + STR$(TM_bg%(4, 2, 0)), STR$(223) + STR$(9) + STR$(14)
TM(4).ice = FALSE
hu = TM_hb_set%(4, 0, 1, 12)
check "hb: both halves one colour = a full block", STR$(TM_ch%(4, 0, 0)) + STR$(TM_fg%(4, 0, 0)), STR$(219) + STR$(12)
hu = TM_hb_set%(4, 0, 0, TM_HB_CLEAR)
check "hb: top erased = 220 on a clear BG", STR$(TM_ch%(4, 0, 0)) + STR$(TM_fg%(4, 0, 0)) + STR$(TM_flags%(4, 0, 0)), STR$(220) + STR$(12) + STR$(TM_F_CLEARBG)
hu = TM_hb_set%(4, 0, 1, TM_HB_CLEAR)
check "hb: both erased = an empty cell", STR$(TM_flags%(4, 0, 0)), STR$(TM_F_EMPTY)
TM_put 4, 0, 1, 65, 7, 4, 0 ' an A, grey on red
hu = TM_hb_set%(4, 0, 2, 10)
check "hb: a glyph cell: the other half is its BG", STR$(TM_ch%(4, 0, 1)) + STR$(TM_fg%(4, 0, 1)) + STR$(TM_bg%(4, 0, 1)), STR$(223) + STR$(10) + STR$(4)
check "hb: off the grid does nothing", STR$(TM_hb_set%(4, 5, 0, 1)) + STR$(TM_hb_set%(4, 0, 4, 1)) + STR$(TM_hb_set%(4, 0, -1, 1)), STR$(FALSE) + STR$(FALSE) + STR$(FALSE)
TM_put 4, 1, 1, 32, 7, 3, 0 ' a space on cyan
TM_hb_get 4, 1, 1, hu, hd
check "hb: a space = its BG both halves", STR$(hu) + STR$(hd), STR$(3) + STR$(3)
TM_HB_G(4, TM_HB_UP) = 226: TM_HB_G(4, TM_HB_DN) = 98: TM_HB_G(4, TM_HB_FULL) = 160 ' (a C=64's screen codes)
hu = TM_hb_set%(4, 2, 2, 5) ' (cell 2, 1: its top)
check "hb: the slot's own glyphs (PETSCII)", STR$(TM_ch%(4, 2, 1)) + STR$(TM_fg%(4, 2, 1)), STR$(226) + STR$(5)

' --- layer composite (PLANS/ANSIMATION.md part 1): slot 1 over slot 2, into slot 1 ---
TM_on 1, 7, 1, 8, 16, TM_KIND_ANSI: TM_on 2, 7, 1, 8, 16, TM_KIND_ANSI
TM_put 2, 0, 0, 66, 7, 1, 0                    ' 0: top empty, B grey on blue below
TM_put 1, 1, 0, 65, 14, 0, TM_F_CLEARBG        ' 1: A yellow on a clear BG ...
TM_put 2, 1, 0, 32, 7, 4, 0                    '    ... over a space on red
TM_put 1, 2, 0, 65, 14, 2, 0: TM_put 2, 2, 0, 66, 7, 1, 0 ' 2: an opaque A over B
TM_put 1, 3, 0, 223, 12, 0, TM_F_CLEARBG       ' 3: upper half red ...
TM_put 2, 3, 0, 220, 2, 0, TM_F_CLEARBG        '    ... over lower half green
TM_put 1, 5, 0, 65, 14, 0, TM_F_CLEARBG        ' 5: A on a clear BG over nothing (4: both empty)
TM_put 2, 6, 0, 220, 3, 0, TM_F_CLEARBG        ' 6: top empty, a lower half alone below
TM_composite_into 1, MKI$(1) + MKI$(2)
check "composite: an empty cell falls through", STR$(TM_ch%(1, 0, 0)) + STR$(TM_fg%(1, 0, 0)) + STR$(TM_bg%(1, 0, 0)) + STR$(TM_flags%(1, 0, 0)), STR$(66) + STR$(7) + STR$(1) + STR$(0)
check "composite: a glyph on a clear BG takes the BG below", STR$(TM_ch%(1, 1, 0)) + STR$(TM_fg%(1, 1, 0)) + STR$(TM_bg%(1, 1, 0)) + STR$(TM_flags%(1, 1, 0)), STR$(65) + STR$(14) + STR$(4) + STR$(0)
check "composite: an opaque cell wins", STR$(TM_ch%(1, 2, 0)) + STR$(TM_bg%(1, 2, 0)), STR$(65) + STR$(2)
check "composite: half-blocks combine (upper red over lower green)", STR$(TM_ch%(1, 3, 0)) + STR$(TM_fg%(1, 3, 0)) + STR$(TM_bg%(1, 3, 0)) + STR$(TM_flags%(1, 3, 0)), STR$(223) + STR$(12) + STR$(2) + STR$(0)
check "composite: every layer empty = empty", STR$(TM_flags%(1, 4, 0)), STR$(TM_F_EMPTY)
check "composite: a clear BG over nothing stays clear", STR$(TM_ch%(1, 5, 0)) + STR$(TM_flags%(1, 5, 0)), STR$(65) + STR$(TM_F_CLEARBG)
check "composite: one layer's cell kept as it is", STR$(TM_ch%(1, 6, 0)) + STR$(TM_fg%(1, 6, 0)) + STR$(TM_flags%(1, 6, 0)), STR$(220) + STR$(3) + STR$(TM_F_CLEARBG)
TM_on 3, 7, 1, 8, 16, TM_KIND_ANSI
TM_put 3, 0, 0, 88, 15, 0, 0
TM_composite_into 3, MKI$(2)
check "composite: into a slot not in the stack (its own cells replaced)", STR$(TM_ch%(3, 0, 0)) + STR$(TM_ch%(3, 1, 0)), STR$(66) + STR$(32)
' a clear-BG glyph takes the colour that SHOWS below (a full block's FG; its BG byte is 0)
TM_on 3, 3, 1, 8, 16, TM_KIND_ANSI: TM_on 4, 3, 1, 8, 16, TM_KIND_ANSI ' (the unit's pool: 4 slots)
TM_put 3, 0, 0, 65, 14, 0, TM_F_CLEARBG: TM_put 4, 0, 0, 219, 4, 0, 0            ' 0: A over a red full block
TM_put 3, 1, 0, 65, 14, 0, TM_F_CLEARBG: TM_put 4, 1, 0, 220, 2, 0, TM_F_CLEARBG ' 1: A over a green lower half (clear above)
TM_put 3, 2, 0, 65, 14, 0, TM_F_CLEARBG: TM_put 4, 2, 0, 66, 5, 5, 0             ' 2: A over a B in its BG colour (a solid magenta cell)
TM_composite_into 3, MKI$(3) + MKI$(4)
check "composite: a clear-BG A over a red full block: on red (was black)", STR$(TM_ch%(3, 0, 0)) + STR$(TM_fg%(3, 0, 0)) + STR$(TM_bg%(3, 0, 0)) + STR$(TM_flags%(3, 0, 0)), STR$(65) + STR$(14) + STR$(4) + STR$(0)
check "composite: ... over a green lower half: on green", STR$(TM_bg%(3, 1, 0)) + STR$(TM_flags%(3, 1, 0)), STR$(2) + STR$(0)
check "composite: ... over a solid magenta cell: on magenta", STR$(TM_bg%(3, 2, 0)), STR$(5)
' Icy Draw's rule: the BG is the LOWER half's colour below; a clear lower half: on down
TM_on 3, 2, 1, 8, 16, TM_KIND_ANSI: TM_on 4, 2, 1, 8, 16, TM_KIND_ANSI: TM_on 2, 2, 1, 8, 16, TM_KIND_ANSI
TM_put 3, 0, 0, 176, 12, 0, TM_F_CLEARBG: TM_put 4, 0, 0, 223, 7, 0, TM_F_CLEARBG: TM_put 2, 0, 0, 32, 7, 1, 0 ' shade over an upper half (clear below) over blue
TM_put 3, 1, 0, 176, 12, 0, TM_F_CLEARBG: TM_put 4, 1, 0, 220, 7, 0, TM_F_CLEARBG ' shade over a grey lower half
check "composite cell: a shade over an upper half: the lower half shows - blue below (Icy)", TM_comp_cell$(3, MKI$(3) + MKI$(4) + MKI$(2), 0, 0), TM_make_cell$(176, 12, 1, 0)
check "composite cell: a shade over a lower half: its colour", TM_comp_cell$(3, MKI$(3) + MKI$(4) + MKI$(2), 1, 0), TM_make_cell$(176, 12, 7, 0)
check "composite cell: ... an upper half alone below: stays clear", TM_comp_cell$(3, MKI$(3) + MKI$(4), 0, 0), TM_make_cell$(176, 12, 0, TM_F_CLEARBG)
TM_off 2: TM_off 3: TM_off 4

' --- legal cells (Rick 2026-12-10: never an illegal export): no bright BG without iCE ---
TM_on 3, 2, 1, 8, 16, TM_KIND_ANSI
check "legal: a blank on bright red = a bright red full block", TM_legal_cell$(3, TM_make_cell$(32, 7, 12, 0)), TM_make_cell$(219, 12, 0, 0)
check "legal: a full block drops its BG", TM_legal_cell$(3, TM_make_cell$(219, 5, 9, 0)), TM_make_cell$(219, 5, 0, 0)
check "legal: an upper half on a bright BG = the lower half swapped", TM_legal_cell$(3, TM_make_cell$(223, 2, 12, 0)), TM_make_cell$(220, 12, 2, 0)
check "legal: a light shade on yellow = a dark shade swapped", TM_legal_cell$(3, TM_make_cell$(176, 1, 14, 0)), TM_make_cell$(178, 14, 1, 0)
check "legal: a medium shade swaps its colours", TM_legal_cell$(3, TM_make_cell$(177, 1, 14, 0)), TM_make_cell$(177, 14, 1, 0)
check "legal: a bright FG half block on a bright BG: the BG dims", TM_legal_cell$(3, TM_make_cell$(223, 10, 12, 0)), TM_make_cell$(223, 10, 4, 0)
check "legal: a glyph on a bright BG: the BG dims (as a screen shows it)", TM_legal_cell$(3, TM_make_cell$(65, 15, 12, 0)), TM_make_cell$(65, 15, 4, 0)
check "legal: a glyph in its BG colour = a full block", TM_legal_cell$(3, TM_make_cell$(65, 12, 12, 0)), TM_make_cell$(219, 12, 0, 0)
check "legal: a dark BG as it is", TM_legal_cell$(3, TM_make_cell$(65, 15, 4, 0)), TM_make_cell$(65, 15, 4, 0)
check "legal: a clear BG / empty cell as it is", TM_legal_cell$(3, TM_make_cell$(65, 15, 12, TM_F_CLEARBG)) + TM_legal_cell$(3, TM_blank_cell$), TM_make_cell$(65, 15, 12, TM_F_CLEARBG) + TM_blank_cell$
check "legal: a block of cells", TM_legal_block$(3, TM_make_cell$(32, 7, 12, 0) + TM_make_cell$(65, 15, 4, 0)), TM_make_cell$(219, 12, 0, 0) + TM_make_cell$(65, 15, 4, 0)
TM(3).ice = TRUE
check "legal: iCE: a bright BG is fine", TM_legal_cell$(3, TM_make_cell$(65, 15, 12, 0)), TM_make_cell$(65, 15, 12, 0)
TM_on 3, 2, 1, 8, 8, TM_KIND_PETSCII
check "legal: PETSCII: colours 8-15 are its own", TM_legal_cell$(3, TM_make_cell$(65, 15, 12, 0)), TM_make_cell$(65, 15, 12, 0)
TM_off 3

' --- blinking colours: a twin past the 16 (TM_BLINK_A), only ever an FG ---
DIM tw AS INTEGER
TM_on 3, 4, 1, 8, 16, TM_KIND_ANSI
tw = TM_twin%(3, 12)
check "blink: a twin is a colour past the 16", STR$(tw >= 16), STR$(TRUE)
check "blink: ... the same one again", STR$(TM_twin%(3, 12)) + STR$(TM_twin%(3, tw)), STR$(tw) + STR$(tw)
check "blink: ... its colour", STR$(TM_base%(3, tw)) + STR$(TM_16%(3, tw)), STR$(12) + STR$(12)
check "blink: ... looks the same", HEX$(TM_PAL(3, tw) AND &HFFFFFF), HEX$(TM_PAL(3, 12) AND &HFFFFFF)
check "blink: a colour looked up is never a twin", STR$(TM_color%(3, TM_PAL(3, 12))), STR$(12)
TM_PAL(3, 12) = &HFF102030~&: TM_blink_sync 3
check "blink: it follows its colour", HEX$(TM_PAL(3, tw) AND &HFFFFFF), "102030"
check "blink: an own colour has one too", STR$(TM_base%(3, TM_twin%(3, TM_color%(3, &HFF123456~&)))), STR$(TM_color%(3, &HFF123456~&))
check "blink: another layer's blinking colour blinks", STR$(TM_is_blink%(3, TM_like%(3, TM_PAL(3, tw)))), STR$(TRUE)
TM_put 3, 0, 0, 223, 2, tw, 0
check "blink: a twin as the BG: the cell blinks", TM_cell$(3, 0, 0), TM_make_cell$(223, TM_twin%(3, 2), 12, 0)
TM_put 3, 0, 0, 65, tw, 1, 0: TM_put 3, 1, 0, 66, 7, 4, 0: TM_put 3, 2, 0, 67, tw, 9, 0
check "blink: legal keeps it", TM_legal_cell$(3, TM_cell$(3, 0, 0)), TM_make_cell$(65, tw, 1, 0)
TM(3).ice = TRUE
check "blink: what the cells hold", STR$(TM_blink_mix%(3)), STR$(3)
check "blink: iCE on", STR$(TM_ice_cells%(3, TRUE)), STR$(TRUE)
check "blink: ... a blinking cell has a bright BG", TM_cell$(3, 0, 0), TM_make_cell$(65, 12, 9, 0)
check "blink: ... on a bright BG it still blinks", TM_cell$(3, 2, 0), TM_make_cell$(67, tw, 9, 0)
check "blink: iCE off", STR$(TM_ice_cells%(3, FALSE)), STR$(TRUE)
check "blink: ... it blinks again", TM_cell$(3, 0, 0), TM_make_cell$(65, tw, 1, 0)
check "blink: ... a plain cell as it was", TM_cell$(3, 1, 0), TM_make_cell$(66, 7, 4, 0)
TM_on 3, 2, 1, 8, 8, TM_KIND_PETSCII
check "blink: none on PETSCII", STR$(TM_twin%(3, 12)), STR$(12)
TM_off 3

' --- the text UI kit: shadow cells, drop shadows, frames ---
DIM i AS INTEGER, k AS INTEGER, n AS INTEGER, okAll AS INTEGER, prevN AS INTEGER, sh AS STRING, u AS STRING, w AS STRING, f AS STRING
TM_on 1, 10, 6, 8, 16, TM_KIND_ANSI: TM_on 2, 10, 6, 8, 16, TM_KIND_ANSI
sh = TM_shadow_cell$(1)
check "ui: the shadow = dark grey on black, a shadow cell", sh, TM_make_cell$(32, 8, 0, TM_F_SHADE)
check "ui: a shadow cell is not blank", STR$(TM_cell_blank%(sh)), STR$(FALSE)
TM_put 1, 0, 0, 65, 14, 1, 0
TM_shade 1, 0, 0, sh
check "ui: shade keeps the character, takes the colours", TM_cell$(1, 0, 0), TM_make_cell$(65, 8, 0, 0)
TM_shade 1, 1, 0, sh
check "ui: shade on an empty cell = a shadow cell", TM_cell$(1, 1, 0), sh
TM_put 2, 1, 0, 66, 15, 4, 0
check "ui: a shadow cell over a letter shows it dimmed", TM_comp_cell$(1, MKI$(1) + MKI$(2), 1, 0), TM_make_cell$(66, 8, 0, 0)
check "ui: ... over nothing, a blank", TM_comp_cell$(1, MKI$(1), 1, 0), TM_make_cell$(32, 8, 0, 0)
check "ui: a glyph on a clear BG over a shadow takes its black", TM_comp_cells$(1, MKI$(1) + MKI$(1) + MKI$(1), TM_make_cell$(67, 12, 5, TM_F_CLEARBG) + sh + TM_make_cell$(66, 15, 4, 0)), TM_make_cell$(67, 12, 0, 0)
check "ui: a half block over a shadowed full block", TM_comp_cells$(1, MKI$(1) + MKI$(1) + MKI$(1), TM_make_cell$(223, 12, 0, TM_F_CLEARBG) + sh + TM_make_cell$(219, 15, 0, 0)), TM_hb_cell$(1, 12, 8)
TM_clear 1
check "ui: a frame", STR$(TM_frame_rect%(1, 1, 1, 5, 3, 2, 15, 1, FALSE)), STR$(TRUE)
check "ui: ... its glyphs", codes$(TM_copy_rect$(1, 1, 1, 5, 3)), "201 205 205 205 187|186 32 32 32 186|200 205 205 205 188"
check "ui: ... its inside is the BG", TM_cell$(1, 2, 2), TM_make_cell$(32, 15, 1, 0)
check "ui: a frame needs 2 x 2", STR$(TM_frame_rect%(1, 1, 1, 1, 3, 2, 15, 1, FALSE)), STR$(FALSE)
TM_drop_shadow 1, 1, 1, 5, 3
u = ""
FOR k = 0 TO 5
    IF k THEN u = u + "|"
    FOR i = 0 TO 9: u = u + _IIF(TM_flags%(1, i, k) AND TM_F_SHADE, "s", _IIF(TM_flags%(1, i, k) AND TM_F_EMPTY, ".", "#")): NEXT i
NEXT k
check "ui: the drop shadow: 2 columns from the second row, a row below from the third column", u, "..........|.#####....|.#####ss..|.#####ss..|...sssss..|.........."
w = TM_copy_rect$(1, 1, 1, 7, 4)
TM_fill_rect 2, 0, 0, 9, 5, 88, 7, 2, 7
TM_paste_block 2, w, 2, 1, TM_BLEND_TRANSPARENT
check "ui: a window stamped: its shadow keeps what is there", TM_cell$(2, 7, 2) + TM_cell$(2, 2, 1), TM_make_cell$(88, 8, 0, 0) + TM_make_cell$(201, 15, 1, 0)
TM_fill_rect 2, 0, 0, 9, 5, 88, 7, 2, 7
u = TM_cell$(2, 8, 1) + TM_cell$(2, 2, 4)
TM_paste_block 2, w, 2, 1, TM_BLEND_OVER
check "ui: a block with a shadow stamped OVER: its empty corners leave what is there", TM_cell$(2, 8, 1) + TM_cell$(2, 2, 4), u
check "ui: a single colour stamp leaves the shadow's colours", TM_block_cell$(TM_block_tint$(w, 12, 5, FALSE), 5, 1), sh
b = TM_serialize$(1): q = TM_deserialize&(3, b, 1)
check "ui: shadow cells are saved", TM_CELLS(3), TM_CELLS(1)
TM_on 4, 10, 6, 8, 8, TM_KIND_PETSCII: TM(4).palN = 2
check "ui: a two colour palette has no shadow", TM_shadow_cell$(4), ""

' --- transitions ---
TM_fill_rect 2, 0, 0, 9, 5, 88, 7, 2, 7
TMFX_window 1, TM_CELLS(2), TM_CELLS(1), 10, 6
check "fx: the box = the window with its shadow", STR$(TMFX.c1) + STR$(TMFX.r1) + STR$(TMFX.c2) + STR$(TMFX.r2), STR$(1) + STR$(1) + STR$(7) + STR$(4)
f = TMFX_frame$(TMFX_EXPLODE, 0, 5, 6)
u = ""
FOR k = 0 TO 5
    IF k THEN u = u + "|"
    FOR i = 0 TO 9
        w = MID$(f, (k * 10 + i) * 4 + 1, 4)
        u = u + _IIF(ASC(w, 1) = 88, _IIF(ASC(w, 2) = 8, "s", "."), _IIF(ASC(w, 1) = 32, " ", "#"))
    NEXT i
NEXT k
check "fx: exploding: a smaller window, whole - its frame and its shadow", u, "..........|..###.....|..###ss...|....sss...|..........|.........."
okAll = TRUE
FOR i = 1 TO TMFX_N
    FOR k = 0 TO _MAX(0, TMFX_dirs%(i) - 1)
        IF TMFX_frame$(i, k, 0, 7) <> TM_CELLS(2) THEN okAll = FALSE: PRINT "    not the first screen at 0:"; i; k
        IF TMFX_frame$(i, k, 7, 7) <> TMFX_B THEN okAll = FALSE: PRINT "    not the second at n:"; i; k
        prevN = 0
        FOR n = 0 TO 7
            f = TMFX_frame$(i, k, n, 7)
            IF LEN(f) <> 240 THEN okAll = FALSE: PRINT "    length"; i; k; n
            IF diffs%(f, TM_CELLS(2)) < prevN _ANDALSO i <> TMFX_FADE _ANDALSO i <> TMFX_SLIDE THEN okAll = FALSE: PRINT "    went back"; i; k; n
            prevN = diffs%(f, TM_CELLS(2))
            IF LEFT$(f, 40) <> LEFT$(TM_CELLS(2), 40) THEN okAll = FALSE: PRINT "    outside the box"; i; k; n
        NEXT n
    NEXT k
NEXT i
check "fx: every style: the first screen at 0, the second at n, only the box changes", STR$(okAll), STR$(TRUE)
f = TMFX_frame$(TMFX_FADE, 0, 3, 6)
check "fx: a fade is black half way", MID$(f, (2 * 10 + 2) * 4 + 1, 4), TM_make_cell$(32, 0, 0, 0)
check "fx: ... and leaves cells the window has not", MID$(f, 41, 4), TM_make_cell$(88, 7, 2, 0)
check "fx: white a step down is grey, two dark grey", STR$(TMFX_DK(1, 15)) + STR$(TMFX_DK(2, 15)) + STR$(TMFX_DK(3, 15)), STR$(7) + STR$(8) + STR$(0)
u = TM_fill_cells$(TM_make_cell$(65, 7, 0, 0), 20): w = u: MID$(w, 5, 4) = TM_blank_cell$: MID$(w, 45, 4) = TM_make_cell$(66, 7, 0, 0)
TMFX_screens 1, u, w, 10, 2
check "fx: screens: the box round what differs, an empty cell is a blank", STR$(TMFX.c1) + STR$(TMFX.r1) + STR$(TMFX.c2) + STR$(TMFX.r2) + MID$(TMFX_B, 5, 4), STR$(1) + STR$(0) + STR$(1) + STR$(1) + TM_make_cell$(32, 7, 0, 0)
check "fx: styles by name", STR$(TMFX_style_of%("implode")) + STR$(TMFX_style_of%("Fade")) + STR$(TMFX_style_of%("x")) + STR$(TMFX_dir_of%("up")), STR$(1) + STR$(5) + STR$(-1) + STR$(3)

' --- colours past the 16 (ANSI) ---
TM_on 1, 4, 1, 8, 16, TM_KIND_ANSI
check "color: one of the 16", STR$(TM_color%(1, _RGB32(170, 0, 0))) + STR$(TM(1).palN), STR$(4) + STR$(16)
q = TM_color%(1, _RGB32(255, 135, 0))
check "color: a new one takes 16, asked again it is 16", STR$(TM_color%(1, _RGB32(255, 135, 0))) + STR$(TM_color%(1, _RGB32(255, 135, 0))) + STR$(TM(1).palN), STR$(16) + STR$(16) + STR$(17)
check "color: nearest adds none", STR$(TM_nearest%(1, _RGB32(250, 130, 0))) + STR$(TM(1).palN), STR$(16) + STR$(17)
check "color: of the 16 only", STR$(TM_16%(1, 16)) + STR$(TM_16%(1, 9)), STR$(6) + STR$(9)
check "color: unused, saved as ever", STR$(INSTR(TM_serialize$(1), "TMXP")) + STR$(CVI(MID$(TM_serialize$(1), 19, 2))), STR$(0) + STR$(16)
TM_put 1, 0, 0, 65, 7, 16, 0: TM_put 1, 1, 0, 32, 16, 9, 0
check "color: a BG past 16 needs no ice", TM_legal_cell$(1, TM_cell$(1, 0, 0)), TM_cell$(1, 0, 0)
b = TM_serialize$(1): TM_on 2, 1, 1, 8, 16, TM_KIND_ASCII: q = TM_deserialize&(2, b, 1)
check "color: saved and read", STR$(q) + HEX$(TM_PAL(2, 16)) + STR$(TM(2).palN) + TM_CELLS(2), STR$(LEN(b) + 1) + "FFFF8700" + STR$(17) + TM_CELLS(1)
FOR q = 1 TO 239: b = STR$(TM_color%(1, _RGB32(q, 1, 1))): NEXT q
check "color: 256", STR$(TM(1).palN), STR$(256)
q = TM_color%(1, _RGB32(3, 200, 77)): b = STR$(TM_color%(1, _RGB32(3, 200, 78)))
check "color: full: a free place each, never the used one", STR$(q <> VAL(b)) + STR$(q <> 16 _ANDALSO VAL(b) <> 16) + HEX$(TM_PAL(1, 16)), STR$(TRUE) + STR$(TRUE) + "FFFF8700"
TM_on 2, 1, 1, 8, 16, TM_KIND_ASCII
check "color: ASCII has the 16", STR$(TM_color%(2, _RGB32(255, 135, 0))) + STR$(TM(2).palN), STR$(6) + STR$(16)

PRINT "textmode-unit:"; PASSES; "passed,"; FAILS; "failed"
IF FAILS THEN SYSTEM 1
SYSTEM 0

SUB check (label AS STRING, got AS STRING, want AS STRING)
    IF got = want THEN
        PASSES = PASSES + 1
    ELSE
        FAILS = FAILS + 1
        PRINT "FAIL "; label; ": got ["; got; "] want ["; want; "]"
    END IF
END SUB

''
' Letters A, B, C ... across the grid, row by row: FG = col, BG = row.
SUB fill_abc (slot AS INTEGER)
    DIM c AS INTEGER, r AS INTEGER
    FOR r = 0 TO TM(slot).rows - 1
        FOR c = 0 TO TM(slot).cols - 1
            TM_put slot, c, r, 65 + r * TM(slot).cols + c, c, r, 0
        NEXT c
    NEXT r
END SUB

''
' The grid as "row|row": blank cells ".", char 178 "#".
FUNCTION rowsof$ (slot AS INTEGER)
    DIM c AS INTEGER, r AS INTEGER, t AS STRING
    FOR r = 0 TO TM(slot).rows - 1
        IF r THEN t = t + "|"
        FOR c = 0 TO TM(slot).cols - 1
            t = t + glyph$(TM_cell$(slot, c, r))
        NEXT c
    NEXT r
    rowsof$ = t
END FUNCTION

FUNCTION blockrows$ (blk AS STRING)
    DIM c AS INTEGER, r AS INTEGER, t AS STRING
    FOR r = 0 TO TM_block_h%(blk) - 1
        IF r THEN t = t + "|"
        FOR c = 0 TO TM_block_w%(blk) - 1
            t = t + glyph$(TM_block_cell$(blk, c, r))
        NEXT c
    NEXT r
    blockrows$ = t
END FUNCTION

FUNCTION glyph$ (cell AS STRING)
    IF TM_cell_blank%(cell) THEN glyph$ = ".": EXIT FUNCTION
    IF ASC(cell, 1) = 178 THEN glyph$ = "#": EXIT FUNCTION
    glyph$ = LEFT$(cell, 1)
END FUNCTION

''
' A block's char codes, "c c c|c c c".
FUNCTION codes$ (blk AS STRING)
    DIM c AS INTEGER, r AS INTEGER, t AS STRING
    FOR r = 0 TO TM_block_h%(blk) - 1
        IF r THEN t = t + "|"
        FOR c = 0 TO TM_block_w%(blk) - 1
            IF c THEN t = t + " "
            t = t + _TRIM$(STR$(ASC(TM_block_cell$(blk, c, r), 1)))
        NEXT c
    NEXT r
    codes$ = t
END FUNCTION

''
' How many cells of a and b differ.
FUNCTION diffs% (a AS STRING, b AS STRING)
    DIM p AS LONG, m AS INTEGER
    FOR p = 1 TO LEN(a) STEP 4
        IF MID$(a, p, 4) <> MID$(b, p, 4) THEN m = m + 1
    NEXT p
    diffs% = m
END FUNCTION

'$INCLUDE:'../../TOOLS/TEXTMODE.BM'
'$INCLUDE:'../../TOOLS/TEXTMODE-FX.BM'
