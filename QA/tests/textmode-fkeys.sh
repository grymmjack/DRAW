#!/bin/bash
# =============================================================================
# textmode-fkeys.sh — QA test: the F-key character sets (R4-48, Rick
# 2026-12-08: "map function keys for character sets like icy draw: put this
# in it's own dialog (FKEYS...) ... with RESET to defaults ... to switch
# character sets you use ALT+F1-F12 .. we only need 12 sets").
#
#   1 Alt+F3 / Ctrl+F12 / Alt+F1 pick sets 3 / 12 / 1 (what F1 types follows)
#   2 [FKEYS...]: the window on the set in use; SET 2; pick F3, click "A"
#     (F4 picked next), Del empties F4, CODE 66 typed puts B on F4, 300 is refused,
#     EMPTY THE KEY; PgDn / PgUp step the sets; OK: F1-F12 type that set, F3 types A
#   3 the dialog again, a change, Esc: nothing changes
#   4 THIS SET puts back only the set shown, ALL 12 SETS every one; RESET + OK: the defaults back (F3 types the set's own character)
#   5 ALTERNATE FKEYS (TEXTMODE_ALT_FKEYS): Ctrl+Alt+Shift+Fn picks a set, Alt / Ctrl+Fn don't
#
# Dumps: TMF set row f1 f2 | TMC col row ch fg bg flags | <dump>.fkeys:
# FKD open result set sel, FKS c1..c12, FKC name x y w h, FKG x y cw ch cols rows.
# QA-TIMEOUT: 220
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_FKEY_SET=5 TEXTMODE_FKEYS=
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: F-key character sets ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
tkey() { key "$@"; wait_for 0.35 "key $*"; dk_settle; tg_read; }
tmf() { grep -m1 '^TMF ' "$DK_DUMP" | cut -d' ' -f2-; } # set row f1 f2
tmc_ch() { grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f4; } # the cell left of the cursor
FK_F="$DK_DUMP.fkeys"
fk_ctl() { local l x y w h; l=$(grep -m1 "^FKC $1 " "$FK_F" 2>/dev/null) || { fail "FKEYS: no control $1"; return 1; }; read -r _ _ x y w h <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + h / 2 )); }
fk_click() { fk_ctl "$1" || return 1; click "$CX" "$CY"; wait_for 0.4 "click $1"; }
fk_char() { # CODE: click it in the grid
    local x y cw ch cols; read -r _ x y cw ch cols _ <<< "$(grep -m1 '^FKG ' "$FK_F")"
    click $(( x + ($1 % cols) * cw + cw / 2 )) $(( y + ($1 / cols) * ch + ch / 2 )); wait_for 0.4 "character $1"
}
fkd() { grep -m1 '^FKD ' "$FK_F" 2>/dev/null | cut -d' ' -f2-; } # open result set sel
fks() { grep -m1 '^FKS ' "$FK_F" 2>/dev/null | cut -d' ' -f2-; }

dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
cv_read; click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_settle; tg_read
[[ -n "$G_SLOT" ]] && pass "a TEXTMODE layer (${G_COLS}x$G_ROWS)" || { fail "no TEXTMODE layer"; exit 0; }
[[ "$(tmf | cut -d' ' -f1,3)" == "5 176" ]] && pass "set 6 (index 5) to start: F1 types 176" || fail "start: TMF $(tmf)"

