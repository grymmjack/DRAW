#!/bin/bash
# =============================================================================
# textmode-rebind.sh — QA test: TEXTMODE's keys are rebindable (R4-67, Rick
# 2026-12-08: "make all the textmode controls rebindable in the customize
# controls... like we have for rest of program").
#
# Each TEXTMODE key is an action (2840 + its slot) with a QUERIED bind in the
# registry: Customize Controls lists it under TEXTMODE, and a rebind (DRAW.bindings)
# moves the key the editing loop reads (TM_hot%). This test writes a DRAW.bindings:
#   2845 NEXT FG       Ctrl+Down -> Alt+N
#   2874 F-KEY SET 3   Alt+F3    -> Alt+K   (its second key, Ctrl+F3, stays)
#   2894 TYPE F1       F1        -> Shift+F1
#   1 the new keys work, the old ones do nothing
#   2 the right-click menu shows NEXT FG on Alt+N (a screenshot: no dump has the menu text)
#   3 Customize Controls lists the TEXTMODE keys (snapshot differs after FIND "TEXTMODE")
#
# Dumps: TMK fg bg | TMF set row f1 f2 | TMC col row ch fg bg flags | LPMENU-like
# DMENUR rows of the canvas menu.
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_FKEY_SET=0 TEXTMODE_FKEYS= TEXTMODE_ANSI_FG=7 TEXTMODE_ANSI_BG=0
# QA-OS: !windows   # it seeds DRAW.bindings in the test's own config folder: the adapter makes one on Linux + macOS only (DRAW reads %APPDATA% on Windows)
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: rebindable keys ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
tkey() { key "$@"; wait_for 0.35 "key $*"; dk_settle; tg_read; }
tmf() { grep -m1 '^TMF ' "$DK_DUMP" | cut -d' ' -f2-; } # set row f1 f2
tmk() { grep -m1 '^TMK ' "$DK_DUMP" | cut -d' ' -f2; } # FG index
tmc_ch() { grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4; } # the cell left of the cursor
tmc_col() { grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f2; }

if [[ -z "$QA_CONFIG_DIR" || ! -d "$QA_CONFIG_DIR" ]]; then fail "no scratch config folder (QA_CONFIG_DIR) to put a DRAW.bindings in"; exit 0; fi
printf '# DRAW binding overrides. Fields: actionId keycode requireMods forbidMods device button [wheelDir eventType [defWheelDir]]\n2845 110 4 0 1 0 0 0 0\n2874 107 4 0 1 0 0 0 0\n2894 15104 2 0 1 0 0 0 0\n' > "$QA_CONFIG_DIR/DRAW.bindings"
draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "DRAW with the rebinds"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
cv_read; click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_settle; tg_read
[[ -n "$G_SLOT" ]] && pass "a TEXTMODE layer (${G_COLS}x$G_ROWS)" || { fail "no TEXTMODE layer"; exit 0; }

# 1 NEXT FG: Alt+N, not Ctrl+Down
F0=$(tmk)
tkey ctrl+Down
[[ "$(tmk)" == "$F0" ]] && pass "Ctrl+Down (moved away): FG stays $F0" || fail "Ctrl+Down still stepped the FG: $F0 -> $(tmk)"
tkey alt+n
[[ "$(tmk)" == $(( (F0 + 1) % 16 )) ]] && pass "Alt+N: the next FG ($F0 -> $(tmk))" || fail "Alt+N: FG $F0 -> $(tmk)"
# F-key set 3: Alt+K and still Ctrl+F3, not Alt+F3
tkey alt+F3
[[ "$(tmf | cut -d' ' -f1)" == 0 ]] && pass "Alt+F3 (moved away): still set 1" || fail "Alt+F3 still picked a set: TMF $(tmf)"
tkey alt+k
[[ "$(tmf | cut -d' ' -f1)" == 2 ]] && pass "Alt+K: set 3" || fail "Alt+K: TMF $(tmf)"
tkey alt+F1; tkey ctrl+F3
[[ "$(tmf | cut -d' ' -f1)" == 2 ]] && pass "Ctrl+F3 (its second key, not moved): set 3" || fail "Ctrl+F3: TMF $(tmf)"
# TYPE F1: Shift+F1, not F1
F1C=$(tmf | cut -d' ' -f3)
C0=$(tmc_col)
tkey F1
[[ "$(tmc_col)" == "$C0" ]] && pass "F1 (moved away) types nothing" || fail "F1 still typed: TMC $(grep -m1 '^TMC ' "$DK_DUMP")"
tkey shift+F1
[[ "$(tmc_ch)" == "$F1C" ]] && pass "Shift+F1 types set 3's F1 ($F1C)" || fail "Shift+F1 typed [$(tmc_ch)] (want $F1C)"
assert_no_crash

# 2 the right-click menu shows the moved key
cv_read; right_click $(( CR_X + CR_W / 2 )) $(( CR_Y + CR_H / 2 )); wait_for 0.8 "the TEXTMODE menu"; dk_settle
screenshot "textmode-rebind-menu"
key Escape; wait_for 0.4 "menu closed"
assert_no_crash

# 3 Customize Controls: the TEXTMODE section
key Escape; wait_for 0.5 "editing ends"; dk_park
key question; wait_for 0.6 "command palette"; type_text "customize controls"; wait_for 0.4 "filtered"; key Return; wait_for 1.0 "Customize Controls"
park_mouse
snap_region 0 0 $VIEWPORT_W $VIEWPORT_H "rebind-controls-all"; ALL="$SNAP_RESULT"
type_text "textmode"; wait_for 0.6 "FIND textmode"
snap_region 0 0 $VIEWPORT_W $VIEWPORT_H "rebind-controls-tm"
screenshot "textmode-rebind-controls"
assert_regions_differ "$ALL" "$SNAP_RESULT" "FIND TEXTMODE narrows Customize Controls to the TEXTMODE keys"
key Escape; key Escape; wait_for 0.6 "closed"
assert_no_crash
assert_window_exists
rm -f "$QA_CONFIG_DIR/DRAW.bindings"
info "=== TEXTMODE: rebindable keys done ==="
