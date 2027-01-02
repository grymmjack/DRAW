''
' DRAW - TOOLS/TEXTMODE-EDIT.BI
' =============================================================================
' TEXTMODE ART glue: rendering the cell grid (TOOLS/TEXTMODE) into the layer,
' the cursor, and (later items) the editing keys, blocks and stamp.
' PLANS/TEXTMODE-ART.md.
'
' Rendering: each TEXTMODE slot keeps its own image of the grid, TM_IMG(slot),
' cols * cellW x rows * cellH. An edit redraws only the cells it touched into
' that image (TM_changed); TEXT_LAYER_render then copies it into the layer -
' so typing never re-renders the whole screen. Glyphs come from a 1-byte-per-
' pixel atlas per font (TM_ATLAS_*), built once.
' =============================================================================
$INCLUDEONCE

CONST TM_ATLAS_N = 6 ' fonts kept as atlases at once

DIM SHARED TM_ATLAS_FONT(1 TO TM_ATLAS_N) AS INTEGER ' FONT_LIST index (-1 = unused)
DIM SHARED TM_ATLAS_PATH(1 TO TM_ATLAS_N) AS STRING ' ...and its name + path: a rescan (a font import) re-sorts the list
DIM SHARED TM_ATLAS_W(1 TO TM_ATLAS_N) AS INTEGER
DIM SHARED TM_ATLAS_H(1 TO TM_ATLAS_N) AS INTEGER
DIM SHARED TM_ATLAS_BITS(1 TO TM_ATLAS_N) AS STRING ' 256 glyphs * h * w bytes, CHR$(1) = ink
DIM SHARED TM_ATLAS_NEXT AS INTEGER                ' next slot to reuse (round robin)
' A PETSCII layer's flips / turns, from its own font (TM_font_maps): TM_FMAP(op, c) =
' the code that shows c mirrored left-right (op 1), top-bottom (2) or turned a
' quarter clockwise (3). TM_FMAP_KEY = the font (+ ECM) they were built for.
DIM SHARED TM_FMAP(1 TO 3, 0 TO 255) AS INTEGER
DIM SHARED TM_FMAP_KEY AS STRING

DIM SHARED TM_IMG(1 TO TM_POOL) AS LONG     ' the grid as pixels (0 = not built)
DIM SHARED TM_IMG_OK(1 TO TM_POOL) AS INTEGER ' FALSE: rebuild it all before the next copy
' The visible TEXTMODE layers under each one on its grid (TM_stack_follow, once
' a frame): MKI$ slots, the nearest first. A cell with a clear part is drawn as
' the stack shows it - one legal cell (TM_comp_cell$), what EXPORT writes.
DIM SHARED TM_BELOW(1 TO TM_POOL) AS STRING
DIM SHARED TM_STACK_SIG AS STRING  ' the layers TM_BELOW was made from
DIM SHARED TM_STACK_N AS INTEGER   ' slots with a TM_BELOW (0: no stack, nothing to do)

' The TEXTMODE choices on the Text bar (GUI/TEXTMODE-BAR) when no TEXTMODE
' layer is being edited - what the next one is made with. While one is being
' edited the bar shows and changes that layer's own settings.
CONST TM_CANVAS_80X25 = 0
CONST TM_CANVAS_80X50 = 1
CONST TM_CANVAS_40X25 = 2
CONST TM_CANVAS_CUSTOM = 3 ' [CANVAS...]: any COLUMNS X ROWS (TMS.cols / .rows) - XBIN and the like (Rick 2026-12-07)
CONST TM_FONTSEL_16 = 0      ' QB64's _FONT 16 (8x16)
CONST TM_FONTSEL_8 = 1       ' QB64's _FONT 8 (8x8)
CONST TM_FONTSEL_PETSCII = 2 ' PETSCII unshifted 8x8 (the PET's own with the PET palette)
CONST TM_FONTSEL_ATASCII = 3 ' the 8-bit Ataris' own
CONST TM_FONTSEL_ST8 = 4, TM_FONTSEL_ST16 = 5, TM_FONTSEL_N = 6 ' the Atari ST's 8x8 and 8x16 (VT-52)
CONST TM_FONTSEL_OTHER = -1  ' another fixed-cell font, picked off the Text bar's font list (TMS_FONT)

