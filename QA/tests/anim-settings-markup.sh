#!/bin/bash
# =============================================================================
# anim-settings-markup.sh — QA test: Settings > ANIMATION drawn from markup
# (ASSETS/UI/settings-animation.html + GUI/SETTINGS-UX, the DRAW GUI SDK's
# first DRAW port, M7). anim-settings-tab.sh checks the values it shows; this
# one works the form with the mouse and keys:
#   - the page's controls are in the dump (SETTMB, one box per bound input)
#   - DEFAULT ZOOM checkbox, LANE THUMBNAILS' EVERY FRAME, LINE THICKNESS'
#     left end, DEFAULT COLORS: each one changes the Settings copy (SETANIM)
#   - a click in a lane's #RRGGBB field, then Esc: the field lets go, Settings
#     stays; Esc again = CANCEL: every change dropped
#   - a change, then Enter = OK: saved (Settings again shows it)
#
# Dump: <dump>.settings (SETANIM fitAll opacity colours thickness contrast thumbs,
# SETTMB key x y w h), <dump>.dialog (DLG 1 = a dialog is up).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE XSHEET_FIT_ALL=FALSE XSHEET_LANE_THUMBS=0 ANIM_LANE_THICKNESS=3 ANIM_LANE_COLORS=FF0000 XSHEET_CONTRAST=30
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
info "=== Settings > ANIMATION from markup (ASSETS/UI, M7) ==="

SM_DUMPF="$DRAW_ROOT/QA/.dock-dump.txt"
SM_DEF="E06A6A,6AC46A,E0A050,C8C050,6AA6E6,BEBEBE,D27AD2,50C2C2,8C8CE6,90D890,E69090"

sm_cmd() {
    park_mouse; key question; wait_for 1.0 "Command palette"
    type_text "$1"; wait_for 0.4 "Filtered"; key Return; wait_for 1.5 "$1"
}
sm_read() { # the .settings dump -> S, SETANIM fields
    local i S2
    for i in 1 2 3 4 5 6 7 8 9 10; do # (until two reads agree: DRAW may be rewriting the file mid-read)
        S="$(tr -d '\r' < "$SM_DUMPF.settings" 2>/dev/null)"; sleep 0.05; S2="$(tr -d '\r' < "$SM_DUMPF.settings" 2>/dev/null)"
        [[ "$S" == "$S2" ]] && grep -q '^SETANIM ' <<< "$S" && break; sleep 0.15
    done
    read -r _ A_FIT A_OP A_CLR A_TH A_CT A_THUMB _ <<< "$(grep -m1 '^SETANIM ' <<< "$S")"
}
sm_box() { # KEY -> BX BY BW BH (BX BY its top-left)
    local l; BX=""
    l=$(grep -m1 "^SETTMB $1 " <<< "$S") || return 1
    read -r _ _ BX BY BW BH <<< "$l"
}
sm_click() { # X Y: a click, then the dump again
    rm -f "$SM_DUMPF.settings"
    click "$1" "$2"; wait_for 0.5 "click"
    hover $(( $1 + 1 )) $(( $2 + 1 )); wait_for 0.4 "redraw"
    sm_read
}
sm_dlg() { tr -d '\r' < "$SM_DUMPF.dialog" 2>/dev/null; }

draw_quit
draw_settle
draw_launch 15
wait_for 1.5 "fresh"
assert_no_crash

# -- the page --
rm -f "$SM_DUMPF.settings"
sm_cmd "animation settings"
sm_read
screenshot "anim-settings-markup"
[[ "$A_TH $A_CT $A_FIT $A_THUMB" == "3 30 0 0" && "$A_CLR" == FF0000* ]] && pass "the page shows the cfg's values (lines 3, contrast 30, show-all off, thumbs off, X red)" || fail "SETANIM: [$(grep -m1 '^SETANIM ' <<< "$S")]"
N=$(grep -c '^SETTMB ' <<< "$S")
(( N >= 17 )) && pass "the form's controls in the dump ($N boxes: 5 values, 11 lanes, DEFAULT COLORS)" || fail "boxes: $N [$(grep '^SETTMB ' <<< "$S" | head -3)]"