# 1 Alt+F3 / Ctrl+F12 / Alt+F1
tkey alt+F3
[[ "$(tmf | cut -d' ' -f1,3)" == "2 213" ]] && pass "Alt+F3: set 3, F1 = 213" || fail "Alt+F3: TMF $(tmf)"
tkey ctrl+F12
[[ "$(tmf | cut -d' ' -f1,3)" == "11 128" ]] && pass "Ctrl+F12: set 12, F1 = 128" || fail "Ctrl+F12: TMF $(tmf)"
tkey alt+F1
[[ "$(tmf | cut -d' ' -f1,3)" == "0 218" ]] && pass "Alt+F1: set 1, F1 = 218" || fail "Alt+F1: TMF $(tmf)"
tkey F2
[[ "$(tmc_ch)" == 191 ]] && pass "F2 types set 1's 191" || fail "F2 typed $(tmc_ch)"
# a tap inside one frame (one batch, down and up microseconds apart): typed once, with its own modifiers
cur() { grep -m1 '^TMC ' "$DK_DUMP" | cut -d' ' -f2; }
C0=$(cur); raw_seq keydown F2 keyup F2; wait_for 0.35 "one-batch F2"; dk_settle; tg_read
[[ "$(( $(cur) - C0 )) $(tmc_ch)" == "1 191" ]] && pass "a one-frame F2 types once" || fail "one-frame F2: column $C0 -> $(cur), char $(tmc_ch)"
raw_seq keydown alt keydown F3 keyup F3 keyup alt; wait_for 0.35 "one-batch Alt+F3"; dk_settle; tg_read
[[ "$(tmf | cut -d' ' -f1) $(( $(cur) - C0 ))" == "2 1" ]] && pass "a one-frame Alt+F3 picks set 3, types nothing" || fail "one-frame Alt+F3: TMF $(tmf), column $C0 -> $(cur)"
tkey alt+F1
assert_no_crash

# 2 the dialog: > to set 2, F3 = A, F4 emptied, OK
rm -f "$FK_F"
tm_ctl 14 || fail "no [FKEYS...] on the Text bar"
FKB_X=$CX; FKB_Y=$CY
click "$FKB_X" "$FKB_Y"; wait_for 1.0 "FKEYS"
[[ "$(fkd)" == "1 0 0 1" ]] && pass "[FKEYS...] opens on set 1, F1 picked" || fail "open: FKD [$(fkd)]"
screenshot "textmode-fkeys-dialog"
fk_click SET_2
[[ "$(fkd | cut -d' ' -f3)" == 1 && "$(fks | cut -d' ' -f1)" == 201 ]] && pass "SET 2 (F1 = 201)" || fail "next: FKD [$(fkd)] FKS [$(fks)]"
fk_click F:3; fk_char 65
[[ "$(fks | cut -d' ' -f3)" == 65 && "$(fkd | cut -d' ' -f4)" == 4 ]] && pass "F3 picked, A clicked: F3 = 65, F4 picked next" || fail "assign: FKD [$(fkd)] FKS [$(fks)]"
key Delete; wait_for 0.3 "Del"
[[ "$(fks | cut -d' ' -f4)" == 32 ]] && pass "Del empties F4" || fail "del: FKS [$(fks)]"
fk_type() { fk_ctl CODE || return 1; click "$CX" "$CY"; wait_for 0.3 "in CODE"; key ctrl+a; type_text "$1"; key Tab; wait_for 0.4 "CODE $1"; }
fk_type 66
[[ "$(fks | cut -d' ' -f4)" == 66 ]] && pass "CODE 66: B is on F4" || fail "code: FKS [$(fks)]"
fk_type 300; fk_click OK
[[ "$(fkd | cut -d' ' -f1)" == 1 && "$(fks | cut -d' ' -f4)" == 66 ]] && pass "CODE 300 is refused: OK waits" || fail "code 300: FKD [$(fkd)] FKS [$(fks)]"
fk_type 67; fk_click EMPTY
[[ "$(fks | cut -d' ' -f4)" == 32 ]] && pass "EMPTY THE KEY: F4 types a space" || fail "empty: FKS [$(fks)]"
key Next; wait_for 0.3 "PgDn"; A=$(fkd | cut -d' ' -f3); key Prior; wait_for 0.3 "PgUp"
[[ "$A $(fkd | cut -d' ' -f3)" == "2 1" ]] && pass "PgDn / PgUp step the sets" || fail "PgDn: set $A, PgUp: $(fkd | cut -d' ' -f3)"
screenshot "textmode-fkeys-edited"
fk_click OK; wait_for 0.6 "closed"; dk_park; dk_settle
[[ "$(fkd | cut -d' ' -f1-2)" == "0 1" && "$(tmf | cut -d' ' -f1,3)" == "1 201" ]] && pass "OK: closed, F1-F12 type set 2" || fail "ok: FKD [$(fkd)] TMF $(tmf)"
tkey F3
[[ "$(tmc_ch)" == 65 ]] && pass "F3 types the A put on it" || fail "F3 typed $(tmc_ch)"
assert_no_crash

