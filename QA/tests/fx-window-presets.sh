#!/bin/bash
# =============================================================================
# fx-window-presets.sh — QA test: the effect window (GUI/FX-WINDOW), presets and the values
# used last: a preset saved, picked, deleted; the last values are there again after DRAW was
# ended; CANCEL does not change them.
#
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# QA-LAUNCH: self   (a data folder of its own: no values used before)
# =============================================================================
info "=== Effect window: presets, last values ==="
. "$DRAW_ROOT/QA/fx-window-lib.sh"
fx_own_data
CHIP_Y=$(( VIEWPORT_H - STATUS_H - 6 ))
paint() {
    canvas_focus b
    for n in 1 2 3 4 5 6; do key bracketright; done
    click $(( 16 + 5 * 17 + 8 )) "$CHIP_Y"; wait_for 0.3 "Cyan"
    drag $(( CANVAS_CX - 40 )) "$CANVAS_CY" $(( CANVAS_CX + 40 )) "$CANVAS_CY"; wait_for 0.3 "a line"
}
paint
fx_open "blur..." BLUR; fx_type RADIUS 9; fx_click OK; wait_for 0.4 "applied"
fx_open "blur..." BLUR; fx_type RADIUS 20; fx_click CANCEL; wait_for 0.4 "canceled"

# --- presets ---
fx_open "drop shadow" DROP-SHADOW
fx_type DISTANCE 33
fx_click SAVE; key ctrl+a; type_text "QAFAR"; key Return Return; wait_for 0.8 "saved"; fx_idle
fx_is "$(sed -n 's/^FXWP //p' <<< "$FX")" QAFAR "SAVE: the PRESET is named"
[[ -f "$FX_DATA/DRAW/EFFECTS/WINDOWS/DROP-SHADOW/QAFAR.uxp" ]] && pass "its file is there" || fail "no QAFAR.uxp: $(command ls -R "$FX_DATA/DRAW/EFFECTS" | tr '\n' ' ')"
fx_click RESET; fx_is "$(fx_v DISTANCE)" 6 "RESET"
fx_click PRESET; key Down; key Return; wait_for 0.5 "picked"; fx_idle
fx_is "$(fx_v DISTANCE)" 33 "picked again: its values"
screenshot "fxa-preset"
fx_click OK; wait_for 0.4 "applied"

# --- ended and started again ---
fx_again; paint
fx_open "drop shadow" DROP-SHADOW
fx_is "$(fx_v DISTANCE)" 33 "after a restart: the values used last"
fx_click DEL; wait_for 0.5 "asked"; key Return; wait_for 0.6 "deleted"; fx_idle
[[ -f "$FX_DATA/DRAW/EFFECTS/WINDOWS/DROP-SHADOW/QAFAR.uxp" ]] && fail "DEL: the preset is still there" || pass "DEL: the preset is gone"
fx_is "$(fx_v DISTANCE)" 33 "DEL: the values stay"
key Escape; wait_for 0.4 "Esc"
fx_open "blur..." BLUR; fx_is "$(fx_v RADIUS)" 9 "BLUR: 9, not the 20 that was canceled"
key Escape; wait_for 0.4 "Esc"
assert_no_crash
fx_own_data_end
info "=== done ==="
