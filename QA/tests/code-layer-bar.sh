#!/bin/bash
# =============================================================================
# code-layer-bar.sh — QA test: the LAYER PROPERTIES bar on every form (UX-31,
# GUI/LAYER-PROPS LPP_bar_*): PRESET [v] SAVE REN DEL / RANDOM [AMOUNT] GO.
#
#   - the bar's controls are there (LPPX lines), the dropdown says no preset (LPPC)
#   - the wheel over AMOUNT: 50 -> 100 (step 5), kept in the cfg
#   - GO at 100 %: the numbers / choices move (LEVEL in 0..255, MODE one of A B C),
#     the text field stays (NAME=hi), one undo step; Ctrl+Z gives the old values back
#   - SAVE: a preset file, the dropdown names it; REN: renamed on disk and in the
#     dropdown; the wheel over the dropdown applies a preset; DEL: gone
#
# The compiler: QB64-PE at ~/git/qb64pe/qb64pe (else on PATH); skipped when there
# is none. Data goes to a scratch folder (DRAW_DATA_DIR).
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE LAYER_PROPS_RANDOM=50
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers: the LAYER PROPERTIES bar (presets + RANDOM) ==="
CB_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CB_DIR="$(mktemp -d /tmp/draw-qa-lppbar-XXXXXX)"
mkdir -p "$CB_DIR/data/DRAW" "$CB_DIR/doc"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CB_DIR"; return 0 2>/dev/null || exit 0
fi

cat > "$CB_DIR/doc/rnd.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 40 30
'$DRAW:REFRESH MANUAL
'$UX:INPUT LEVEL RANGE 0 255 60 "LEVEL"
'$UX:INPUT RED CHECK FALSE "RED"
'$UX:INPUT MODE SELECT A|B|C A "MODE"
'$UX:INPUT NAME TEXT "hi" "NAME"
$CONSOLE:ONLY
DIM OUTPUT$, W&, H&, IMG&, LV&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
W& = VAL(COMMAND$(2)): IF W& < 1 THEN W& = 40
H& = VAL(COMMAND$(3)): IF H& < 1 THEN H& = 30
LV& = 60: IF LEN(ENVIRON$("DRAW_LEVEL")) THEN LV& = VAL(ENVIRON$("DRAW_LEVEL"))
IMG& = _NEWIMAGE(W&, H&, 32)
_DEST IMG&
LINE (0, 0)-(W& - 1, H& - 1), _RGB32(0, LV&, 0), BF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
SYSTEM 0
EOF
PRESETS="$CB_DIR/data/DRAW/CODE-LAYERS/PRESETS/RND"

