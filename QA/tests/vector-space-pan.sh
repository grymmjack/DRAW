#!/bin/bash
# =============================================================================
# vector-space-pan.sh - QA test: Space (the hand) and Direct Select's chosen nodes
#   1. Space held and let go, and a pan with it: the chosen node is still chosen
#   2. a space typed in the command palette does not take the hand: a command run from there
#      works on the chosen node ("Corner Radius..." rounded every corner about one time in 20)
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE DOCK_DUMP=QA/.dock-dump.txt
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== vector layers: Space and the chosen nodes ==="
cat > "$VX/a.svg" <<'S'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200"><path id="p1" d="M120 100L150 40L180 100Z" fill="#00ff00"/></svg>
S
sel() { vx_settle; grep -m1 '^VECD ' "$VX_DUMP" | awk '{print $3, $5}'; } # nodes chosen, the tool; nothing while another tool is in hand
draw_quit; draw_settle; rm -f "$VX_DUMP"
DRAW_EXTRA_ARGS="--new vga --vector-svg $VX/a.svg"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; key ctrl+0; wait_for 0.6 "fit"; vx_settle
k a; c 150 40; A="$(sel)"; w "${A% *}" 1 "a node chosen"

info "--- Space over the canvas"
raw_key down space; wait_real 0.4 "held"; w "$(sel)" "" "Space held: the arrow is away (the hand)"; raw_key up space; wait_real 0.3 "let go"
w "$(sel)" "$A" "let go: the arrow is back, the node still chosen"
vn_at 60 150; raw_key down space; wait_real 0.3 "held"; drag $AX $AY $(( AX + 30 )) $(( AY - 10 )); raw_key up space; wait_real 0.3 "panned"
w "$(sel)" "$A" "after a pan too"; screenshot "vector-space-pan"

info "--- a space typed in the command palette"
park_mouse; key question; wait_for 1.0 "Command palette"; vx_settle
grep -q '^POPUP cmdpalette' "$VX_DUMP" && pass "the palette is open" || fail "no palette"
type_text "corner"; raw_key down space; wait_real 0.4 "held"; w "$(sel)" "$A" "Space held in it: still the arrow, still chosen"; raw_key up space
key Escape; wait_for 0.5 "closed"; w "$(sel)" "$A" "Esc closes it: still chosen" # (a held key repeats: its spaces are not in the command's name)
vx_cmd "Corner Radius..."; vx_ask_open; key ctrl+a; type_text "12"; key Return Return; wait_for 0.6 "radius"; vx_settle
w "$(grep '^VECN 1 ' "$VX_DUMP" | awk '{printf "%s%s:%s", (n++ ? " " : ""), $11, $12}')" "0:0 1:12 0:0" "CORNER RADIUS... rounds the one chosen"
assert_no_crash
vx_done
