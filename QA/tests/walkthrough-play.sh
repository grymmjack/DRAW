#!/bin/bash
# =============================================================================
# walkthrough-play.sh - QA test: a walkthrough played in DRAW (GUI/WALK-WINDOW, TOOLS/WALK-SHOW)
#   1. SHOW LIVE as saved shows nothing while nothing is recorded; KEYS ON THE SCREEN: a key shows in the canvas's corner and goes again; recorded with it on, it is
#      not in the recording
#   2. STOP opens the recording: it plays; the arrows step, Home / End jump
#   3. at Ctrl+Z the keys box shows it, at Ctrl + wheel that; KEYS off, PLACE each change the picture (the look: walkthrough-look.sh)
#   4. RESET; DONE keeps the settings for the next time. The keys on the screen went with the recording,
#      RECORD still knows SHOW LIVE
#   5. OPEN... by its path; a file that is none is refused; DELETE... asks and deletes
# Dump <dump>.artw: ARTWX frame ms length  boxes w x y scale  tenths-of-a-ms |keys|command (only while it stands still)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE ANTIALIAS=FALSE CANVAS_RECORDING=FALSE WALK_AREA=0 WALK_FPS=30 WALK_COUNTDOWN=0 WALK_LIVE=1 WALK_ZOOM=OFF|2.5|0.8|1.0|4|NEEDED WALK_SHOW=15 WALK_PLACE=2 WALK_KEYS_LOOK=DRAW|24|CENTER|FFFFFF|2B2B2B|8D8DEC|3|75|BOX|WEDGE|NONE|SHARP WALK_BUBBLE_LOOK=DRAW|24|LEFT|FFEC8B|2B2B2B|8D8DEC|3|100|BOX|WEDGE|NONE|SMOOTH
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/art-window-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
info "=== A walkthrough is played ==="
WP_DIR="$(mktemp -d /tmp/draw-qa-walkp-XXXXXX)"
wp_x() { aw_read; WX="$(sed -n 's/^ARTWX //p' <<< "$AW")"; read -r X_F X_T X_LEN X_W X_X X_Y X_K X_MS _ <<< "${WX%%|*}"; X_INK="$(cut -d'|' -f2 <<< "$WX")"; X_DID="$(cut -d'|' -f3 <<< "$WX")"; }
wp_shot() { wait_for 0.3 "drawn"; aw_read; aw_box SHOWN; snap_region "$BX" "$BY" "$BW" "$BH" "$1"; }
is() { if [[ "$2" == "$3" ]]; then pass "$1: $2"; else fail "$1: $2, not $3"; fi; }
DX=$CANVAS_CX; DY=$CANVAS_CY
park() { hover "$DX" "$DY"; wait_for 0.3 "parked"; }

info "--- 1. keys on the screen, and not in the recording"
corner() { snap_region 145 380 200 110 "$1"; }
park; corner "saved-none"; none="$SNAP_RESULT"; key b; wait_for 0.4 "nothing"; corner "saved-key"; assert_regions_same "$none" "$SNAP_RESULT" "SHOW LIVE is saved, nothing records: no keys"
aw_cmd "Walkthrough: Keys on"; park; wait_real 2 "the last key is gone"
corner "live-none"; none="$SNAP_RESULT"
key b; wait_for 0.4 "shown"; corner "live-key"; assert_regions_differ "$none" "$SNAP_RESULT" "B shows in the corner"
snap_region 0 0 "$VP_W" "$VP_H" "live-window"
wait_real 2.2 "the key is gone"; corner "live-gone"; assert_regions_same "$none" "$SNAP_RESULT" "and goes by itself"
with_mods shift corner "live-shift"; assert_regions_differ "$none" "$SNAP_RESULT" "Shift held shows"
wait_real 0.5 "let go"; corner "live-shift-gone"; assert_regions_same "$none" "$SNAP_RESULT" "and goes when it is let go"
ctrl_scroll_up "$DX" "$DY"; corner "live-wheel"; assert_regions_differ "$none" "$SNAP_RESULT" "Ctrl + the wheel shows"; ctrl_scroll_down "$DX" "$DY"; wait_real 2.2 "gone"
key ctrl+alt+w; aw_wait WALK_RECORD; is "SHOW LIVE = ALL" "$(aw_v LIVE)" 3; aw_click OK; wait_for 0.6 "it records"
key b; wait_for 0.4 "B"; drag $(( DX - 40 )) $(( DY - 10 )) $(( DX + 40 )) "$DY"; wait_for 0.5 "a stroke"
key ctrl+z; wait_for 0.6 "undone"; wait_real 1.8 "read"; ctrl_scroll_up "$DX" "$DY"; wait_for 0.4 "a larger brush"; ctrl_scroll_down "$DX" "$DY"; wait_for 0.4 "a smaller one"; click "$DX" "$DY"; wait_for 0.5 "a dab"; wait_real 1.8 "nothing shows"
key F7; wait_real 1.8 "symmetry on"; key F8; wait_real 1.8 "and off"

