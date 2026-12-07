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
DIM SHARED TM_ATLAS_W(1 TO TM_ATLAS_N) AS INTEGER
DIM SHARED TM_ATLAS_H(1 TO TM_ATLAS_N) AS INTEGER
DIM SHARED TM_ATLAS_BITS(1 TO TM_ATLAS_N) AS STRING ' 256 glyphs * h * w bytes, CHR$(1) = ink
DIM SHARED TM_ATLAS_NEXT AS INTEGER                ' next slot to reuse (round robin)

DIM SHARED TM_IMG(1 TO TM_POOL) AS LONG     ' the grid as pixels (0 = not built)
DIM SHARED TM_IMG_OK(1 TO TM_POOL) AS INTEGER ' FALSE: rebuild it all before the next copy

TM_atlas_reset
