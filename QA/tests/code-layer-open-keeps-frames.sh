#!/bin/bash
# =============================================================================
# code-layer-open-keeps-frames.sh - QA test: a .draw whose code layer has frames is opened and its program has changed (or
#   an include is missing), so DRAW draws every frame again: the saved ones stay until each has its new picture.
#   The sheet was cleared first: SAMPLES/CODE-LAYERS/BALLDROP-DEMO.draw was empty for a minute (2026-12-30, CLAY_load_check)
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers: opening keeps the saved frames until they are drawn again ==="
CK_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CK_DIR="$(mktemp -d /tmp/draw-qa-steps-XXXXXX)"
mkdir -p "$CK_DIR/data/DRAW" "$CK_DIR/doc"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CK_DIR"; return 0 2>/dev/null || exit 0
fi

cat > "$CK_DIR/doc/keys.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 320 30
'$DRAW:REFRESH MANUAL
'$UX:INPUT CLOCK RANGE -60 120 -3 0.05 "CLOCK"
$CONSOLE:ONLY
DIM OUTPUT$, W&, H&, IMG&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
W& = VAL(COMMAND$(2)): IF W& < 1 THEN W& = 320
H& = VAL(COMMAND$(3)): IF H& < 1 THEN H& = 30
IMG& = _NEWIMAGE(W&, H&, 32)
_DEST IMG&
LINE (0, 0)-(W& - 1, H& - 1), _RGB32(120 + 10 * VAL(ENVIRON$("DRAW_CLOCK")), 80, 160), BF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
SYSTEM 0
EOF

ck_line() { grep -m1 "^$1 " "$CK_DUMPF" 2>/dev/null; }
ck_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ck_read() { # J_* K_* A_CUR CLOCK KC_* KEYS (how many keys the lane has)
    ck_settle
    read -r _ J_STATE J_RENDERS _ <<< "$(ck_line CLAYJ)"
    read -r _ K_SLOT K_STATE K_BUSY _ <<< "$(ck_line CLAY)"
    read -r _ H_N _ <<< "$(ck_line HIST)"
    read -r _ _ _ A_CUR _ <<< "$(ck_line ANIM)"
    CLOCK=$(sed -n 's/^LPPV CLOCK=//p' "$CK_DUMPF" | head -1)
    read -r _ _ KC_ST KC_X KC_Y <<< "$(ck_line 'LPPK CLOCK')"
}
ck_wait_idle() { # SECS
    local t=0
    while (( t < $1 * 2 )); do
        ck_read
        [[ "$J_STATE" == 0 && "${K_BUSY:-0}" == 0 ]] && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
ck_open() {
    draw_quit; draw_settle; rm -f "$CK_DUMPF"
    DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $1"
    draw_launch 15; wait_for 1.0 "DRAW up on $(basename "$1")"
    assert_no_crash
}
CK_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CK_DIR/data"
export DRAW_DATA_DIR="$CK_DIR/data/DRAW"

# -- the .draw: a batch export renders the layer (and trusts the source); then 4 frames --
draw_quit; draw_settle
( cd "$DRAW_ROOT" && timeout --foreground -k 5 180 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$CK_DIR/doc/keys.draw.bas" --export "$CK_DIR/doc/flat.draw" </dev/null >"$CK_DIR/cli.txt" 2>&1 )
CK_BLOB=$(python3 -c "import struct;print(struct.pack('<10h',1,40,30,0,0,8,1,12,0,0).hex())")
if [[ -s "$CK_DIR/doc/flat.draw" ]] && python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$CK_DIR/doc/flat.draw" "$CK_DIR/doc/pic.draw" drAn "$CK_BLOB" \
    && grep -qa drCd "$CK_DIR/doc/pic.draw"; then
    pass "pic.draw: a 320x30 code layer, 8 frames of 40x30"
else
    fail "no pic.draw: $(tail -3 "$CK_DIR/cli.txt" | tr '\n' ' ')"
    rm -rf "$CK_DIR"; return 0 2>/dev/null || exit 0
fi

# two keys (frame 1, frame 8), so each frame has a picture of its own; saved
ck_open "$CK_DIR/doc/pic.draw"; ck_wait_idle 90 || fail "not idle after opening"
click "$KC_X" "$KC_Y"; wait_for 0.6 "CLOCK diamond"; ck_wait_idle 60
park_mouse; key KP_9; wait_for 0.6 "frame 8"; ck_read
read -r _ _ SX SY SW SH <<< "$(ck_line 'LPPB CLOCK')"
hover $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.3 "over the slider"
for _ in 1 2 3 4 5 6; do scroll_up $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.1 "wheel"; done
wait_for 0.6 "wheeled"; ck_wait_idle 60; [[ "$KC_ST" == 2 ]] && pass "keys on frame 1 and frame 8" || fail "diamond $KC_ST on frame $A_CUR"
B0=$(md5sum < "$CK_DIR/doc/pic.draw"); park_mouse; key ctrl+s; wait_for 1.5 "saved"
[[ "$(md5sum < "$CK_DIR/doc/pic.draw")" != "$B0" ]] && pass "saved with its 8 pictures" || { screenshot "not-saved"; fail "Ctrl+S wrote nothing"; }

# the program changes after the save: the same picture, but frame 1 takes 2 s, frame 2 4 s ... (several run at once)
sed -i 's/^_SAVEIMAGE/_DELAY 2 * VAL(ENVIRON$("DRAW_FRAME"))\n_SAVEIMAGE/' "$CK_DIR/doc/keys.draw.bas"
ck_open "$CK_DIR/doc/pic.draw"
key Return; wait_for 0.5 "RUN"
key ctrl+0; wait_for 0.6 "fit"
# (the compiler first; then frame 1, frame 2 ...)
t=0; while (( t < 180 )); do ck_read; [[ "$J_STATE" == 2 ]] && break; sleep 0.5; t=$(( t + 1 )); done
[[ "$J_STATE" == 2 ]] && pass "the changed program runs" || fail "job $J_STATE after $(( t / 2 )) s"
wait_real 3.5 "frame 1 is drawn, frame 2 is on its way"; ck_read
read -r _ CW CH _ <<< "$(ck_line CANVAS)"; read -r _ CX CY VW VH _ <<< "$(ck_line CANVR)"
RX=$(( CX + VW * 210 / 320 )); RY=$(( CY + VH / 3 )); RW=$(( VW * 100 / 320 )); RH=$(( VH / 3 ))
screenshot "during"; snap_region $RX $RY $RW $RH "during"; DURING="$SNAP_RESULT"; ck_read; ST="$J_STATE"
ck_wait_idle 90 || fail "not idle"
screenshot "after"; snap_region $RX $RY $RW $RH "after"
[[ "$ST" == 2 && "$J_STATE" == 0 ]] && pass "looked while it was drawing, then it was done" || fail "job during: $ST, after: $J_STATE"
assert_regions_same "$DURING" "$SNAP_RESULT" "frames 6 to 8 showed their saved pictures all along"
assert_no_crash

draw_quit; draw_settle
if [[ "$CK_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CK_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CK_DIR"
DRAW_EXTRA_ARGS=""
