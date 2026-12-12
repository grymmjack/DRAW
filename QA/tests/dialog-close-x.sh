#!/bin/bash
# =============================================================================
# dialog-close-x.sh — QA test: every DIALOG_ dialog has an [x] on its title bar
# (Rick 2026-12-12: "can we add a close button to the settings dialog? and any dialog
# that exists without one? same style as panels?"). DIALOG_draw_frame draws it,
# DIALOG_poll_mouse takes its click as Esc: closed, Cancel.
#   1. Settings: its [x] closes it (closed -1, result 0)
#   2. Brightness / Contrast (an Image > Adjust dialog): its [x] closes it, nothing applied
#   3. CRT Effect Settings: its [x] closes it
#   4. the title bar still drags the dialog (a press left of the [x] moves it)
# Dump <dump>.dialog: DLG 1 x y w h titleH noClose (open) / DLG 0 closed result (gone),
# viewport px.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

DLG_F="$DK_DUMP.dialog"
dlg() { tr -d '\r' < "$DLG_F" 2>/dev/null; }
dlg_wait() { # STATE (1 open / 0 gone): wait for the dump to say so
    local i
    for i in $(seq 1 25); do [[ "$(dlg | cut -d' ' -f2)" == "$1" ]] && return 0; sleep 0.2; done
    return 1
}
pcmd() { park_mouse; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.2 "$1"; }
close_x() { # NAME: open, find its [x], click it
    local x y w h th
    rm -f "$DLG_F"
    pcmd "$2"
    if ! dlg_wait 1; then fail "$1: no dialog opened [$(dlg)]"; key Escape; return 1; fi
    read -r _ _ x y w h th _ <<< "$(dlg)"
    info "$1: at $x,$y ${w}x$h, title $th px"
    screenshot "dialog-close-x-$3"
    click $(( x + w - 1 - th / 2 )) $(( y + 1 + th / 2 )); wait_for 0.8 "[x]"
    if dlg_wait 0; then
        [[ "$(dlg)" == "DLG 0 -1 0" ]] && pass "$1: its [x] closes it, as Cancel" || fail "$1: closed as [$(dlg)] (want DLG 0 -1 0)"
    else
        fail "$1: still open after its [x] [$(dlg)]"; key Escape; wait_for 0.6 "esc"
    fi
}

info "=== Dialog [x] ==="
dk_begin

close_x "Settings" "panel scale settings" settings
close_x "Brightness / Contrast" "brightness/contrast" brightness
close_x "CRT Effect Settings" "crt effect settings" crt
assert_no_crash

# 4. the title bar still moves it
rm -f "$DLG_F"
pcmd "brightness/contrast"
if dlg_wait 1; then
    read -r _ _ X0 Y0 W0 _ TH _ <<< "$(dlg)"
    dk_drag $(( X0 + W0 / 3 )) $(( Y0 + TH / 2 )) $(( X0 + W0 / 3 - 40 )) $(( Y0 + TH / 2 + 30 ))
    wait_for 0.4 "moved"
    read -r _ OPEN X1 Y1 _ <<< "$(dlg)"
    (( OPEN == 1 && X1 < X0 && Y1 > Y0 )) && pass "a press left of the [x] still drags it ($X0,$Y0 -> $X1,$Y1)" || fail "drag: [$(dlg)] from $X0,$Y0"
    key Escape; dlg_wait 0 || fail "Esc did not close it [$(dlg)]"
else
    fail "Brightness / Contrast did not open again [$(dlg)]"
fi
assert_no_crash
