#!/bin/bash
# =============================================================================
# retouch-ring-outside.sh - QA test: a retouch tool's ring stays round the pointer far off the canvas
#   (it stopped at the edge of the canvas + its margin while the pointer went on, 2026-12-29)
#   1. round brush and square brush, left of the canvas and above it: the ring is where the pointer is, and
#      gone from where it was
#   2. CLONE's cross goes along; back over the canvas all is as before: a dab lands under the pointer
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt RETOUCH_TOOL=PIXELATE RETOUCH_SHAPE=ROUND RETOUCH_RADIUS=6 RETOUCH_FEATHER=0 RETOUCH_PREVIEW=TRUE RETOUCH_STRENGTHS=100,100,50,50,100,100,100,100
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== a retouch tool's ring off the canvas ==="
DOC="$VX/doc.draw"
magick -size 40x30 pattern:gray50 -fill '#4080C0' -draw 'rectangle 20,0 39,29' -type TrueColor "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; vx_relaunch "$DOC"
seen() { grep -m1 '^RTCH ' "$VX_DUMP" | awk '{print $(NF-1), $NF}'; }
rest() { hover $(( $1 + 1 )) "$2"; sleep 0.1; hover "$1" "$2"; wait_real 0.4 "there"; }
# ring X1 Y1 X2 Y2 what: the pointer at 1, then at 2: the picture round 1 must change
ring() {
    local a u
    rest "$1" "$2"; snap_region $(( $1 - 24 )) $(( $2 - 24 )) 48 48 "ring-a"; a="$SNAP_RESULT"; u="$(seen)"
    rest "$3" "$4"; snap_region $(( $1 - 24 )) $(( $2 - 24 )) 48 48 "ring-b"
    assert_regions_differ "$a" "$SNAP_RESULT" "$5: the ring is round the pointer, and goes with it"
    [[ "$u" != "$(seen)" ]] && pass "$5: $u, then $(seen)" || fail "$5: it stays at $u"
}
vx_cmd "Retouch: Pixelate"; vx_settle
vn_at 20 15; CX0=$AX; CY0=$AY
L1=$(( CX0 - 200 )); L2=$(( CX0 - 280 )); T1=$(( CY0 - 130 )); T2=$(( CY0 - 180 ))
ring $L1 $CY0 $L2 $CY0 "round, left of the canvas"; screenshot "ring-left"
ring $CX0 $T1 $CX0 $T2 "round, above it"
key ']'; vx_settle
rest $L1 $CY0; a="$(seen)"; vn_at 20 15; rest $AX $AY; w "$(seen)" "20 15" "over the canvas: the pixel under the pointer"
mouse_down $AX $AY 1; sleep 0.15; mouse_up 1; wait_for 0.4 "dab"; vx_settle
w "$(grep -m1 '^RTCH ' "$VX_DUMP" | cut -d' ' -f15)" "1" "a dab there is one stroke"
vx_cmd "Retouch: Clone"; vx_settle; vn_at 5 5; with_mods alt click $AX $AY; vx_settle
ring $L1 $CY0 $L2 $CY0 "CLONE"
assert_no_crash
