#!/bin/bash
# =============================================================================
# workspace-textmode-startup.sh — QA test: DRAW left in the TEXTMODE workspace
# starts in the last other one (Rick 2026-12-13: "when DRAW starts it should
# not be in TEXTMODE workspace ... it should instead go default or whatever the
# user used last that was not TEXTMODE - because it opens in pixel mode ... if a
# textmode layer is present in the file and the user left with that on, fine").
#   1 WORKSPACE=textmode, WORKSPACE_PIXEL=simple        -> simple
#   2 WORKSPACE=textmode, WORKSPACE_PIXEL= (none yet)  -> home (default here)
#   3 WORKSPACE=textmode + an .ans file on the command line -> textmode again
#   4 WORKSPACE=textmode + a PNG on the command line        -> simple
#   5 WORKSPACE=simple                                       -> simple (as before)
# Dump: WSA <active workspace id>; TMG ... (a TEXTMODE layer is current).
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE NEW_IMAGE_ON_STARTUP=0
# QA-TIMEOUT: 400
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

start() { # ARGS... - DRAW started fresh with these arguments
    draw_quit; draw_settle
    rm -f "$DK_DUMP"
    DRAW_EXTRA_ARGS="$*"
    draw_launch 15
    wait_for 2.0 "started with $*"
    local n=0
    while [[ ! -f "$DK_DUMP" && $n -lt 25 ]]; do sleep 0.2; n=$((n + 1)); done
    dk_settle
    WS=$(awk '$1=="WSA" {print $2; exit}' "$DK_DUMP")
    TMG=$(grep -m1 '^TMG ' "$DK_DUMP")
}
is() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1' (want $2)"; }

ANS="$DRAW_ROOT/QA/tests/fixtures/ansi-sample.ans"
PNG="$DRAW_ROOT/QA/.ws-tm-start.png"
convert -size 32x32 xc:red "$PNG" 2>/dev/null || magick -size 32x32 xc:red "$PNG"

info "=== 1 left in TEXTMODE, the last other one: simple ==="
start --option WORKSPACE=textmode --option WORKSPACE_PIXEL=simple
is "$WS" simple "starts in the last workspace that was not TEXTMODE"
assert_no_crash

info "=== 2 left in TEXTMODE, no other one yet: home ==="
start --option WORKSPACE=textmode --option WORKSPACE_PIXEL=
is "$WS" default "starts at home"
assert_no_crash

info "=== 3 left in TEXTMODE, an .ans opened at startup: TEXTMODE ==="
start --option WORKSPACE=textmode --option WORKSPACE_PIXEL=simple "$ANS"
[[ -n "$TMG" ]] && pass "the .ans opened as a TEXTMODE layer" || fail "no TEXTMODE layer from $ANS"
is "$WS" textmode "back in the TEXTMODE workspace"
screenshot workspace-textmode-startup-ans
assert_no_crash

info "=== 4 left in TEXTMODE, a PNG opened at startup: simple ==="
start --option WORKSPACE=textmode --option WORKSPACE_PIXEL=simple "$PNG"
is "$WS" simple "a picture: the last other workspace"
assert_no_crash

info "=== 5 left in simple: simple ==="
start --option WORKSPACE=simple
is "$WS" simple "any other workspace still reopens"
assert_no_crash

rm -f "$PNG"
draw_quit