cb_line() { grep -m1 "^$1 " "$CB_DUMPF" 2>/dev/null; }
cb_read() { # -> LEVEL RED MODE NAME H_N CUR AMT NP DROP
    { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2
    LEVEL=$(sed -n 's/^LPPV LEVEL=//p' "$CB_DUMPF" | head -1)
    RED=$(sed -n 's/^LPPV RED=//p' "$CB_DUMPF" | head -1)
    MODE=$(sed -n 's/^LPPV MODE=//p' "$CB_DUMPF" | head -1)
    NAME=$(sed -n 's/^LPPV NAME=//p' "$CB_DUMPF" | head -1)
    read -r _ H_N _ <<< "$(cb_line HIST)"
    read -r _ CUR AMT NP DROP <<< "$(cb_line LPPC)"
}
cb_s() { echo "LEVEL=$LEVEL RED=$RED MODE=$MODE NAME=$NAME | hist $H_N | preset $CUR amount $AMT presets $NP dropdown $DROP"; }
cb_ctl() { # ID -> CX CY (the middle of a bar control)
    local x y w h
    read -r _ _ x y w h <<< "$(cb_line "LPPX $1")"
    CX=$(( x + w / 2 )); CY=$(( y + h / 2 ))
    [[ -n "$w" ]]
}

CB_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CB_DIR/data"
export DRAW_DATA_DIR="$CB_DIR/data/DRAW"

draw_quit; draw_settle
( cd "$DRAW_ROOT" && timeout --foreground -k 5 180 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$CB_DIR/doc/rnd.draw.bas" --export "$CB_DIR/doc/pic.draw" </dev/null >"$CB_DIR/cli.txt" 2>&1 )
if [[ ! -s "$CB_DIR/doc/pic.draw" ]]; then
    fail "no pic.draw: $(tail -3 "$CB_DIR/cli.txt" | tr '\n' ' ')"
    rm -rf "$CB_DIR"; return 0 2>/dev/null || exit 0
fi
rm -f "$CB_DUMPF"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $CB_DIR/doc/pic.draw"
draw_launch 15; wait_for 2.0 "DRAW up"
assert_no_crash
cb_read

# -- the bar --
N=0; for id in PRESET SAVE REN DEL AMOUNT GO; do [[ -n "$(cb_line "LPPX $id")" ]] && N=$(( N + 1 )); done
[[ $N == 6 ]] && pass "the bar: PRESET SAVE REN DEL AMOUNT GO" || fail "bar controls $N/6: $(grep '^LPPX' "$CB_DUMPF" | tr '\n' ' ')"
[[ "$CUR" == - && "$AMT" == 50 && "$NP" == 0 && "$DROP" == - ]] && pass "no preset yet, AMOUNT 50" || fail "LPPC: $(cb_s)"
screenshot "code-layer-bar-opened"

# -- the AMOUNT: the wheel, 5 a notch --
if cb_ctl AMOUNT; then
    hover $CX $CY; wait_for 0.3 "over AMOUNT"
    for i in 1 2 3 4 5 6 7 8 9 10 11; do scroll_up $CX $CY; wait_for 0.15 "wheel"; done
    cb_read
    [[ "$AMT" == 100 ]] && pass "the wheel over AMOUNT: 100" || fail "AMOUNT after the wheel: $(cb_s)"
fi

# -- GO: random values, one undo step --
H0=$H_N
L0=$LEVEL; M0=$MODE; R0=$RED
for t in 1 2 3; do
    cb_ctl GO && click $CX $CY; wait_for 0.8 "GO"
    cb_read
    [[ "$LEVEL" != "$L0" || "$MODE" != "$M0" || "$RED" != "$R0" ]] && break
done
[[ "$LEVEL" != "$L0" || "$MODE" != "$M0" || "$RED" != "$R0" ]] && pass "GO moved the values: $(cb_s)" || fail "GO changed nothing: $(cb_s)"
(( LEVEL >= 0 && LEVEL <= 255 )) && [[ "$MODE" =~ ^[ABC]$ && ( "$RED" == 0 || "$RED" == -1 ) ]] && pass "in range: LEVEL 0..255, MODE A/B/C, RED a checkbox" || fail "out of range: $(cb_s)"
[[ "$NAME" == hi ]] && pass "the text field is left alone (NAME=hi)" || fail "NAME=$NAME"
(( H_N > H0 )) && pass "GO is an undo step (HIST $H0 -> $H_N)" || fail "no undo step: HIST $H0 -> $H_N"
screenshot "code-layer-bar-random"
park_mouse; for (( i = H0; i < H_N; i++ )); do key ctrl+z; wait_for 0.5 "undo"; done
cb_read
[[ "$LEVEL" == "$L0" && "$MODE" == "$M0" && "$RED" == "$R0" ]] && pass "Ctrl+Z: the values before GO" || fail "after Ctrl+Z: $(cb_s)"

# -- SAVE, REN, the dropdown, DEL --
cb_ctl SAVE && click $CX $CY; wait_for 1.0 "name box"
type_text "ONE"; wait_for 0.3 "typed"; key Return Return; wait_for 1.0 "saved"
cb_read
[[ -f "$PRESETS/ONE.uxp" && "$CUR" == ONE && "$DROP" == ONE ]] && pass "SAVE: ONE.uxp, the dropdown names it" || fail "after SAVE: $(cb_s) | $(ls "$PRESETS" 2>&1 | tr '\n' ' ')"
cb_ctl REN && click $CX $CY; wait_for 1.0 "rename box"
type_text "TWO"; wait_for 0.3 "typed"; key Return Return; wait_for 1.0 "renamed"
cb_read
[[ -f "$PRESETS/TWO.uxp" && ! -f "$PRESETS/ONE.uxp" && "$CUR" == TWO && "$DROP" == TWO ]] && pass "REN: TWO.uxp (ONE gone), the dropdown names it" || fail "after REN: $(cb_s) | $(ls "$PRESETS" 2>&1 | tr '\n' ' ')"
# -- the dropdown's list opens over the controls below (Rick 2026-12-17: "rigidly stuck
#    inside it's little area" - it was cut to the bar's own two rows) --
for n in A B C D E F; do cp "$PRESETS/TWO.uxp" "$PRESETS/Z$n.uxp"; done
cb_ctl SAVE && click $CX $CY; wait_for 1.0 "name box"   # (a save lists the folder again)
type_text "ZG"; wait_for 0.3 "typed"; key Return Return; wait_for 1.0 "saved"
sed -i.bak 's/^LEVEL=.*/LEVEL=99/' "$PRESETS/ZG.uxp"; rm -f "$PRESETS/ZG.uxp.bak"   # (its own value: the bar names the preset the values are)
cb_read
read -r _ _ _ PY _ PH <<< "$(cb_line 'LPPX PRESET')"; read -r _ _ _ GY _ GH <<< "$(cb_line 'LPPX GO')"
cb_ctl PRESET && click $CX $CY; wait_for 0.5 "the list"; cb_read
read -r _ _ LX LY LW LH <<< "$(cb_line 'LPPX LIST')"
(( NP == 8 && ${LH:-0} >= 9 * 8 && ${LY:-0} + ${LH:-0} > GY + GH + 20 )) \
    && pass "the PRESET list is open over the form: $LH px tall for 9 rows, past the bar's end at $(( GY + GH ))" \
    || fail "the list: '$(cb_line 'LPPX LIST')' ($NP presets; the bar ends at $(( GY + GH )))"
screenshot "code-layer-bar-list"
if [[ -n "${LH:-}" ]]; then
    M1=$MODE; R1=$RED
    click $(( LX + 20 )) $(( LY + LH - LH / 18 )); wait_for 0.8 "the last row"; cb_read
    [[ "$DROP" == ZG && -z "$(cb_line 'LPPX LIST')" && "$LEVEL" == 99 && "$MODE$RED" == "$M1$R1" ]] && pass "a click on the last row, over the form: ZG picked, the list closed, no control under it moved" || fail "the last row: $(cb_s) | $(cb_line 'LPPX LIST')"
    cb_ctl PRESET && click $CX $CY; wait_for 0.5 "the list"; cb_read; O=$(cb_line 'LPPX LIST')
    key Escape; wait_for 0.4 "Esc"; cb_read
    [[ -n "$O" && -z "$(cb_line 'LPPX LIST')" && "$DROP" == ZG ]] && pass "Esc closes it, nothing picked" || fail "Esc: before '$O' after '$(cb_line 'LPPX LIST')' $(cb_s)"
    cb_ctl PRESET && click $CX $CY; wait_for 0.5 "the list"; cb_read; O=$(cb_line 'LPPX LIST')
    click "$CANVAS_CX" "$CANVAS_CY"; wait_for 0.5 "a press on the canvas"; cb_read
    [[ -n "$O" && -z "$(cb_line 'LPPX LIST')" && "$DROP" == ZG ]] && pass "a press on the canvas closes it" || fail "canvas press: before '$O' after '$(cb_line 'LPPX LIST')' $(cb_s)"
fi
rm -f "$PRESETS"/Z?.uxp
cb_ctl SAVE && click $CX $CY; wait_for 1.0 "name box"; type_text "TWO"; wait_for 0.3 "typed"; key Return Return; wait_for 1.0 "replace?"; key Return; wait_for 1.0 "saved"
cb_read; L0=$LEVEL
[[ "$NP" == 1 && "$CUR" == TWO ]] || fail "back to TWO alone: $(cb_s)"
# change LEVEL (the wheel on the form): no preset any more; the dropdown's wheel applies TWO again
read -r _ _ SX SY SW SH <<< "$(cb_line 'LPPB LEVEL')"
hover $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.3 "over LEVEL"
scroll_up $(( SX + SW / 2 )) $(( SY + SH / 2 )); wait_for 0.6 "wheel"
park_mouse; wait_for 0.4 "let go"
cb_read
[[ "$CUR" == - && "$DROP" == - ]] && pass "a value changed: the dropdown says no preset" || fail "after a change: $(cb_s)"
if cb_ctl PRESET; then
    hover $CX $CY; wait_for 0.3 "over PRESET"
    scroll_down $CX $CY; wait_for 0.8 "wheel"
    cb_read
    [[ "$CUR" == TWO && "$DROP" == TWO && "$LEVEL" == "$L0" ]] && pass "the wheel over the dropdown: TWO applied (LEVEL=$L0)" || fail "dropdown wheel: $(cb_s)"
fi
cb_ctl DEL && click $CX $CY; wait_for 1.0 "confirm box"
key Return; wait_for 1.0 "deleted"
cb_read
[[ ! -f "$PRESETS/TWO.uxp" && "$NP" == 0 && "$DROP" == - ]] && pass "DEL: TWO.uxp gone, no presets" || fail "after DEL: $(cb_s) | $(ls "$PRESETS" 2>&1 | tr '\n' ' ')"
screenshot "code-layer-bar-end"
assert_no_crash

draw_quit; draw_settle
if [[ "$CB_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CB_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CB_DIR"
DRAW_EXTRA_ARGS=""
