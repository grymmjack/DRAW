#!/bin/bash
# =============================================================================
# lane-menu-scroll.sh - QA test: a right-click menu taller than the screen scrolls
#   (GUI/POPUP-MENU, POPUP_slide_frame), seen in the X-sheet's + LANE menu of a code layer
#   with 100 values (Rick, 2026-12-29: "it wouldn't scroll with wheel, arrows, or clicking
#   the down arrow - clicking that down arrow dismissed the menu entirely").
#   - it lists all 100 (LPP_KMAX was 64: the rest could have no keys)
#   - the wheel, the arrow strip (resting on it, pressing it: the menu stays) and the keys
#     bring the last row in; the last row picked = that value has a key
#
# Fixture: as code-layer-keys.sh (a batch export, then a drAn chunk: 4 frames).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE ONION_SKIN=0 LIGHTBOX=0 XSHEET=0 XSHEET_NAME_WIDTH=0 XSHEET_SIZE=50 XSHEET_ROWS=TEXT TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== + LANE: a menu taller than the screen ==="
LM_DUMP="$DRAW_ROOT/QA/.dock-dump.txt"
LM_DIR="$(mktemp -d /tmp/draw-qa-lanemenu-XXXXXX)"; mkdir -p "$LM_DIR/data/DRAW" "$LM_DIR/doc"
QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$LM_DIR"; return 0 2>/dev/null || exit 0
fi
{
    printf '%s\n' "'\$DRAW:LAYER" "'\$DRAW:SIZE 160 30" "'\$DRAW:REFRESH MANUAL"
    for i in $(seq 101 200); do echo "'\$UX:INPUT V$i RANGE 0 9 1 \"V$i\""; done
    cat <<'EOF'
$CONSOLE:ONLY
DIM OUTPUT$, W&, H&, IMG&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
W& = VAL(COMMAND$(2)): IF W& < 1 THEN W& = 160
H& = VAL(COMMAND$(3)): IF H& < 1 THEN H& = 30
IMG& = _NEWIMAGE(W&, H&, 32)
_DEST IMG&
LINE (0, 0)-(W& - 1, H& - 1), _RGB32(0, 90, 160), BF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
SYSTEM 0
EOF
} > "$LM_DIR/doc/many.draw.bas"

