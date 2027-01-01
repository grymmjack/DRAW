' =============================================================================
' DRAW - INPUT/TRACKPAD.BI
' Two fingers move the canvas, a pinch zooms at the pointer [macOS] (issue #172, 2027-01-01)
' =============================================================================
' native/mac_trackpad.h keeps a trackpad's gestures for DRAW; a mouse wheel stays a wheel. Over a panel, in
' a window and with Ctrl / Shift / Alt two fingers are a wheel too, a notch per TRK_NOTCH points. TRACKPAD_PAN=FALSE
' (SETTINGS > GENERAL): a wheel everywhere, as before. Tests feed gestures on any system: QA_TRACKPAD=<file>.
$INCLUDEONCE

CONST TRK_NOTCH = 16        ' points of two-finger travel for one wheel notch
CONST TRK_PINCH_END = 0.35  ' seconds without a pinch event: the next one starts from the zoom there is

TYPE TRACKPAD_OBJ
    hooked AS LONG   ' gestures come here (the hook is in, or a test feeds them)
    dx    AS SINGLE  ' what came and is not used yet: points
    dy    AS SINGLE
    wheel AS SINGLE  ' part of a notch left over (points)
    mag   AS SINGLE  ' the pinch since the last frame: 0.1 = 10% larger
    want  AS SINGLE  ' the zoom the fingers ask for (the canvas takes the nearest step), 0 = no pinch on
    last  AS DOUBLE  ' TIMER(.001) of its last event
END TYPE
DIM SHARED TRK AS TRACKPAD_OBJ
DIM SHARED TRK_FEED AS STRING ' QA_TRACKPAD= (run only, never saved)

DECLARE LIBRARY "../native/mac_trackpad"
    FUNCTION gj_tp_start& (BYVAL win AS _OFFSET)
    SUB gj_tp_want (BYVAL keep AS LONG)
    FUNCTION gj_tp_dx&
    FUNCTION gj_tp_dy&
    FUNCTION gj_tp_zoom&
END DECLARE
