#!/bin/bash
# =============================================================================
# rip-layer.sh - QA test: RIPscrip layers (TOOLS/RIP-LAYER, GUI/RIP-PROPS)
#   1. command line: a .rip as a RIP layer (--rip) keeps its commands; exported again it is the
#      same recording; saved in a .draw and opened it still is; not in another size of document
#   2. the tools are recorded: a line, a box (FG lines, BG fill), the filled box, brush, dot, fill,
#      spray, eraser - each one undo step, a colour command only when the colour changes
#   3. one step of undo, no more; ONE UNDO off: all of it
#   4. the panel: fill pattern, line style, write mode
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt LAYER_PROPS_PANEL=TRUE VIEWPORT_ZOOM=1
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
info "=== RIP layers ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "rip-layer-fail"; }; }

info "--- 1. files ---"
printf '%s\r\n' '!|c04|S0502|B05051414|c0E|L0A0A2\' 'S2S|@0505a\|b' '!|#|#|#' > "$VX/in.rip"
vx_run a --rip "$VX/in.rip" --export "$VX/a.rip" --export "$VX/a.png" --export "$VX/a.draw"
is "$(vx_rc a)" 0 "--rip opens and exports"
R="$(tr -d '\r\n' < "$VX/a.rip")"
is "$R" '!|\*|1K|w0000000010|c04|S0502|B05051414|c0E|L0A0A2S2S|@0505a\\|b|#|#|#' "its commands as they were, a clean screen first"
is "$(vx_px "$VX/a.png" 11,11 60,60)" "FFFF55FF FFFF55FF" "its line in colour 14"
vx_run b "$VX/a.draw" --export "$VX/b.rip"
cmp -s "$VX/a.rip" "$VX/b.rip" && pass "the same out of a .draw" || fail "not the same out of a .draw: $(head -c 300 "$VX/b.rip")"
vx_run c "${VX_NEW[@]}" --rip "$VX/in.rip" --export "$VX/c.rip"
[[ "$(vx_rc c)" != 0 || ! -s "$VX/c.rip" ]] && pass "not in a 64 x 48 document" || info "64 x 48: made 640 x 350 first ($(vx_said c))"

info "--- 2. the tools ---"
DRAW_EXTRA_ARGS="--rip new"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; key ctrl+0; wait_for 0.6 "fit"; vx_settle
src() { grep -m1 '^RIPT ' "$VX_DUMP" | cut -c6-; }
n() { grep -m1 '^RIPL ' "$VX_DUMP" | cut -d' ' -f4; }
last() { src | sed 's/.*|/|/'; }
d() { local a b; read -r a b <<< "$(vx_xy $1 $2)"; drag $a $b $(vx_xy $3 $4); wait_for 0.6 "dragged"; vx_settle; }
cl() { click $(vx_xy $1 $2); wait_for 0.6 "clicked"; vx_settle; }
t() { park_mouse; key "$1"; wait_for 0.5 "$1"; }
is "$(grep -m1 '^RIPL ' "$VX_DUMP" | cut -d' ' -f3-)" "0 0 0" "an empty RIP layer"
t l; d 100 100 200 140; is "$(last)" '|L??????*' "a line is a line command"
C="$(src)"; is "$C" '|L*' "white is the pen it starts with: no colour command"
d 100 150 200 190; is "$(src)" "$C|L*" "the next in the same colour: no colour command"
t r; d 300 40 380 90; is "$(last)" '|R*' "a box"
t shift+r; d 420 40 480 90; is "$(last)" '|B*' "a filled box is a bar"
t b; d 100 220 180 260; is "$(last)" '|[Ll]*' "a brush stroke is lines"
t d; cl 220 230; is "$(last)" '|[XB]*' "a dot"
A="$(src)"; t f; cl 340 60; is "$(last)" '|F*' "a fill, its border"
A="$(n)"; t k; d 300 200 330 220; is "$(last)" '|X????' "the spray is pixels"; is "$(( $(n) > A + 3 ))" 1 "a batch of them"
t e; d 100 220 180 260; is "$(src)" '*|c00|[Ll]*' "the eraser draws in colour 0"

