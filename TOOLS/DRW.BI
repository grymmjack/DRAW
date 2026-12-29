''
' DRAW - TOOLS/DRW.BI
' =============================================================================
' DRAW native file format (.draw) - PNG with embedded drAw chunk
'
' File format (v2 - PNG-based):
'   Standard PNG image (merged/flattened canvas preview) with a custom
'   ancillary "drAw" chunk containing compressed project data.
'
'   The drAw chunk payload:
'     Chunk Format Version: INTEGER (2 bytes, little-endian)
'     Uncompressed Size: LONG (4 bytes, little-endian)
'     Compressed Data: DEFLATE-compressed binary project data
'
'   The binary project data (same as legacy DRW1 format):
'     Header: "DRW1" magic + version + canvas dimensions
'     Palette: colors + FG/BG indices
'     Layers: properties + pixel data per layer
'     Tool State: current tool, brush size, grid, etc.
'     Palette Name: (v3+) name of loaded GPL palette
'     Drawer State: (v10+) drawer mode, selected slots, and slot image payloads
'
'   Backward compatible: DRW_load auto-detects PNG vs legacy binary format.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Binary project data format constants
CONST DRW_MAGIC$   = "DRW1"
CONST DRW_VERSION% = 32

' PNG drAw chunk format version
CONST DRW_CHUNK_VERSION% = 1

CONST DRW_TM_BLOB_MAX = 16777216 ' a TEXTMODE layer's block in the file (grid + RECORD TAKE) at most: a v31+ build skips a bigger one
DIM SHARED DRW_ONLY_LAYER AS INTEGER ' Export Layers: the one layer slot DRW_save writes (0 = the whole document; DRW_save_layer)
DIM SHARED DRW_SAVED AS INTEGER ' the last DRW_save / DRW_embed_chunk_in_png wrote its file. Ask this, not _FILEEXISTS: after a failed save the old file is still there
DIM SHARED DRW_SAVE_TOLD AS INTEGER ' ... it did not, and a box has said so already
DECLARE LIBRARY "../native/file_replace"
    FUNCTION gj_replace_file% (tmp AS STRING, dst AS STRING)
END DECLARE
DIM SHARED DRW_NOT_OPENED AS INTEGER ' the last DRW_load left the open document as it was (not readable, or cancelled)
DIM SHARED DRW_LOADED_FLAT AS INTEGER ' the last DRW_load was a plain picture (no drAw chunk, not a .gif / .lbm with a palette): batch exports give it its own colors

' Declare public API

