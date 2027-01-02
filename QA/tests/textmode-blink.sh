#!/bin/bash
# =============================================================================
# textmode-blink.sh - QA test: blinking text (TOOLS/TM-BLINK; Rick 2027-01-01: "if it's not ice colors
# on, the high attribute backgrounds are flashing foregrounds").
#   1. BLINK down: what is typed blinks; ICE COLOR on: a bright background, off: it blinks again, Ctrl+Z
#   2. VIEW > BLINKING (off in the QA settings): the canvas blinks, off again: it stands still
#   3. files: an .ans without SAUCE blinks; .ans .xb .bin .utf8ans .draw and back: the same cells blink,
#      beside a bright background too (.ans: 48;5); one that says iCE has bright backgrounds
#   4. a .gif has two frames, with it and without; a .png is the one with it
# Dump: TMBL button some-layer-blinks away view; TMC col row ch fg bg flags.
# QA-TIMEOUT: 240
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
info "=== blinking text ==="
tm_layer || exit 0
tmc() { dk_settle; grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f5,6; }
tmbl() { dk_settle; grep -m1 '^TMBL ' "$DK_DUMP" | cut -d' ' -f"$1"; }
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.4 "the first cell"; type_text "AA"; wait_for 0.4 "typed"
[[ "$(tmc)" == "4 1" && "$(tmbl 3)" == 0 ]] && pass "plain letters: red on blue" || fail "plain: TMC $(tmc), TMBL $(tmbl 3)"
txp_click BLINK; [[ "$(tmbl 2)" == -1 ]] && pass "BLINK is down" || fail "BLINK: $(grep -m1 '^TMBL' "$DK_DUMP")"
screenshot "blink-button"
type_text "BB"; wait_for 0.4 "typed"; read -r F B <<< "$(tmc)"
(( F >= 16 && B == 1 )) && [[ "$(tmbl 3)" == -1 ]] && pass "what is typed now blinks (color $F)" || fail "typed with BLINK: $F $B"
txp_click ICE; [[ "$(tmc)" == "4 9" ]] && pass "ICE COLOR on: a bright background" || fail "iCE on: $(tmc)"
txp_click ICE; [[ "$(tmc)" == "$F 1" ]] && pass "... off: it blinks again" || fail "iCE off: $(tmc)"
key ctrl+z; settle 0.5 "undo"; [[ "$(tmc)" == "4 9" ]] && pass "Ctrl+Z takes the switch back" || fail "undo: $(tmc)"
key ctrl+y; settle 0.5 "redo"; [[ "$(tmc)" == "$F 1" ]] && pass "Ctrl+Y again" || fail "redo: $(tmc)"

read -r _ COL ROW _ <<< "$(grep -m1 '^TMC ' "$DK_DUMP")"   # the letter typed last
TC="$(mktemp -d /tmp/draw-qa-tmblink-XXXXXX)"; mkdir -p "$TC/home"
phases() { # how many different pictures of the letter B there are in 1.5 s
    local i; cell_px $COL $ROW
    for i in 1 2 3 4 5 6 7 8 9 10 11 12; do QA_SNAP_NOW=1 snap_region $(( CX - 3 )) $(( CY - 6 )) 6 12 "blink$i"; magick "$SNAP_RESULT" rgb:- | md5sum; sleep 0.1; done | sort -u | wc -l
}
if [[ "$(uname)" == Linux ]]; then # (a picture takes too long elsewhere)
    palette_command() { key question; wait_for 0.8 "the command palette"; type_text "$1"; wait_for 0.5 "typed"; key Return; wait_real 1 "$1"; dk_park; dk_settle; }
    key Escape; settle 0.5 "typing done"; palette_command "Blinking Text"
    [[ "$(tmbl 5)" == -1 ]] && pass "VIEW > BLINKING is on" || fail "view: $(grep -m1 '^TMBL' "$DK_DUMP")"
    N1=$(phases); palette_command "Blinking Text"; N2=$(phases)
    (( N1 == 2 && N2 == 1 )) && pass "the letter comes and goes, and stands still with BLINKING off" || fail "pictures of it: $N1 on, $N2 off"
fi

python3 - "$TC" <<'P'
import sys, struct
d = sys.argv[1]; e = b"\x1b["
def sauce(ice): return b"\x1a" + (b"SAUCE00" + b" " * 83 + struct.pack("<IBBHHHHBB", 0, 1, 1, 80, 1, 0, 0, 0, ice)).ljust(128, b"\0")
body = e + b"0;5;31;44mAB" + e + b"0;33;46mCD" + e + b"0m\r\n"
open(d + "/t.ans", "wb").write(body)                # no SAUCE: as DOS, it blinks
open(d + "/i.ans", "wb").write(body + sauce(1))     # iCE
open(d + "/m.ans", "wb").write(e + b"0;5;31;44mAB" + e + b"0;33;48;5;9mCD" + e + b"0m\r\n" + sauce(0))
P
run() { ( cd "$DRAW_ROOT" && HOME="$TC/home" XDG_CONFIG_HOME="$TC/home/.config" APPDATA="$TC/home/.config" XDG_DATA_HOME="$TC/home/.local/share" DRAW_DATA_DIR="$TC/home/.local/share/DRAW" \
        XDG_CACHE_HOME="$TC/home/.cache" LOCALAPPDATA="$TC/home/.cache" timeout --foreground -k 5 120 "$DRAW_BIN" "$@" </dev/null >"$TC/out.txt" 2>&1 ); RC=$?; }
