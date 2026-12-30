#!/bin/bash
# =============================================================================
# enter-in-dialogs.sh - QA test: Enter in a text box of a window takes what is typed (a sum becomes
#   its number) and the caret goes: it is never OK. The next Enter, with no caret anywhere, is OK.
#   (Rick 2026-12-27: TURN INTO > PETSCII, WIDTH 40, *2, Enter made the layer.)
#   A box with ONE field (a name, a value) is the exception: Enter in it is OK, a wrong value waits,
#   and a second Enter right behind it does not press the OK of the window under it.
#   One window of each kind: CONVERT TO, an effect, a name, a value, RESIZE IMAGE WITH CONTENT,
#   CHOOSE A COLOR, Save As, Open, NEW IMAGE, EXPORT. (Settings: settings-markup-polish.sh)
# QA-LAUNCH: self
# QA-TIMEOUT: 420
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"; source "$DRAW_ROOT/QA/vector-lib.sh"; source "$DRAW_ROOT/QA/canvas-window-lib.sh"
source "$DRAW_ROOT/QA/box-lib.sh"; source "$DRAW_ROOT/QA/convert-lib.sh"; source "$DRAW_ROOT/QA/file-window-lib.sh"
info "=== Enter in the windows ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:-none}" || { fail "$3: '$1', wanted '$2'"; screenshot "enter-fail"; }; }
enter() { key Return; wait_real 0.4 "${1:-Enter}"; }
size() { dk_park; dk_settle; grep -m1 '^CANVAS ' "$DK_DUMP" | cut -d' ' -f2,3; }
nlayers() { grep -c '^LAYERN ' "$DK_DUMP"; }
fx_own_data
key b; wait_for 0.3 "brush"; drag $(vx_xy 30 30) $(vx_xy 90 60); wait_for 0.5 "a picture"; dk_park; dk_settle

info "--- CONVERT TO PETSCII: WIDTH 40, *2 ---"
N0=$(nlayers); rm -f "$TC_F"; vx_cmd "Convert to PETSCII"; for i in $(seq 1 30); do [[ "$(tcd)" == 1* ]] && break; sleep 0.1; done
cols() { grep -m1 '^TCK COLUMNS ' "$TC_F" | cut -d' ' -f3; }
tc_click V:COLUMNS; key ctrl+a; type_text "40"; wait_for 0.3 "40"; type_text "*2"; wait_for 0.3 "*2"; enter
is "$(tcd | cut -d' ' -f1)" 1 "Enter: the window stays"; is "$(cols)" 8000 "WIDTH 40*2 is 80"; screenshot "enter-convert"
enter "Enter again"; dk_park; dk_settle; is "$(tcd | cut -d' ' -f1)" 0 "Enter with no caret: it closes"; is "$(nlayers)" $(( N0 + 1 )) "the layer is made"
is "$(grep -m1 '^TMG ' "$DK_DUMP" | cut -d' ' -f3)" 80 "80 columns"
key Escape; wait_for 0.4 "editing ends"; dk_park; key ctrl+z; wait_for 0.8 "undo"

info "--- an effect ---"
fx_open "blur..." BLUR && {
    N="$(sed -n 's/^FXWB N_\([A-Z]*\) .*/\1/p' <<< "$FX" | head -1)"
    fx_need "N_$N"; click $(( BX + 8 )) $(( BY + BH / 2 )); wait_for 0.2 "in the box"; key ctrl+a; type_text "2*3"; enter; fx_read
    is "$FX_ON $(fx_v "$N")" "1 6" "Enter: open, 2*3 is 6"
    fx_click SAVE; bx_wait "SAVE PRESET"; key ctrl+a; type_text "One"; wait_for 0.3 "a name"; is "$(bx_v BOXH)" "ENTER: OK*" "the hint"
    key Return Return; bx_gone; wait_real 0.6 "saved"; fx_read; is "$FX_ON" 1 "one field: Enter saves it, a double one leaves the window under it"
    [[ -n "$(find "$FX_DATA" -name One.uxp)" ]] && pass "the preset is there" || fail "no One.uxp"
    enter; fx_closed; fx_read; is "$FX_ON" 0 "then Enter is OK"
}
info "--- a held Enter ---"
vx_cmd "Resize Canvas"; bx_wait "RESIZE CANVAS"; S0="$(bx_v BOXV)"
if [[ "$(uname -s)" == Linux ]]; then
    key ctrl+a; type_text "160x2*60"; raw_key down Return; wait_real 1.2 "held"; raw_key up Return; wait_real 0.3 "let go"
else
    key ctrl+a; type_text "160x2*60"; enter
fi
bx_gone; is "$(size)" "160 120" "one field, Enter (held a second): the sum is worked out and taken (it was $S0)"
key ctrl+z; wait_for 0.6 "undo"
vx_cmd "Resize Canvas"; bx_wait "RESIZE CANVAS"; key ctrl+a; type_text "0x0"; enter; enter; bx_read; is "$BX_ON" 1 "a wrong value waits"
type_text "x"; wait_for 0.3 "typed"; is "$(bx_v BOXV)" "0x0x" "and the caret stayed"; key Escape; bx_gone

