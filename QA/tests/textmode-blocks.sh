#!/bin/bash
# =============================================================================
# textmode-blocks.sh — QA test: TEXTMODE blocks in bins (BLK, Rick 2026-12-12:
# "can we support having TEXTMODE snippets/blocks in our bins? ... TEXTMODE panel
# BLOCKS section, matching kind only, automatic"). TOOLS/TEXTMODE-BLOCKS (TMBK_),
# GUI/TEXTMODE-PANEL's BLOCKS section.
#   1. an ANSI layer: the BLOCKS section shows the ANSI starter set (seeded once)
#   2. a bin clicked = its block as a stamp; a click on the grid stamps it there
#   3. + ADD keeps the marked block in a new bin, written to the set's file
#   4. a bin's right-click menu: DELETE, then UNDO DELETE
#   5. a PETSCII layer: the PETSCII set instead (matching kind only)
# Dump: TMBK kind n binW binH |set; TMBKB i w h len; TXPC ... code; TMFL; TMFLB n (non-blank cells under the float); TMR row |cells.
# Sets go to a scratch data folder (DRAW_DATA_DIR).
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_OPEN=BLOCKS ANTIALIAS=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== TEXTMODE blocks in bins ==="

BK_DIR="/tmp/draw-qa-tmbk-$$"
mkdir -p "$BK_DIR/data/DRAW"
BK_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$BK_DIR/data"
export DRAW_DATA_DIR="$BK_DIR/data/DRAW"
command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"