info "--- 3. undo ---"
B="$(n)"; t ctrl+z; vx_settle; A="$(n)"; is "$(( A < B ))" 1 "Ctrl+Z takes the last action back ($B -> $A)"
t ctrl+z; vx_settle; is "$(n)" "$A" "the second one does not"
t l; d 20 20 60 60; B="$(n)"; t ctrl+z; vx_settle; is "$(( $(n) < B ))" 1 "after another action it does again"

info "--- its size in the status bar ---"
rs() { sed -n 's/^RIPS //p' "$VX_DUMP" | head -1; }
A=$(grep -m1 '^RIPL ' "$VX_DUMP" | cut -d' ' -f3); t l; B=$(rs); is "$B" "RIP: * +1[04]" "the size and a line's cost: $B"
(( A < 1000 )) && is "$B" "RIP: $A B *" "the size is the recording's"
d 20 280 60 300; is "$(( $(grep -m1 '^RIPL ' "$VX_DUMP" | cut -d' ' -f3) - A ))" "${B##*+}" "the line took what was said"; t ctrl+z

info "--- 4. the panel ---"
v() { grep -m1 "^LPPV $1 " "$VX_DUMP" | cut -d' ' -f3-; }
is "$(grep -m1 '^LPPV ' "$VX_DUMP" | wc -l)" 1 "the RIP panel is there"
read -r _ _ X Y W H <<< "$(grep -m1 '^LPPB ONE_UNDO ' "$VX_DUMP")"
click $((X + W / 2)) $((Y + H / 2)); wait_for 0.6 "clicked"; vx_settle
t ctrl+z; vx_settle; A="$(n)"; t ctrl+z; vx_settle; is "$(( $(n) < A ))" 1 "ONE UNDO off: Ctrl+Z goes on"
grep '^LPPB ' "$VX_DUMP" | head -8 | while read -r l; do info "$l"; done
read -r _ _ X Y W H <<< "$(grep -m1 '^LPPB MODE ' "$VX_DUMP")"
click $((X + W / 2)) $((Y + H / 2)); wait_for 0.5 "list"; click $((X + W / 2)) $((Y + 36)); wait_for 0.6 "picked"; vx_settle
t l; d 20 220 60 260; is "$(src)" '*|W01|L*' "MODE XOR: a write mode command first"

info "--- 5. text ---"
click $((X + W / 2)) $((Y + H / 2)); wait_for 0.5 "list"; click $((X + W / 2)) $((Y + 23)); wait_for 0.6 "COPY"; vx_settle
A="$(n)"; t t; cl 40 40; type_text 'Hey!'; wait_for 0.5 "typed"; vx_settle; screenshot "rip-layer-typing"
is "$(n)" "$A" "typing is not on the recording yet"; is "$(rs)" "RIP: * +[23]?" "what it will take: $(rs)"
key Return; wait_for 0.5 "Enter"; vx_settle; is "$(src)" '*|Y01000100|@1414Hey\\!' "Enter: the font, then the text"
type_text 'two'; key Escape; wait_for 0.5 "Esc"; vx_settle; is "$(last)" '|@14[1-3]?two' "the next line below it, no font command again"
type_text 'l'; wait_for 0.4 "l"; vx_settle; is "$(last)" '|@14[1-3]?two' "after Esc a key is a tool again"
t t; cl 300 200; type_text 'no'; t ctrl+z; is "$(last)" '|@14[1-3]?two' "Ctrl+Z while typing: only that text goes"
read -r _ _ X Y W H <<< "$(grep -m1 '^LPPB FONT ' "$VX_DUMP")"; click $((X + W / 2)) $((Y + H / 2)); wait_for 0.5 "list"; click $((X + W / 2)) $((Y + 23)); wait_for 0.6 "8X8"; vx_settle
cl 300 240; type_text 'abc'; key Escape; wait_for 0.5 "Esc"; vx_settle; is "$(src)" '*|Y00000100|@8C6Oabc' "8X8"
assert_no_crash
screenshot "rip-layer-end"
vx_done
