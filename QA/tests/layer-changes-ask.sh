#!/bin/bash
# =============================================================================
# layer-changes-ask.sh - QA test: a layer added, undone, made see-through ... is a change (the
#   title's star), so REVERT asks before it throws that away; opening a file and selecting are none
# QA-LAUNCH: self
# QA-OS: linux
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/vector-lib.sh"
source "$DRAW_ROOT/QA/menu-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"
info "=== what counts as a change ==="
magick -size 160x100 xc:'#3366cc' "$VX/pic.png"; : > "$BX_DUMPF"
star() { # 0|1 WHAT
    local i t=""; for i in $(seq 1 20); do t="$(driver_window_title "$DRAW_WID")"; [[ ( "$1" == 1 && "$t" == *" *"* ) || ( "$1" == 0 && "$t" != *" *"* ) ]] && { pass "$2: $t"; return 0; }; sleep 0.1; done
    fail "$2: '$t', wanted star=$1"
}
revert() { # ASKS WHAT
    mn_open file && mn_click 0 207
    if [[ "$1" == 1 ]]; then bx_wait "R[Ee][Vv][Ee][Rr][Tt]" && bx_click B0; bx_gone; fi
    wait_for 0.8 "reverted"; star 0 "$2: reverted"
}
DRAW_EXTRA_ARGS="$VX/pic.png"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "launched"; assert_no_crash; dk_begin; star 0 "opened"
key ctrl+a; wait_for 0.5 "select all"; star 0 "a selection is no change"; key ctrl+d; wait_for 0.4 "none"
key ctrl+shift+n; wait_for 0.6 "new layer"; star 1 "a layer added"
revert 1 "layer added"
key ctrl+shift+d; wait_for 0.6 "duplicated"; star 1 "a layer duplicated"
revert 1 "layer duplicated"
key ctrl+shift+n; wait_for 0.6 "new layer"; key ctrl+z; wait_for 0.6 "undone"; star 1 "undone: still not known as saved"
revert 1 "undone"
assert_no_crash
vx_done
