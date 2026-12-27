''
' DRAW - TOOLS/ANIM-TM.BI
' =============================================================================
' TEXTMODE layers and frames (ANTM_). A TEXTMODE layer at the canvas's top left
' whose cells fit the frames (frame size, gutter and margin whole cells) has
' frames like a picture layer: its grid covers the sheet, a frame is a box of
' cells, and add / delete / move / copy / resize frames carry the cells
' (TOOLS/ANIM-OPS calls in here beside its pixel work).
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' ANTM_keep: every layer's cells and frame geometry (in cells) before the
' frames change size, for ANTM_put_back
TYPE ANTM_KEEP_OBJ
    has  AS INTEGER ' this slot has frames
    cols AS INTEGER ' its grid
    rows AS INTEGER
    fc   AS INTEGER ' a frame, gutter, margin in its cells
    fr   AS INTEGER
    gc   AS INTEGER
    gr   AS INTEGER
    mc   AS INTEGER
    mr   AS INTEGER
END TYPE
DIM SHARED ANTM_K(1 TO TEXT_LAYER_POOL_SIZE) AS ANTM_KEEP_OBJ
DIM SHARED ANTM_K_CELLS(1 TO TEXT_LAYER_POOL_SIZE) AS STRING
DIM SHARED ANTM_KEPT AS INTEGER ' ANTM_keep ran: ANTM_put_back has something to do
DIM SHARED ANTM_CLIP AS STRING  ' COPY FRAMES: the cells (ANTM_copy)
DIM SHARED ANTM_ONLY AS INTEGER ' TM_export_file% writes this frame alone (0 = the whole grid)
