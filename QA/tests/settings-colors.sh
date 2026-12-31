#!/bin/bash
# =============================================================================
# settings-colors.sh - SETTINGS > COLORS: DRAW behind the window wears a change at once, CANCEL
# puts it back, UNDO goes a step back, FOLLOW lets a part's own color go, the color window shows
# its color live, OK keeps it for this theme.
# Dump: <dump>.settings (SETUXV COLORS ..), .clw (the color window).
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"
source "$DRAW_ROOT/QA/settings-ux-lib.sh"
info "=== Settings > COLORS ==="
su_init COLORS 14
is()  { [[ "$1" == $2 ]] && pass "$3 ($1)" || fail "$3: $1, not $2"; }
bar() { snap_region 300 2 60 8 "$1"; } # the menu bar, right of its words' start: behind the window
scale_rows() { park_mouse; wait_for 0.7 "the window takes the colors"; }
c_v() { tr -d '\r' < "$DK_DUMP.clw" 2>/dev/null | sed -n "s/^$1 \{0,1\}//p" | head -1; }
c_box() { read -r _ BX BY BW BH <<< "$(c_v "CLWB $1" | sed 's/^/x /')"; [[ -n "$BH" ]]; }
c_until() { local i; for i in $(seq 1 40); do [[ "$(c_v CLW)" == $1* ]] && return 0; sleep 0.1; done; fail "the color window: not $1"; return 1; }

dk_begin; dk_settle
bar first; A=$SNAP_RESULT
su_open
is "$(su_v HUE) $(su_v INVERT) $(su_v TH_1) $(su_v TH_9)" "0 0 THE THEME'S FOLLOWS BUTTON" "a fresh DRAW: nothing changed"
WAS9="$(su_v TC_9)"
screenshot "colors-page"

# ----- INVERT, live -----
su_show INVERT && su_click $(( BX + BW * 3 / 4 )) $(( BY + BH / 2 ))
is "$(su_v INVERT)" 1 "INVERT is on"
scale_rows; bar inverted; B=$SNAP_RESULT
assert_regions_differ "$A" "$B" "DRAW behind the window is inverted at once"
screenshot "colors-inverted"
key Escape; wait_for 1.0 "cancel"; dk_settle
bar cancelled; assert_regions_same "$A" "$SNAP_RESULT" "Esc: the first colors are back"

# ----- BUTTON ICONS: TINTED, the toolbox behind the window -----
snap_icons() { snap_region 1730 20 180 400 "$1"; }
snap_icons drawn; I0=$SNAP_RESULT
su_open; su_show ICONS && su_click $(( BX + BW * 3 / 4 )) $(( BY + BH / 2 ))
is "$(su_v ICONS)" 1 "ICONS: TINTED"
scale_rows; snap_icons tinted; assert_regions_differ "$I0" "$SNAP_RESULT" "the toolbox's pictures are tinted behind the window"
screenshot "colors-tinted"
key Escape; wait_for 1.0 "cancel"; dk_settle; park_mouse
snap_icons undrawn; assert_regions_same "$I0" "$SNAP_RESULT" "Esc: as drawn again"

# ----- a part's own color, from the color window -----
su_open
su_show TC_9 && su_click $(( BX - 14 )) $(( BY + BH / 2 ))
c_until 1; is "$(c_v CLWH)" "$(tr a-f A-F <<< "${WAS9#\#}")" "the color window has the menu bar's color"
c_box HEX && { click $(( BX + BW / 2 )) $(( BY + BH / 2 )); key ctrl+a; type_text "802040"; wait_for 0.8 "typed"; }
park_mouse; bar live; C=$SNAP_RESULT
assert_regions_differ "$A" "$C" "the menu bar wears the color while the window is open"
key Return; wait_for 0.3 "Enter"; key Return; c_until 0; wait_for 0.8 "back in SETTINGS"
su_show TC_9; su_again "$BX" "$BY"
is "$(su_v TC_9) $(su_v TH_9)" "#802040 OWN COLOR" "MENU BAR has its own color"
su_show TF_9 && su_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); scale_rows; su_show TC_9; su_again "$BX" "$BY"
is "$(su_v TC_9) $(su_v TH_9)" "$WAS9 FOLLOWS BUTTON" "FOLLOW: it follows again"
su_show COLORS_UNDO && su_click $(( BX + BW / 2 )) $(( BY + BH / 2 )); scale_rows
su_again "$BX" "$BY"; is "$(su_v TC_9)" "#802040" "UNDO: its own color again"

# ----- OK keeps it -----
park_mouse; key Return; wait_for 1.5 "OK"
cfg_has '^THEME_COLORS=[A-Z]*:MENU_BAR=802040' && pass "saved for this theme" || fail "saved: $(tr -d '\r' < "$QA_CFG" | grep '^THEME_COLORS')"
assert_no_crash
info "=== Settings > COLORS: done ==="
