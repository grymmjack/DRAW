#!/bin/bash
# =============================================================================
# inspector-hscroll.sh - QA test: the INSPECTOR's scroll bar for rows wider than the panel (INSPH):
#   dragged, clicked, wheel over it, Alt + wheel; it follows the cursor; gone when every row fits.
#   And the hint of an empty list stays inside of the list (it ran over the bars at its right)
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_VIEW_PANEL=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE
# INSPH xo xoMax x y w h thumbX thumbW
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/inspector-lib.sh"
info "=== INSPECTOR: rows sideways ==="
settle() { wait_for 0.6 "$1"; dk_park; dk_settle; }
bar() { XO=0; MAX=0; read -r _ XO MAX BX BY BW BH TX TW <<< "$(grep -m1 '^INSPH ' "$DK_DUMP")"; XO=${XO:-0}; MAX=${MAX:-0}; }
ok() { if (( $1 )); then pass "$2 (xo $XO of $MAX)"; else fail "$2: xo $XO of $MAX, not $1"; screenshot "inspector-hscroll-fail"; fi; }
dk_begin
key b; dk_park; dk_settle
read -r _ _ LX _ LW _ RH _ _ _ _ _ LY _ <<< "$(grep -m1 '^CODEV ' "$DK_DUMP")"; read -r RX RY <<< "$(insp_px $(( LX + LW )) "$LY")"
snap_region $(( RX + 4 )) "$RY" 60 $(( RH * 2 )) "beside-hint"; H0="$SNAP_RESULT"; screenshot "inspector-hint"
click "$CANVAS_CX" "$CANVAS_CY"; settle "a dot: a row instead of the hint"
snap_region $(( RX + 4 )) "$RY" 60 $(( RH * 2 )) "beside-row"; assert_regions_same "$H0" "$SNAP_RESULT" "the hint of the empty list does not run over what is beside the panel"
key t; settle "text tool"
read -r _ _ x y w <<< "$(grep -m1 '^TMBC 1 ' "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 6 )); settle "TEXTMODE on"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle "an ANSI layer"
key End; settle "End"; type_text "A"; settle "typed"
insp_tab "CELLS"; bar; ok "MAX > 0" "80 cells a row: a bar"
key Home; settle "Home"; key End; settle "End"; bar; ok "XO > 0" "the cursor at the row's end: the rows follow"; screenshot "inspector-hscroll-end"
key Home; settle "Home"; bar; ok "XO < 8" "Home: back"
drag $(insp_px $(( TX + TW / 2 )) $(( BY + BH / 2 ))) $(insp_px $(( BX + BW - 2 )) $(( BY + BH / 2 ))); settle "dragged"; bar; ok "XO == MAX" "dragged to the right end"; screenshot "inspector-hscroll-drag"
key Right; settle "Right"; bar; ok "XO <= 8" "the cursor moved: its cell is shown again"
click $(insp_px $(( BX + BW / 2 )) $(( BY + BH / 2 ))); settle "clicked"; bar; ok "XO > MAX / 3 && XO < MAX * 2 / 3" "a click in the middle"
A=$XO; scroll_down $(insp_px $(( BX + BW / 2 )) $(( BY + BH / 2 ))); settle "wheel on the bar"; bar; ok "XO == A + 8" "the wheel over the bar"
with_mods alt scroll_down $(insp_px $(( BX + BW / 2 )) $(( BY - 20 ))); settle "Alt + wheel"; bar; ok "XO == A + 16" "Alt + wheel on the rows"
insp_tab "HISTORY"; bar; ok "XO == 0" "another tab starts at the left"
assert_no_crash