# -- the checkbox --
if sm_box XSHEET_FIT_ALL; then
    sm_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$A_FIT" == -1 ]] && pass "DEFAULT ZOOM: SHOW ALL FRAMES ticked (XSHEET_FIT_ALL -1)" || fail "fit-all '$A_FIT' after the click"
else fail "no XSHEET_FIT_ALL box"; fi

# -- the segmented: its right third = EVERY FRAME --
if sm_box XSHEET_LANE_THUMBS; then
    sm_click $(( BX + BW * 5 / 6 )) $(( BY + BH / 2 ))
    [[ "$A_THUMB" == 2 ]] && pass "LANE THUMBNAILS: EVERY FRAME (2)" || fail "lane thumbs '$A_THUMB' (want 2)"
else fail "no XSHEET_LANE_THUMBS box"; fi

# -- the slider's left end = 1 --
if sm_box ANIM_LANE_THICKNESS; then
    sm_click $(( BX + 1 )) $(( BY + BH / 2 ))
    [[ "$A_TH" == 1 ]] && pass "LINE THICKNESS: its left end = 1" || fail "thickness '$A_TH' (want 1)"
else fail "no ANIM_LANE_THICKNESS box"; fi

# -- DEFAULT COLORS --
if sm_box LANE_DEFAULTS; then
    sm_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$A_CLR" == "$SM_DEF" ]] && pass "DEFAULT COLORS: the 11 lane colours DRAW's own" || fail "colours '$A_CLR'"
else fail "no LANE_DEFAULTS box"; fi

# -- a lane's #RRGGBB field takes the keyboard; Esc lets it go, Settings stays --
if sm_box LANE2; then
    sm_click $(( BX + BW - 12 )) $(( BY + BH / 2 ))
    key Escape; wait_for 0.6 "the field let go"
    [[ "$(sm_dlg)" == "DLG 1"* ]] && pass "Esc in a lane's hex field: the field lets go, Settings stays" || fail "Settings closed on the field's Esc [$(sm_dlg)]"
else fail "no LANE2 box"; fi

# -- Esc = CANCEL: every change above dropped --
key Escape; wait_for 1.0 "cancel"
[[ "$(sm_dlg)" == "DLG 1"* ]] && fail "Esc did not close Settings [$(sm_dlg)]" || pass "Esc: Settings closed (CANCEL)"
rm -f "$SM_DUMPF.settings"
sm_cmd "animation settings"
sm_read
[[ "$A_FIT $A_THUMB $A_TH" == "0 0 3" && "$A_CLR" == FF0000* ]] && pass "opened again: the cfg's values (the changes dropped)" || fail "after Esc: [$(grep -m1 '^SETANIM ' <<< "$S")]"

# -- a change, then Enter = OK: saved (last: OK clears the pinned DISPLAY_SCALE
#    override - Settings owns the scale - so the window may rescale after it) --
if sm_box XSHEET_FIT_ALL; then
    sm_click $(( BX + BW / 2 )) $(( BY + BH / 2 ))
    [[ "$A_FIT" == -1 ]] && pass "ticked again in the copy" || fail "fit-all '$A_FIT' (want -1)"
else fail "no XSHEET_FIT_ALL box (2nd time)"; fi
key Return; wait_for 1.5 "OK"
[[ "$(sm_dlg)" == "DLG 1"* ]] && fail "Enter did not close Settings [$(sm_dlg)]" || pass "Enter: Settings closed (OK)"
assert_no_crash
rm -f "$SM_DUMPF.settings"
sm_cmd "animation settings"
sm_read
[[ "$A_FIT $A_THUMB $A_TH" == "-1 0 3" ]] && pass "opened again: XSHEET_FIT_ALL saved (-1)" || fail "after OK: [$(grep -m1 '^SETANIM ' <<< "$S")]"
key Escape; wait_for 0.8 "closed"
assert_no_crash
