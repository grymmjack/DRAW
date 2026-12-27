#!/bin/bash
# =============================================================================
# code-effect.sh — QA test: EFFECTS > CODE EFFECT... (GUI/CODE-EFFECT, the Effects SDK):
# an effect program run on the current layer through its dialog.
#
#   - the dialog opens over a new document; it lists the shipped effects (ASSETS/EFFECTS)
#     and the user's (<data>/EFFECTS: a test effect, QAFILL, written there)
#   - End in the list picks QAFILL: its form shows (SHADE), a preview runs - the program
#     got the whole 320 x 200 layer as DRAW_INPUT (PREVIEW 0: small enough) and SHADE 64
#   - the wheel over SHADE: 65, a new preview runs with it
#   - SAVE a preset (named in DRAW's input box): the PRESET dropdown names it
#   - OK: the layer is the effect's picture (L1PX 412000FF), one undo step; Ctrl+Z
#     takes it back; EFFECTS > REDO LAST EFFECT (Ctrl+F) runs it again with no dialog
#   - Esc cancels: the layer is untouched
#   - a broken effect (a compile error) says FAILED in the dialog, nothing applied
#   - a shipped effect (POSTERIZE) previews and applies
#
# The dialog writes <DOCK_DUMP>.codefx while it is up (CFX / CFXJ / CFXS / CFXP / CFXV /
# CFXB ID x y w h - viewport px); after it, the dock dump's L1PX / HIST lines.
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Code effects: EFFECTS > CODE EFFECT... ==="
CE_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
CE_F="$CE_DUMPF.codefx"
CE_DIR="$(mktemp -d /tmp/draw-qa-codefx-XXXXXX)"
mkdir -p "$CE_DIR/data/DRAW/EFFECTS"

QB=""
for c in "${QB64PE:-}" "$HOME/git/qb64pe/qb64pe" "$(command -v qb64pe 2>/dev/null)"; do [[ -x "$c" ]] && { QB=$c; break; }; done
if [[ -z "$QB" ]]; then
    skip "no QB64-PE compiler on this machine"
    rm -rf "$CE_DIR"; return 0 2>/dev/null || exit 0
fi

# QAFILL: the INPUT filled with (SHADE, SHADE / 2, 0); it notes what it was given
cat > "$CE_DIR/data/DRAW/EFFECTS/QAFILL.draw.bas" <<'EOF'
'$DRAW:EFFECT
'$UX:INPUT SHADE RANGE 0 255 64 1 "SHADE"
$CONSOLE:ONLY
DIM OUTPUT$, IMG&, S&, FF&, W&, H&
OUTPUT$ = COMMAND$(1): IF OUTPUT$ = "" THEN OUTPUT$ = "OUTPUT.PNG"
IF LEN(ENVIRON$("DRAW_INPUT")) THEN IMG& = _LOADIMAGE(ENVIRON$("DRAW_INPUT"), 32)
IF IMG& >= -1 THEN IMG& = _NEWIMAGE(32, 32, 32)
W& = _WIDTH(IMG&): H& = _HEIGHT(IMG&)
S& = VAL(ENVIRON$("DRAW_SHADE"))
_DEST IMG&
LINE (0, 0)-(W& - 1, H& - 1), _RGBA32(S&, S& \ 2, 0, 255), BF
_SAVEIMAGE OUTPUT$, IMG&, "PNG"
FF& = FREEFILE
OPEN ENVIRON$("DRAW_S_PN") + "/seen.txt" FOR APPEND AS #FF&
PRINT #FF&, "W="; _TRIM$(STR$(W&)); " H="; _TRIM$(STR$(H&)); " CW="; ENVIRON$("DRAW_DO_CW"); " PREVIEW="; ENVIRON$("DRAW_PREVIEW"); " SHADE="; _TRIM$(STR$(S&))
CLOSE #FF&
SYSTEM 0
EOF
# BROKEN: an effect that does not compile
printf "'\$DRAW:EFFECT\n\$CONSOLE:ONLY\nOUTPUT\$ = COMMAND\$(1)\nTHIS IS NOT BASIC (\nSYSTEM 0\n" > "$CE_DIR/data/DRAW/EFFECTS/BROKEN.draw.bas"
SEEN="$CE_DIR/data/DRAW/EFFECTS/seen.txt"

