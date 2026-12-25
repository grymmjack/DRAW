''
' DRAW - GUI/NEW-IMAGE-OPTS.BI
' =============================================================================
' The NEW IMAGE dialog's setup options and its control table (PLANS/NEW-IMAGE-
' DIALOG.md, round 5): everything past the canvas itself that a preset can set
' up - colours, guides, snapping, the starting tool, the Text tool, the view.
'
' NIO_ - the option registry. Each option is a .nip key with a kind (checkbox,
'        number, colour, choice, list, slider, file, button). A spec keeps the
'        options that were SET as KEY=VALUE lines in NEWIMG_SPEC.opts; an option
'        not set shows - and keeps - the live value (NIO_live$). DRW_new_document
'        applies the set ones (NIO_apply).
' NIC_ - the control table: one layout pass (NIC_layout) places every control
'        of the right-hand columns and the PRESET bar each frame; clicks, the
'        hint line, drawing and the QA dump all read it.
'
$INCLUDEONCE
OPTION _EXPLICIT
OPTION _EXPLICITARRAY
'$DYNAMIC

' --- option kinds ---
CONST NIO_BOOL = 1   ' a checkbox: "1" / "0"
CONST NIO_NUM = 2    ' a number box (lo .. hi): typed (the shared field), wheel, middle-click = the live value
CONST NIO_COLOR = 3  ' a swatch: RRGGBBAA, "" = the theme's / none (right-click)
CONST NIO_CHOICE = 4 ' toggle buttons, one per item of NIO_ITEMS ("A|B|C"); the value is the item
CONST NIO_LIST = 5   ' a drop-down: the list NIO_list_items fills; the value is the item
CONST NIO_SLIDER = 6 ' a slider lo .. hi
CONST NIO_FILE = 7   ' a file box: a path, "" = none (right-click)
CONST NIO_TEXT = 8   ' a value only a button sets - no control of its own (CRT_SETTINGS: SETTINGS...)

CONST NIO_MAX = 96
CONST NIO_TOOL_COUNT = 24 ' the tools File > New can start with (NIO_tool_name$ / NIO_tool_info)
DIM SHARED NIO_N AS INTEGER
DIM SHARED NIO_KEY(1 TO NIO_MAX) AS STRING   ' the .nip key (UPPERCASE)
DIM SHARED NIO_KIND(1 TO NIO_MAX) AS INTEGER
DIM SHARED NIO_LO(1 TO NIO_MAX) AS INTEGER
DIM SHARED NIO_HI(1 TO NIO_MAX) AS INTEGER
DIM SHARED NIO_ITEMS(1 TO NIO_MAX) AS STRING ' NIO_CHOICE: "A|B|C"
DIM SHARED NIO_HINT(1 TO NIO_MAX) AS STRING  ' the hint line over it

' --- the control table ---
CONST NIC_HDR = 1     ' a section header
CONST NIC_LABEL = 2   ' a row's label
CONST NIC_FIELD = 3   ' one of the dialog's own text fields (NEWIMG_F_*: item)
CONST NIC_OPT = 4     ' an option's control (nio; NIO_CHOICE: item = which item)
CONST NIC_SWATCH = 5  ' the FILL swatch
CONST NIC_ICON = 6    ' an icon toggle (item = which icon, NEWIMG_dialog%'s ico())
CONST NIC_CHECK = 7   ' one of the dialog's own checkboxes (grid SHOW / SNAP)
CONST NIC_BUTTON = 8  ' a plain button
CONST NIC_DROP = 9    ' the PALETTE drop-down
CONST NIC_TEXT = 10   ' a line of text (the sheet size)
CONST NIC_COMBO = 11  ' the preset list's arrow

