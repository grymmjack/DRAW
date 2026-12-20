#!/bin/bash
# =============================================================================
# textmode-export-layers.sh — text art export writes the visible TEXTMODE layers
# stacked, as the canvas shows them (PLANS/ANSIMATION.md part 1, Rick
# 2026-12-09: "composite layers down up? so it renders what is visible? ... it
# would render/save on EXPORT what i am seeing").
#
# TOOLS/TEXTMODE TM_composite_into (the cell rule, unit-tested in
# textmode-unit.bas) + TOOLS/TEXTMODE-IO TM_export_order$ / TM_export_file%:
#   an .ans opened (HELLO WORLD rows: layer 1), Duplicate Layer, the copy
#   emptied (Delete) and a half-block stroke drawn on it lower down:
#   - Ctrl+S: the .ans holds both - row 0's HELLO WORLD 00 (layer 1, the copy
#     empty there) and the stroke's half blocks (the copy)
#   - the copy's eye off, Ctrl+S: the stroke is gone from the file
#   - eye on, Settings EXPORT ALL VISIBLE LAYERS off (--option): the current
#     layer (the copy) alone - no HELLO
#
# QA-TIMEOUT: 160
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE SAVE_DRAW_SIDECAR=TRUE ANTIALIAS=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: export writes the visible layers stacked ==="
EL_DIR="/tmp/draw-qa-tmlayers-$$"
mkdir -p "$EL_DIR"
python3 - "$EL_DIR" <<'PY'
import sys, os
open(os.path.join(sys.argv[1], 'art.ans'), 'wb').write(b''.join(b'\x1b[0;1;31mHELLO WORLD %02d\r\n' % i for i in range(6)))
PY
EL_F="$EL_DIR/art.ans"
check() { python3 -c "import sys; b=open(sys.argv[1],'rb').read(); sys.exit(0 if ($1) else 1)" "$EL_F" 2>/dev/null; }
geo() {
    HG_S=""
    read -r _ HG_S HG_COLS HG_ROWS HG_CW HG_CH HG_X0 HG_Y0 _ <<< "$(grep -m1 '^TMHG ' "$DK_DUMP")"
    read -r _ CAN_W CAN_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"
    read -r _ CV_X CV_Y CV_W CV_H _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
}
settle() { wait_for 0.5 "$1"; dk_park; dk_settle; geo; }
hxy() { # half-block (X, Y) -> viewport px of its centre: VX VY
    local cx=$(( HG_X0 + $1 * HG_CW + HG_CW / 2 )) cy=$(( HG_Y0 + $2 * HG_CH / 2 + HG_CH / 4 ))
    VX=$(( CV_X + (cx * CV_W + CV_W / 2) / CAN_W )); VY=$(( CV_Y + (cy * CV_H + CV_H / 2) / CAN_H ))
}
open_cli() { # DRAW launched with art.ans [extra args]
    draw_quit; draw_settle; rm -f "$DK_DUMP"
    DRAW_EXTRA_ARGS="$* $EL_F"; draw_launch 15; DRAW_EXTRA_ARGS=""
    wait_for 1.5 "opened art.ans"
    local n=0; while [[ ! -f "$DK_DUMP" && $n -lt 20 ]]; do sleep 0.2; n=$((n + 1)); done
}
stack() { # duplicate the layer, empty the copy, a stroke on it across half-row 9 (row 4, right of the text)
    key Escape; settle "editing done"
    key ctrl+shift+d; settle "Duplicate Layer"
    key b; settle "Brush tool"
    key Delete; settle "the copy emptied"
    local ax; hxy 20 9; ax=$VX; hxy 30 9; drag "$ax" "$VY" "$VX" "$VY"; settle "a stroke on the copy"
}

open_cli
geo
[[ -n "$HG_S" ]] || { key t; settle "the Text tool"; }
[[ -n "$HG_S" ]] && pass "art.ans open: a TEXTMODE layer (${HG_COLS}x$HG_ROWS)" || { fail "no TEXTMODE layer: [$(grep -m1 '^TMHG ' "$DK_DUMP")]"; assert_no_crash; exit 0; }
stack
info "row 4 on the copy: $(grep -m1 "^TMHR 4 " "$DK_DUMP" | sed "s/.*|//" | cut -c37-64)"
screenshot "textmode-export-layers-stack"

# --- both layers visible: Ctrl+S writes them stacked ---
key ctrl+s; settle "saved"
check "b'HELLO WORLD 00' in b" && pass "Ctrl+S: layer 1's HELLO WORLD 00 is in the .ans (the copy is empty there)" || fail "no HELLO in the .ans: $(head -c 80 "$EL_F" | cat -v)"
check "(b.count(bytes([223])) + b.count(bytes([220])) + b.count(bytes([219]))) >= 10" && pass "... and the copy's stroke: its half blocks" || fail "no half blocks in the .ans ($(wc -c < "$EL_F") bytes)"

# --- the copy's eye off: not in the file ---
click $(( LP_X + 7 )) $(( LP_Y + 16 + 10 )); settle "the copy's eye off" # (row 0: the top layer)
key ctrl+s; settle "saved"
check "b'HELLO WORLD 00' in b and (b.count(bytes([223])) + b.count(bytes([220])) + b.count(bytes([219]))) == 0" && pass "the copy hidden: the .ans has layer 1 only" || fail "hidden copy: half blocks $(python3 -c "import sys; b=open(sys.argv[1],'rb').read(); print(b.count(bytes([223]))+b.count(bytes([220]))+b.count(bytes([219])))" "$EL_F")"
click $(( LP_X + 7 )) $(( LP_Y + 16 + 10 )); settle "the copy's eye on"
assert_no_crash

# --- EXPORT ALL VISIBLE LAYERS off: the current layer (the copy) alone ---
python3 - "$EL_DIR" <<'PY'
import sys, os
open(os.path.join(sys.argv[1], 'art.ans'), 'wb').write(b''.join(b'\x1b[0;1;31mHELLO WORLD %02d\r\n' % i for i in range(6)))
PY
open_cli --option TEXTMODE_EXPORT_VISIBLE=FALSE
geo; [[ -n "$HG_S" ]] || { key t; settle "the Text tool"; }
stack
key ctrl+s; settle "saved"
check "b'HELLO' not in b and (b.count(bytes([223])) + b.count(bytes([220])) + b.count(bytes([219]))) >= 10" && pass "EXPORT ALL VISIBLE LAYERS off: the current layer alone (its stroke, no HELLO)" || fail "current only: HELLO $(grep -c HELLO "$EL_F")"
assert_no_crash

draw_quit; draw_settle
rm -rf -- "${EL_DIR:?}"
# (no relaunch: the runner starts every test on a fresh DRAW)
info "=== TEXTMODE export layers: done ==="
