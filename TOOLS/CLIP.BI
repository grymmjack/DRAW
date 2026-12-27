$INCLUDEONCE
' =============================================================================
' CLIP.BI - clip layers (PLANS/CLIP-LAYERS.md, phase 1).
'
' A clip layer (LAYER_TYPE_CLIP) plays an AnimBrush across the frames: cel
' CLIP_cel_for%(f) (TOOLS/CLIP-MATH) is drawn into frame f's cell. The layer
' keeps an ordinary sheet image that CLIP_rebuild redraws from the clip, the
' way a symbol copy is rebuilt from its parent, so the render, onion skin,
' playback and every exporter (LAYERS_flatten&) read it unchanged.
'
'   Sources: the cels, copied into the document (Rick, 2026-11-12: Q1), one
'            strip image n * cw wide; shared by the clips made from them.
'   Instances: one per clip layer, found by the layer's historyId (they stay
'            when the layer is deleted, so undo brings the clip back; a save
'            writes only the ones whose layer is there).
'
' Saved in the "drCl" PNG chunk; drAw holds the layer as a plain IMAGE layer
' with its pixels, so an older DRAW sees the clip baked.
' =============================================================================
CONST CLIP_MODE_LOOP = 0
CONST CLIP_MODE_PING = 1
CONST CLIP_MODE_ONCE = 2 ' gone after the last cel (Q2)
CONST CLIP_MODE_HOLD = 3 ' stays on the last cel
CONST CLIP_MODE_REV  = 4

CONST CLIP_SRC_MAX  = 64
CONST CLIP_INST_MAX = 256
CONST CLIP_CHUNK_VERSION = 3 ' 2: + the sound cues (phase 2 K7); 3: + the lanes (phase 3 L3). An older reader stops before them

CONST CLIP_ACT_PLACE   = 2620 ' ANIM > Clip > Place AnimBrush as Clip (click a frame)
CONST CLIP_ACT_BAKE    = 2621 ' ANIM > Clip > Bake Clip to Pixels
CONST CLIP_ACT_MODE0   = 2622 ' 2622-2626: Loop / Ping-pong / Once / Hold / Reverse
CONST CLIP_ACT_FLIP_X  = 2627
CONST CLIP_ACT_FLIP_Y  = 2628
CONST CLIP_ACT_UPD_BIN = 2629 ' ANIM > Clip Layer > Update Clip from Bin (the Drawer bin its cels came from)
CONST CLIP_ACT_UPD_AB  = 2630 ' ANIM > Clip Layer > Update Clip from AnimBrush (the current AnimBrush's cels)
CONST CLIP_ACT_MAKE    = 2631 ' ANIM > Clip Layer > Make Clip from Selected Frames (pick up, cut, place)
CONST CLIP_ACT_SOURCES = 2632 ' ANIM > Clip Layer > Clip Sources... (every source, the layers using it)
CONST CLIP_ACT_SRC_PREV = 2633 ' the current clip: the previous / next source (Animation panel SOURCE row)
CONST CLIP_ACT_SRC_NEXT = 2634
CONST CLIP_ACT_SRC_RENAME = 2635 ' rename the current clip's source
CONST CLIP_ACT_SRC_LAYERS = 2636 ' select every layer using the current clip's source
CONST CLIP_ACT_PURGE   = 2637 ' ANIM > Clip Layer > Remove Unused Clip Sources
CONST CLIP_ACT_CUE_CEL  = 2638 ' ANIM > Clip Layer > Sound on This Cel... (the cel the current frame shows)
CONST CLIP_ACT_CUE_ONCE = 2639 ' ANIM > Clip Layer > Sound When the Clip Starts... (its In frame, once)
CONST CLIP_ACT_CUE_LOOP = 2640 ' ANIM > Clip Layer > Sound Each Time the Clip Starts Over... (In, and every loop)
CONST CLIP_ACT_CUE_CLEAR = 2641 ' ANIM > Clip Layer > Remove the Clip's Sounds (every cue of its source)
CONST CLIP_ACT_CUE_PREV = 2642 ' the Animation panel's sound list: the previous / next sound, remove it (K9)
CONST CLIP_ACT_CUE_NEXT = 2643
CONST CLIP_ACT_CUE_DEL  = 2644
CONST CLIP_ACT_EDIT    = 2645 ' ANIM > Clip Layer > Edit Clip Cels (a layer with cel k on frame k)
CONST CLIP_ACT_EDIT_OK = 2646 ' ANIM > Clip Layer > Apply Cel Edits (a new source; every clip on the old one moves to it)
CONST CLIP_ACT_EDIT_NO = 2647 ' ANIM > Clip Layer > Discard Cel Edits
CONST CLIP_ACT_LANE_PREV = 2648 ' phase 3 lanes: the Animation panel's LANE row < > (the lane it shows)
CONST CLIP_ACT_LANE_NEXT = 2649
CONST CLIP_ACT_KEY       = 2650 ' a key on this frame (the lane's value here)
CONST CLIP_ACT_KEY_DEL   = 2651 ' remove the key on this frame
CONST CLIP_ACT_KEY_EASE  = 2652 ' the next ease for the key at / before this frame
CONST CLIP_ACT_MOD       = 2653 ' the next modulator: OFF SINE TRIANGLE SQUARE SAW NOISE
CONST CLIP_ACT_LANE_CLR  = 2654 ' clear this lane (keys and modulator)
CONST CLIP_ACT_LANES_CLR = 2655 ' clear every lane
CONST CLIP_ACT_LANES_CPY = 2656 ' copy the clip's lanes / paste them onto another clip
CONST CLIP_ACT_LANES_PST = 2657
CONST CLIP_ACT_TINT_FG   = 2658 ' the TINT lane goes toward the foreground colour

