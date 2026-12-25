#!/bin/bash
# =============================================================================
# new-image-workspace.sh — QA test: a SYSTEMS preset brings its workspace (Rick
# 2026-12-25: "the workspace is always using what is chosen already and not what
# has been created in the presets by system").
#   ANSI / UNICODE / PETSCII -> TEXTMODE, TELETEXT -> TELETEXT, RIPSCRIP -> RIP,
#   shown in the dialog before OK; a system without one: the workspace from before
#   (not the last preset's), shown and used; the two columns need no scroll bar
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/new-image-setup-lib.sh"
info "=== NEW IMAGE: a system's workspace ==="
ns_begin
nw_names() { grep -m1 '^NEWIMGT ' "$NI_F" | sed 's/^[^|]*//' | tr '|' '\n' | sed '1d'; }
nw_tile() { # NAME: its tile on the SYSTEMS tab, wheeled into view, clicked
    local i k a
    i=$(nw_names | grep -n -x -F "$1" | head -1 | cut -d: -f1)
    [[ -n "$i" ]] || { fail "no tile $1"; return 1; }
    for k in $(seq 1 25); do
        grep -q "^NEWIMGC LT$i " "$NI_F" && break
        a=$(grep -m1 '^NEWIMGC LT[0-9]* ' "$NI_F" | awk '{print $2}'); ni_xy "$a"
        if (( i < ${a#LT} )); then scroll_up "$NX" "$NY"; else scroll_down "$NX" "$NY"; fi
        wait_for 0.3 "wheel"; ni_read
    done
    ni_click "LT$i"
}
live() { dk_settle; ns_get WORKSPACE; }
try() { # TILE WORKSPACE
    ni_open; ni_click TAB1; nw_tile "$1"
    [[ "$(no_val WORKSPACE)" == "$2" ]] && pass "$1: the dialog shows $2" || fail "$1: the dialog shows [$(no_val WORKSPACE)], not $2"
    screenshot "new-image-workspace"
    ni_click OK; wait_for 1.0 "made"
    [[ "$(live)" == "$2" ]] && pass "$1: opened in $2" || fail "$1: opened in [$(live)], not $2"
}
W0=$(live); info "starts in $W0"
try "ANSI 80X25" textmode
try "AMIGA LORES PAL" "$W0"
try "TELETEXT" teletext
try "RIPSCRIP" rip
try "C=64 PETSCII" textmode
try "GAME BOY" "$W0"
assert_no_crash
ns_end
