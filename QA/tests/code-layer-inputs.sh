#!/bin/bash
# =============================================================================
# code-layer-inputs.sh — QA test: a code layer's inputs (GUI/LAYER-PROPS, the
# LAYER PROPERTIES panel; PLANS/DRAW GUI SDK.md milestone M2).
#
#   - a .draw with a code layer whose source has '$UX:INPUT lines opens with its
#     form in the LAYER PROPERTIES panel (LPP / LPPV / LPPB / LPPP dump lines)
#   - dragging the LEVEL slider: the value changes, the program runs again with
#     it (DRAW_LEVEL - the fixture writes what it got to seen.txt), one undo step
#   - Ctrl+Z / Ctrl+Y: the old / new value, in the form and in a new run
#   - Ctrl+S, quit, open again: the value is kept (drCd chunk version 2)
#   - presets (right-click the panel): SAVE PRESET... writes
#     <data>/CODE-LAYERS/PRESETS/TINT/BRIGHT.uxp; RESET TO THE FORM'S VALUES;
#     the preset gives the value back (one undo step)
#   - a preset named DEFAULT gives a new layer of the program its first values
#     (a dropped .draw.bas)
#
# The compiler: QB64-PE at ~/git/qb64pe/qb64pe (else on PATH); skipped when there
# is none. Data goes to a scratch folder (DRAW_DATA_DIR): presets and the trust
# list are never the user's. The OS drop is the QA stand-in (<DOCK_DUMP>.drop).
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_REFRESH=MANUAL LAYER_PROPS_PANEL=TRUE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code layers: inputs (LAYER PROPERTIES) ==="
CI_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CI_DIR="$(mktemp -d /tmp/draw-qa-inputs-XXXXXX)"
mkdir -p "$CI_DIR/data/DRAW" "$CI_DIR/doc"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CI_DIR"; return 0 2>/dev/null || exit 0
fi

# -- the fixture: a 40x30 fill, green LEVEL (red when RED is on); it writes the
#    values it got beside its source (_STARTDIR$) --
cat > "$CI_DIR/doc/tint.draw.bas" <<'EOF'
'$DRAW:LAYER
'$DRAW:SIZE 40 30
'$DRAW:REFRESH MANUAL
'$UX:INPUT LEVEL RANGE 0 255 60 "LEVEL"
'$UX:INPUT RED CHECK FALSE "RED"
$CONSOLE:ONLY
DIM OUTPUT$, W&, H&, IMG&, LV&, RD&, FF&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
W& = VAL(COMMAND$(2)): IF W& < 1 THEN W& = 40
H& = VAL(COMMAND$(3)): IF H& < 1 THEN H& = 30
LV& = 60: IF LEN(ENVIRON$("DRAW_LEVEL")) THEN LV& = VAL(ENVIRON$("DRAW_LEVEL"))
RD& = VAL(ENVIRON$("DRAW_RED"))
IMG& = _NEWIMAGE(W&, H&, 32)
_DEST IMG&
IF RD& THEN LINE (0, 0)-(W& - 1, H& - 1), _RGB32(LV&, 0, 0), BF ELSE LINE (0, 0)-(W& - 1, H& - 1), _RGB32(0, LV&, 0), BF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
FF& = FREEFILE
OPEN _STARTDIR$ + "/seen.txt" FOR OUTPUT AS #FF& ' (_STARTDIR$: the source's folder - QB64 moves to the exe's)
PRINT #FF&, "LEVEL="; _TRIM$(STR$(LV&)); " RED="; _TRIM$(STR$(RD&))
CLOSE #FF&
SYSTEM 0
EOF
SEEN="$CI_DIR/doc/seen.txt"
PRESETS="$CI_DIR/data/DRAW/CODE-LAYERS/PRESETS/TINT"

