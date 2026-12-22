#!/bin/bash
# =============================================================================
# draw-string-step-export.sh — QA test: the step-through and the rest of DRAW
# (PLANS/DRAW-STRING.md EX4; TOOLS/DRAW-STR-RUN DSTRX_step_pause / _resume around every
# command, DSTRX_cur_vals$, DSTRX_render's step on the frame on show).
#   1. stepping at R10 of "C4 R10 D10 L10 U10": Copy Merged puts the WHOLE square on the
#      clipboard (40 px of colour 4), not the ghost - and the step-through goes on (h 2)
#   2. a layer drawn frame by frame (REVEAL EVEN over 3 frames): stepping shows on the
#      frame on show - the pen in that frame's cell; Next Frame: the pen one cell over,
#      still at h 2; STOP: not stepping
# Dump: DSPX on h n playing speed markA markB penX penY angle; ANIM active count current W H.
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE DOCK_DUMP=QA/.dock-dump.txt DRAW_STRING_PANEL=TRUE DRAW_STRING_STEP_SPEED=20
# QA-TIMEOUT: 300
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== DRAW STRING step-through + exports, frames ==="
D="$DRAW_ROOT/QA/.dock-dump.txt"
TC="$(mktemp -d /tmp/draw-qa-dsse-XXXXXX)"
cp "$DRAW_ROOT/ASSETS/PALETTES/EGA (16).GPL" "$TC/ega.gpl"; EGA="$TC/ega.gpl" # (a path with no blanks: DRAW_EXTRA_ARGS is split on them)

dl() { grep -m1 "^$1 " "$D" | cut -d' ' -f2-; }
st() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ds_cmd() {
    local try ok=0
    for try in 1 2 3; do
        park_mouse; key question; wait_for 1.0 "Command palette"
        grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
        st; grep -q '^POPUP cmdpalette' "$D" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { info "no palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "Filtered"
    key Return; wait_for 1.0 "$1"
}
btn() { # transport button $1 (1 |< 2 < 3 > 4 IN 5 OUT 6 >| 7 PLAY 8 STOP)
    local x y w h
    read -r x y w h <<< "$(grep -m1 "^DSPB $1 " "$D" | cut -d' ' -f3-)"
    [[ -n "$h" ]] || { info "no DSPB $1"; return 1; }
    click $(( x + w / 2 )) $(( y + h / 2 )); wait_for 0.4 "transport $1"
}
step() { read -r SON SH SN SPL SSP SMA SMB SPX SPY SANG <<< "$(dl DSPX)"; }
red() { # pixels of EGA colour 4 (170, 0, 0) in PNG $1
    magick "$1" -alpha off -fill black +opaque 'rgb(170,0,0)' -fill white -opaque 'rgb(170,0,0)' -threshold 50% -format '%[fx:round(mean*w*h)]' info: 2>/dev/null
}

# -- 1. Copy Merged while stepping --
draw_quit; draw_settle
DRAW_EXTRA_ARGS="--new vga --new-set WIDTH=64 --new-set HEIGHT=48 --palette $EGA --draw-string C4R10D10L10U10 --draw-string-set X=10 --draw-string-set Y=10"
draw_launch 15; wait_for 1.5 "launched"; assert_no_crash
st
btn 1; btn 3; btn 3; st; step
info "stepping: on $SON h $SH of $SN, pen $SPX,$SPY"
[[ "$SON" == 1 && "$SH" == 2 ]] && pass "stepping at h 2 (R10) of $SN" || fail "step state: [$(dl DSPX)]"
if [[ -n "${QA_IN_XVFB:-}" ]] && command -v xclip >/dev/null; then # offscreen only: never the user's own clipboard
    ds_cmd "copy merged"; st
    timeout 3 xclip -selection clipboard -o -t image/png > "$TC/clip.png" 2>/dev/null
    n=$(red "$TC/clip.png")
    [[ "$n" == 40 ]] && pass "Copy Merged while stepping: the whole square (40 px of colour 4)" || fail "clipboard: $n px of colour 4 (want 40; the ghost would give 11)"
    step
    [[ "$SON" == 1 && "$SH" == 2 ]] && pass "... and the step-through goes on (h $SH)" || fail "after Copy Merged: [$(dl DSPX)]"
else
    info "Copy Merged: skipped (onscreen run - the clipboard is the user's)"
fi
btn 8; st; step
[[ "$SON" == 0 ]] && pass "STOP: not stepping" || fail "STOP: [$(dl DSPX)]"
assert_no_crash

# -- 2. frame by frame (REVEAL EVEN over 3 frames) --
draw_quit; draw_settle
DRAW_EXTRA_ARGS="--new vga --new-set WIDTH=64 --new-set HEIGHT=48 --new-set FRAMES=3 --palette $EGA --draw-string C4R10D10L10U10 --draw-string-set X=10 --draw-string-set Y=10 --draw-string-set REVEAL=EVEN"
draw_launch 15; wait_for 1.5 "launched"; assert_no_crash
st
read -r _ AN ACUR AFW _ <<< "$(dl ANIM)"
info "ANIM: $AN frames, frame $ACUR, ${AFW} px wide"
btn 1; btn 3; btn 3; st; step
X1=$SPX; Y1=$SPY
info "frame $ACUR: on $SON h $SH, pen $X1,$Y1"
[[ "$SON" == 1 && "$SH" == 2 && "$AN" == 3 ]] && pass "stepping a layer drawn frame by frame: h 2 on frame $ACUR (pen $X1,$Y1)" || fail "frames step: [$(dl DSPX)] ANIM [$(dl ANIM)]"
ds_cmd "next frame"; st; st; step
read -r _ _ ACUR2 _ <<< "$(dl ANIM)"
info "frame $ACUR2: on $SON h $SH, pen $SPX,$SPY"
[[ "$ACUR2" == 2 && "$SON" == 1 && "$SH" == 2 ]] && pass "Next Frame: still stepping at h 2, now on frame 2" || fail "after Next Frame: ANIM [$(dl ANIM)] DSPX [$(dl DSPX)]"
dx=$(awk -v a="$SPX" -v b="$X1" 'BEGIN{print a - b}'); dy=$(awk -v a="$SPY" -v b="$Y1" 'BEGIN{print a - b}')
[[ "$dx" != 0 || "$dy" != 0 ]] && [[ "$dx" == "$AFW" || "$dy" != 0 ]] && pass "the pen is in frame 2's cell (moved $dx,$dy)" || fail "the pen did not follow the frame: $X1,$Y1 -> $SPX,$SPY (frame width $AFW)"
btn 8; st; step
[[ "$SON" == 0 ]] && pass "STOP: not stepping" || fail "STOP: [$(dl DSPX)]"
assert_no_crash
rm -rf "$TC"
draw_quit
DRAW_EXTRA_ARGS=""
info "=== DRAW STRING step-through + exports PASSED ==="