CONST NIC_MAX = 200
TYPE NIC_OBJ
    kind  AS INTEGER
    nm    AS STRING * 28  ' QA / hit-test name ("WIDTH", "OPT:GRID_COLOR" ...)
    nio   AS INTEGER      ' NIC_OPT: the option
    item  AS INTEGER      ' NIC_FIELD: NEWIMG_F_*; NIC_OPT choice: 1-based item; NIC_ICON: icon
    x     AS INTEGER      ' dialog px (after the scroll)
    y     AS INTEGER
    w     AS INTEGER
    h     AS INTEGER
    lbl   AS STRING * 40  ' text shown (labels, headers, buttons, checkbox labels)
    hint  AS STRING * 96  ' the hint line over it
    col   AS INTEGER      ' 0 = the PRESET bar (never scrolls), 1-3 = the columns
    shown AS INTEGER      ' inside its column's visible area
    row   AS INTEGER      ' the NIC entry of its row's label (0 = none: a header's, the PRESET bar's)
END TYPE
DIM SHARED NIC(1 TO NIC_MAX) AS NIC_OBJ
DIM SHARED NIC_N AS INTEGER
DIM SHARED NIC_SCROLL AS INTEGER     ' the columns' scroll, px
DIM SHARED NIC_CONTENT_H AS INTEGER  ' the tallest column's content, px
DIM SHARED NIC_EDIT AS INTEGER       ' the NIO_NUM option the shared field edits (0 = none)
DIM SHARED NIC_DRAG AS INTEGER       ' the NIC entry of the slider being dragged (0 = none)
DIM SHARED NIC_LIST_NIO AS INTEGER   ' the NIO_LIST option whose list is open
DIM SHARED NIC_LIST_NM AS STRING     ' ... and its control's name (where the list opens)

' the layout cursor (NIC_layout)
DIM SHARED NIC_CUR_COL AS INTEGER, NIC_CUR_Y AS INTEGER, NIC_CUR_X AS INTEGER, NIC_ROW_Y AS INTEGER
DIM SHARED NIC_CUR_ROW AS INTEGER ' the label of the row being laid out (NIC_OBJ.row)

' --- the open picture's preset setup (R4-97, Rick 2026-12-09: "make the preset
' settings apply only to that picture"). NIO_ovl_begin / NIO_ovl_commit round
' NIO_apply: each set option's value before and after, and DRAW.cfg as text
' before and after (the lines the setup changed). While the picture is open
' CONFIG_save writes the user's own values for those lines (NIO_ovl_cfg_fix);
' the next document made or opened puts the options back (NIO_ovl_end) - each
' one the user has not changed since.
DIM SHARED NIO_OVL_ON AS INTEGER      ' the open picture holds a preset's setup
DIM SHARED NIO_OVL_HOLD AS INTEGER    ' > 0: loads are the same picture again (the Actions batch)
DIM SHARED NIO_OVL_CAPTURE AS INTEGER ' CONFIG_save writing a capture (NIO_cfg_text$): no fix
DIM SHARED NIO_OVL_N AS INTEGER
DIM SHARED NIO_OVL_KEY(1 TO NIO_MAX) AS STRING ' an option the setup set
DIM SHARED NIO_OVL_WAS(1 TO NIO_MAX) AS STRING ' ... as it was before
DIM SHARED NIO_OVL_NOW(1 TO NIO_MAX) AS STRING ' ... and right after
DIM SHARED NIO_OVL_CFG0 AS STRING              ' DRAW.cfg before the setup (NIO_cfg_norm$)
DIM SHARED NIO_OVC_N AS INTEGER                ' the DRAW.cfg lines the setup changed:
REDIM SHARED NIO_OVC_ID(0) AS STRING           '   SECTION/KEY
REDIM SHARED NIO_OVC_HAD0(0) AS INTEGER        '   in DRAW.cfg before?
REDIM SHARED NIO_OVC_V0(0) AS STRING           '   ... its value then
REDIM SHARED NIO_OVC_HAD1(0) AS INTEGER        '   after?
REDIM SHARED NIO_OVC_V1(0) AS STRING           '   ... its value then

NIO_init
