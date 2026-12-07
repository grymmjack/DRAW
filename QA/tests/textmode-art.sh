#!/bin/bash
# =============================================================================
# textmode-art.sh — QA test: TEXTMODE ART, free-cursor cell editing in the Text
# tool (PLANS/TEXTMODE-ART.md; TOOLS/TEXTMODE*, GUI/TEXTMODE-BAR).
#
#   - the Text bar: [TEXTMODE] + the kind always; CANVAS / FONT / IMPORT /
#     EXPORT / ICE COLOR / 9PX / EDIT SAUCE only while it is on; the lists
#
# Dump (the dock dump): TMB on kind canvas fontSel ice nine dd editSlot;
# TMBC id x y w (bar units = viewport px at Auto); TMBDD x y w h; TMG slot cols
# rows cellW cellH kind ice nine curCol curRow |font.
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

tm_read() { read -r _ TM_ON TM_KIND TM_CANVAS TM_FONTSEL TM_ICE TM_NINE TM_DD TM_SLOT _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"; }
tm_ctl() { # ID -> CX CY: the control's centre (viewport px); empty when not shown
    local l; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; CY=""
    [[ -n "$l" ]] || return 1
    read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 ))
}
tm_click() { tm_ctl "$1" || { fail "control $1 not shown"; return 1; }; click "$CX" "$CY"; wait_for 0.4 "click control $1"; dk_park; dk_settle; tm_read; }
tm_pick() { # CONTROL ROW: open its list, click row ROW
    local x y w h; tm_click "$1" || return 1
    read -r _ x y w h <<< "$(grep -m1 '^TMBDD ' "$DK_DUMP")"
    [[ -n "$h" ]] || { fail "control $1: no list"; return 1; }
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.4 "pick row $2"; dk_park; dk_settle; tm_read
}
tm_shown() { local i s=""; for i in "$@"; do grep -q "^TMBC $i " "$DK_DUMP" && s+="$i "; done; echo "${s% }"; }

info "=== TEXTMODE ART ==="
dk_begin

# --- the Text bar's TEXTMODE controls ------------------------------------------------
key t; wait_for 0.6 "text tool"; dk_park; dk_settle; tm_read
[[ "$TM_ON $TM_KIND" == "0 1" ]] && pass "off, kind ANSI to start" || fail "start: TMB $(grep -m1 '^TMB ' "$DK_DUMP")"
[[ "$(tm_shown 1 2 3 4 5 6 7 8 9)" == "1 2" ]] && pass "off: only [TEXTMODE] and the kind" || fail "off shows: $(tm_shown 1 2 3 4 5 6 7 8 9)"
screenshot "textmode-bar-off"
tm_click 1
(( TM_ON == -1 )) && pass "[TEXTMODE] turns it on" || fail "toggle: on=$TM_ON"
[[ "$(tm_shown 1 2 3 4 5 6 7 8 9)" == "1 2 3 4 5 6 7 8 9" ]] && pass "on: every control (ANSI shows ICE COLOR)" || fail "on shows: $(tm_shown 1 2 3 4 5 6 7 8 9)"
[[ "$TM_CANVAS $TM_FONTSEL" == "0 0" ]] && pass "80X25, _FONT 16" || fail "canvas/font: $TM_CANVAS $TM_FONTSEL"
screenshot "textmode-bar-on"
tm_pick 2 2
[[ "$TM_KIND $TM_CANVAS $TM_FONTSEL" == "2 2 2" ]] && pass "kind PETSCII: 40X25, the PETSCII font" || fail "PETSCII: kind $TM_KIND canvas $TM_CANVAS font $TM_FONTSEL"
[[ "$(tm_shown 7 8)" == "" ]] && pass "PETSCII: no ICE COLOR, no 9PX" || fail "PETSCII shows: $(tm_shown 7 8)"
tm_pick 2 1
[[ "$TM_KIND $TM_CANVAS $TM_FONTSEL" == "1 0 0" ]] && pass "back to ANSI: 80X25, _FONT 16" || fail "ANSI again: kind $TM_KIND canvas $TM_CANVAS font $TM_FONTSEL"
tm_pick 3 1
(( TM_CANVAS == 1 )) && pass "CANVAS list: 80X50" || fail "canvas pick: $TM_CANVAS"
tm_click 3; screenshot "textmode-bar-canvas-list"
(( TM_DD == 3 )) && pass "the CANVAS list opens" || fail "dd $TM_DD"
key Escape; wait_for 0.3 "close"; dk_park; dk_settle; tm_read
tm_click 3; tm_click 3
(( TM_DD == 0 )) && pass "a second click closes the list" || fail "dd after 2nd click $TM_DD"
tm_pick 4 1
(( TM_FONTSEL == 1 )) && pass "FONT list: _FONT 8" || fail "font pick: $TM_FONTSEL"
tm_click 7; tm_click 8
[[ "$TM_ICE $TM_NINE" == "-1 -1" ]] && pass "ICE COLOR + 9PX toggle on" || fail "ice/9px: $TM_ICE $TM_NINE"
tm_click 7; tm_click 8
tm_pick 3 0; tm_pick 4 0
screenshot "textmode-bar-set"
assert_no_crash


info "=== TEXTMODE ART: done ==="
