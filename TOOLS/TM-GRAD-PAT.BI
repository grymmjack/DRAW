''
' DRAW - TOOLS/TM-GRAD-PAT.BI
' =============================================================================
' TEXTMODE patterns (`TGRP_`, PLANS/TEXTMODE-GRADIENTS.md): one block - a block
' bin's (right-click > USE AS PATTERN) or the marked one - tiled over a region, one
' pattern a kind. The tile math is the core's (TGR_tile). The gradient's RECOLOR
' mode takes its characters from here (no pattern: the art's own).
' Settings: CFG.TEXTMODE_PATTERN (KEY=VALUE,...). The pattern itself:
' <data>/TEXTMODE-GRADIENTS/<KIND>.pattern (a TM_copy_rect$ block).
'
$INCLUDEONCE

CONST TGRP_ACT_PICK = 3454   ' + MARKED: the lifted / marked block is the pattern
CONST TGRP_ACT_TILE = 3455   ' TILE: over the marked block, else the grid
CONST TGRP_ACT_ANCHOR = 3456 ' 3456-3457: the canvas' corner / the region's
CONST TGRP_ACT_STAG = 3458   ' 3458-3460: NONE / BRICK / HALF-DROP (+ TGR_STAG_*)
CONST TGRP_ACT_MIRX = 3461
CONST TGRP_ACT_MIRY = 3462
CONST TGRP_ACT_CLEAR = 3463  ' the block's empty cells let the grid show
CONST TGRP_ACT_XDN = 3464
CONST TGRP_ACT_XUP = 3465
CONST TGRP_ACT_YDN = 3466
CONST TGRP_ACT_YUP = 3467
CONST TGRP_ACT_NONE = 3468   ' no pattern

TYPE TGRP_OBJ
    kind   AS INTEGER ' the kind whose pattern is loaded (-1: none)
    anchor AS INTEGER ' 0 the canvas' corner, 1 the region's
    offX   AS INTEGER
    offY   AS INTEGER
    stag   AS INTEGER ' TGR_STAG_*
    mirX   AS INTEGER
    mirY   AS INTEGER
    clr    AS INTEGER ' empty cells are see-through
    seen   AS STRING  ' the settings string read last
END TYPE
DIM SHARED TGRP AS TGRP_OBJ
DIM SHARED TGRP_BLK(0 TO 3) AS STRING ' the pattern; + 1 mirrored left-right, + 2 top-bottom
TGRP.kind = -1
