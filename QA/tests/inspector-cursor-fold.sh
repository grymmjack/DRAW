#!/bin/bash
# =============================================================================
# inspector-cursor-fold.sh - QA test: the INSPECTOR beside a TEXTMODE layer being edited: its facts
#   and lit codes follow the cursor moved with the keyboard; the divider (INSPD) folds the facts
#   away and brings them back, remembered after a restart
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt CODE_VIEW_PANEL=TRUE TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/inspector-lib.sh"
info "=== INSPECTOR: the cursor, the divider ==="
is() { [[ "$1" == $2 ]] && pass "$3: ${1:0:90}" || { fail "$3: '$1', wanted '$2'"; screenshot "inspector-fold-fail"; }; }
settle() { wait_for 0.6 "$1"; dk_park; dk_settle; }
fold() { local x y w h; read -r _ x y w h <<< "$(grep -m1 '^INSPD ' "$DK_DUMP")"; [[ -n "$h" ]] || { fail "no divider"; return; }; click $(insp_px $(( x + w / 2 )) $(( y + h / 2 ))); settle "the divider"; }
fw() { grep -m1 '^INSP ' "$DK_DUMP" | cut -d' ' -f9; }
lw() { grep -m1 '^INSPD ' "$DK_DUMP" | cut -d' ' -f2; }
dk_begin
key t; settle "text tool"
read -r _ _ x y w <<< "$(grep -m1 '^TMBC 1 ' "$DK_DUMP")"; click $(( x + w / 2 )) $(( y + 6 )); settle "TEXTMODE on"
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle "an ANSI layer"
is "$(insp_kind)" TEXTMODE "the layer"; is "$(insp_fact CELL)" "0, 0" "the cell clicked"
type_text "AB"; settle "typed AB"; is "$(insp_fact CELL)" "2, 0" "typing moves it along"
key Left; settle "left"; is "$(insp_fact CELL)" "1, 0" "the arrow key: the cell"; is "$(insp_fact CHARACTER)" "66 (*42)" "... its character"
key Left; settle "left"; is "$(insp_fact CELL) $(insp_fact CHARACTER)" "0, 0 65 (*41)" "one more"
key Down; key Down; settle "down"; is "$(insp_fact CELL)" "0, 2" "down twice"
insp_tab "ANSI CODES"; key Up; key Up; settle "up"; is "$(insp_fact CELL)" "0, 0" "on the other tab too"
screenshot "inspector-cursor"
W=$(fw); (( W > 60 )) && pass "the facts show ($W wide)" || fail "no facts: $W"
X=$(lw); fold; is "$(fw)" 0 "the divider folds them away"; (( $(lw) < X )) && pass "the rows have their room" || fail "divider at $(lw), was $X"; screenshot "inspector-folded"
is "$(grep -m1 '^INSPECTOR_FACTS=' "$QA_CFG" | cut -d= -f2 | tr -d '[:space:]')" FALSE "remembered"
key Right; settle "right"; is "$(insp_fact CELL)" "1, 0" "the cursor is still followed"
fold; is "$(fw)" "$W" "and brings them back"
assert_no_crash
