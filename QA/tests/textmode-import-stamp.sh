#!/bin/bash
# =============================================================================
# textmode-import-stamp.sh — QA test: File > IMPORT IMAGE... onto a TEXTMODE
# layer comes in as a STAMP (R4-50, Rick 2026-12-08: "File -> Import Image -
# this should also support text mode - import as a stamp mode").
#
#   1 a text-art file (.xb, 6 x 2): its cells up as a stamp float at the cursor;
#     Space stamps, Esc ends - the cells are on the grid; Ctrl+Z takes them off
#   2 a picture (48 x 32 PNG): the CONVERT dialog for the layer - ANSI fixed
#     (the kind buttons disabled, no font buttons), FIT = 6 x 2 cells of 8 x 16,
#     the button STAMP; Enter -> its cells as a stamp
#   3 the same dialog, Esc: nothing comes in
#   4 a preset loaded in that dialog: its options, the layer's iCE and kind kept
#
# Dumps: TMG / TMR / TMSEL (while editing; TMSEL's last field = a float is up),
# <dump>.tconv (TCD open result kind cols rows gw gh ..., TCC name x y w h dis).
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== IMPORT IMAGE onto a TEXTMODE layer: a stamp ==="
IS_DIR="$(mktemp -d /tmp/draw-qa-tmimpst-XXXXXX)"
python3 - "$IS_DIR" <<'PY'
import sys, os, struct
d = sys.argv[1]
open(os.path.join(d, 'art.ans'), 'wb').write(b''.join(b'\x1b[0;1;31mHELLO WORLD %02d\r\n' % i for i in range(10)))
cells = b''.join(bytes([ord(c), 0x4e]) for c in 'ABCDEFGHIJKL')  # yellow on red
open(os.path.join(d, 'st.xb'), 'wb').write(b'XBIN\x1a' + struct.pack('<HHBB', 6, 2, 16, 0) + cells)
PY
magick -size 24x32 xc:'#ff0000' -size 24x32 xc:'#0000ff' +append "PNG32:$IS_DIR/pic.png"
# presets (section 4) in a scratch data folder; one of ours sorts first
IS_OLD_XDG="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$IS_DIR/data"
mkdir -p "$XDG_DATA_HOME/DRAW/CONVERT-PRESETS/ANSI"
printf 'KIND=ANSI\nICE=-1\nBRIGHTNESS=0.5\n' > "$XDG_DATA_HOME/DRAW/CONVERT-PRESETS/ANSI/0 QA Ice.tcp"

