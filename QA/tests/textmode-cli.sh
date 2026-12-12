#!/bin/bash
# =============================================================================
# textmode-cli.sh — QA test: starting DRAW'straight into a new document from the
# command line (TXC, Rick 2026-12-12: "./DRAW.run --textmode ansi --new ...
# shows the normal draw startup, with new dialog, and nothing setup").
#   - --textmode           : an ANSI 80x25 TEXTMODE layer, the textmode workspace
#   - --textmode petscii   : a C=64 PETSCII 40x25 layer
#   - --textmode ascii     : the ANSI page as ASCII
#   - --new vga --new-set WIDTH=160 : the VGA preset with its width changed
#   - --new no-such-preset : a warning, no crash, no document from it
#   - --textmode FILE      : the file opens (the kind word is optional)
#   - an unknown flag (--texmode) is named on the console (CLI-UNK); --tag walk
#     (a flag of DRAW's and its value) is not
# Dump: TMG slot cols rows cellW cellH kind(0 ASCII 1 ANSI 2 PETSCII) ...;
# CANVAS w h; TBED ... <active workspace id>; TXP vis ...
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-TIMEOUT: 600
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

start() { # ARGS... - DRAW'started fresh with these arguments
    draw_quit; draw_settle
    rm -f "$DK_DUMP"
    DRAW_EXTRA_ARGS="$*"
    draw_launch 15
    wait_for 2.0 "started with $*"
    # (not dk_begin: its Escape ends the editing that --textmode starts in)
    local n=0
    while [[ ! -f "$DK_DUMP" && $n -lt 25 ]]; do sleep 0.2; n=$((n + 1)); done
    dk_settle
    read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH G_KIND _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
    read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    WS=$(grep -m1 '^TBED ' "$DK_DUMP" | awk '{print $NF}')
    read -r _ T_VIS _ <<< "$(grep -m1 '^TXP ' "$DK_DUMP")"
}
is() { [[ "$1" == "$2" ]] && pass "$3: $1" || fail "$3: '$1' (want $2)"; }

info "=== --textmode (no kind) ==="
start --textmode
is "$G_KIND" 1 "a TEXTMODE layer, ANSI, being edited (ready to type)"
is "${G_COLS}x$G_ROWS" 80x25 "80 x 25 cells"
is "${WS,,}" textmode "the textmode workspace"
[[ -n "$T_VIS" && "$T_VIS" != 0 ]] && pass "the TEXTMODE panel shows" || fail "no TEXTMODE panel (TXP '$T_VIS')"
screenshot textmode-cli-ansi
assert_no_crash

info "=== --textmode petscii ==="
start --textmode petscii
is "$G_KIND" 2 "PETSCII"
is "${G_COLS}x$G_ROWS" 40x25 "40 x 25 cells"
is "${CV_W}x$CV_H" 320x200 "the C=64 screen"
screenshot textmode-cli-petscii
assert_no_crash

info "=== --textmode ascii ==="
start --textmode ascii
is "$G_KIND" 0 "ASCII"
is "${G_COLS}x$G_ROWS" 80x25 "80 x 25 cells"
assert_no_crash

info "=== --new vga --new-set WIDTH=160 ==="
start --new vga --new-set WIDTH=160
is "${CV_W}x$CV_H" 160x200 "VGA's 320x200 with WIDTH=160"
[[ -z "$G_SLOT" ]] && pass "no TEXTMODE layer (VGA is a picture)" || fail "a TEXTMODE layer ($G_SLOT) from VGA"
assert_no_crash

info "=== --new no-such-preset ==="
start --new no-such-preset-xyz --new-set WIDTH=111
[[ "$CV_W" != 111 ]] && pass "not made from a preset that is not there (canvas ${CV_W}x$CV_H)" || fail "made a ${CV_W}-wide canvas anyway"
assert_no_crash

info "=== --textmode FILE ==="
F="$DRAW_ROOT/QA/.textmode-cli.ans"
printf 'HELLO\r\n' > "$F"
start --textmode "$F"
[[ -n "$G_SLOT" ]] && pass "the file opened as a TEXTMODE layer (kind $G_KIND)" || fail "no TEXTMODE layer from $F"
is "${WS,,}" textmode "the textmode workspace"
rm -f "$F"
assert_no_crash

info "=== an unknown flag is named, and a flag's value is never the file ==="
start --texmode --tag walk
if grep -q 'unknown option(s): --texmode' "$DRAW_CONSOLE_LOG" 2>/dev/null; then pass "--texmode (a typo): named on the console"; else fail "no warning for --texmode: $(tail -3 "$DRAW_CONSOLE_LOG" 2>/dev/null | tr '\n' ' ')"; fi
if grep -qE 'unknown option\(s\):.*(--tag|walk)' "$DRAW_CONSOLE_LOG" 2>/dev/null; then fail "--tag or its value named as unknown"; else pass "--tag walk: a flag of DRAW's and its value, not named"; fi
assert_no_crash

DRAW_EXTRA_ARGS=""
info "=== textmode-cli done ==="