TYPE CLIP_SRC_OBJ
    nm      AS STRING * 32
    strip   AS LONG    ' n * cw x ch, 32-bit (0 = slot free)
    n       AS INTEGER
    cw      AS INTEGER
    ch      AS INTEGER
    binSlot AS INTEGER ' the Drawer slot it came from (0 = none; Update Clip from Bin)
    gone    AS INTEGER ' Remove Unused Clip Sources took it off the list (kept for undo; never saved)
END TYPE

TYPE CLIP_INST_OBJ
    layerId  AS LONG    ' the clip layer's historyId (0 = slot free)
    src      AS INTEGER
    inF      AS INTEGER ' the first frame it shows in
    outF     AS INTEGER ' the last (0 = to the end)
    startCel AS INTEGER ' the cel on frame In
    every    AS INTEGER ' a new cel every N frames
    mode     AS INTEGER ' CLIP_MODE_*
    flipX    AS INTEGER
    flipY    AS INTEGER
    px       AS INTEGER ' the cel's top left, relative to each frame's cell
    py       AS INTEGER
    dirty    AS INTEGER ' rebuild at the next CLIP_tick%
    tint     AS _UNSIGNED LONG ' the colour the TINT lane goes toward (phase 3)
    aa       AS INTEGER ' its cels turn and scale with soft edges (a new clip: as the AA button)
END TYPE