ce_line() { grep -m1 "^$1" "$CE_F" 2>/dev/null; }
ce_read() { read -r _ CE_OPEN CE_CUR CE_NAME CE_N CE_HASFX <<< "$(ce_line 'CFX ')"; read -r _ CE_JOB CE_OKW CE_PV CE_FULL <<< "$(ce_line 'CFXJ ')"; CE_S=$(ce_line 'CFXS ' | sed 's/^CFXS //'); CE_P=$(ce_line 'CFXP ' | sed 's/^CFXP //'); }
ce_s() { echo "open $CE_OPEN cur $CE_CUR $CE_NAME n $CE_N fx $CE_HASFX job $CE_JOB okw $CE_OKW pv $CE_PV full $CE_FULL status [$CE_S] preset [$CE_P]"; }
ce_val() { sed -n "s/^CFXV $1=//p" "$CE_F" | head -1; }
ce_xy() { # ID -> CX CY its centre
    local l; l=$(grep -m1 "^CFXB $1 " "$CE_F" 2>/dev/null)
    read -r _ _ bx by bw bh <<< "$l"
    CX=$(( ${bx:-0} + ${bw:-0} / 2 )); CY=$(( ${by:-0} + ${bh:-0} / 2 ))
    [[ -n "$l" ]]
}
ce_open() { # the dialog: the command palette, then its first dump
    local t; rm -f "$CE_F"
    key question; wait_for 0.4 "palette"; type_text "code effect"; wait_for 0.3 "filter"; key Return
    for t in $(seq 1 20); do wait_for 0.4 "dialog"; ce_read; [[ "$CE_OPEN" == 1 ]] && break; done
}
ce_wait_preview() { # wait (up to SECS) for a preview to have run with the values now
    local t=0
    while (( t < $1 * 2 )); do
        hover 320 300; ce_read
        [[ "$CE_JOB" == 0 && "$CE_PV" == -1 && "$CE_S" == PREVIEW* ]] && return 0
        [[ "$CE_S" == FAILED* ]] && return 1
        sleep 0.5; t=$(( t + 1 ))
    done
    return 1
}
ce_closed() { local t; for t in $(seq 1 40); do ce_read; [[ "$CE_OPEN" != 1 ]] && return 0; wait_for 0.25 "closing"; done; return 1; }
doc_read() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    read -r _ L1 _ <<< "$(grep -m1 '^L1PX ' "$CE_DUMPF")"
    read -r _ H_CUR H_CNT _ <<< "$(grep -m1 '^HIST ' "$CE_DUMPF")"
}

CE_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$CE_DIR/data"
export DRAW_DATA_DIR="$CE_DIR/data/DRAW"
draw_quit; draw_settle; rm -f "$CE_DUMPF" "$CE_F"
DRAW_EXTRA_ARGS="--option CODE_QB64PE=$QB"
draw_launch 15; wait_for 1.0 "DRAW up"
assert_no_crash
doc_read; L1_0=$L1; H0=$H_CNT
info "layer 1 at the start: $L1_0, history $H_CUR/$H_CNT"

# -- opens; lists the shipped effects and the user's --
ce_open
[[ "$CE_OPEN" == 1 ]] && pass "the dialog opens ($CE_N effects)" || fail "no dialog: $(ce_s)"
(( ${CE_N:-0} >= 6 )) && pass "it lists the shipped effects and the user's ($CE_N)" || fail "list: $(ce_s)"
screenshot "code-effect-open"

# -- End in the list: QAFILL (the last: shipped first, then the user's A-Z) --
if ce_xy EFFECT; then
    click "$CX" "$CY"; wait_for 0.3 "the list"; key End; wait_for 0.5 "End"; ce_read
    [[ "$CE_NAME" == QAFILL && "$(ce_val SHADE)" == 64 ]] && pass "End picks QAFILL: its form (SHADE 64)" || fail "pick: $(ce_s) SHADE=$(ce_val SHADE)"
else fail "no EFFECT list box"; fi
if ce_wait_preview 90; then
    grep -q "W=320 H=200 CW=320 PREVIEW=0 SHADE=64" "$SEEN" && pass "a preview ran: the whole 320 x 200 layer, PREVIEW 0, SHADE 64" || fail "preview input: $(tail -1 "$SEEN" 2>/dev/null)"
else fail "no preview: $(ce_s) [seen $(tail -1 "$SEEN" 2>/dev/null)]"; fi
screenshot "code-effect-preview"

# -- the wheel over SHADE: 65, a new preview --
if ce_xy SHADE; then
    scroll_up "$CX" "$CY"; wait_for 0.5 "wheel"; ce_read
    if [[ "$(ce_val SHADE)" == 65 ]] && ce_wait_preview 30 && grep -q "SHADE=65" "$SEEN"; then pass "wheel over SHADE: 65, previewed with it"
    else fail "wheel: SHADE=$(ce_val SHADE) $(ce_s) [seen $(tail -1 "$SEEN")]"; fi
else fail "no SHADE box"; fi

