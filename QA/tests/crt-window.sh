#!/bin/bash
# =============================================================================
# crt-window.sh - QA test: CRT EFFECT (GUI/CANVAS-WINDOW, CVW_): the effect shows while you change
#   it; presets DEFAULT / TV / AMBER / GREEN SCREEN and your own (SAVE, DEL); CANCEL puts every
#   value back, ON too; OK keeps them in DRAW.cfg.
# QA-LAUNCH: self
# QA-OS: !windows   # its own XDG data folder
# QA-OPTIONS: DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/canvas-window-lib.sh"
info "=== CRT EFFECT ==="
fx_own_data
cs() { snap_region $(( CANVAS_CX - 110 )) $(( CANVAS_CY - 60 )) 90 90 "$1"; }
park_mouse; cs crt-off; OFF="$SNAP_RESULT"
cw_open "CRT Effect Settings" CRT; sleep 0.3
fx_is "$(cw_v PRESET) $(cw_v ON)" "*DEFAULT 0" "opens with the values it has: DEFAULT, off"
V0="$(grep '^CVWV' <<< "$CW")"
pre() { # N: the Nth of the PRESET list (0 = CHANGED)
    local i; cw_box PRESET || { fail "no PRESET"; return 1; }
    click $(( BX + 20 )) $(( BY + BH / 2 )); wait_for 0.4 "the list"; screenshot "crt-list-$1"
    click $(( BX + 20 )) $(( BY + BH + BH / 2 + ${2:-$BH} * $1 )); wait_for 0.5 "preset $1"; sleep 0.3; cw_read
}
pre 3; fx_is "$(cw_v PRESET) $(cw_v ON) $(cw_v TINT) $(cw_v AMOUNT)" "*AMBER -1 1 45" "the AMBER preset"
cs crt-amber; AMB="$SNAP_RESULT"; assert_regions_differ "$OFF" "$AMB" "it shows on the canvas while the window is open"; screenshot "crt-window"
cw_click TINT_3; fx_is "$(cw_v TINT) [$(cw_v PRESET)]" "3 []" "a value changed: PRESET says (CHANGED)"
cs crt-cool; assert_regions_differ "$AMB" "$SNAP_RESULT" "COOL shows"
cw_close CANCEL; park_mouse; cs crt-cancel; assert_regions_same "$OFF" "$SNAP_RESULT" "CANCEL: off, as it was"
cw_open "CRT Effect Settings" CRT; sleep 0.3; fx_is "$(grep '^CVWV' <<< "$CW")" "$V0" "... with every value as before"

pre 4; cw_type N_INTENSITY 33; fx_is "$(cw_v INTENSITY) [$(cw_v PRESET)]" "33 []" "GREEN SCREEN with another INTENSITY"
cw_box S_INTENSITY && middle_click $(( BX + BW * 3 / 4 )) $(( BY + BH / 2 )); wait_for 0.5 "middle-clicked"; cw_read; fx_is "$(cw_v INTENSITY)" 10 "a middle-click on its slider: what it is in a new DRAW, not 0"
cw_type N_INTENSITY 33
cw_click SAVE; wait_for 0.8 "the name"; key ctrl+a; type_text "QA Tube"; key Return Return; wait_for 0.8 "saved"; sleep 0.4; cw_read
fx_is "$(cw_v PRESET)" "QA Tube" "SAVE: your own preset"
[[ -f "$FX_DATA/DRAW/CRT-PRESETS/QA Tube.uxp" ]] && pass "its file" || fail "no preset file: $(ls "$FX_DATA/DRAW/CRT-PRESETS" 2>&1)"
cw_click RESET; fx_is "$(cw_v PRESET) $(cw_v INTENSITY)" "*DEFAULT 10" "RESET: the default"; fx_is "$(cw_v ON)" -1 "... ON stays as it was"
pre 5; fx_is "$(cw_v PRESET) $(cw_v INTENSITY) $(cw_v TINT)" "QA Tube 33 2" "your preset picked again"
cw_close OK; fx_is "$(grep -m1 '^CRT_INTENSITY=' "$QA_CFG" | tr -d '\r') $(grep -m1 '^CRT_ENABLED=' "$QA_CFG" | tr -d '\r')" "CRT_INTENSITY=33 CRT_ENABLED=TRUE" "OK keeps them in DRAW.cfg"
cw_open "CRT Effect Settings" CRT; sleep 0.3; fx_is "$(cw_v PRESET)" "QA Tube" "opened again: the preset it is"
cw_click DEL; wait_for 0.8 "sure?"; key Return; wait_for 0.8 "deleted"; sleep 0.4; cw_read
[[ ! -f "$FX_DATA/DRAW/CRT-PRESETS/QA Tube.uxp" ]] && pass "DEL deletes its file" || fail "DEL: the file is still there"
fx_is "[$(cw_v PRESET)] $(cw_v INTENSITY)" "[] 33" "... the values stay"
cw_close CANCEL; assert_no_crash
fx_own_data_end
