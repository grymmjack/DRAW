''
' DRAW - CFG/THEME-COLORS.BI
' =============================================================================
' STYLE MAP: the theme's colors, changed by the user (GUI/STYLE-MAP is its window).
' A change is made for one PART of DRAW (the edit bar, the layers panel, the effect
' windows ...), for its GROUP (all bars) or for EVERYTHING: these are the scopes. A color
' set for a part wins over its group's, that over EVERYTHING's, that over the theme's; the
' sliders (hue, saturation, brightness, contrast) come after that, the part's first,
' EVERYTHING's last. A part or a group can also take the LOOK of another theme.
' The theme's files stay as they are: what is changed is CFG.THEME_COLORS, a line per
' theme, put over the values THEME_load read:
'   DARK:ACCENT=FF8800,HUE=20,EDIT_BAR.ACCENT=00FF00,ALL_BARS.P_HUE=90|TEAL:...
' Nothing set = every color exactly the theme's.
' THEME.* holds the colors of the part being drawn: whoever draws a part puts
'   was = THC_part%(THC_P_LAYERS) ... THC_go was
' around it (0 = as EVERYTHING has them). A part with nothing of its own costs nothing.
' Which color a theme key follows: THEMEP_color_table$ (DEV/theme-props-gen.py).
'
$INCLUDEONCE

DECLARE LIBRARY "../native/look_swap"
    SUB gj_look_swap (BYVAL places AS _OFFSET, BYVAL keepAt AS _OFFSET, BYVAL useAt AS _OFFSET, BYVAL n AS LONG)
    SUB gj_look_picture (BYVAL px AS _OFFSET, BYVAL n AS LONG, BYVAL hue AS LONG, BYVAL sat AS LONG, BYVAL bri AS LONG, BYVAL con AS LONG)
END DECLARE

CONST THC_MAX   = 700 ' color keys (THEMEP_color_table$ has 652)
CONST THC_MAINS = 8   ' slots 1 to 8: the main colors
CONST THC_SLOTS = 45  ' 9 to 18: surfaces, 19 to 45: one kind of control (OK BUTTON, SLIDER ...)
CONST THC_KNOBS = 6   ' HUE SATURATION BRIGHTNESS CONTRAST SHADE INVERT
CONST THC_OPAS  = 6   ' a slider's pieces, each with an opacity: knob, track, outline, fill, ticks, default tick (THC_opa_slot%)
CONST THC_PICS  = 4   ' the pictures' HUE SATURATION BRIGHTNESS CONTRAST

' The parts, in the groups' order (THC_part_name$, THC_part_group%).
CONST THC_P_TOOLBOX = 1, THC_P_WORKFLOW = 2, THC_P_ORGANIZER = 3, THC_P_DRAWER = 4
CONST THC_P_MENUBAR = 5, THC_P_IOBAR = 6, THC_P_PANELSBAR = 7, THC_P_EDITBAR = 8, THC_P_ADVBAR = 9
CONST THC_P_TEXTBAR = 10, THC_P_SELBAR = 11, THC_P_STRIP = 12, THC_P_STATUS = 13
CONST THC_P_LAYERS = 14, THC_P_PREVIEW = 15, THC_P_MIXER = 16, THC_P_PICKER = 17, THC_P_CS3D = 18, THC_P_SWATCHES = 19, THC_P_PEN = 20
CONST THC_P_ANIM = 21, THC_P_BRUSHES = 22, THC_P_MYPAINT = 23, THC_P_MYPSET = 24, THC_P_HISTORY = 25, THC_P_ACTIONS = 26, THC_P_TEXTMODE = 27
CONST THC_P_TMHELP = 28, THC_P_LAYERPROPS = 29, THC_P_DRAWSTR = 30, THC_P_INSPECTOR = 31, THC_P_CHARMAP = 32, THC_P_BROWSER = 33
CONST THC_P_AROUND = 34
CONST THC_P_MENUS = 35, THC_P_TOOLTIP = 36, THC_P_CMD = 37
CONST THC_P_SETTINGS = 38, THC_P_QUESTIONS = 39, THC_P_FILES = 40, THC_P_EFFECTS = 41, THC_P_COLORWIN = 42, THC_P_NEW = 43
CONST THC_P_EXPORT = 44, THC_P_AI = 45, THC_P_CUSTOMIZE = 46, THC_P_TMWIN = 47, THC_P_OTHERWIN = 48
CONST THC_PARTS  = 48
CONST THC_P_PLAIN = 49 ' no part: the theme as it came (the STYLE MAP's own window, which must stay readable)
CONST THC_GROUPS = 6 ' TOOLS BARS PANELS CANVAS MENUS WINDOWS

' A scope: 0 = EVERYTHING, 1 to 6 a group, 6 + part; the last one is the theme file's own COLORS= line.
CONST THC_SCOPES = 55
CONST THC_LOOKS  = 24 ' other themes read for a LOOK