# 3 a change, then Esc: nothing changes
click "$FKB_X" "$FKB_Y"; wait_for 1.0 "FKEYS again"
fk_click F:3; fk_char 66; key Escape; wait_for 0.6 "cancelled"; dk_park; dk_settle
tkey F3
[[ "$(fkd | cut -d' ' -f1-2)" == "0 0" && "$(tmc_ch)" == 65 ]] && pass "Esc: the sets as they were (F3 still A)" || fail "esc: FKD [$(fkd)] F3 typed $(tmc_ch)"

# 4 RESET + OK: the defaults
click "$FKB_X" "$FKB_Y"; wait_for 1.0 "FKEYS again"
fk_click SET_3; fk_click F:1; fk_char 65; fk_click THISSET
A=$(fks | cut -d' ' -f1); fk_click SET_2
[[ "$A $(fks | cut -d' ' -f3)" == "213 65" ]] && pass "THIS SET: set 3 is back (213), set 2 keeps its A" || fail "this set: $A / FKS [$(fks)]"
fk_click ALLSETS
[[ "$(fks | cut -d' ' -f3)" == 200 ]] && pass "ALL 12 SETS: set 2 too" || fail "all sets: FKS [$(fks)]"
fk_click F:3; fk_char 65; fk_click RESET
[[ "$(fks | cut -d' ' -f3-4)" == "200 188" ]] && pass "RESET: set 2's F3 / F4 back (200 188)" || fail "reset: FKS [$(fks)]"
fk_click OK; wait_for 0.6 "closed"; dk_park; dk_settle
tkey F3
[[ "$(tmc_ch)" == 200 ]] && pass "after RESET + OK, F3 types 200 again" || fail "F3 after reset typed $(tmc_ch)"
assert_no_crash

# 5 ALTERNATE FKEYS (R4-68, Rick 2026-12-08: KWin keeps Alt+F1 ...): Ctrl+Alt+Shift+Fn picks a
#   set, Alt+Fn / Ctrl+Fn no longer do
draw_quit; draw_settle
DRAW_EXTRA_ARGS="--option TEXTMODE_ALT_FKEYS=TRUE"; draw_launch 15; DRAW_EXTRA_ARGS=""; wait_for 1.5 "fresh, ALTERNATE FKEYS on"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
cv_read; click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_settle; tg_read
S0=$(tmf | cut -d' ' -f1)
tkey alt+F3
[[ "$(tmf | cut -d' ' -f1)" == "$S0" ]] && pass "ALTERNATE FKEYS: Alt+F3 picks no set (still $S0)" || fail "alt fkeys, Alt+F3: TMF $(tmf) (was $S0)"
tkey ctrl+F12
[[ "$(tmf | cut -d' ' -f1)" == "$S0" ]] && pass "... nor Ctrl+F12" || fail "alt fkeys, Ctrl+F12: TMF $(tmf) (was $S0)"
tkey ctrl+alt+shift+F3
[[ "$(tmf | cut -d' ' -f1,3)" == "2 213" ]] && pass "Ctrl+Alt+Shift+F3: set 3, F1 = 213" || fail "Ctrl+Alt+Shift+F3: TMF $(tmf)"
tkey ctrl+alt+shift+F12
[[ "$(tmf | cut -d' ' -f1,3)" == "11 128" ]] && pass "Ctrl+Alt+Shift+F12: set 12" || fail "Ctrl+Alt+Shift+F12: TMF $(tmf)"
F2C=$(tmf | cut -d' ' -f4)
tkey F2
[[ -n "$F2C" && "$(tmc_ch)" == "$F2C" ]] && pass "F2 types set 12's F2 ($F2C)" || fail "F2 typed [$(tmc_ch)] (want $F2C)"
assert_no_crash
assert_window_exists
info "=== TEXTMODE: F-key character sets done ==="
