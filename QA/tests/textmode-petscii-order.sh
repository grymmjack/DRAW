#!/bin/bash
# =============================================================================
# textmode-petscii-order.sh — QA test: the PETSCII colours in the EGA order
# (Rick 2026-12-13: "an option for the PETSCII colors to use this EGA-ish
# setup" - "the PETSCII colors should still work, it's just the way they are
# applied/arranged for an ANSI artist").
#
#   1 TEXTMODE_PETSCII_ORDER=EGA: the Character Map's 16 swatches in Rick's order
#   2 swatch 1 = blue (C=64 6), 6 = orange (8), 7 = light grey (15), 9 = light
#     blue (14), 11 = grey (12), 13 = brown (9)
#   3 Ctrl+3 = cyan (3), again = grey (12, slot 11); Ctrl+4 = red (2), again =
#     light red (10); Ctrl+Down (next FG) = brown (9, slot 13)
#   4 typing writes the C=64's number (9) into the cell
#   5 the command palette's PETSCII Color Order C64: swatch 1 = white
#
# Dump: CMPET (GUI/CHARMAP: field 9 the swatches, 19 the FG index); TMCR row
# |cells (TOOLS/TEXTMODE-HB: code FG BG hex a cell).
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=TRUE TEXTMODE_9PX=FALSE TEXTMODE_PETSCII_FG=1 TEXTMODE_PETSCII_BG=6 TEXTMODE_PETSCII_BG_MODE=0 TEXTMODE_PETSCII_ORDER=EGA
# =============================================================================
# QA-LAUNCH: self   (it starts DRAW itself - the runner does not launch one first)
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE PETSCII colour order (EGA) ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
dd_pick() { # CONTROL ROW: open that control's list, click the row
    local l x y w h
    tm_ctl "$1" || { fail "no control $1"; return 1; }
    click "$CX" "$CY"; wait_for 0.6 "list $1"; dk_park; dk_settle
    l=$(grep -m1 '^TMBDD ' "$DK_DUMP") || { fail "list $1 did not open"; return 1; }
    read -r _ x y w h <<< "$l"
    click $(( x + w / 2 )) $(( y + 1 + $2 * 12 + 6 )); wait_for 0.8 "row $2"; dk_park; dk_settle
}
pet_read() { local a; read -r -a a <<< "$(grep -m1 '^CMPET ' "$DK_DUMP")"; P_SX=${a[5]}; P_SY=${a[6]}; P_SW=${a[7]}; P_SH=${a[8]}; P_N=${a[9]}; P_FG=${a[19]}; }
settle() { wait_for "${1:-0.5}" "${2:-settle}"; dk_park; dk_settle; pet_read; }
sw_xy() { CX=$(( P_SX + ($1 % 8) * (P_SW + 1) + P_SW / 2 )); CY=$(( P_SY + ($1 / 8) * (P_SH + 1) + P_SH / 2 )); }
sw_fg() { sw_xy "$1"; click "$CX" "$CY"; settle 0.5 "swatch $1"; [[ "$P_FG" == "$2" ]] && pass "swatch $1 = C=64 colour $2 ($3)" || fail "swatch $1: FG $P_FG (want $2, $3)"; }
key_fg() { key "$1"; settle 0.5 "$1"; [[ "$P_FG" == "$2" ]] && pass "$1 = C=64 colour $2 ($3)" || fail "$1: FG $P_FG (want $2, $3)"; }

draw_quit; draw_settle
draw_launch 15; wait_for 1.5 "fresh"; assert_no_crash
dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
dd_pick 2 2 # KIND: PETSCII
read -r _ CR_X CR_Y _ <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"
click $(( CR_X + 2 )) $(( CR_Y + 2 )); settle 1.0 "a PETSCII layer, editing"

# 1 the swatches
[[ "$P_N" == 16 ]] && pass "EGA order: 16 swatches" || fail "swatches: $P_N (want 16)"
screenshot "petscii-order-ega"

# 2 swatches by slot
sw_fg 1 6 "blue"
sw_fg 6 8 "orange"
sw_fg 7 15 "light grey"
sw_fg 9 14 "light blue"
sw_fg 11 12 "grey"
sw_fg 13 9 "brown"

# 3 the colour keys follow the order
key_fg ctrl+3 3 "cyan"
key_fg ctrl+3 12 "grey, Ctrl+3 again"
key_fg ctrl+4 2 "red"
key_fg ctrl+4 10 "light red, Ctrl+4 again"
key_fg ctrl+Down 9 "brown, the next FG"

# 4 the cell keeps the C=64's number
type_text "A"; settle 0.6 "typed"
l=$(grep -m1 '^TMCR 0 ' "$DK_DUMP" | sed 's/^[^|]*|//')
[[ "${l:2:1}" == 9 ]] && pass "typed in brown: the cell's FG is C=64 9 [${l:0:4}]" || fail "typed cell: [${l:0:4}] (want FG 9)"

# 5 back to the C=64's order (the command palette)
key Escape; wait_for 0.6 "edit done"; key b; wait_for 0.5 "brush tool"
dk_park; key question; wait_for 1.0 "command palette"
type_text "petscii color order c64"; wait_for 0.6 "filtered"; key Return; settle 1.0 "C64 order"
sw_fg 1 1 "white, the C=64's 1"

assert_no_crash
draw_quit