' actions (GUI/COMMAND.BM: CASE 2800 TO 2829 -> TM_action)
CONST TM_ACT_TOGGLE = 2800
CONST TM_ACT_KIND = 2801   ' 2801-2803: ASCII / ANSI / PETSCII (TM_ACT_KIND + TM_KIND_*)
CONST TM_ACT_CANVAS = 2804 ' 2804-2806: 80X25 / 80X50 / 40X25 (+ TM_CANVAS_*)
CONST TM_ACT_FONT = 2807   ' 2807-2809: _FONT 16 / _FONT 8 / PETSCII (+ TM_FONTSEL_*)
CONST TM_ACT_IMPORT = 2810
CONST TM_ACT_EXPORT = 2811
CONST TM_ACT_ICE = 2812
CONST TM_ACT_NINE = 2813
CONST TM_ACT_SAUCE = 2814
CONST TM_ACT_EDITOR = 2815 ' [EDITOR...]: the layer in an external editor (TOOLS/TEXTMODE-IO)
CONST TM_ACT_SETTINGS = 2816 ' Settings, its TEXTMODE tab
CONST TM_ACT_CANVAS_SIZE = 2817 ' [CANVAS...]: any COLUMNS X ROWS
CONST TM_ACT_BGMODE = 2818 ' 2818-2820: PETSCII BG FREE / ONE / ECM (+ TM_BG_*)
CONST TM_ACT_SCREEN = 2821 ' [SCREEN...]: the PETSCII screen colours ($D021-$D024)
CONST TM_ACT_FKEYS = 2822 ' [FKEYS...]: the F-key character sets (GUI/TEXTMODE-FKEYS)
CONST TM_ACT_ORDER = 2825 ' 2825-2826: the PETSCII colours' order C64 / EGA (CFG.TEXTMODE_PETSCII_ORDER, TM_ord_*; 2825-2826 checked free 2026-12-13)
CONST TM_ACT_NEW_LAYER = 2823 ' Layer > NEW TEXTMODE LAYER: an empty one on the same grid, above the current layer (TM_add_layer%)
CONST TM_ACT_BLINK = 2827 ' [BLINK]
CONST TM_ACT_BLINKING = 2828 ' View > BLINKING (TOOLS/TM-BLINK)

TYPE TM_SET_OBJ
    want    AS INTEGER ' TEXTMODE is on: the Text tool makes / edits TEXTMODE layers
    kind    AS INTEGER ' TM_KIND_*
    canvas  AS INTEGER ' TM_CANVAS_*
    cols    AS INTEGER ' TM_CANVAS_CUSTOM's size
    rows    AS INTEGER
    fontSel AS INTEGER ' TM_FONTSEL_*
    ice     AS INTEGER
    nineCol AS INTEGER
    blink   AS INTEGER ' BLINK is down: what is typed and painted blinks (ANSI, UNICODE)
    bgMode  AS INTEGER ' a new PETSCII layer's TM_BG_* (CFG.TEXTMODE_PETSCII_BG_MODE)
END TYPE
DIM SHARED TMS AS TM_SET_OBJ
TMS.kind = TM_KIND_ANSI
DIM SHARED TMS_FONT AS STRING     ' TM_FONTSEL_OTHER's font (a FONT_LIST name)
DIM SHARED TM_FONT_SYNC AS INTEGER ' TRUE while TEXTMODE sets the Text bar's font list itself
DIM SHARED TM_FONT_SEEN AS STRING  ' the TEXTMODE font the Text bar's font list last followed (TM_font_follow)
' PETSCII on the Text bar's font list (Rick 2026-12-07): Style's C=64 TrueType font at 8 px, its
' PETSCII screen codes at U+EE00 (unshifted) / U+EF00 (shifted) - the character map's first
' Unicode page. The layer itself still draws with the PETSCII bitmap fonts.
CONST TM_PETSCII_TTF = "C64 Pro v1.0 STYLE"
CONST TM_PETSCII_TTF_SIZE = 8