lm_line() { grep -m1 "^$1 " "$LM_DUMP" 2>/dev/null; }
lm_menu() { # the open menu -> MX MY MW, V() Y() its rows
    local a i; dk_settle; MX=""; V=(); Y=()
    IFS=' ' read -r -a a <<< "$(lm_line ANIMXLM)"
    [[ -z "${a[1]:-}" ]] && return 1
    MX=${a[1]}; MY=${a[2]}; MW=${a[3]}
    for (( i = 4; i + 1 < ${#a[@]}; i += 2 )); do V+=("${a[$i]}"); Y+=("${a[$((i + 1))]}"); done
}
lm_last() { echo "${Y[$(( ${#Y[@]} - 1 ))]}"; }
lm_open() {
    dk_settle
    read -r _ _ CUR _ <<< "$(lm_line LPANEL)"
    read -r _ _ AY _ <<< "$(grep -m1 "^ANIMXSLA $CUR " "$LM_DUMP")"
    read -r _ _ FX FW _ <<< "$(lm_line ANIMXSF)"
    [[ -n "$AY" ]] || { fail "no + LANE row: $(grep '^ANIMXS' "$LM_DUMP" | cut -c1-90 | tr '\n' '|')"; return 1; }
    click $(( FX + FW / 2 )) $(( AY + 5 )); wait_for 0.6 "+ LANE"; lm_menu
}

LM_OLD="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$LM_DIR/data" DRAW_DATA_DIR="$LM_DIR/data/DRAW"
( cd "$DRAW_ROOT" && timeout --foreground -k 5 180 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$LM_DIR/doc/many.draw.bas" --export "$LM_DIR/doc/flat.draw" </dev/null >"$LM_DIR/cli.txt" 2>&1 )
BLOB=$(python3 -c "import struct;print(struct.pack('<10h',1,40,30,0,0,4,1,12,0,0).hex())")
python3 "$DRAW_ROOT/QA/fixtures/png-chunk.py" put "$LM_DIR/doc/flat.draw" "$LM_DIR/doc/pic.draw" drAn "$BLOB" || fail "no pic.draw: $(tail -3 "$LM_DIR/cli.txt" | tr '\n' ' ')"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $LM_DIR/doc/pic.draw"
draw_launch 15; wait_for 1.0 "launched"; assert_no_crash; dk_begin; dk_settle

park_mouse; key KP_8; wait_for 0.8 "the X-sheet"; dk_settle
read -r _ _ CUR _ <<< "$(lm_line LPANEL)"
if ! grep -q "^ANIMXSLA $CUR " "$LM_DUMP"; then
    read -r _ _ _ OX OY _ <<< "$(grep -m1 "^ANIMXSLO $CUR " "$LM_DUMP")"
    click $(( OX + 4 )) $(( OY + 6 )); wait_for 0.5 "its lanes"
fi
if lm_open; then
    pass "the + LANE menu opens"
    [[ ${#V[@]} == 100 ]] && pass "it lists all 100 values" || fail "it lists ${#V[@]} of 100 values"
    H=$(awk '$1=="SCR" {print $3; exit}' "$LM_DUMP"); [[ -n "$H" ]] || H=${VP_H:-$(( STATUS_Y + 11 ))}
    Y0=$(lm_last); (( Y0 > H )) && pass "its last row is below the screen (y $Y0 of $H)" || fail "not taller than the screen: $Y0 of $H"
    XM=$(( MX + MW / 2 )); LAST=${V[99]}
    screenshot lane-menu-top

    for i in 1 2 3; do scroll_down $XM $(( H / 2 )); done; wait_for 0.3 "the wheel"; lm_menu; Y1=$(lm_last)
    (( Y1 < Y0 )) && pass "the wheel scrolls it (last row y $Y0 -> $Y1)" || fail "the wheel did nothing: y $Y1"
    scroll_up $XM $(( H / 2 )); wait_for 0.3 "the wheel up"; lm_menu; Y2=$(lm_last)
    (( Y2 > Y1 )) && pass "the wheel up scrolls it back (y $Y2)" || fail "the wheel up did nothing: y $Y2"

    click $XM $(( H - 5 )); wait_for 0.4 "the down arrow"; lm_menu; Y3=$(lm_last)
    [[ -n "$MX" ]] && pass "a click on the down arrow leaves the menu open" || fail "a click on the down arrow closed the menu"
    [[ -n "$MX" ]] && (( Y3 < Y2 )) && pass "... and scrolls it (y $Y2 -> $Y3)" || fail "the down arrow did not scroll: y $Y2 -> $Y3"
    grep -q "^ANIMXSLN $CUR " "$LM_DUMP" && fail "the arrow picked a value" || pass "... and picks nothing"
    hover $XM $(( H - 5 ))
    for i in 1 2 3 4 5 6; do wait_real 2 "resting on the arrow"; lm_menu; Y4=$(lm_last); (( Y4 < H )) && break; done
    (( Y4 > 0 && Y4 < H )) && pass "resting on it brings the last row in (y $Y4)" || fail "after resting on the arrow the last row is at $Y4 of $H"
    screenshot lane-menu-end
    key Escape; wait_for 0.4 "closed"; lm_menu && fail "Esc left it open" || pass "Esc closes it"

    lm_open; park_mouse; wait_for 0.3 "the pointer away"
    key Up; wait_for 0.4 "Up from the top"; lm_menu; Y5=$(lm_last)
    (( Y5 > 0 && Y5 < H )) && pass "Up goes round to the last row, in view (y $Y5)" || fail "Up: the last row is at $Y5 of $H"
    key Down; wait_for 0.4 "round to the top"; lm_menu
    (( Y[0] >= 0 && Y[0] < 40 )) && pass "Down goes round to the first, in view (y ${Y[0]})" || fail "Down: the first row is at ${Y[0]}"
    for i in $(seq 1 60); do key Down; done; wait_for 0.4 "60 rows down"; lm_menu
    (( Y[60] > 0 && Y[60] < H )) && pass "60 times Down: row 61 is in view (y ${Y[60]})" || fail "60 times Down: row 61 is at ${Y[60]} of $H"
    for i in $(seq 1 14); do scroll_down $XM $(( H / 2 )); done; wait_for 0.4 "the wheel to the end"; lm_menu; Y6=$(lm_last)
    click $XM $(( Y6 + 4 )); wait_for 0.8 "the last row"; dk_settle
    lm_menu && fail "a pick left the menu open" || pass "a pick closes the menu"
    [[ "$(grep -c "^ANIMXSLN $CUR " "$LM_DUMP")" == 1 ]] && pass "the last value ($LAST) has a lane" || fail "no lane after the last row"
    grep -q '^LPPK V200 2 ' "$LM_DUMP" || info "V200's diamond is out of view: $(grep '^LPPK' "$LM_DUMP" | tail -1)"
    snap_region 0 $(( H - 11 )) 68 10 "colors-before"; C0=$SNAP_RESULT # (no menu open: its row would be named there)
    if lm_open; then
        [[ ${#V[@]} == 99 && " ${V[*]} " != *" $LAST "* ]] && pass "... it is V200's: gone from the menu, 99 left" || fail "menu after it: ${#V[@]} rows"
        # a row that lies over the color strip: picked, and the color under it is not
        for i in $(seq 1 20); do scroll_down $XM $(( H / 2 )); done; wait_for 0.4 "the wheel to the end"; lm_menu; Y7=$(lm_last)
        click $XM $(( Y7 - 4 )); wait_for 0.8 "a row over the color strip"; dk_settle
        [[ "$(grep -c "^ANIMXSLN $CUR " "$LM_DUMP")" == 2 ]] && pass "a row over the color strip is picked" || fail "no second lane from y $(( Y7 - 4 ))"
        snap_region 0 $(( H - 11 )) 68 10 "colors-after"
        assert_regions_same "$C0" "$SNAP_RESULT" "... and the drawing color stays"
    fi
fi
assert_no_crash
draw_quit; draw_settle
if [[ "$LM_OLD" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$LM_OLD"; fi
unset DRAW_DATA_DIR; DRAW_EXTRA_ARGS=""
rm -rf "$LM_DIR"
