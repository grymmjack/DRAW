''
' DRAW - TOOLS/RIP-LAYER.BI
' =============================================================================
' RIPscrip layers (RIPL_), PLANS/RETRO-LAYERS.md: a code layer (TOOLS/CODE-LAYER-RUN) of kind
' CLAY_KIND_RIP. Its source is a recording - CLAY_VALS: "RIP=" + the commands in the order they were
' drawn ("|c0F|L..."), without the lines a file puts them in - and native/rip_script.h draws it, by
' RIPscrip's own rules. Only 640 x 350, 16 of the EGA's 64 colours.
'   tools    a shape tool makes its object as on a vector layer (TOOLS/VECTOR-TOOLS); VRP_object
'            writes it as commands (RIPL_take) and they are added at the end. Brush, Eraser, Dot,
'            Spray, Fill and Text (typed on the picture, RIPL_text_*): RIPL_mouse. FG = lines, BG = fills, as on vector layers.
'   the pen  colour, fill, line style and write mode are RIPscrip's state: a command for one is
'            written only when it is not what is in force (rip_text 4). Fill pattern, line style and
'            write mode come from the RIP panel (GUI/RIP-PROPS, CFG.RIP_*).
'   undo     one step back, then the recording is what it is (CFG.RIP_ONE_UNDO: RIPL_undo_refused%).
'   buttons  the RIP Button and RIP Region tools (a RIP workspace has them in the toolbox): a box
'            dragged is a |1B style (when it is another) + |1U, or a |1M; their places show while the
'            tool is in hand; a click on one picks it, and so does drawing one (RIPS_, TOOLS/RIP-SELECT).
'   export   one RIP layer: its recording as it is, or RIPL_compile%; several, or with others: the
'            picture is compiled - new commands, drawn again and compared before they are written.
' QA: rip-layer.sh, rip-buttons.sh, rip-compile.sh; DEV/vector/unit.cpp. Dump: RIPL slot bytes commands undone, RIPT the recording.
'
' @author Rick Christy <grymmjack@gmail.com>
'
$INCLUDEONCE

CONST RIPL_ACT_FIRST = 3760, RIPL_ACT_LAST = 3799
CONST RIPL_ACT_NEW = 3760    ' Layer > NEW RIP LAYER
CONST RIPL_ACT_FILE = 3761   ' Layer > NEW RIP LAYER FROM FILE...
CONST RIPL_ACT_EXPORT = 3762 ' its panel's EXPORT: the recording as a .rip
CONST RIPL_ACT_BUTTON = 3763 ' the RIP Button tool
CONST RIPL_ACT_REGION = 3764 ' the RIP Region tool
CONST RIPL_ACT_COMPILE = 3765 ' its panel's COMPILED: the picture as new commands
CONST RIPL_ACT_SELECT = 3766 ' the RIP Select tool (TOOLS/RIP-SELECT)
CONST RIPL_LOOKS = "RAISED FRAMED CHISELED SUNKEN PLAIN" ' a button's looks
CONST RIPL_PTS = 4000        ' a stroke's points, before the ones on a line are dropped

TYPE RIPL_OBJ
    on1     AS INTEGER ' a stroke: 1 being drawn, 2 over (nothing till the button is up)
    btn     AS INTEGER ' its button
    tool    AS INTEGER ' its tool
    ink     AS INTEGER ' its colour, 0 - 15
    n       AS LONG    ' its points
    layerId AS LONG    ' its layer (historyId)
    undone  AS LONG    ' the layer whose last action was just taken back (0 = none)
    lastX   AS INTEGER ' where the last stroke ended (Shift+click goes on from there) ...
    lastY   AS INTEGER
    lastId  AS LONG    ' ... on this layer
    added   AS LONG    ' how many bytes the last action was
    cost    AS LONG    ' ... and the one being drawn, so far
    cmds    AS LONG    ' the recording's commands ...
    cmdsLen AS LONG    ' ... when it was this long (+ 1; 0 = not counted)
    cmdsGen AS LONG
    tx      AS INTEGER ' text is being typed (RIPL_TX): 1 with the left button's colour, 2 the right's
    txX     AS INTEGER ' ... from here, its top left corner
    txY     AS INTEGER
    txCol   AS _UNSIGNED LONG ' ... shown in this colour
    look    AS INTEGER ' the next button's look (RIPL_LOOKS)
    flash   AS INTEGER ' the next one turns its colours while it is pressed
    wipe    AS INTEGER ' ... clears the caller's screen when it is
    hotsId  AS LONG    ' RIPL_HOTS is this layer's ...
    hotsGen AS LONG    ' ... as it was drawn then
    gen     AS LONG    ' how often a RIP layer was drawn
END TYPE
DIM SHARED RIPL_LABEL AS STRING, RIPL_SENDS AS STRING, RIPL_HOTKEY AS STRING ' the next button's text, what a click sends, its key
RIPL_LABEL = "MENU": RIPL_SENDS = "M^M"
DIM SHARED RIPL_HOTS AS STRING ' the places that can be clicked, a line each (rip_text 3)
DIM SHARED RIPL AS RIPL_OBJ
RIPL.flash = -1
DIM SHARED RIPL_X(1 TO RIPL_PTS) AS INTEGER, RIPL_Y(1 TO RIPL_PTS) AS INTEGER
DIM SHARED RIPL_HEAD AS STRING ' the commands before the stroke's own (a palette change)
DIM SHARED RIPL_SEED AS STRING ' the state in force before it (rip_text 4)
DIM SHARED RIPL_DOTS AS STRING ' the spray's dots so far: their commands ...
DIM SHARED RIPL_SEEN AS STRING ' ... and a byte a pixel: 1 = there is one
DIM SHARED RIPL_CLI AS STRING  ' --rip FILE (repeatable; "new" = an empty one): each + CHR$(0)
DIM SHARED RIPL_TX AS STRING   ' the text being typed
DIM SHARED RIPL_ERR AS STRING
