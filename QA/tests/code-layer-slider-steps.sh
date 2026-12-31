#!/bin/bash
# =============================================================================
# code-layer-slider-steps.sh - QA test: a slider with a fine step (min -60, step 0.05) and keys
#
#   RmlUi's slider counts its steps in single precision: -2.9 came back from it as -2.899998, which DRAW took for a value
#   the user had changed. Walking through the frames put a key on each of them (and drew the layer again), a preset with
#   CLOCK=-4.9 was no longer the chosen one. UX (Listener::ProcessEvent) hands on the step's own number since 2026-12-30.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers: a slider with a fine step (0.05) and keys ==="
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
ck_key() { park_mouse; key "$1"; wait_for 0.6 "$1"; }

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

ck_open "$CK_DIR/doc/pic.draw"
ck_wait_idle 90 || fail "not idle after opening"
[[ "$KC_ST" == 0 && "$CLOCK" == -3 ]] && pass "opened: CLOCK -3, one value for every frame" || fail "opened: CLOCK [$CLOCK] diamond [$KC_ST]"

# -- a key on frame 1, one on frame 8: six steps of the wheel for each frame between
click "$KC_X" "$KC_Y"; wait_for 0.6 "CLOCK diamond"; ck_wait_idle 60
ck_key KP_9; ck_read
read -r _ _ SX SY SW SH <<< "$(ck_line 'LPPB CLOCK')"
hover $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.3 "over the slider"
for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14; do scroll_up $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.1 "wheel"; done
wait_for 0.6 "wheeled"; ck_wait_idle 60
[[ "$A_CUR" == 8 && "$CLOCK" == -2.3 && "$KC_ST" == 2 ]] && pass "frame 8: 14 steps up, CLOCK -2.3, a key" || fail "frame 8: frame $A_CUR CLOCK [$CLOCK] diamond [$KC_ST]"
H0=$H_N; R0=$J_RENDERS

# -- walk through the frames: each shows its own clean number, none gets a key, nothing is drawn again
SEEN=""; DIAMONDS=""
for f in 7 6 5 4 3 2; do ck_key KP_4; ck_read; SEEN="$SEEN $CLOCK"; DIAMONDS="$DIAMONDS$KC_ST"; done
[[ "$SEEN" == " -2.4 -2.5 -2.6 -2.7 -2.8 -2.9" ]] && pass "frames 7 to 2 show CLOCK$SEEN" || fail "frames 7 to 2 show [$SEEN]"
[[ "$DIAMONDS" == 111111 ]] && pass "no key was made by walking through the frames" || fail "diamonds of frames 7 to 2: $DIAMONDS (2 = a key)"
ck_wait_idle 30; [[ "$H_N" == "$H0" && "$J_RENDERS" == "$R0" ]] && pass "no undo step, no new drawing" || fail "HIST $H0 -> $H_N, renders $R0 -> $J_RENDERS"
screenshot "code-layer-slider-steps"
assert_no_crash

draw_quit; draw_settle
if [[ "$CK_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CK_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CK_DIR"
DRAW_EXTRA_ARGS=""
