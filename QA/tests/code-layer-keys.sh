#!/bin/bash
# =============================================================================
# code-layer-keys.sh — QA test: keyframes on a code layer's inputs (UX-35,
# PLANS/CODE-LAYER-KEYS.md; GUI/LAYER-PROPS + TOOLS/CODE-LAYER-RUN).
#
#   - a document with frames: LAYER PROPERTIES has a diamond left of each value
#     that can have keys (LPPK NAME state x y: 0 one value, 1 animated, 2 a key
#     on this frame) - the slider LEVEL and the checkbox RED
#   - click LEVEL's diamond on frame 1: a key there (one undo step); the layer
#     renders once per frame - the program gets DRAW_FRAME 1..4 and the frame's
#     size as DO_CW x DO_CH (the fixture appends what it got to seen.txt)
#   - frame 4: the diamond is an outline (animated, no key here); drag LEVEL to
#     255 = a key on frame 4 (auto-key); frames 2 and 3 get the values between
#     (60 -> 255 linear: 125, 190)
#   - Ctrl+Z / Ctrl+Y: the frame-4 key goes / comes back, the frames render again
#   - Ctrl+S, open again: the keys are kept (drCd version 3)
#   - frame 4's diamond again: its key goes, frame 4 is 60 again
#   - a dropdown (HUE GREEN | BLUE) keys as a held choice: its diamond on frame 1,
#     BLUE picked on frame 4 = a key there, frames 1-3 stay GREEN
#   - the X-sheet (Num 8): the code layer's lanes LEVEL and HUE with their keys; + LANE
#     lists only RED (no keys yet) and keys it; the HUE row's menu lists GREEN / BLUE,
#     BLUE on frame 2 = frames 2-4 BLUE
#
# Fixture: a 160x30 code layer saved by a batch export, then a drAn chunk (4
# frames of 40x30) put into the .draw (QA/fixtures/png-chunk.py).
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 XSHEET_NAME_WIDTH=0 XSHEET_SIZE=50 XSHEET_ROWS=TEXT
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers: keyframes (LAYER PROPERTIES diamonds) ==="
CK_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CK_DIR="$(mktemp -d /tmp/draw-qa-keys-XXXXXX)"
mkdir -p "$CK_DIR/data/DRAW" "$CK_DIR/doc"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CK_DIR"; return 0 2>/dev/null || exit 0
fi

cat > "$CK_DIR/doc/keys.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 160 30
'$DRAW:REFRESH MANUAL
'$UX:INPUT HUE SELECT GREEN|BLUE GREEN "HUE"
'$UX:INPUT LEVEL RANGE 0 255 60 "LEVEL"
'$UX:INPUT RED CHECK FALSE "RED"
$CONSOLE:ONLY
DIM OUTPUT$, W&, H&, IMG&, LV&, RD&, FF&, HU$
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
W& = VAL(COMMAND$(2)): IF W& < 1 THEN W& = 160
H& = VAL(COMMAND$(3)): IF H& < 1 THEN H& = 30
LV& = 60: IF LEN(ENVIRON$("DRAW_LEVEL")) THEN LV& = VAL(ENVIRON$("DRAW_LEVEL"))
RD& = VAL(ENVIRON$("DRAW_RED"))
HU$ = ENVIRON$("DRAW_HUE"): IF HU$ = "" THEN HU$ = "GREEN"
IMG& = _NEWIMAGE(W&, H&, 32)
_DEST IMG&
IF RD& THEN
    LINE (0, 0)-(W& - 1, H& - 1), _RGB32(LV&, 0, 0), BF
ELSEIF HU$ = "BLUE" THEN
    LINE (0, 0)-(W& - 1, H& - 1), _RGB32(0, 0, LV&), BF
ELSE
    LINE (0, 0)-(W& - 1, H& - 1), _RGB32(0, LV&, 0), BF
