#!/bin/bash
# =============================================================================
# shell-children-reaped.sh — QA test: no <defunct> children after a launch
#
# Rick 2026-12-10: three [DRAW.run] <defunct> processes under his DRAW, one per
# TEXTMODE "OPEN IN EXTERNAL EDITOR". QB64-PE's SHELL _DONTWAIT (Linux / macOS)
# forks a child that runs system() and is never waited for (libqb shell.cpp),
# so each launch - an editor, xdg-open, a folder, the manual - left a zombie
# until DRAW quit. LOOP_end now collects ended children once a second
# (gj_reap_children, native/proc_alive.h).
#
# Here the editor is a script that logs its start and ends at once: open it
# three times from the command palette (three lines in the log - it really
# ran), then DRAW must have no zombie children.
#
# QA-TIMEOUT: 120
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_EDITORS=REAPTEST|/tmp/draw-qa-reap-editor.sh
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== SHELL _DONTWAIT children are collected ==="
[[ "${QA_OS:-Linux}" != Windows ]] || { skip "shell-children-reaped: Windows has no zombie processes"; return 0; }

SR_DIR="/tmp/draw-qa-reap-$$"
SR_ED=/tmp/draw-qa-reap-editor.sh; SR_LOG=/tmp/draw-qa-reap-editor.log
mkdir -p "$SR_DIR"
printf '\033[0mREAP TEST\r\n' > "$SR_DIR/art.ans"
printf '#!/bin/sh\necho "$@" >> %s\n' "$SR_LOG" > "$SR_ED"; chmod +x "$SR_ED"; rm -f "$SR_LOG"
trap 'rm -rf -- "${SR_DIR:?}"; rm -f "$SR_ED" "$SR_LOG"' EXIT

settle() { wait_for 0.5 "$1"; dk_park; dk_settle; }
pal_cmd() { park_mouse; key question; wait_for 1.0 "palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
zombies() { ps -A -o ppid= -o stat= 2>/dev/null | awk -v p="$DRAW_PID" '$1 == p && $2 ~ /^Z/' | wc -l | tr -d ' '; }

draw_quit; draw_settle; rm -f "$DK_DUMP"
DRAW_EXTRA_ARGS="$SR_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"; assert_no_crash
settle "opened"
key Escape; settle "editing done (the layer stays current)"
Z0=$(zombies)
info "zombie children at start: $Z0"
for i in 1 2 3; do
    pal_cmd "open in external editor"; settle "launched the editor ($i)"
done
wait_for 2.5 "the children end, LOOP_end collects them"
N_RUN=$(wc -l < "$SR_LOG" 2>/dev/null | tr -d ' ')
[[ "${N_RUN:-0}" == 3 ]] && pass "the editor ran three times" || fail "the editor ran ${N_RUN:-0} times (expected 3)"
Z1=$(zombies)
[[ "$Z1" == 0 ]] && pass "three launches: no <defunct> children" || fail "$Z1 <defunct> children of DRAW ($DRAW_PID) after three launches"
assert_no_crash