TYPE THC_OBJ
    n      AS INTEGER ' color keys (0 = the table is not read yet)
    isOn   AS INTEGER ' something is changed for EVERYTHING
    gen    AS LONG    ' counts each change that reached the theme (forms made before it are stale)
    spec   AS STRING  ' what is applied now ("ACCENT=FF8800,EDIT_BAR.HUE=20")
    recipe AS STRING  ' the theme file's own COLORS= line
    exact  AS STRING  ' |KEY|KEY|: the file's values that line leaves alone ("TOOLBAR_BG = 9,9,9,255 EXACT")
    shade  AS INTEGER ' SHADE of the part that is on, percent
    shade0 AS INTEGER ' the recipe's
    icons0 AS INTEGER ' ICONS as the recipe has them: 0 = AS DRAWN, 1 = TINTED
    icoSig AS STRING  ' what the loaded icons were made with (THC_icons_fresh)
    part   AS INTEGER ' the part whose colors THEME holds, 0 = EVERYTHING's
    pick   AS INTEGER ' the color window was opened from the STYLE MAP: it shows its color live
    apWas  AS _UNSIGNED LONG ' AROUND CANVAS: the config's color and what it became
    apNow  AS _UNSIGNED LONG
    apGen  AS LONG
    ground AS INTEGER ' the surface that is the BACKGROUND of the part being worked out
    wornN  AS INTEGER ' THC_WI: how many
    nLv    AS INTEGER ' THC_LV: the scopes whose colors count for what is being worked out, the nearest first
    nKn    AS INTEGER ' THC_KN: ... whose sliders do
END TYPE
DIM SHARED THC AS THC_OBJ
DIM SHARED THC_KEY(1 TO THC_MAX) AS STRING
DIM SHARED THC_KIND(1 TO THC_MAX) AS INTEGER ' 0 = never touched, 1 = follows, 2 = only the sliders (and its own control color)
DIM SHARED THC_MAIN(1 TO THC_MAX) AS INTEGER ' 1 to 8
DIM SHARED THC_SURF(1 TO THC_MAX) AS INTEGER ' 1 to 10: a surface (slot 8 + it), 0 = none
DIM SHARED THC_CTL(1 TO THC_MAX) AS INTEGER ' 1 to 27: a kind of control (slot 18 + it), 0 = none
DIM SHARED THC_BACK(1 TO THC_MAX) AS INTEGER ' a text: the key it is read on
DIM SHARED THC_RAW(1 TO THC_MAX) AS _UNSIGNED LONG ' as the theme's files have it
DIM SHARED THC_SRC(1 TO THC_MAX) AS _UNSIGNED LONG ' what is being worked out starts from (THC_RAW, or another theme's)
DIM SHARED THC_DEF(1 TO THC_SLOTS) AS _UNSIGNED LONG ' THC_SRC's color of each slot
DIM SHARED THC_AT(1 TO THC_MAX) AS _OFFSET ' where THEME has it
DIM SHARED THC_COL(1 TO THC_MAX, 0 TO THC_P_PLAIN) AS _UNSIGNED LONG ' each part's colors, 0 = EVERYTHING's
DIM SHARED THC_OWN(0 TO THC_P_PLAIN) AS INTEGER ' the part has colors that are not EVERYTHING's
DIM SHARED THC_SHD(0 TO THC_P_PLAIN) AS INTEGER ' its SHADE
DIM SHARED THC_CTLC(1 TO THC_SLOTS, 0 TO THC_P_PLAIN) AS _UNSIGNED LONG ' its color of a control, 0 = none given
DIM SHARED THC_SET(1 TO THC_SLOTS, 0 TO THC_SCOPES) AS _UNSIGNED LONG ' the color given to a slot (0 = none)
DIM SHARED THC_KNOB(1 TO THC_KNOBS, 0 TO THC_SCOPES) AS INTEGER
DIM SHARED THC_PIC(1 TO THC_PICS, 0 TO THC_SCOPES) AS INTEGER
DIM SHARED THC_OPA(1 TO THC_OPAS, 0 TO THC_SCOPES) AS INTEGER ' -1 = not said, else 0 to 100: how much of it shows
DIM SHARED THC_ICO(0 TO THC_SCOPES) AS INTEGER ' -1 = not said, 0 = AS DRAWN, 1 = TINTED
DIM SHARED THC_LOOK(0 TO THC_SCOPES) AS STRING ' another theme's name
DIM SHARED THC_ANY(0 TO THC_SCOPES) AS INTEGER ' the scope has a color, a slider or a look (1 = pictures only)
DIM SHARED THC_DRS(0 TO THC_PARTS) AS INTEGER ' the first part whose pictures are dressed as this one's
CONST THC_WORN_MAX = 600 ' pictures loaded by THC_icon&, and the copies other parts wear
DIM SHARED THC_WI(1 TO THC_WORN_MAX) AS LONG ' the picture
DIM SHARED THC_WF(1 TO THC_WORN_MAX) AS STRING ' its file
DIM SHARED THC_WP(1 TO THC_WORN_MAX) AS INTEGER ' the part it is dressed for
DIM SHARED THC_WO(1 TO THC_WORN_MAX) AS LONG ' a copy: of this picture, 0 = it is its owner's (freed there)
DIM SHARED THC_WD(1 TO THC_WORN_MAX) AS LONG ' a copy's dimmed one
DIM SHARED THC_LV(1 TO 3) AS INTEGER
DIM SHARED THC_KN(1 TO 3) AS INTEGER
DIM SHARED THC_LOOKN(1 TO THC_LOOKS) AS STRING ' the themes read
DIM SHARED THC_LOOKI(1 TO THC_LOOKS) AS INTEGER ' ... their pictures: TINTED?
DIM SHARED THC_LOOKH(1 TO THC_LOOKS) AS INTEGER ' ... their SHADE
DIM SHARED THC_LOOKC(1 TO THC_MAX, 1 TO THC_LOOKS) AS _UNSIGNED LONG
