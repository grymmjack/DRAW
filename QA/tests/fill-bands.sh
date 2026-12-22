#!/bin/bash
# =============================================================================
# fill-bands.sh — QA test: the Fill tool's STYLE BANDS on a picture layer: the TEXTMODE
# gradient's core with colours for steps (TOOLS/BAND-FILL, PLANS/TEXTMODE-GRADIENTS.md).
#   1 Tool Options: STYLE SOLID / BANDS; BANDS brings BANDS, SHAPE, RULE, COLORS
#   2 a click on an empty layer: 8 even flat bands across it, FG first; one Ctrl+Z
#     the QB64 SOURCE CODE panel lists its pixels, not a one-colour PAINT
#   3 a drag: the first / last band run on past its ends (clamp), the six between fit in it
#   4 right button: from the BG
#     Shift / Ctrl+Shift, before or during the drag: level, 45 degrees (ANGLE SNAP)
#   5 RULE BAYER 4: many short runs, still only the 8 colours; NONE again
#   6 Esc during the drag puts the layer back, no undo step
#   7 inside a closed rectangle: the outside stays; a selection holds it too
#   8 the BANDS slider: fewer / more bands; SOLID: one colour, as before
# Dump: BNDF on n drag laid area x0 y0 x1 y1; BNDFR runs x:AARRGGBB... (the layer's middle row).
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE SELECTION_BAR=TRUE CODE_VIEW_PANEL=TRUE DRAW_STRING_PANEL=FALSE ANTIALIAS=FALSE ANGLE_SNAP_DEGREES=45 ANGLE_SNAP_PIXEL_ART=FALSE FILL_SAMPLE=LAYER FILL_CONTIGUOUS=TRUE FILL_TOLERANCE=0 TEXTMODE_GRADIENT=SHAPE=LINEAR,REPEAT=CLAMP,REVERSE=FALSE,CURVE=NONE,RULE=NONE,EDGE=0,COLORS=FGBG,MEASURE=FALSE,MODE=FILL
# QA-DISPLAY-SCALE: 2
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