' One global undo step per editing session (HISTORY_KIND_TEXTMODE): the
' layer and its grid when the editing began (TM_content$, the cursor left out).
DIM SHARED TM_SESSION_ID AS LONG
' The TheDraw letters typed in a run (TM_tdf_type%; Rick 2026-12-07): Backspace at
' the last one's end takes it away (its covered cells back - letters overlap), Left /
' Right step letter to letter. Kept while the letters are untouched (TM_TDFL_OVER).
CONST TM_TDFL_MAX = 256
DIM SHARED TM_TDFL_N AS INTEGER
DIM SHARED TM_TDFL_S(1 TO TM_TDFL_MAX) AS INTEGER     ' the slot
DIM SHARED TM_TDFL_C(1 TO TM_TDFL_MAX) AS INTEGER     ' its top left cell
DIM SHARED TM_TDFL_R(1 TO TM_TDFL_MAX) AS INTEGER
DIM SHARED TM_TDFL_ADV(1 TO TM_TDFL_MAX) AS INTEGER   ' the cursor's step past it
DIM SHARED TM_TDFL_UNDER(1 TO TM_TDFL_MAX) AS STRING  ' the cells it covered (a block; "" a space)
DIM SHARED TM_TDFL_OVER(1 TO TM_TDFL_MAX) AS STRING   ' its cells as laid
' TEXTMODE's keys (R4-67, Rick 2026-12-08: "make all the textmode controls rebindable
' in the customize controls"): key slot n = action TM_KEY_BASE + n, a QUERIED bind in
' the registry (INPUT_BINDS .queried, category CAT_TEXTMODE; TM_register_keys) - the
' editing loop asks TM_hot%(n) whether its live key is down. 0-3 rows / columns,
' 4-7 FG / BG steps, 8-15 BG 0-7, 16-23 FG 0-7, 24 pick, 25 flip X / swap, 26 block,
' 27 select all, 28 copy, 29 paste, 30 cut, 31 fill, 32-43 F-key sets, 44 paste as
' stamp, 45 stamp, 46 flip Y, 47 rotate, 48 erase, 49 save, 50 save as, 51 export
' selection, 52 undo, 53 redo, 54-65 type F1-F12, 66 stamp colours MULTI / SINGLE,
' 67 drop shadow, 68 dim, 69 gradient (Alt+G, TOOLS/TM-GRAD-RUN).
CONST TM_KEY_BASE = 2840
CONST TM_KEYS = 70
DIM SHARED TM_KB(0 TO TM_KEYS - 1, 0 TO 2) AS INTEGER ' each slot's binds (INPUT_BINDS indexes, 0 = none) - TM_keys_index
DIM SHARED TM_KB_GEN AS LONG, TM_KB_N AS INTEGER, TM_KB_ALT AS INTEGER
' held keys with repeat (TM_rep%) / edges (TM_edge%), by key slot: down last frame,
' when it last fired, the wait
DIM SHARED TM_REP_WAS(0 TO TM_KEYS - 1) AS INTEGER
' F-keys that just picked a set (Alt+F<n>): F<n> types nothing until it is let go -
' Alt often comes up a frame before the F-key, and that frame saw a bare F<n>.
DIM SHARED TM_FK_EAT(0 TO 11) AS INTEGER
DIM SHARED TM_REP_T(0 TO TM_KEYS - 1) AS DOUBLE
DIM SHARED TM_REP_D(0 TO TM_KEYS - 1) AS DOUBLE
TM_KB_N = -1: TM_KB_ALT = -2

' F1-F12 character sets: twelve, 0-11 (shown as SET 1-12), edited in the FKEYS
' dialog (GUI/TEXTMODE-FKEYS) and kept in CFG.TEXTMODE_FKEYS ("" = the defaults:
' PabloDraw's DefaultCharacterSets 0-11, Source/Pablo/Formats/Character/
' CharacterDocumentInfo.cs - Icy Draw's too). Set 16 = the char map row
' (CFG.TEXTMODE_FKEY_ROW onwards). CFG.TEXTMODE_FKEY_SET picks one.
CONST TM_FKEY_SETS = 12
CONST TM_FKEY_ROWSET = 16

' The block (one at a time, on the layer being edited): marked from an anchor
' cell to a far cell. MARKING: moving the cursor moves the far corner (Alt+B,
' Shift+arrows, a mouse drag); MARKED: fixed, the cursor moves on its own.
CONST TM_SEL_NONE = 0
CONST TM_SEL_MARKING = 1
CONST TM_SEL_MARKED = 2
TYPE TM_SEL_OBJ
    state   AS INTEGER ' TM_SEL_*
    ac      AS INTEGER ' anchor cell
    ar      AS INTEGER
    fc      AS INTEGER ' far cell
    fr      AS INTEGER
    byShift AS INTEGER ' MARKING by Shift+arrows: a plain arrow ends it
    byMouse AS INTEGER ' MARKING by a mouse drag: letting go ends it
    drag    AS INTEGER ' the mouse is down on the grid: 1 marking, 2 moving the float, 3 stamping
    pc      AS INTEGER ' the cell it went down on
    pr      AS INTEGER
END TYPE
DIM SHARED TMSEL AS TM_SEL_OBJ