END IF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
FF& = FREEFILE
OPEN _STARTDIR$ + "/seen.txt" FOR APPEND AS #FF&
PRINT #FF&, "F="; _TRIM$(ENVIRON$("DRAW_FRAME")); " N="; _TRIM$(ENVIRON$("DRAW_FRAMES")); " LEVEL="; _TRIM$(STR$(LV&)); " RED="; _TRIM$(STR$(RD&)); " W="; _TRIM$(STR$(W&)); " H="; _TRIM$(STR$(H&)); " HUE="; HU$
CLOSE #FF&
SYSTEM 0
EOF
SEEN="$CK_DIR/doc/seen.txt"

ck_line() { grep -m1 "^$1 " "$CK_DUMPF" 2>/dev/null; }
ck_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ck_read() { # CLAYJ / CLAY / HIST / ANIM / LPPV / LPPK -> J_* K_* H_N A_CUR LEVEL KL_* KR_*
    ck_settle
    read -r _ J_STATE J_RENDERS _ <<< "$(ck_line CLAYJ)"
    read -r _ K_SLOT K_STATE K_BUSY _ <<< "$(ck_line CLAY)"
    read -r _ _ _ _ C_DIRTY _ <<< "$(ck_line CANVAS)"
    read -r _ H_N _ <<< "$(ck_line HIST)"
    read -r _ _ _ A_CUR _ <<< "$(ck_line ANIM)"
    LEVEL=$(sed -n 's/^LPPV LEVEL=//p' "$CK_DUMPF" | head -1)
    read -r _ _ KL_ST KL_X KL_Y <<< "$(ck_line 'LPPK LEVEL')"
    read -r _ _ KR_ST KR_X KR_Y <<< "$(ck_line 'LPPK RED')"
    read -r _ _ KH_ST KH_X KH_Y <<< "$(ck_line 'LPPK HUE')"
    HUE=$(sed -n 's/^LPPV HUE=//p' "$CK_DUMPF" | head -1)
}
ck_s() { echo "job ${J_STATE:-?} renders ${J_RENDERS:-?} | layer ${K_SLOT:-none} state ${K_STATE:-?} busy ${K_BUSY:-?} | frame ${A_CUR:-?} LEVEL ${LEVEL:-?} diamonds LEVEL ${KL_ST:-none} RED ${KR_ST:-none} | hist ${H_N:-?} | seen [$(tail -4 "$SEEN" 2>/dev/null | tr '\n' ' ')]"; }
ck_wait_idle() { # SECS
    local t=0
    while (( t < $1 * 2 )); do
        ck_read
        [[ "$J_STATE" == 0 && "${K_BUSY:-0}" == 0 ]] && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
# ck_frames "L1 L2 L3 L4" ["H1 H2 H3 H4"]: after the runs settle, the last run of frame f got
# LEVEL Lf and HUE Hf (else GREEN) at 40x30
ck_frames() {
    local want hues f got ok=0 t=0
    IFS=' ' read -r -a want <<< "$1" # (the harness' IFS has no space)
    IFS=' ' read -r -a hues <<< "${2:-GREEN GREEN GREEN GREEN}"
    while (( t < 40 )); do
        ck_wait_idle 60
        ok=1
        for f in 1 2 3 4; do
            got=$(grep "^F=$f " "$SEEN" 2>/dev/null | tail -1 | tr -d '\r')
            [[ "$got" == "F=$f N=4 LEVEL=${want[$((f-1))]} RED=0 W=40 H=30 HUE=${hues[$((f-1))]}" ]] || { ok=0; break; }
        done
        (( ok )) && return 0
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
CK_BLOB=$(python3 -c "import struct;print(struct.pack('<10h',1,40,30,0,0,4,1,12,0,0).hex())")
if [[ -s "$CK_DIR/doc/flat.draw" ]] && python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$CK_DIR/doc/flat.draw" "$CK_DIR/doc/pic.draw" drAn "$CK_BLOB" \
    && grep -qa drCd "$CK_DIR/doc/pic.draw"; then
    pass "pic.draw: a 160x30 code layer, 4 frames of 40x30"
else
    fail "no pic.draw: $(tail -3 "$CK_DIR/cli.txt" | tr '\n' ' ')"
    rm -rf "$CK_DIR"; return 0 2>/dev/null || exit 0
fi

ck_open "$CK_DIR/doc/pic.draw"
ck_wait_idle 90 || fail "not idle after opening: $(ck_s)"
[[ "$KL_ST" == 0 && "$KR_ST" == 0 && -n "$KL_X" ]] && pass "frames: a diamond beside LEVEL and RED, both one value (LPPK ... 0)" || fail "diamonds: $(ck_s) [$(grep '^LPPK' "$CK_DUMPF" | tr '\n' ' ')]"
screenshot "code-layer-keys-opened"
H0=$H_N

if [[ -n "$KL_X" ]]; then
    # -- a key on frame 1: the layer renders frame by frame --
    rm -f "$SEEN"
    click "$KL_X" "$KL_Y"; wait_for 0.6 "LEVEL diamond"
    ck_frames "60 60 60 60" && pass "the key on frame 1: one run per frame (DRAW_FRAME 1-4, 40x30 each), LEVEL 60" || fail "after the key: $(ck_s)"
    [[ "$KL_ST" == 2 ]] && pass "LEVEL's diamond: filled (a key on this frame)" || fail "LEVEL diamond state $KL_ST"
    [[ "$H_N" == $(( H0 + 1 )) ]] && pass "the key is one undo step" || fail "undo steps: HIST $H0 -> $H_N"

    # -- frame 4: animated, no key here; the slider keys it --
    ck_key KP_9; ck_read
    [[ "$A_CUR" == 4 && "$KL_ST" == 1 && "$LEVEL" == 60 ]] && pass "frame 4: LEVEL's diamond an outline (animated, no key), LEVEL 60" || fail "frame 4: $(ck_s)"
    read -r _ _ SX SY SW SH <<< "$(ck_line 'LPPB LEVEL')"
    H1=$H_N
    rm -f "$SEEN"
    drag $(( SX + SW * 60 / 255 + 1 )) $(( SY + SH / 2 )) $(( SX + SW + 30 )) $(( SY + SH / 2 ))
    wait_for 0.5 "slider dragged"
    ck_frames "60 125 190 255" && pass "LEVEL dragged to 255 on frame 4: a key there, frames 2-3 between (60 125 190 255)" || fail "after the drag: $(ck_s)"
    [[ "$KL_ST" == 2 && "$LEVEL" == 255 ]] && pass "frame 4: LEVEL 255, its diamond filled" || fail "frame 4 after the drag: $(ck_s)"
    [[ "$H_N" == $(( H1 + 1 )) ]] && pass "the drag is one undo step" || fail "undo steps: HIST $H1 -> $H_N"
    ck_key KP_1; ck_read
    [[ "$A_CUR" == 1 && "$LEVEL" == 60 && "$KL_ST" == 2 ]] && pass "frame 1: the form shows its LEVEL 60 again" || fail "frame 1: $(ck_s)"
    screenshot "code-layer-keys-animated"

    # -- undo / redo --
    rm -f "$SEEN"
    ck_key ctrl+z
    ck_frames "60 60 60 60" && pass "Ctrl+Z: the frame-4 key gone, every frame 60 again" || fail "after Ctrl+Z: $(ck_s)"
    rm -f "$SEEN"
    ck_key ctrl+y
    ck_frames "60 125 190 255" && pass "Ctrl+Y: the frame-4 key back" || fail "after Ctrl+Y: $(ck_s)"

    # -- saved, opened again: kept --
    ck_key ctrl+s; wait_for 1.0 "save"
    ck_open "$CK_DIR/doc/pic.draw"
    ck_wait_idle 60
    ck_key KP_9; ck_read
    [[ "$A_CUR" == 4 && "$LEVEL" == 255 && "$KL_ST" == 2 ]] && pass "opened again: the keys kept (frame 4: LEVEL 255, a key)" || fail "reopened: $(ck_s)"

    # -- the key on frame 4 taken away --
    read -r _ _ KL_ST KL_X KL_Y <<< "$(ck_line 'LPPK LEVEL')"
    rm -f "$SEEN"
    click "$KL_X" "$KL_Y"; wait_for 0.6 "LEVEL diamond"
    ck_frames "60 60 60 60" && pass "frame 4's diamond again: its key gone, every frame 60" || fail "after removing the key: $(ck_s)"
    [[ "$KL_ST" == 1 && "$LEVEL" == 60 ]] && pass "frame 4: an outline again (frame 1's key left), LEVEL 60" || fail "frame 4 after removing: $(ck_s)"
    # -- a dropdown: a held choice --
    ck_key KP_1; ck_read
    if [[ -n "$KH_X" && "$KH_ST" == 0 ]]; then
        pass "the dropdown HUE has a diamond (one value)"
        H2=$H_N
        click "$KH_X" "$KH_Y"; wait_for 0.6 "HUE diamond"
        ck_frames "60 60 60 60"
        [[ "$KH_ST" == 2 && "$H_N" == $(( H2 + 1 )) ]] && pass "HUE keyed on frame 1 (one undo step)" || fail "HUE key: state $KH_ST hist $H2 -> $H_N"
        ck_key KP_9; ck_read
        read -r _ _ SX SY SW SH <<< "$(ck_line 'LPPB HUE')"
        rm -f "$SEEN"
        click $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.6 "the dropdown opens"
        screenshot "code-layer-keys-dropdown"
        click $(( SX + SW / 2 )) $(( SY + SH + SH * 3 / 2 )); wait_for 0.6 "BLUE"
        ck_frames "60 60 60 60" "GREEN GREEN GREEN BLUE" && pass "BLUE picked on frame 4: a key there, frames 1-3 held GREEN" || fail "after BLUE: $(ck_s) HUE $HUE [$(grep '^LPPV\|^LPPK' "$CK_DUMPF" | tr '\n' ' ')]"
        [[ "$HUE" == BLUE && "$KH_ST" == 2 ]] && pass "frame 4: HUE BLUE, its diamond filled" || fail "frame 4 HUE: $HUE diamond $KH_ST"
        ck_key KP_4; ck_read
        [[ "$HUE" == GREEN && "$KH_ST" == 1 ]] && pass "frame 3: HUE GREEN (held), an outline" || fail "frame 3 HUE: $HUE diamond $KH_ST"
    else
        fail "no diamond for the dropdown HUE: $(ck_s) [$(grep '^LPPK' "$CK_DUMPF" | tr '\n' ' ')]"
    fi
fi
# -- the X-sheet: the code layer's lanes (UX-35 phase 2) --
if [[ -n "$KH_X" ]]; then
    ck_xs() { # ANIM / LPANEL / ANIMXS / ANIMXSF / ANIMXLM / ANIMXSLO / ANIMXSLA -> CUR XLH XF XM XO_* XA_Y
        ck_read
        read -r _ _ CUR _ <<< "$(ck_line LPANEL)"
        IFS=' ' read -r -a XF <<< "$(ck_line ANIMXSF)"
        read -r _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ XLH _ <<< "$(ck_line ANIMXS)"
        IFS=' ' read -r -a XM <<< "$(ck_line ANIMXLM)"
        XO_X=""; XO_Y=""; XA_Y=""
        read -r _ _ _ XO_X XO_Y _ <<< "$(grep -m1 "^ANIMXSLO ${CUR:-x} " "$CK_DUMPF" 2>/dev/null)"
        read -r _ _ XA_Y _ <<< "$(grep -m1 "^ANIMXSLA ${CUR:-x} " "$CK_DUMPF" 2>/dev/null)"
    }
    ck_lanes() { grep "^ANIMXSLN ${CUR:-x} " "$CK_DUMPF" 2>/dev/null | cut -d' ' -f3,8- | tr '\n' '|'; } # lane keys...|
    ck_fmid() { local i; for (( i = 1; i + 2 < ${#XF[@]}; i += 3 )); do [[ "${XF[$i]}" == "$1" ]] && { echo $(( XF[i + 1] + XF[i + 2] / 2 )); return; }; done; echo 0; }
    ck_item() { local i; for (( i = 4; i + 1 < ${#XM[@]}; i += 2 )); do [[ "${XM[$i]}" == "$1" ]] && { echo "${XM[$((i + 1))]}"; return; }; done; echo ""; }
    ck_hclick() { mouse_down "$1" "$2"; sleep 0.15; mouse_up; wait_for 0.5 "click"; }
    ck_pick() {
        local iy; iy=$(ck_item "$1")
        [[ -z "$iy" ]] && { echo "no item $1 in [${XM[*]}]" >&2; return 1; }
        ck_hclick $(( XM[1] + XM[3] / 2 )) $(( iy + 4 )); ck_xs
    }
    ck_key KP_8; ck_xs
    if [[ -z "$XO_X" ]]; then
        fail "the X-sheet: no lane arrow for the code layer (slot ${CUR:-?}) [$(grep '^ANIMXS' "$CK_DUMPF" | head -5 | tr '\n' ' ')]"
    else
        ck_hclick $(( XO_X + 4 )) $(( XO_Y + XLH / 2 )); ck_xs
        L1=$(ck_lanes)
        # LEVEL: one key (frame 1, 60); HUE: GREEN (0) on frame 1, BLUE (1) on frame 4, held
        [[ "$L1" =~ ^[0-9]+\ 0:60:[0-9]\|[0-9]+\ 0:0:4\ 3:1:4\|$ ]] && pass "the X-sheet: the code layer's lanes LEVEL and HUE with their keys" || fail "X-sheet lanes: [$L1]"
        HUE_L=$(grep "^ANIMXSLN ${CUR:-x} " "$CK_DUMPF" | sed -n 2p | cut -d' ' -f3)
        HUE_Y=$(grep "^ANIMXSLN ${CUR:-x} " "$CK_DUMPF" | sed -n 2p | cut -d' ' -f4)
        # + LANE lists the value with no keys (RED) only
        [[ -z "$XA_Y" ]] && info "no + LANE row in view: [$(grep '^ANIMXS ' "$CK_DUMPF") | $(grep '^ANIMXSL' "$CK_DUMPF" | tr '\n' ' ')]"
        ck_hclick "$(ck_fmid 1)" $(( ${XA_Y:-0} + XLH / 2 )); ck_xs
        RED_V=""; for (( i = 4; i + 1 < ${#XM[@]}; i += 2 )); do (( XM[i] > 31300 && XM[i] <= 31364 )) && RED_V="$RED_V ${XM[$i]}"; done
        if [[ "$RED_V" =~ ^\ [0-9]+$ ]]; then
            pass "+ LANE on the code layer: one value without keys (RED)"
            ck_pick "${RED_V# }"
            [[ "$(ck_lanes | tr '|' '\n' | grep -c .)" == 3 && "$KR_ST" == 2 ]] && pass "+ LANE > RED: a third lane, a key on this frame (RED's diamond filled)" || fail "+ lane RED: [$(ck_lanes)] diamond $KR_ST"
        else
            fail "+ LANE: wanted one code value, got [$RED_V] in [${XM[*]}]"; key Escape
        fi
        # the HUE row on frame 2: its choices; BLUE keyed there
        rm -f "$SEEN"
        right_click "$(ck_fmid 2)" $(( HUE_Y + XLH / 2 )); wait_for 0.6 "lane menu"; ck_xs
        if [[ -n "$(ck_item 31400)" && -n "$(ck_item 31401)" && -z "$(ck_item 31402)" ]]; then
            pass "the HUE row's menu lists its choices (GREEN, BLUE)"
            ck_pick 31401
            ck_frames "60 60 60 60" "GREEN BLUE BLUE BLUE" && pass "BLUE keyed on frame 2 from the X-sheet: frames 2-4 BLUE" || fail "after the X-sheet key: $(ck_s) [$(ck_lanes)]"
        else
            fail "HUE menu (lane $HUE_L): [${XM[*]}]"; key Escape
        fi
        screenshot "code-layer-keys-xsheet"
    fi
fi
assert_no_crash

draw_quit; draw_settle
if [[ "$CK_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CK_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CK_DIR"
DRAW_EXTRA_ARGS=""
