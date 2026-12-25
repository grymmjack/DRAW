#!/usr/bin/env bash
# =============================================================================
# new-image-reset.sh - NEW IMAGE: back to DRAW's factory defaults
#   - RESET on each column's header: that column to the factory defaults
#     (DRAW.cfg.default + DRAW's start-up state); Shift+click: left as DRAW has it
#   - RESET ALL (PRESET row): every column
#   - right-click a row's label: that row; Shift+right-click: left as DRAW has it
#   - a mark beside every row OK will change (NEWIMGM), and OK applies the reset
#
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== NEW IMAGE: reset to defaults ==="
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up"
NI_F="$DK_DUMP.newimg"

ni_read() { read -r _ NI_OPEN NI_RES NI_W NI_H _ _ _ _ _ _ _ _ _ _ _ NI_FOC NI_LIST _ <<< "$(grep -m1 '^NEWIMG ' "$NI_F" 2>/dev/null)"; }
ni_xy() { # CONTROL -> NX NY, its centre (viewport px)
    ni_reveal "$1"
    local l; l=$(grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null)
    read -r _ _ cx cy cw ch <<< "$l"
    NX=$(( ${cx:-0} + ${cw:-0} / 2 )); NY=$(( ${cy:-0} + ${ch:-0} / 2 ))
}
ni_click() { ni_xy "$1"; click "$NX" "$NY"; wait_for 0.35 "click $1"; ni_read; }
ni_rclick() { ni_xy "$1"; right_click "$NX" "$NY"; wait_for 0.35 "right-click $1"; ni_read; }
ni_mclick() { ni_xy "$1"; middle_click "$NX" "$NY"; wait_for 0.35 "middle-click $1"; ni_read; }
ni_open() { # Ctrl+N, then wait for the dialog's first dump (a heavy font can make it slow to open)
    local t; rm -f "$NI_F"; key ctrl+n; wait_for 1.0 "File > New"
    for t in 1 2 3 4 5 6 7 8 9 10 11 12; do ni_read; [[ "$NI_OPEN" == 1 ]] && break; wait_for 0.5 "dialog dump"; done
    wait_for 0.2 "settle"; ni_read
}
ni_type() { # FIELD TEXT
    ni_xy "$1"; click "$NX" "$NY"; wait_for 0.25 "focus $1"
    key End; key BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace BackSpace
    type_text "$2"; wait_for 0.3 "typed $2"; ni_read
}
no_get() { grep -m1 '^NEWIMGO ' "$NI_F" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=.*\*\$" | sed "s/^$1=//; s/\*\$//"; }
# DRAW's live value of option KEY (the dock dump's NEWSET line)
ns_get() {
    { hover 300 250; wait_for 0.15 "render"; hover 303 251; wait_for 0.25 "render"; } >&2
    grep -m1 '^NEWSET ' "$DK_DUMP" 2>/dev/null | tr '|' '\n' | grep -m1 "^$1=" | sed "s/^$1=//"
}
ni_any() { grep -m1 "^NEWIMG[CH] $1 " "$NI_F" 2>/dev/null; } # shown or scrolled out
ni_ctl() { grep -m1 "^NEWIMGC $1 " "$NI_F" 2>/dev/null; }
ni_slide() { # SLIDER FRACTION(0..100): click that far along it
    ni_reveal "$1"; local l; l=$(ni_ctl "$1"); read -r _ _ cx cy cw ch <<< "$l"
    click $(( cx + 1 + (cw - 3) * $2 / 100 )) $(( cy + ch / 2 )); wait_for 0.35 "slide $1"; ni_read
}
ni_pick() { # NAME - click the open list's row of that name (wheeling the list until it shows)
    local names i n
    for n in 1 2 3 4 5 6 7 8 9 10; do
        names=$(grep -m1 '^NEWIMGL ' "$NI_F" | sed 's/^[^|]*//')
        i=$(echo "$names" | tr '|' '\n' | sed '1d' | grep -n -x -F "$1" | head -1 | cut -d: -f1)
        [[ -n "$i" ]] && break
        ni_xy ROW1
        if (( n <= 3 )); then scroll_up "$NX" "$NY"; scroll_up "$NX" "$NY"; scroll_up "$NX" "$NY"; else scroll_down "$NX" "$NY"; scroll_down "$NX" "$NY"; fi
        wait_for 0.3 "wheel the list"
    done
    ni_click "ROW${i:-0}"
}

nr_marks() { grep -m1 '^NEWIMGM ' "$NI_F" 2>/dev/null | sed 's/^NEWIMGM //'; }
nr_grid() { read -r _ _ _ NR_W NR_H _ _ _ _ NR_GW NR_GH _ <<< "$(grep -m1 '^NEWIMG ' "$NI_F")"; }
nr_rclick() { ni_xy "$1"; right_click "$NX" "$NY"; wait_for 0.4 "right-click $1"; ni_read; }
nr_srclick() { ni_xy "$1"; with_mods shift click "$NX" "$NY" 3; wait_for 0.4 "shift+right-click $1"; ni_read; }
nr_sclick() { ni_xy "$1"; with_mods shift click "$NX" "$NY"; wait_for 0.4 "shift+click $1"; ni_read; }

# --- the controls ---
ni_open
[[ "$(grep -cE '^NEWIMG[CH] RESET[0-9]+ ' "$NI_F")" == 9 && -n "$(ni_ctl RESETALL)" ]] \
    && pass "a RESET on each section's header (9: no system), RESET ALL at the top" || fail "reset buttons: $(grep '^NEWIMGC RESET' "$NI_F")"
[[ -n "$(ni_any LBL:START_WITH)" && -n "$(ni_ctl LBL:WIDTH)" ]] && pass "the row labels are in the dump (LBL:START_WITH ...)" || fail "labels: $(grep -c '^NEWIMGC LBL:' "$NI_F")"
[[ "$(nr_marks)" != *"|"* ]] && pass "nothing set: no row marked" || fail "marks at open: [$(nr_marks)]"

# --- marks + a row's label ---
NR_T0=$(ns_get TOOL)
NR_TOOL=LINE; [[ "$NR_T0" == LINE ]] && NR_TOOL=DOT
ni_click OPT:TOOL; ni_pick "$NR_TOOL"
ni_click OPT:TEXT_BOLD
[[ "$(nr_marks)" == *"|START WITH"* && "$(nr_marks)" == *"|STYLE"* ]] && pass "changed rows marked: START WITH, STYLE ($(nr_marks))" || fail "marks: [$(nr_marks)]"
screenshot "new-image-reset-marks"
nr_rclick LBL:START_WITH
[[ "$(no_get TOOL)" == BRUSH ]] && pass "right-click START WITH: the factory Brush" || fail "row reset: [$(no_get TOOL)]"
nr_srclick LBL:STYLE
[[ -z "$(no_get TEXT_BOLD)" && "$(nr_marks)" != *"|STYLE"* ]] && pass "Shift+right-click STYLE: left as DRAW has it, unmarked" || fail "row as is: [$(no_get TEXT_BOLD)] [$(nr_marks)]"

# --- a section's RESET (sections, left then right: 1 CANVAS 2 SYSTEM 3 VIEW 4 TOOLS 5 PAINT 6 GRID 7 OVERLAYS 8 SNAPPING 9 CHARACTERS 10 TEXT) ---
ni_type OPT:BRUSH_SIZE 9; key Tab; wait_for 0.3 "Tab"
ni_click OPT:PAINT_MODE:PATTERN
ni_click RESET4; ni_click RESET5; ni_click RESET10
[[ "$(no_get BRUSH_SIZE) $(no_get PAINT_MODE) $(no_get TEXT_BOLD) $(no_get TEXT_ALIGN)" == "1 BRUSH 0 LEFT" && ( "$(no_get FONT)" == "Tiny5 Regular" || "$(no_get FONT)" == Tiny5 ) && -n "$(no_get MYPAINT_BRUSH)" ]] \
    && pass "RESET on TOOLS, PAINT, TEXT: size 1, BRUSH mode, text styles off, $(no_get FONT), MyPaint $(no_get MYPAINT_BRUSH)" \
    || fail "col 3: [$(no_get BRUSH_SIZE) $(no_get PAINT_MODE) $(no_get TEXT_BOLD) $(no_get TEXT_ALIGN)] [$(no_get FONT)] [$(no_get MYPAINT_BRUSH)]"
[[ -z "$(no_get CRT)$(no_get GRID_OPACITY)$(no_get WORKSPACE)" ]] && pass "... the other sections untouched" || fail "col 3 spilled: [$(no_get CRT)|$(no_get GRID_OPACITY)|$(no_get WORKSPACE)]"
nr_sclick RESET4; nr_sclick RESET5; nr_sclick RESET10
[[ -z "$(no_get TOOL)$(no_get BRUSH_SIZE)$(no_get FONT)" ]] && pass "Shift+click RESET: the sections left as DRAW has them" || fail "col as is: [$(no_get TOOL)|$(no_get BRUSH_SIZE)|$(no_get FONT)]"

# --- GRID RESET, then RESET ALL ---
ni_type WIDTH 64; ni_type GRIDW 5; key Tab; wait_for 0.3 "Tab"
ni_click OPT:CHECKER
ni_click RESET6; ni_click RESET7; nr_grid
[[ "$NR_GW $NR_GH $NR_W" == "10 10 64" && "$(no_get CHECKER) $(no_get CHECKER_OPACITY)" == "1 255" ]] \
    && pass "RESET on GRID, OVERLAYS: 10 x 10 grid, the checks on at 255; WIDTH (CANVAS) kept" || fail "col 2: grid $NR_GW x $NR_GH w $NR_W checks [$(no_get CHECKER) $(no_get CHECKER_OPACITY)]"
ni_click RESETALL; nr_grid
[[ "$NR_W $NR_H" == "320 200" && "$(no_get CRT) $(no_get WORKSPACE) $(no_get TOOL) $(no_get REF_OPACITY)" == "0 default-2 BRUSH 30" ]] \
    && pass "RESET ALL: 320 x 200, CRT off, the home workspace (Default 2), the Brush, reference 30 %" || fail "all: $NR_W x $NR_H [$(no_get CRT) $(no_get WORKSPACE) $(no_get TOOL) $(no_get REF_OPACITY)]"
screenshot "new-image-reset-all"
key Escape; wait_for 0.6 "cancel"

# --- OK applies a reset ---
ni_open; ni_click OPT:TOOL; ni_pick LINE; ni_type OPT:BRUSH_SIZE 5; key Tab; wait_for 0.3 "Tab"; ni_click OK
[[ "$(ns_get TOOL) $(ns_get BRUSH_SIZE)" == "LINE 5" ]] && pass "set up: the Line tool, size 5" || fail "setup: $(ns_get TOOL) $(ns_get BRUSH_SIZE)"
ni_open; ni_click RESET4
[[ "$(nr_marks)" == *"|START WITH"* && "$(nr_marks)" == *"|BRUSH SIZE"* ]] && pass "after RESET the rows OK will change are marked ($(nr_marks))" || fail "reset marks: [$(nr_marks)]"
ni_click OK
[[ "$(ns_get TOOL) $(ns_get BRUSH_SIZE)" == "BRUSH 1" ]] && pass "OK: back on the Brush, size 1" || fail "applied: $(ns_get TOOL) $(ns_get BRUSH_SIZE)"
assert_no_crash

draw_quit; draw_settle
rm -f "$NI_F"
info "=== NEW IMAGE: reset to defaults: done ==="