' A float: the block lifted off the grid and being moved (arrows / a mouse
' drag on a marked block, Ctrl+V, Ctrl+Alt+V). The grid always shows it in
' place - base is the grid without it, put back under each move - so moving
' never eats the cells it passes over. Put down by Enter / Esc / a click
' elsewhere / typing; one undo step from the lift.
TYPE TM_FLOAT_OBJ
    active AS INTEGER
    c      AS INTEGER ' its top left cell (may hang off the grid)
    r      AS INTEGER
    blend  AS INTEGER ' TM_BLEND_*
    stamp  AS INTEGER ' stamp mode (T13): Space stamps a copy, Enter / Esc done
    dc0    AS INTEGER ' where a mouse drag of it began (its c, r then)
    dr0    AS INTEGER
    ' stamp mode with the mouse (R4-34, Rick 2026-12-07: "let the mouse paint with
    ' the stamp like a custom brush"): the float follows the pointer (centred on
    ' its cell), a click stamps, a drag stamps at every cell it enters
    hc     AS INTEGER ' the pointer's cell at the last follow (-1: none yet)
    hr     AS INTEGER
    mouse  AS INTEGER ' the mouse stamped with this float (Enter then ends it like Esc)
    slot   AS INTEGER ' the TEXTMODE slot it floats on (TM_float_drop takes a stamp float off it)
END TYPE
DIM SHARED TMFLT AS TM_FLOAT_OBJ

' The right-click menu while editing (TM_menu_build / _do; the DOCK menu shows it,
' Rick 2026-12-07): two variants, with a block / float and without.
DIM SHARED TM_NEW_LAYER AS INTEGER ' TRUE while TM_new_defaults sets a new layer's colours (no undo step for them)
DIM SHARED TM_INSERT_MODE AS INTEGER ' Insert key: TRUE types in INSERT mode (the row moves right), FALSE OVERTYPE (R4-25)
DIM SHARED TM_MENU_NEXT AS INTEGER ' set before DOCK_menu_open: the next menu is TEXTMODE's
CONST TMM_ROW_INS = 1, TMM_ROW_DEL = 2, TMM_COL_INS = 3, TMM_COL_DEL = 4
CONST TMM_ALL = 5, TMM_DESEL = 6, TMM_BLOCK = 7, TMM_MOVE = 8
CONST TMM_COPY = 9, TMM_CUT = 10, TMM_PASTE = 11, TMM_PASTE_STAMP = 12
CONST TMM_FILL = 13, TMM_ERASE = 14, TMM_STAMP = 15, TMM_ROT = 16, TMM_FLIPX = 17, TMM_FLIPY = 18
CONST TMM_BL_T = 19, TMM_BL_O = 20, TMM_BL_U = 21
CONST TMM_FG_PREV = 22, TMM_FG_NEXT = 23, TMM_BG_PREV = 24, TMM_BG_NEXT = 25, TMM_PICK = 26, TMM_SWAP = 27
CONST TMM_TDF = 28
CONST TMM_SHADOW = 31, TMM_DIM = 32, TMM_FRAME = 33 ' the text UI kit: a drop shadow, colours dimmed, a frame (+ its style - 1: 33-38)
CONST TMM_STAMP_MULTI = 29, TMM_STAMP_SINGLE = 30 ' stamps in the block's own colours / DRAW's FG + BG (BLK-3)
DIM SHARED TMFLT_BLK AS STRING  ' the lifted block (TM_block_make$)
DIM SHARED TMFLT_BASE AS STRING ' the grid's cells without it
DIM SHARED TMFLT_TINT AS STRING ' the colours a SINGLE COLOR stamp float was placed in (TM_stamp_tint$; "" = its own)
DIM SHARED TM_CLIP AS STRING    ' Ctrl+C / Ctrl+X: the copied block
DIM SHARED TM_CLIP_TEXT AS STRING ' ...and the text put on the OS clipboard with it
DIM SHARED TM_FKEYS(0 TO TM_FKEY_SETS - 1, 1 TO 12) AS INTEGER     ' the sets in use
DIM SHARED TM_FKEYS_DEF(0 TO TM_FKEY_SETS - 1, 1 TO 12) AS INTEGER ' ...and the defaults (RESET)
' A PETSCII layer types screen codes, so it has sets of its own (Rick 2026-12-13):
' Whose sets TM_FKEYS / TM_FKEYS_DEF / CFG.TEXTMODE_FKEY_SET hold: 0 CP437's, 1 PETSCII's, 2 ATASCII's
' (TM_fkeys_follow swaps them); TM_FKEY_SET_OTHER keeps CP437's set meanwhile.
DIM SHARED TM_FKEYS_TAB AS INTEGER
DIM SHARED TM_FKEY_SET_OTHER AS INTEGER
DIM SHARED TM_SESSION_BEFORE AS STRING

TM_atlas_reset
TM_fkeys_init