DP_TEXTMODE=$(awk '$1=="CONST" && $2=="DP_TEXTMODE" {print $4; exit}' "$DRAW_ROOT/GUI/DOCK.BI")
txp_read() { dk_settle; read -r _ T_VIS T_X T_Y T_W T_H T_SC T_CH T_VY T_VH T_COLS T_HOV T_OPEN <<< "$(grep -m1 '^TXP ' "$DK_DUMP")"; }
surf() { read -r _ _ S_ON S_K S_VX S_VY S_VW S_VH S_UW S_UH S_RDY <<< "$(grep "^PSURF $1 " "$DK_DUMP")"; }
vx() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UW" -gt 0 ]]; then echo $(( S_VX + ($1 - S_VX) * S_VW / S_UW )); else echo "$1"; fi; }
vy() { surf "$DP_TEXTMODE"; if [[ "$S_ON" == -1 && "$S_UH" -gt 0 ]]; then echo $(( S_VY + ($1 - S_VY) * S_VH / S_UH )); else echo "$1"; fi; }
txc() { local l; l=$(awk -v c="$1" '$1=="TXPC" && $11==c {print; exit}' "$DK_DUMP"); [[ -n "$l" ]] || return 1; read -r _ _ C_X C_Y C_W C_H C_VIS C_ON C_DIS _ <<< "$l"; }
txp_at() { # CODE -> PX PY (scrolled into view)
    txp_read; txc "$1" || return 1
    local n=0 dir
    while [[ "$C_VIS" != -1 && $n -lt 30 ]]; do
        if (( C_Y > T_VY )); then dir=down; else dir=up; fi
        "scroll_$dir" "$(vx $(( T_X + T_W / 2 )))" "$(vy $(( T_VY + T_VH / 2 )))"; sleep 0.25; txp_read; txc "$1"; n=$(( n + 1 ))
    done
    [[ "$C_VIS" == -1 ]] || return 1
    PX=$(vx $(( C_X + C_W / 2 ))); PY=$(vy $(( C_Y + C_H / 2 )))
}
txp_click() { # CODE [right]
    if ! txp_at "$1"; then fail "no control $1 in view"; return 1; fi
    if [[ "${2:-}" == right ]]; then right_click "$PX" "$PY"; else click "$PX" "$PY"; fi
    wait_for 0.6 "click $1"; dk_settle
}
bk() { read -r _ BK_KIND BK_N _ _ BK_SET <<< "$(grep -m1 '^TMBK ' "$DK_DUMP")"; BK_SET=${BK_SET#|}; }
menu_pick() { # VALUE: a row of the open dock menu
    local ry rh
    read -r _ MO _ _ MX _ <<< "$(grep -m1 '^DMENU ' "$DK_DUMP")"
    if [[ "$MO" != -1 ]]; then fail "no menu open"; return 1; fi
    read -r ry rh _ <<< "$(awk -v v="$1" '$1=="DMENUR" && $3==v {print $4" "$5; exit}' "$DK_DUMP")"
    if [[ -z "$ry" ]]; then fail "no menu row $1"; key Escape; return 1; fi
    click $(( MX + 12 )) $(( ry + rh / 2 )); wait_for 0.6 "menu row $1"; dk_park; dk_settle
}
hashes() { grep '^TMR ' "$DK_DUMP" | sed 's/.*|//' | tr -cd '#' | wc -c; }

dk_begin
# --- 1. an ANSI layer ----------------------------------------------------------------------
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
l=$(grep -m1 '^TMBC 1 ' "$DK_DUMP"); read -r _ _ bx by bw <<< "$l"
[[ -n "$l" ]] && { click $(( bx + bw / 2 )) $(( by + 6 )); wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; } || fail "no TEXTMODE toggle on the Text bar"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_park; dk_settle
read -r _ _ TG_COLS TG_ROWS _ _ TG_KIND _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
[[ "$TG_KIND" == 1 ]] && pass "an ANSI layer is being edited" || { fail "no ANSI layer (TMG kind '$TG_KIND')"; exit 0; }
bk
[[ "$BK_KIND" == 1 && "$BK_SET" == STARTER && "$BK_N" -ge 10 ]] && pass "BLOCKS: the ANSI starter set ($BK_N blocks)" || fail "TMBK kind '$BK_KIND' n '$BK_N' set '$BK_SET'"
[[ -f "$BK_DIR/data/DRAW/TEXTMODE-BLOCKS/ANSI/STARTER.tmbk" ]] && pass "seeded into the data folder" || fail "no ANSI/STARTER.tmbk in $BK_DIR/data/DRAW/TEXTMODE-BLOCKS"
txc BIN1 && pass "bin 1 is in the panel (${C_W}x$C_H)" || fail "no BIN1 control"
screenshot "textmode-blocks-ansi"

# --- 2. a bin = a stamp ---------------------------------------------------------------------
H0=$(hashes)
txp_click BIN1
read -r _ FL_ON FL_STAMP _ <<< "$(grep -m1 '^TMFL ' "$DK_DUMP")"
[[ "$FL_ON" == -1 && "$FL_STAMP" == -1 ]] && pass "bin 1 clicked: its block floats as a stamp" || fail "TMFL '$FL_ON $FL_STAMP' (want -1 -1: TRUE)"
click $(( CR_X + 60 )) $(( CR_Y + 40 )); wait_for 0.6 "stamp" # (well inside the 80 x 25 page); dk_park; dk_settle
key Return; wait_for 0.5 "done"; dk_settle
sel_none() { local st; st=$(awk '$1=="TMSEL" {print $2; exit}' "$DK_DUMP"); [[ "$st" == 0 ]] && pass "$1: no block stays marked" || fail "$1: a block stays marked (TMSEL state '$st')"; }
sel_none "Enter after stamping with the mouse"
H1=$(hashes)
(( H1 > H0 )) && pass "a click stamped the box onto the grid (box cells $H0 -> $H1)" || fail "no box cells stamped ($H0 -> $H1)"

# --- 2b. picking another bin while stamping (BLK-2, Rick 2026-12-12: "the click to select the
# new one draws on the canvas on the leftmost edge"): the stamp float followed the pointer under
# a panel docked over the grid's edge, and picking a bin put it down there (TM_float_up ->
# TM_float_drop). Now: no follow where the canvas does not show; the float is replaced, not
# stamped. TMFLB = the non-blank cells under the float (the grid as stamped so far).
flb() { dk_settle; awk '$1=="TMFLB" {print $2; exit}' "$DK_DUMP"; }
fl_at() { dk_settle; awk '$1=="TMFL" {print $5","$6; exit}' "$DK_DUMP"; }
txp_at BIN2 || fail "no BIN2 control in view"; B2X=$PX; B2Y=$PY
txp_click BIN1
click $(( CR_X + 60 )) $(( CR_Y + 40 )); wait_for 0.6 "stamp"
N1=$(flb); A1=$(fl_at)
hover "$B2X" "$B2Y"; wait_for 0.3 "onto the panel"; hover $(( B2X + 1 )) "$B2Y"; wait_for 0.5 "rest on bin 2"
A2=$(fl_at)
[[ -n "$A1" && "$A1" == "$A2" ]] && pass "the stamp float stays put while the pointer is on the panel ($A1)" || fail "the stamp float followed the pointer onto the panel ($A1 -> $A2)"
click "$B2X" "$B2Y"; wait_for 0.6 "pick bin 2"
N2=$(flb)
[[ -n "$N1" && "$N1" == "$N2" ]] && pass "picking bin 2 while stamping stamps nothing more (cells under the float: $N1 -> $N2)" || fail "picking bin 2 stamped the old block (cells under the float: $N1 -> $N2)"
key Escape; wait_for 0.4 "put bin 2 down"; dk_settle
sel_none "Esc ends the stamp (Rick: \"it maintains the selection block\")"
# --- 2d. a stamp put down with Space, then Enter: done, nothing marked
txp_click BIN1
key space; wait_for 0.4 "Space stamps"; key Return; wait_for 0.5 "done"; dk_settle
sel_none "Space, then Enter"
# --- 2e. a stamp loaded, then another control: nothing stamped (Rick 2026-12-12: "if i have a stamp
# loaded and i click any other button ... it seems like it's stamping" - "i clicked 9px on the
# textmode panel and it stamped it down"). Each path dropped the float, which left its cells. Now a
# stamp float comes off the grid; a grid change (9PX) keeps it loaded.
fl_on() { dk_settle; awk '$1=="TMFL" {print $2" "$3; exit}' "$DK_DUMP"; }
stamp_wait() { txp_click BIN1; hover $(( CR_X + 200 )) $(( CR_Y + 150 )); wait_for 0.3 "over the grid"; hover $(( CR_X + 201 )) $(( CR_Y + 150 )); wait_for 0.4 "the stamp waits"; }
txp_click "SEC:GRID"
stamp_wait
NB=$(flb)
txp_click NINE; wait_for 0.6 "9PX"
F9=$(fl_on); NA=$(flb)
[[ "$F9" == "-1 -1" ]] && pass "9PX: the stamp stays loaded" || fail "9PX: TMFL '$F9' (want -1 -1)"
[[ -n "$NB" && "$NA" == "$NB" ]] && pass "9PX stamps nothing (cells under the float: $NB -> $NA)" || fail "9PX stamped the block (cells under the float: $NB -> $NA)"
txp_click NINE; wait_for 0.6 "9PX off"
key Escape; wait_for 0.4 "stamp off"; dk_settle
read -r TBX TBY TBW TBH <<< "$(awk '$1=="BTN" && $2=="toolbox" && $6=="zoom" {print $7" "$8" "$9" "$10; exit}' "$DK_DUMP")"
if [[ -n "$TBX" ]]; then
    stamp_wait
    click $(( TBX + TBW / 2 )) $(( TBY + TBH / 2 )); wait_for 0.6 "the Zoom tool (the TEXTMODE session ends)"
    key t; wait_for 0.6 "text tool"; dk_park
    click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "edit the layer again"; dk_park; dk_settle
    stamp_wait
    NT=$(flb)
    [[ "$NT" == "$NB" ]] && pass "a toolbox button with a stamp loaded stamps nothing ($NB -> $NT)" || fail "a toolbox button stamped the block (cells under a new float: $NB -> $NT)"
    key Escape; wait_for 0.4 "stamp off"; dk_settle
else
    fail "no zoom button in the toolbox dump"
fi

# --- 2c. the float keeps up with a pointer that never rests (Rick 2026-12-12, after BLK-2: "it's
# very slow when i'm pasting now"): 2b's gate wanted the pointer exactly where the last render saw
# it, so while the mouse moved the float stood still and caught up only when it stopped. The
# pointer sweeps right non-stop; the float's column is read while it is still moving.
# (raw_seq: one batch through the driver, every OS - a direct xdotool call failed
# qa-no-os-tools-in-tests and skipped mac / Windows)
txp_click BIN1
SY=$(( CR_Y + 100 ))
hover $(( CR_X + 20 )) "$SY"; wait_for 0.5 "rest at the left"
C0=$(fl_at); C0=${C0%%,*}
read -r AX0 AY0 <<< "$(adapter_to_screen $(( CR_X + 20 )) "$SY")"
read -r AX1 _ <<< "$(adapter_to_screen $(( CR_X + 620 )) "$SY")"
SWP=(); for (( ax = AX0; ax <= AX1; ax += 2 )); do SWP+=(move "$ax" "$AY0" sleep 4); done
raw_seq "${SWP[@]}" &  # one batch: the pointer never rests a whole frame
SWEEP=$!
# read the float's column WHILE the sweep still runs - not after a fixed 1.2 s: the
# drivers move at their own pace ([Windows] 11 -> 14 at 1.2 s was a slow pointer
# the float kept up with, thinkpad 2026-12-16), and once the sweep ends the float
# may catch up anyway (the bug)
CM=""
while kill -0 "$SWEEP" 2>/dev/null; do
    CM=$(awk '$1=="TMFL" {print $5; exit}' "$DK_DUMP")
    [[ -n "$C0" && -n "$CM" ]] && (( CM > C0 + 4 )) && break
    sleep 0.1
done
wait "$SWEEP"
[[ -n "$C0" && -n "$CM" ]] && (( CM > C0 + 4 )) && pass "the stamp float follows a moving pointer (column $C0 -> $CM mid-sweep)" || fail "the stamp float lags a moving pointer (column $C0 -> ${CM:-?} mid-sweep)"
    key Escape; wait_for 0.4 "put it down"; dk_settle
H1=$(hashes)

# --- 3. + ADD -------------------------------------------------------------------------------
bk; N0=$BK_N
key ctrl+a; wait_for 0.5 "select all"; dk_settle
txp_click BADD
bk
(( BK_N == N0 + 1 )) && pass "+ ADD: a new bin ($N0 -> $BK_N)" || fail "+ ADD: $N0 -> $BK_N"
read -r _ _ BW BH _ <<< "$(awk -v n="$BK_N" '$1=="TMBKB" && $2==n {print; exit}' "$DK_DUMP")"
[[ "$BW" == "$TG_COLS" && "$BH" == "$TG_ROWS" ]] && pass "it holds the marked block (${BW}x$BH cells)" || fail "bin $BK_N is ${BW}x$BH (want ${TG_COLS}x$TG_ROWS)"
SZ=$(qa_fsize "$BK_DIR/data/DRAW/TEXTMODE-BLOCKS/ANSI/STARTER.tmbk" 2>/dev/null)
(( SZ > TG_COLS * TG_ROWS * 4 )) && pass "written to the set's file ($SZ bytes)" || fail "the set's file is $SZ bytes"
key Escape; wait_for 0.4 "deselect"; dk_settle

# --- 4. delete + undo -----------------------------------------------------------------------
bk; N0=$BK_N
txp_click "BIN$N0" right
menu_pick 4 # TMBK_M_DELETE
bk
(( BK_N == N0 - 1 )) && pass "right-click > DELETE removes the bin ($N0 -> $BK_N)" || fail "DELETE: $N0 -> $BK_N"
txp_click BIN1 right
menu_pick 5 # TMBK_M_UNDO
bk
(( BK_N == N0 )) && pass "right-click > UNDO DELETE puts it back ($BK_N)" || fail "UNDO DELETE: $BK_N (want $N0)"

# --- 5. matching kind only ------------------------------------------------------------------
txp_click KIND2
wait_for 0.8 "PETSCII"; dk_settle
read -r _ _ _ _ _ _ TG_KIND _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"
bk
if [[ "$TG_KIND" == 2 ]]; then
    [[ "$BK_KIND" == 2 && "$BK_SET" == STARTER ]] && pass "a PETSCII layer: the PETSCII set ($BK_N blocks)" || fail "PETSCII layer: TMBK kind '$BK_KIND' set '$BK_SET'"
    screenshot "textmode-blocks-petscii"
else
    fail "KIND PETSCII did not make the layer PETSCII (TMG kind '$TG_KIND')"
fi

assert_no_crash
draw_quit
if [[ "$BK_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$BK_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$BK_DIR"
