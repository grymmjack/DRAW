#!/bin/bash
# =============================================================================
# textmode-panel.sh — QA test: the TEXTMODE dock panel (GUI/TEXTMODE-PANEL; Rick
# 2026-12-12: "go ahead with the textmode panel ... it can be collapsed or expanded
# as needed, just make sure it has all the accoutrements of the actual other panels
# too scale, dock, float, close button, horizontal or vertical dock, resize when
# floated, etc.").
#   1. a TEXTMODE layer: the panel shows docked; the Text bar keeps only TEXTMODE + KIND
#   2. a section's disclosure opens it, and the open set is saved
#   3. GRID > 9PX flips the 9th column; a palette chip sets FG, a right-click BG;
#      an F-key chip types its character
#   4. every section open: the wheel scrolls the panel
#   5. Scale 1x from the handle menu: its own surface, saved; a chip click still lands
#   6. floated: its corner resizes it; docked along the top it lays out in columns; from the
#      bottom row floated and docked left it still shows (Rick 2026-12-12);
#      its [x] closes it (the Text bar has its controls back); View: TEXTMODE brings it back
# Dump: TXP vis x y w h scroll contentH viewY viewH cols hover |open sections;
# TXPC i x y w h vis on dis kind code |label - its units (PSURF maps them to the viewport).
# QA-TIMEOUT: 300   # Windows (thinkpad) needs ~210 s; Linux ~65 s
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_PANEL=TRUE ANTIALIAS=FALSE
# QA-DISPLAY-SCALE: 2   (sizes as DRAW draws them at DISPLAY_SCALE 2 - a Retina Mac run pins 1 until QB64-PE #789, and skips it)
# (TEXTMODE_PANEL_OPEN / _SCALE are not pinned: --option keys are never saved, and 2. / 5. check they are)
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

