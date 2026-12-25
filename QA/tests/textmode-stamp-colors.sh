#!/bin/bash
# =============================================================================
# textmode-stamp-colors.sh — QA test: TEXTMODE stamps in one colour pair (BLK-3, Rick
# 2026-12-12: "i love how we take exactly what is in the block by default - but can we have
# a recolor mode for it too? like regular brush tool ... a stamp mode: MULTI-COLOR | SINGLE
# COLOR"). CFG.TEXTMODE_STAMP_SINGLE (TEXTMODE_STAMP_COLORS=MULTI|SINGLE), TM_block_tint$,
# TM_float_place, TM_stamp_colors_watch; the panel's STAMP row (BLOCK / BLOCKS), Alt+C.
#   1. SINGLE COLOR chip: saved; a bin's stamp float shows DRAW's FG / BG, not the block's
#   2. a colour picked while it floats takes it (as a brush)
#   3. MULTI-COLOR chip: the block's own colours again; Alt+C back to SINGLE
# Dump: TMFLC fg bg (the float's first drawn cell, as placed on the grid); TMFL; TXPC.
# QA-TIMEOUT: 200
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_PANEL=TRUE TEXTMODE_PANEL_TAB=BLOCK ANTIALIAS=FALSE
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"
info "=== TEXTMODE stamps: MULTI-COLOR | SINGLE COLOR ==="

BK_DIR="/tmp/draw-qa-tmst-$$"
mkdir -p "$BK_DIR/data/DRAW"
BK_OLD_XDG_DATA="${XDG_DATA_HOME-__unset__}"
export XDG_DATA_HOME="$BK_DIR/data"
export DRAW_DATA_DIR="$BK_DIR/data/DRAW"
command -v cygpath >/dev/null && DRAW_DATA_DIR=$(cygpath -w "$DRAW_DATA_DIR")
draw_quit; draw_settle
draw_launch 15
wait_for 1.2 "DRAW up with a scratch data folder"

source "$DRAW_ROOT/QA/textmode-panel-lib.sh"
TXP_STAY=1 # (a parked pointer would take the float along)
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
flc() { dk_settle; read -r _ FC_FG FC_BG _ <<< "$(grep -m1 '^TMFLC ' "$DK_DUMP")"; }
QA_CFG="$DRAW_ROOT/QA/DRAW.qa.cfg"
saved() { tr -d '\r' < "$QA_CFG" | grep -q "^$1=$2\$" && pass "$1=$2 saved" || fail "$1: saved '$(grep "^$1=" "$QA_CFG")', want $2"; }

# the starter box (bin 1) is grey on black (7 / 0); DRAW's FG red (Ctrl+4), BG blue (Alt+1)
key ctrl+4; wait_for 0.4 "FG 4"; key alt+1; wait_for 0.4 "BG 1"; dk_settle

# --- 1. SINGLE COLOR -------------------------------------------------------------------------
txp_click BSTSINGLE
saved TEXTMODE_STAMP_COLORS SINGLE
txp_click BIN1
flc
[[ "$FC_FG $FC_BG" == "4 1" ]] && pass "SINGLE COLOR: the stamp floats in the FG / BG (4 1)" || fail "SINGLE COLOR: the float's colours '$FC_FG $FC_BG' (want 4 1)"

# --- 2. a colour picked while floating -------------------------------------------------------
key ctrl+2; wait_for 0.5 "FG 2"; flc
[[ "$FC_FG $FC_BG" == "2 1" ]] && pass "a new FG takes the floating stamp (2 1)" || fail "after Ctrl+2: '$FC_FG $FC_BG' (want 2 1)"

# --- 3. MULTI-COLOR, Alt+C -------------------------------------------------------------------
txp_click BSTMULTI
saved TEXTMODE_STAMP_COLORS MULTI
flc
[[ "$FC_FG $FC_BG" == "7 0" ]] && pass "MULTI-COLOR: the block's own colours again (7 0)" || fail "MULTI-COLOR: '$FC_FG $FC_BG' (want 7 0)"
key alt+c; wait_for 0.6 "Alt+C"; flc
[[ "$FC_FG $FC_BG" == "2 1" ]] && pass "Alt+C: SINGLE COLOR again (2 1)" || fail "Alt+C: '$FC_FG $FC_BG' (want 2 1)"
saved TEXTMODE_STAMP_COLORS SINGLE
read -r _ FL_ON FL_STAMP _ <<< "$(grep -m1 '^TMFL ' "$DK_DUMP")"
[[ "$FL_ON $FL_STAMP" == "-1 -1" ]] && pass "still stamping after the switches" || fail "TMFL '$FL_ON $FL_STAMP'"
screenshot "textmode-stamp-single"
key Escape; wait_for 0.4 "stamp off"

assert_no_crash
draw_quit
if [[ "$BK_OLD_XDG_DATA" == __unset__ ]]; then unset XDG_DATA_HOME; else export XDG_DATA_HOME="$BK_OLD_XDG_DATA"; fi
unset DRAW_DATA_DIR
rm -rf "$BK_DIR"
