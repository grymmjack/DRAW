''
' DRAW - GUI/SYSLEGAL.BI
' =============================================================================
' MAKE LEGAL FOR <SYSTEM> (PLANS/SYSTEM-RULES.md 5.4, build step 4; D6: ask,
' with a preview): the picture as it is (BEFORE) beside how it will be (AFTER),
' the cells that break the document's system's rules outlined in each, and
' their count. LAYERS: CURRENT LAYER, or EACH LAYER (the visible pixel layers,
' bottom to top, each counting what is behind it). DITHER: NONE / ORDERED (a
' colour the palette lacks is dithered before it snaps). PALETTE (a PALETTE
' system with LEVELS: Atari ST, Amiga): KEEP the strip, or NEW - a palette for
' the picture at the hardware's levels. OK changes the layers (and the strip:
' one undo); CANCEL leaves them. The engine is CORE/SYSRULES-EDIT
' (SYSE_legal_img&, SYSE_clashes&); the preview works on copies of the layers,
' swapped in while LAYERS_flatten& composites them.
'
' Opens from Image > MAKE LEGAL FOR <SYSTEM>, when the rules are switched on
' for a picture that breaks them, and after IMPORT IMAGE into such a picture.
'
' QA (DOCK_DUMP): <dump>.legal - see SYSL_qa_lines$.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST SYSL_ACT_OPEN = 3045 ' Image > MAKE LEGAL FOR <SYSTEM>...
CONST SYSL_W = 720         ' the dialog's width (dialog px)
CONST SYSL_PANE_H = 240    ' the preview panes' most height

DIM SHARED SYSL_MODE AS INTEGER    ' 0 CURRENT LAYER, 1 EACH LAYER
DIM SHARED SYSL_DITHER AS INTEGER  ' 0 NONE, 1 ORDERED
' a PALETTE system (COLORS / LEVELS): PALETTE KEEP (the strip's colours, at most
' COLORS of them) or NEW (a palette from the picture at the hardware's levels -
' only with LEVELS); the colours the AFTER uses; NEWPAL_N > 0 = OK writes them
' to the strip
DIM SHARED SYSL_PALNEW AS INTEGER, SYSL_NEWPAL_N AS INTEGER, SYSL_OVR_N AS INTEGER
DIM SHARED SYSL_NEWPAL(255) AS _UNSIGNED LONG
DIM SHARED SYSL_IS_OPEN AS INTEGER, SYSL_LAST_RESULT AS INTEGER, SYSL_H AS INTEGER
DIM SHARED SYSL_WHY AS STRING      ' why it opened (a line under the title; "" = from the menu)
' the preview: the composite before / after, their clash cells (SYSE_clashes&), the pixels changed
DIM SHARED SYSL_BEFORE AS LONG, SYSL_AFTER AS LONG
DIM SHARED SYSL_BEFORE_N AS LONG, SYSL_AFTER_N AS LONG, SYSL_CHANGED AS LONG
DIM SHARED SYSL_BEFORE_CELLS AS STRING, SYSL_AFTER_CELLS AS STRING
' the layers it works on (bottom to top) and their worked copies
DIM SHARED SYSL_TN AS INTEGER
DIM SHARED SYSL_TGT(1 TO MAX_LAYERS) AS INTEGER, SYSL_WORK(1 TO MAX_LAYERS) AS LONG
' the panes (dialog px) for the QA dump
DIM SHARED SYSL_PX(1) AS INTEGER, SYSL_PY AS INTEGER, SYSL_PW AS INTEGER, SYSL_PH AS INTEGER
