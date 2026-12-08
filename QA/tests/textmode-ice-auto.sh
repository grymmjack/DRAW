#!/bin/bash
# =============================================================================
# textmode-ice-auto.sh — QA test: a bright BG turns iCE colours on (R4-35,
# Rick 2026-12-07: "when i choose a high intensity background, and ice color
# is off, it should automatically be turned on").
#
#   1 an ANSI layer, iCE off; Alt+4: red BG - iCE stays off
#   2 Alt+4 again: bright red - iCE turns on
#   3 ICE COLOR off by hand: it stays off (the BG did not change)
#   4 Ctrl+Right (next BG, 13): a bright BG chosen again - on again
#   5 Alt+1: blue - nothing changes
#
# Dump: TMB on kind canvas font ice ...; TMK fg bg; TMBC id x y w.
# QA-TIMEOUT: 90
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: a bright BG turns iCE on ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tm_read() { read -r _ TM_ON TM_KIND _ _ TM_ICE _ <<< "$(grep -m1 '^TMB ' "$DK_DUMP")"; read -r _ K_FG K_BG _ <<< "$(grep -m1 '^TMK ' "$DK_DUMP")"; }
tkey() { key "$@"; wait_for 0.35 "key $*"; dk_park; dk_settle; tm_read; }

dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "an ANSI layer"; dk_park; dk_settle; tm_read
[[ "$TM_KIND $TM_ICE" == "1 0" ]] && pass "an ANSI layer, iCE off" || fail "start: kind $TM_KIND ice $TM_ICE"

tkey alt+4
[[ "$K_BG $TM_ICE" == "4 0" ]] && pass "Alt+4: red BG, iCE stays off" || fail "alt+4: BG $K_BG ice $TM_ICE"
tkey alt+4
[[ "$K_BG $TM_ICE" == "12 -1" ]] && pass "Alt+4 again: bright red - iCE turned on" || fail "alt+4 x2: BG $K_BG ice $TM_ICE"
screenshot "ice-auto-on"

tm_ctl 7 && { click "$CX" "$CY"; wait_for 0.5 "ICE COLOR off"; dk_park; dk_settle; tm_read; }
[[ "$K_BG $TM_ICE" == "12 0" ]] && pass "ICE COLOR off by hand stays off (BG still bright red)" || fail "ice off by hand: BG $K_BG ice $TM_ICE"
tkey ctrl+Right
(( K_BG >= 8 )) && [[ "$TM_ICE" == -1 ]] && pass "Ctrl+Right: another bright BG ($K_BG) - iCE on again" || fail "ctrl+right: BG $K_BG ice $TM_ICE"
tm_ctl 7 && { click "$CX" "$CY"; wait_for 0.5 "ICE COLOR off"; dk_park; dk_settle; tm_read; }
tkey alt+1
[[ "$K_BG $TM_ICE" == "1 0" ]] && pass "Alt+1: blue (not bright) - iCE left off" || fail "alt+1: BG $K_BG ice $TM_ICE"
tkey Escape
assert_no_crash
assert_window_exists
info "=== TEXTMODE iCE auto done ==="
