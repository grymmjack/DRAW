#!/bin/bash
# =============================================================================
# workspace-textmode-open.sh — QA test: a file that opens on a TEXTMODE layer
# switches to the TEXTMODE workspace (Rick 2026-12-13: "when a file is opened
# from recent menu or otherwise, and focuses a TEXTMODE layer, please remember
# to restore the CTRL+SHIFT+F12 textmode layout"). WS_after_open, the frame
# after DRW_load / TM_open_document%; cfg WORKSPACE_TEXTMODE_ON_OPEN (QA's own
# cfg has it 0, so the other tests keep their layout - this one turns it on).
#   1 in simple, an .ans on the command line             -> textmode
#   2 the same with WORKSPACE_TEXTMODE_ON_OPEN=0          -> simple
#   3 in simple, a PNG on the command line                -> simple
#   4 in simple, File > Open an .ans                      -> textmode
#   5 Ctrl+Shift+F12 again                                -> simple (where it came from)
# Dump: WSA <active workspace id>; TMG ... (a TEXTMODE layer is current).
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE NEW_IMAGE_ON_STARTUP=0
# QA-TIMEOUT: 300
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
    dk_settle; ws_read
}
ws_read() { WS=$(awk '$1=="WSA" {print $2; exit}' "$DK_DUMP"); TMG=$(grep -m1 '^TMG ' "$DK_DUMP"); }
is() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1' (want $2)"; }

TO_DIR="/tmp/draw-qa-wsopen-$$"
mkdir -p "$TO_DIR"
cp "$DRAW_ROOT/QA/tests/fixtures/ansi-sample.ans" "$TO_DIR/a-art.ans"
ANS="$TO_DIR/a-art.ans"
PNG="$TO_DIR/b-pic.png"
convert -size 32x32 xc:red "$PNG" 2>/dev/null || magick -size 32x32 xc:red "$PNG"

info "=== 1 an .ans on the command line: TEXTMODE ==="
start --option WORKSPACE=simple --option WORKSPACE_TEXTMODE_ON_OPEN=1 "$ANS"
[[ -n "$TMG" ]] && pass "the .ans opened as a TEXTMODE layer" || fail "no TEXTMODE layer from $ANS"
is "$WS" textmode "opened on a TEXTMODE layer: the TEXTMODE workspace"
assert_no_crash

info "=== 2 the setting off: the workspace stays ==="
start --option WORKSPACE=simple --option WORKSPACE_TEXTMODE_ON_OPEN=0 "$ANS"
is "$WS" simple "WORKSPACE_TEXTMODE_ON_OPEN=0: as it was"
assert_no_crash

info "=== 3 a PNG: the workspace stays ==="
start --option WORKSPACE=simple --option WORKSPACE_TEXTMODE_ON_OPEN=1 "$PNG"
is "$WS" simple "a picture: as it was"
assert_no_crash

info "=== 4 File > Open an .ans while in simple: TEXTMODE ==="
start --option WORKSPACE=simple --option WORKSPACE_TEXTMODE_ON_OPEN=1
is "$WS" simple "starts in simple"
key ctrl+o; wait_for 1.5 "the Open dialog"
key ctrl+l; wait_for 0.4 "the path field"; type_text "$TO_DIR"; key Return; wait_for 0.8 "in $TO_DIR"
key Home; wait_for 0.4 "a-art.ans selected"
key Return; wait_for 2.0 "opened from the dialog"
dk_park; dk_settle; ws_read
[[ -n "$TMG" ]] && pass "File > Open: a TEXTMODE layer" || fail "File > Open: no TEXTMODE layer"
is "$WS" textmode "File > Open on a TEXTMODE layer: the TEXTMODE workspace"
screenshot workspace-textmode-open
assert_no_crash

info "=== 5 Ctrl+Shift+F12: back where it came from ==="
key ctrl+shift+F12; wait_for 1.5 "the workspace hotkey"
dk_park; dk_settle; ws_read
is "$WS" simple "the hotkey pressed again: back to simple"
assert_no_crash

rm -rf "$TO_DIR"
draw_quit