ci_line() { grep -m1 "^$1 " "$CI_DUMPF" 2>/dev/null; }
ci_settle() { { hover 300 250; wait_for 0.15 "render"; hover 305 252; wait_for 0.15 "render"; } >&2; }
ci_read() { # CLAYJ / CLAY / CANVAS / HIST / LPPV -> J_* K_* C_DIRTY H_N LEVEL
    ci_settle
    read -r _ J_STATE J_RENDERS _ <<< "$(ci_line CLAYJ)"
    read -r _ K_SLOT K_STATE K_BUSY _ <<< "$(ci_line CLAY)"
    read -r _ _ _ _ C_DIRTY _ <<< "$(ci_line CANVAS)"
    read -r _ H_N _ <<< "$(ci_line HIST)"
    LEVEL=$(sed -n 's/^LPPV LEVEL=//p' "$CI_DUMPF" | head -1)
}
ci_s() { echo "job ${J_STATE:-?} renders ${J_RENDERS:-?} | layer ${K_SLOT:-none} state ${K_STATE:-?} busy ${K_BUSY:-?} | LEVEL ${LEVEL:-?} hist ${H_N:-?} unsaved ${C_DIRTY:-?} | seen [$(cat "$SEEN" 2>/dev/null)]"; }
ci_wait_idle() { # SECS - until no job runs and nothing is queued
    local t=0
    while (( t < $1 * 2 )); do
        ci_read
        [[ "$J_STATE" == 0 && "${K_BUSY:-0}" == 0 ]] && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
ci_seen() { # VALUE - the program's last run got LEVEL=VALUE (waits for the run)
    local t=0
    while (( t < 60 )); do
        ci_wait_idle 30
        grep -q "^LEVEL=$1 " "$SEEN" 2>/dev/null && return 0
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
ci_open() { # FILE - a fresh DRAW on it
    draw_quit; draw_settle; rm -f "$CI_DUMPF"
    DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB $1"
    draw_launch 15; wait_for 1.0 "DRAW up on $(basename "$1")"
    assert_no_crash
}
# the panel's menu: right-click it, then the row whose action is ACT (DMENUR lines)
ci_menu() {
    local mx my row ry rh
    read -r _ _ mx my _ <<< "$(ci_line LPP)"   # LPP vis x y w h ...: the panel's top left
    right_click $(( mx + 20 )) $(( my + 60 )); wait_for 0.6 "presets menu"
    ci_settle
    read -r _ _ _ _ mx my _ <<< "$(ci_line DMENU)"
    row=$(awk -v a="$1" '$1=="DMENUR" && $3==a {print $4, $5; exit}' "$CI_DUMPF")
    if [[ -z "$row" ]]; then info "no menu row for action $1: $(grep '^DMENU' "$CI_DUMPF" | tr '\n' ' ')"; key Escape; return 1; fi
    read -r ry rh <<< "$row"
    click $(( mx + 30 )) $(( ry + rh / 2 )); wait_for 0.8 "menu row $1"
}

CI_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CI_DIR/data"
export DRAW_DATA_DIR="$CI_DIR/data/DRAW"

# -- the .draw: a batch export renders the layer first (and trusts the source) --
draw_quit; draw_settle
( cd "$DRAW_ROOT" && timeout --foreground -k 5 180 "$DRAW_BIN" --config "$DRAW_ROOT/QA/DRAW.qa.cfg" --option "CODE_QB64PE=$QB" \
    "$CI_DIR/doc/tint.draw.bas" --export "$CI_DIR/doc/pic.draw" </dev/null >"$CI_DIR/cli.txt" 2>&1 )
if [[ -s "$CI_DIR/doc/pic.draw" ]] && grep -qa drCd "$CI_DIR/doc/pic.draw"; then
    pass "pic.draw saved with its code layer"
else
    fail "no pic.draw: $(tail -3 "$CI_DIR/cli.txt" | tr '\n' ' ')"
    rm -rf "$CI_DIR"; return 0 2>/dev/null || exit 0
fi

# -- opened: the form, its values, its presets folder --
ci_open "$CI_DIR/doc/pic.draw"
ci_wait_idle 90 || fail "not idle after opening: $(ci_s)"
LPPL=$(ci_line LPP)
[[ "$LPPL" == "LPP -1 "*" -1 "* ]] && pass "the LAYER PROPERTIES panel shows a form: $LPPL" || fail "no form: [$LPPL] [$(ci_line LPPM)]"
[[ "$LEVEL" == 60 ]] && grep -q '^LPPV RED=0$' "$CI_DUMPF" && pass "its values: LEVEL=60 RED=0 (the '\$UX:INPUT defaults)" || fail "values: $(grep '^LPPV' "$CI_DUMPF" | tr '\n' ' ')"
[[ "$(ci_line LPPP)" == "LPPP TINT" ]] && pass "its presets folder: TINT (the source's name)" || fail "presets folder [$(ci_line LPPP)]"
screenshot "code-layer-inputs-opened"
H0=$H_N

# -- drag LEVEL to its right end: a new run with 255, one undo step --
read -r _ _ SX SY SW SH <<< "$(ci_line 'LPPB LEVEL')"
if [[ -z "$SW" ]]; then
    fail "no LPPB LEVEL line: the slider's box is unknown"
else
    rm -f "$SEEN"
    drag $(( SX + SW * 60 / 255 + 1 )) $(( SY + SH / 2 )) $(( SX + SW + 30 )) $(( SY + SH / 2 ))
    wait_for 0.5 "slider dragged"
    ci_seen 255 && pass "the slider dragged to 255: the program ran again and got DRAW_LEVEL=255" || fail "after the drag: $(ci_s)"
    [[ "$LEVEL" == 255 ]] && pass "the form shows LEVEL=255" || fail "form LEVEL=$LEVEL"
    [[ "$H_N" == $(( H0 + 1 )) ]] && pass "the drag is one undo step (HIST $H0 -> $H_N)" || fail "undo steps: HIST $H0 -> $H_N"
    [[ "$C_DIRTY" == -1 ]] && pass "the document has unsaved changes" || fail "unsaved flag $C_DIRTY"
    screenshot "code-layer-inputs-255"

    # -- undo / redo --
    park_mouse; key ctrl+z; wait_for 0.6 "undo"
    ci_seen 60 && [[ "$LEVEL" == 60 ]] && pass "Ctrl+Z: LEVEL=60 again, the layer rendered with it" || fail "after Ctrl+Z: $(ci_s)"
    key ctrl+y; wait_for 0.6 "redo"
    ci_seen 255 && [[ "$LEVEL" == 255 ]] && pass "Ctrl+Y: LEVEL=255 again" || fail "after Ctrl+Y: $(ci_s)"

    # -- saved, opened again: kept --
    key ctrl+s; wait_for 1.5 "save"
    ci_read
    [[ "$C_DIRTY" == 0 ]] && pass "Ctrl+S saved pic.draw" || fail "after Ctrl+S: unsaved $C_DIRTY flash [$(sed -n 's/^FLASH //p' "$CI_DUMPF" | head -1)]"
    ci_open "$CI_DIR/doc/pic.draw"
    ci_wait_idle 60
    [[ "$LEVEL" == 255 ]] && pass "opened again: LEVEL=255 kept in the .draw" || fail "reopened: $(ci_s)"

    # -- presets: save, reset, load (an undo step) --
    if ci_menu 2; then # SAVE PRESET...
        type_text "BRIGHT"; wait_for 0.4 "name"; key Return Return; wait_for 1.0 "saved"
    fi
    grep -qx 'LEVEL=255' "$PRESETS/BRIGHT.uxp" 2>/dev/null && pass "SAVE PRESET...: PRESETS/TINT/BRIGHT.uxp has LEVEL=255" \
        || fail "no preset: $(ls -R "$CI_DIR/data/DRAW/CODE-LAYERS" 2>&1 | tr '\n' ' ')"
    rm -f "$SEEN"
    ci_menu 1 # RESET TO THE FORM'S VALUES
    ci_seen 60 && [[ "$LEVEL" == 60 ]] && pass "RESET: the form's LEVEL=60, rendered" || fail "after RESET: $(ci_s)"
    ci_read; H1=$H_N
    ci_menu 101 # the first preset: BRIGHT
    ci_seen 255 && [[ "$LEVEL" == 255 ]] && pass "the preset BRIGHT: LEVEL=255, rendered" || fail "after the preset: $(ci_s)"
    [[ "$H_N" == $(( H1 + 1 )) ]] && pass "applying a preset is one undo step" || fail "preset undo steps: HIST $H1 -> $H_N"
    screenshot "code-layer-inputs-preset"

    # -- DRAW's value keys on the form: wheel +/-1 (Shift 10), middle-click = the
    #    first value, double-click the value beside the slider = type one --
    read -r _ _ SX SY SW SH <<< "$(ci_line 'LPPB LEVEL')"
    MX=$(( SX + SW / 2 )); MY=$(( SY + SH / 2 ))
    ci_read; H1=$H_N
    hover $MX $MY; wait_for 0.3 "over LEVEL"
    scroll_down $MX $MY; wait_for 0.5 "wheel down"
    ci_seen 254 && [[ "$LEVEL" == 254 ]] && pass "wheel down over LEVEL: 254 (one step), rendered" || fail "after the wheel: $(ci_s)"
    [[ "$H_N" == $(( H1 + 1 )) ]] && pass "a wheel notch is one undo step" || fail "wheel undo steps: HIST $H1 -> $H_N"
    hover $MX $MY; wait_for 0.3 "over LEVEL"
    shift_scroll_down $MX $MY; wait_for 0.5 "Shift+wheel down"
    ci_seen 244 && [[ "$LEVEL" == 244 ]] && pass "Shift+wheel down: 244 (ten steps)" || fail "after Shift+wheel: $(ci_s)"
    middle_click $MX $MY; wait_for 0.6 "middle-click"
    ci_seen 60 && [[ "$LEVEL" == 60 ]] && pass "middle-click LEVEL: the form's 60" || fail "after the middle-click: $(ci_s)"
    read -r _ _ OX OY OW OH <<< "$(ci_line 'LPPO LEVEL')"
    if [[ -z "$OW" ]]; then
        fail "no LPPO LEVEL line: the value beside the slider is unknown"
    else
        double_click $(( OX + OW / 2 )) $(( OY + OH / 2 )); wait_for 1.0 "Enter Value box"
        type_text "123"; wait_for 0.3 "typed"; key Return Return; wait_for 0.8 "entered"
        ci_seen 123 && [[ "$LEVEL" == 123 ]] && pass "double-click the value, type 123: LEVEL=123, rendered" || fail "after typing a value: $(ci_s)"
        screenshot "code-layer-inputs-typed"
    fi

    # -- DEFAULT: a new layer of the program starts with its values --
    printf '; DEFAULT\nLEVEL=200\n' > "$PRESETS/DEFAULT.uxp"
    rm -f "$SEEN"
    native_path "$CI_DIR/doc/tint.draw.bas" > "$CI_DUMPF.drop"
    wait_for 1.5 "drop tint.draw.bas"
    ci_seen 200 && [[ "$LEVEL" == 200 ]] && pass "a dropped tint.draw.bas: a new code layer with DEFAULT's LEVEL=200, rendered" \
        || fail "after the drop: $(ci_s) layers $(grep -c '^CLAY ' "$CI_DUMPF")"
fi
assert_no_crash

draw_quit; draw_settle
if [[ "$CI_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CI_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CI_DIR"
DRAW_EXTRA_ARGS=""
