#!/bin/bash
# =============================================================================
# igs-input.sh - QA test: an IGS file that waits for its caller, and the palette while it plays (TOOLS/IGS-LAYER)
#   1. PLAY stops at < and waits: a key that is a shortcut of DRAW answers it and does nothing else
#   2. a line: typed, ENTER
#   3. a click: beside the zones is none, in one goes on
#   4. a key ends a pause; Esc stops PLAY there
#   5. the palette has the colors of the moment, at the end the finished picture's; one changed meanwhile stays
# Dump: IGSL slot res bytes commands at playing starts soundms asks | IGSC follows color0 color1 | TOOL
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE VIEWPORT_ZOOM=1 MODEM_COMPRESSION=FALSE MODEM_BAUD=0
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== IGS: input while it plays ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "igs-input-fail"; }; }
g() { grep -m1 '^IGSL ' "$VX_DUMP" | tr -d '\r' | cut -d' ' -f"$1"; }
c() { grep -m1 '^IGSC ' "$VX_DUMP" | tr -d '\r' | cut -d' ' -f"$1"; }
b() { local X Y W H; read -r _ _ X Y W H <<< "$(grep -m1 "^LPPB $1 " "$VX_DUMP")"; [[ -n "$H" ]] || { fail "no $1 button"; return; }; click $((X + W / 2)) $((Y + H / 2)); wait_for 0.6 "$1"; vx_settle; }
v() { sed -n "s/^LPPV $1=//p" "$VX_DUMP" | tr -d '\r' | head -1; }
vx_tool() { grep -m1 "^VIEW " "$VX_DUMP" | tr -d "\r" | cut -d" " -f5; }
to() { local i; for (( i = 0; i < 16; i++ )); do vx_settle; [[ "$(g $1)" == $2 ]] && return; wait_real 0.5 "not yet"; done; } # field $1 of the IGSL line to be $2 (beside another test it takes longer)
k() { key "$1"; wait_for 0.5 "key $1"; vx_settle; }

# pen 2 (the palette's second color) is red, then green after a key, blue after a line, yellow after the click, cyan after the pause of 30 seconds
printf 'G#I>1:s>0:S>2,7,0,0:C>2,2:Z>10,10,60,60:\r\nG#<>0,0,0:\r\nG#S>2,0,7,0:\r\nG#<>0,1,1:\r\nG#S>2,0,0,7:\r\nG#X>4,3,100,10,150,60,2,OK:\r\nG#<>0,2,0:\r\nG#S>2,7,7,0:\r\nG#t>30:\r\nG#S>2,0,7,7:\r\n' > "$VX/w.ig"
vx_run a "$VX/w.ig" --export "$VX/a.png"; is "$(vx_rc a)" 0 "the finished picture needs no answer"
is "$(vx_px "$VX/a.png" 30,30)" "00FFFFFF" "its color"
DRAW_EXTRA_ARGS="$VX/w.ig"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "launched"; assert_no_crash
key b; wait_for 0.4 "brush"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
is "$(c 4)" 00FFFF "the palette: the finished picture's"; T0="$(vx_tool)"

info "--- a key ---"
b PLAY; to 10 0; is "$(g 7) $(g 10)" "1 0" "it waits for a key"; is "$(v HEAD)" "PRESS A KEY" "the panel says so"
is "$(c 2) $(c 4)" "16 FF0000" "the palette has the red of that moment"; screenshot "igs-input-key"
k e; to 10 1; is "$(g 10)" 1 "E answered: it waits for a line"; is "$(vx_tool)" "$T0" "and is no shortcut"; is "$(c 4)" 00FF00 "green"
info "--- a line ---"
k h; k i; is "$(g 10)" 1 "typing goes on"; is "$(v HEAD)" "TYPE, THEN ENTER" "the panel says so"; screenshot "igs-input-line"
k Return; to 10 2; is "$(g 7) $(g 10)" "1 2" "ENTER: it waits for a click"; is "$(c 4)" 0000FF "blue"
info "--- a click ---"
read -r X Y <<< "$(vx_xy 200 150)"; click "$X" "$Y"; wait_for 0.5 "beside"; vx_settle; is "$(g 10)" 2 "a click beside the zone is none"
read -r X Y <<< "$(vx_xy 125 35)"; click "$X" "$Y"; to 10 -1; is "$(g 7) $(g 10)" "1 -1" "one in it goes on"; is "$(c 4)" FFFF00 "yellow"
info "--- a pause ---"
k Escape; A="$(g 6)"; is "$(g 7)" 0 "Esc stops"; is "$(vx_tool)" "$T0" "and only that"; is "$(c 4)" FFFF00 "the palette stays at that moment"
b PLAY; to 7 1; is "$(g 7)" 1 "on again"; k space; to 7 0
is "$(g 6) $(g 7)" "-1 0" "a key ended the 30 seconds: the finished picture"; is "$(c 4)" 00FFFF "its palette"
k r; [[ "$(vx_tool)" != "$T0" ]] && pass "the keys are DRAW's again" || fail "R does nothing after PLAY"
assert_no_crash; vx_done
