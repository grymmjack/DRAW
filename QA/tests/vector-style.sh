#!/bin/bash
# =============================================================================
# vector-style.sh - QA test: Copy / Paste Style and the default style (TOOLS/VECTOR-STYLE)
#   1. Ctrl+Shift+C / V: an object's whole style onto others, geometry and corners stay, one undo
#   2. a gradient is laid over the other object's box
#   3. style text from elsewhere on the clipboard; text without a style: the one copied last
#   4. the default style with a gradient: a new rectangle has it over its own box
#   6. an arrow (a group: line + head): the line's style is copied, not the head's
#   5. the keys with nothing selected are Copy Merged / Paste from OS as ever
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: copy / paste style ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<defs><linearGradient id="g" gradientUnits="userSpaceOnUse" x1="20" y1="60" x2="60" y2="60"><stop offset="0" stop-color="#ff0000"/><stop offset="1" stop-color="#0000ff"/></linearGradient></defs>
<rect id="r1" x="20" y="40" width="40" height="40" fill="url(#g)" stroke="#00ffff" stroke-width="3"/>
<rect id="r2" x="100" y="40" width="80" height="40" fill="#ffff00"/>
<path id="p1" d="M200 80L220 40L240 80" fill="none" stroke="#00ff00" stroke-width="4"/>
</svg>
S
vo() { vx_obj $1 | cut -d" " -f1,2,5-; }   # (without its selected flag)
wid() { vx_obj $1 | awk '{print $NF}'; }
clipget() { dk_clip_get; }
said() { sed -n 's/^FLASH //p' "$VX_DUMP" | head -1; }
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
O2="$(vo 2)"; O3="$(vo 3)"
k v; c 40 60; k ctrl+shift+c; [[ "$(said)" == "STYLE COPIED"* ]] && pass "Ctrl+Shift+C: $(said)" || fail "copy: $(said)"
CSS="$(clipget)"; [[ "$CSS" == *"stroke-width:3"*"-draw-box:20 40 60 80"* ]] && pass "SVG style text on the clipboard" || fail "clipboard: $CSS"
c 140 60; sc 220 41; k ctrl+shift+v; w "$(said)" "STYLE PASTED" "Ctrl+Shift+V"
w "$(wid 2) $(wid 3)" "3 3" "both have the width"; info "objects: $(vx_obj 2) / $(vx_obj 3)"
screenshot "vector-style-pasted"
undo; [[ "$(vo 2)" == "$O2" && "$(vo 3)" == "$O3" ]] && pass "one undo: both as they were" || fail "undo: $(vx_obj 2) / $(vx_obj 3)"

dk_clip_put 'fill:#123456;stroke:none;opacity:.5'; c 140 60; k ctrl+shift+v
[[ "$(vx_obj 2)" == *FF123456* ]] && pass "style text from elsewhere" || fail "foreign: $(vx_obj 2)"
dk_clip_put 'hello there'; k ctrl+shift+v; w "$(wid 2)" 3 "no style on the clipboard: the one copied last"
undo; undo

c 40 60; vx_cmd "Set Default Style"; k r; vn_at 100 120; X1=$AX; Y1=$AY; vn_at 200 160; drag $X1 $Y1 $AX $AY; wait_for 0.7 "rect"; vx_settle
w "$(wid 4)" 3 "the default style on a new rectangle"; screenshot "vector-style-default"
k v; c 150 140; k alt+g; H="$(grep '^VGRH ' "$VX_DUMP" | awk '{printf "%d,%d ", $5, $6}')"
[[ "$H" == 1[0-9][0-9],1[34][0-9]" "[12][09][0-9],1[34][0-9]" "* ]] && pass "its gradient runs over its own box: $H" || fail "its gradient: $H"
k v; c 300 190; k ctrl+shift+c; [[ "$(said)" != "STYLE COPIED"* ]] && pass "nothing selected: not a style ($(said))" || fail "copied a style"

cat > "$VX/arrow.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200">
<path d="M20 150L120 150" fill="none" stroke="#ff00ff" stroke-width="1"/>
<g><path d="M40 60L160 60" fill="none" stroke="#ff8000" stroke-width="5"/><path d="M180 60L155 50L155 70Z" fill="#ff8000" stroke="none"/></g>
</svg>
S
vx_relaunch --new vga --vector-svg "$VX/arrow.svg"
k v; c 100 60; k ctrl+shift+c; CSS="$(clipget)"
[[ "$CSS" == *"stroke-width:5"* ]] && pass "an arrow: its line's style is copied" || fail "arrow: $CSS"
c 60 150; k ctrl+shift+v; w "$(wid 1)" 5 "pasted onto a line: it keeps a stroke"; [[ "$(vx_obj 1)" == *FFFF8000* ]] && pass "and has the arrow's color" || fail "line: $(vx_obj 1)"
screenshot "vector-style-arrow"
assert_no_crash
vx_done
