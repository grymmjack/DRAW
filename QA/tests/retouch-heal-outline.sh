#!/bin/bash
# =============================================================================
# retouch-heal-outline.sh - QA test: HEAL's MODE OUTLINE (TOOLS/RETOUCH, RTCH_loop_*)
#   1. Tool Options: MODE has OUTLINE for HEAL only; the other tools keep their brush
#   2. corners: clicks, the last on the first; one undo step; Enter, a right-click, FINISH, a double-click
#   3. a line drawn round it closes when let go; a straight one stays open and goes on by corners
#   4. Backspace and Ctrl+Z take the last piece back, Esc and CANCEL all of it; another tool drops it
#   5. a selection holds it in; the mode is kept in DRAW.cfg
# QA-TIMEOUT: 300
# QA-OPTIONS: WORKSPACE=default TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE GRID_SNAP=FALSE SELECTION_BAR=TRUE DOCK_DUMP=QA/.dock-dump.txt RETOUCH_TOOL=HEAL RETOUCH_SHAPE=ROUND RETOUCH_RADIUS=6 RETOUCH_FEATHER=0 RETOUCH_PALETTE_ONLY=FALSE RETOUCH_PREVIEW=TRUE RETOUCH_ALL_LAYERS=FALSE HEAL_ALL_UNDER_IT=FALSE HEAL_OUTLINE=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
vn_helpers
info "=== HEAL: OUTLINE ==="
R() { grep -m1 '^RTCH ' "$VX_DUMP" | cut -d' ' -f"$1"; } # 2 tool 7 doing 14 healed 19 OUTLINE on 20 points
has() { grep -q "^SELBARC $1 " "$VX_DUMP" && echo yes || echo no; }
sbc() { read -r _ _ CX CY CW CT _ <<< "$(grep -m1 "^SELBARC $1 " "$VX_DUMP")"; [[ -n "$CX" ]] && click $(( CX + CW / 2 )) $(( CY + 7 )) || fail "no control $1 on the bar"; CX=""; wait_for 0.4 "bar"; park_mouse; vx_settle; }
snap() { key ctrl+s; wait_real 1.5 "saved"; vx_run "$1" "$DOC" --export "$VX/$1.png"; }
at() { vn_at $1 $2; mouse_down $AX $AY ${3:-1}; sleep 0.1; mouse_up ${3:-1}; wait_real 0.45 "corner"; vx_settle; } # at X Y [button]
corners() { local p; for p in "$@"; do at ${p/,/ }; done; }
path() { # X,Y ...: drawn with the button down
    local p; vn_at ${1/,/ }; mouse_down $AX $AY; sleep 0.1; shift
    for p in "$@"; do vn_at ${p/,/ }; hover $AX $AY; sleep 0.06; done; mouse_up; wait_for 0.6 "drawn"; vx_settle; }
red() { vx_count "$VX/$1.png" F02020FF; }
gone() { snap "$1"; w "$(red "$1")" "$2" "$3"; undo; }
tool() { vx_cmd "Retouch: $1"; vx_settle; }

DOC="$VX/doc.draw"
magick -size 160x100 xc:'#4080C0' -fill '#F02020' -draw 'rectangle 60,40 79,54' -draw 'rectangle 120,20 129,29' -type TrueColor "$VX/p.png"
vx_run mp "$VX/p.png" --export "$DOC"; w "$(vx_rc mp)" "0" "a document"
vx_relaunch "$DOC"; snap o; A=$(red o); w "$A" "400" "two red things (300 + 100 px)"

# 1
tool Dodge; w "$(has 358)" "no" "DODGE: no OUTLINE"
tool Heal; w "$(has 358) $(has 324)" "yes yes" "HEAL: MODE has OUTLINE, the brush a RADIUS"
sbc 358; w "$(R 19)" "-1" "OUTLINE is on"; w "$(has 324) $(has 333) $(has 359)" "no no no" "no RADIUS, no TAKES OUT, no FINISH yet"

# 2
corners 55,35 85,35 85,60; w "$(R 20)" "3" "three corners"; w "$(has 359) $(has 360)" "yes yes" "FINISH and CANCEL are there"
vn_at 55 60; hover $AX $AY; wait_real 0.4 "the fourth to come"; screenshot "heal-outline-corners"; snap a; w "$(red a)" "400" "nothing goes before it is closed"
at 55 60; at 55 35; w "$(R 20) $(R 14)" "0 806" "a click on the first: closed, all inside healed"
snap a; w "$(red a) $(vx_px "$VX/a.png" 60,40 70,47 79,54)" "100 4080C0FF 4080C0FF 4080C0FF" "the thing is gone, the other is there"
undo; snap a; w "$(red a)" "400" "one Ctrl+Z: as it was"
corners 55,35 85,35 85,60 55,60; k Return; w "$(R 20)" "0" "Enter closes it"; gone a 100 "... healed"
corners 55,35 85,35 85,60 55,60; at 100 80 3; w "$(R 20)" "0" "a right-click closes it"; gone a 100 "... healed"
corners 55,35 85,35 85,60 55,60; sbc 359; w "$(R 20)" "0" "FINISH closes it"; gone a 100 "... healed"
corners 55,35 85,35 85,60; vn_at 55 60; hover $AX $AY; sleep 0.1; double_click $AX $AY; wait_for 0.5 "closed"; vx_settle; w "$(R 20)" "0" "a double-click closes it"; gone a 100 "... healed"

# 3
path 55,35 70,33 86,36 88,48 84,60 70,62 55,60 52,50; w "$(R 20)" "0" "drawn round it, let go near the start: closed"; gone a 100 "... healed"
path 55,35 70,35 85,35; N=$(R 20); (( N > 2 )) && pass "a straight line stays open ($N points)" || fail "a straight line: $N points"
corners 85,60 55,60; at 55 35; w "$(R 20)" "0" "... and goes on by corners"; gone a 100 "... healed"

# 4
corners 55,35 85,35 85,60; k BackSpace; w "$(R 20)" "2" "Backspace: the last corner goes"; undo; w "$(R 20)" "1" "Ctrl+Z too"; undo; w "$(R 20)" "0" "and the first"
snap a; w "$(red a)" "400" "nothing filled, nothing undone"
corners 55,35 85,35; k Return; w "$(R 20)" "2" "two corners: not closed"; k Escape; w "$(R 20)" "0" "Esc drops it"
corners 55,35 85,35 85,60; sbc 360; w "$(R 20)" "0" "CANCEL drops it"
corners 55,35 85,35 85,60; tool Burn; tool Heal; w "$(R 20) $(R 19)" "0 -1" "another tool drops it, OUTLINE stays on"

# 5
key m; vx_settle; m 60 30 70 70; tool Heal; corners 50,30 90,30 90,65 50,65; k Return; snap a; w "$(vx_px "$VX/a.png" 62,47 77,47)" "4080C0FF F02020FF" "a selection holds it in"
sbc 321; w "$(R 19)" "0" "SOFT: a brush again"; sbc 358; w "$(R 19)" "-1" "OUTLINE again"
vx_done
