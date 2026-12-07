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

DIM SHARED TM_IMG(1 TO TM_POOL) AS LONG     ' the grid as pixels (0 = not built)
DIM SHARED TM_IMG_OK(1 TO TM_POOL) AS INTEGER ' FALSE: rebuild it all before the next copy

' The TEXTMODE choices on the Text bar (GUI/TEXTMODE-BAR) when no TEXTMODE
' layer is being edited - what the next one is made with. While one is being
' edited the bar shows and changes that layer's own settings.
CONST TM_CANVAS_80X25 = 0
CONST TM_CANVAS_80X50 = 1
CONST TM_CANVAS_40X25 = 2
CONST TM_FONTSEL_16 = 0      ' QB64's _FONT 16 (8x16)
CONST TM_FONTSEL_8 = 1       ' QB64's _FONT 8 (8x8)
CONST TM_FONTSEL_PETSCII = 2 ' PETSCII unshifted 8x8 (the PET's own with the PET palette)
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

TYPE TM_SET_OBJ
    want    AS INTEGER ' TEXTMODE is on: the Text tool makes / edits TEXTMODE layers
    kind    AS INTEGER ' TM_KIND_*
    canvas  AS INTEGER ' TM_CANVAS_*
    fontSel AS INTEGER ' TM_FONTSEL_*
    ice     AS INTEGER
    nineCol AS INTEGER
END TYPE
DIM SHARED TMS AS TM_SET_OBJ
TMS.kind = TM_KIND_ANSI
DIM SHARED TMS_FONT AS STRING     ' TM_FONTSEL_OTHER's font (a FONT_LIST name)
DIM SHARED TM_FONT_SYNC AS INTEGER ' TRUE while TEXTMODE sets the Text bar's font list itself
' PETSCII on the Text bar's font list (Rick 2026-12-07): Style's C=64 TrueType font at 8 px, its
' PETSCII screen codes at U+EE00 (unshifted) / U+EF00 (shifted) - the character map's first
' Unicode page. The layer itself still draws with the PETSCII bitmap fonts.
CONST TM_PETSCII_TTF = "C64 Pro v1.0 STYLE"
CONST TM_PETSCII_TTF_SIZE = 8

' One global undo step per editing session (HISTORY_KIND_TEXTMODE): the
' layer and its grid when the editing began (TM_content$, the cursor left out).
DIM SHARED TM_SESSION_ID AS LONG
' held keys with repeat (TM_rep%): down last frame, when it last fired, the wait
DIM SHARED TM_REP_WAS(0 TO 63) AS INTEGER
DIM SHARED TM_REP_T(0 TO 63) AS DOUBLE
DIM SHARED TM_REP_D(0 TO 63) AS DOUBLE

' F1-F12 character sets: PabloDraw's sixteen (Source/Pablo/Formats/Character/
' CharacterDocumentInfo.cs DefaultCharacterSets), set 16 = the char map row
' (CFG.TEXTMODE_FKEY_ROW onwards). CFG.TEXTMODE_FKEY_SET picks one.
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
    drag    AS INTEGER ' the mouse is down on the grid: 1 marking, 2 moving the float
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
END TYPE
DIM SHARED TMFLT AS TM_FLOAT_OBJ
DIM SHARED TMFLT_BLK AS STRING  ' the lifted block (TM_block_make$)
DIM SHARED TMFLT_BASE AS STRING ' the grid's cells without it
DIM SHARED TM_CLIP AS STRING    ' Ctrl+C / Ctrl+X: the copied block
DIM SHARED TM_CLIP_TEXT AS STRING ' ...and the text put on the OS clipboard with it
DIM SHARED TM_FKEYS(0 TO 15, 1 TO 12) AS INTEGER
DIM SHARED TM_SESSION_BEFORE AS STRING

TM_atlas_reset
TM_fkeys_init
