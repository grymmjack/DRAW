#!/bin/bash
# =============================================================================
# crash-notice.sh - the notice at the top (CORE/CRASH, CRASH_notice): an error DRAW went on after
# shows it with SAVE and SHOW THE REPORT, it stays while the mouse is on it, takes the click (the
# canvas under it does not), the x and SAVE close it, the report opens the folder.
# DRAW_TEST_ERROR=1 makes one error two seconds after the start. Dump: NOTICE in the dock's.
# QA-OS: linux
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== the notice after an error ==="
D=$(mktemp -d); mkdir -p "$D/bin" "$D/logs"; printf '#!/bin/sh\nprintf "%%s" "$1" > "%s/opened"\n' "$D" > "$D/bin/xdg-open"; chmod +x "$D/bin/xdg-open"
KEEPDIR=$DRAW_CRASH_DIR; KEEPPATH=$PATH
cn() { N=$(grep -m1 "^NOTICE " "$DK_DUMP"); read -r _ ON KIND NX NY NW NH BS BR BX TXT <<< "$N"; }
cn_start() { draw_quit; rm -f "$DK_DUMP"; export DRAW_CRASH_DIR="$D/logs" DRAW_TEST_ERROR=1 PATH="$D/bin:$KEEPPATH"; draw_launch 15; export DRAW_CRASH_DIR=$KEEPDIR PATH=$KEEPPATH; unset DRAW_TEST_ERROR; dk_begin; for i in $(seq 20); do cn; [[ "$ON" == 1 ]] && break; wait_real 0.5 "the error"; done; }
cn; [[ "$ON" == 0 ]] && pass "no notice without an error" || fail "a notice: $N"
cn_start
[[ "$ON $KIND" == "1 1" && "$TXT" == "DRAW HIT AN ERROR AND WENT ON"* ]] && pass "the notice: $TXT" || fail "the notice: $N"
(( NX >= 0 && NX + NW <= VP_W && BS > 0 && BR > BS && BX > BR )) && pass "it fits, with its three buttons" || fail "the box: $N"
screenshot "crash-notice"
[[ -n "$(ls "$D/logs"/*-crash.log 2>/dev/null)" ]] && pass "the report is written" || fail "no report in $D/logs"
Y=$(( NY + NH / 2 ))
hover $(( NX + 20 )) $Y; wait_real 21 "longer than it stays"; cn; [[ "$ON" == 1 ]] && pass "it stays while the mouse is on it" || fail "it went"
click $(( NX + 20 )) $Y; wait_for 0.4 "a click on its text"; cn; [[ "$ON" == 1 ]] && pass "a click on its text leaves it" || fail "it went"
click $BR $Y; wait_real 0.8 "SHOW THE REPORT"; cn; [[ "$ON" == 0 && "$(cat "$D/opened" 2>/dev/null)" == *logs* ]] && pass "SHOW THE REPORT opens the folder: $(cat "$D/opened")" || fail "$N, opened $(cat "$D/opened" 2>/dev/null)"
info "--- the x, SAVE ---"
cn_start
click $BX $Y; wait_for 0.4 "the x"; cn; [[ "$ON" == 0 ]] && pass "the x closes it" || fail "the x: $N"
screenshot "crash-notice-gone"
cn_start
click $BS $Y; wait_for 1.0 "SAVE"; cn; [[ "$ON" == 0 ]] && pass "SAVE closes it" || fail "SAVE: $N"
[[ -s "$DRAW_ROOT/QA/.dock-dump.txt.flw" ]] && pass "and saves: the SAVE window for a new picture" || fail "no SAVE window"; screenshot "crash-notice-save"
key Escape; wait_for 0.6 "Esc"
rm -rf -- "$D"
draw_quit; draw_launch 15; dk_begin
assert_no_crash
assert_window_exists