ROW_H=14 # THEME.TEXT_BAR_ROW_HEIGHT (the stock theme)
ID_BN=198; ID_NB=200; ID_SH=202; ID_RU=207; ID_CO=213 # GUI/SEL-BAR.BI: SBC_FL_BN0 ...
settle() { wait_for "${1:-0.5}" "${2:-settle}"; dk_park; dk_settle; }
sbc() { C_ID=""; read -r _ C_ID C_X C_Y C_W C_TX <<< "$(grep -m1 "^SELBARC $1 " "$DK_DUMP")"; [[ -n "$C_ID" ]]; }
sb_click() { if sbc "$1"; then click $(( C_X + C_W / 2 )) $(( C_Y + ROW_H / 2 )); settle 0.5 "$2"; else fail "no control $1 ($2) on the bar"; fi; }
bn() { read -r _ B_ON B_N B_DRAG B_LAID B_AREA _ <<< "$(grep -m1 '^BNDF ' "$DK_DUMP")"; }
runs() { # RN, RX[] (starts), RC[] (colours), RD (distinct)
    local a i; read -r -a a <<< "$(grep -m1 '^BNDFR ' "$DK_DUMP")"; RN=${a[1]:-0}; RX=(); RC=()
    for (( i = 2; i < ${#a[@]}; i++ )); do RX+=("${a[i]%%:*}"); RC+=("${a[i]#*:}"); done
    RD=$(printf '%s\n' "${RC[@]}" | sort -u | grep -c .)
}
mapc() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
cx() { echo $(( CR_X + CV_W * $1 * CR_W / CV_W / 100 )); } # PERCENT of the canvas -> viewport x
cy() { echo $(( CR_Y + CR_H * $1 / 100 )); }
empty() { runs; [[ "$RN" == 1 && "${RC[0]}" == 00000000 ]] && pass "$1" || fail "$1: '$(grep -m1 '^BNDFR ' "$DK_DUMP" | cut -c1-200)'"; }

info "=== FILL BANDS ==="
dk_begin
key f; settle 0.5 "fill tool"
sbc $ID_BN && sbc $(( ID_BN + 1 )) && pass "Tool Options: STYLE SOLID / BANDS" || { fail "no STYLE chips"; exit 0; }
sbc $ID_NB && fail "the bands' controls show with SOLID" || pass "SOLID: no bands' controls"
sb_click $(( ID_BN + 1 )) "BANDS"; bn
miss=""; for i in $ID_NB $ID_SH $(( ID_SH + 3 )) $ID_RU $(( ID_RU + 4 )) $ID_CO $(( ID_CO + 1 )); do sbc $i || miss+=" $i"; done
[[ "$B_ON $B_N" == "-1 8" && -z "$miss" ]] && pass "BANDS: 8 of them, SHAPE, RULE and COLORS" || fail "BANDS: on $B_ON n $B_N, missing$miss"
mapc; empty "the layer is empty"

# --- 2 a click ---
click "$(cx 30)" "$(cy 50)"; settle 0.8 "a click"
runs; C0=("${RC[@]}"); W=$CV_W; ok=1
for (( i = 0; i < 8; i++ )); do e=0; (( i > 0 )) && e=$(( (2 * i - 1) * W / 14 )); d=$(( ${RX[i]:-9999} - e )); (( ${d#-} <= 2 )) || ok=0; done
[[ "$RN $RD $ok" == "8 8 1" ]] && pass "a click: 8 flat bands across the layer (${RX[*]})" || fail "a click: $RN runs, $RD colours: ${RX[*]} of $W"
FG=$(grep -m1 '^STCHIP ' "$DK_DUMP" | awk '{print $NF}')
[[ "${C0[0]}" == *"${FG#\#}" ]] && pass "the first band is the FG ($FG)" || fail "the first band ${C0[0]}, FG $FG"
[[ "${C0[7]}" == 00000000 && "${C0[3]:2}" == "${C0[0]:2}" && "${C0[3]:0:2}" != FF ]] && pass "to a transparent BG: the FG fades out, not to black (${C0[*]})" || fail "the fade: ${C0[*]}"
CV=$(grep '^CODEVR ' "$DK_DUMP")
grep -q "FILL BANDS" <<< "$CV" && ! grep -q "PAINT " <<< "$CV" && pass "SOURCE CODE: its pixels, not a PAINT" || fail "SOURCE CODE: $(head -3 <<< "$CV")"
key ctrl+z; settle 0.6 "undo"; empty "one Ctrl+Z takes it back"

# --- 3 a drag, 4 right ---
drag "$(cx 25)" "$(cy 50)" "$(cx 75)" "$(cy 50)"; settle 0.8 "a drag"
runs
[[ "$RN" == 8 && "${RC[*]}" == "${C0[*]}" ]] && (( RX[1] > W / 4 && RX[7] < W * 3 / 4 )) && pass "a drag: the bands between its ends (${RX[*]})" || fail "a drag: $RN: ${RX[*]} of $W"
key ctrl+z; settle 0.6 "undo"; empty "undone"
right_click "$(cx 30)" "$(cy 50)"; settle 0.8 "right click"
runs; [[ "$RN" == 8 && "${RC[0]}" == "${C0[7]}" && "${RC[7]}" == "${C0[0]}" ]] && pass "right button: from the BG" || fail "right button: ${RC[*]}"
key ctrl+z; settle 0.6 "undo"

# --- the Line tool's modifiers: a slanted drag, its ends 100 % of the height apart ---
snapdrag() { # KEYS... : held before the press, or (last) "late": after it
    local k late=0; [[ "${*: -1}" == late ]] && { late=1; set -- "${@:1:$#-1}"; }
    (( late )) || for k in "$@"; do raw_key down "$k"; sleep 0.1; done
    mouse_down "$(cx 30)" "$(cy 45)"; hover "$(cx 50)" "$(cy 50)"; sleep 0.2; hover "$(cx 70)" "$(cy 58)"; sleep 0.3
    (( late )) && for k in "$@"; do raw_key down "$k"; sleep 0.2; done
    sleep 0.2; mouse_up 1; sleep 0.1; for k in "$@"; do raw_key up "$k"; done; settle 0.8 "a drag with $*"
    bn; read -r _ _ _ _ _ _ E_X0 E_Y0 E_X1 E_Y1 <<< "$(grep -m1 '^BNDF ' "$DK_DUMP")"
}
snapdrag; (( E_Y1 != E_Y0 )) && pass "no key: the drag as drawn ($E_X0,$E_Y0 > $E_X1,$E_Y1)" || fail "no key: $E_X0,$E_Y0 > $E_X1,$E_Y1"
key ctrl+z; settle 0.5 "undo"
for how in "shift" "shift late" "ctrl shift" "ctrl shift late"; do
    snapdrag $how; runs
    (( E_Y1 == E_Y0 && E_X1 > E_X0 + 50 )) && [[ "${RC[0]}" == "${C0[0]}" ]] && pass "$how: snapped level ($E_X0,$E_Y0 > $E_X1,$E_Y1)" || fail "$how: $E_X0,$E_Y0 > $E_X1,$E_Y1 first ${RC[0]}"
    key ctrl+z; settle 0.5 "undo"
done
raw_key down ctrl; raw_key down shift; sleep 0.1; mouse_down "$(cx 40)" "$(cy 30)"; hover "$(cx 50)" "$(cy 45)"; sleep 0.2; hover "$(cx 58)" "$(cy 65)"; sleep 0.4; mouse_up 1; sleep 0.1; raw_key up shift; raw_key up ctrl; settle 0.8 "45 degrees"
read -r _ _ _ _ _ _ E_X0 E_Y0 E_X1 E_Y1 <<< "$(grep -m1 '^BNDF ' "$DK_DUMP")"; DX=$(( E_X1 - E_X0 )); DY=$(( E_Y1 - E_Y0 )); D=$(( DX - DY ))
(( DX > 20 && ${D#-} <= 1 )) && pass "ctrl shift: 45 degrees ($DX, $DY)" || fail "45 degrees: $DX, $DY"
key ctrl+z; settle 0.5 "undo"

# --- 5 a rule ---
sb_click $(( ID_RU + 3 )) "BAYER 4"
click "$(cx 30)" "$(cy 50)"; settle 0.8 "a click"
runs; extra=0; for c in "${RC[@]}"; do [[ " ${C0[*]} " == *" $c "* ]] || extra=1; done
(( RN > 40 && extra == 0 )) && pass "BAYER 4: dithered between the same colours ($RN runs)" || fail "BAYER 4: $RN runs, $RD colours, others $extra"
key ctrl+z; settle 0.6 "undo"; sb_click $ID_RU "NONE"

# --- 6 Esc ---
bn; L0=$B_LAID
mouse_down "$(cx 25)" "$(cy 50)"; hover "$(cx 50)" "$(cy 50)"; sleep 0.3; hover "$(cx 70)" "$(cy 50)"; sleep 0.6
bn; D1=$B_DRAG; runs; R1=$RN
raw_key down Escape; sleep 0.3; raw_key up Escape; sleep 0.2; mouse_up 1; settle 0.6 "Esc"
bn; [[ "$D1 $R1" == "-1 8" ]] && pass "the drag shows the bands live" || fail "during the drag: drag $D1, $R1 runs"
[[ "$B_DRAG $B_LAID" == "0 $L0" ]] && empty "Esc puts the layer back" || fail "Esc: drag $B_DRAG laid $L0 -> $B_LAID"

# --- 7 what the fill reaches ---
key r; settle 0.4 "rectangle"; drag "$(cx 30)" "$(cy 30)" "$(cx 70)" "$(cy 70)"; settle 0.6 "the rectangle"
key f; settle 0.4 "fill"; click "$(cx 40)" "$(cy 50)"; settle 0.8 "inside"
runs; [[ "${RC[0]}" == 00000000 && "${RC[RN-1]}" == 00000000 ]] && (( RD >= 8 && RX[1] > W / 5 )) && pass "inside a closed rectangle: the outside stays" || fail "a rectangle: ${RX[*]} / ${RC[*]}"
key ctrl+z; settle 0.5 "undo"; key ctrl+z; settle 0.5 "undo the rectangle"; empty "both undone"
key m; settle 0.4 "marquee"; drag "$(cx 20)" "$(cy 20)" "$(cx 60)" "$(cy 80)"; settle 0.5 "a selection"
key f; settle 0.4 "fill"; click "$(cx 40)" "$(cy 50)"; settle 0.8 "in the selection"
runs; [[ "$RN" == 9 && "${RC[0]}" == 00000000 && "${RC[8]}" == 00000000 && "${RC[1]}" == "${C0[0]}" ]] && pass "a selection: the bands fit in it (${RX[*]})" || fail "a selection: ${RX[*]} / ${RC[*]}"
key ctrl+z; settle 0.5 "undo"; key ctrl+d; settle 0.5 "deselect"

# --- 8 how many, SOLID ---
sbc $ID_NB && click $(( C_TX + 1 )) $(( C_Y + ROW_H / 2 )); settle 0.5 "BANDS: few"; bn
(( B_N >= 2 && B_N < 8 )) && pass "the slider: $B_N bands" || fail "the slider: $B_N"
click "$(cx 30)" "$(cy 50)"; settle 0.8 "a click"; runs
[[ "$RN" == "$B_N" ]] && pass "$B_N bands laid" || fail "$B_N bands: $RN runs"
key ctrl+z; settle 0.5 "undo"
click "$(cx 30)" "$(cy 50)"; settle 0.6 "laid again"
key ctrl+z; settle 0.5 "undo"; bn; L0=$B_LAID
sb_click $ID_BN "SOLID"; click "$(cx 30)" "$(cy 50)"; settle 0.6 "a solid fill"; bn
[[ "$B_ON $B_LAID" == "0 $L0" ]] && pass "SOLID: the fill of before" || fail "SOLID: on $B_ON laid $B_LAID ($L0)"
assert_no_crash