TC_F="$DK_DUMP.tconv"
tcd() { grep -m1 '^TCD ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }
tcc_dis() { awk -v n="$1" '$1=="TCC" && $2==n {print $7; exit}' "$TC_F" 2>/dev/null; }
tsel() { grep -m1 '^TMSEL ' "$DK_DUMP" | cut -d' ' -f2-; }
tr_row() { local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done; sed 's/^[^|]*|//' <<< "$l"; }
editing() { grep -q '^TMG ' "$DK_DUMP"; }
tkey() { key "$@"; wait_for 0.3 "key $*"; dk_park; dk_settle; }
cmd() { # NAME: the command palette runs it
    local try ok=0
    for try in 1 2 3; do
        dk_park; key question; wait_for 1.0 "command palette"
        grep -q '^POPUP cmdpalette' "$DK_DUMP" 2>/dev/null && { ok=1; break; }
        dk_settle; grep -q '^POPUP cmdpalette' "$DK_DUMP" 2>/dev/null && { ok=1; break; }
    done
    (( ok )) || { fail "no command palette for '$1'"; return 1; }
    type_text "$1"; wait_for "$(awk -v n=${#1} 'BEGIN{printf "%.1f", 0.6 + n * 0.08}')" "filtered"
    key Return; wait_for 1.5 "$1"
}
import_file() { # NAME: editing ended, File > Import Image, the name
    tkey Escape; tkey Escape
    editing && { fail "still editing before IMPORT IMAGE"; return 1; }
    cmd "Import Image" || return 1
    type_text "$1"; wait_for 0.4 "typed"; key Return Return; wait_for 1.5 "import $1"; dk_park; dk_settle
}

draw_quit; draw_settle; rm -f "$DK_DUMP" "$TC_F"
DRAW_EXTRA_ARGS="--option LAST_DIR_IMPORT=$IS_DIR $IS_DIR/art.ans"; draw_launch 15; DRAW_EXTRA_ARGS=""
wait_for 1.5 "opened art.ans"
n=0; while [[ ! -f "$DK_DUMP" && $n -lt 20 ]]; do sleep 0.2; n=$((n + 1)); done
dk_park; dk_settle # (no dk_begin: it ends the editing)
n=0; while ! grep -q "^TMR 0 " "$DK_DUMP" 2>/dev/null && (( n < 25 )); do sleep 0.2; n=$((n + 1)); done
ROW_START=$(tr_row 0 | cut -c1-8) # ("." = a space cell)
editing && [[ "$ROW_START" == HELLO?WO ]] && pass "art.ans open, being edited" || fail "start: row 0 [$ROW_START]"
assert_no_crash

# 1 a text-art file -> a stamp
import_file st.xb
screenshot "tm-import-stamp-xb"
if editing; then
    [[ "$(tsel | cut -d' ' -f6)" == "-1" ]] && pass "st.xb: a float is up (editing again)" || fail "st.xb: no float - TMSEL [$(tsel)]"
    [[ "$(tr_row 0 | cut -c1-8) $(tr_row 1 | cut -c1-8)" == "ABCDEFWO GHIJKLWO" ]] && pass "the stamp shows its 6 x 2 cells at the cursor (0,0)" || fail "stamp rows: [$(tr_row 0 | cut -c1-8)] [$(tr_row 1 | cut -c1-8)]"
else
    fail "st.xb: not editing after the import"
fi
tkey space; tkey Escape
[[ "$(tsel | cut -d' ' -f6)" == "0" && "$(tr_row 0 | cut -c1-8)" == "ABCDEFWO" ]] && pass "Space stamped, Esc ended the stamp: the cells stay" || fail "after Space / Esc: TMSEL [$(tsel)] row 0 [$(tr_row 0 | cut -c1-8)]"
tkey ctrl+z
[[ "$(tr_row 0 | cut -c1-8)" == "$ROW_START" ]] && pass "Ctrl+Z takes the stamp off" || fail "undo: row 0 [$(tr_row 0 | cut -c1-8)]"
assert_no_crash

# 2 a picture -> the CONVERT dialog for the layer -> a stamp
import_file pic.png
screenshot "tm-import-stamp-dialog"
[[ "$(tcd | cut -d' ' -f1,3-7)" == "1 0 6 2 8 16" ]] && pass "pic.png: the CONVERT dialog - ANSI, FIT 6 x 2 cells of 8 x 16" || fail "dialog: TCD [$(tcd)]"
[[ "$(tcc_dis K:ANSI) $(tcc_dis K:PETSCII)" == "1 1" ]] && pass "the kind is the layer's (its buttons disabled)" || fail "kind buttons: [$(tcc_dis K:ANSI)] [$(tcc_dis K:PETSCII)]"
grep -q '^TCC F:' "$TC_F" && fail "font buttons shown (the font is the layer's)" || pass "no font buttons: the layer's font"
key Return; wait_for 1.0 "stamp"; dk_park; dk_settle
[[ "$(tcd | cut -d' ' -f1-2)" == "0 1" ]] && pass "Enter: the dialog closed (STAMP)" || fail "after Enter: TCD [$(tcd)]"
if editing; then
    [[ "$(tsel | cut -d' ' -f6)" == "-1" ]] && pass "the picture's cells up as a stamp" || fail "no float: TMSEL [$(tsel)]"
    R0=$(tr_row 0 | cut -c1-6)
    [[ "$R0" != "${ROW_START:0:6}" && "$(tr_row 0 | cut -c7-8)" == "WO" ]] && pass "6 cells of it over row 0 ([$R0]), the rest of the row as it was" || fail "row 0 [$(tr_row 0 | cut -c1-10)]"
else
    fail "pic.png: not editing after the stamp"
fi
tkey space; tkey Escape
assert_no_crash

# 3 the dialog, Esc: nothing comes in
import_file pic.png
[[ "$(tcd | cut -d' ' -f1)" == "1" ]] && pass "the dialog again" || fail "no dialog: TCD [$(tcd)]"
key Escape; wait_for 0.8 "cancel"; dk_park; dk_settle
[[ "$(tcd | cut -d' ' -f1-2)" == "0 0" ]] && pass "Esc: the dialog closed, nothing converted" || fail "esc: TCD [$(tcd)]"
editing && [[ "$(tsel | cut -d' ' -f6)" == "-1" ]] && fail "a float came up after Esc" || pass "no stamp after Esc"
assert_no_crash

# 4 a preset in the stamp's dialog: its options, but the layer's iCE stays (R4-59)
tck() { awk -v k="$1" '$1=="TCK" && $2==k {print $3; exit}' "$TC_F" 2>/dev/null; }
tcp() { grep -m1 '^TCP ' "$TC_F" 2>/dev/null | cut -d' ' -f2-; }
import_file pic.png
L_ICE=$(tck ICE)
l=$(grep -m1 '^TCC P:LIST ' "$TC_F"); read -r _ _ px py pw ph _ <<< "$l"
click $(( px + pw / 2 )) $(( py + ph / 2 )); wait_for 0.8 "the preset list"
read -r _ lx ly lw lrh _ _ <<< "$(grep -m1 '^TCL ' "$TC_F" | cut -d' ' -f2-)"
click $(( lx + lw / 2 )) $(( ly + lrh / 2 )); wait_for 1.0 "0 QA Ice"
[[ "$(tcp)" == "0 |0 QA Ice" && "$(tck BRIGHTNESS)" == 50 ]] && pass "the stamp's dialog loads a preset (BRIGHTNESS 0.5)" || fail "stamp preset: TCP [$(tcp)] BRIGHTNESS $(tck BRIGHTNESS)"
[[ -n "$L_ICE" && "$(tck ICE)" == "$L_ICE" ]] && pass "...but iCE stays the layer's ($L_ICE), not the preset's" || fail "stamp ice: $(tck ICE) (layer $L_ICE)"
[[ "$(tcd | cut -d' ' -f3)" == 0 && "$(tcc_dis K:PETSCII)" == 1 ]] && pass "...and the kind the layer's" || fail "stamp kind: TCD [$(tcd)]"
key Return; wait_for 1.0 "stamp"; dk_park; dk_settle
editing && [[ "$(tsel | cut -d' ' -f6)" == "-1" ]] && pass "STAMP after the preset: the cells up as a stamp" || fail "stamp after preset: TMSEL [$(tsel)]"
tkey Escape
assert_no_crash
assert_window_exists

draw_quit; draw_settle
if [[ "$IS_OLD_XDG" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$IS_OLD_XDG"; fi
rm -rf "${IS_DIR:?}"
info "=== IMPORT IMAGE onto a TEXTMODE layer done ==="