info "--- RESIZE IMAGE WITH CONTENT ---"
cw_open "resize image with content" SIZE && { key ctrl+a; type_text "80"; enter; cw_read; is "$CW_ON $(cw_v W)" "1 80" "Enter: open"; key Escape; cw_wait 0; }

info "--- CHOOSE A COLOR ---"
CF="$DK_DUMP.clw"; dk_settle; read -r _ SX SY _ <<< "$(grep -m1 '^SBSW ' "$DK_DUMP")"
right_click $(( SX + 5 )) $(( SY + 6 )); for i in $(seq 1 30); do grep -q '^CLW 1' "$CF" 2>/dev/null && break; sleep 0.1; done
read -r _ _ x y w h <<< "$(grep -m1 '^CLWB N0 ' "$CF")"; click $(( x + w / 2 )) $(( y + h / 2 )); key ctrl+a; type_text "50*2"; enter
is "$(grep -m1 '^CLW ' "$CF" | cut -d' ' -f2) $(grep -m1 '^CLWN ' "$CF" | cut -d' ' -f2)" "1 100" "R 50*2: open, 100"
enter; is "$(grep -m1 '^CLW ' "$CF" | cut -d' ' -f2)" 0 "Enter again takes it"

info "--- SAVE AS ---"
dk_park; key ctrl+shift+s; fw_open "Save As"; fw_go "$FX_DATA"; fw_type ".PNG"; fw_click NAME; key ctrl+a; type_text "typed.png"; enter; fw_read
is "$FW_ON" 1 "Enter in NAME: open"; [[ -e "$FX_DATA/typed.png" ]] && fail "it was saved" || pass "nothing is written"
fw_is FLWG "*typed.png" "the name counts"; enter; fw_gone; wait_real 0.6 "saved"; bx_read; [[ "$BX_ON" == 1 ]] && { key Escape; bx_gone; }
for i in $(seq 1 20); do [[ -s "$FX_DATA/typed.png" ]] && break; sleep 0.1; done; [[ -s "$FX_DATA/typed.png" ]] && pass "Enter again saves" || fail "no typed.png"
fw_gone; dk_park; dk_settle; key ctrl+o; fw_open "Open"; fw_go "$FX_DATA"; type_text "typed"; wait_for 0.4 "found"; enter; fw_read; is "$FW_ON" 1 "Enter in FIND: open"
key Down; wait_for 0.2 "the file"; enter; fw_gone && pass "Enter on the file opens it"; wait_real 0.8 "loaded"; bx_read; [[ "$BX_ON" == 1 ]] && { key Escape; bx_gone; }

info "--- NEW IMAGE ---"
source "$DRAW_ROOT/QA/new-image-setup-lib.sh"; NI_F="$DK_DUMP.newimg"
ni_open; ni_type WIDTH "50*2"; enter; ni_read; is "$NI_OPEN" 1 "WIDTH 50*2, Enter: open"; enter; ni_read; is "$NI_OPEN" 0 "Enter again makes it"; is "$(size)" "100 *" "100 wide"

info "--- EXPORT ---"
XD="$DK_DUMP.export"; rm -f "$XD"; dk_park; key alt+shift+e; for i in $(seq 1 30); do grep -q '^EXPD 1' "$XD" 2>/dev/null && break; sleep 0.1; done
F="$(sed -n 's/^EXPDB \(NAME\) .*/\1/p' "$XD" | head -1)"
if [[ -n "$F" ]]; then
    read -r _ _ x y w h _ <<< "$(grep -m1 "^EXPDB $F " "$XD")"; click $(( x + w / 2 )) $(( y + h / 2 )); key ctrl+a; type_text "named"; enter
    is "$(grep -m1 '^EXPD ' "$XD" | cut -c1-6)" "EXPD 1" "NAME, Enter: open"; fw_read; is "$FW_ON" 0 "no save window yet"
else info "(no name box shown here)"; fi
# a list that is open has the keys: Enter takes its row (it was EXPORT's OK, 2026-12-29), Esc closes the list only
read -r _ _ x y w h _ <<< "$(grep -m1 "^EXPDB LAYERS_AS " "$XD")"
if [[ "${w:-0}" -gt 0 ]]; then
    click $(( x + w / 2 )) $(( y + h / 2 )); wait_real 0.4 "the list"; key Down; wait_real 0.3 "A FILE EACH"; enter "Enter in the list"
    is "$(grep -m1 '^EXPD ' "$XD" | cut -c1-6)" "EXPD 1" "Enter in an open list: the window stays"; fw_read; is "$FW_ON" 0 "no save window"
    is "$(grep -m1 '^EXPDV LAYERS_AS=' "$XD")" "EXPDV LAYERS_AS=FILES" "it takes the row"
    click $(( x + w / 2 )) $(( y + h / 2 )); wait_real 0.4 "the list"; key Escape; wait_real 0.4 "Esc"; is "$(grep -m1 '^EXPD ' "$XD" | cut -c1-6)" "EXPD 1" "Esc closes the list only"
else fail "no LAYERS AS in EXPORT"; fi
key Escape; wait_real 0.4 "closed"; is "$(cat "$XD")" "EXPD 0" "Esc again: the window"

assert_no_crash
fx_own_data_end; vx_done
