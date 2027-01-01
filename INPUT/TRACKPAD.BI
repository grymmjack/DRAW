' =============================================================================
' DRAW - INPUT/TRACKPAD.BI
' Two fingers move the canvas, a pinch zooms at the pointer [macOS] (issue #172, 2027-01-01)
' =============================================================================
' native/mac_trackpad.h keeps a trackpad's gestures for DRAW; a mouse wheel stays a wheel. Over a panel, in
' a window and with Ctrl / Shift / Alt two fingers are a wheel too, a notch per TRK_NOTCH points. TRACKPAD_PAN=FALSE
' (SETTINGS > GENERAL): a wheel everywhere, as before. Tests feed gestures on any system: QA_TRACKPAD=<file>.
$INCLUDEONCE

CONST TRK_NOTCH = 16        ' points of two-finger travel for one wheel notch
CONST TRK_PINCH_END = 0.35  ' seconds without a pinch event: it is over (a pinch that says so ends at once)
CONST TRK_TAP = 0.3         ' seconds after a gesture in which a press is the fingers being lifted
CONST TRK_HOLD = 0.3        ' seconds fingers may rest and still belong to where they began
CONST TRK_BEGAN = 1, TRK_GLIDE = 2, TRK_FINGERS = 4, TRK_PINCHED = 8 ' gj_tp_flags&
CONST TRK_SPOT_MENU = -2, TRK_SPOT_NONE = -3 ' (TRK_spot%: else a REGION_)

TYPE TRACKPAD_OBJ
    hooked AS LONG   ' gestures come here (the hook is in, or a test feeds them)
    dx    AS SINGLE  ' what came and is not used yet: points
    dy    AS SINGLE
    wheel AS SINGLE  ' part of a notch left over (points)
    mag   AS SINGLE  ' the pinch since the last frame: 0.1 = 10% larger
    want  AS SINGLE  ' the zoom the fingers ask for (the canvas takes the nearest step), 0 = no pinch on
    from  AS SINGLE  ' the zoom it began at
    last  AS DOUBLE  ' TIMER(.001) of its last event
    flags AS LONG    ' what came in this frame: TRK_BEGAN ...
    spot  AS INTEGER ' what the fingers began on (TRK_spot%): theirs until they are lifted, and the glide's
    seen  AS DOUBLE  ' TIMER(.001) when fingers last moved
    panel AS INTEGER ' this frame's wheel came from fingers over a panel: never the canvas's
    eat1  AS INTEGER ' a press that came with a gesture (a tap while lifting): not one until it is let go
    eat2  AS INTEGER
END TYPE
DIM SHARED TRK AS TRACKPAD_OBJ
DIM SHARED TRK_FEED AS STRING ' QA_TRACKPAD= (run only, never saved)

DECLARE LIBRARY "../native/mac_trackpad"
    FUNCTION gj_tp_start& (BYVAL win AS _OFFSET)
    SUB gj_tp_want (BYVAL keep AS LONG)
    FUNCTION gj_tp_dx&
    FUNCTION gj_tp_dy&
    FUNCTION gj_tp_zoom&
    FUNCTION gj_tp_flags&
END DECLARE
