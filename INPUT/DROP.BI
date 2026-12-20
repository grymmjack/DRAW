''
' DRAW - INPUT/DROP.BI
' =============================================================================
' Improved drag-and-drop dispatch. QB64-PE's OS file-drop exposes only the file
' list (no drop coordinates), so at drop time we read MOUSE.RAW_X/Y (the cursor
' sits at the drop point) and hit-test UI regions with REGION_hit_test% to decide
' what a dropped file should do. Each target's RESULT is a setting (Settings >
' General > Drag + Drop, CFG.DROP_* / DROP_RES_* + DROP_BIN_* in CFG/CONFIG.BI):
'   - canvas      -> FLOAT (default) | NEW_LAYER | CURRENT_WINDOW | NEW_WINDOW
'   - layer panel -> NEW_LAYER (default) | FLOAT
'   - brush bin   -> APPEND (default: hovered bin if empty, else first free) | DROPPED_BIN
'   - menu bar    -> NEW_WINDOW (default) | CURRENT_WINDOW
'   - elsewhere   -> interactive Import Image placement (the safe default)
' FLOAT = a floating selection (TOOLS/SELECTION CLIPBOARD_float_image, the clipboard
' untouched). Sounds, .drawlayer blobs and projects (.draw / ASE / ILBM / ANSI) keep
' their own routes - see DROP_handle_dropped_file.
'
' Full design + code anchors: PLANS/DRAG-DROP-PLAN.md
'
' IMPORTANT: QB64-PE/GLFW does not report the cursor position during an external OS
' drag, and _MOUSEX is not synced until the drag releases. So a dropped file is QUEUED
' when _TOTALDROPPEDFILES fires and DISPATCHED a couple of frames later (DROP_tick, run
' after MOUSE_input_handler), by which time MOUSE.RAW_X/Y holds the cursor's resting
' position = the drop point. Dispatching immediately misroutes every non-canvas drop.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

' Deferred-drop queue (see note above)
DIM SHARED DROP_PENDING_FILE   AS STRING
DIM SHARED DROP_PENDING_FRAMES AS INTEGER
DIM SHARED DROP_QA_WAITING     AS INTEGER   ' QA: a stand-in drop file is there, not read yet (= not settled, CORE/QA-SYNC)