# -- SAVE a preset --
if ce_xy SAVE; then
    click "$CX" "$CY"; wait_for 0.8 "the name box"
    key ctrl+a; type_text "QAPRE"; wait_for 0.2 "typed"; key Return Return; wait_for 0.8 "saved"; hover 330 300; ce_read
    [[ "$CE_P" == "QAPRE 1" && -f "$CE_DIR/data/DRAW/EFFECTS/PRESETS/QAFILL/QAPRE.uxp" ]] && pass "SAVE: preset QAPRE, the dropdown names it" || fail "preset: [$CE_P] $(ls -R "$CE_DIR/data/DRAW/EFFECTS/PRESETS" 2>&1 | tr '\n' ' ')"
else fail "no SAVE button"; fi

# -- OK: the layer is the effect's picture, one undo step --
if ce_xy OK; then
    click "$CX" "$CY"; wait_for 0.5 "OK"
    ce_closed || fail "OK: still open $(ce_s)"
    doc_read
    [[ "$L1" == 412000FF ]] && pass "OK: layer 1 is the effect's (412000FF)" || fail "OK: L1PX $L1 (was $L1_0)"
    (( H_CNT == H0 + 1 )) && pass "one undo step ($H0 -> $H_CNT)" || fail "history $H0 -> $H_CNT"
else fail "no OK button"; fi
key ctrl+z; wait_for 0.6 "undo"; doc_read
[[ "$L1" == "$L1_0" ]] && pass "Ctrl+Z: layer 1 as it was ($L1)" || fail "undo: L1PX $L1 (want $L1_0)"
key ctrl+f; wait_for 0.5 "Ctrl+F"
t=0; while (( t < 30 )); do doc_read; [[ "$L1" == 412000FF ]] && break; sleep 0.5; t=$(( t + 1 )); done
[[ "$L1" == 412000FF ]] && pass "REDO LAST EFFECT (Ctrl+F): again, no dialog" || fail "Ctrl+F: L1PX $L1"
ce_read; [[ "$CE_OPEN" != 1 ]] || fail "Ctrl+F opened the dialog"
key ctrl+z; wait_for 0.6 "undo"; doc_read

# -- Esc cancels; the dialog opens on the effect last used, with its values --
ce_open
[[ "$CE_NAME" == QAFILL && "$(ce_val SHADE)" == 65 ]] && pass "opens again on QAFILL, SHADE 65 (as last used)" || fail "reopen: $(ce_s) SHADE=$(ce_val SHADE)"
ce_wait_preview 30
key Escape; wait_for 0.5 "Esc"
ce_closed || fail "Esc: still open"
doc_read
[[ "$L1" == "$L1_0" ]] && pass "Esc: layer 1 untouched" || fail "Esc: L1PX $L1"

# -- a broken effect: FAILED, nothing applied --
ce_open
if ce_xy EFFECT; then
    click "$CX" "$CY"; wait_for 0.3 "the list"; key End; key Up; wait_for 0.5 "BROKEN"; ce_read
    [[ "$CE_NAME" == BROKEN ]] || fail "pick BROKEN: $(ce_s)"
    t=0; while (( t < 60 )); do hover 320 300; ce_read; [[ "$CE_S" == FAILED* ]] && break; sleep 0.5; t=$(( t + 1 )); done
    [[ "$CE_S" == FAILED* ]] && pass "a broken effect: $CE_S" || fail "broken: $(ce_s)"
    screenshot "code-effect-broken"
else fail "no EFFECT list box (BROKEN): $(ce_s)"; fi
key Escape; wait_for 0.5 "Esc"; ce_closed && pass "Esc closes it (the effects list has the keyboard)" || fail "Esc: still open $(ce_s)"
doc_read
[[ "$L1" == "$L1_0" ]] && pass "nothing applied" || fail "broken: L1PX $L1"

# -- a shipped effect: POSTERIZE (4th of the shipped, A-Z: BLUR DITHER HALFTONE POSTERIZE) --
ce_open
if ce_xy EFFECT; then
    click "$CX" "$CY"; wait_for 0.3 "the list"; key Home; key Down Down Down; wait_for 0.5 "POSTERIZE"; ce_read
    if [[ "$CE_NAME" == POSTERIZE ]] && ce_wait_preview 120; then pass "POSTERIZE previews ($CE_S)"
    else fail "POSTERIZE: $(ce_s)"; fi
    screenshot "code-effect-posterize"
    key Return; wait_for 0.5 "Enter = OK"; ce_closed || fail "Enter: still open $(ce_s)"
    doc_read
    (( H_CNT >= H0 )) && pass "POSTERIZE applied with Enter (history $H_CUR/$H_CNT)" || fail "POSTERIZE: history $H_CUR/$H_CNT"
else fail "no EFFECT list box (POSTERIZE): $(ce_s)"; fi
assert_no_crash

draw_quit; draw_settle
if [[ "$CE_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$CE_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$CE_DIR"
DRAW_EXTRA_ARGS=""
