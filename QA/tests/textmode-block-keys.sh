#!/bin/bash
# =============================================================================
# textmode-block-keys.sh — QA test: with a block marked or a float up, the
# block keys work without Alt and no key types a character (R4-37, Rick
# 2026-12-08: "when a block is selected and press any of the operation keys it
# should operate without ALT ... when keys are pressed while a block selection
# is enabled, they should not render as drawn characters either" + "in paste
# stamp mode SPACEBAR should stamp").
#
#   1 a marked block: Q types nothing
#   2 X flips it (it floats, flipped), R turns it - no Alt
#   3 S: stamp mode; X flips the stamp, and it is still a stamp
#   4 Space stamps (nothing typed), the stamp floats on; Z types nothing
#   5 Enter ends; a click drops the block; then Q types again
#
# Dump: TMFL active stamp blend c r; TMR row |cells (. = empty); TMG ...;
# CANVAS w h; CANVR x y w h.
# QA-TIMEOUT: 150
# QA-OPTIONS: WORKSPACE=default DOCK_DUMP=QA/.dock-dump.txt TOOLTIPS_DISABLED=TRUE HELP_CARD_ENABLED=FALSE TEXTMODE_SHOW_CHARMAP=FALSE TEXTMODE_9PX=FALSE TEXTMODE_ANSI_FG=-1 TEXTMODE_ANSI_BG=-1
# =============================================================================
source "$DRAW_ROOT/QA/dock-lib.sh"

info "=== TEXTMODE: block keys without Alt ==="
tm_ctl() { local l x y w; l=$(grep -m1 "^TMBC $1 " "$DK_DUMP"); CX=""; [[ -n "$l" ]] || return 1; read -r _ _ x y w <<< "$l"; CX=$(( x + w / 2 )); CY=$(( y + 6 )); }
tg_read() { read -r _ G_SLOT G_COLS G_ROWS G_CW G_CH _ <<< "$(grep -m1 '^TMG ' "$DK_DUMP")"; }
cv_read() { read -r _ CV_W CV_H _ <<< "$(grep -m1 '^CANVAS ' "$DK_DUMP")"; read -r _ CR_X CR_Y CR_W CR_H <<< "$(grep -m1 '^CANVR ' "$DK_DUMP")"; }
tr_row() { local l n; for n in 1 2 3 4 5; do l=$(grep -m1 "^TMR $1 " "$DK_DUMP" 2>/dev/null) && break; sleep 0.1; done; sed 's/^[^|]*|//' <<< "$l"; }
cell_xy() { cv_read; VX=$(( CR_X + ($1 * G_CW + G_CW / 2) * CR_W / CV_W )); VY=$(( CR_Y + ($2 * G_CH + G_CH / 2) * CR_H / CV_H )); }
tkey() { key "$@"; wait_for 0.35 "key $*"; dk_settle; tg_read; }
tfl() { grep -m1 '^TMFL ' "$DK_DUMP" | cut -d' ' -f2-; }
row() { tr_row "$1" | cut -c"$2"-"$3"; } # ROW FROM TO (1-based columns of the row text)
all_rows() { grep '^TMR ' "$DK_DUMP" | sed 's/^[^|]*|//' | tr -d '\n'; }
count_of() { all_rows | tr -cd "$1" | wc -c; }

dk_begin
key t; wait_for 0.6 "text tool"; dk_park; dk_settle
tm_ctl 1 && { click "$CX" "$CY"; wait_for 0.6 "TEXTMODE on"; dk_park; dk_settle; }
cv_read; click $(( CR_X + 2 )) $(( CR_Y + 2 )); wait_for 0.8 "a TEXTMODE layer"; dk_settle; tg_read
[[ -n "$G_SLOT" ]] && pass "a TEXTMODE layer (${G_COLS}x$G_ROWS)" || { fail "no TEXTMODE layer"; exit 0; }
# "XY" on row 2 at column 1, marked
cell_xy 1 2; click "$VX" "$VY"; wait_for 0.4 "cursor"; type_text "XY"; wait_for 0.4 "XY"
cell_xy 1 2; click "$VX" "$VY"; wait_for 0.4 "cursor"; tkey shift+Right
dk_park; dk_settle

# 1 a marked block: a letter types nothing
tkey q
[[ "$(row 2 2 4)" == "XY." && "$(count_of q)" == 0 && "$(tfl | cut -d' ' -f1)" == 0 ]] && pass "Q with a block marked: nothing typed, the block as it was" || fail "q: row 2 [$(row 2 1 6)] q's $(count_of q) TMFL $(tfl)"

# 2 X flips, R turns - no Alt
tkey x
[[ "$(row 2 2 3)" == "YX" && "$(tfl | cut -d' ' -f1)" == -1 && "$(count_of x)" == 0 ]] && pass "X flips the block (it floats: YX), no x typed" || fail "x: row 2 [$(row 2 1 6)] TMFL $(tfl)"
tkey r
[[ "$(row 2 2 3)" == "Y." && "$(row 3 2 2)" == "X" ]] && pass "R turns it 90 degrees (Y over X)" || fail "r: row 2 [$(row 2 1 6)] row 3 [$(row 3 1 6)]"
tkey r
[[ "$(row 2 2 3)" == "XY" ]] && pass "R again: half a turn from YX = XY" || fail "r 2: row 2 [$(row 2 1 6)] row 3 [$(row 3 1 6)]"
screenshot "textmode-block-keys-turned"

# 3 S: stamp mode; X flips the stamp, still a stamp
tkey s
[[ "$(tfl | cut -d' ' -f1-2)" == "-1 -1" ]] && pass "S: stamp mode" || fail "s: TMFL $(tfl)"
tkey x
[[ "$(tfl | cut -d' ' -f1-2)" == "-1 -1" && "$(row 2 2 3)" == "YX" ]] && pass "X on the stamp flips it, still stamping (Rick's report: x was typed and the stamp went)" || fail "x on the stamp: TMFL $(tfl) row 2 [$(row 2 1 6)]"

# 4 Space stamps, nothing typed; the stamp floats on; Z types nothing
for i in 1 2 3 4 5 6; do tkey Down; done
tkey space
for i in 1 2 3 4 5 6; do tkey Right; done
[[ "$(row 8 2 3)" == "YX" && "$(row 8 8 9)" == "YX" && "$(tfl | cut -d' ' -f1-2)" == "-1 -1" ]] && pass "Space stamps (row 8, col 1) and the stamp floats on (now at col 7)" || fail "space: row 8 [$(row 8 1 12)] TMFL $(tfl)"
tkey z
[[ "$(count_of z)" == 0 && "$(tfl | cut -d' ' -f1-2)" == "-1 -1" ]] && pass "Z (no block key): nothing typed, still stamping" || fail "z: z's $(count_of z) TMFL $(tfl)"
screenshot "textmode-block-keys-stamped"

# 5 Enter ends; a click elsewhere drops the block; then letters type again
tkey Return
[[ "$(tfl | cut -d' ' -f1)" == 0 ]] && pass "Enter: the stamp put down" || fail "enter: TMFL $(tfl)"
cell_xy 20 12; click "$VX" "$VY"; wait_for 0.4 "cursor"; dk_park; dk_settle
tkey q
[[ "$(row 12 21 21)" == "q" ]] && pass "no block: Q types again" || fail "typing after: row 12 [$(row 12 19 24)]"

assert_no_crash
assert_window_exists
key Escape; key Escape
draw_quit; draw_settle
info "=== TEXTMODE block keys done ==="