DP_TEXTMODE=$(awk '$1=="CONST" && $2=="DP_TEXTMODE" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
txp_read() { dk_settle; read -r _ T_VIS T_X T_Y T_W T_H T_SC T_CH T_VY T_VH T_COLS T_HOV T_OPEN <<< "$(grep -m1 '^TXP ' "$DK_DUMP")"; T_OPEN=${T_OPEN#|}; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$DK_DUMP")"; }
vx() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
txc() { # CODE: C_X C_Y C_W C_H C_VIS C_ON C_DIS (units)
    local l; l=$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP")
    [[ -n "$l" ]] || return 1
    read -r _ _ C_X C_Y C_W C_H C_VIS C_ON C_DIS _ <<< "$l"
}
txp_click() { # CODE [right]: click the control (scrolled into view by the wheel first if needed)
    txp_read
    if ! txc "$1"; then fail "no control $1 in the panel"; return 1; fi
    local n=0 dir
    while [[ "$C_VIS" != -1 && $n -lt 30 ]]; do # below / above the view (or cut by its edge, 1): the wheel brings it in
        if (( C_Y > T_VY )); then dir=down; else dir=up; fi
        "scroll_$dir" "$(vx $(( T_X + T_W / 2 )))" "$(vy $(( T_VY + T_VH / 2 )))"; sleep 0.25; txp_read; txc "$1"; n=$(( n + 1 ))
    done
    if [[ "$C_VIS" != -1 ]]; then fail "control $1 is not in view (scroll $T_SC)"; return 1; fi
    local x y; x=$(vx $(( C_X + C_W / 2 ))); y=$(vy $(( C_Y + C_H / 2 )))
    if [[ "${2:-}" == right ]]; then right_click "$x" "$y"; else click "$x" "$y"; fi
    wait_for 0.6 "click $1"; dk_park; dk_settle
}
tm_ids() { awk '$1=="TMBC" {print $2}' "$DK_DUMP" | sort -n | tr '\n' ' '; }
tmk() { grep -m1 '^TMK ' "$DK_DUMP" | cut -d' ' -f2-; }      # fg bg
tmb_nine() { grep -m1 '^TMB ' "$DK_DUMP" | cut -d' ' -f7; }
tmc_ch() { grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4; }
tmf_f1() { grep -m1 '^TMF ' "$DK_DUMP" | cut -d' ' -f4; }
pcmd() { dk_park; key question; wait_for 1.0 "command palette"; type_text "$1"; wait_for 0.6 "filtered"; key Return; wait_for 1.0 "$1"; dk_park; dk_settle; }
pick_scale() { # VALUE: the handle menu's Scale row (20 Auto, 20+k = kx)
    local ry rh
    dk_settle
    if ! dk_grab_point textmode; then fail "textmode has no handle"; return 1; fi
    right_click "$GX" "$GY"; wait_for 0.6 "the handle menu"; dk_settle
    read -r _ MO MP _ MX _ <<< "$(grep -m1 '^DMENU ' "$DK_DUMP")"
    if [[ "$MO" != -1 || "$MP" != "$DP_TEXTMODE" ]]; then fail "no handle menu (open '$MO' panel '$MP')"; key Escape; return 1; fi
    read -r ry rh _ <<< "$(awk -v v="$1" '$1=="DMENUR" && $3==v {print $4" "$5; exit}' "$DK_DUMP")"
    if [[ -z "$ry" ]]; then fail "no Scale row $1 in its menu"; key Escape; return 1; fi
    click $(( MX + 12 )) $(( ry + rh / 2 )); wait_for 0.8 "scale row $1"; dk_park; dk_settle
}
sec_open() { # NAME: open the section unless it is open
    txp_read
    [[ ",$T_OPEN," == *",$1,"* ]] && return 0
    txp_click "SEC:$1"
}

info "=== TEXTMODE panel ==="
dk_begin
txp_read
(( T_VIS == 0 )) && pass "no TEXTMODE layer, no Text tool: no panel" || fail "the panel shows with nothing TEXTMODE (vis $T_VIS)"

# --- 1. a TEXTMODE layer --------------------------------------------------------------------
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
dk_p textbar; TB_H0=$P_H
l=$(grep -m1 '^TMBC 1 ' "$DK_DUMP"); read -r _ _ bx by bw <<< "$l"
[[ -n "$l" ]] && { click $(( bx + bw / 2 )) $(( by + 6 )); wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; } || fail "no TEXTMODE toggle on the Text bar"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_park; dk_settle
grep -q '^TMG ' "$DK_DUMP" && pass "a TEXTMODE layer is being edited" || { fail "no TEXTMODE layer"; exit 0; }
txp_read
(( T_VIS != 0 && T_W > 0 )) && pass "the panel shows (${T_W}x$T_H at $T_X,$T_Y)" || fail "no panel (TXP '$T_VIS')"
dk_docked textmode && pass "docked (slot $P_SLOT)" || fail "not docked [$(grep -m1 '^P textmode ' "$DK_DUMP")]"
dk_p textmode
(( P_TW == 0 && P_HH > 0 && P_HY == P_Y )) && pass "its own title bar ($P_HH px)" || fail "title bar: handle h $P_HH y $P_HY vs $P_Y, tab w $P_TW"
[[ "$(tm_ids)" == "1 2 " ]] && pass "the Text bar keeps only TEXTMODE + KIND" || fail "the Text bar's TEXTMODE controls: $(tm_ids)"
# Rick 2026-12-12 ("clicking textmode in the text bar does nothing? aside from show a blank
# row"): the dock measured the bar with every TEXTMODE control while it drew only two - a
# blank row. Slimmed, it is no taller than with TEXTMODE off.
dk_p textbar
(( P_H > 0 && P_H <= TB_H0 )) && pass "the slim Text bar has no blank row (${P_H} px; ${TB_H0} px with TEXTMODE off)" || fail "the Text bar grew from $TB_H0 to $P_H px with TEXTMODE on (a blank row?)"
screenshot "textmode-panel"

# --- 2. a section -------------------------------------------------------------------------------
txp_read; OPEN0=$T_OPEN
[[ ",$T_OPEN," != *",GRID,"* ]] || fail "GRID open to start ($T_OPEN)"
txp_click "SEC:GRID"; txp_read
[[ ",$T_OPEN," == *",GRID,"* ]] && pass "GRID's disclosure opens it ($OPEN0 -> $T_OPEN)" || fail "GRID: open '$T_OPEN'"
grep -q '^TEXTMODE_PANEL_OPEN=.*GRID' "$QA_CFG" && pass "the open sections are saved" || fail "saved '$(grep '^TEXTMODE_PANEL_OPEN' "$QA_CFG")'"

# --- 3. the controls ----------------------------------------------------------------------------
N0=$(tmb_nine)
txp_click NINE
[[ "$(tmb_nine)" != "$N0" ]] && pass "9PX flips the 9th column ($N0 -> $(tmb_nine))" || fail "9PX: nine stays $N0"
txp_click NINE
sec_open COLORS
txp_click PAL4
[[ "$(tmk | cut -d' ' -f1)" == 4 ]] && pass "a palette chip: FG = 4" || fail "PAL4: TMK $(tmk)"
txp_click PAL1 right
[[ "$(tmk | cut -d' ' -f2)" == 1 ]] && pass "a right-click: BG = 1" || fail "PAL1 right: TMK $(tmk)"
txc PAL4 && (( C_ON & 1 )) && pass "the chip marks FG" || fail "PAL4 not marked (on '$C_ON')"
sec_open KEYS
F1=$(tmf_f1)
txp_click FKEY1
[[ "$(tmc_ch)" == "$F1" ]] && pass "F1's chip types its character ($F1)" || fail "FKEY1 typed $(tmc_ch) (F1 = $F1)"
screenshot "textmode-panel-controls"
assert_no_crash

# --- 4. the wheel -------------------------------------------------------------------------------
for s in GRID COLORS KEYS BLOCK TAKE FILE; do sec_open "$s"; done
txp_read
info "every section open: content $T_CH units in a $T_VH view, $T_COLS column(s)"
if (( T_CH > T_VH )); then
    scroll_down "$(vx $(( T_X + T_W / 2 )))" "$(vy $(( T_VY + T_VH / 2 )))"; wait_for 0.4 "wheel down"; txp_read
    (( T_SC > 0 )) && pass "the wheel scrolls the panel ($T_SC)" || fail "wheel: scroll $T_SC"
    SC1=$T_SC
    scroll_up "$(vx $(( T_X + T_W / 2 )))" "$(vy $(( T_VY + T_VH / 2 )))"; wait_for 0.4 "wheel up"; txp_read
    (( T_SC < SC1 )) && pass "and back ($SC1 -> $T_SC)" || fail "wheel up: scroll $SC1 -> $T_SC"
else
    info "everything fits: no scroll to check"
fi
screenshot "textmode-panel-all"

# --- 5. Scale 1x -------------------------------------------------------------------------------
dk_p textmode; HH0=$P_HH
pick_scale 21
surf "$DP_TEXTMODE"
[[ "$S_ON" == -1 && "$S_K" == 1 ]] && pass "Scale 1x: its own surface (${S_UW}x$S_UH units in ${S_VW}x$S_VH px)" || fail "Scale 1x: PSURF '$(grep "^PSURF $DP_TEXTMODE " "$DK_DUMP")'"
grep -q '^TEXTMODE_PANEL_SCALE=1\b' "$QA_CFG" && pass "TEXTMODE_PANEL_SCALE=1 saved" || fail "saved '$(grep '^TEXTMODE_PANEL_SCALE' "$QA_CFG")'"
dk_p textmode
(( P_HH < HH0 )) && pass "its title bar scales with it ($HH0 -> $P_HH px)" || fail "title bar $HH0 -> $P_HH px"
txp_read
txp_click PAL2
[[ "$(tmk | cut -d' ' -f1)" == 2 ]] && pass "at 1x a chip click lands (FG = 2)" || fail "at 1x: TMK $(tmk)"
screenshot "textmode-panel-1x"
pick_scale 20

# --- 6. float, resize, top row, [x], View ------------------------------------------------------
dk_move_expect textmode float
txp_read
(( T_VIS != 0 )) && pass "floating, it still shows" || fail "floating: vis $T_VIS"
dk_p textmode; W0=$P_FW; H0=$P_FH
cx=$(( P_FX + P_FW - 2 )); cy=$(( P_FY + P_FH - 2 ))
dk_drag "$cx" "$cy" $(( cx - 60 )) $(( cy - 60 )); dk_park; dk_settle; dk_p textmode
(( P_FW < W0 && P_FH < H0 )) && pass "its corner resizes it (${W0}x$H0 -> ${P_FW}x$P_FH)" || fail "corner drag: ${W0}x$H0 -> ${P_FW}x$P_FH"
txp_read
(( T_CH > T_VH )) && pass "smaller than its content: it scrolls ($T_CH in $T_VH)" || info "content $T_CH in $T_VH"
screenshot "textmode-panel-float"

dk_move_expect textmode band-top
txp_read
(( T_COLS > 1 )) && pass "docked along the top: $T_COLS columns (${T_W}x$T_H)" || fail "along the top: $T_COLS column(s), ${T_W}x$T_H"
screenshot "textmode-panel-row"

# Rick 2026-12-12: "docked the textmode panel to the bottom, then dragged it up, and chose
# dock to left side and it disappeared" - the row's width went with it into an 807 px column,
# which the layout hid whole
dk_move_expect textmode band-bottom
dk_move_expect textmode float
dk_p textmode; info "floated from the bottom row: ${P_FW}x$P_FH"
dk_move_expect textmode edge-left
txp_read; dk_p textmode
(( P_LIVE != 0 && T_VIS != 0 && P_W > 0 )) && pass "from the bottom row to the left edge: it shows (${P_W}x$P_H)" || fail "left edge: live $P_LIVE vis $T_VIS w $P_W [$(grep -m1 '^P textmode ' "$DK_DUMP")]"
(( T_COLS <= 2 )) && pass "a side column: at most two section columns ($T_COLS)" || fail "side column: $T_COLS section columns, ${P_W} px"
screenshot "textmode-panel-left"

dk_move_expect textmode float
dk_p textmode
click $(( P_FX + P_FW - 6 )) $(( P_FY + 3 )); wait_for 0.8 "close"; dk_park; dk_settle
txp_read
(( T_VIS == 0 )) && pass "its [x] closes it" || fail "the [x] did not close it (vis $T_VIS)"
grep -q '^TEXTMODE_PANEL=FALSE' "$QA_CFG" && pass "TEXTMODE_PANEL=FALSE saved" || fail "saved '$(grep '^TEXTMODE_PANEL=' "$QA_CFG")'"
ids=$(tm_ids)
[[ "$ids" != "1 2 " && -n "$ids" ]] && pass "the Text bar has its TEXTMODE controls back ($ids)" || fail "the Text bar: $ids"
key Escape; wait_for 0.5 "editing ended (? types into the grid while editing)"; dk_park; dk_settle
pcmd "View: TEXTMODE"
txp_read
dk_p textmode
(( T_VIS != 0 )) && dk_floating textmode && pass "View: TEXTMODE brings it back, floating where it was" || fail "View: TEXTMODE: vis $T_VIS fl $P_FL"
dk_check "the end"
assert_no_crash
