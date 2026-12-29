$INCLUDEONCE
' =============================================================================
' TOOLS/TM-BIG.BI - big letters (TBIG_): with BIG on, a key types a letter of a small bitmap font (8 x 8:
' C=64, PC, Amiga ...) made of blocks. On a PETSCII layer quarter blocks, 2 x 2 px a cell: 4 x 4 cells a
' letter; on a teletext page sixels, 2 x 3 px a cell: 4 x 3 cells. PETSCII has all sixteen quarter
' patterns (half of them the reverse ones); which character is which is read from the layer's own font.
' PETSCII only: ANSI and ASCII have TheDraw's fonts, which stay with CP437 cells.
' The letters go where TheDraw's go (TM_tdfl_*): Backspace takes a whole one away, Left / Right step them.
' =============================================================================
CONST TBIG_ACT_ON = 2070     ' BIG on / off
CONST TBIG_ACT_COLORS = 2071 ' one color, or FG on top and BG below
CONST TBIG_ACT_FONT = 2072   ' which letters (a menu)

TYPE TBIG_OBJ
    on1   AS INTEGER ' BIG is on (not kept: DRAW starts with plain typing)
    w     AS INTEGER ' the letters read last: px of one
    h     AS INTEGER
    pet   AS INTEGER ' TRUE: they are in the C=64's order, not in the PC's
    menuX AS INTEGER ' where the font menu opens (viewport px)
    menuY AS INTEGER
END TYPE
DIM SHARED TBIG AS TBIG_OBJ
DIM SHARED TBIG_KEY AS STRING, TBIG_BITS AS STRING ' the font they are of; 256 glyphs, a byte a px (TM_atlas%)
DIM SHARED TBIG_QKEY AS STRING, TBIG_Q(0 TO 15) AS INTEGER ' the layer's font; its character for each pattern (1 top left, 2 top right, 4, 8 below), -1 = none