' Sound cues (phase 2 K7): a source's sounds - one plays whenever cel k
' shows (CEL), or when the clip starts (ONCE: its In frame; LOOP: and each
' time its cels start over). Every clip on the source plays them; the clip
' layer's undo state (CLIP_state$) carries its source's cues. The paths are
' kept as picked and found the way soundtrack files are (ANIM_SND_resolve$).
CONST CLIP_CUE_MAX = 128
CONST CLIP_CUEK_CEL  = 0
CONST CLIP_CUEK_ONCE = 1
CONST CLIP_CUEK_LOOP = 2
DIM SHARED CLIP_CUE_N AS INTEGER
DIM SHARED CLIP_CUE_SRC(1 TO CLIP_CUE_MAX) AS INTEGER
DIM SHARED CLIP_CUE_KIND(1 TO CLIP_CUE_MAX) AS INTEGER
DIM SHARED CLIP_CUE_CELN(1 TO CLIP_CUE_MAX) AS INTEGER ' CEL: the cel (1-based); else 0
DIM SHARED CLIP_CUE_PATH(1 TO CLIP_CUE_MAX) AS STRING
' What plays them (K8): CLIP_cues_gen_sync (from ANIM_SND_sync, every tick)
' makes them generated soundtrack clips (ANIM_SC_MAX + 1 ..) when anything
' they hang on changed - the clips, the cues, a layer shown / hidden, the
' frames' timing. A hidden clip layer (or one in a hidden group) is silent.
DIM SHARED CLIP_CUE_PICK AS INTEGER ' the sound the panel's list shows (1.. of the current clip's source)
DIM SHARED CLIP_CUE_GSIG AS STRING
DIM SHARED CLIP_CUE_GFULL AS INTEGER ' the last make ran out of room (ANIM_GC_MAX): said once

' Keyframe lanes (phase 3, PLANS/KEYFRAME-LANES.md): per instance and lane,
' the keys (TOOLS/CLIP-MATH CLIP_lk*: 8 bytes each, frames from In) and a
' modulator ("" = none, else CLIP_mod_pack$: kind, shape, amount, period,
' phase, seed). CLIP_state$ carries them, so every clip undo record does.
CONST CLIP_LANES = 11
CONST CLIP_LANE_X = 1, CLIP_LANE_Y = 2, CLIP_LANE_SX = 3, CLIP_LANE_SY = 4, CLIP_LANE_ROT = 5
CONST CLIP_LANE_OP = 6, CLIP_LANE_TINT = 7, CLIP_LANE_PVX = 8, CLIP_LANE_PVY = 9
CONST CLIP_LANE_VOL = 10, CLIP_LANE_PAN = 11
CONST CLIP_LANE_BLEND = 12 ' a pixel layer's blend mode per frame (a BLEND_* value, stepped: every key a hold; TOOLS/LAYER-LANES - not on a clip or a group)
' Effect lanes (Rick 2026-11-16 "Blur lane / Pixelate lane / Invert lane / Noise lane"): baked
' into a layer's display copy per frame cell after its move (LL_build: pixelate, blur, noise,
' invert), added on demand (+ LANE). On pixel layers and groups (a group's apply to each of its
' layers), not on a clip.
CONST CLIP_LANE_BLUR = 13     ' blur amount, px (0..64): radius (BOX / GAUSSIAN), length (MOTION / FOLLOW), smear at the far corner (ZOOM / SPIN)
CONST CLIP_LANE_PIXELATE = 14 ' block size, px (1..64; 1 = none)
CONST CLIP_LANE_INVERT = 15   ' 0..100 % toward the inverted colours
CONST CLIP_LANE_NOISE = 16    ' 0..100 grain; a new grain every frame, or held from a key (CLIP_KF_FROZEN)
' The BLUR lane's properties (Rick 2026-11-17: "allow motion blur - and controls for blur amount
' and blur direction"; "all the blurs we have in draw, and their properties"): the Blur dialog's
' types (IMAGE_ADJ_blur_typed_at&) plus FOLLOW - a motion blur along the layer's own X / Y move.
CONST CLIP_LANE_BLURTYPE = 17 ' stepped like BLEND: a CLIP_BLUR_* (no keys = BOX)
CONST CLIP_LANE_BLURANG = 18  ' MOTION's direction, degrees (0 = right, 90 = up)
CONST CLIP_LANE_LAST = 18     ' the highest lane id (a sub-lane's parent is 1..CLIP_LANE_LAST)
CONST CLIP_BLUR_BOX = 0, CLIP_BLUR_GAUSS = 1, CLIP_BLUR_MOTION = 2, CLIP_BLUR_ZOOM = 3, CLIP_BLUR_SPIN = 4, CLIP_BLUR_FOLLOW = 5
CONST CLIP_BLUR_TYPES = 6
CONST CLIP_EASE_LINEAR = 0, CLIP_EASE_IN = 1, CLIP_EASE_OUT = 2, CLIP_EASE_INOUT = 3, CLIP_EASE_HOLD = 4
' A key's modulator flags, over its ease in the same 2 bytes (CLIP_lk_e% = the
' low 4 bits, CLIP_lk_fl% the rest): what the lane's modulator does over the
' span from this key to the next. 0 = on, repeating, on the lane's own clock
' (every key before these existed). Rick 2026-11-16: "Modulator one-shot toggle
' per keyframe (off = the modulator repeats)".
CONST CLIP_KF_MODOFF = 16  ' no modulator over this span
CONST CLIP_KF_ONESHOT = 32 ' one cycle from the key, then flat
CONST CLIP_KF_RETRIG = 64  ' the wave restarts at the key (one-shot always does)
CONST CLIP_KF_FROZEN = 128 ' the NOISE lane: the grain holds still from this key (else a new grain every frame)
CONST CLIP_KF_MASK = 240
' A modulator's sub-lanes (Rick 2026-11-16: "Modulator frequency lane",
' "Modulator amplitude lane"): virtual lane ids under lane L - L + 100 its
' FREQUENCY (frames per cycle over time), L + 200 its AMPLITUDE (the amount over
' time). Their keys live in the modulator's pack (bytes 29+, CLIP_mod_sub$), so
' undo, files and copies carry them with it; no modulator, no sub-lanes.
CONST CLIP_SUB_FREQ = 100
CONST CLIP_SUB_AMP = 200
DIM SHARED CLIP_LN_KEYS(1 TO CLIP_INST_MAX, 1 TO CLIP_LANES) AS STRING
DIM SHARED CLIP_LN_MOD(1 TO CLIP_INST_MAX, 1 TO CLIP_LANES) AS STRING
DIM SHARED CLIP_LANE_PICK AS INTEGER ' the lane the Animation panel shows (1..CLIP_LANES)
CLIP_LANE_PICK = 1
DIM SHARED CLIP_LANES_CLIPBOARD AS STRING ' Copy Lanes (a CLIP_lanes_blob$; "" = nothing copied)
DIM SHARED CLIP_PLACE_SRC AS INTEGER ' CLIP_place_core% takes this source (0 = the AnimBrush's); Move Brush > Apply as Clip
DIM SHARED CLIP_PLACE_MVB AS INTEGER ' CLIP_place_core% gives the new clip the Move Brush's move as lanes (MVB_clip_lanes)
DIM SHARED CLIP_SRC(1 TO CLIP_SRC_MAX) AS CLIP_SRC_OBJ
DIM SHARED CLIP_INST(1 TO CLIP_INST_MAX) AS CLIP_INST_OBJ
DIM SHARED CLIP_SRC_N AS INTEGER  ' highest source slot in use
DIM SHARED CLIP_INST_N AS INTEGER ' highest instance slot in use
DIM SHARED CLIP_SIG AS STRING     ' the frame layout the clip layers were last built for
DIM SHARED CLIP_KEY AS LONG       ' the panel press CLIP_set belongs to (0 = none): a held drag is one undo step
DIM SHARED CLIP_LAST_KEY AS LONG, CLIP_LAST_REC AS INTEGER
DIM SHARED CLIP_DRAG_SLOT AS INTEGER ' a lightbox pane drag of a clip layer (the Move tool): its slot, 0 = none
DIM SHARED CLIP_DRAG_BEFORE AS STRING, CLIP_DRAG_X0 AS INTEGER, CLIP_DRAG_Y0 AS INTEGER
DIM SHARED CLIP_DRAG_KX AS STRING, CLIP_DRAG_KY AS STRING ' its X / Y keys at the press; CLIP_DRAG_REL >= 0 = the drag keys that frame (L6)
DIM SHARED CLIP_DRAG_REL AS INTEGER
DIM SHARED CLIP_XS_KEY AS LONG ' the X-sheet bar's press keys (negative: never an Animation panel press's)
DIM SHARED CLIP_PLACING AS INTEGER ' 1 = Place as Clip waits for a click, 2 = placed, waiting for the release
' Edit Clip Cels (phase 2 K10a): an ordinary image layer, "Cels of <name>",
' with cel k drawn into frame k's cell at (px, py); Apply reads them back.
' Kept by the layer's historyId (never cleared on Apply, so an undo of the
' Apply leaves the layer editable again). HID: the clip layers it hid (MKL$ ids).
CONST CLIP_ED_MAX = 16
DIM SHARED CLIP_ED_N AS INTEGER
DIM SHARED CLIP_ED_ID(1 TO CLIP_ED_MAX) AS LONG
DIM SHARED CLIP_ED_SRC(1 TO CLIP_ED_MAX) AS INTEGER
DIM SHARED CLIP_ED_PX(1 TO CLIP_ED_MAX) AS INTEGER
DIM SHARED CLIP_ED_PY(1 TO CLIP_ED_MAX) AS INTEGER
DIM SHARED CLIP_ED_HID(1 TO CLIP_ED_MAX) AS STRING