has() { LC_ALL=C grep -aqF -- "$2" "$1"; }
esc() { tr '\033' '^' < "$1" | head -c 160; }
bytes() { od -An -v -tx1 -j "$2" -N "$3" "$1" | tr -d ' \n'; }
run "$TC/t.ans" --export "$TC/a.ans" --export "$TC/a.xb" --export "$TC/a.bin" --export "$TC/a.utf8ans" --export "$TC/a.draw" --export "$TC/a.gif" --export "$TC/a.png"
has "$TC/a.ans" ";5;31;44m" && ! has "$TC/a.ans" ";5;33;46m" && pass "without SAUCE it blinks, and the .ans says so" || fail "a.ans: $(esc "$TC/a.ans")"
F="$(( 16#$(tail -c 23 "$TC/a.ans" | head -c 1 | od -An -tx1 | tr -d ' ') & 1 ))"; [[ "$F" == 0 ]] && pass "... its SAUCE says no iCE" || fail "flags $F"
[[ "$(bytes "$TC/a.bin" 0 8)" == "4194429443364436" ]] && pass ".bin: the blink bit" || fail "a.bin: $(bytes "$TC/a.bin" 0 8)"
[[ $(( 16#$(bytes "$TC/a.xb" 10 1) & 8 )) == 0 ]] && pass ".xb: blink, not iCE" || fail "a.xb flags $(bytes "$TC/a.xb" 10 1)"
has "$TC/a.utf8ans" ";5;31;44m" && pass ".utf8ans: blink" || fail "a.utf8ans: $(esc "$TC/a.utf8ans")"
for X in xb bin utf8ans draw; do
    run "$TC/a.$X" --export "$TC/b-$X.ans"
    if [[ "$X" == utf8ans ]]; then has "$TC/b-$X.ans" ";5;31;44m" && pass ".$X opened: still blinks" || fail "from .$X: $(esc "$TC/b-$X.ans")"
    else [[ "$(head -c 60 "$TC/b-$X.ans" | od -An -tx1)" == "$(head -c 60 "$TC/a.ans" | od -An -tx1)" ]] && pass ".$X opened: still blinks" || fail "from .$X: $(esc "$TC/b-$X.ans")"; fi
done
at() { magick "$1" -format "%[pixel:p{$2,$3}]" info: 2>/dev/null | tr -d ' ' | sed 's/^srgba*(\([0-9]*,[0-9]*,[0-9]*\).*/\1/'; }
[[ "$(magick identify "$TC/a.gif" | wc -l)" == 2 ]] && pass "the .gif has two frames" || fail "a.gif: $(magick identify "$TC/a.gif" 2>&1 | head -3)"
magick "$TC/a.gif" -coalesce "$TC/f%d.png"; ink() { magick "$1" -crop "16x16+$2+0" +repage -format %k info:; }
[[ "$(ink "$TC/f0.png" 0) $(ink "$TC/f1.png" 0) $(ink "$TC/f0.png" 16) $(ink "$TC/f1.png" 16)" == "2 1 2 2" ]] && pass "... the blinking letters in the first only, the others in both" || fail "colors: $(ink "$TC/f0.png" 0) $(ink "$TC/f1.png" 0) $(ink "$TC/f0.png" 16) $(ink "$TC/f1.png" 16)"
[[ "$(magick compare -metric AE "$TC/a.png" "$TC/f0.png" null: 2>&1 | cut -d' ' -f1)" == 0 ]] && pass "the .png is the one with them" || fail "png and first frame differ"
run "$TC/i.ans" --export "$TC/j.ans" --export "$TC/j.png"
[[ "$(at "$TC/j.png" 0 0)" == "85,85,255" ]] && has "$TC/j.ans" ";5;31;44m" && pass "a file with iCE: bright backgrounds, as before" || fail "iCE: $(at "$TC/j.png" 0 0) $(esc "$TC/j.ans")"
run "$TC/m.ans" --export "$TC/n.ans" --export "$TC/n.gif" --export "$TC/n.png"
has "$TC/n.ans" ";5;31;44m" && has "$TC/n.ans" "48;5;9m" && [[ "$(at "$TC/n.png" 16 0)" == "255,85,85" && "$(magick identify "$TC/n.gif" | wc -l)" == 2 ]] \
    && pass "blinking beside a bright background: the .ans keeps both" || fail "both: $(esc "$TC/n.ans") $(at "$TC/n.png" 16 0)"
assert_no_crash
rm -rf "$TC"
info "=== blinking text done ==="
