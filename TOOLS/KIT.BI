$INCLUDEONCE
'==============================================================================
' KIT.BI - DRAW KITS core: shareable-asset types, manifest model, item list.
' Dialogs live in GUI/; the ZIP container is TOOLS/KIT-ZIP.BI/BM.
'==============================================================================

' Shareable asset types (index into per-type tables; keep in sync with KIT_type_key$).
CONST KIT_TYPE_THEME            = 0
CONST KIT_TYPE_PATTERN          = 1
CONST KIT_TYPE_GRADIENT         = 2
CONST KIT_TYPE_BRUSH            = 3
CONST KIT_TYPE_PALETTE          = 4
CONST KIT_TYPE_FONT_BITMAP      = 5
CONST KIT_TYPE_FONT_COLORBITMAP = 6
CONST KIT_TYPE_FONT_TTF         = 7
CONST KIT_TYPE_TEXTSTYLE        = 8
CONST KIT_TYPE_TEMPLATE         = 9
CONST KIT_TYPE_COUNT            = 10

' Menu/command action IDs (see gotcha #17: unique, grepped free).
CONST KIT_ACT_EXPORT  = 2320 ' File > Export Kit...
CONST KIT_ACT_INSTALL = 2321 ' File > Install Kit...

' Kit-level metadata. NOTE: `name` is a QB64 reserved word, hence the kit* prefix.
TYPE KIT_MANIFEST
    kitName   AS STRING
    kitDesc   AS STRING
    kitAuthor AS STRING
    kitShot   AS STRING ' screenshot filename inside the kit ("" = none)
END TYPE

' The kit's contents as parallel arrays (type + item identity), filled by the
' export picker or by parsing an installed kit's manifest.
REDIM SHARED KIT_ITEM_TYPE(0) AS INTEGER                      ' KIT_TYPE_*
REDIM SHARED KIT_ITEM_NAME(0) AS STRING                       ' item identity (theme name, palette base, font filename, ...)
DIM SHARED KIT_ITEM_COUNT%                                    ' number of valid entries in the arrays above

' Enumeration output (KIT_enumerate fills these with the user's items of one type).
REDIM SHARED KIT_ENUM_NAME(0) AS STRING                       ' item identity for the export picker
DIM SHARED KIT_ENUM_COUNT%                                    ' number of valid entries in KIT_ENUM_NAME

' Internal scratch for directory draining (KIT_drain) — one _FILES$ sweep at a time.
REDIM SHARED KIT_DRAIN_NAME(0) AS STRING
DIM SHARED KIT_DRAIN_COUNT%

' Export/install dialog shared state.
DIM SHARED KIT_EXPORT_MF AS KIT_MANIFEST                      ' metadata edited in the export dialog
DIM SHARED KIT_OUT_PATH$                                      ' chosen export .zip path
DIM SHARED KIT_SHOT_SRC$                                      ' full path of chosen screenshot (source on disk)
REDIM SHARED KIT_ITEM_ON(0) AS INTEGER                        ' install: this item too?
REDIM SHARED KIT_ITEM_HERE(0) AS INTEGER                      ' install: TRUE = one of that name is here already
REDIM SHARED KIT_ITEM_WHAT(0) AS INTEGER                      ' install: what then - KIT_DO_*
CONST KIT_DO_ASK = -1, KIT_DO_OVER = 0, KIT_DO_SKIP = 1, KIT_DO_BOTH = 2
DIM SHARED KIT_INSTALL_PATH$                                  ' chosen kit file to install

' Dev screenshot mode (--kit-screenshots): the window saves a tab to this PNG and closes.
DIM SHARED KIT_SHOT_PATH$

' The window EXPORT KIT / INSTALL KIT (GUI/KIT-DIALOG, KITW_).
CONST KITW_W = 600, KITW_H = 400
TYPE KITW_OBJ
    page   AS INTEGER ' 0 EXPORT KIT, 1 INSTALL KIT
    n      AS INTEGER ' the things that can go in: KITW_TY / _NM / _ON (1 ... n)
    find   AS STRING  ' FIND as it was used last
    dirty  AS INTEGER ' a list has to be made again
    pic    AS LONG    ' the picture of the kit to export / of the kit to install, scaled for its box
    picIn  AS LONG
    fnt    AS LONG    ' the font preview under the list (not ours: FONT_PREVIEW_IMG)
    hover  AS STRING  ' the hint its last look was for
    rev    AS INTEGER ' QA: the lists changed
    qa     AS STRING
END TYPE
DIM SHARED KITW AS KITW_OBJ
DIM SHARED KITW_OPEN(0 TO KIT_TYPE_COUNT - 1) AS INTEGER ' TRUE = the kind is open in the tree
REDIM SHARED KITW_TY(0) AS INTEGER, KITW_NM(0) AS STRING, KITW_ON(0) AS INTEGER
DIM SHARED KITW_MF AS KIT_MANIFEST                       ' the kit to install
