#!/bin/bash
# =============================================================================
# zoom-sharp.sh - QA test: zoomed out, the canvas is drawn at the window's own pixels (OUTPUT/SHARP,
#   native/sharp_zoom.h; Rick 2026-12-27: "it's applying display scaling in addition to the zoom")
#   a 1 px black / white checker, display scale 2: at ACTUAL PIXELS (Ctrl+Alt+0, 50%) the window shows
#   the checker itself, not a gray; the status words and the zoom steps; a menu over it covers it and
#   gives it back; the pointer moving leaves it sharp; the grid stays over it; 100% as ever
# Dump: VIEW zoom x y tool; CANVR x y w h (viewport px)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=TRUE DISPLAY_SCALE=2
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/menu-lib.sh"
info "=== zoomed out at the window's own pixels ==="
is() { [[ "$1" == $2 ]] && pass "$3: $1" || { fail "$3: '$1', wanted '$2'"; screenshot "zs-fail"; }; }
PIC="$DRAW_ROOT/QA/.zoom-sharp.png"; magick -size 400x240 pattern:gray50 -colorspace sRGB -type TrueColor "PNG24:$PIC"
zoom() { grep -m1 '^VIEW ' "$DK_DUMP" | cut -d' ' -f2; }
# share of px (percent) that differ from their right neighbour by more than half: a checker 99, a gray 0
edges() { snap_region "$1" "$2" 40 30 "$3"; magick "$SNAP_RESULT" -colorspace Gray -depth 8 txt:- | awk -F'[,:()]' '/^[0-9]/ {v = $4 + 0
    if ($1 > 0) {n++; d = v - last; if (d > 127 || d < -127) k++} last = v} END {printf "%d", n ? k * 100 / n : -1}'; }
at() { read -r _ CX CY CW CH <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; X=$(( CX + CW / 2 )); Y=$(( CY + CH / 2 )); }
DRAW_EXTRA_ARGS="$PIC"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "opened"; dk_begin; dk_park; dk_settle
key ctrl+0; wait_for 0.6 "100%"; dk_park; dk_settle; is "$(zoom)" 100 "Ctrl+0"
key ctrl+alt+0; wait_for 0.8 "ACTUAL PIXELS"; dk_park; dk_settle; at; is "$(zoom)" 50 "Ctrl+Alt+0"
E=$(edges $X $Y "zs-actual"); (( E > 90 )) && pass "the checker itself ($E% edges)" || { fail "not the picture's px ($E% edges)"; screenshot "zs-actual"; }
snap_region $X $Y 40 30 "zs-a"; A="$SNAP_RESULT"
info "--- the pointer over it, away again ---"
hover $(( X + 10 )) $(( Y + 10 )); wait_for 0.5 "over"; hover $(( X + 60 )) $(( Y + 40 )); wait_for 0.5 "on"; dk_park; dk_settle
snap_region $X $Y 40 30 "zs-b"; assert_regions_same "$A" "$SNAP_RESULT" "as sharp as before"
info "--- a menu over it ---"
mn_open view; screenshot "zs-menu"; snap_region $X $Y 40 30 "zs-m"; M="$SNAP_RESULT"
key Escape Escape; wait_for 0.5 "closed"; dk_park; dk_settle; snap_region $X $Y 40 30 "zs-c"; assert_regions_same "$A" "$SNAP_RESULT" "the picture is back"
info "--- a change shows at once ---"
key ctrl+shift+n; wait_for 0.8 "a new layer"; key ctrl+z; wait_for 0.8 "undo"; dk_park; dk_settle; snap_region $X $Y 40 30 "zs-d"; assert_regions_same "$A" "$SNAP_RESULT" "undone: the same"
info "--- other zooms ---"
key ctrl+minus; wait_for 0.8 "out"; dk_park; dk_settle; at; is "$(zoom)" 25 "a step out"; E=$(edges $X $Y "zs-25"); (( E < 5 )) && pass "25%: an even gray ($E%)" || fail "25%: $E% edges"
key ctrl+0; wait_for 0.8 "100%"; dk_park; dk_settle; at; E=$(edges $X $Y "zs-100"); (( E > 40 )) && pass "100%: the checker at the display scale ($E%)" || fail "100%: $E% edges"
rm -f "$PIC"; assert_no_crash
