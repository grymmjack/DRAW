#!/bin/bash
# =============================================================================
# browser-place.sh - the BROWSER panel's place (Rick 2026-12-27: "it always opens in the same position
# it doesnt' remember where i've put it or how i've resized it", "it cuts off the bars at the top - it
# shouldn't even be possible to overlay like this")
#   1. never placed: it opens in the middle, under the bars at the top; it can't be dragged over them
#   2. moved and made bigger, DRAW quit and started again, opened again: there it is
#   3. a workspace with its own place for it, the panel not open: it opens there, in that size
#   4. a place saved over the bars: pushed down
#   6. its scale changed (right-click the title), a bar's too: its corner stays, never over the bars
#   5. the widths of its panes: dragged, kept over the restart, and a workspace's own
# Dump: WIN browser x y w h, ROWS full y1 (the first y under the top rows), CFG file
# QA-LAUNCH: self
# QA-OPTIONS: WORKSPACE=default WORKSPACES_DIR=/tmp/draw-qa-ws-brplace WORKSPACE_SAVE_PROMPT=0 DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE BROWSER_VISIBLE=0 SELECTION_BAR=TRUE BROWSER_PLACES_MIN_W=0 BROWSER_PREVIEW_MIN_W=0 BROWSER_DEFAULT_PREVIEW_OPEN=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/file-window-lib.sh"; FW_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt.brf"
info "=== BROWSER: where it opens ==="
W=/tmp/draw-qa-ws-brplace; mkdir -p "$W"; rm -f "$W/brplace.workspace"
BASE="$DRAW_TEST_OPTIONS"
up() { draw_launch 15; wait_for 1.0 "DRAW up"; assert_no_crash; dk_begin; dk_park; dk_settle; }
again() { draw_quit; draw_settle; DRAW_TEST_OPTIONS="$BASE ${1:-}"; up; }
br() { dk_park; dk_settle; read -r _ _ X Y WW HH _ <<< "$(grep -m1 '^WIN browser ' "$DK_DUMP")"; TOP=$(awk '$1 == "ROWS" {print $3}' "$DK_DUMP"); }
open_it() { local i; for i in 1 2 3; do br; [[ -n "$X" ]] && return 0; dk_park; key question; wait_for 0.8 "palette"; type_text "toggle browser"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "BROWSER"; done; br; [[ -n "$X" ]]; }
near() { (( ${1:-0} - ${2:-0} <= $3 && ${2:-0} - ${1:-0} <= $3 )); }
under() { (( ${Y:-0} >= TOP && TOP > 12 )) && pass "$1: under the bars (y $Y, they end at $TOP)" || { fail "$1: y $Y, the bars end at $TOP"; screenshot "brplace-over"; }; }
up; open_it && pass "it opens" || fail "no browser: $(grep '^WIN' "$DK_DUMP" | tr '\n' ' ')"
under "never placed"; read -r _ _ _ LX RX _ BOT <<< "$(grep -m1 '^SCR ' "$DK_DUMP")"
near $(( X + WW / 2 )) $(( (LX + RX) / 2 )) 30 && pass "in the middle ($X + $WW of $LX..$RX)" || fail "not in the middle: $X + $WW of $LX..$RX"; screenshot "brplace-first"
# FIND's grey word in the middle of its box (Rick: "find text is not vertically center"): the inside
# of the box trimmed to the letters, as much above as below
fw_read; read -r _ _ FBX FBY FBW FBH <<< "$(grep -m1 '^FLWC FIND ' <<< "$FWT")"
snap_region $(( FBX + 2 )) $(( FBY + 2 )) $(( FBW - 4 )) $(( FBH - 4 )) brplace-find
read -r IH TH TY <<< "$(convert "$SNAP_RESULT" -format '%h %@' info: | sed -E 's/^([0-9]+) [0-9]+x([0-9]+)\+[0-9]+\+([0-9]+)/\1 \2 \3/')"
ONE=$(( IH / (FBH - 4) )); LOW=$(( IH - TH - TY )); (( ONE < 1 )) && ONE=1
(( TH > 2 && TH < IH )) && near $TY $LOW $ONE && pass "FIND: the word is in the middle ($TY above, $LOW below)" || { fail "FIND: $TY px above the word, $LOW below (of $IH, letters $TH)"; screenshot "brplace-find"; }
dk_drag $(( X + WW / 3 )) $(( Y + 4 )) $(( X + WW / 3 )) 6 8; br; under "dragged up"
dk_drag $(( X + WW / 3 )) $(( Y + 4 )) $(( X + WW / 3 - 40 )) $(( Y + 64 )) 8; br
dk_drag $(( X + WW - 2 )) $(( Y + HH - 2 )) $(( X + WW + 58 )) $(( Y + HH + 38 )) 8; br; A="$X $Y $WW $HH"; info "put at $A"
box() { fw_read; read -r _ _ PX PY PW PH <<< "$(grep -m1 "^FLWC $1 " <<< "$FWT")"; PW=${PW:-0}; }
box PL; PL0=$PW; drag $(( PX + PW + 2 )) $(( PY + PH / 3 )) $(( PX + PW + 32 )) $(( PY + PH / 3 )); wait_for 0.4 "the places"; box PL; PLW=$PW
if (( PLW < PL0 + 9 )); then drag $(( PX + PW + 2 )) $(( PY + PH / 3 )) $(( PX + PW - 28 )) $(( PY + PH / 3 )); wait_for 0.4 "the places, narrower"; fi # (no room to the right)
box PV; PV0=$PW; drag $(( PX - 2 )) $(( PY + PH / 3 )) $(( PX - 27 )) $(( PY + PH / 3 )); wait_for 0.4 "the preview"; dk_park; dk_settle
box PL; PL1=$PW; box PV; PV1=$PW; ! near $PL1 $PL0 8 && ! near $PV1 $PV0 8 && pass "its panes dragged: places $PL0 -> $PL1, preview $PV0 -> $PV1" || fail "panes: places $PL0 -> $PL1, preview $PV0 -> $PV1"
screenshot "brplace-panes"
draw_quit; draw_settle; info "saved: $(grep -E "^BROWSER_(POS|WIDTH|HEIGHT|PLACES_W|PREVIEW_W|AUTO)" "$DRAW_ROOT/QA/DRAW.qa.cfg" | paste -sd" " || true)"; again; open_it; br; read -r AX AY AW AH <<< "$A"
near $X $AX 2 && near $Y $AY 2 && near $WW $AW 2 && near $HH $AH 2 && pass "after a restart: where it was put ($X $Y $WW $HH)" || fail "after a restart: $X $Y $WW $HH, was $A"

