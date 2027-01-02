''
' DRAW - TOOLS/TEXTMODE-ATARI.BI
' =============================================================================
' Two TEXTMODE kinds of the Ataris (TMA_; PLANS/ATARI-TEXT.md, native/atari_text.h):
'   VT-52    the console of an Atari ST: 40 x 25 in 16 colors (LOW), 80 x 25 in 4 (MEDIUM) or 2 (HIGH).
'            Cells are CP437, shown as the ST can: it has no blocks, shades and lines. Files: .vt52
'   ATASCII  the screen of the 8-bit machines: 40 x 24, a font of its own, one color for the screen and
'            one for the letters, both of one hue. Files: .ata
' =============================================================================
$INCLUDEONCE

' Actions (1010-1019)
CONST TMA_ACT_VT52 = 1010    ' the kinds
CONST TMA_ACT_ATASCII = 1011
CONST TMA_ACT_SCREEN = 1012  ' 1012-1014: VT-52's screen LOW / MEDIUM / HIGH
CONST TMA_ACT_FONT = 1017    ' 1017-1019: the fonts ATASCII, ATARI ST 8x8 and 8x16 (TM_FONTSEL_*)

' Tooltips of both the Text bar and the panel
DIM SHARED TM_KIND_TIP AS STRING, TM_VTSCR_TIP AS STRING
TM_KIND_TIP = "ASCII, ANSI (16 COLORS), PETSCII (C=64 / PET)," + CHR$(10) + "UNICODE (ANY COLOR, ANY CHARACTER OF 31 PAGES: FOR TERMINALS OF TODAY)," + CHR$(10) + "VT-52 (ATARI ST) OR ATASCII (ATARI 400, 800, XL, XE)"
TM_VTSCR_TIP = "SCREEN OF THE ATARI ST" + CHR$(10) + "LOW: 40 X 25 IN 16 COLORS" + CHR$(10) + "MEDIUM: 80 X 25 IN 4 COLORS" + CHR$(10) + "HIGH: 80 X 25 IN BLACK AND WHITE"

' a layer as it was, while an export shows it as ANSI (TMA_as_ansi / TMA_restore)
DIM SHARED TMA_KT AS TM_OBJ, TMA_KC AS STRING, TMA_KF AS STRING, TMA_KS AS INTEGER
DIM SHARED TMA_KP(0 TO 255) AS _UNSIGNED LONG
DIM SHARED TMA_SHOW AS INTEGER ' TRUE: ANSMX_frames$ gathers the frames of a VT-52 layer (for a .vt52)

' the palette strip with an Atari layer's colors (TMA_strip): how many were put there (0 = it is somebody else's), and which
DIM SHARED TMA_STRIP_N AS INTEGER
DIM SHARED TMA_STRIP_C(0 TO 15) AS _UNSIGNED LONG
