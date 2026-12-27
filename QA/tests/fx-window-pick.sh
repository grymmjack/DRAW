#!/bin/bash
# =============================================================================
# fx-window-pick.sh — QA test: the effect window (GUI/FX-WINDOW), its lists and clicks on the
# preview.
#   1. PINCH / BULGE: a click on the preview puts the center there, a drag moves the picture and
#      does not; MIDDLE takes it back; the window opens without a point, Ctrl+F keeps it
#   2. REMOVE BACKGROUND: a click takes that color of the picture; OK removes it, one undo step
#   3. MOSAIC: SHAPE is a list, SEED shows for VORONOI and RANDOM only, GROUT's rows with GROUT
#   4. steps recorded before the window: TEXMIX is MIX, a switch at -1 is the second choice
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder and a picture of its own)
# =============================================================================
info "=== Effect window: lists, clicks on the preview ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_sweep_start
at() { fx_box PREVIEW; click $(( BX + BW * $1 / 100 )) $(( BY + BH * $2 / 100 )); wait_for 0.3 "the picture"; fx_idle; }

# --- 1. the point ---
fx_open "pinch / bulge..." PINCH; fx_after "fxk-0"; A="$SNAP_RESULT"
fx_is "$(fx_v CENTER)" "" "no point at first"
at 75 50; C="$(fx_v CENTER)"; screenshot "fxk-point"
[[ "$C" =~ ^[0-9]+,[0-9]+$ ]] && (( ${C%,*} > 170 && ${C%,*} < 260 && ${C#*,} > 80 && ${C#*,} < 120 )) && pass "a click: the point is $C" || fail "a click: the point is '$C'"
fx_after "fxk-1"; assert_regions_differ "$A" "$SNAP_RESULT" "the preview bulges there"
fx_box PREVIEW; drag $(( BX + BW * 3 / 4 )) $(( BY + BH / 4 )) $(( BX + BW * 3 / 4 - 30 )) $(( BY + BH / 4 )); wait_for 0.3 "moved"; fx_idle
fx_is "$(fx_v CENTER)" "$C" "a drag moves the picture, not the point"
fx_click USE_CENTER; fx_is "$(fx_v CENTER)" "" "MIDDLE: no point"
at 75 50; C="$(fx_v CENTER)"; fx_doc; H0=$H_CUR
fx_click OK; wait_for 0.4 "applied"; fx_doc; fx_is "$H_CUR" $(( H0 + 1 )) "OK: one undo step"
snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "fxk-ok"; ONE="$SNAP_RESULT"
key ctrl+z; wait_for 0.4 "undo"; key ctrl+f; wait_for 0.8 "Ctrl+F"
snap_region $(( CANVAS_CX - 80 )) $(( CANVAS_CY - 60 )) 160 120 "fxk-again"; assert_regions_same "$ONE" "$SNAP_RESULT" "Ctrl+F: the same point"
key ctrl+z; wait_for 0.4 "undo"
fx_open "pinch / bulge..." PINCH; fx_is "$(fx_v CENTER)" "" "opened again: no point"; key Escape; wait_for 0.3 "closed"

# --- 2. the color ---
fx_open "remove background..." REMOVE-BACKGROUND; fx_is "$(fx_v COLOR)" BG "the color is BG's at first"
at 90 50; fx_is "$(fx_v COLOR)" "#3080E0" "a click on the circle: its blue"; screenshot "fxk-color"
fx_after "fxk-rb0"; assert_regions_same "$FX_PLAIN" "$SNAP_RESULT" "FROM THE EDGES ONLY: the circle joins no edge, it stays"
fx_click CONTIGUOUS; fx_after "fxk-rb"; assert_regions_differ "$FX_PLAIN" "$SNAP_RESULT" "the preview: it is gone"
fx_doc; H0=$H_CUR; fx_click OK; wait_for 0.4 "applied"; fx_doc; fx_is "$H_CUR" $(( H0 + 1 )) "OK: one undo step"
key ctrl+f; wait_for 0.6 "again"; fx_doc; fx_is "$H_CUR" $(( H0 + 1 )) "Ctrl+F with none of that color left: no undo step"
key ctrl+z; wait_for 0.4 "undo"
fx_open "remove background..." REMOVE-BACKGROUND; at 90 50; fx_box MIX || fx_click MIXFOLD; fx_type MIX 0
fx_click OK; wait_for 0.4 "applied"; fx_doc; fx_is "$H_CUR" "$H0" "MIX 0: no undo step"

# --- 3. the list ---
fx_open "mosaic / tessellate..." MOSAIC; fx_after "fxk-m0"; A="$SNAP_RESULT"
fx_box N_MOSEED && fail "SEED shows for SQUARE" || pass "SQUARE: no SEED"
fx_click MOSHAPE; for i in 1 2 3 4; do key Down; wait_for 0.1 "down"; done; key Return; wait_for 0.3 "picked"; fx_idle
fx_is "$(fx_v MOSHAPE)" 4 "VORONOI picked"; fx_is "$FX_ON" 1 "Enter picked, the window stays"
fx_box N_MOSEED && pass "VORONOI: SEED shows" || fail "VORONOI: no SEED"
fx_after "fxk-m1"; assert_regions_differ "$A" "$SNAP_RESULT" "the preview follows"
fx_box N_GSZ && fail "GROUT SIZE shows with GROUT off" || pass "GROUT off: no GROUT SIZE"
fx_click GROUTON; fx_box N_GSZ && fx_box COLOR && pass "GROUT on: its size and color" || fail "GROUT on: no size or color"
screenshot "fxk-mosaic"; key Escape; wait_for 0.3 "closed"
assert_no_crash
draw_quit; draw_settle

# --- 4. old recordings ---
W="$(mktemp -d /tmp/draw-qa-fxk-XXXXXX)"; mkdir "$W/acts" "$W/home"; : > "$W/acts/.seeded"
one() { printf 'SET 1 1 T\nACTION 1 1 A\nSTEP %s 1 0 x\n' "$2"; shift 2; printf 'PARAM %s\n' "$@"; }
play() { # NAME ID PARAMS...
    one "$@" > "$W/acts/T.dact"
    ( cd "$DRAW_ROOT" && HOME="$W/home" XDG_CONFIG_HOME="$W/home/c" APPDATA="$W/home/c" XDG_DATA_HOME="$W/home/d" DRAW_DATA_DIR="$W/home/d/DRAW" XDG_CACHE_HOME="$W/home/k" LOCALAPPDATA="$W/home/k" timeout --foreground -k 5 60 "$DRAW_BIN" "$FX_PIC" --option "ACTIONS_DIR=$W/acts" --action T/A --export "$W/$1.png" </dev/null >"$W/$1.txt" 2>&1 )
    [[ -f "$W/$1.png" ]] || fail "$1: $(tail -1 "$W/$1.txt")"
}
ae() { magick compare -metric AE "$W/$1.png" "$W/$2.png" null: 2>&1 | awk '{print $1}'; }
play full 2272 P1=8; play old 2272 P1=8 TEXMIX=40; play new 2272 P1=8 MIX=40
fx_is "$(ae old new)" 0 "BRICK WALL: TEXMIX=40 is MIX 40"
[[ "$(ae old full)" != 0 ]] && pass "... not the whole effect" || fail "TEXMIX=40 did nothing"
play down 2126 HEIGHT=6 DIRECTION=-1; play down1 2126 HEIGHT=6 DIRECTION=1; play up 2126 HEIGHT=6 DIRECTION=0
fx_is "$(ae down down1)" 0 "BEVEL: DIRECTION=-1 is DOWN"
[[ "$(ae down up)" != 0 ]] && pass "... not UP" || fail "DIRECTION did nothing"
rm -rf "$W"
draw_launch 15; wait_for 1.0 "DRAW up"
fx_sweep_end
info "=== done ==="
