#!/usr/bin/env bash
# =============================================================================
# code-layer-new-name.sh - LAYER > NEW CODE LAYER...: the window has a NAME of its own (FLW.fresh).
# A name that is not there makes a starter program; one that is there opens; a chosen file wins.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL CODE_EDITOR=true
# =============================================================================
# QA-LAUNCH: self
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/file-window-lib.sh"
info "=== NEW CODE LAYER: a new name ==="

FW_DIR="/tmp/draw-qa-cln-$$"; A="$FW_DIR/programs"
mkdir -p "$FW_DIR/home" "$FW_DIR/data" "$A/more"
cp "$DRAW_ROOT/ASSETS/CODE/NEW-CODE-LAYER.draw.bas" "$A/there.draw.bas"
cp "$A/there.draw.bas" "$FW_DIR/keep.bas"
OLD_XDG="${XDG_DATA_HOME-__unset__}"
fw_home "$FW_DIR/home"; export XDG_DATA_HOME="$FW_DIR/data" DRAW_DATA_DIR="$FW_DIR/data/DRAW"
draw_quit; draw_settle; draw_launch 15
wait_for 1.0 "DRAW up"
rm -f "$FW_DUMPF"
n_code() { grep -c '^CLAY ' "$DRAW_ROOT/QA/.dock-dump.txt" 2>/dev/null; }
until_code() { local i; for i in $(seq 1 40); do [[ "$(n_code)" == "$1" ]] && return 0; sleep 0.1; done; return 1; }
new_code() { dk_park; key question; wait_for 1.0 "the command palette"; type_text "new code layer"; wait_for 0.6 "typed"; key Return; fw_open "NEW CODE LAYER"; }

new_code
[[ "$FW_MODE" == 0 ]] && pass "it is OPEN" || fail "mode $FW_MODE"
fw_go "$A"; fw_is FLWP "$A" "in the folder"
fw_is FLWK 0 "no file, no name: it waits"
fw_click NAME; type_text "a?b"; fw_is FLWK 0 "a bad name: it waits"; fw_is FLWH "A NAME CAN'T HAVE ?" "it says why"
key ctrl+a; type_text "star"
fw_is FLWK 1 "a new name: ready"
fw_is FLWG "$A/star.draw.bas" "it gets the ending"
fw_is FLWH "MAKES star.draw.bas*" "it says what it makes"
screenshot "new-name"
key ctrl+a; type_text "star.bas"; fw_is FLWG "$A/star.draw.bas" "a .bas becomes a .draw.bas"

# ----- a file chosen, a name typed: the last one counts -----
fw_file there.draw.bas; fw_is FLWN "" "a chosen file empties NAME"; fw_is FLWS "1 *" "it is chosen"
fw_click NAME; type_text "there"; fw_is FLWS "0 *" "a typed name: no file is chosen"
fw_is FLWH "there.draw.bas IS THERE*" "a name that is there is opened"

# ----- make it -----
key ctrl+a; type_text "star"; wait_for 0.3 "typed"
fw_click OK; fw_gone && pass "MAKE IT closes it"
until_code 1 && pass "a code layer" || fail "$(n_code) code layers"
grep -q "DRAW:LAYER" "$A/star.draw.bas" 2>/dev/null && pass "the starter program is written" || fail "no star.draw.bas"
grep -q '^CLAY .* star\.draw\.bas|' "$DRAW_ROOT/QA/.dock-dump.txt" && pass "the layer is that program" || fail "$(grep '^CLAY ' "$DRAW_ROOT/QA/.dock-dump.txt")"
wait_for 0.5 "settled"; screenshot "made"

# ----- one that is there, by its name -----
new_code; fw_is FLWP "$A" "the folder used last"
fw_click NAME; type_text "there"; key Return; wait_for 0.3 "taken"; key Return; fw_gone && pass "Enter, Enter opens it"
until_code 2 && pass "the second code layer" || fail "$(n_code) code layers"
cmp -s "$A/there.draw.bas" "$FW_DIR/keep.bas" && pass "its file is as it was" || fail "there.draw.bas was written over"

# ----- Ctrl+O has no NAME -----
key ctrl+o; fw_open "File > Open"
grep -q '^FLWC NAME [0-9]* [0-9]* [1-9]' <<< "$FWT" && fail "File > Open has a NAME" || pass "File > Open has none"
key Escape; fw_gone
assert_no_crash

draw_quit; draw_settle
fw_home_end; [[ "$OLD_XDG" == __unset__ ]] && unset XDG_DATA_HOME || export XDG_DATA_HOME="$OLD_XDG"
unset DRAW_DATA_DIR
[[ "$FW_DIR" == /tmp/draw-qa-cln-* ]] && rm -r "$FW_DIR"