info "--- 2. STOP opens it"
key ctrl+alt+w; aw_wait WALKTHROUGH; snap_region 0 0 "$VP_W" "$VP_H" "walk-playing"
aw_click PLAY; wp_x; (( X_LEN > 3000 )) && pass "it is $X_LEN ms long" || fail "its length: $X_LEN"
name="$(aw_v SUM1)"; info "$name: $(aw_v SUM2); a picture takes $X_MS / 10 ms to show"
key Home; wait_for 0.4 "the start"; wp_x; is "Home" "$X_T" 0; f0=$X_F
key Right; wait_for 0.3 "on"; wp_x; is "Right: the next picture" "$X_F" $(( f0 + 1 ))
key End; wait_for 0.4 "the end"; wp_x; is "End" "$X_T" "$X_LEN"
aw_read; [[ "$(aw_v TIMETEXT)" =~ ^0:00:([0-9][0-9]\.[0-9])\ /\ 0:00:([0-9][0-9]\.[0-9])$ && "${BASH_REMATCH[1]}" == "${BASH_REMATCH[2]}" ]] && pass "the time as h:mm:ss: $(aw_v TIMETEXT)" || fail "the time: $(aw_v TIMETEXT)"
key Left; wait_for 0.3 "back"; wp_x; (( X_T < X_LEN )) && pass "Left: back" || fail "Left did nothing"
key space; wait_for 0.3 "plays"; aw_read; is "Space plays" "$AW_PLAY" 1; key space; wait_for 0.3 "stands"; aw_read; is "Space again" "$AW_PLAY" 0

info "--- 3. what is on top"
key Home; wait_for 0.3 "the start"
for (( i = 0; i < 80; i++ )); do wp_x; [[ "$X_INK" == "CTRL+Z" && "$X_DID" == Undo ]] && break; key Right; wait_for 0.12 "on"; done
is "the keys at Ctrl+Z" "$X_INK / $X_DID" "CTRL+Z / Undo"
wp_shot "keys-on"; a="$SNAP_RESULT"
aw_click S_KEYS; wp_shot "keys-off"; assert_regions_differ "$a" "$SNAP_RESULT" "KEYS off"; aw_click S_KEYS
wp_shot "keys-on-again"; assert_regions_same "$a" "$SNAP_RESULT" "KEYS on again"
wp_x; (( X_X > 100 && X_X < 400 )) && pass "the boxes are in the canvas's corner: $X_X" || fail "the boxes are at $X_X"
x0=$X_X; aw_click P_X_1; wp_x; (( X_X > x0 )) && pass "RIGHT: from $x0 to $X_X" || fail "RIGHT: $x0, $X_X"
y0=$X_Y; aw_click P_Y_0; wp_x; (( X_Y < y0 )) && pass "TOP: from $y0 to $X_Y" || fail "TOP: $y0, $X_Y"
for (( i = 0; i < 160; i++ )); do wp_x; [[ "$X_INK" == "CTRL+WHEEL "* ]] && break; key Right; wait_for 0.12 "on"; done; info "at $X_T of $X_LEN"
is "the wheel with Ctrl" "$X_INK / $X_DID" "CTRL+WHEEL UP / Increase Brush Size"; wp_shot "wheel"
for k in "F7 / Symmetry cycle" "F8 / Symmetry off"; do
    for (( i = 0; i < 200; i++ )); do wp_x; [[ "$X_INK" == "${k%% *}" && -n "$X_DID" ]] && break; key Right; wait_for 0.12 "on"; done; is "what the key did" "$X_INK / $X_DID" "$k"
done

info "--- 4. RESET, and it is remembered"
aw_click RESET; is "RESET" "$(aw_v S_KEYS)$(aw_v S_PEN) $(aw_v P_X)$(aw_v P_Y)" "11 01"
aw_click P_X_1; aw_click OK; wait_for 0.5 "closed"
park; wait_real 2.2 "nothing shows"; corner "after-none"; none="$SNAP_RESULT"; key b; wait_for 0.4 "nothing"; corner "after-key"; assert_regions_same "$none" "$SNAP_RESULT" "the recording is over: no keys on the screen"
key ctrl+alt+w; aw_wait WALK_RECORD; is "RECORD remembers SHOW LIVE" "$(aw_v LIVE)" 3; aw_click CANCEL; wait_for 0.5 "closed"
file="$(/bin/ls "$XDG_DATA_HOME"/DRAW/WALKTHROUGHS/WALK-*.walk 2>/dev/null | tail -1)"
[[ -n "$file" ]] || { dk_park; dk_settle; file="$(sed -n 's/^WALK .*|//p' "$DK_DUMP" | tr -d '\r')"; }
python3 -I "$DRAW_ROOT/QA/fixtures/walk-look.py" "$file" --has=8D8DEC > "$WP_DIR/look.txt"
is "the pointer is where it was: its places in the window" "$(sed -n 's/^IN [0-9]* P //p' "$WP_DIR/look.txt" | awk '$1 < 0 || $1 > 4000 || $2 < 0 || $2 > 3000' | wc -l)" 0
is "the keys on the screen are not in the recording" "$(sed -n 's/^HAS 8D8DEC //p' "$WP_DIR/look.txt")" 0

info "--- 5. OPEN..., DELETE..."
mkdir "$WP_DIR/bad"; echo "no walkthrough" > "$WP_DIR/bad/bad.walk"
wp_open() { aw_cmd "Walkthrough: Open"; wait_for 0.8 "the file dialog"; aw_open_file "$1"; }
wp_open "$WP_DIR/bad"; bx_wait "*WALKTHROUGH*"; key Return; bx_gone
one="$(aw_one "$file")"; file="$one/$(basename "$file")"; wp_open "$one"; aw_wait WALKTHROUGH; is "it remembers PLACE" "$(aw_v P_X)" 1
aw_click CANCEL; bx_wait "*"; key d; wait_for 0.8 "deleted"
[[ -f "$file" ]] && fail "it is still there" || pass "DELETE... deleted it"
aw_read; is "the window is closed" "$AW_ON" 0
assert_no_crash
