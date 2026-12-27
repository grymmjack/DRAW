''
' DRAW - TOOLS/EXTRACT-IMAGES.BI
' =============================================================================
' Extract Images — finds contiguous opaque pixel groups (8-connected components)
' and exports each as an individual PNG file.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
'$DYNAMIC

' Background mode constants for extracted images
CONST EXTRACT_BG_TRANSPARENT = 0
CONST EXTRACT_BG_FG_COLOR    = 1
CONST EXTRACT_BG_BG_COLOR    = 2

' Naming method constants
CONST EXTRACT_NAME_NUMBERS    = 0
CONST EXTRACT_NAME_LAYER_NAME = 1

' What the pieces come from (EXTRACT_SAVED_MERGE_LAYERS, in the .draw): 0 = as documents before
' 2026-12-26 say it (layers when there are several, else pieces), TRUE = layers as seen
CONST EXTRACT_FROM_PIECES = 1
CONST EXTRACT_FROM_ALL    = 2
CONST EXTRACT_FROM_LAYERS = 3

' Per-component bounding box result
TYPE EXTRACT_COMPONENT_OBJ
    minX       AS INTEGER
    minY       AS INTEGER
    maxX       AS INTEGER
    maxY       AS INTEGER
    pixelCount AS LONG
    origIndex  AS INTEGER ' original label index before filter compaction
END TYPE

' Maximum components (INTEGER label limit)
CONST EXTRACT_MAX_COMPONENTS = 32767

' Component results - populated by EXTRACT_find_components
DIM SHARED EXTRACT_COMP_COUNT AS INTEGER
REDIM SHARED EXTRACT_COMPS(0) AS EXTRACT_COMPONENT_OBJ

' Label array - populated by EXTRACT_find_components, used by EXTRACT_save_component
REDIM SHARED EXTRACT_LABELS(0, 0) AS INTEGER

' Per-layer mode state
DIM SHARED EXTRACT_FLOOD_FILL_MODE AS INTEGER     ' TRUE = connected-component flood fill used
REDIM SHARED EXTRACT_LAYER_NAMES(0) AS STRING
REDIM SHARED EXTRACT_SRC_IMGS(0) AS LONG          ' Per-component source image handle
REDIM SHARED EXTRACT_BLEND_MODES(0) AS INTEGER    ' Per-component blend mode

DIM SHARED EXTRACT_WHOLE AS LONG                  ' The picture pieces (and layers as seen) are cut from
REDIM SHARED EXTRACT_FILES(0) AS STRING           ' Each piece's file name, "" = too small
DIM SHARED EXTRACT_FAIL AS STRING                 ' Why files were not written

' Persisted extract config — saved in DRW file, survives dialog re-open
DIM SHARED EXTRACT_HAS_CONFIG          AS INTEGER ' TRUE if config has been stored
DIM SHARED EXTRACT_SAVED_BG_MODE       AS INTEGER
DIM SHARED EXTRACT_SAVED_BASE_FILENAME AS STRING
DIM SHARED EXTRACT_SAVED_NAMING_METHOD AS INTEGER
DIM SHARED EXTRACT_SAVED_START_NUMBER  AS INTEGER
DIM SHARED EXTRACT_SAVED_APPEND_DIMS   AS INTEGER
DIM SHARED EXTRACT_SAVED_MERGE_LAYERS  AS INTEGER
DIM SHARED EXTRACT_SAVED_DEST_DIR      AS STRING
DIM SHARED EXTRACT_SAVED_MIN_WIDTH     AS INTEGER
DIM SHARED EXTRACT_SAVED_MIN_HEIGHT    AS INTEGER
EXTRACT_reset_saved_config