box PL; PL2=$PW; box PV; near $PL2 $PL1 2 && near $PW $PV1 2 && pass "and its panes: $PL2, $PW" || { fail "panes after a restart: $PL2, $PW, were $PL1, $PV1"; screenshot "brplace-panes2"; }

info "--- a workspace's place"
cat > "$W/brplace.workspace" <<'EOF'
[WORKSPACE]
NAME=Br Place
BASED_ON=default

[WINDOWS]
BROWSER_POS_X=330
BROWSER_POS_Y=150
BROWSER_WIDTH=400
BROWSER_HEIGHT=260

[PANELS]
BROWSER_PLACES_MIN_W=0
BROWSER_PREVIEW_MIN_W=0
BROWSER_PLACES_W=90
BROWSER_PREVIEW_W=130
EOF
again "--option WORKSPACE=brplace --option WORKSPACE_HOME=brplace"; [[ "$(grep -m1 '^WSA ' "$DK_DUMP")" == *brplace* ]] && pass "the workspace is on" || fail "$(grep '^WSA' "$DK_DUMP")"
open_it; near $X 330 4 && near $Y 150 4 && pass "it opens at its place ($X $Y)" || { fail "at $X $Y, wanted 330 150"; screenshot "brplace-ws"; }
(( WW * 260 > HH * 400 - 400 * 6 && WW * 260 < HH * 400 + 400 * 6 )) && pass "in its size ($WW x $HH)" || fail "size $WW x $HH, wanted 400 : 260"
box PL; PL2=$PW; box PV; (( PL2 * 130 > PW * 90 - 130 * 5 && PL2 * 130 < PW * 90 + 130 * 5 )) && ! near $PL2 $PL1 2 && pass "the workspace's panes ($PL2, $PW = 90 : 130)" || fail "the workspace's panes: $PL2, $PW, wanted 90 : 130"
sed -i 's/^BROWSER_POS_Y=.*/BROWSER_POS_Y=0/' "$W/brplace.workspace"
again "--option WORKSPACE=brplace --option WORKSPACE_HOME=brplace"; open_it; under "a place over the bars"
info "--- its scale"
# VALUE: right-click the title, take the Scale row (20 = Auto, 20 + k = kx)
scale() { local my mx rh; right_click $(( X + WW / 3 )) $(( Y + 4 )); wait_for 0.5 "the title's menu"; dk_settle
    mx=$(awk '$1=="DMENU"{print $5}' "$DK_DUMP"); read -r my rh <<< "$(awk -v v="$1" '$1=="DMENUR" && $3==v {print $4, $5; exit}' "$DK_DUMP")"
    [[ -n "$my" ]] || { fail "no Scale row $1"; key Escape; return 1; }
    click $(( mx + 12 )) $(( my + rh / 2 )); wait_for 0.8 "scale $1"; br; }
scale 21; dk_drag $(( X + WW / 3 )) $(( Y + 4 )) $(( X + WW / 3 )) $(( Y + 44 )) 8; br; SX=$X; SY=$Y; SW=$WW
for k in 22 31 24 21; do scale $k; under "scale row $k"; (( X <= SX + 1 && Y <= SY + 1 )) && pass "row $k: ${WW}x$HH at $X $Y, not pushed away from $SX $SY" || fail "row $k: at $X $Y, was $SX $SY"; done
near $WW $SW 2 && pass "back at 1x: $WW wide" || fail "back at 1x: $WW wide, was $SW"; screenshot "brplace-scale"
info "--- a bar shown over it"
bar() { dk_park; key question; wait_for 0.8 "palette"; type_text "tool options"; wait_for 0.6 "filtered"; key Return; wait_for 0.8 "TOOL OPTIONS"; br; }
T1=$TOP; bar; T2=$TOP; dk_drag $(( X + WW / 3 )) $(( Y + 4 )) $(( X + WW / 3 )) 6 8; br
(( T2 < T1 && Y == T2 )) && pass "the bar hidden: up to y $Y" || { fail "the bar hidden: y $Y, the rows end at $T2 (were $T1)"; screenshot "brplace-nobar"; }
bar; (( TOP == T1 )) || fail "the bar is not back ($TOP, was $T1)"; under "the bar shown again pushes it down"
draw_quit; draw_settle; DRAW_TEST_OPTIONS="$BASE"; rm -f "$W/brplace.workspace"; rmdir "$W" 2>/dev/null || true
